extends RefCounted

# The people of Goccialenta, in the old pinewood, and the stories they give.
# See contrada_gente.gd and contrada_storie.gd; enemies and places are in
# pineta_vita.gd.
const Beast = preload("res://branco.gd")
const Foe = preload("res://valbruma_foe.gd")
const FEAR := ["Dentro! E non toccate i tronchi!","Berto! Lascia stare la barba e corri!","I raschietti! Prendete i raschietti!","Schiena al fuoco, tutti!"]
const SPOTS := {
	"cucina":[Vector2(-80.4,14.6),1.,false],"tavolo":[Vector2(-75.8,16.9),.6,false],"tavolo due":[Vector2(-73.,13.8),-2.4,false],"banco":[Vector2(-74.2,8.),-2.6,false],
	"porta levante":[Vector2(-65.8,6.8),1.4,false],"porta ponente":[Vector2(-92.6,8.4),-1.5,false],"porta nord":[Vector2(-77.,2.2),3.1,false],
	"tini":[Vector2(-84.,10.2),-2.2,false],"tini due":[Vector2(-87.6,10.4),2.4,false],"gocce":[Vector2(-81.,20.8),.2,false],"palo":[Vector2(-88.2,7.2),-1.8,false],"legna":[Vector2(-70.2,9.8),1.2,false],
	"casa tosca":[Vector2(-87.,13.),0.,true],"casa ilario":[Vector2(-84.8,19.5),0.,true],"casa zita":[Vector2(-77.9,20.),0.,true],"casa guardie":[Vector2(-71.9,18.2),0.,true],"casa gemma":[Vector2(-71.,12.3),0.,true],
	"vivaio":[Vector2(-48.,-9.),2.6,false],"sentiero":[Vector2(-98.,3.4),1.2,false],
}
const CORNERS := [Vector2(-79.,4.6),Vector2(-79.,8.),Vector2(-79.,11.4),Vector2(-82.4,13.4),Vector2(-76.2,11.4),Vector2(-77.2,18.4),Vector2(-81.4,18.2),Vector2(-86.,11.8),Vector2(-90.2,9.),Vector2(-72.4,10.4),Vector2(-68.6,7.4),Vector2(-73.2,16.8),Vector2(-84.,16.4)]
const FOLK := {
	"nella":["Nella","Dodici anni, ascolta le gocce","mira",Color(.85,.65,.3),Color("6a3a20"),.84,[[8.,"gocce"],[12.5,"tavolo"],[14.,"gocce"],[21.,"casa zita"]]],
	"berto":["Berto","Nove anni e la barba","smith",Color(.45,.55,.4),Color("e6e0d6"),.74,[[8.,"legna"],[12.5,"tavolo due"],[14.,"legna"],[20.,"casa tosca"]]],
	"tosca":["Tosca","Maestra della resina","mira",Color(.6,.35,.25),Color("3a2420"),1.03,[[6.5,"tini"],[12.5,"tavolo due"],[14.,"tini"],[20.5,"tavolo"],[22.,"casa tosca"]]],
	"ilario":["Ilario","Ascolta il picchio","smith",Color(.5,.45,.55),Color("d8d2ca"),.98,[[6.,"palo"],[12.5,"cucina"],[14.5,"palo"],[19.5,"tavolo"],[21.5,"casa ilario"]]],
	"abele":["Abele","Arrivato l’inverno scorso","smith",Color(.4,.5,.35),Color("5a4a30"),1.08,[[7.,"tini due"],[12.5,"tavolo"],[14.,"tini due"],[20.,"gocce"],[23.,"casa ilario"]]],
	"zita":["Zita","Zuppa di pinoli, e basta","mira",Color(.8,.45,.35),Color("8a8078"),1.,[[5.5,"cucina"],[22.5,"casa zita"]]],
	"orso":["Orso","Guardia, parla piano","smith",Color(.35,.3,.28),Color("2a2220"),1.12,[[6.,"porta levante"],[13.,"cucina"],[14.,"porta levante"],[21.,"porta nord"],[3.,"casa guardie"]]],
	"delfina":["Delfina","Guardia, ha paura dei gufi","mira",Color(.4,.42,.5),Color("7a4a2a"),1.04,[[7.,"porta ponente"],[12.,"cucina"],[13.,"porta nord"],[20.,"porta ponente"],[2.,"casa guardie"]]],
	"gemma":["Gemma","Tonici, pinoli, consigli","mira",Color(.5,.6,.4),Color("a86a3a"),1.,[[8.,"banco"],[13.,"tavolo"],[14.5,"banco"],[21.,"casa gemma"]]],
	"duilio":["Duilio","Segava alla Segheria","smith",Color(.55,.45,.35),Color("4a3a30"),1.05,[[7.,"legna"],[12.5,"cucina"],[14.5,"legna"],[21.5,"casa gemma"]]],
	"viandante":["Una donna che ascolta i tronchi","Cerca un albero preciso","mira",Color(.5,.45,.6),Color("b8b0a8"),1.,[[0.,"sentiero"]]],
}
const GUARDS := ["orso","delfina"]
const THERE := {"duilio":"calm","viandante":"@viandante"}
const CALLED := [["duilio","built day","vivaio"]]
const MEET := {"nella":"gocce","berto":"legna","tosca":"tini","ilario":"palo","abele":"tini due","zita":"cucina","orso":"porta levante","delfina":"porta ponente","gemma":"banco"}
const SERVICES := {
	"zita":[["rest"]],
	"gemma":[["tonic",12],["brew"]],
	"tosca":[["gift",30,"Tosca stacca dal tino una goccia grossa come un pugno e la tiene contro il fuoco.\n\nDentro c’è qualcosa. «Mio nonno l’ha trovata così. Diceva: è per uno che deve ancora passare, e passerà con le scarpe sporche.» Guarda le tue scarpe. «Ecco.»"]],
	"viandante":[["alms"]],
}
const HELLO := {
	"nella":["«Se appoggi l’orecchio alle gocce, qualcuna parla. Quasi tutte dicono “bzzz”. Sono mosche.»","«Questa è di ieri, non c’è ancora niente dentro. Vuoi dire qualcosa? Poi però resta.»"],
	"berto":["«Ho nove anni.» Si liscia la barba. «Nove e mezzo.»","«Ho comprato uno sgabello alla Segheria. Costava poco. Mi ci sono seduto cinque minuti.» Guarda per terra. «Cinque.»"],
	"tosca":["«La resina non ha fretta. È per questo che le si attacca tutto.»","«Un taglio sottile, a primavera, e poi si chiede scusa. Il pino capisce. È l’altro, quello con la sega, che non chiede.»"],
	"ilario":["«Zitto. Sta contando.» Alza un dito. Lontano, un picchio. «Ecco. Tutti presenti.»","«Un picchio non sbaglia. Mio cognato sì, e faceva il notaio.»"],
	"abele":["«Buongiorno. Che bella luce, no? Potrei starci tutto il giorno. A volte ci sto.»","«Non ho mai sete. La gente si preoccupa. Però quando piove sono contento.»"],
	"zita":["«Pinoli. Zuppa di pinoli, pane di pinoli, pinoli. Se vuoi cambiare ho la pigna.»","«Siediti. Non sullo sgabello! Su quello no. Su quello ci tengo i nemici.»"],
	"orso":["«…» Orso si schiarisce la voce. «Buongiorno.» Per oggi, è un discorso.","«Senti?» sussurra. «La lama. Ogni volta che canta, un pino smette.»"],
	"delfina":["«Lupi sì, briganti sì, morti pazienza. Ma il gufo ti guarda. Girato. Senza girarsi.»","«Di notte sto a ponente. Ho chiesto io. A levante c’è un gufo.»"],
	"gemma":["«Il tonico è resina, miele e una cosa che non ti dico. Funziona per la cosa che non ti dico.»","«Un consiglio? Gratis: non comprare mobili usati, da queste parti. Il resto si paga.»"],
	"duilio":["«Contavo gli anelli. Una mattina ne ho contati nove, stretti stretti, e ho capito che era un bambino. Ho posato la sega.»","«Pianto un pino al giorno. Ne ho segati quattrocento. Fai tu il conto, io non ho il coraggio.»"],
	"viandante":["«Mio marito mi ha chiesto di sposarlo sotto un pino. Non ricordo quale. Ma lui, il pino, si ricorda.»"],
}
const SHORT := ["berto","viandante"]
const TRADE := {"warlock":"«Quello che ti parla nell’orecchio, fallo parlare più piano. Il picchio si confonde.»","ladro":"«Le gocce sono contate. Lo dico in generale. Guardando te.»","bardo":"«Una canzone nella resina dura mille anni. Scegline una che non stufi.»","ranger":"«Tu i pini li guardi negli occhi. Si vede che sei del mestiere.»","negromante":"«Anche tu conservi. Noi però usiamo roba che profuma.»","druido":"«Ti hanno salutato, venendo qui. Piegavano la punta. A noi non lo fanno mai.»","chierico":"«La cappella dei pini è vuota. Se ci passi, spazza. Qualcuno ci resta, e si vergogna del disordine.»","emomante":"«La resina è sangue lento. Il tuo, invece, corre. Beato.»"}
const ORIGIN := ["«Vieni dal borgo? Allora la senti anche tu, la sega. Loro dicono che è il vento.»","«Un elfo. Allora puoi comprare tutti i mobili che vuoi, tanto un anno non ti si vede.»","«Voi nani scavate giù, noi grattiamo la corteccia. Siamo colleghi, ma con più luce.»","«Attento a dove ti strofini. La resina dal pelo viene via solo a primavera.»","«Tu gli anni li hai già finiti, vero? Anselmo con te farebbe magri affari.»"]
const CAMP := [
	"«La Segheria è a levante, prima del borgo. Anselmo Tagliacorto taglia i pini vecchi e li vende a mobili. Un letto, dieci anni. Uno sgabello, cinquanta. Chi li usa invecchia, e gli anni buoni se li tiene lui. Ha centoquattordici anni e la pelle di un neonato.»",
	"«Le lame sono spezzate. Stanotte il bosco ha scricchiolato tutto, come uno che si stira.»",
	"«La Segheria tace. Berto ha sternutito e gli è caduto un baffo.»",
	"«Alla Segheria adesso fanno un vivaio. Duilio ha scritto i nomi dei bambini sui vasi. Certi vasi sono di gente adulta: hanno chiesto anche loro.»",
	"«Senti? Canta di nuovo. Qualcuno ha rimesso le lame.»",
]
const NEWS := [
	["+minuto_chiuso","«Nella ha una goccia al collo. Ogni tanto la porta all’orecchio e sorride. Sempre nello stesso punto.»"],
	["+minuto_vissuto","«L’altro giorno, per un minuto, davanti a casa di Zita ha piovuto. Solo lì. Nella era fuori, e rideva.»"],
	["+abele_sa","«Abele adesso pranza in piedi, al sole, coi piedi nella terra. Dice che è più comodo. Nessuno ha fatto domande.»"],
	["+abele_tace","«Il picchio ha ricominciato a contare giusto. Ilario dice che ha imparato. Io dico che gliel’hanno spiegato.»"],
	["selva.free","«A Ceppovivo hanno spento le carbonaie. Il vento da ponente adesso sa di foglie. Zita ha starnutito dalla gioia.»"],
	["campi.free","«Nei Campi hanno chiuso il forno. Mia sorella ha di nuovo fame. Mi ha mangiato mezza dispensa, brava.»"],
	["#0","«Bastiano ha appeso l’ascia della paura, dopo il capobranco. Adesso ha solo quella del lavoro.»"],
]
const BARKS := [
	["berto","@berto",["Giovanotto, saprebbe indicarmi mia madre?"]],
	["berto","",["Ai miei tempi… cioè l’anno scorso…","La barba prude.","Mi hanno ceduto il posto. Ancora."]],
	["*","@resina",["Non fermatevi!","Camminate, camminate.","Zita è rimasta attaccata al mestolo."]],
	["guards","again",["Canta. La senti?","Lame nuove. Voce vecchia."]],
	["guards","",["Un gufo. No. Una pigna.","Tutto fermo.","Si muove il pino o mi muovo io?"]],
	["*","night",["Buonanotte. Non sedetevi sullo sgabello.","Senti che silenzio. Scricchiola."]],
	["*","built",["Il pino di Berto ha messo due aghi!","Il mio è storto. Mi somiglia."]],
	["*","free",["La lama non canta più.","Berto si è fatto la barba! Per l’ultima volta, dice."]],
	["*","",["Chi ha lasciato le mani nella resina?","Senti il picchio?","Pinoli. Che sorpresa.","Raschia piano, che dorme."]],
]

const STORIES := {
	"goccia":{"title":"Un minuto nell’ambra","icon":"timer-sand","tint":"d8a040","giver":"nella",
		"offer":"Nella tiene una goccia d’ambra tra due dita, come si tiene un uccellino.\n\n«Ascolta.»\n\nPioggia. Una pentola. Una donna che ride: «Nella, vieni dentro che ti bagni!» E poi passi piccoli, di corsa.\n\n«È la mamma. Io avevo due anni, non me la ricordo.» Ti mostra una crepa sottile. «Perde. Ieri si sentiva anche la canzone. Se finisce, è finita davvero.»",
		"yes":"Cerco da dove è caduta","steps":[
			{"help":"La goccia si è crepata perché il suo pino soffre. Nel bosco, verso ponente, altre gocce sono cadute: guarda che cosa è successo.","travel":"Cerca le altre gocce cadute",
				"seek":[[Vector2(-96.,14.),"Ascolta","Una goccia rotta, vuota • Attorno, impronte sottili come aghi"],[Vector2(-108.,2.),"Ascolta","Una goccia bucata, come un uovo bevuto • Dentro resta mezza parola: «ti vo»"],[Vector2(-92.,-8.),"Ascolta","Una goccia intera • Un uomo dice: «Ricordami di comprare il sale» • Questa nessuno l’ha voluta"]],
				"won":"Qualcosa beve i minuti belli e lascia quelli del sale • Ha il nido poco più su"},
			{"help":"Chi beve i minuti torna sempre allo stesso pino. Avvicinati e fatti sentire felice: arriverà.","travel":"Aspetta al pino dei minuti",
				"at":Vector2(-96.,-14.),"from":Vector2(-93.,-10.),"verb":"Pensa a un giorno felice","call":"Uno sciame scende lungo il tronco • «Bello, questo. Dammelo.»","pitch":1.2,
				"fight":[[[Foe.PREY,Vector2.ZERO,"Chi beve i minuti",Beast.MOTHER,1],[Foe.PREY,Vector2(2.6,1.),"Falena di resina",Beast.STRIGE]]],"won":"Lo sciame si scioglie in minuti che non sono tuoi • Una pioggia, una canzone, una risata"},
			{"help":"La canzone è tornata nella goccia, ma la crepa resta. Nella deve decidere, e vuole un consiglio.","who":"nella",
				"say":"La goccia è calda. Si sente tutto, anche la canzone.\n\n«Tosca dice che si può chiudere con altra resina» dice Nella. «Così la sento quando voglio, per sempre. Però la sento soltanto.»\n\nGira la goccia contro la luce. «Oppure si rompe. E allora il minuto succede. Uno solo. Ma succede.»",
				"choices":[{"row":"«Chiudila. Un per sempre non si butta»","fx":{"mark":["minuto_chiuso"],"love":7},"then":"Tosca scalda la resina, Nella tiene ferma la goccia. Una pennellata, due. La crepa sparisce.\n\nNella la porta all’orecchio. Ride nel punto in cui ride sua madre.\n\n«Ridiamo uguale» dice. «Non me l’aveva detto nessuno.»"},
					{"row":"«Rompila. È tuo, vallo a prendere»","fx":{"mark":["minuto_vissuto"],"love":6,"fame":1},"then":"Un colpo secco, col manico del raschietto.\n\nPiove. Solo davanti alla casa di Zita, una pioggia grossa e tiepida. Sulla porta c’è una donna col mestolo in mano: «Nella, vieni dentro che ti bagni!»\n\nNella corre. Ha dodici anni, e per un minuto pesa come una di due.\n\nPoi smette di piovere. Nella è bagnata fradicia, e non ha nessuna intenzione di asciugarsi."}]},
			{"help":"Zita ha messo a scaldare la zuppa, quella di pinoli.","who":"zita",
				"say":[["+minuto_chiuso","«Era mia figlia» dice Zita, mescolando. «Quella che ride. Nella non lo sa che la sento anch’io, quando la appoggia al tavolo.» Mescola ancora. «Non dirglielo. Così la appoggia spesso.»"],"«Mi ha chiesto il mestolo» dice Zita. «Quello che teneva in mano lei. Era questo.» Lo guarda. «Ce l’avevo in mano da dieci anni e pensavo che fosse un mestolo.»"],
				"yes":"Una scodella, grazie","end":[50,3,8,true]},
		]},
	"segheria":{"title":"Anni a buon prezzo","icon":"axe","tint":"c08a3a","giver":"orso",
		"offer":[["held","Orso si guarda intorno, poi parla così piano che devi chinarti.\n\n«Anselmo. Segava legna, come tutti. Un giorno taglia un pino di trecento anni e la polvere gli va in faccia. La mattina dopo, niente rughe.»\n\n«Adesso cerca solo i vecchi. Gli anni buoni li respira lui. Quelli amari li lascia nelle assi, e le vende. Berto ci si è seduto cinque minuti.»\n\nBerto, laggiù, si pettina la barba.\n\n«Nove anni, ha» dice Orso. E per la prima volta alza la voce. «NOVE.»"],"«Non canta più» sussurra Orso. «Stamattina ho detto “finalmente”. Ad alta voce. Mi hanno sentito in tre.» Arrossisce. «Sei stato tu?»"],
		"yes":"Vado alla Segheria","steps":[
			{"help":"Dalla strada, prima della casa di Bastiano, si vede la Segheria tra i pini.","travel":"Osserva la Segheria da lontano","skip":"calm",
				"read":[Vector2(-41.,1.),"Osserva"],"head":"La Segheria degli Anni",
				"say":"Tre lame verticali, alte come porte, e uno spiazzo coperto di segatura. La segatura si muove appena, come se respirasse.\n\nAnselmo ha una faccia da ragazzo e le mani di un vecchio. Quando pianta l’ascia nel ceppo, ci resta. Quando fa rotolare i tronchi, invece, è meglio stargli addosso.\n\nI suoi segantini hanno i capelli bianchi. Il più anziano avrà vent’anni.",
				"yes":"Ho visto abbastanza","fx":{"reveal":[Vector2(-44,-17),30.]}},
			{"help":[["+pigna","Hai la pigna del pino più vecchio. Seminala nella segatura, al margine della Segheria: ha trecento anni di voglia di crescere."],"Tre strade: batti Anselmo; spezza le tre lame, e metà dei suoi andrà a casa; oppure rispondi con un pino. Il più vecchio di tutti sta dalle parti della Vedetta, a ponente, e quest’anno ha fatto una pigna sola."],
				"travel":"Ferma la Segheria a modo tuo","skip":"calm",
				"ways":[[Vector2(-126.,4.),"Raccogli la pigna","-pigna",{"mark":["pigna"],"sound":"coins"},"Pesa come una testa di bambino • Da vicino, dentro, si sente russare"],
					[Vector2(-56.,-9.6),"Semina la pigna","+pigna",{"free":"pino_cresciuto","mark":["anselmo_vecchio"],"sound":"gush","pitch":.4},"Un buco nella segatura, col tacco. La pigna ci scivola dentro come in un letto.\n\nPer un momento niente. Poi la terra tira il fiato.\n\nIl pino sale tutto insieme, trecento anni in un minuto: solleva una lama, poi l’altra, le piega come forchette, e apre i rami sopra lo spiazzo. Piove una polvere d’oro.\n\nI segantini si guardano. Qualcuno si tocca i capelli: castani.\n\nAnselmo starnutisce. A ogni starnuto prende vent’anni. Al sesto è un vecchietto curvo, con l’aria sollevata.\n\n«Che stanchezza» dice. «Centoquattordici anni che non mi siedo.»"]],
				"won":"La lama non canta più • Torna da Orso"},
			{"help":"Goccialenta è troppo silenziosa: aspettano tutti che parli Orso. È alla porta di levante.","who":"orso",
				"say":[["+pino_cresciuto","«Con una pigna» dice Orso. Ci pensa. Gli trema la barba. Poi ride: una risata enorme, che fa scappare un gufo e felice Delfina."],["+affamati","«Sei segantini sono passati di qui, uno in lacrime» dice Orso. «Voleva sapere quanti anni ha. Gli ho detto: quelli che vuoi, ricomincia.»"],"«L’hai buttato giù» dice Orso. «Dentro aveva solo segatura. Tosca l’ha spazzato ai piedi di un pino.» Annuisce. «È cresciuto un dito.»"],
				"yes":"E Berto?","then":"Berto è in mezzo alla piazza, con un secchio d’acqua per specchio. Si tira la barba. La barba viene via, tutta intera, come un cappello.\n\nSotto c’è una faccia di nove anni, molto offesa.\n\n«Mi ci ero abituato» dice.\n\nTosca non dice niente. Lo prende in braccio, che ormai è grande, e non lo mette giù fino a sera.","bye":"Nove e mezzo, prego","end":[70,5,10,true]},
		]},
	"picchio":{"title":"Il picchio conta uno in più","icon":"feather","tint":"8a9a6a","giver":"ilario",
		"offer":"Ilario tiene una tavoletta piena di tacche.\n\n«Ogni mattina il picchio fa l’appello. Un colpo a testa. Siamo in trentuno, e lui batte trentuno. Quando è morta mia moglie ha battuto uno di meno, e io l’ho saputo prima di svegliarmi del tutto.»\n\nAbbassa la voce. «Dall’inverno scorso ne batte trentadue.»\n\nPassa Abele con due secchi, saluta, sorride. Ilario ricambia.\n\n«Ho contato i letti, i cucchiai e le scarpe» sussurra. «Uno di noi non è uno di noi. E io vorrei saperlo prima che lo sappia lui.»",
		"yes":"Vediamo chi conta","steps":[
			{"help":"L’inverno scorso, prima del trentaduesimo colpo, qualcosa è cambiato nel bosco. Cerca a nord della strada.","travel":"Cerca che cosa è cambiato d’inverno",
				"seek":[[Vector2(-84.,-9.),"Osserva","Una buca tonda, larga come un pino • Le radici non sono spezzate: sono sfilate, una per una"],[Vector2(-76.,-10.),"Osserva","Impronte di piedi nudi che partono dalla buca • Le prime sono storte. Alla decima ha imparato"],[Vector2(-68.,-14.),"Osserva","Una giacca vecchia su un ramo, con un biglietto: «Per chi ha freddo» • Dentro la tasca, aghi di pino"]],
				"won":"Un pino ha sentito freddo, o forse compagnia • E si è alzato"},
			{"help":"I tre tronchi cavi rispondono al picchio. Battili come lui: prima il basso, poi il mezzano, per ultimo l’alto.","travel":"Batti sui tre tronchi cavi",
				"puzzle":[[Vector2(-98.,18.),"Batti sul tronco alto","Il tronco alto risponde chiaro, da lontano"],[Vector2(-104.,10.4),"Batti sul tronco mezzano","Il tronco mezzano risponde pieno"],[Vector2(-112.,14.),"Batti sul tronco basso","Il tronco basso risponde cupo, da sotto"]],"order":[2,1,0],"sound":"bell",
				"hint":"Come cresce un albero: basso, mezzano, alto.","lost":"Il bosco tace, un po’ offeso • Ricomincia","won":"Il picchio si ferma • Al suo posto risponde qualcuno che non ammette sbagli nei conti"},
			{"help":"È l’Appello: vuole che tornino i numeri, togliendo chi avanza. I colpi gli passano attraverso: interrompilo con 3, o spezzalo con due crepe.","travel":"Rispondi all’Appello",
				"at":Vector2(-106.,16.),"from":Vector2(-104.,12.),"verb":"Rispondi «presente»","call":"L’Appello • «Trentuno. TRENTUNO. Chi è di troppo faccia un passo avanti.»","pitch":.5,
				"fight":[[[Foe.ECHO,Vector2.ZERO,"L’Appello",Beast.WEEPER,1]]],"won":"L’Appello perde il conto • Il picchio, dopo un po’, ricomincia: trentadue"},
			{"help":"Abele è ai tini, a guardare la luce. Ilario ti ha detto: «Decidi tu. Io gli voglio bene, non sono obiettivo».","who":"abele",
				"say":"«Hai sentito il picchio?» ti chiede Abele. «Mi fa sempre un effetto. Come quando ti chiamano da un’altra stanza.»\n\nSi guarda le mani. Sono grandi, ruvide, e profumano.\n\n«Io, prima dell’inverno, non mi ricordo niente. Ricordo che stavo fermo. E che dal paese veniva un odore di zuppa, e gente che rideva.» Sorride. «Avevo una voglia, di venire a vedere.»",
				"choices":[{"row":"«Eri un pino, Abele»","fx":{"mark":["abele_sa"],"love":7,"fame":1},"then":"Abele ci pensa a lungo. Un pino ha il tempo di pensare.\n\n«Ah» dice infine. «Ecco perché non mi va di potare.»\n\nPoi guarda il bosco, guarda il tavolo apparecchiato. «E posso restare? Anche così?»\n\nIlario, da dietro il tino, si soffia il naso e batte tre colpi sul legno. Presente."},
					{"row":"«Ti hanno contato. Sei dei nostri»","fx":{"mark":["abele_tace"],"love":7,"tonics":1},"then":"«Contato?» Abele si illumina, letteralmente: da una crepa della manica esce un ago verde, nuovo.\n\n«Trentadue» dici.\n\nLui se lo ripete, piano, come un nome. Poi va a prendere altri due secchi.\n\nIlario incide una tacca sulla tavoletta. Più profonda delle altre."}]},
			{"help":"Ilario ha apparecchiato. Per la prima volta ha contato i cucchiai senza paura.","who":"ilario",
				"say":[["+abele_sa","«Mangia in piedi» dice Ilario, indicando Abele, coi piedi nella terra e la scodella in mano. «Dice che da seduto si sente un mobile.»\n\nRide, poi smette. «Trentadue» dice. «Mia moglie avrebbe fatto la torta.»"],"«Non sospetta niente» bisbiglia Ilario. Abele, dall’altra parte del tavolo, sta bevendo l’acqua coi piedi nel secchio. «Assolutamente niente.»\n\nTi passa il pane. «Certe cose, in un paese, si sanno tutti e non si dicono. Si chiama educazione.»"],
				"yes":"Trentadue, giusto","end":[60,5,9,true]},
		]},
	"ritorno_pineta":{"title":"La lama canta ancora","icon":"axe","tint":"a03a2a","giver":"","forced":true,
		"steps":[{"help":"Alla Segheria hanno rimesso le lame. Fermale prima che arrivino al pino di Berto.","travel":"Riprendi la Segheria","ways":[],"won":""}]},
}
