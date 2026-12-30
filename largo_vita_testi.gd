extends RefCounted

# The people of the living Largo and the stories they give. See
# contrada_gente.gd and contrada_storie.gd; enemies and places are in
# largo_vita.gd. How the tale of the sea ends is told elsewhere (stiva.gd):
# here nobody takes one ending for granted.
const Beast = preload("res://branco.gd")
const Foe = preload("res://valbruma_foe.gd")
const FEAR := ["Sottocoperta! Tutti sottocoperta!","Uomo in… uomo in sabbia!","Chiudete i boccaporti!","Alle chiglie! Dentro!"]
const SPOTS := {
	"cucina":[Vector2(-84.2,68.6),-2.2,false],"cucina due":[Vector2(-88.2,69.8),2.2,false],"tavolo":[Vector2(-83.6,62.8),-1.2,false],"tavolo due":[Vector2(-87.4,62.2),.8,false],
	"timone":[Vector2(-93.,59.2),0.,false],"banco":[Vector2(-100.6,73.2),2.,false],"porta ovest":[Vector2(-111.8,79.6),-1.,false],"porta est":[Vector2(-68.4,62.4),1.6,false],"porta nord":[Vector2(-97.2,43.6),3.,false],
	"polena":[Vector2(-96.6,72.8),-1.8,false],"orecchio":[Vector2(-89.6,46.6),2.8,false],"panca":[Vector2(-101.2,62.6),1.4,false],"albero":[Vector2(-94.6,68.4),.6,false],"ombra":[Vector2(-89.4,75.4),3.,false],"ponte":[Vector2(-90.6,56.6),-.4,false],
	"casa sud":[Vector2(-86.6,80.),0.,true],"casa cucina":[Vector2(-79.2,73.4),0.,true],"casa levante":[Vector2(-82.5,54.7),0.,true],"casa ponente":[Vector2(-104.1,57.5),0.,true],"casa vela":[Vector2(-106.8,65.5),0.,true],"casa boa":[Vector2(-95.9,80.3),0.,true],
	"asta":[Vector2(82.,-30.),2.6,false],"sentiero":[Vector2(-138.,102.6),1.6,false],
}
const CORNERS := [Vector2(-97.4,66.4),Vector2(-91.8,73.4),Vector2(-86.4,58.2),Vector2(-81.6,66.),Vector2(-98.8,57.6),Vector2(-103.2,69.8),Vector2(-93.6,76.8),Vector2(-82.4,71.6),Vector2(-88.4,52.6),Vector2(-95.4,51.8),Vector2(-101.6,77.6),Vector2(-79.2,60.6),Vector2(-90.,79.4),Vector2(-96.8,61.4),Vector2(-88.,65.6),Vector2(-76.4,65.4),Vector2(-105.4,73.6)]
const FOLK := {
	"nereo":["Nereo","Capitano di tutto questo","ferry",Color(.4,.5,.7),Color(1.15,1.1,1.05),1.04,[[6.,"timone"],[12.5,"tavolo"],[14.,"timone"],[22.,"casa levante"]]],
	"marisa":["Marisa","Cuoca di bordo","mira",Color(.85,.55,.4),Color("6a4a34"),1.02,[[5.5,"cucina"],[13.5,"ombra"],[15.,"cucina"],[22.5,"casa cucina"]]],
	"renata":["Renata","Nostroma","mira",Color(.45,.55,.65),Color("3a2c28"),1.06,[[6.,"porta ovest"],[13.,"tavolo due"],[14.5,"porta nord"],[21.,"porta ovest"],[3.,"casa vela"]]],
	"libero":["Libero","Gabbiere, soffre di vertigini","smith",Color(.6,.62,.5),Color("8a5a34"),1.02,[[7.,"porta est"],[12.5,"cucina due"],[14.,"porta est"],[1.,"casa boa"]]],
	"gelsomina":["Gelsomina","Intaglia polene","mira",Color(.9,.8,.55),Color("c8a878"),.99,[[7.5,"polena"],[12.5,"tavolo"],[14.5,"polena"],[21.,"cucina due"],[23.,"casa boa"]]],
	"miro":["Miro","Vende quello che era caduto","smith",Color(.75,.5,.6),Color("2c2426"),.98,[[8.,"banco"],[13.,"albero"],[15.,"banco"],[21.5,"casa sud"]]],
	"corallina":["Corallina","Nove anni, mai visto il mare","mira",Color(1.,.65,.55),Color("7a3a24"),.72,[[8.,"ponte"],[11.5,"albero"],[14.,"orecchio"],[17.,"ponte"],[20.5,"casa cucina"]]],
	"pompeo":["Pompeo","Ascolta il fondo","ferry",Color(.6,.6,.75),Color("d0ccc4"),1.,[[8.,"orecchio"],[13.,"ombra"],[15.,"orecchio"],[23.5,"casa ponente"]]],
	"santina":["Santina","Palombara, per ogni evenienza","mira",Color(.5,.72,.7),Color("5a5048"),1.05,[[7.5,"panca"],[12.5,"tavolo due"],[14.5,"panca"],[22.,"casa vela"]]],
	"livio":["Livio","Era il lotto trentadue","smith",Color(.85,.85,.82),Color("e4e0d8"),1.02,[[7.,"albero"],[12.,"tavolo"],[15.,"ombra"],[21.5,"casa sud"]]],
	"viandante":["Un postino a piedi","L’indirizzo dice: in mare","smith",Color(.45,.5,.6),Color("5a4a3a"),1.,[[0.,"sentiero"]]],
}
const GUARDS := ["renata","libero"]
const THERE := {"livio":"calm","viandante":"@viandante"}
const CALLED := [
	["livio","built day","asta"],
	["*","@libeccio","cucina"],
]
const MEET := {"nereo":"timone","marisa":"cucina","renata":"porta ovest","libero":"porta est","gelsomina":"polena","miro":"banco","corallina":"ponte","pompeo":"orecchio","santina":"panca"}
const SERVICES := {
	"marisa":[["rest"],["brew"]],
	"miro":[["tonic",12],["brew"]],
	"renata":[["gift",30,"Renata ti porta davanti a un baule incatenato al pavimento, perché «con il rollio non si sa mai».\n\n«Roba di chi non è tornato a prenderla. Il regolamento dice trent’anni.» Conta sulle dita. «Trentuno.» Lo apre, e ti lascia scegliere per primo."]],
	"viandante":[["alms"]],
}
const HELLO := {
	"nereo":["«Rotta?» chiede. Poi si risponde: «Ferma. Come ieri. Ottimo lavoro.»","«La nave è in ordine, l’equipaggio mangia, il mare è calmo. Molto calmo. Io non mi lamento.»"],
	"marisa":["«Zuppa di pesce senza pesce. Il segreto è crederci.»","«Attento alla testa, la porta è bassa. Era una stiva. Prima ancora era a testa in su.»"],
	"renata":["«Pulisciti gli stivali. Sabbia fuori, gente dentro. Al contrario si affonda.»","«Turno di guardia. Tre ore a guardare niente. Se il niente si muove, fischio.»"],
	"libero":["«In coffa non ci vado. Undici metri! Lo so che ero gabbiere. Ma sotto, allora, c’era l’acqua.»","«Da levante passano carri coperti. Sotto il telo ci sono dita.»"],
	"gelsomina":["«Una polena deve guardare avanti. Avanti, adesso, dov’è? Io le faccio che guardano in su.»","«Questa è una sirena. Questa pure. Questa è mia suocera, ma non dirlo.»"],
	"miro":["«Tutto quello che la gente ha lasciato cadere in mare, prima o poi, lo raccolgo io. Hai perso qualcosa?»","«Anelli, tanti. Più di quanti matrimoni, secondo me.»"],
	"corallina":["«Tu l’hai visto? Davvero? E stava fermo o si muoveva?»","«Marisa dice che era blu. Nereo dice grigio. Uno dei due non l’ha guardato bene.»"],
	"pompeo":["«Sssh.» Ha l’orecchio in un corno di ottone lungo due metri. «…No. Era il mio stomaco.»","«Tutti guardano dov’era il mare. Io ascolto dov’è andato.»"],
	"santina":["La voce esce da un elmo di rame. «Il vetro è pulito? Ditemi se si appanna. Se si appanna vuol dire che respiro.»","«Quando tornerà, sarà di colpo. E allora vedremo chi rideva.»"],
	"livio":["«Mi hanno stimato quarantadue corone. Non so se offendermi.»","«Ho ancora sale nelle orecchie. Parla da questa parte.»"],
	"viandante":["«“Signor Bruno, terza onda a destra.” Terza da dove? Va be’. Chiedo in giro.»"],
}
const SHORT := ["corallina","viandante"]
const TRADE := {"ladro":"«Miro dice che hai le mani di chi trova le cose prima che cadano.»","ranger":"«Le tracce sulla sabbia le cancella il vento. Quelle sotto, no. Vedi tu.»","mago":"«Se con quella luce sai fare un’onda, anche piccola, c’è una bambina che ti sposa.»","chierico":"«Benedici le chiglie, se ti avanza un minuto. Non sono più nate per stare così.»","bardo":"«Ne sai una di mare? Senza affogati. Ne sai una senza affogati?»","negromante":"«Quelli che remano nella sabbia… se li chiami, digli che possono smettere.»","paladino":"«Con quell’armatura saresti andato a fondo come un’ancora. Qui, invece, benvenuto.»","stregone":"«Pompeo ti ha sentito arrivare. Ha detto: “tuono”, e ha tolto l’orecchio dal corno.»","barbaro":"«Il fiocinatore è uno che grida. Tu li batti tutti.»","monaco":"«Uno che sta fermo per scelta! Il capitano ti farebbe secondo.»"}
const CAMP := [
	"«A levante c’è un’asta. Vendono quelli diventati sale: mogli, marinai, uno con il cane. “Arredo marino”, lo chiamano. Se passi, guarda se c’è mio zio.»",
	"«Gli argani girano a vuoto. I facchini hanno tirato su i teli e hanno visto le facce. Metà ha posato i guanti ed è andata via senza parlare.»",
	"«Niente martello, oggi. Si sente il vento. L’avevo dimenticato, il vento da solo.»",
	"«Hanno messo le statue in fila, all’ombra, girate verso il largo. Livio ci parla. Lui dice che prima o poi rispondono: a lui è successo.»",
	"«E uno. E due… Lo senti? Hanno riaperto.»",
]
const NEWS := [
	["+mare_vero","«Corallina racconta le tempeste ai piccoli. Tutti sotto il letto, felici. Che cosa le hai detto?»"],
	["+mare_bello","«Corallina ha dipinto la porta di blu. Tutta. Anche la maniglia. Anche il gatto, un po’.»"],
	["+respiro_lento","«La notte il fondo respira piano. Pompeo dorme, finalmente. Con l’orecchio sul cuscino, come i cristiani.»"],
	["+respiro_mio","«Ogni tanto, quando passi tu, le conchiglie suonano. Lo sai, vero?»"],
	["+elmo_tolto","«Santina ha i capelli rossi! Undici anni che siamo vicini di casa.»"],
	["+elmo_aperto","«Santina adesso tiene il vetro aperto. Ieri ha riso, ed è uscito il suono di una pentola.»"],
	["+statue_tornate","«Un carro è tornato indietro. Una di quelle statue ha un cappotto che ho cucito io.»"],
	["sale.free","«Nelle saline hanno smesso di pesare la gente. Buon segno: è da lì che ci arrivava la bilancia.»"],
	["palude.+campana_nebbia","«Un barcaiolo della Bassa dice che là suona una campana ogni notte di nebbia. Capitano commosso. Si è voltato, ma si vedeva.»"],
	["alba.free","«All’Alba, dicono, si ricomincia a contare i giorni. Noi non abbiamo mai smesso. Li segniamo sullo scafo.»"],
]
const BARKS := [
	["corallina","@onda",["Salta! Salta anche tu!","Eccola! È quella mia!"]],
	["corallina","",["Il mare fa sssh. Come te, Pompeo.","Se scavo tanto, lo trovo?","Quando arriva, io mi metto davanti."]],
	["*","@libeccio",["Ammainate tutto!","Tenete chiuse le porte!","Chi ha steso i panni?"]],
	["*","@onda",["Attaccatevi a qualcosa!","Non c’è niente. Non c’è niente. Salta!"]],
	["guards","again",["Il martello. Tre colpi. A levante.","Contate chi c’è. Contateli bene."]],
	["guards","",["Tutto tranquillo a dritta.","A sinistra: sabbia.","Chi va là, a piedi?"]],
	["*","night",["Buonanotte. Mare calmo.","Una luce accesa, per chi arriva."]],
	["*","built",["Mio zio ha mosso un dito. L’ho visto.","Portate acqua alle statue. Non si sa mai."]],
	["*","free",["Si dorme, senza quel martello.","Ha aperto gli occhi, quello col cane?"]],
	["*","",["Senti che silenzio, il mare.","Il capitano dice che virate non ce ne sono.","Ho sabbia dove non dico.","Sembra che piova. Mai, eh."]],
]

const STORIES := {
	"bagno":{"title":"Com’era il mare","icon":"waves","tint":"3f7fa8","giver":"corallina",
		"offer":"Corallina ti guarda gli stivali, poi gli occhi, e decide.\n\n«Io ci vivo, sul mare. Sul fondo, dico. Però non l’ho mai visto. Tutti mi dicono com’era e ognuno lo dice diverso, e poi si mettono a guardare in là e smettono di parlare.»\n\nSi siede sulla sabbia con le gambe incrociate.\n\n«Io lo voglio sapere da uno che non si mette a piangere. Mi trovi un po’ di mare? Anche i pezzi. Poi me lo racconti.»",
		"yes":"Ti trovo i pezzi","steps":[
			{"help":"Il suono, il colore e l’odore. Il suono è rimasto dentro la balena, il colore tra le navi ferme, l’odore sulla strada della Fossa.","travel":"Cerca i pezzi del mare",
				"seek":[[Vector2(108.,56.),"Raccogli","Una conchiglia grande come un pugno • Dentro, qualcuno continua a dire: sssh"],[Vector2(30.,96.),"Raccogli","Un pezzo di vetro consumato dalle onde • Alzato alla luce, è quel blu. Proprio quello"],[Vector2(-17.,-68.),"Raccogli","Una manciata di sale ancora umido • Chiudi gli occhi, e sei su un molo"]],
				"won":"Suono, colore e odore • Ma le bestie del corallo hanno fiutato il sale"},
			{"help":"L’odore del mare fa uscire chi lo aspetta da anni. Difendi i pezzi sulla strada del paese.","travel":"Riporta i pezzi verso il paese",
				"at":Vector2(-22.,30.),"from":Vector2(-14.,34.),"verb":"Posa la conchiglia e ascolta","call":"Hanno sentito l’acqua • Corrono","again":"Ne arrivano altri, con la lingua fuori","pitch":.6,
				"fight":[[[Foe.PREY,Vector2(-2.,0),"Lupo di corallo",Beast.WOLF],[Foe.PREY,Vector2(2.,0),"Lupo di corallo",Beast.WOLF]],[[Foe.HEAD,Vector2.ZERO,"Il Sitibondo",Beast.DROWNED,1],[Foe.PREY,Vector2(2.4,1.),"Lupo di corallo",Beast.WOLF]]],"won":"Si allontanano, uno alla volta, voltandosi • Corallina aspetta"},
			{"help":"Corallina ha messo in fila tre sedie: una per lei, una per te, una per i pezzi.","who":"corallina",
				"say":"Porta la conchiglia all’orecchio. Guarda il mondo attraverso il vetro. Lecca il sale, senza chiedere permesso.\n\n«Allora» dice. «Adesso dimmelo tu. Com’era?»\n\nPotresti dirle la luce la mattina, e le barche, e il rumore che fa dormire.\n\nPotresti dirle anche il resto: la notte, i muri d’acqua, i nomi di quelli che stanno in piedi nelle navi laggiù.",
				"choices":[{"row":"Le racconti tutto, anche le tempeste","fx":{"mark":["mare_vero"],"love":7},"then":"Ascolta con la bocca aperta. Alla parte brutta ti prende la manica, e non la lascia.\n\n«Allora era vivo» dice alla fine.\n\nÈ la prima persona che non guarda in là. Guarda te."},
					{"row":"Le racconti solo il bello","fx":{"mark":["mare_bello"],"tonics":1},"then":"Le racconti la luce, e basta. Lei ride quando deve ridere.\n\nPoi appoggia il vetro sulla sedia, con attenzione. «Non mi hai detto tutto» dice. «Ma va bene. È un regalo, no?»"}]},
			{"help":"Il capitano ha visto tutto dal timone.","who":"nereo",
				"say":[["+mare_vero","«Le hai detto delle tempeste.» Nereo guarda dritto avanti. «Io non ci sono mai riuscito. Pensavo di proteggerla.»\n\nGira la ruota di un dito, a sinistra. «Oggi mi ha chiesto come si tiene il timone quando fa paura. Ha chiesto quello.»"],"«Le hai detto solo il bello.» Nereo guarda dritto avanti. «Faccio così anch’io, da nove anni.»\n\nGira la ruota di un dito, a sinistra, poi la rimette a posto. «Il resto glielo dirò io. Tocca al capitano. Domani. O quest’altro mese.»"],
				"yes":"Buona rotta, capitano","end":[100,4,8,true]},
		]},
	"asta":{"title":"Chi offre di più","icon":"castle","tint":"4f7f92","giver":"renata",
		"offer":[["held","Renata parla come se dettasse un rapporto.\n\n«Quando l’acqua se n’è andata, chi si è voltato a guardare è diventato sale. Noi li abbiamo lasciati dov’erano. Uno si volta, ha diritto di restare voltato.»\n\n«Poi è arrivato Evandro Tre Colpi. Li tira su con gli argani, li spolvera, li batte all’asta. “Figura femminile, epoca del ritiro, lieve scheggiatura.” Era la nostra panettiera.»\n\nLe trema solo un sopracciglio.\n\n«Ferma quel martello.»"],"«Stanotte una delle statue è arrivata qui da sola.» Renata cerca la parola giusta per il rapporto. «Camminava. Male, ma camminava. Non so chi abbia fermato l’asta. Lo so. Grazie.»"],
		"yes":"Fermo il martello","steps":[
			{"help":"Dalla strada di mezzo si vede l’asta senza essere visti.","travel":"Osserva l’asta da lontano","skip":"calm",
				"read":[Vector2(38.,-14.),"Osserva"],"head":"L’Asta del Mare",
				"say":"Un palco fatto con un ponte di nave, tre argani, e una fila di persone bianche con un cartellino al polso.\n\nEvandro alza un martello da carpentiere grande come lui. E uno: spazza largo davanti. E due: gira tutto intorno, ma sotto i suoi piedi c’è posto. E tre: aggiudicato, il martello scende nel banco con tanta voglia che poi non viene più via.\n\nIn fondo alla fila c’è un piedistallo vuoto, con il numero uno. Ogni tanto lui lo guarda, e salta al due.",
				"yes":"Ho visto abbastanza","fx":{"reveal":[Vector2(84,-34),32.]}},
			{"help":[["+lotto_uno","Hai il cartellino del primo lotto. Leggilo ad alta voce sulla strada dell’asta: Evandro lo riconoscerà."],"Tre strade: batti Evandro; taglia le tre gomene, e metà dei facchini vedrà che cosa sta sollevando; oppure trova il lotto numero uno, quello che Evandro non ha mai messo in vendita. L’ha lasciato tra i coralli, a ponente."],
				"travel":"Chiudi l’asta a modo tuo","skip":"calm",
				"ways":[[Vector2(-128.,-64.),"Leggi il cartellino della statua","-lotto_uno",{"mark":["lotto_uno"],"sound":"page"},"Un ragazzo di sale, seduto, che ride. Al polso ha un cartellino: «Lotto 1. Non in vendita. Mio fratello» • Leggilo a Evandro"],
					[Vector2(56.,-24.),"Leggi il cartellino a voce alta","+lotto_uno",{"free":"fratello","mark":["evandro_via"],"sound":"bell","pitch":.6},"«Lotto uno» dici. «Non in vendita.»\n\nIl martello resta per aria.\n\nEvandro lo guarda, come se fosse di un altro. Poi guarda la fila, tutta, faccia per faccia. Deve arrivare in fondo per capire quanti sono.\n\n«Chi offre» dice piano. Nessuno offre.\n\nStacca i cartellini uno per uno. L’ultimo se lo lega al polso. Quando se ne va, verso i coralli, cammina con le spalle di uno che va a svegliare qualcuno."]],
				"won":"L’asta è chiusa • Torna da Renata"},
			{"help":"Non si sente più il martello. Renata è al suo posto.","who":"renata",
				"say":[["+fratello","«Aveva un fratello.» Renata chiude il quaderno dei rapporti. «Quindi sapeva benissimo che cosa vendeva.»\n\nCi pensa.\n\n«Questa riga la lascio in bianco. Ci torno quando sono meno arrabbiata.»"],["+affamati","«Mezza dozzina di facchini in fila davanti alla mia porta, stamattina. Con il berretto in mano.» Renata non sorride, ma ci va vicino. «Uno ha chiesto se poteva riportare la panettiera a casa. In spalla. Da solo.»"],"«L’hai buttato giù da solo, con quel martello.» Renata ti guarda le spalle, le braccia, conta i lividi e li annota. «Il regolamento prevede un encomio. Il regolamento sono io. Encomio.»"],
				"yes":"E le statue?","then":"Le rimettono in piedi una per una, girate com’erano.\n\nAlla quarta notte la numero trentadue starnutisce. Si toglie il cartellino, lo legge, lo gira per vedere se dietro c’è altro.\n\n«Quarantadue corone?» dice. «Per tutto?»\n\nSi chiama Livio. Aveva solo freddo.","bye":"Bentornato, Livio","end":[130,5,10,true]},
		]},
	"respiro":{"title":"Dove trattiene il fiato","icon":"star-crescent","tint":"5a6ac0","giver":"pompeo",
		"offer":"Pompeo ti fa segno di tacere, ti mette il corno all’orecchio.\n\nSabbia. Vento. Poi, sotto, molto sotto: qualcosa che si ferma.\n\n«Hai sentito? No. Appunto. Uno che respira lo senti. Uno che non respira, no. Ma uno che TRATTIENE il respiro…» Alza un dito. «Quello fa un silenzio diverso. Con uno sforzo dentro.»\n\n«Qui sotto c’è qualcosa che trattiene il fiato da quando l’acqua è andata via. Io sono vecchio. Vorrei sentirlo respirare, prima.»",
		"yes":"Vado a sentire da vicino","steps":[
			{"help":"Il silenzio viene dalla Fossa, a nord. Ascoltalo da tre punti lungo l’orlo e capirai da dove.","travel":"Ascolta l’orlo della Fossa",
				"seek":[[Vector2(-68.,-94.),"Ascolta","Da qui è debole • Viene da levante, e da sotto"],[Vector2(-24.,-78.),"Ascolta","Più forte • Come stare accanto a qualcuno che finge di dormire"],[Vector2(-10.,-114.),"Ascolta","Le orecchie ti fischiano • È in fondo alla discesa, e sa che ci sei"]],
				"won":"In fondo alla Fossa c’è ancora un po’ d’acqua • E tre conchiglie grandi come porte"},
			{"help":"Tre conchiglie in fondo alla Fossa. Il respiro ha tre tempi: prima si vuota, poi aspetta, poi si riempie. Nota bassa, media, alta.","travel":"Scendi alle tre conchiglie",
				"puzzle":[[Vector2(44.,-120.),"Soffia nella conchiglia media","Una nota che resta sospesa"],[Vector2(52.,-131.),"Soffia nella conchiglia piccola","Una nota alta, che apre le costole"],[Vector2(60.,-121.),"Soffia nella conchiglia grande","Una nota bassa, che svuota"]],"order":[2,0,1],"sound":"whistle",
				"hint":"Bassa, media, alta.","lost":"Il fondo si irrigidisce • Ricomincia dal vuoto","won":"Fuori, fermo, dentro • Qualcosa sotto la sabbia lascia andare il primo respiro, e fa male"},
			{"help":"È l’onda che non è mai arrivata a riva. I colpi le passano attraverso: interrompi la sua voce con 3, o spezzala con due crepe.","travel":"Affronta l’Ultima Onda",
				"at":Vector2(74.,-126.),"from":Vector2(66.,-128.),"verb":"Resta dove sei","call":"L’Ultima Onda • «Stavo per arrivare.»","pitch":.35,
				"fight":[[[Foe.ECHO,Vector2.ZERO,"L’Ultima Onda",Beast.WEEPER,1]]],"won":"Si ritira, piano, come fanno tutte • Resta un filo d’acqua che va e viene"},
			{"help":"Il filo d’acqua va e viene, in fondo alla Fossa.","travel":"Torna al filo d’acqua",
				"read":[Vector2(74.,-126.),"Metti la mano nell’acqua"],"reach":4.,"head":"Il respiro",
				"say":"È tiepida. Ti sale fino al polso, si ferma, scende.\n\nNon è il mare. È quello che il mare fa quando dorme. L’hanno lasciato qui da solo e lui ha trattenuto il fiato, per non farsi trovare, e poi si è dimenticato come si smette.\n\nPuoi insegnarglielo tu: basta respirare insieme, finché prende il passo. Oppure ti offre il suo, e tu puoi tenerlo.",
				"choices":[{"row":"Respiri insieme, finché impara","fx":{"mark":["respiro_lento"],"love":9},"then":"Dentro. Fuori. Dentro.\n\nCi vuole tutta la notte. A un certo punto ti accorgi che non sei più tu a dare il tempo.\n\nIn superficie, a Chiglia, un vecchio con l’orecchio in un corno di ottone si mette a piangere, e fa piano, per non coprirlo."},
					{"row":"Prendi con te il suo respiro","fx":{"mark":["respiro_mio"],"fame":1,"lasting":1.3},"then":"L’acqua ti sale nella mano e non scende più.\n\nNon pesa. Ma da allora, quando ti fermi, senti che qualcosa in te va avanti: si ritira, aspetta, ritorna.\n\nLa Fossa adesso è una fossa. Quieta. Vuota davvero."}]},
			{"help":"Pompeo ha staccato l’orecchio dal corno.","who":"pompeo",
				"say":[["+respiro_lento","«Shhh» dice Pompeo. Ma sorride. Ti fa posto accanto al corno.\n\nDentro. Fuori.\n\n«Una vita ad ascoltare» dice «e la cosa più bella che ho sentito è uno che dorme.»"],"Pompeo ti si avvicina, appoggia l’orecchio al tuo petto senza chiedere.\n\nResta così un bel po’.\n\n«Ah» dice. «Eccolo. L’hai preso tu.» Si raddrizza con fatica. «Va bene. Ma ogni tanto torna, eh. Io, di sera, ascoltavo.»"],
				"yes":"Buon ascolto, Pompeo","end":[120,5,9,true]},
		]},
	"piombo":{"title":"Scarpe di piombo","icon":"lighthouse-on","tint":"a8803f","giver":"santina",
		"offer":"Un elmo di rame ti fissa. Dietro il vetro, due occhi.\n\n«Il giorno che il mare è andato via ero sotto. Sul fondo, a lavorare. Ho sentito l’acqua che si alzava. Che si ALZAVA, capisci? Come una coperta.»\n\nLe scarpe di piombo grattano la sabbia.\n\n«Da allora non me lo levo. Tornerà. E io sarò l’unica vestita. Solo che ieri si è rotta la valvola, e la chiave non ce l’ho più. Qui dentro comincia a mancare l’aria. Non dirlo a Marisa.»",
		"yes":"Trovo la chiave","steps":[
			{"help":"Santina lavorava allo scafo più grande, tra le navi ferme, quando l’acqua se ne andò. Le sue tracce sono ancora lì: scarpe così non le cancella nessun vento.","travel":"Segui le impronte di piombo",
				"seek":[[Vector2(-2.,60.),"Osserva","Un’impronta profonda una spanna • Poi un’altra, tre metri più avanti: correva"],[Vector2(28.,64.),"Osserva","Qui si è fermata • Due impronte vicine, girate verso levante, dove c’era la barca d’appoggio"],[Vector2(52.,90.),"Osserva","Un tubo d’aria tagliato di netto • Non dal mare. Da un coltello"]],
				"won":"Qualcuno, sulla barca, le ha tagliato l’aria e se n’è andato • La chiave ce l’ha ancora lui"},
			{"help":"Il compagno di Santina non è andato lontano. È rimasto con la chiave in mano, e con quello che ha fatto.","travel":"Trova chi teneva il tubo",
				"at":Vector2(40.,100.),"from":Vector2(32.,106.),"verb":"Chiedigli la chiave","call":"«Dovevo scegliere. C’era posto per uno. Dovevo scegliere.»","again":"«Voi che cosa avreste fatto?» • Altri si alzano con lui","pitch":.45,
				"fight":[[[Foe.BLADE,Vector2(-2.,0),"Mozzo insabbiato",Beast.DROWNED],[Foe.BURIED,Vector2(2.,0),"Chi rema nella sabbia"]],[[Foe.HEAD,Vector2.ZERO,"Chi teneva il tubo",Beast.DROWNED,1],[Foe.SINGER,Vector2(2.4,-1.),"Vedova di polena",Beast.WEEPER]]],"won":"Apre la mano da solo • La chiave gli ha lasciato il segno"},
			{"help":"Santina aspetta sulla panca. Il vetro è appannato.","who":"santina",
				"say":"La chiave entra. Un quarto di giro, e la valvola respira. Poi Santina ti ferma la mano.\n\n«È sua, questa. Di Ruggero. Dov’era?»\n\nGlielo dici.\n\nIl vetro si appanna, si schiarisce, si appanna. «Allora non ha mai smesso di tenerla» dice.\n\nLa stessa chiave apre anche i dodici bulloni dell’elmo. Li state guardando tutti e due.",
				"choices":[{"row":"«Toglilo. Se torna l’acqua, nuotiamo.»","fx":{"mark":["elmo_tolto"],"love":7},"then":"Dodici bulloni. All’ultimo le mani le tremano, e fai tu.\n\nSotto ci sono dei capelli rossissimi, schiacciati, e una donna che annusa l’aria come un animale.\n\n«Zuppa» dice. «Ma allora era BUONA, la zuppa.»"},
					{"row":"«Tienilo. Ma apri il vetro.»","fx":{"mark":["elmo_aperto"],"tonics":2},"then":"L’oblò gira sul cardine con uno strillo. Entra il vento, entra la sabbia, entra Corallina con tutta la faccia: «CIAO».\n\nSantina ride, e l’elmo le rimanda la risata raddoppiata.\n\n«Mezza dentro e mezza fuori» dice. «Per adesso. È già tanto, no?»"}]},
			{"help":"Marisa sapeva tutto. Marisa sa sempre tutto.","who":"marisa",
				"say":[["+elmo_tolto","«Undici anni a passarle la zuppa con la cannuccia.» Marisa si asciuga le mani, a lungo. «Ieri ha mangiato con il cucchiaio. Ha fatto un rumore orribile. Bellissimo.»\n\nTi mette in mano un pacchetto caldo."],"«L’ha chiesto lei, il cucchiaio» dice Marisa. «Attraverso il vetro. Si è sporcata tutta, l’elmo, il collo, tutto.» Si asciuga le mani, a lungo.\n\nTi dà un pacchetto caldo. «Per te. Non chiedere che cosa c’è dentro. Pesce, no.»"],
				"yes":"Buon appetito a tutti","end":[100,4,8,true]},
		]},
	"ritorno_largo":{"title":"E uno, e due","icon":"castle","tint":"a03a2a","giver":"","forced":true,
		"steps":[{"help":"L’Asta del Mare ha riaperto. Fermala prima che parta il primo carro.","travel":"Riprendi l’Asta del Mare","ways":[],"won":""}]},
}
