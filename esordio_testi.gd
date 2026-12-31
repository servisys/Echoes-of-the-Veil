extends RefCounted

# Every word of the first chapters, one for each people, and where they
# happen. "steps" is played from top to bottom by esordio.gd; a new people
# needs a line here, its pages in PAGES and, if it wants things of its own to
# look at, a corner in esordio_scena.gd.
#
# kind   talk   somebody of the open lands ("who", see lande.gd PEOPLE)
#        touch  one place ("at"), a word on the button, then a page
#        three  three places; "echo" asks for Eco instead of the button
#        trail  places found one after the other, each only after the last
#        order  three places in the right order, which the pages tell; a wrong
#               one starts again, and after two the screen shows the way
#        fight  whoever waits at "at"
#        watch  stay inside "ring" for "lap" seconds while they come
#        lead   follow the stag from point to point
#        mira   the end: the village where all the roads meet
#        beat   strike "count" times while the anvil glows
#        beat   and "fish": wait for the bite, which comes when it likes
#        tune   three bells play a tune ("tune": which, in order), then one
#               plays it back; after two mistakes the screen shows the way
#        carry  take at the first of "marks", hand over at each of the others,
#               one at a time and within "lap" seconds
#        sneak  take what is at "marks" without entering the light of the
#               "lamps" (from, to, speed); who is seen starts again at "from"
#        march  walk beside the banner from mark to mark, inside "ring"
# lap    in a "three": all of them within so many seconds from the first
# hits   blows wanted by each place of a "three", "crack" what is said until then
# folk   people of the chapter: name, place, look, class of the clothes (-1 the
#        first ones), what they look at, people if another one
# to     where the hero stands once the step is done: the other side of a door
# prop   what stands at the places of the step (esordio_scena.gd "thing"), and
#        "show" when: todo, done, both, from (this step on) or always
# id     named only where esordio_scena.gd puts something of its own
# foes   family (branco.gd), place from "at", name, share of its usual life;
#        in a "three" the first number says which place wakes it, in a "watch"
#        the second at which it comes.
const Foe = preload("res://branco.gd")
const Terra = preload("res://lande_terra.gd")
const MAN := 0
const ELF := 1
const DWARF := 2
const FERAL := 3
const AGNESE := 8
const DEAD := 4
const TEODORA := 7
const CORRADO := 4
const BERTA := 1
const LIVIA := 5

const Orco = preload("res://esordio_orco.gd")
const Goblin = preload("res://esordio_goblin.gd")
const Poggiano = preload("res://esordio_poggiano.gd")
const Ferrigno = preload("res://esordio_ferrigno.gd")
const Mezzelfo = preload("res://esordio_mezzelfo.gd")
const Mezzorco = preload("res://esordio_mezzorco.gd")
const Troll = preload("res://esordio_troll.gd")
# Peoples whose chapter has a file of its own.
const NEW := [Orco,Goblin,Poggiano,Ferrigno,Mezzelfo,Mezzorco,Troll]

const RACES := {
	5:Orco.CHAPTER,
	6:Goblin.CHAPTER,
	7:Poggiano.CHAPTER,
	8:Ferrigno.CHAPTER,
	9:Mezzelfo.CHAPTER,
	10:Mezzorco.CHAPTER,
	11:Troll.CHAPTER,
	DEAD:{"trial":"morvano","title":"La lapide bianca","home":Vector2(236,79),"look":Vector2(236,93),"stone":Vector2(236,93),
		"road":[Vector2(206,72),Vector2(176,72),Vector2(148,74),Vector2(124,58),Vector2(100,64),Vector2(74,83),Vector2(40,81),Vector2(0,82),Vector2(0,48)],
		"steps":[
			{"kind":"touch","at":Vector2(236,93),"verb":"Ascolta","reach":3.,"page":"stone","travel":"Entra nel camposanto","help":"Conosci ogni tomba, e questa ieri aveva un nome. Entra dal cancello e avvicinati alla lapide bianca."},
			{"kind":"talk","who":TEODORA,"page":"teodora","help":"Teodora tiene il registro dei morti. La sua casa è a nord-ovest del camposanto."},
			{"kind":"three","id":"graves","verb":"Chiedi","marks":[Vector2(222,58.6),Vector2(251,73),Vector2(215.4,98.6)],"lines":["Una donna sepolta da cent’anni • «Rideva piano, per non svegliarci. Aveva le mani segnate dalla canapa.»","Un vecchio soldato • «Contava i rintocchi con le dita. Diceva che ne mancava sempre uno.»","Un bambino • «È andato all’abbazia con una corda nuova in spalla. Doveva tornare per cena.»"],
				"foes":[[1,Foe.FALLEN,Vector2(-3.2,1.5),"Dormiente inquieto",1.],[2,Foe.FALLEN,Vector2(3.,2.),"Dormiente inquieto",1.],[2,Foe.FALLEN,Vector2(-3.,2.4),"Dormiente inquieto",1.]],
				"travel":"Raggiungi una tomba isolata","help":"Tre morti riposano fuori dal muro e vedono chi passa sulla strada. Chiedi loro chi era. Qualcuno potrebbe alzarsi: prima difenditi, poi ascolta."},
			{"kind":"touch","at":Vector2(236,93),"verb":"Rispondi","reach":3.,"page":"riddle","travel":"Torna alla lapide bianca","help":"Mani segnate dalla canapa, i rintocchi contati con le dita, una corda nuova. Dillo a chi bussa."},
			{"kind":"fight","at":Vector2(186,92),"foes":[[0,Foe.BURNER,Vector2(-3,3),"Ardente",1.],[0,Foe.FALLEN,Vector2(2,3),"Fornaciaio senza nome",1.],[0,Foe.FALLEN,Vector2(-1,5),"Fornaciaio senza nome",1.]],"travel":"Raggiungi la fornace, a ovest del camposanto","help":"Il campanaro dice che la corda vecchia è finita alla fornace. Qualcuno la sorveglia ancora. Gli Ardenti scoppiano un attimo dopo essere caduti: allontanati."},
			{"kind":"touch","id":"rope","at":Vector2(186,92),"verb":"Guarda la corda","reach":3.,"page":"rope","travel":"Cerca la corda davanti alla fornace","help":"Tra i mattoni c’è una corda da campana, arrotolata con cura."},
			{"kind":"three","id":"lamps","verb":"Accendi","marks":[Vector2(228,71),Vector2(248.6,72.4),Vector2(255.4,82.8)],"lines":["Il primo lume è acceso • Tra le tombe, qualcuno smette di camminare","Il secondo è acceso • Un’ombra si stacca dai cipressi","Il terzo è acceso • Adesso i morti sanno dov’è casa"],
				"foes":[[1,Foe.FALLEN,Vector2(-3,-2.),"Dormiente inquieto",1.],[1,Foe.FALLEN,Vector2(3,-2.),"Dormiente inquieto",1.]],
				"travel":"Raggiungi un lume spento","help":"Sta per tornare il buio, e con lui chi porta via i nomi. Prima della veglia accendi i tre lumi intorno al camposanto."},
			{"kind":"watch","id":"watch","at":Vector2(236,81),"verb":"Accendi la candela","ring":9.,"lap":46.,"foes":[[2.,Foe.FALLEN,Vector2(-7,-4),"Senza nome",1.],[4.,Foe.FALLEN,Vector2(7,-4),"Senza nome",1.],[24.,Foe.FALLEN,Vector2(-7,2),"Senza nome",1.],[27.,Foe.FALLEN,Vector2(6,-6),"Senza nome",1.]],
				"travel":"Raggiungi il cancello del camposanto","help":"Finché la candela brucia, chi ha un nome lo tiene. Accendila davanti al cancello e resta nel cerchio per quarantasei secondi."},
			{"kind":"fight","at":Vector2(236,75),"foes":[[0,Foe.WEEPER,Vector2(0,-5),"Colei che cancella",1.5]],"travel":"Affronta Colei che cancella","help":"È lei che passa di tomba in tomba e porta via i nomi. Quando canta, usa l’abilità che interrompe. Esci dai segni rossi prima che si chiudano."},
			{"kind":"touch","at":Vector2(236,93),"verb":"Decidi","reach":3.,"page":"carve","travel":"Torna alla lapide bianca","help":"Il nome non è tornato. Puoi incidere il mestiere, perché qualcosa resti, oppure lasciare la pietra bianca finché non lo ritrovi."},
			{"kind":"fight","at":Vector2(122,54),"foes":[[0,Foe.TOLL,Vector2(-2,-2),"Ladro di lapidi",1.],[0,Foe.TOLL,Vector2(2.6,-1),"Ladro di lapidi",1.]],"travel":"Segui la strada delle vigne verso ovest","help":"Mira vive oltre Valbruma, a nord del ponte. Alla cascina bruciata due uomini caricano lapidi su un carro: le vendono come gradini."},
			{"kind":"touch","at":Vector2(3.4,84),"verb":"Bussa","reach":3.4,"page":"valbruma","travel":"Attraversa Valbruma","help":"La strada passa in mezzo a Valbruma. Bussa a una porta: forse qualcuno sa che cosa succede all’abbazia."},
			{"kind":"three","verb":"Entra","marks":[Vector2(-4,90),Vector2(12,88),Vector2(-6,78)],"lines":["Una gabbia aperta • Il canarino è rimasto, e canta sempre le stesse tre note","Un letto fatto a metà • Sotto il cuscino c’è un quaderno: «mi chiamo, mi chiamo, mi chiamo»","Una sedia davanti alla finestra • È voltata a nord, verso l’abbazia"],
				"foes":[[1,Foe.FALLEN,Vector2(3,-3),"Guscio vuoto",1.],[1,Foe.FALLEN,Vector2(-3,-3),"Guscio vuoto",1.],[2,Foe.FALLEN,Vector2(3,-3),"Guscio vuoto",1.]],
				"travel":"Raggiungi una casa aperta di Valbruma","help":"Tre case hanno la porta aperta. Guarda che cosa è rimasto. Chi si muove ancora qui dentro non ha più niente di chi era."},
			{"kind":"fight","at":Vector2(0,47),"foes":[[0,Foe.FALLEN,Vector2(-2,2),"Viandante senza nome",1.],[0,Foe.FALLEN,Vector2(2,1),"Viandante senza nome",1.],[0,Foe.FALLEN,Vector2(0,-2),"Viandante senza nome",1.]],"travel":"Prosegui a nord, verso il ponte","help":"Tre viandanti stanno fermi davanti al ponte. Non ricordano dove andavano, e non lasciano passare chi lo sa."},
			{"kind":"mira","travel":"Attraversa il ponte e cerca Mira","help":"Il borgo di Mira è subito oltre il ponte."},
		]},
	ELF:{"trial":"elfo","title":"L’ultima foglia","home":Vector2(-295,11),"look":Vector2(-300,4),"stone":Vector2(-300,4),
		"road":[Vector2(-280,7),Vector2(-258,10),Vector2(-232,8),Vector2(-216,0),Vector2(-194,-1),Vector2(-156,4),Vector2(-138,11),Vector2(-118,8),Vector2(-98,0),Vector2(-78,-2),Vector2(-62,3),Vector2(-46,12),Vector2(-20,20)],
		"steps":[
			{"kind":"touch","at":Vector2(-300,4),"verb":"Tocca la quercia","reach":4.8,"page":"oak","travel":"Avvicinati alla Vecchia quercia","help":"In mille anni non ha mai perso tutte le foglie in una volta. Appoggia la mano al tronco."},
			{"kind":"three","id":"shoots","echo":true,"marks":[Vector2(-288,-1.8),Vector2(-288.6,12.2),Vector2(-309,14)],"lines":["Il primo germoglio si raddrizza • «Sono nato da una sua ghianda.»","Il secondo si apre • Dal sottobosco arriva odore di fumo","Il terzo trema, poi mette una foglia sola • Qualcuno, dietro la quercia, ha respirato"],
				"foes":[[1,Foe.BURNER,Vector2(4,2),"Fuoco errante",1.],[1,Foe.BURNER,Vector2(3,-3.4),"Fuoco errante",1.]],
				"travel":"Raggiungi un germoglio","help":"I figli della quercia dormono intorno a lei. Usa Eco accanto a ciascuno. I fuochi erranti scoppiano un attimo dopo essere caduti: allontanati."},
			{"kind":"watch","id":"watch","at":Vector2(-294.8,11.6),"verb":"Canta","ring":9.,"lap":44.,"foes":[[2.,Foe.BURNER,Vector2(8,3),"Fuoco errante",1.],[5.,Foe.FALLEN,Vector2(7,-4),"Boscaiolo senza nome",1.],[22.,Foe.FALLEN,Vector2(6,6),"Boscaiolo senza nome",1.],[25.,Foe.BURNER,Vector2(-2,9),"Fuoco errante",1.]],
				"travel":"Torna tra i germogli e la quercia","help":"I germogli sono svegli ma non sanno il canto della veglia. Cantalo tu, dentro il cerchio, per quarantaquattro secondi. Chi ha dimenticato tutto non sopporta di sentirlo."},
			{"kind":"lead","marks":[Vector2(-292,9),Vector2(-268,8.6),Vector2(-240,5),Vector2(-215,0)],"travel":"Segui il cervo bianco","help":"Il cervo bianco porta tra le corna l’ultima foglia della quercia. Corre, poi si ferma ad aspettarti."},
			{"kind":"talk","who":CORRADO,"page":"corrado","help":"Il cervo è passato davanti al capanno di Corrado, il cacciatore. Chiedigli da che parte è andato."},
			{"kind":"three","id":"snares","verb":"Taglia","marks":[Vector2(-208.8,5.2),Vector2(-186.8,-2.2),Vector2(-173.6,1.4)],"lines":["Il primo laccio è tagliato • Filo di ferro nuovo, comprato da poco","Il secondo è tagliato • Qualcuno lo stava guardando","L’ultimo è tagliato • Sul ferro c’è un segno: una campanella"],
				"foes":[[1,Foe.TOLL,Vector2(3.4,2),"Bracconiere",1.]],
				"travel":"Raggiungi un laccio","help":"Il sentiero è pieno di lacci. Il cervo li ha saltati, chi viene dopo no. Tagliane tre."},
			{"kind":"touch","at":Vector2(-168,-17),"verb":"Leggi","reach":3.6,"page":"shrine","travel":"Raggiungi la cappella sul poggio","help":"Le impronte bianche deviano verso una piccola cappella. Il cervo si è fermato qui."},
			{"kind":"fight","at":Vector2(-157,4),"foes":[[0,Foe.TOLL,Vector2(-2,-2.4),"Bracconiere",1.],[0,Foe.TOLL,Vector2(-1.4,2.6),"Bracconiere",1.]],"travel":"Segui il sentiero verso est","help":"Due bracconieri hanno chiuso il cervo in una rete. Vogliono le corna. Se uno ti ruba le corone e scappa, inseguilo: lascia cadere tutto."},
			{"kind":"touch","id":"net","at":Vector2(-152,5),"verb":"Libera il cervo","reach":3.6,"page":"free","travel":"Raggiungi il cervo nella rete","help":"Il cervo non si dibatte. Ti guarda, e aspetta."},
			{"kind":"three","id":"fires","verb":"Spegni","marks":[Vector2(-133.4,17),Vector2(-116.6,4.6),Vector2(-106.2,12.2)],"lines":["Il primo focolaio si spegne • Sotto la cenere c’è terra ancora viva","Il secondo si spegne • Qualcuno, nel fumo, si volta","L’ultimo si spegne • Una voce grossa: «Chi è che mi rovina la caccia?»"],
				"foes":[[1,Foe.BURNER,Vector2(-3.4,1.4),"Fuoco errante",1.],[1,Foe.BURNER,Vector2(3.4,-1.6),"Fuoco errante",1.]],
				"travel":"Raggiungi un focolaio nella pineta","help":"I bracconieri hanno acceso tre fuochi per spingere il cervo verso il loro capo. Spegnili prima che prenda tutta la pineta."},
			{"kind":"fight","at":Vector2(-96,-1),"foes":[[0,Foe.CHIEF,Vector2(3,0),"Il Laccio",1.]],"travel":"Affronta il capo dei bracconieri","help":"Il Laccio vende corna e pelli a chi non chiede da dove vengono. Colpisce a ventaglio e poi in cerchio: guarda il segno a terra prima di avvicinarti."},
			{"kind":"touch","id":"cart","at":Vector2(-92,2),"verb":"Fruga nel carro","reach":3.4,"page":"ledger","travel":"Raggiungi il carro dei bracconieri","help":"Il Laccio teneva i conti. Forse c’è scritto chi voleva le corna."},
			{"kind":"watch","id":"drink","at":Vector2(-78,-2),"verb":"Resta con il cervo","ring":9.,"lap":40.,"foes":[[3.,Foe.TOLL,Vector2(-8,2),"Bracconiere",1.],[6.,Foe.FALLEN,Vector2(6,-6),"Cacciatore senza nome",1.],[21.,Foe.FALLEN,Vector2(7,4),"Cacciatore senza nome",1.],[24.,Foe.BURNER,Vector2(-5,-6),"Fuoco errante",1.]],
				"travel":"Raggiungi il cervo bianco","help":"Il cervo ha corso tutta la notte e deve riposare. Restagli accanto per quaranta secondi: gli ultimi della banda lo cercano ancora."},
			{"kind":"lead","marks":[Vector2(-78,-2),Vector2(-60,4),Vector2(-42,13),Vector2(-20,21)],"travel":"Segui il cervo bianco","help":"Il cervo va verso il borgo di Mira, dove gli animali del bosco non entrano mai."},
			{"kind":"mira","travel":"Entra nel borgo e cerca Mira","help":"Il cervo si è fermato davanti a una casa sola. Chi ci abita si chiama Mira."},
		]},
	FERAL:{"trial":"ferino","title":"L’ululato che manca","home":Vector2(210,5),"look":Vector2(213,1),
		"road":[Vector2(222,2),Vector2(244,6),Vector2(264,8),Vector2(284,4),Vector2(196,3),Vector2(176,0),Vector2(158,3),Vector2(146,10),Vector2(122,4),Vector2(98,6),Vector2(84,4),Vector2(62,10),Vector2(30,13),Vector2(12,18)],
		"steps":[
			{"kind":"touch","at":Vector2(213,1),"verb":"Fiuta","prop":"beds","show":"always","page":"beds","travel":"Raggiungi i giacigli del branco","help":"Il branco dorme accanto all’ovile da tre inverni. Un giaciglio è ancora caldo, e non sai di chi sia."},
			{"kind":"talk","who":LIVIA,"page":"livia","help":"Livia divide il pascolo con voi, e di notte tiene un occhio aperto. Abita nella casa dell’ovile."},
			{"kind":"trail","verb":"Fiuta","prop":"scent","show":"todo","marks":[Vector2(222.6,5.2),Vector2(238,7),Vector2(253,9),Vector2(270,8),Vector2(286,2)],"lines":["Lana bagnata e resina • È passata di qui prima dell’alba","Sangue vecchio, poco • Zoppica dalla zampa davanti","Ferro e sudore • Qualcuno la seguiva","Paura • Non la sua: quella dei suoi","Neve, e poi niente • Come se l’odore avesse dimenticato di chi era"],
				"foes":[[1,Foe.WOLF,Vector2(6,2),"Lupo smarrito",1.],[1,Foe.WOLF,Vector2(6,-4),"Lupo smarrito",1.],[3,Foe.TOLL,Vector2(5,4),"Cacciatore di pelli",1.]],
				"travel":"Segui l’odore","help":"C’è una scia, verso est. Ogni traccia porta alla successiva. I lupi che incontri non ti riconoscono: si muovono in cerchio e mordono uno alla volta."},
			{"kind":"fight","at":Vector2(290,5),"foes":[[0,Foe.WOLF,Vector2(0,3),"Lupo smarrito",1.],[0,Foe.WOLF,Vector2(3,-2),"Lupo smarrito",1.],[0,Foe.WOLF,Vector2(-3,-3),"Lupo smarrito",1.]],"travel":"Raggiungi il branco, in fondo alla scia","help":"Erano il tuo branco fino a ieri. Senza la voce che li chiamava non sanno più chi è amico."},
			{"kind":"touch","at":Vector2(291.2,4.2),"verb":"Guarda","prop":"horn","show":"todo","page":"horn","travel":"Raggiungi l’oggetto tra l’erba","help":"Qualcosa è caduto nell’erba, dove l’odore finisce."},
			{"kind":"watch","id":"watch","at":Vector2(277,7),"verb":"Suona il corno","ring":9.,"lap":44.,"foes":[[2.,Foe.TOLL,Vector2(-9,2),"Cacciatore di pelli",1.],[6.,Foe.WOLF,Vector2(8,4),"Lupo smarrito",1.],[7.,Foe.WOLF,Vector2(8,-5),"Lupo smarrito",1.],[24.,Foe.TOLL,Vector2(-8,-5),"Cacciatore di pelli",1.]],
				"travel":"Raggiungi il dosso sopra il sentiero","help":"Dal dosso il corno si sente fino all’ovile. Suonalo e resta nel cerchio per quarantaquattro secondi. Fuori dal cerchio il tempo si ferma. Risponderà chi ti cerca, e anche chi ti dà la caccia."},
			{"kind":"fight","at":Vector2(270,8),"foes":[[0,Foe.ALPHA,Vector2(-2,-1),"Il Muto",1.2],[0,Foe.WOLF,Vector2(3,2),"Lupo smarrito",.9]],"travel":"Affronta il Muto","help":"È il più grosso del branco, e da stanotte non riesce più a ululare. Ha preso il comando con i denti. Spostati quando si accuccia."},
			{"kind":"touch","at":Vector2(269,7),"verb":"Avvicinati","page":"mute","travel":"Torna dove è caduto il Muto","help":"Il Muto respira ancora. Il resto del branco è seduto intorno, e ti guarda."},
			{"kind":"lead","marks":[Vector2(256,9),Vector2(228,3),Vector2(200,3),Vector2(180,-1)],"travel":"Segui la Grigia","help":"La lupa più vecchia del branco si è alzata per prima. Va verso ovest, e ogni tanto si volta."},
			{"kind":"three","verb":"Apri la gabbia","prop":"cage","show":"todo","marks":[Vector2(180,-6),Vector2(166,2.8),Vector2(152,6)],"lines":["La prima è aperta • Una volpe esce, si scrolla e non ringrazia","La seconda è aperta • Sul ferro c’è un segno: una campanella","L’ultima è aperta • Dentro c’era un cane. Ha un collare senza nome"],
				"foes":[[0,Foe.TOLL,Vector2(5,4),"Cacciatore di pelli",1.],[1,Foe.TOLL,Vector2(-5,3),"Cacciatore di pelli",1.],[1,Foe.TOLL,Vector2(-5,-3),"Cacciatore di pelli",1.]],
				"travel":"Raggiungi una gabbia lungo la strada","help":"La Grigia non va oltre: puzza di ferro. Lungo la strada ci sono tre gabbie. Aprile."},
			{"kind":"fight","at":Vector2(122.6,2.6),"foes":[[0,Foe.CHIEF,Vector2(-3,0),"Il Conciatore",.9],[0,Foe.TOLL,Vector2(2,3),"Cacciatore di pelli",1.]],"travel":"Segui la strada verso ovest","help":"L’odore di cuoio e di sale viene dal bivio. Il Conciatore compra il silenzio degli animali, uno alla volta. Colpisce a ventaglio e poi in cerchio: guarda il segno a terra."},
			{"kind":"touch","at":Vector2(65.6,10.8),"verb":"Fiuta","prop":"scent","show":"todo","page":"mill","travel":"Raggiungi il mulino di Berta","help":"Dal mulino arriva odore di pane. Anche lì c’è qualcosa che non torna."},
			{"kind":"fight","at":Vector2(32,12),"foes":[[0,Foe.FALLEN,Vector2(-2,2),"Viandante senza odore",1.],[0,Foe.FALLEN,Vector2(2,1),"Viandante senza odore",1.],[0,Foe.FALLEN,Vector2(0,-3),"Viandante senza odore",1.]],"travel":"Prosegui verso il borgo di Mira","help":"Tre figure sulla strada. Camminano come persone, ma il vento passa e non porta niente."},
			{"kind":"mira","travel":"Entra nel borgo e cerca Mira","help":"Nell’aria del borgo c’è un filo di odore di neve. Viene da una casa sola. Chi ci abita si chiama Mira."},
		]},
	MAN:{"trial":"umano","title":"Il terzo piatto","home":Vector2(60,12),"look":Vector2(62,1),
		"road":[Vector2(74,6),Vector2(84,4),Vector2(98,-3),Vector2(110,-8),Vector2(88,-10),Vector2(92,-20),Vector2(46,11),Vector2(30,13),Vector2(12,18)],
		"steps":[
			{"kind":"touch","at":Vector2(56.4,13),"verb":"Siediti","reach":3.,"prop":"table","show":"always","page":"table","travel":"Raggiungi la tavola davanti al mulino","help":"Berta apparecchia fuori, quando il tempo tiene. Stamattina ci sono tre piatti."},
			{"kind":"talk","who":BERTA,"page":"berta","help":"Berta è davanti alla porta, con le mani ferme nel grembiule."},
			{"kind":"three","verb":"Cerca","prop":"spill","show":"both","marks":[Vector2(72.4,8),Vector2(47.6,-9.4),Vector2(72,2)],"lines":["Un fischietto di legno, sotto una panca • Ha i segni di denti piccoli","Due nomi incisi su un fienile, dentro un cuore storto • Uno è il tuo. L’altro è bianco","Una giacca appesa a un chiodo • Farina sulle spalle, e un biglietto: «Prima l’acqua, poi la pietra, per ultimo il vento»"],
				"foes":[[1,Foe.FALLEN,Vector2(4,3),"Bracciante senza nome",1.],[1,Foe.FALLEN,Vector2(-4,3),"Bracciante senza nome",1.]],
				"travel":"Raggiungi un posto che conosci","help":"Chi viveva qui ha lasciato cose in giro, come tutti. Cerca vicino alle case e al vecchio fienile."},
			{"kind":"order","verb":"Tira la leva","prop":"lever","show":"both","names":["Acqua","Pietra","Vento"],"marks":[Vector2(68,11),Vector2(50.4,3.6),Vector2(56,8)],"lines":["L’acqua scende • Sotto i tuoi piedi, qualcosa si sveglia","La pietra gira • Il pavimento trema come nelle notti d’infanzia, sotto le coperte","Il vento prende le pale • Il mulino canta, e la canzone ha due voci"],"wrong":"Il mulino tossisce e si ferma • Non era questo l’ordine",
				"foes":[],"travel":"Raggiungi una leva del mulino","help":"Avviare il mulino era compito di chi manca. Le leve sono tre e l’ordine conta: era scritto sul biglietto nella giacca. Prima l’acqua."},
			{"kind":"watch","id":"watch","at":Vector2(62,11),"verb":"Lascia girare il mulino","ring":9.,"lap":46.,"foes":[[2.,Foe.TOLL,Vector2(9,1),"Decimatore",1.],[5.,Foe.FALLEN,Vector2(-8,2),"Bracciante senza nome",1.],[22.,Foe.TOLL,Vector2(8,4),"Decimatore",1.],[26.,Foe.FALLEN,Vector2(-7,-2),"Bracciante senza nome",1.]],
				"travel":"Raggiungi l’aia del mulino","help":"Il rumore si sente fino ai campi, e qualcuno viene a farlo smettere. Resta nel cerchio per quarantasei secondi. Fuori dal cerchio il tempo si ferma. Se un Decimatore ti ruba le corone, inseguilo."},
			{"kind":"trail","verb":"Segui la farina","prop":"spill","show":"both","marks":[Vector2(73.6,6.4),Vector2(86,2.4),Vector2(96,-3),Vector2(103.2,-6.8)],"lines":["Una riga bianca sull’erba • Un sacco bucato, su un carro pesante","Il carro ha girato a est • I solchi sono profondi","Qui qualcuno ha provato a scappare • Un solo paio di scarpe","Fumo, e voci • La farina finisce tra le tende"],
				"foes":[[2,Foe.TOLL,Vector2(5,2),"Decimatore",1.]],"travel":"Segui la farina","help":"Quando il mulino si ferma, sull’erba resta una scia di farina che ieri non c’era. Seguila."},
			{"kind":"fight","at":Vector2(111,-9.4),"foes":[[0,Foe.CHIEF,Vector2(1,-2),"Il Decimatore capo",.9],[0,Foe.TOLL,Vector2(-4,1),"Decimatore",1.],[0,Foe.TOLL,Vector2(4,2),"Decimatore",1.]],"travel":"Raggiungi le tende","help":"Prendono la decima di tutto: grano, corone, persone. Il capo colpisce a ventaglio e poi in cerchio: guarda il segno a terra prima di avvicinarti."},
			{"kind":"touch","at":Vector2(115.2,-7.2),"verb":"Fruga nel carro","reach":3.4,"prop":"cart","show":"from","page":"cart","travel":"Raggiungi il carro della farina","help":"È il carro del mulino. La spiga dipinta sulla sponda l’hai fatta tu."},
			{"kind":"fight","at":Vector2(93,-21),"foes":[[0,Foe.WEEPER,Vector2(0,-1),"Colei che sparecchia",1.4],[0,Foe.FALLEN,Vector2(4,2),"Bracciante senza nome",1.]],"travel":"Raggiungi il cerchio di pietre, a nord","help":"Da bambini vi nascondevate nel cerchio di pietre. Adesso c’è qualcuno, in mezzo, che canta. Quando canta, usa l’abilità che interrompe."},
			{"kind":"touch","at":Vector2(95.6,-22.4),"verb":"Leggi la pietra","page":"circle","travel":"Raggiungi la pietra dei vostri giochi","help":"Una delle pietre ha dei segni bassi, all’altezza di un bambino."},
			{"kind":"touch","at":Vector2(56.4,13),"verb":"Decidi","reach":3.,"page":"plate","travel":"Torna alla tavola del mulino","help":"Berta non ha toccato niente. Il terzo piatto è ancora lì."},
			{"kind":"three","verb":"Accendi","prop":"lamp","show":"always","marks":[Vector2(46,11),Vector2(33,12),Vector2(21.6,17)],"lines":["Il primo lume è acceso • Berta, dall’aia, alza una mano","Il secondo è acceso • Qualcuno, nei campi, smette di camminare a vuoto","L’ultimo è acceso • Chi torna, adesso, vede la strada"],
				"foes":[[1,Foe.FALLEN,Vector2(-4,3),"Viandante senza nome",1.],[1,Foe.FALLEN,Vector2(-4,-3),"Viandante senza nome",1.]],
				"travel":"Accendi i lumi lungo la strada","help":"Berta vuole i lumi accesi fino al borgo, stanotte e tutte le notti. Per chi deve ancora tornare."},
			{"kind":"mira","travel":"Entra nel borgo e cerca Mira","help":"Mira compra la farina da Berta da sempre. Se qualcuno ricorda chi la portava, è lei."},
		]},
	DWARF:{"trial":"nano","title":"Il martello di troppo","home":Vector2(0,-4696),"look":Vector2(-6,-4704),
		"road":[Vector2(-431,-25),Vector2(-412,-22.2),Vector2(-390,-13.4),Vector2(-375,-19.6),Vector2(-357,-11),Vector2(-323.6,.2),Vector2(-300,9),Vector2(-280,7),Vector2(-258,9.4),Vector2(-232,8),Vector2(-216,0),Vector2(-194,-1),Vector2(-173.6,1),Vector2(-142.8,8.4),Vector2(-122,8),Vector2(-103.4,6.4),Vector2(-78,-2),Vector2(-62,3),Vector2(-46,12),Vector2(-20,20)],
		"steps":[
			{"kind":"touch","at":Vector2(-6,-4705),"verb":"Conta i martelli","reach":2.8,"prop":"rack","show":"always","page":"rack","travel":"Raggiungi la rastrelliera","help":"Ogni Nano di Fondocorvo incide il proprio nome sul manico il primo giorno di lavoro. Conta i martelli della tua casa."},
			{"kind":"touch","at":Vector2(6.2,-4703),"verb":"Parla con Borla","reach":3.,"page":"borla","travel":"Raggiungi Borla","help":"Borla è la fuochista. In trecento anni la grande fornace non si era mai spenta."},
			{"kind":"order","verb":"Apri","prop":"lever","show":"both","names":["Aria","Carbone","Scintilla"],"marks":[Vector2(-15,-4725),Vector2(15,-4731),Vector2(-7,-4752)],"lines":["L’aria scende dai camini • La cenere si solleva","Il carbone scivola nella bocca della fornace","Una scintilla cade • Prende, e aspetta"],"wrong":"La fornace tossisce fumo nero • Ricomincia dall’inizio",
				"foes":[],"travel":"Raggiungi una valvola della fornace","help":"Borla l’ha detto come una filastrocca: prima il respiro, poi il cibo, per ultima la voglia. Aria, carbone, scintilla. Le valvole sono nella grande sala."},
			{"kind":"beat","id":"beat","at":Vector2(0,-4738),"verb":"Batti","reach":3.2,"count":6,"prop":"embers","show":"todo","done":"La fornace si riaccende • Sei colpi, e il settimo lo ha battuto l’eco","travel":"Raggiungi la grande incudine","help":"Il fuoco di Fondocorvo segue il ritmo del martello. Batti sei colpi, ognuno nel momento in cui l’incudine si accende. Se sbagli, perdi solo l’ultimo."},
			{"kind":"watch","id":"watch","at":Vector2(0,-4738),"verb":"Tieni il tempo","ring":9.,"lap":46.,"foes":[[2.,Foe.BURNER,Vector2(-4,-8),"Brace senza padrone",1.],[5.,Foe.BURNER,Vector2(4,-8),"Brace senza padrone",1.],[20.,Foe.FALLEN,Vector2(-8,2),"Minatore senza nome",1.],[24.,Foe.FALLEN,Vector2(8,2),"Minatore senza nome",1.],[30.,Foe.BURNER,Vector2(0,-9),"Brace senza padrone",1.]],
				"travel":"Raggiungi la grande incudine","help":"Un fuoco riacceso di colpo sputa brace. Resta nel cerchio per quarantasei secondi, finché la fornace non prende il suo passo. Fuori dal cerchio il tempo si ferma. Le braci scoppiano un attimo dopo essere cadute: allontanati."},
			{"kind":"three","verb":"Leggi","prop":"scent","show":"todo","marks":[Vector2(38,-4743.4),Vector2(52,-4743.4),Vector2(45,-4733)],"lines":["«Trave, figlia di Selce • Posò la prima pietra»","Una lapide bianca • La polvere è di stanotte. Sotto, qualcuno aveva inciso delle tacche, a gruppi di sei","«Il Battitore dà il tempo a tutti, e nessuno lo ringrazia» • Il nome sotto la frase non c’è più"],
				"foes":[[1,Foe.FALLEN,Vector2(-4,3),"Minatore senza nome",1.],[1,Foe.FALLEN,Vector2(-4,6),"Minatore senza nome",1.]],
				"travel":"Raggiungi la Sala dei Nomi, a est","help":"Ogni Nano ha la sua pietra nella Sala dei Nomi, a est della grande fornace. Una deve essere quella del martello di troppo."},
			{"kind":"trail","verb":"Osserva","prop":"spill","show":"both","marks":[Vector2(-37,-4738),Vector2(-44,-4743),Vector2(-52,-4733),Vector2(-53,-4744)],"lines":["Polvere di marmo, in fila • Passi corti, regolari","Un piccone lasciato a metà di un colpo","Un cerchio di gesso sul muro • Dentro, sei tacche","La polvere finisce davanti alla roccia • Dall’altra parte qualcosa respira"],
				"foes":[[1,Foe.TOLL,Vector2(-4,5),"Ladro di pietre",1.],[2,Foe.TOLL,Vector2(4,-4),"Ladro di pietre",1.]],"travel":"Segui la polvere bianca","help":"Chi ha cancellato la lapide aveva le mani bianche. La scia va a ovest, nella miniera."},
			{"kind":"fight","at":Vector2(-47,-4738),"foes":[[0,Foe.FOUNDER,Vector2(-4,0),"Il Fuochista spento",.72],[0,Foe.BURNER,Vector2(3,-5),"Brace senza padrone",1.]],"travel":"Torna al centro della miniera","help":"Lavorava alla fornace prima di Borla, e non ricorda di essere morto. Cerca il tempo del martello, e colpisce dove lo sente. Esci dai segni a terra prima che si chiudano."},
			{"kind":"touch","at":Vector2(-54,-4745),"verb":"Guarda","reach":3.,"prop":"rope","show":"todo","page":"clapper","travel":"Raggiungi la nicchia nella roccia","help":"Dove la polvere finisce, la roccia si è aperta."},
			{"kind":"touch","at":Vector2(-6,-4705),"verb":"Decidi","reach":2.8,"page":"hammer","travel":"Torna alla rastrelliera","help":"Il settimo martello è ancora al suo posto. Il manico è bianco."},
			{"kind":"fight","at":Vector2(10,-4777),"foes":[[0,Foe.TOLL,Vector2(-4,-3),"Ladro di pietre",1.],[0,Foe.TOLL,Vector2(4,-3),"Ladro di pietre",1.],[0,Foe.FALLEN,Vector2(0,-5),"Minatore senza nome",1.]],"travel":"Raggiungi la porta di Fondocorvo, a nord","help":"Mira vive nella valle, sotto l’abbazia. Per uscire c’è una porta sola, e qualcuno la sta svuotando dei suoi ottoni."},
			{"kind":"touch","at":Vector2(10,-4786),"verb":"Apri la porta","reach":3.2,"page":"gate","to":Vector2(-431,-25),"travel":"Raggiungi la porta","help":"La porta si apre dall’interno, con due ruote e molta pazienza."},
			{"kind":"fight","at":Vector2(-390,-13.4),"foes":[[0,Foe.FALLEN,Vector2(-2,1),"Pellegrino senza nome",1.],[0,Foe.FALLEN,Vector2(2,-1),"Pellegrino senza nome",1.]],"travel":"Scendi lungo il sentiero, verso est","help":"Il sentiero scende al rifugio di Agnese. Due pellegrini salgono e scendono lo stesso tratto, senza arrivare mai."},
			{"kind":"talk","who":AGNESE,"page":"agnese","help":"Agnese è la guida del monte. Il suo rifugio è ai piedi del sentiero."},
			{"kind":"fight","at":Vector2(-258,9.4),"foes":[[0,Foe.WOLF,Vector2(2,3),"Lupo smarrito",1.],[0,Foe.WOLF,Vector2(4,-2),"Lupo smarrito",1.],[0,Foe.WOLF,Vector2(-1,-4),"Lupo smarrito",1.]],"travel":"Attraversa la Selva Alta, verso est","help":"Nella Selva i lupi girano senza capo. Si muovono in cerchio e mordono uno alla volta."},
			{"kind":"three","verb":"Accendi","prop":"lamp","show":"always","marks":[Vector2(-173.6,1),Vector2(-142.8,8.4),Vector2(-103.4,6.4)],"lines":["Il primo lume è acceso • È ferro di Fondocorvo, si riconosce dai chiodi","Il secondo è acceso • Sulla base ci sono sei tacche","L’ultimo è acceso • Chi scende dopo di te troverà la strada"],
				"foes":[[1,Foe.FALLEN,Vector2(4,4),"Viandante senza nome",1.],[1,Foe.FALLEN,Vector2(5,-2),"Viandante senza nome",1.]],
				"travel":"Riaccendi i lumi dei Nani lungo la strada","help":"I tuoi avi misero tre lumi tra il monte e la valle. Nessuno ricorda più chi doveva accenderli."},
			{"kind":"fight","at":Vector2(-62,3),"foes":[[0,Foe.CHIEF,Vector2(0,-2),"Il Rigattiere",.9],[0,Foe.TOLL,Vector2(3,2),"Ladro di pietre",1.]],"travel":"Prosegui verso il borgo di Mira","help":"Il Rigattiere compra pietre con un nome sopra e le rivende bianche. Colpisce a ventaglio e poi in cerchio: guarda il segno a terra."},
			{"kind":"mira","travel":"Entra nel borgo e cerca Mira","help":"Il borgo è di legno e paglia, e una sola casa ha i chiodi fatti bene. Chi ci abita si chiama Mira."},
		]},
}

const OPENING := {
	5:Orco.OPENING,
	6:Goblin.OPENING,
	7:Poggiano.OPENING,
	8:Ferrigno.OPENING,
	9:Mezzelfo.OPENING,
	10:Mezzorco.OPENING,
	11:Troll.OPENING,
	DWARF:["FONDOCORVO","I Nani di Fondocorvo lavorano a tempo. Uno batte, gli altri seguono: il martello, il mantice, il passo sulle scale, perfino il sonno.\n\nPoco prima dell’alba è suonata una campana. Un colpo solo, lontano, dalla parte dell’abbazia. Lassù nessuno la suona da anni.\n\nPoi, per la prima volta in trecento anni, la montagna ha taciuto. Nessuno batteva il tempo. E la grande fornace si è spenta."],
	FERAL:["L’OVILE DI LIVIA","I Ferini non si chiamano per nome. All’alba uno ulula, gli altri rispondono, e così ognuno sa chi c’è.\n\nPoco prima dell’alba è suonata una campana. Un colpo solo, lontano, verso l’abbazia. Lassù nessuno la suona da anni.\n\nPoi il sole è sorto, e nessuno ha ululato. Il branco aspettava. Tu aspettavi. Nessuno ricordava chi doveva cominciare."],
	MAN:["IL MULINO DI BERTA","Gli Umani ricordano con le mani: il pane si fa così, la porta si chiude così, a tavola ci si siede in quest’ordine.\n\nPoco prima dell’alba è suonata una campana. Un colpo solo, lontano, verso l’abbazia. Lassù nessuno la suona da anni.\n\nBerta ha apparecchiato come ogni mattina. Poi si è fermata, con un piatto in mano, a contare le sedie."],
	DEAD:["IL CAMPOSANTO DEI CIPRESSI","I Morvani non temono i morti: li tengono in ordine. Ogni sera, da quando sai camminare, passi tra le tombe e saluti ciascuno per nome.\n\nPoco prima dell’alba è suonata una campana. Un colpo solo, lontano, verso l’abbazia. Lassù nessuno la suona da anni.\n\nHai rifatto il giro. Una lapide è diventata bianca. Ieri c’era un nome, e tu quel nome lo sapevi."],
	ELF:["LA VECCHIA QUERCIA","Gli Elfi del crepuscolo contano gli anni con le foglie di una quercia sola. Stanotte la veglia toccava a te.\n\nPoco prima dell’alba è suonata una campana. Un colpo solo, lontano, verso l’abbazia. Lassù nessuno la suona da anni.\n\nLa quercia ha avuto un brivido. Poi ha cominciato a perdere le foglie. Tutte."],
}
const WELCOME := {
	5:Orco.WELCOME,
	6:Goblin.WELCOME,
	7:Poggiano.WELCOME,
	8:Ferrigno.WELCOME,
	9:Mezzelfo.WELCOME,
	10:Mezzorco.WELCOME,
	11:Troll.WELCOME,
	DWARF:"Mira guarda i chiodi della porta, poi guarda te.\n\n«Li ha messi uno dei vostri. Batteva sei colpi per ogni chiodo, sempre sei. Mi addormentavo contandoli.»\n\nLe racconti della nicchia vuota e del batacchio. Lei tocca un chiodo con il pollice.\n\n«L’ho visto salire all’abbazia l’altra sera. Aveva una cassa sulle spalle. Gli ho detto buonanotte, e il suo nome.» Aspetta. «Il nome non mi viene.»",
	FERAL:"Mira non arretra. Quasi tutti lo fanno, almeno di mezzo passo.\n\nAnnusi l’aria sulla soglia. Lei se ne accorge e sorride a metà.\n\n«Stamattina i cani del borgo si sono messi tutti rivolti a est, e hanno aspettato. Ho aspettato anch’io. Non so che cosa.»\n\nLe racconti dell’alba senza voce. Lei chiude la finestra, piano.\n\n«Allora non manca soltanto qui.»",
	MAN:"Mira ha già in mano le monete per la farina. Poi vede che non hai sacchi, e le mette giù una alla volta.\n\n«Di solito non vieni tu.» Si ferma. «Di solito viene… aspetta. Entrava senza bussare. Mi rubava le noci.»\n\nLe racconti del terzo piatto. Lei guarda la sua tavola, apparecchiata per due.\n\n«Qui non abita nessun altro» dice. Non sembra convinta.",
	DEAD:"Mira guarda la polvere bianca che hai sulle mani, e non chiede di che cosa sia.\n\n«Vieni dal camposanto dei Cipressi. Teodora mi scriveva ogni autunno: quanti morti nuovi, quanti nomi. Quest’anno la lettera era bianca.»\n\nLe racconti del campanaro, e lei si siede.\n\n«Saliva qui a prendere il pane, prima di andare alla corda. So che lo faceva. Non so più come lo chiamavo.»",
	ELF:"Mira è sulla porta, con una ciotola d’acqua in mano. Il cervo non c’è più, ma la ciotola è mezza vuota.\n\n«Viene da me da quando ero bambina. Mai di giorno. Mai con qualcuno dietro.»\n\nLe racconti della quercia. Lei si tocca il polso, come chi cerca un bracciale che non c’è.\n\n«Stamattina ho apparecchiato per due. Non so per chi fosse l’altro piatto.»",
}
const TOLL := "\n\n«Quella campana porta via i nomi. Tre custodi la tengono sveglia, a nord, sulla strada dell’abbazia. Finché vegliano, suonerà ancora.»"
const EARLY := {
	5:Orco.EARLY,
	6:Goblin.EARLY,
	7:Poggiano.EARLY,
	8:Ferrigno.EARLY,
	9:Mezzelfo.EARLY,
	10:Mezzorco.EARLY,
	11:Troll.EARLY,
	DWARF:"«Hai ancora la fuliggine sulle mani» dice Mira. «Da voi si dice che un lavoro a metà pesa il doppio. Se vuoi finire, io resto qui. Se vuoi restare, il lavoro non manca.»",
	FERAL:"«Hai ancora l’odore di una pista addosso» dice Mira. «Lo sento perfino io. Se vuoi seguirla fino in fondo, io resto qui. Se vuoi restare, il lavoro non manca.»",
	MAN:"«Berta sa che sei qui?» chiede Mira. «Hai la faccia di chi si è alzato a metà di un pasto. Se vuoi tornare a finire, io resto qui. Se vuoi restare, il lavoro non manca.»",
	DEAD:"«Hai lasciato una candela accesa da qualche parte» dice Mira. «Si vede da come ti volti. Se vuoi finire quello che hai cominciato, io resto qui. Se vuoi restare, il lavoro non manca.»",
	ELF:"«C’è un cervo che ti aspetta» dice Mira, guardando il bosco dietro di te. «Loro non aspettano mai nessuno. Se vuoi andare, io resto qui. Se vuoi restare, il lavoro non manca.»",
}

# title, words, rows: [answer, what follows]. "next" goes on, "wrong" stays,
# a number is a choice that is kept, "gift" goes on and gives something to wear.
const PAGES := {
	"beds":["I GIACIGLI","Sette conche nell’erba, vicine. Le conosci tutte: resina, latte, cenere, pioggia, cuoio, miele.\n\nLa settima sa di neve. È ancora tiepida. È quella al centro, dove dorme chi si sveglia per primo.\n\nProvi a ricordare un muso, un passo, una voce. C’è solo il posto vuoto in mezzo agli altri.",[["Chiedi a Livia","next"]]],
	"livia":["LIVIA   •   PASTORA","«Lascio fuori sette ciotole, ogni sera. L’ho fatto anche ieri. E stamattina mi sono chiesta perché sette, se siete in sei.»\n\nLivia ha una ciotola in mano. Dentro c’è un ciuffo di pelo bianco e grigio.\n\n«Il branco è scappato verso est quando è suonata la campana. Correvano come se qualcuno li chiamasse dalla parte sbagliata.»\n\nTi lancia un fagotto. «Copriti. Non tutti, là fuori, capiscono che sei gente.»",[["Cerca la scia","gift"]]],
	"horn":["IL CORNO","Un corno di montone, consumato dove si appoggiano le labbra. Lo giri tra le mani e le dita trovano da sole le tacche.\n\nChi non aveva più fiato per ululare suonava questo. Ogni alba, per prima, perché voi sapeste di esserci tutti.\n\nEra vecchia. Era vostra. Il resto non torna.\n\nDal dosso, il corno si sentirebbe fino all’ovile.",[["Prendi il corno","next"]]],
	"mute":["IL MUTO","Il lupo apre la bocca e non esce niente. Ci prova ancora. Ha gli occhi di chi si sveglia in una casa che non è la sua.\n\nNon voleva il comando. Voleva che qualcuno, uno qualsiasi, facesse rumore.\n\nIl branco aspetta. Hai il corno in mano, e qualcuno deve cominciare.",[["Affida il corno al branco\nOgni alba qualcuno potrà chiamare",1],["Tieni il corno e ulula tu\nPrometti di riportare la voce che manca",2]]],
	"mill":["IL MULINO DI BERTA","Pane, farina, legna di melo. E due odori di persona, intrecciati sulla stessa porta.\n\nUno è di Berta. L’altro è dappertutto: sulla maniglia, sulla panca, su una giacca appesa. Ma quando chiedi di chi sia, Berta guarda la giacca come se la vedesse adesso.\n\n«Sarà rimasta da qualche fiera» dice.\n\nNon manca solo una voce al tuo branco.",[["Prosegui verso il borgo","next"]]],
	"table":["TRE PIATTI","Il tuo, quello di Berta, e un terzo. Il cucchiaio è a sinistra: chi si siede lì è mancino.\n\nLa sedia ha una gamba più corta, e sotto c’è un pezzo di legno messo apposta perché non balli. L’hai intagliato tu. Ricordi il coltello, il legno, il pomeriggio.\n\nNon ricordi per chi.",[["Parlane con Berta","next"]]],
	"berta":["BERTA   •   MUGNAIA","«Ho apparecchiato per tre. Le mani lo sapevano, io no.»\n\nBerta si guarda intorno. Il mulino è fermo.\n\n«E poi c’è questo. Io so fare il pane, tu sai caricare i sacchi. Ma chi lo faceva partire, il mulino? Ci pensavo prima, e mi è venuto freddo.»\n\nStacca un indumento dal filo e te lo mette in mano. «Cerca in giro. Chi vive in un posto lascia sempre qualcosa.»",[["«Torno subito.»","gift"]]],
	"cart":["IL CARRO DEL MULINO","Dodici sacchi, tutti con la spiga. Uno è bucato e non ha smesso di perdere farina.\n\nSotto la panca c’è il libro delle consegne. La grafia pende a sinistra. L’ultima riga dice: «Abbazia. Dodici sacchi e una corda nuova. Pagato prima, da uno che non ha voluto dire il nome.»\n\nIn fondo alla pagina c’è uno scarabocchio: un cerchio di pietre, e due figure piccole in mezzo.",[["Vai al cerchio di pietre","next"]]],
	"circle":["IL CERCHIO DI PIETRE","Due file di tacche, una per ogni estate. Una è la tua, con le date. L’altra sale accanto, sempre un dito più in alto, e poi ti supera.\n\nSotto c’è una frase storta, scritta in due: «Chi si perde aspetta qui.»\n\nAspetti un poco. Non viene nessuno.\n\nPoi ti accorgi che non sei tu a dover aspettare.",[["Torna al mulino","next"]]],
	"plate":["TRE PIATTI","Racconti tutto a Berta: il carro, la corda nuova, l’abbazia, le tacche sulla pietra.\n\n«Allora non sono matta» dice lei. Ci mette un po’ a dirlo.\n\n«Mira sta sotto l’abbazia da sempre. Compra la farina da noi, ogni settimana. Se c’è qualcuno che ricorda, è lei.»\n\nGuarda il terzo piatto, ma non lo tocca. Lo lascia decidere a te.",[["Rimetti dritto il terzo piatto\nChi torna deve trovare il suo posto",1],["Porta con te il cucchiaio\nLo restituirai di persona",2]]],
	"rack":["SETTE MARTELLI","Sei nomi, sei manici. Li leggi con il dito, come da piccoli: Borla, Dorno, Ghisa, Tufo, Selce, e il tuo.\n\nIl settimo è il più consumato. Il ferro è lucido, e nel legno ci sono i solchi di una mano che non lo lasciava mai.\n\nDove dovrebbe esserci il nome, il manico è bianco.",[["Chiedi a Borla","next"]]],
	"borla":["BORLA   •   FUOCHISTA","«Trecento anni. L’ha tenuta accesa mia nonna, e la nonna di mia nonna. Stanotte ho chiuso gli occhi un momento, e quando li ho aperti c’era silenzio.»\n\nBorla parla piano, come in casa di un malato.\n\n«Qualcuno dava il tempo. Il fuoco lo sentiva. Io lo sentivo. Ma se mi chiedi chi, vedo una schiena e basta.»\n\n«Prima il respiro, poi il cibo, per ultima la voglia: così si sveglia un fuoco. E mettiti qualcosa addosso, che senza fornace qui si gela.»",[["«La riaccendo io.»","gift"]]],
	"clapper":["LA NICCHIA VUOTA","Una nicchia foderata di feltro, lunga come un braccio. Sopra è inciso: «Batacchio della campana dell’abbazia. Tolto e custodito qui, perché non suoni.»\n\nÈ vuota. Il feltro è ancora schiacciato.\n\nPer terra c’è una traccia di passi corti e regolari. Uno ogni sei è più profondo, come di chi porta un peso e tiene il conto.\n\nChi batteva il tempo è uscito di qui. Lo ha portato su lui.",[["Torna alla rastrelliera","next"]]],
	"hammer":["SETTE MARTELLI","Lo racconti a tutti, una volta sola, come si fa con le cose pesanti.\n\nNessuno dice niente. Poi Dorno batte un dito sul tavolo. Sei colpi. Ghisa lo segue. Tufo anche.\n\n«Il ritmo ce lo ricordiamo» dice Borla. «È già qualcosa. A valle c’è una donna, Mira, che abita sotto l’abbazia da sempre. Se è passato di lì, lei lo ha visto.»\n\nIl settimo martello è lì.",[["Incidi «Il Battitore» sul manico\nIl martello aspetterà al suo posto",1],["Porta il martello con te\nGlielo ridarai di persona",2]]],
	"gate":["LA PORTA DI FONDOCORVO","Giri la prima ruota, poi la seconda. La porta si apre di un palmo, e la montagna tira il fiato.\n\nFuori c’è un sentiero, il cielo rosso, e molto più spazio di quanto serva.\n\nAlle tue spalle qualcuno ha ripreso a battere. Sei colpi e una pausa. Tengono il posto al settimo.",[["Esci sul monte","next"]]],
	"agnese":["AGNESE   •   GUIDA DEL MONTE","«Un Nano, alla luce del giorno. Allora è vero che stanotte il monte ha smesso di battere.»\n\nAgnese ti versa qualcosa di caldo.\n\n«Ieri sera è sceso uno dei vostri. Cassa in spalla, passo da orologio. Gli ho chiesto dove andava, e ha detto: a rimettere una cosa dove l’avevamo tolta. Non sembrava contento. Sembrava chiamato.»\n\n«La strada passa per la Selva e poi per la Pineta. Prendi questo: a valle piove di traverso.»",[["«Grazie. Vado a cercarlo.»","gift"]]],
	"stone":["LA LAPIDE BIANCA","Il marmo è liscio, come se nessuno l’avesse mai toccato. Ci passi sopra le dita e cerchi le lettere.\n\nDa sotto, qualcuno bussa. Tre colpi educati.\n\n«Scusa» dice una voce. «So che è presto. Sapresti dirmi come mi chiamo?»\n\nApri la bocca per rispondere. Non esce niente.",[["«Lo chiedo a Teodora. Non andare via.»","next"]]],
	"teodora":["TEODORA   •   CUSTODE","Teodora sfoglia il registro fino alla pagina giusta. C’è una riga vuota tra due righe piene.\n\n«L’ho scritta io. È la mia calligrafia, prima e dopo. In mezzo ho scritto qualcuno, e non so chi.»\n\nChiude il libro piano, per non svegliarlo.\n\n«I vivi dimenticano. Chiedi ai tre che stanno fuori dal muro: loro non hanno altro da fare che ricordare. E copriti, che la gente senza nome ha freddo e si attacca.»",[["«Vado a chiedere.»","gift"]]],
	"riddle":["LA LAPIDE BIANCA","«Sei di nuovo tu» dice la voce. «Ti riconosco dal passo. È bello riconoscere qualcuno.»\n\nGli racconti le mani segnate dalla canapa, i rintocchi contati con le dita, la corda nuova portata all’abbazia.\n\n«Allora, che cosa facevo?»",[["«Il pescatore: tiravi le reti.»","wrong"],["«Il campanaro: suonavi la campana.»","next"],["«Il carrettiere: legavi i carichi.»","wrong"]]],
	"rope":["LA FORNACE DI PONENTE","È la corda di una campana, vecchia e nera di mani. In cima il taglio è netto: un colpo solo, con una lama buona.

Accanto c’è un mattone ancora crudo. Qualcuno ci ha scritto con un chiodo, in fretta.

«L’ho tagliata perché non suoni più. Se suona, non sono io.»

Sotto c’era una firma. Adesso c’è solo il segno di un pollice.",[["Riporta la notizia al camposanto","next"]]],
	"carve":["LA LAPIDE BIANCA","Colei che cancella non ha lasciato niente, soltanto gesso sull’erba.\n\n«Il campanaro» ripete la voce. «Sì. E la corda l’ho tagliata io, prima di morire. Quella campana non può suonare.»\n\nUn silenzio lungo.\n\n«Eppure stanotte l’ho sentita anch’io. Vai da Mira, al borgo oltre il ponte: abita sotto l’abbazia da sempre. E la pietra… fai tu. Mi fido.»",[["Incidi «Il campanaro»\nQualcosa resta, anche se non è il nome",1],["La pietra rimane bianca\nPrometti di tornare col nome vero",2]]],
	"valbruma":["VALBRUMA","Bussi. La porta si apre da sola.\n\nLa tavola è apparecchiata e il pane è tagliato. Sul muro c’è una fila di chiodi con sopra i nomi di chi ci appendeva il cappello. I nomi sono bianchi.\n\nEsci e provi la casa accanto. E quella dopo.\n\nNel tuo camposanto manca un nome. Qui mancano tutti.",[["Guarda le case rimaste aperte","next"]]],
	"oak":["LA VECCHIA QUERCIA","La corteccia è fredda. Sotto, dove di solito senti salire la linfa, c’è solo il ricordo di un rumore.\n\nLa quercia sapeva i nomi di tutti gli Elfi nati nella Selva, uno per foglia. Adesso stanno per terra, e non riesci a leggerne nemmeno uno.\n\nIntorno al tronco, tre germogli sono ancora chiusi. Dormono. Forse loro hanno sentito qualcosa.",[["Svegliali con l’Eco","next"]]],
	"corrado":["CORRADO   •   CACCIATORE","«Bianco, con una foglia sola tra le corna. È passato adesso.»\n\nCorrado non ha più la balestra in mano da anni, ma le mani ancora la cercano.\n\n«Non è l’unico che lo ha visto. Due bracconieri gli stanno dietro da stanotte, e hanno acceso fuochi nella pineta per spingerlo dove vogliono loro.»\n\nStacca qualcosa dal muro. «Prendi. A me stava stretto già quando ero giovane. A est, sul sentiero.»",[["«Grazie. Lo trovo prima di loro.»","gift"]]],
	"shrine":["LA CAPPELLA DEI CACCIATORI","Sulla pietra c’è un cervo scolpito, e sotto una regola che qualcuno ha ricopiato per tre secoli, sempre con la stessa cura.

«Chi caccia dica il nome della bestia prima di tirare. Se non lo sa, non tiri.»

Nella ciotola delle offerte non ci sono monete. C’è una foglia di quercia, e l’acqua si muove ancora.",[["Riprendi il sentiero","next"]]],
	"ledger":["IL REGISTRO DEL LACCIO","Pelli, corna, denti. Una riga per ogni bestia, una somma per ogni riga.

L’ultima ordinazione è diversa. «Un cervo bianco, vivo o morto, purché con la foglia. Pagamento anticipato. Consegna all’abbazia, a nord.»

Le monete sono in un sacchetto. Hanno il bordo consumato e nessuna faccia sopra. Il nome di chi le ha date è una macchia bianca.",[["Chiudi il registro","next"]]],
	"free":["IL CERVO BIANCO","Tagli l’ultima corda. Il cervo si alza e non scappa.\n\nAbbassa la testa finché l’ultima foglia della quercia ti sfiora la fronte. C’è scritto un nome, e per un momento lo leggi: è il tuo.\n\nPoi l’inchiostro comincia a sbiadire.",[["Prendi la foglia\nLa terrai tu al sicuro",1],["Affida la foglia a lui\nSa dove portarla",2]]],
}
const WRONG := "La voce ci pensa • «No. Me lo ricorderei dalle mani.»"
const KEPT := {DWARF:"La fornace ha preso il suo passo • Le braci tornano al loro posto",FERAL:"Il corno tace • Dal sentiero risponde un respiro pesante",MAN:"Il mulino rallenta • Sull’erba è comparsa una riga bianca",DEAD:"La candela è finita • Qualcuno la guarda, dal buio",ELF:"Hai resistito • Il bosco torna a respirare"}
const CHOSEN := {
	5:Orco.CHOSEN,
	6:Goblin.CHOSEN,
	7:Poggiano.CHOSEN,
	8:Ferrigno.CHOSEN,
	9:Mezzelfo.CHOSEN,
	10:Mezzorco.CHOSEN,
	11:Troll.CHOSEN,
	DWARF:["","Hai inciso «Il Battitore» • Il manico, adesso, sembra meno freddo","Hai il settimo martello alla cintura • Batte contro il fianco, ogni sei passi"],
	FERAL:["","Il corno resta al branco • La prima nota è storta. La seconda no","Ululi • Sei voci rispondono, e tutte lasciano una pausa per la settima"],
	MAN:["","Il terzo piatto resta dov’è • Berta ci mette sopra una fetta di pane","Hai preso il cucchiaio • È più leggero dalla parte sinistra"],
	DEAD:["","Hai inciso «Il campanaro» • La voce, piano: «Fa già meno freddo.»","La pietra resta bianca • «Allora ti aspetto. Non ho impegni.»"],
	ELF:["","Hai l’ultima foglia della quercia • È tiepida, come una mano","Il cervo tiene la foglia • Fa tre passi, e si volta a vedere se lo segui"],
}

# A page of a first chapter, wherever it is written.
static func page(id: String) -> Array:
	for one in NEW:
		if one.PAGES.has(id):
			return one.PAGES[id]
	return PAGES[id]

static func by_trial(id: String) -> int:
	for race in RACES:
		if RACES[race].trial==id:
			return race
	return -1
