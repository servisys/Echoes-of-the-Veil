extends RefCounted

# The people of the living Affiorate and the stories they give. See
# contrada_gente.gd and contrada_storie.gd; enemies and places are in
# arcipelago_vita.gd.
const Beast = preload("res://branco.gd")
const Foe = preload("res://valbruma_foe.gd")
const FEAR := ["In alto! Andate in alto!","Tirate su le barche!","Dentro i bambini, dentro il pane!","Non rispondete se chiamano!"]
const SPOTS := {
	"cucina":[Vector2(-91.8,57.4),.9,false],"cucina due":[Vector2(-87.8,56.2),-.9,false],"tavolo":[Vector2(-92.4,63.2),1.9,false],"tavolo due":[Vector2(-88.6,63.8),-2.3,false],
	"barca":[Vector2(-83.,66.8),-3.1,false],"banco":[Vector2(-75.4,52.8),-1.1,false],"riva levante":[Vector2(-64.2,46.4),2.1,false],"riva ponente":[Vector2(-107.6,63.6),-1.5,false],"riva sud":[Vector2(-78.8,82.4),-.1,false],
	"vestito":[Vector2(-79.4,53.2),1.3,false],"stelle":[Vector2(-86.4,79.4),-.3,false],"panca":[Vector2(-74.8,63.4),-1.7,false],"palo":[Vector2(-81.4,57.6),-2.5,false],"ombra":[Vector2(-86.6,50.6),-.1,false],"gioco":[Vector2(-85.4,69.4),2.7,false],
	"casa azzurra":[Vector2(-89.4,46.),0.,true],"casa cucina":[Vector2(-96.8,52.6),0.,true],"casa stelle":[Vector2(-93.5,71.3),0.,true],"casa levante":[Vector2(-71.9,68.5),0.,true],"casa reti":[Vector2(-69.2,60.5),0.,true],"casa sposa":[Vector2(-80.1,45.7),0.,true],
	"trono":[Vector2(-52.4,120.6),2.6,false],"molo":[Vector2(-148.,106.),1.6,false],
}
const CORNERS := [Vector2(-78.6,59.6),Vector2(-84.2,52.6),Vector2(-89.6,67.8),Vector2(-94.4,60.),Vector2(-77.2,68.4),Vector2(-72.8,56.2),Vector2(-82.4,49.2),Vector2(-93.6,54.4),Vector2(-87.6,73.4),Vector2(-80.6,74.2),Vector2(-74.4,48.4),Vector2(-96.8,65.4),Vector2(-86.,46.6),Vector2(-79.2,64.6),Vector2(-88.,60.4),Vector2(-99.6,60.6),Vector2(-70.6,52.4)]
const FOLK := {
	"ortensia":["Ortensia","Conta le isole ogni mattina","mira",Color(.55,.5,.7),Color(1.1,1.08,1.05),1.,[[6.,"palo"],[12.5,"tavolo"],[14.,"palo"],[21.5,"casa azzurra"]]],
	"ernesta":["Ernesta","Cucina per chi c’è","mira",Color(.85,.5,.4),Color("4a322a"),1.04,[[5.5,"cucina"],[13.5,"ombra"],[15.,"cucina"],[22.5,"casa cucina"]]],
	"lucilla":["Lucilla","Guarda il mare, e il mare lo sa","mira",Color(.45,.6,.6),Color("2c2426"),1.05,[[6.,"riva levante"],[13.,"tavolo due"],[14.5,"riva sud"],[21.,"riva levante"],[3.,"casa reti"]]],
	"ulderico":["Ulderico","Guardia di ponente","smith",Color(.6,.6,.48),Color("6a4a30"),1.04,[[7.,"riva ponente"],[12.5,"cucina due"],[14.,"riva ponente"],[1.,"casa stelle"]]],
	"ilda":["Ilda","Si sposa domani, da cinque volte","mira",Color(.95,.9,.8),Color("a86a3a"),1.,[[7.5,"vestito"],[12.5,"tavolo"],[14.5,"vestito"],[21.,"cucina due"],[23.,"casa sposa"]]],
	"sandrino":["Sandrino","Lo sposo, quando arriva","smith",Color(.5,.65,.85),Color("8a6a3a"),1.01,[[8.,"barca"],[13.,"tavolo due"],[15.,"barca"],[22.,"casa levante"]]],
	"quinto":["Quinto","Vende quello che galleggia","smith",Color(.8,.55,.35),Color("3a2a22"),.98,[[8.,"banco"],[13.,"ombra"],[15.,"banco"],[21.5,"casa azzurra"]]],
	"pilu":["Pilù","Ammiraglio, sette anni","smith",Color(.95,.75,.35),Color("2a201c"),.7,[[8.,"gioco"],[11.5,"palo"],[14.,"barca"],[17.,"gioco"],[20.5,"casa cucina"]]],
	"sirio":["Sirio","Misura le stelle, e non tornano","ferry",Color(.4,.42,.65),Color("d8d4cc"),1.02,[[7.,"stelle"],[12.5,"tavolo"],[14.5,"stelle"],[4.,"casa stelle"]]],
	"amintore":["Amintore","Guardiano del Faro Vero, a riposo","ferry",Color(.75,.4,.35),Color(1.05,1.,.95),1.,[[7.,"panca"],[12.,"cucina due"],[14.5,"ombra"],[21.,"casa reti"]]],
	"rodrigo":["Re Rodrigo Primo","Sovrano di uno scoglio","smith",Color(.65,.4,.8),Color("c8b8a0"),1.03,[[0.,"trono"]]],
	"ferruccio":["Ferruccio","Naufrago, dice lui per poco","smith",Color(.6,.7,.65),Color("7a4a2a"),1.02,[[7.,"palo"],[12.,"tavolo due"],[15.,"ombra"],[21.5,"casa azzurra"]]],
	"viandante":["Una signora con l’ombrello","Asciutta in mezzo al mare","mira",Color(.35,.35,.45),Color("e0dcd4"),1.,[[0.,"molo"]]],
}
const GUARDS := ["lucilla","ulderico"]
const THERE := {"ferruccio":"calm","viandante":"@viandante"}
const CALLED := [
	["*","@bruma","cucina"],
]
const MEET := {"ortensia":"palo","ernesta":"cucina","lucilla":"riva levante","ulderico":"riva ponente","ilda":"vestito","sandrino":"barca","quinto":"banco","pilu":"gioco","sirio":"stelle","amintore":"panca","rodrigo":"trono"}
const SERVICES := {
	"ernesta":[["rest"],["brew"]],
	"quinto":[["tonic",12],["brew"]],
	"lucilla":[["gift",30,"Lucilla scava nella sabbia, sotto la terza barca, con le mani.\n\n«Qui mettiamo quello che il mare riporta e che nessuno viene a chiedere. Un anno e un giorno. Poi è di chi serve.» Tira fuori una cerata, la apre sull’erba. «Serve a te. Scegli.»"]],
	"viandante":[["alms"]],
}
const HELLO := {
	"ortensia":["«Sedici. Diciassette. …Diciassette, sì. Ieri erano diciotto, ma una era una nuvola.»","«Quando sono nata qui c’erano rocce e capre. Poi una mattina ho aperto la porta, ed ero una pescatrice.»"],
	"ernesta":["«Mangia. Quanti siete? Uno? Metto due piatti, non si sa mai chi arriva.»","«Pesce, pesce, oppure pesce. La domenica: pesce, ma con la tovaglia.»"],
	"lucilla":["«Di notte chiamano, da là. Con voci che conosci. Non si risponde. È l’unica regola.»","«Il mare qui non è cattivo. È nuovo. Come un cane di un altro.»"],
	"ulderico":["«Io controllo il ponente. Dal ponente non arriva mai niente. Me lo sono scelto.»","«Hai visto una pecora? No? Neanch’io. Volevo solo parlare un po’.»"],
	"ilda":["«Domani! Domani mi sposo.» Ci pensa. «L’ho detto anche ieri, vero?»","«Il vestito l’ho allargato, stretto, allungato. Mancano le tasche. Una sposa con le tasche, perché no.»"],
	"sandrino":["«Io a letto ci vado, giuro, sull’isola giusta. È lei che la mattina è da un’altra parte.»","«Due giorni di remi per arrivare alle mie nozze. Quando sono arrivato, le nozze erano a nord.»"],
	"quinto":["«Tutto di prima mano! Seconda, contando il mare.»","«Il tappo lo regalo. La bottiglia no.»"],
	"pilu":["«Fermo lì! Parola d’ordine!» Aspetta. «…Va be’. Era “acciuga”. Puoi passare.»","«La mia flotta è una tinozza. Però veloce.»"],
	"sirio":["«La Punta del Carro sta un dito più in là di ieri. Le stelle non si sbagliano. Quindi ci siamo mossi noi.»","«Un’isola che cammina non mi spaventa. Mi spaventa che cammini piano, come chi non vuole svegliare nessuno.»"],
	"amintore":["«Vedi quella luce a levante? Non guardarla. È bella apposta.»","«Quarant’anni ho acceso il faro per un mare che stava dall’altra parte del mondo. Arriva il mare, e mi si spegne il faro.»"],
	"rodrigo":["«Inginocchiati! Con calma, che è scivoloso.»","«Il regno è in pace. Il regno ha freddo ai piedi, ma è in pace.»"],
	"ferruccio":["«Io ho visto il porto. L’ho VISTO. C’erano le finestre accese.»","«Ernesta mi mette sempre due piatti. Ho paura di chiedere per chi è l’altro.»"],
	"viandante":["«Lei è di qui? No, nessuno è di qui, ha ragione. Che isola educata, si è spostata per farmi scendere.»"],
}
const SHORT := ["pilu","viandante"]
const TRADE := {"ladro":"«Quinto ha già contato la merce, quando ti ha visto. Con affetto.»","ranger":"«Le orme qui durano un’onda. Se riesci a seguirle, sei bravo davvero.»","mago":"«Sirio vorrebbe chiederti delle stelle. Sono tre notti che prova la domanda.»","chierico":"«C’è un sagrestano, alle Facce, che non parla con un collega da anni.»","bardo":"«Suoni ai matrimoni? Ne abbiamo uno. Sempre lo stesso.»","negromante":"«Quelli che chiamano dal mare… tu, se vuoi, puoi rispondere. Tu sai come si fa.»","paladino":"«Hai una faccia da faro. Senza offesa.»","stregone":"«Quando sei sbarcato il palo ha suonato, e non c’era marea.»","barbaro":"«Il baleniere, a nord, dice che cerca qualcosa di grosso. Fai attenzione.»","monaco":"«Rodrigo cerca un eremita di corte. Paga in conchiglie.»"}
const CAMP := [
	"«Quella luce a levante non è un porto. La accende Donna Falsaluce. Le barche la seguono, trovano la secca, e la mattina Quinto trova “merce”. Ne parla poco, di dove la trova.»",
	"«Ha perso i fuochi. Mezza banda se n’è andata a nuoto. Lei è ancora là, seduta sotto quella torre storta, con la sua lanterna.»",
	"«Stanotte buio, a levante. Un buio bellissimo. Ho dormito con la finestra aperta.»",
	"«Hanno fatto una panca, con il legno di quel faro. Lunga lunga. Ci si siede ad aspettare chi torna, e intanto si fa amicizia.»",
	"«C’è di nuovo la luce. Quella sbagliata.»",
]
const NEWS := [
	["+isole_legate","«Le corde tengono! Ilda e Sandrino si sono sposati alle undici, e alle undici e mezza erano ancora sposati nello stesso posto.»"],
	["+isole_libere","«Si sono sposati in barca, con l’isola che andava per conto suo. Gli invitati remavano. Il più bel matrimonio che ho visto, e avevo il mal di mare.»"],
	["+libera_portatrice","«Ieri la Schiena si è spostata di due campi, così, di giorno, con calma. Le abbiamo fatto ciao.»"],
	["+resta_portatrice","«Sirio dice che le stelle adesso tornano. Lo dice e poi sta zitto un po’.»"],
	["+faro_acceso","«Il Faro Vero gira. Amintore finge di avere qualcosa nell’occhio, tutte le sere, alla stessa ora.»"],
	["+regno_unito","«Il re viene a cena il giovedì. Porta il trono da casa.»"],
	["+regno_libero","«Rodrigo ha aperto un’ambasciata. È un sasso. C’è l’orario.»"],
	["+barca_salva","«Tre marinai salvi, l’altra notte, a levante. Uno ha chiesto che faro fosse. Nessuno ha avuto il coraggio di dirglielo.»"],
	["largo.+mare_vero","«Da Chiglia ci ha scritto una bambina. Vuole sapere se il mare, qui, si comporta bene.»"],
	["largo.free","«Al Largo hanno chiuso l’asta delle statue. Certi, tornati di carne, vengono fin qui a chiedere scusa al mare. O a gridargli dietro.»"],
	["alba.free","«Dalla riva dell’Alba, dicono, la mattina adesso arriva tutta intera. Anche qui si vede.»"],
]
const BARKS := [
	["pilu","@marea",["Tutti sul ponte! Il ponte è la collina!","L’acqua! La MIA acqua!"]],
	["pilu","",["Ho scoperto un’isola. È quella lì.","Tinozza a dritta!","Da grande faccio l’ammiraglio. Da piccolo pure."]],
	["*","@bruma",["Contate i bambini. Poi le isole.","Se chiamano, non siamo in casa.","Tieniti alla corda."]],
	["*","@marea",["Su, su, dove c’è erba!","I sassi suonano, muoversi!"]],
	["guards","again",["La luce. Quella sbagliata. Guardate.","Non seguite niente che brilla."]],
	["guards","",["Mare calmo. Troppo, ma calmo.","Tre vele, no: tre gabbiani.","Chi va là? …Un’onda. Scusa."]],
	["*","night",["Buonanotte, a chi c’è.","Stanotte non rispondere, eh."]],
	["*","built",["Ti siedi con noi, sulla panca?","È tornato il figlio del cordaio! A piedi!"]],
	["*","free",["Che bel buio, a levante.","Finalmente le barche passano."]],
	["*","",["Ma quello scoglio c’era, ieri?","Ho il sale nelle tasche. Nel caffè. Ovunque.","L’hai sentita anche tu, l’isola? Ha sospirato.","A me il mare piace. Ma non ditegli niente."]],
]

const STORIES := {
	"nozze":{"title":"Domani mi sposo","icon":"ring","tint":"c88a5a","giver":"ilda",
		"offer":"«Primo tentativo: Sandrino va a prendere l’anello, e la sera la sua isola è dall’altra parte della baia. Secondo: sparisce l’isola del prete. Terzo: io. Mi sono svegliata a sud.»\n\nIlda parla con gli spilli in bocca, senza rallentare.\n\n«Le isole di notte si spostano. Poco, ma basta. Mio nonno era un cordaio: diceva che un tempo le tenevano ferme con tre bitte di ferro, tre in tutto. Se le trovi, forse ci arrivo, a dirgli di sì. Nello stesso punto in cui sta lui.»",
		"yes":"Cerco le bitte","steps":[
			{"help":"Tre bitte di ferro, dell’epoca in cui le isole si tenevano legate: tutte sulla strada tra Riparo, i pini e l’isolotto a nord.","travel":"Cerca le vecchie bitte",
				"seek":[[Vector2(-54.,34.),"Libera dalla sabbia","Una testa di ferro, consumata da una corda • C’è inciso: tieni"],[Vector2(-1.,24.),"Libera dalla sabbia","La seconda, sotto un cespuglio • C’è inciso: tieni"],[Vector2(-55.,-7.),"Libera dalla sabbia","La terza è piegata, come se qualcuno avesse tirato molto • C’è inciso: lascia"]],
				"won":"Due dicono tieni, una dice lascia • E sulla sabbia c’è un cordaio che non doveva più esserci"},
			{"help":"Il vecchio cordaio è rimasto a guardia delle sue corde. Non vuole che nessuno le tocchi.","travel":"Raggiungi la lingua di sabbia",
				"at":Vector2(-28.,28.),"from":Vector2(-20.,29.),"verb":"Prendi la corda","call":"«Chi lega risponde del nodo.»","again":"«Io ne ho legate tre. Una tirava. Tirava, e io ho stretto.»","pitch":.55,
				"fight":[[[Foe.BLADE,Vector2(-2.,0),"Marinaio d’acqua",Beast.DROWNED],[Foe.BURIED,Vector2(2.,0),"Chi non sa di essere arrivato"]],[[Foe.HEAD,Vector2.ZERO,"Il Cordaio",Beast.DROWNED,1],[Foe.BURIED,Vector2(2.4,1.),"Chi non sa di essere arrivato"]]],"won":"Ti lascia la corda in mano • È asciutta, e non finisce mai"},
			{"help":"Ilda ha la corda, il vestito e lo sposo. Le manca di decidere.","who":"ilda",
				"say":"Ilda pesa la corda. Se la passa tra le dita, una volta, due.\n\n«Con questa le leghiamo. Domani, dopodomani, sempre qui. Ferme.»\n\nGuarda fuori, dove l’isola dei pini si è girata un poco, come chi cerca il lato fresco del letto.\n\n«Oppure…» Si toglie l’ultimo spillo di bocca. «Lui sa remare. Io so remare. Non l’avevo mai pensata così.»",
				"choices":[{"row":"«Legatele. Avete aspettato abbastanza.»","fx":{"mark":["isole_legate"],"love":6,"coins":40},"then":"Tirano in venti. L’isola fa un verso, basso, e si ferma.\n\nAlle undici Ilda dice sì. Lo dice forte, perché vada fino in fondo alla baia. Poi va a toccare la corda, e la trova tesa. La tocca di nuovo, più piano, come si tocca una mano."},
					{"row":"«Sposatevi in barca. Lasciatele andare.»","fx":{"mark":["isole_libere"],"love":8},"then":"Butta la corda in acqua. Tutta. Ci mette un bel po’.\n\nSi sposano a mezzogiorno in una barca con i nastri, mentre Riparo, piano piano, gli gira intorno. Alla parola «sempre» sono davanti al molo. Alla parola «sì» sono davanti ai pini."}]},
			{"help":"Sandrino, da sposato, ha una faccia diversa.","who":"sandrino",
				"say":[["+isole_legate","«Stamattina mi sono svegliato e la finestra era dove l’avevo lasciata.» Sandrino si gratta la testa. «Due anni che lo volevo.»\n\nGuarda la corda, che scricchiola.\n\n«Ogni tanto tira. Le ho detto: anche noi, eh. È il matrimonio.»"],"«Viviamo in barca. Cioè, no: abbiamo due case, una qui e una dove capita.» Sandrino ride. «Stamattina siamo passati davanti a Rodrigo. Ci ha chiesto i documenti.»\n\nAbbassa la voce. «Avevo una paura, prima, di arrivare tardi. Adesso non si può più, arrivare tardi. Capisci?»"],
				"yes":"Auguri a tutti e due","end":[90,4,8,true]},
		]},
	"fuoco":{"title":"La luce sbagliata","icon":"lighthouse-on","tint":"d08a3a","giver":"lucilla",
		"offer":[["held","«Di notte, a levante. L’hai vista?» Lucilla non indica. «Sembra un porto. Finestre, una lanterna che oscilla, ti viene voglia di toglierti gli stivali.»\n\n«Non c’è nessun porto. C’è una secca, e una donna che accende.»\n\nLa Falsaluce, la chiamano. Donna, perché una volta lo era.\n\n«Le barche ci credono. Ci credono tutte. Io le vedo girare la prua e grido, da qui. Grido ogni notte.» La voce, infatti, è rotta. «Spegnila.»"],"«Buio.» Lucilla tiene gli occhi a levante. «Sto aspettando che si riaccenda. È buio da tutta la notte. Non so chi è stato.» Finalmente ti guarda. «Ah.»"],
		"yes":"Spengo quella luce","steps":[
			{"help":"Dalla lingua di sabbia a ponente si vede tutto il Faro Falso.","travel":"Osserva il Faro Falso","skip":"calm",
				"read":[Vector2(70.,-20.),"Osserva"],"head":"Il Faro Falso",
				"say":"Una torre storta, fatta con le barche che ha affondato. Tre ceste di fuoco intorno, per fare le finestre.\n\nDonna Falsaluce tiene la lanterna a una catena. Prima la fa girare larga: vicino a lei non arriva. Poi la rovescia davanti, e l’olio prende. Poi la pesta a terra con tutte e due le mani, e la catena resta impigliata nel legno.\n\nOgni tanto si ferma e guarda verso sud-est, dove c’è un altro faro, spento. Con la faccia di chi controlla che lo sia ancora.",
				"yes":"Ho visto abbastanza","fx":{"reveal":[Vector2(112,-58),32.]}},
			{"help":[["+lente_vera","Hai la lente del Faro Vero. Rimontala, a sud-est: con quella accesa nessuno guarderà più l’altra."],"Tre strade: batti Donna Falsaluce; rovescia i tre fuochi, e metà della banda se ne andrà; oppure riaccendi il Faro Vero. Gli manca la lente: Amintore dice che l’hanno buttata tra le Facce, a nord."],
				"travel":"Spegni la luce sbagliata a modo tuo","skip":"calm",
				"ways":[[Vector2(-17.2,-110.),"Prendi la lente","-lente_vera",{"mark":["lente_vera"],"sound":"latch"},"Pesa come un bambino che dorme. Le facce di pietra, tutte insieme, sembrano guardare un po’ meno il mare e un po’ più te • Portala al Faro Vero"],
					[Vector2(153.6,94.6),"Monta la lente e accendi","+lente_vera",{"free":"faro","mark":["faro_acceso"],"sound":"gush","pitch":.6},"Il primo giro passa sulla baia e non succede niente.\n\nAl secondo, una barca che andava a levante si ferma. Resta lì, a metà, come uno che ha sentito chiamare da due porte.\n\nPoi gira.\n\nDall’altra parte dell’acqua, sulla torre storta, una donna guarda la tua luce per tre giri. Al quarto soffia sulla lanterna. Quando gli Uncini si voltano, sul legno c’è solo una catena."]],
				"won":"A levante è buio • Torna da Lucilla"},
			{"help":"Lucilla è al suo posto. Non grida più.","who":"lucilla",
				"say":[["+faro","«Tre barche, stanotte. Sono venute qui, da noi, dritte.» Lucilla ha di nuovo un po’ di voce, e la usa piano. «Non ho dovuto dire niente.»\n\n«Lei era la moglie del guardiano di prima. Lo sapevi? Una notte il faro si spense, e lui era in mare.» Guarda la luce che gira. «Non dico che la perdono. Dico che lo so.»"],["+affamati","«Sono arrivati a nuoto. Sei Uncini, bagnati come pulcini.» Lucilla incrocia le braccia. «Gli ho detto: adesso a gridare ci state voi, tutta la notte, a turno. Uno ha una voce bellissima.»"],"«L’hai fatta finita da solo.» Lucilla ti guarda le mani, che sanno di olio bruciato. «Stanotte sono rimasta lì lo stesso, a guardare il buio. Per abitudine. Verso le quattro mi sono accorta che stavo canticchiando.»"],
				"yes":"E le barche?","then":"La prima arriva all’alba, con la vela strappata e un uomo solo, che ha tutti i vestiti addosso, uno sopra l’altro.\n\n«È un porto?» chiede dall’acqua. «Quello vero?»\n\nErnesta gli fa vedere il mestolo.\n\nSi chiama Ferruccio. Dice che si ferma solo una notte.","bye":"Benvenuto, Ferruccio","end":[120,5,10,true]},
		]},
	"schiena":{"title":"Un dito più in là","icon":"star-crescent","tint":"4a6ac0","giver":"sirio",
		"offer":"Sirio ti fa mettere l’occhio al quadrante, senza una parola.\n\nUna stella, in mezzo a un filo.\n\n«Ieri era a sinistra del filo. Un dito. L’altro ieri, due.» Chiude il taccuino. «Tutte le isole ballano un po’: sono appena nate. Ma le altre vanno dove le porta l’acqua. La Schiena, quella tonda a nord-ovest, va CONTRO.»\n\nSi pulisce gli occhiali, a lungo.\n\n«Io sono uno scienziato. Vorrei che ci andassi tu, a dirmi che è una roccia.»",
		"yes":"Vado a vedere se è una roccia","steps":[
			{"help":"La Schiena è a nord-ovest. Misurala in tre punti, come chiederebbe Sirio: calore, rumore, movimento.","travel":"Misura la Schiena",
				"seek":[[Vector2(-104.,-50.),"Appoggia la mano","È tiepida • Come un muro dove ha battuto il sole. Ma è l’alba"],[Vector2(-134.,-60.),"Appoggia l’orecchio","Un colpo • Conti fino a trenta. Un altro colpo"],[Vector2(-126.,-96.),"Appoggia un sasso","Il sasso sale, piano • E piano scende"]],
				"won":"Non è una roccia • Tre scaglie, in cima, sono lisce, come porte a cui si è bussato molto"},
			{"help":"Tre scaglie lisce in cima alla Schiena. Bussa come si bussa a chi dorme: prima leggero, poi più forte, poi forte. La scaglia piccola, la media, la grande.","travel":"Bussa sulle tre scaglie",
				"puzzle":[[Vector2(-112.,-74.4),"Bussa sulla scaglia grande","Un tonfo che senti nelle ginocchia"],[Vector2(-128.4,-74.4),"Bussa sulla scaglia media","Un tonfo rotondo"],[Vector2(-119.6,-88.6),"Bussa sulla scaglia piccola","Un tocco, come su un vetro"]],"order":[2,1,0],"sound":"slam",
				"hint":"Piano, meno piano, forte.","lost":"L’isola si irrigidisce • Aspetta che torni a respirare, e ricomincia piano","won":"A ponente, sulla sabbia, qualcosa di grande come una casa apre un occhio"},
			{"help":"C’è un arpione vecchio nel suo fianco, e chi lo lanciò lo tiene ancora per la corda. I colpi gli passano attraverso: interrompi la sua voce con 3, o spezzala con due crepe.","travel":"Raggiungi la testa, a ponente",
				"at":Vector2(-152.,-76.),"from":Vector2(-147.,-80.),"verb":"Tira la corda","call":"Chi Tiene la Corda • «È mia. L’ho presa io.»","pitch":.35,
				"fight":[[[Foe.ECHO,Vector2.ZERO,"Chi Tiene la Corda",Beast.WEEPER,1]]],"won":"Le mani si aprono • Dopo cento anni la corda cade, e non fa rumore"},
			{"help":"L’occhio è aperto. È grande come te.","travel":"Avvicinati alla testa",
				"read":[Vector2(-155.4,-77.4),"Avvicinati"],"reach":4.,"head":"La Portatrice",
				"say":"Ti guarda come si guarda qualcuno che si è già visto passare molte volte, sempre di corsa.\n\nQuando il mare è andato via lei è rimasta indietro a raccogliere quelli che non sapevano nuotare: alberi, capre, sassi, un nido. Se li è messi sulla schiena, e ha camminato. Fin qui. È stanca, e ogni notte fa ancora un passo, perché le hanno insegnato che fermarsi è pericoloso.\n\nL’arpione adesso viene via con due dita.",
				"choices":[{"row":"Togli l’arpione, e che vada dove vuole","fx":{"mark":["libera_portatrice"],"love":9},"then":"Esce con un suono di porta.\n\nLei non va da nessuna parte. Per tutto il giorno. Poi, verso sera, alza una zampa, la guarda, e la posa un po’ più in là, dove batte ancora il sole.\n\nÈ il primo passo che fa senza scappare. Sulla schiena le capre non si sono accorte di niente."},
					{"row":"Togli l’arpione, e chiedile di restare","fx":{"mark":["resta_portatrice"],"fame":1,"lasting":1.3},"then":"Ci pensa. Ci pensa così a lungo che ti si addormenta un piede.\n\nPoi appoggia la testa sulla sabbia, tutta, con un sospiro che piega l’erba fino in cima. Una scaglia, piccola, ti scivola vicino alla mano. È per te.\n\nQuella notte la stella sta in mezzo al filo. Anche la notte dopo."}]},
			{"help":"Sirio ha il taccuino aperto su una pagina bianca.","who":"sirio",
				"say":[["+libera_portatrice","«Quindi non è una roccia» dice Sirio.\n\nNon è una roccia.\n\nLui annuisce molte volte. Poi strappa la pagina delle misure e ne comincia una nuova. In cima scrive: «Dove è andata oggi». Sotto disegna un piccolo sole.\n\n«Non è scienza» dice. «È posta.»"],"«Quindi non è una roccia» dice Sirio.\n\nNon è una roccia.\n\nGuarda nel quadrante. La stella è in mezzo al filo. «Torna tutto» dice, e dovrebbe essere contento. «Trent’anni che voglio che torni tutto.»\n\nPiù tardi lo vedi sulla riva, con una coperta sotto il braccio, che guarda verso nord-ovest e non sa se è abbastanza grande."],
				"yes":"Buonanotte, Sirio","end":[120,5,9,true]},
		]},
	"regno":{"title":"Il re dello Scoglio","icon":"crown","tint":"8a5fa0","giver":"rodrigo",
		"offer":"«Straniero! Stai calpestando il due per cento del regno.»\n\nL’uomo sul trono ha una corona di latta, un mantello che era una tenda, e i piedi nell’acqua.\n\n«Rodrigo Primo. Quando sono affiorate le isole nessuna era di nessuno. Io dormivo su questa. Quindi è mia, è nella legge. A Riparo però non mi riconoscono. Ortensia mi conta tra gli SCOGLI.»\n\nGli trema il mento, ma da re.\n\n«Mi serve un ambasciatore. Sei assunto.»",
		"yes":"Accetto l’incarico, Maestà","steps":[
			{"help":"Porta a Ortensia la richiesta ufficiale del regno.","who":"ortensia",
				"say":"Ortensia legge il foglio, lo gira, legge anche il conto della spesa sul retro.\n\n«Un regno.» Si toglie gli occhiali. «Rodrigo faceva il guardiano di capre. Quando è venuta l’acqua le capre le ha portate su tutte, una per una. Poi è tornato giù per la casa, e la casa non c’era più.»\n\nPiega il foglio in quattro, con cura.\n\n«Digli che un regno, per essere un regno, deve avere tre sudditi. È nella legge. L’ho appena scritta.»","yes":"Gli trovo tre sudditi"},
			{"help":"Tre sudditi per il regno. Sulla strada di sud vivono creature senza re: chiedi a loro, con garbo.","travel":"Cerca tre sudditi",
				"seek":[[Vector2(-22.4,124.8),"Proponi la cittadinanza","Un granchio • Ci pensa, alza una chela. È un sì, o un no molto cortese"],[Vector2(28.,134.),"Proponi la cittadinanza","Una capra • Ti mangia il modulo. In molti regni vale come firma"],[Vector2(14.,96.),"Proponi la cittadinanza","Un uomo che dormiva sotto una barca • «C’è da alzarsi?» No. «Allora sì»"]],
				"won":"Tre sudditi • Ma dallo Scoglio arriva il suono di un corno, suonato male: il regno è in guerra"},
			{"help":"Il regno è attaccato. Quelli del mare vogliono lo Scoglio perché un tempo era il loro. Difendi il trono.","travel":"Corri allo Scoglio",
				"at":Vector2(-55.,118.),"from":Vector2(-60.,115.),"verb":"Per il re!","call":"«Era nostro» dicono dall’acqua. «Ci sedevamo lì.»","again":"«Ambasciatore, tenga la sinistra! La sinistra è tutto il regno!»","pitch":.5,
				"fight":[[[Foe.BURIED,Vector2(-2.,0),"Chi si sedeva lì"],[Foe.BURIED,Vector2(2.,0),"Chi si sedeva lì"]],[[Foe.HEAD,Vector2.ZERO,"Il re di prima",Beast.DROWNED,1],[Foe.BLADE,Vector2(-2.4,1.),"Marinaio d’acqua",Beast.DROWNED]]],"won":"Il re di prima saluta quello di adesso, da pari a pari, e torna sotto"},
			{"help":"Il re ti aspetta sul trono, con la corona storta.","who":"rodrigo",
				"say":"«Abbiamo vinto una guerra» dice Rodrigo. Lo dice due volte.\n\nIl granchio è su un bracciolo. La capra mangia la bandiera. Il terzo suddito dorme.\n\n«Ortensia ha mandato una lettera. Dice che adesso siamo un regno, è registrato. E dice che giovedì c’è la zuppa.» Guarda verso Riparo, le luci, il fumo. «È una trappola, secondo te? O è una zuppa?»",
				"choices":[{"row":"«È una zuppa. Firmi l’alleanza e ci vada.»","fx":{"mark":["regno_unito"],"love":8},"then":"Si mette il mantello buono, che è lo stesso ma girato.\n\nA metà strada, sulla lingua di sabbia, si ferma. «E se poi mi piace?»\n\nNon gli rispondi. Lui ci pensa, si toglie la corona, la guarda, se la rimette. «Un re può avere degli amici» decide. «È nella legge.»"},
					{"row":"«Un re non lascia il suo Scoglio.»","fx":{"mark":["regno_libero"],"find":true},"then":"Raddrizza la schiena. La corona, per una volta, sta dritta.\n\n«Allora la zuppa verrà a noi. Scriva, ambasciatore: il regno accetta doni.»\n\nIl giovedì una barchetta arriva davvero, con una pentola, quattro piatti e nessuno a bordo. Il regno mangia caldo. Il giorno dopo la pentola torna indietro, lavata, con dentro una conchiglia."}]},
			{"help":"Ernesta sa com’è andata. Ha cucinato lei.","who":"ernesta",
				"say":[["+regno_unito","«È venuto.» Ernesta conta i cucchiai. «Col trono sotto il braccio, perché non sapeva se c’erano sedie. Ha mangiato tre piatti e ha detto che erano le tasse.»\n\nSi ferma con un cucchiaio in mano. «Poi si è addormentato lì, seduto, con la capra sui piedi. Non l’abbiamo svegliato. Chi lo sveglia, un re.»"],"«Mi ha rimandato la pentola con una conchiglia dentro.» Ernesta te la mostra: l’ha messa sulla mensola, in mezzo, dove di solito sta il sale. «Ogni giovedì una. Alla decima, ho deciso, ci vado io a cena da lui. Con la mia sedia. Voglio vedere che cosa dice la legge.»"],
				"yes":"Lunga vita al re","end":[90,4,8,true]},
		]},
	"ritorno_isole":{"title":"Di nuovo quella luce","icon":"castle","tint":"a03a2a","giver":"","forced":true,
		"steps":[{"help":"Il Faro Falso è stato riacceso. Spegnilo prima che una barca ci creda.","travel":"Riprendi il Faro Falso","ways":[],"won":""}]},
}
