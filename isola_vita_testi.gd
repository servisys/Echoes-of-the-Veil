extends RefCounted

# The people of Rimasciutta, who drowned with the island and came up with it,
# and the stories they give. See contrada_gente.gd and contrada_storie.gd;
# enemies and places are in isola_vita.gd.
const Beast = preload("res://branco.gd")
const Foe = preload("res://valbruma_foe.gd")
const FEAR := ["In casa! E chiudete le fessure!","Non respirate! Ah no, respirate!","I panni! Salvate i panni!","Non ci torno, là sotto!"]
const SPOTS := {
	"fuoco":[Vector2(-49.4,-6.6),2.8,false],"fuoco due":[Vector2(-53.2,-3.6),-1.4,false],"fuoco tre":[Vector2(-49.8,-1.2),.2,false],
	"strizza":[Vector2(-45.2,5.8),0.,false],"strizza due":[Vector2(-43.,1.4),2.8,false],"banco":[Vector2(-36.8,3.4),-1.7,false],
	"porta levante":[Vector2(-28.6,-2.),-1.6,false],"porta nord":[Vector2(-44.6,-20.4),0.,false],"porta sud":[Vector2(-57.4,11.6),3.1,false],
	"tinozza":[Vector2(-58.6,-3.2),1.4,false],"campanelle":[Vector2(-55.8,9.),-2.6,false],"barca":[Vector2(-67.,4.),1.6,false],
	"barile":[Vector2(-55.4,-9.),2.,false],"panche":[Vector2(-46.2,-10.),-.4,false],"panche due":[Vector2(-45.8,-13.),2.8,false],"riva":[Vector2(-68.6,-6.),1.6,false],
	"casa cesira":[Vector2(-57.2,-6.9),0.,true],"casa guardie":[Vector2(-51.4,-11.7),0.,true],"casa eufemia":[Vector2(-43.,-10.),0.,true],"casa narciso":[Vector2(-58.4,2.6),0.,true],"casa elide":[Vector2(-50.,6.7),0.,true],
	"classe":[Vector2(50.,-11.),3.1,false],"sentiero":[Vector2(2.,-37.4),1.4,false],
}
const CORNERS := [Vector2(-34.,-3.),Vector2(-39.,-3.4),Vector2(-43.,-3.6),Vector2(-46.4,-6.2),Vector2(-48.4,-9.),Vector2(-54.6,-6.),Vector2(-55.8,-1.),Vector2(-52.6,2.4),Vector2(-47.4,2.8),Vector2(-55.,5.6),Vector2(-63.,0.),Vector2(-65.4,-4.),Vector2(-47.,-14.4),Vector2(-46.,-17.6),Vector2(-41.,1.),Vector2(-38.,-8.),Vector2(-61.,10.4)]
const FOLK := {
	"cesira":["Cesira","Strizza chi ne ha bisogno","mira",Color(.55,.72,.7),Color("8a8078"),1.02,[[6.,"strizza"],[13.,"fuoco"],[14.5,"strizza"],[22.,"casa cesira"]]],
	"nestore":["Nestore","Guardia, sgocciola","smith",Color(.35,.45,.5),Color("3a3a3a"),1.07,[[6.,"porta levante"],[13.,"fuoco due"],[14.,"porta levante"],[21.,"porta nord"],[3.,"casa guardie"]]],
	"osvalda":["Osvalda","Guardia, asciutta da martedì","mira",Color(.5,.42,.36),Color("a05a34"),1.05,[[7.,"porta nord"],[12.5,"fuoco"],[13.5,"porta sud"],[20.,"porta levante"],[2.,"casa guardie"]]],
	"damiano":["Damiano","Tonici in acqua dolce","smith",Color(.45,.6,.45),Color("6a5a4a"),1.,[[8.,"banco"],[13.,"fuoco tre"],[14.5,"banco"],[21.,"casa elide"]]],
	"fiorenza":["Nonna Fiorenza","Impara a nuotare","mira",Color(.7,.55,.65),Color("e4e0da"),.93,[[7.,"tinozza"],[12.,"fuoco tre"],[14.,"tinozza"],[20.,"casa cesira"]]],
	"santo":["Santo","Nove anni, trattiene il fiato","smith",Color(.75,.65,.4),Color("4a3626"),.74,[[8.,"barile"],[12.,"fuoco due"],[14.,"riva"],[17.,"barile"],[20.5,"casa cesira"]]],
	"elide":["Elide","Accorda le campane","mira",Color(.4,.5,.68),Color("bfc4c8"),.99,[[7.5,"campanelle"],[13.,"fuoco"],[14.5,"campanelle"],[21.5,"casa elide"]]],
	"eufemia":["Eufemia","Maestra, una classe di sedie","mira",Color(.62,.38,.34),Color("5a4638"),1.01,[[8.,"panche"],[13.,"fuoco due"],[15.,"panche"],[21.,"casa eufemia"]]],
	"narciso":["Narciso","Pescatore, non pesca","smith",Color(.4,.52,.6),Color("8f8a80"),1.03,[[6.,"barca"],[12.5,"fuoco tre"],[14.,"barca"],[21.,"casa narciso"]]],
	"lisandro":["Lisandro","Era stato promosso","smith",Color(.7,.62,.5),Color("2e2622"),1.04,[[7.,"strizza due"],[13.,"fuoco due"],[14.5,"panche due"],[21.,"casa narciso"]]],
	"scalza":["Una donna con le scarpe in mano","Non vuole bagnarle","mira",Color(.55,.5,.6),Color("6a6460"),1.,[[0.,"sentiero"]]],
}
const GUARDS := ["nestore","osvalda"]
const THERE := {"lisandro":"calm","scalza":"@scalza"}
const CALLED := [["eufemia","built day","classe"]]
const MEET := {"cesira":"strizza","nestore":"porta levante","osvalda":"porta nord","damiano":"banco","fiorenza":"tinozza","santo":"barile","elide":"campanelle","eufemia":"panche","narciso":"barca","lisandro":"strizza due"}
const SERVICES := {
	"cesira":[["rest"]],
	"damiano":[["tonic",12],["brew"]],
	"narciso":[["gift",30,"Narciso tira la lenza. In fondo non c’è l’amo: c’è un fagotto legato con un nodo da marinaio.\n\n«Cent’anni sul fondo e nessuno ha allentato il nodo. L’ho fatto io, da vivo. Era per uno che doveva tornare a prenderlo.» Ti guarda le scarpe. «Tu torni sempre. Va bene uguale.»"]],
	"scalza":[["alms"]],
}
const HELLO := {
	"cesira":["«Braccia in alto. No? Allora sei asciutto. Scusa, è l’abitudine: qui strizzo tutti la mattina, prima gli anziani.»","«Due mollette per le orecchie, una per il naso. Al sole ci vuole un’ora. Mio marito ce ne metteva tre, era spugnoso.»"],
	"nestore":["Una goccia gli cade dal naso. Poi un’altra. «Chi va… là. Scusa. È cent’anni che finisco le frasi con una bolla.»","«Faccio la guardia al lago. Se torna su, lo dico a tutti. Se siamo già sotto, vuol dire che l’ho detto tardi.»"],
	"osvalda":["«Asciutta da martedì.» Bussa sul palo della lancia. «Da martedì! Tocca. Senti? Polvere. Mi viene da piangere, ma mi trattengo.»","«Là a levante c’è la Scuola. Ci è andato mio fratello. Adesso sa fare tutto. Gli ho chiesto di accendere un fuoco e mi ha spiegato la storia del fuoco.»"],
	"damiano":["«Tonico in acqua dolce. In acqua di lago no: quella la conosco. Ci sono stato dentro.»","«Per la tosse, questo. Per le bolle, quest’altro. Per i pesci in tasca, bisogna parlarci.»"],
	"fiorenza":["Fa bracciate lente nella tinozza, col cappello in testa. «Sono annegata a ottantun anni perché non sapevo nuotare. Non mi freghi due volte.»","«Oggi sono arrivata da qui a lì.» Indica l’altro bordo. «È un metro. Ma controcorrente.»"],
	"santo":["Ha le guance gonfie. Alza un dito: aspetta. Poi due. Poi fa «puah!» «Novantaquattro! Ieri novantadue.»","«So stare senza respirare più di tutti. Più di tutti quelli vivi, dico.»"],
	"elide":["Fa suonare una campanella e chiude gli occhi. «Senti dopo? No, non il suono. Dopo.»","«Le campane le accordano tutti. Io accordo il silenzio fra una e l’altra. È più difficile, si stona subito.»"],
	"eufemia":["Davanti ha sei sedie vuote, e parla lo stesso. «…e questo è il verbo tornare. Io torno, tu torni. Qualcuno torni, per piacere.»","«I miei li ha presi la Scuola. Lì in un giorno impari tutto. Da me in un anno impari a leggere. Male. Ma poi ti resta.»"],
	"narciso":["«Pescare? No. Lì sotto li ho conosciuti. La trota grande ha due figli.»","«Butto la lenza e parliamo. Loro tirano una volta per sì, due per no. Tre vuol dire che ho il sedere sull’amo.»"],
	"lisandro":["«Sapevo il greco, la scherma, il contrappunto. Poi hai chiuso la Scuola e mi è rimasta una cosa sola: impaglio sedie. Che sollievo! Guarda che pollici.»","«Il diploma l’ho usato per accendere il fuoco. Acceso alla prima. Ecco a cosa serviva.»"],
	"scalza":["«Le ho comprate il giorno prima dell’acqua. Mai messe. Appena smette di essere bagnato dappertutto, le provo.»"],
}
const SHORT := ["santo","scalza"]
const TRADE := {"warlock":"«Il tuo socio di sotto conosce il nostro lago? Chiedigli se ha visto un mestolo.»","ladro":"«Passi leggeri, tu. Peccato: qui le pozze ti fanno la spia.»","bardo":"«Canta, canta. Sott’acqua le canzoni si sentono solo dalla parte sbagliata.»","ranger":"«Le tue frecce, tienile lontane dalle anatre di Nives. È l’unica cosa per cui l’ho vista arrabbiarsi.»","negromante":"«Ti risparmio la fatica: siamo già tornati da soli.»","druido":"«Dietro di te è spuntata una canna. Ce la lasci? Ci facciamo una molletta.»","chierico":"«Acqua benedetta? No, grazie. Di acqua siamo a posto.»","emomante":"«Prendine pure, ma è annacquato.»"}
const ORIGIN := ["«Sei di terraferma da sempre. Si vede: non ti giri quando piove.»","«Un elfo! Gli alberi qui sono tutti storti, chiedi scusa da parte nostra.»","«I nani non galleggiano. Lo dico con rispetto: ne ho uno, sotto casa, che ancora cammina.»","«Pelo folto! Tu ci metti due giorni ad asciugare. Prendi la corda al sole.»","«Freddo anche tu? Allora sei di famiglia. Siediti, ma non troppo vicino al fuoco.»"]
const CAMP := [
	"«Oltre il cerchio, a levante, c’è la Scuola dell’Ottavo. Entri fabbro, esci promosso. Sai fare tutto, dice il foglio. Poi ti danno in mano un martello e chiedi da che parte si mangia.»",
	"«I registri sono in pezzi. Stanotte tre promossi hanno bussato qui: non sapevano più il greco, e piangevano di gioia.»",
	"«La Scuola è chiusa. Ieri un fabbro ha storto un chiodo e l’abbiamo applaudito.»",
	"«Eufemia ha preso la lavagna grande. Prima lezione: si può non sapere. Prospero ha alzato la mano e ha chiesto se era sicura.»",
	"«La campanella. Di nuovo. Tenete stretto quello che sapete fare.»",
]
const NEWS := [
	["+respira","«Santo respira! Non tanto. Ma lo fa senza contare.»"],
	["+madre_salita","«C’è una donna nuova, sulla riva. Bagnata fradicia. Santo le tiene la mano, e lei ogni tanto gli sistema i capelli senza sapere perché.»"],
	["+settimo_posto","«Adesso le campane fanno sette. All’ultima non suona niente, ma si capisce lo stesso.»"],
	["+silenzio_aperto","«Dopo il sesto rintocco c’è un silenzio largo così. Ci si può mettere dentro un nome. Io ci ho messo il mio gatto.»"],
	["mare.free","«Dicono che nel mare senza acqua una nave è partita. Senza acqua! E noi che ci siamo fatti fregare da un lago.»"],
	["valbruma.free","«A Valbruma il vino costa di nuovo caro. Buon segno: vuol dire che è di qualcuno.»"],
	["alba.free","«Quelli dell’Alba hanno di nuovo i minuti. A noi ne hanno mandati dieci, per asciugare meglio.»"],
]
const BARKS := [
	["santo","@santo",["Ha ritirato il sasso!"]],
	["santo","",["…ottantasette, ottantotto…","Mmmmh!","Puah!"]],
	["*","@rintocchi",["Fermi, al settimo!","Conta con me: uno, due…","Non muoverti dopo il sei!"]],
	["guards","again",["Hanno riaperto le iscrizioni.","Se ti offrono un diploma, scappa."]],
	["guards","",["Tutto… blub… tranquillo.","Il lago è dove l’abbiamo lasciato.","Chi va là? Sei asciutto?"]],
	["*","night",["Di notte sgocciolo di più.","Ritirate i panni!"]],
	["*","built",["Oggi ho imparato una cosa. Una!","Prospero ha preso sei. È svenuto."]],
	["*","free",["So fare solo le ceste. Che bello.","Chi ha visto la mia molletta?"]],
	["*","",["Oggi c’è vento. Si asciuga!","Non ti appoggiare, tingo.","Hai un asciugamano?","Senti che croccante, questa manica."]],
]

const STORIES := {
	"fiato":{"title":"Il fiato di Santo","icon":"water","tint":"7ab8c8","giver":"santo",
		"offer":"Santo ha le guance gonfie e gli occhi di fuori. Conti con lui. Arrivate a novantasei.\n\n«Puah!» Si asciuga la bocca. «Quando è venuta l’acqua, mamma mi ha messo in alto e ha detto: trattieni il fiato finché non torno.» Lo dice come si dice un orario. «Allora io lo trattengo. Però ogni tanto scappa.»\n\nGuarda il lago.\n\n«Non è che se respiro lei pensa che non l’ho aspettata?»",
		"yes":"Cerco tua madre","steps":[
			{"help":"La madre di Santo è scesa nell’acqua per tornare indietro a prendere qualcosa. Cerca lungo il sentiero a nord quello che il lago ha lasciato.","travel":"Cerca le tracce lungo il sentiero a nord",
				"seek":[[Vector2(-38.,-25.),"Osserva","Un fazzoletto annodato a un ramo basso • Il nodo è fatto con una mano sola"],[Vector2(-20.,-42.),"Osserva","Un pettine da bambino. Due denti rotti, incastrato fra le pietre • Era sceso con lei, o era quello che cercava"],[Vector2(12.,-43.),"Osserva","Impronte bagnate che entrano nel lago, e non si asciugano mai • Le ultime sono girate verso riva"]],
				"won":"È tornata indietro per un pettine • E da allora sta ancora tornando"},
			{"help":"Le impronte finiscono dove l’acqua è più nera. Chiamala dalla riva: chi la tiene sotto verrà su prima di lei.","travel":"Chiama dalla riva nord",
				"at":Vector2(-2.,-42.),"from":Vector2(3.,-39.),"verb":"Chiama sua madre","call":"L’acqua si apre • «Una madre? Ne abbiamo tante. Scegli.»","pitch":.45,
				"fight":[[[Foe.BLADE,Vector2(-2.,0),"Annegato",Beast.DROWNED],[Foe.BLADE,Vector2(2.,0),"Annegato",Beast.DROWNED]],[[Foe.HEAD,Vector2.ZERO,"Il Fondo",Beast.FERRYMAN,1]]],"again":"«Restituire? Il Fondo non restituisce»","won":"Il Fondo si richiude • Sotto il pelo dell’acqua c’è una donna, con gli occhi aperti"},
			{"help":"La madre di Santo è a un palmo dall’aria. Decidi tu come finisce l’attesa.","travel":"Torna alla riva nord",
				"read":[Vector2(-2.,-42.),"Chinati sull’acqua"],"reach":4.,"head":"Sotto il pelo dell’acqua",
				"say":"Ti guarda. Ha in mano un pettine che non ha più.\n\n«Ha respirato?» chiede. Le parole salgono come bolle e si aprono una per volta.\n\n«Poco» dici. «Ti aspetta.»\n\nLei chiude gli occhi. «Se salgo, non so se mi ricordo di lui. Qui sotto me lo ripeto ogni giorno: Santo, Santo. Fuori c’è rumore.» Li riapre. «Se resto, puoi dirgli che ho detto basta. Che ora può respirare. A una mamma si dà retta.»",
				"choices":[{"row":"Dalle la mano: «Vieni su»","fx":{"mark":["madre_salita"],"love":8,"sound":"gush"},"then":"Pesa come il lago. Poi, di colpo, pesa come una donna.\n\nSi siede sulle pietre e tossisce cent’anni. Ti guarda educata, come si guarda uno sconosciuto. «Dovevo prendere una cosa» dice. «Non so più quale.»\n\nHa freddo. Le dai il fazzoletto annodato al ramo. Lei lo guarda a lungo, poi, senza pensarci, comincia a rifare il nodo con una mano sola."},
					{"row":"«Gli dirò che può respirare»","fx":{"mark":["respira"],"love":7,"fame":1},"then":"Annuisce. Sorride, e il sorriso resta lì un momento, in superficie, quando lei è già più giù.\n\nTi lascia in mano il pettine. Ha due denti rotti ed è asciutto.\n\nSulla riva opposta un’anatra si sposta di lato, come per far passare qualcuno."}]},
			{"help":"Santo aspetta vicino al barile. Ha le guance gonfie.","who":"santo",
				"say":[["+madre_salita","La donna sta in piedi, dietro di te, con i capelli che gocciolano. Non sa perché è venuta.\n\nSanto si alza. Non respira. Questa volta non sta contando.\n\nLei si china e gli sposta un ciuffo dalla fronte. «Sei tutto spettinato» dice. Poi si guarda la mano, sorpresa.\n\n«Puah» fa Santo, pianissimo. E poi respira, e respira, e respira."],"Gli dai il pettine. Lui lo gira. Conta i denti. «È il mio» dice.\n\n«Ha detto che può bastare. Che sei stato bravo.»\n\nCi pensa. Le guance si sgonfiano piano. L’aria entra, esce, entra. Fa una faccia strana.\n\n«È facile» dice. «Non finisce mai.»\n\nTi si siede vicino. Rimanete così, a respirare, un bel pezzo."],
				"yes":"Bravo, Santo","end":[60,5,9,true]},
		]},
	"scuola":{"title":"Promossi","icon":"book-open-variant","tint":"c0a050","giver":"eufemia",
		"offer":[["held","Eufemia raccoglie un gessetto da terra e lo rimette al suo posto. Davanti a lei, sei sedie.\n\n«Li ha presi la Scuola. Prospero, si chiama, ma si fa chiamare l’Ottavo. Dice: sei maestri, un settimo, e poi io. Insegna tutti i mestieri in una mattina.»\n\n«E ci riesce?»\n\n«Oh, sì. Solo che per far posto butta via quello che c’era. Entra un cestaio, esce uno che sa parlare di ceste.» Conta le sedie, come se una potesse essersi riempita. «Sai chi lo ha promosso, lui? Nessuno. È per questo che promuove tutti.»"],"«Ho sentito la campanella fermarsi» dice Eufemia. «E poi, stamattina, un fabbro è passato di qui e ha detto una parolaccia da fabbro. Una vera. Con un martello in mano.»\n\nSi soffia il naso. «Siediti. Raccontami. In ordine, col verbo.»"],
		"yes":"Vado a chiudere la Scuola","steps":[
			{"help":"Dal collo di terra, oltre il cerchio dei Sei, si vede la Scuola senza entrare in classe.","travel":"Osserva la Scuola da lontano","skip":"calm",
				"read":[Vector2(26.,-6.),"Osserva"],"head":"La Scuola dell’Ottavo",
				"say":"Banchi in fila all’aperto, e una lavagna grande come una casa. Ci sono scritti sopra tutti i mestieri del mondo, uno sull’altro, finché non si legge più niente.\n\nIl Maestro cammina davanti alla lavagna con una bacchetta. Quando la cala su un banco, resta incastrata nel legno: in quel momento non può fare altro. Quando chiama tutti all’interrogazione, invece, si salva soltanto chi gli sta vicino.\n\nGli allievi ripetono a voce alta. Ogni tanto uno si guarda le mani, come se gli ricordassero qualcosa.",
				"yes":"Ho visto abbastanza","fx":{"reveal":[Vector2(50,-9),30.]}},
			{"help":[["+pagella","Hai la vecchia pagella di Prospero. Portala alla cattedra all’ingresso della Scuola, a ponente dei banchi, e fai l’appello: tutti i nomi, anche il suo."],"Tre strade: batti il Maestro; strappa i tre registri, e metà degli allievi si ricorderà del proprio mestiere; oppure rimandalo a sedere. Anche lui è stato allievo dei Sei: la sua pagella dev’essere rimasta vicino alla loro panca, sul sentiero a nord."],
				"travel":"Chiudi la Scuola a modo tuo","skip":"calm",
				"ways":[[Vector2(-11.,-35.),"Raccogli la pagella","-pagella",{"mark":["pagella"],"sound":"cloth"},"Una pagella, asciutta per miracolo • Sei voti, sei zeri. E sotto, sei calligrafie diverse: «Torni domani.»"],
					[Vector2(37.,-4.6),"Fai l’appello","+pagella",{"free":"appello","mark":["prospero_seduto"],"sound":"bell","pitch":1.2},"Apri il foglio e leggi a voce alta. Prima i nomi degli altri, quelli sotto i diplomi. Uno dopo l’altro si fermano. «Presente.» «Presente.» Una voce da carpentiere, una da balia, una da cestaio.\n\nPoi leggi l’ultimo.\n\n«Prospero.»\n\nIl Maestro si volta. Ha la bacchetta alzata. Non è una domanda che si aspettava.\n\n«Aldric, zero. Isaura, zero…» leggi. «Torni domani. Torni domani. Torni domani.» Sei volte.\n\n«Non ci sono tornato» dice piano. «Mi vergognavo.»\n\nPoi posa la bacchetta, cerca un banco libero, in prima fila, ci si siede a fatica con le ginocchia che non ci stanno. Alza la mano.\n\n«Presente.»"]],
				"won":"La campanella suona una volta sola • Torna da Eufemia"},
			{"help":"A Rimasciutta c’è chi riprova a fare quello che sapeva fare. Eufemia è alle sue sedie.","who":"eufemia",
				"say":[["+appello","«È venuto» dice Eufemia. «Prospero. Alle otto, col grembiule. Si è seduto e mi ha chiesto se poteva cominciare dall’inizio.» Le trema un poco il gesso. «Gli ho chiesto cosa sapeva fare. Ha detto: niente. Gli ho dato un bel voto.»"],["+affamati","«Sono tornati in tre, dalla parte dell’acqua, coi registri strappati nelle tasche» dice Eufemia. «Uno ha guardato la sedia rotta e, senza dire niente, l’ha aggiustata. Era lui, il falegname. L’avevo dimenticato anch’io.»"],"«L’ho visto cadere, da lontano» dice Eufemia. «Si è portato le mani alla testa, come se gli uscisse tutto. Greco, scherma, contrappunto.» Raccoglie un gessetto. «È rimasto lui. Era piccolo. Mi è dispiaciuto, sai? A nessuno piace vedere uno che non è tornato domani.»"],
				"yes":"E le sedie?","then":"Le conta di nuovo. Sei. Poi sette, perché una ha le zampe nuove e viene da un’altra casa.\n\nSopra ci sono: un fabbro, due sorelle che fanno ceste, un ragazzo che non ha ancora deciso, e un uomo coi pollici da impagliatore.\n\n«Verbo tornare» dice Eufemia, e le si rompe la voce. «Io torno. Tu torni. Loro…»\n\n«Tornano» dicono tutti.","bye":"Giustificato","end":[70,5,10,true]},
		]},
	"silenzio":{"title":"Dopo il sesto rintocco","icon":"cross-celtic","tint":"8f8ac0","giver":"elide",
		"offer":"Elide batte sei campanelle, una dopo l’altra. Poi alza la mano e aspetta.\n\n«Ecco» sussurra.\n\nNon hai sentito niente.\n\n«Appunto. Dopo il sesto c’è un buco. Lungo quanto un rintocco, preciso. L’acqua, quando suonano le campane grandi, lì dentro si ferma. Anche le anatre.» Si avvicina. «Cent’anni che lo ascolto, dal fondo. Prima era vuoto. Da quando hai parlato con il Settimo, invece… qualcuno, lì dentro, bussa.»",
		"yes":"Vado ad ascoltare","steps":[
			{"help":"Il silenzio lascia un’eco nelle pietre che erano sotto. Ascolta tre massi attorno all’isola, a nord e a levante.","travel":"Ascolta le pietre che erano sotto l’acqua",
				"seek":[[Vector2(-31.,-32.),"Ascolta","Sei colpi dentro la pietra, poi un fruscio • Come una manica che cerca una porta"],[Vector2(17.,-42.),"Ascolta","Sei colpi, poi un respiro trattenuto • È educato: aspetta che sia finito il sesto"],[Vector2(38.,-24.),"Ascolta","Sei colpi, poi il tuo nome • Detto da qualcuno che si stava esercitando"]],
				"won":"Chi bussa ha un turno, e nessuno glielo dà mai • Torna al cerchio dei Sei: le campane si possono suonare anche piano"},
			{"help":"Davanti al cerchio ci sono tre sassi sonori. I Sei salivano in quest’ordine: prima chi difende, poi chi ascolta, per ultimo chi cura.","travel":"Raggiungi il cerchio dei Sei",
				"puzzle":[[Vector2(-3.,-14.6),"Batti il sasso di chi cura","Un suono caldo, un po’ medico"],[Vector2(0.,-15.6),"Batti il sasso di chi difende","Un suono largo, che si mette davanti"],[Vector2(3.,-14.6),"Batti il sasso di chi ascolta","Un suono che finisce prima degli altri"]],"order":[1,2,0],"sound":"bell",
				"hint":"Chi difende, chi ascolta, chi cura.","lost":"Il silenzio si chiude, offeso • Ricomincia","won":"Il silenzio si apre • E dentro non c’è una persona sola"},
			{"help":"Dal silenzio escono quelli che contano al posto degli altri. Il Contatore non ha un corpo fermo: interrompilo con 3, o spezzalo con due crepe.","travel":"Affronta chi conta",
				"at":Vector2(0.,-31.),"from":Vector2(0.,-36.),"verb":"Entra nel silenzio","call":"Il Contatore • «Sei. Sono sempre stati sei. Non aggiungere.»","pitch":.5,
				"fight":[[[Foe.ECHO,Vector2.ZERO,"Il Contatore",Beast.WEEPER,1]]],"won":"Il conto si è fermato a sei virgola qualcosa • Adesso il silenzio ascolta te"},
			{"help":"Il silenzio dopo il sesto rintocco è aperto. Decidi che cosa ne sarà.","travel":"Torna all’imbocco del sentiero nord",
				"read":[Vector2(0.,-31.),"Ascolta il silenzio"],"reach":4.,"head":"Dopo il sesto rintocco",
				"say":"Dentro ci sono tutti quelli che non sono stati contati. Il mozzo che nessuno aveva segnato. La vedova arrivata dopo l’appello. Uno che dice di essere stato, per un pomeriggio, il fratello di qualcuno.\n\n«Non vogliamo un rintocco» dicono, uno alla volta, con garbo. «Fa rumore. Vorremmo solo che si sapesse che è un posto occupato.»\n\nIl lago è fermo. Le anatre anche.",
				"choices":[{"row":"Date un settimo posto a chi manca","fx":{"mark":["settimo_posto"],"love":8,"fame":1,"sound":"bell","pitch":.5},"then":"Metti una pietra accanto alle sei, un po’ più bassa. Non ci scrivi niente.\n\nQuella sera Elide suona sei volte. Poi, invece di aspettare, fa il gesto del settimo e si ferma a un dito dal bronzo.\n\nNon suona niente. Tutta l’isola, però, si toglie il cappello."},
					{"row":"Lasciate il silenzio aperto a tutti","fx":{"mark":["silenzio_aperto"],"love":7,"find":true},"then":"«Allora entri chi vuole» dici.\n\nDopo il sesto rintocco adesso c’è un silenzio un po’ più largo di prima. Nessuno ci abita: ci si passa. Fiorenza ci mette il nome di sua sorella. Nestore quello di un cane. Un’anatra, forse, il proprio.\n\nPoi tutto riprende, con mezzo secondo di ritardo che nessuno chiederà indietro."}]},
			{"help":"Elide vuole sapere com’era.","who":"elide",
				"say":[["+settimo_posto","«L’ho sentito» dice Elide. «Il niente, voglio dire. Oggi era intonato.»\n\nTi mette in mano una campanella senza batacchio. «È la migliore che ho fatto. Suonala quando manca qualcuno.»"],"«È largo!» dice Elide, felice. «Ci stanno comodi in venti. Ho provato a metterci mio marito. Ha detto: sposta il gomito.»\n\nRide, e si asciuga gli occhi con la manica bagnata, che non serve a niente."],
				"yes":"Sei, e uno","end":[60,6,9,true]},
		]},
	"ritorno_isola":{"title":"Iscrizioni aperte","icon":"book-open-variant","tint":"a03a2a","giver":"","forced":true,
		"steps":[{"help":"Un supplente ha riaperto la Scuola dell’Ottavo. Chiudila prima che a Rimasciutta qualcuno esca promosso.","travel":"Riprendi la Scuola","ways":[],"won":""}]},
}
