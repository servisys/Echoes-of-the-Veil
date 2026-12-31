extends RefCounted

# The way back home, one for each people: after Ivo and before Valbruma. The
# steps are those of esordio_testi.gd and are played by esordio.gd, numbered
# from 101. Whoever was called to the abbey has come back without a name; at
# the end one tells them who they are, or keeps the name (saved as "home").
#
# {pick}  in a page: what was chosen at the end of the first chapter (RECALL)
# wrong   what is said to a wrong answer of a page
# kept    what is said at the end of a watch
# soul    who came back stands there from "since" steps before, and stays for
#         good if the name was not given back; "meet" is seen only just before
const T = preload("res://esordio_testi.gd")
const Foe = preload("res://branco.gd")

const RACES := {
	T.DEAD:{"title":"Bussa da fuori","steps":[
		{"kind":"fight","at":Vector2(122,54),"foes":[[0,Foe.TOLL,Vector2(-2,-2),"Ladro di lapidi",1.],[0,Foe.TOLL,Vector2(2.6,-1),"Ladro di lapidi",1.],[0,Foe.FALLEN,Vector2(0,3),"Viandante senza nome",1.]],"travel":"Torna verso il camposanto dei Cipressi","help":"Teodora ti aspetta al camposanto. La strada passa per Valbruma e poi sale a est, tra le vigne. Alla cascina bruciata sono tornati i ladri di lapidi."},
		{"kind":"talk","who":T.TEODORA,"page":"dead_teodora","help":"Teodora è nella sua casa, a nord-ovest del camposanto."},
		{"kind":"three","verb":"Chiedi","prop":"scent","show":"todo","marks":[Vector2(222,58.6),Vector2(251,73),Vector2(215.4,98.6)],"lines":["La donna della canapa • «Il suo nome comincia come il sale. Glielo dicevo sempre, quando piangeva.»","Il vecchio soldato • «In mezzo ci sta il vero. Era un uomo che non sapeva mentire.»","Il bambino • «Finisce come il ruscello: rio! Lo gridavo dal muro, e lui salutava.»"],
			"foes":[[1,Foe.FALLEN,Vector2(-3,-2),"Dormiente inquieto",1.],[2,Foe.FALLEN,Vector2(3,-2),"Dormiente inquieto",1.]],
			"travel":"Raggiungi una tomba isolata","help":"I tre che riposano fuori dal muro ricordano ancora qualcosa. Ognuno ha un pezzo del nome: tienili a mente tutti e tre."},
		{"kind":"watch","id":"vigil","at":Vector2(236,81),"verb":"Accendi la candela","ring":9.,"lap":44.,"kept":"La candela è finita • Lui è ancora lì, davanti al cancello","foes":[[2.,Foe.FALLEN,Vector2(-7,-4),"Senza nome",1.],[4.,Foe.FALLEN,Vector2(7,-4),"Senza nome",1.],[20.,Foe.BURNER,Vector2(-7,2),"Ardente",1.],[26.,Foe.FALLEN,Vector2(6,-6),"Senza nome",1.]],
			"travel":"Raggiungi il cancello del camposanto","help":"Altri hanno sentito che qui si restituiscono i nomi, e ne vogliono uno qualsiasi. Accendi la candela e resta nel cerchio per quarantaquattro secondi."},
		{"kind":"fight","at":Vector2(236,75),"foes":[[0,Foe.WEEPER,Vector2(0,-5),"Colei che non ha finito",1.4],[0,Foe.FALLEN,Vector2(4,-3),"Senza nome",1.]],"travel":"Affronta Colei che non ha finito","help":"È tornata a cancellare quello che era rimasto. Quando canta, usa l’abilità che interrompe."},
		{"kind":"touch","at":Vector2(236,93),"verb":"Rispondi","reach":3.,"page":"dead_name","wrong":"Lui ci pensa • «No. Comincia come il sale, in mezzo ha il vero, e finisce come un ruscello.»","travel":"Raggiungi la lapide bianca","help":"Comincia come il sale. In mezzo ci sta il vero. Finisce come un ruscello."},
		{"kind":"touch","at":Vector2(236,93),"verb":"Decidi","reach":3.,"prop":"soul","show":"soul","since":5,"spot":Vector2(238.4,90.4),"page":"dead_end","travel":"Raggiungi la lapide bianca","help":"Adesso il nome lo sai. Puoi dirlo a lui, oppure tenerlo tu."},
	]},
	T.ELF:{"title":"L’altra metà del canto","steps":[
		{"kind":"fight","at":Vector2(-96,-1),"foes":[[0,Foe.BURNER,Vector2(3,2),"Fuoco errante",1.],[0,Foe.BURNER,Vector2(2,-3),"Fuoco errante",1.],[0,Foe.TOLL,Vector2(-3,0),"Bracconiere",1.]],"travel":"Torna verso la Selva Alta, a ovest","help":"La Vecchia quercia ti aspetta nella Selva Alta. La strada passa per la pineta, dove bruciano ancora dei fuochi."},
		{"kind":"talk","who":T.CORRADO,"page":"elf_corrado","help":"Corrado, il cacciatore, non dorme da due notti. Il suo capanno è sul sentiero."},
		{"kind":"touch","at":Vector2(-300,4),"verb":"Tocca la quercia","reach":4.8,"page":"elf_oak","travel":"Raggiungi la Vecchia quercia","help":"Qualcuno canta sotto la quercia, e si ferma sempre a metà."},
		{"kind":"order","verb":"Canta","prop":"sign","show":"todo","names":["Germoglio di nord-est","Germoglio di sud-est","Germoglio di sud-ovest"],"marks":[Vector2(-288,-1.8),Vector2(-288.6,12.2),Vector2(-309,14)],"lines":["Il primo verso • Da sotto la quercia, una voce lo riprende","Il secondo verso • Le due voci si trovano, come due mani al buio","L’ultimo verso • Il canto adesso è intero, e la Selva ascolta"],"wrong":"Il canto si spezza • Nasce nel freddo, cresce nel caldo, si spegne al tramonto",
			"foes":[],"travel":"Raggiungi un germoglio","help":"Il canto della veglia gira come il giorno: nasce a nord-est, nel freddo, scende a sud-est, nel caldo, e si spegne a sud-ovest, verso il tramonto."},
		{"kind":"watch","id":"vigil","at":Vector2(-294.8,11.6),"verb":"Canta insieme a lui","ring":9.,"lap":44.,"kept":"Il canto è finito • Per la prima volta, lo avete finito insieme","foes":[[2.,Foe.BURNER,Vector2(8,3),"Fuoco errante",1.],[5.,Foe.FALLEN,Vector2(7,-4),"Boscaiolo senza nome",1.],[21.,Foe.FALLEN,Vector2(6,6),"Boscaiolo senza nome",1.],[25.,Foe.TOLL,Vector2(-2,9),"Bracconiere",1.]],
			"travel":"Torna tra i germogli e la quercia","help":"Cantate insieme fino in fondo. Resta nel cerchio per quarantaquattro secondi: chi ha dimenticato tutto non sopporta di sentirvi."},
		{"kind":"fight","at":Vector2(-290,8),"foes":[[0,Foe.WEEPER,Vector2(4,-1),"Colei che zittisce",1.4],[0,Foe.BURNER,Vector2(3,4),"Fuoco errante",1.]],"travel":"Affronta Colei che zittisce","help":"È venuta a prendere l’ultima voce della Selva. Quando canta lei, usa l’abilità che interrompe."},
		{"kind":"touch","at":Vector2(-294.8,11.6),"verb":"Decidi","reach":3.4,"prop":"soul","show":"soul","since":4,"spot":Vector2(-297.4,12.4),"page":"elf_end","travel":"Raggiungi chi canta","help":"Sulla quercia è spuntata una foglia, e questa volta il nome si legge. Puoi dirlo a lui, oppure tenerlo tu."},
	]},
	T.FERAL:{"title":"L’odore della neve","steps":[
		{"kind":"fight","at":Vector2(122.6,2.6),"foes":[[0,Foe.TOLL,Vector2(-3,0),"Cacciatore di pelli",1.],[0,Foe.TOLL,Vector2(2,3),"Cacciatore di pelli",1.],[0,Foe.FALLEN,Vector2(3,-2),"Viandante senza odore",1.]],"travel":"Torna verso l’ovile di Livia, a est","help":"Il branco ti chiama dall’ovile, oltre i campi. Al bivio qualcuno ha rimesso le trappole."},
		{"kind":"talk","who":T.LIVIA,"page":"feral_livia","help":"Livia è nella casa dell’ovile. Ha messo fuori sette ciotole, e stamattina erano vuote tutte e sette."},
		{"kind":"trail","verb":"Fiuta","prop":"scent","show":"todo","marks":[Vector2(222.6,5.2),Vector2(238,7),Vector2(253,9),Vector2(270,8)],"lines":["Neve • Fresca, e siamo in autunno","La zampa davanti non zoppica più • Non pesa nemmeno sull’erba","Si è fermata a guardare indietro • Verso i giacigli","Neve, e questa volta non finisce • È sul dosso, e aspetta"],
			"foes":[[1,Foe.WOLF,Vector2(6,2),"Lupo senza branco",1.],[2,Foe.WOLF,Vector2(5,-4),"Lupo senza branco",1.]],
			"travel":"Segui l’odore di neve","help":"La scia che finiva nel niente adesso continua. Ogni traccia porta alla successiva."},
		{"kind":"watch","id":"vigil","at":Vector2(277,7),"verb":"Chiama","ring":9.,"lap":44.,"kept":"Tace tutto • Poi, dal fondo del sentiero, qualcuno risponde per prima","foes":[[2.,Foe.TOLL,Vector2(-9,2),"Cacciatore di pelli",1.],[6.,Foe.WOLF,Vector2(8,4),"Lupo senza branco",1.],[7.,Foe.WOLF,Vector2(8,-5),"Lupo senza branco",1.],[23.,Foe.TOLL,Vector2(-8,-5),"Cacciatore di pelli",1.]],
			"travel":"Raggiungi il dosso sopra il sentiero","help":"Chiamala dal dosso, come lei chiamava voi. Resta nel cerchio per quarantaquattro secondi."},
		{"kind":"fight","at":Vector2(288,5),"foes":[[0,Foe.ALPHA,Vector2(1,-1),"La Fame bianca",1.3],[0,Foe.WOLF,Vector2(3,3),"Lupo senza branco",1.]],"travel":"Raggiungi il fondo del sentiero","help":"Non è un lupo. È quello che arriva quando un branco si dimentica di essere uno. Spostati quando si accuccia."},
		{"kind":"touch","at":Vector2(291.2,4.2),"verb":"Fiuta","prop":"shewolf","show":"meet","spot":Vector2(293.2,5.4),"page":"feral_name","wrong":"Lei scuote il muso • Quell’odore è di un altro, uno dei sei","travel":"Avvicinati alla lupa","help":"Resina, latte, cenere, pioggia, cuoio, miele: questi sono i sei. Il settimo giaciglio aveva un altro odore."},
		{"kind":"lead","marks":[Vector2(277,7),Vector2(256,9),Vector2(228,3),Vector2(217,3)],"travel":"Segui la Grigia fino ai giacigli","help":"La Grigia vi porta a casa. Va piano, e questa volta non si volta a contare."},
		{"kind":"touch","at":Vector2(213,1),"verb":"Decidi","reach":3.4,"prop":"shewolf","show":"soul","since":1,"spot":Vector2(213,1.1),"page":"feral_end","travel":"Raggiungi i giacigli del branco","help":"È tornata al suo posto, in mezzo agli altri. Puoi dirle il suo nome, oppure tenerlo tu."},
	]},
	T.MAN:{"title":"Chi si perde aspetta qui","steps":[
		{"kind":"fight","at":Vector2(33,12),"foes":[[0,Foe.TOLL,Vector2(2,2),"Decimatore",1.],[0,Foe.TOLL,Vector2(2,-3),"Decimatore",1.],[0,Foe.FALLEN,Vector2(-2,-2),"Bracciante senza nome",1.]],"travel":"Torna al mulino di Berta, a est","help":"I Decimatori sono tornati sulla strada del mulino. Dicono che manca ancora una decima."},
		{"kind":"talk","who":T.BERTA,"page":"man_berta","help":"Berta è davanti alla porta. Il mulino gira, e lei non lo ha toccato."},
		{"kind":"trail","verb":"Segui le impronte","prop":"spill","show":"both","marks":[Vector2(73.6,6.4),Vector2(86,2.4),Vector2(88,-10),Vector2(91,-18)],"lines":["Impronte di farina • Escono dal mulino, e non affondano nell’erba","Si è fermato a raddrizzare un palo • Con la mano sinistra","Ha tagliato per i campi • È la strada che facevate da piccoli","Le impronte finiscono davanti alle pietre"],
			"foes":[[1,Foe.FALLEN,Vector2(5,2),"Bracciante senza nome",1.],[1,Foe.FALLEN,Vector2(5,-3),"Bracciante senza nome",1.]],"travel":"Segui le impronte di farina","help":"Ogni notte qualcuno avvia il mulino e se ne va prima dell’alba. Segui le impronte, una dopo l’altra."},
		{"kind":"fight","at":Vector2(93,-21),"foes":[[0,Foe.CHIEF,Vector2(0,-1),"Il Ragioniere della decima",1.],[0,Foe.TOLL,Vector2(4,2),"Decimatore",1.]],"travel":"Raggiungi il cerchio di pietre","help":"Il Ragioniere ha un registro con una riga bianca, ed è venuto a riscuoterla. Colpisce a ventaglio e poi in cerchio: guarda il segno a terra."},
		{"kind":"touch","at":Vector2(95.6,-22.4),"verb":"Parla","reach":3.2,"prop":"soul","show":"meet","spot":Vector2(94,-24.6),"page":"man_circle","wrong":"Lui guarda la mano destra, poi scuote la testa • «No. Così mi cade tutto.»","travel":"Raggiungi la pietra dei vostri giochi","help":"Ricorda il terzo piatto, il libro delle consegne, il palo raddrizzato."},
		{"kind":"watch","id":"vigil","at":Vector2(62,11),"verb":"Fai girare il mulino","ring":9.,"lap":44.,"kept":"Il mulino rallenta • Dall’aia arriva una risata che conosci","foes":[[2.,Foe.TOLL,Vector2(9,1),"Decimatore",1.],[5.,Foe.FALLEN,Vector2(-8,2),"Bracciante senza nome",1.],[21.,Foe.TOLL,Vector2(8,4),"Decimatore",1.],[25.,Foe.BURNER,Vector2(-7,-2),"Ardente",1.]],
			"travel":"Torna all’aia del mulino","help":"Lui trova la strada con il rumore del mulino. Fallo girare e resta nel cerchio per quarantaquattro secondi."},
		{"kind":"touch","at":Vector2(56.4,13),"verb":"Decidi","reach":3.,"prop":"soul","show":"soul","since":0,"spot":Vector2(58.8,15.),"page":"man_end","travel":"Raggiungi la tavola del mulino","help":"Ci sono di nuovo tre persone intorno alla tavola. Puoi dirgli come si chiama, oppure tenerlo tu."},
	]},
	T.DWARF:{"title":"Il settimo colpo","steps":[
		{"kind":"fight","at":Vector2(-194,-1),"foes":[[0,Foe.FALLEN,Vector2(-2,2),"Minatore senza nome",1.],[0,Foe.FALLEN,Vector2(2,-2),"Minatore senza nome",1.],[0,Foe.BURNER,Vector2(-4,-1),"Brace senza padrone",1.]],"travel":"Torna verso Monte Corvo, a ovest","help":"La strada di casa passa per la pineta e per la Selva Alta. Qualcuno è uscito dalla miniera e non sa più rientrare."},
		{"kind":"talk","who":T.AGNESE,"page":"dwarf_agnese","help":"Agnese è al suo rifugio, ai piedi del monte."},
		{"kind":"touch","at":Vector2(-431,-25),"verb":"Entra a Fondocorvo","reach":3.4,"page":"dwarf_door","to":Vector2(10,-4783),"travel":"Risali il sentiero fino alla porta di Fondocorvo","help":"La porta è nella roccia, in cima al sentiero sopra il rifugio."},
		{"kind":"touch","at":Vector2(6.2,-4703),"verb":"Parla con Borla","reach":3.,"page":"dwarf_borla","travel":"Raggiungi Borla, oltre la grande sala","help":"Borla è nella casa, a sud della grande fornace."},
		{"kind":"beat","at":Vector2(0,-4738),"verb":"Batti","reach":3.2,"count":7,"prop":"embers","show":"todo","done":"Sette colpi • L’ultimo lo avete battuto insieme","travel":"Raggiungi la grande incudine","help":"Lui batte sei colpi e si ferma. Batti con lui, ogni volta che l’incudine si accende, fino al settimo. Se sbagli, perdi solo l’ultimo."},
		{"kind":"fight","at":Vector2(0,-4728),"foes":[[0,Foe.FOUNDER,Vector2(0,2),"Il Silenzio del monte",.95],[0,Foe.BURNER,Vector2(-6,0),"Brace senza padrone",1.],[0,Foe.BURNER,Vector2(6,0),"Brace senza padrone",1.]],"travel":"Affronta il Silenzio del monte","help":"Il settimo colpo ha svegliato chi lo aveva portato via. Esci dai segni a terra prima che si chiudano."},
		{"kind":"touch","at":Vector2(0,-4738),"verb":"Rispondi","reach":3.4,"page":"dwarf_name","wrong":"Lui saggia il nome come si saggia un metallo • «Non suona.»","travel":"Torna alla grande incudine","help":"Borla te lo ha detto: suo padre era rame, sua madre stagno. Di due cose tenere ne era venuta una che suona."},
		{"kind":"touch","at":Vector2(-6,-4705),"verb":"Decidi","reach":2.8,"prop":"soul","show":"soul","since":4,"spot":Vector2(2.4,-4739.6),"page":"dwarf_end","travel":"Raggiungi la rastrelliera dei martelli","help":"Il settimo manico è ancora bianco. Puoi dirgli il suo nome, oppure tenerlo tu."},
	]},
	5:T.Orco.BACK,
	6:T.Goblin.BACK,
	7:T.Poggiano.BACK,
	8:T.Ferrigno.BACK,
	9:T.Mezzelfo.BACK,
	10:T.Mezzorco.BACK,
	11:T.Troll.BACK,
}
# Who came back: body, dye and hair of champion.gd.
const SOULS := {T.DEAD:["ferry",Color(.9,.9,1.),"b8b4ac"],T.ELF:["ferry",Color(.6,1.15,.8),"e8e4d0"],T.MAN:["smith",Color(1.1,1.,.85),"8a5a34"],T.DWARF:["smith",Color(.95,.85,.7),"6a3a20"]}

# The same for the later peoples: a face (visage.gd; empty, that of the hero),
# clothes, and the people if it is another.
static func spirit(race: int) -> Array:
	return {5:T.Orco.SOUL,6:T.Goblin.SOUL,7:T.Poggiano.SOUL,8:T.Ferrigno.SOUL,9:T.Mezzelfo.SOUL,10:T.Mezzorco.SOUL,11:T.Troll.SOUL}[race]

# Mira, when the ford is safe again.
const WALK := "\n\n«Da quando hai messo mano a quella campana, chi era stato chiamato ha ricominciato a camminare. Tornano verso casa. Solo che non sanno più quale sia.»"
const CALL := {
	T.DEAD:"Mira ti porge una lettera. La carta è ruvida, la calligrafia è quella di Teodora.\n\n«Torna. Non bussa più da sotto. Bussa da fuori.»\n\nMira la rilegge con te, due volte.\n\n«Da quando hai messo mano a quella campana, chi era stato chiamato ha ricominciato a camminare. Tornano verso casa. Solo che non sanno più quale sia.»",
	T.ELF:"Mira indica la soglia. Il cervo bianco è lì, di giorno, e non ha niente tra le corna.\n\n«È arrivato mentre eri al guado. Non ha voluto l’acqua. Guarda a ovest, e poi guarda me, come se fossi io a non capire.»\n\nIl cervo si volta e se ne va, al passo.\n\n«Da quando hai messo mano a quella campana, chi era stato chiamato ha ricominciato a camminare. Tornano verso casa. Solo che non sanno più quale sia.»",
	T.FERAL:"Lo senti prima di Mira. Sei voci, lontane, a est. Poi una pausa.\n\nPoi una settima, bassissima, che non è sicura di essere invitata.\n\n«Che cosa dicono?» chiede Mira.\n\nNon dicono niente. Contano.\n\n«Da quando hai messo mano a quella campana, chi era stato chiamato ha ricominciato a camminare. Tornano verso casa. Solo che non sanno più quale sia.»",
	T.MAN:"Sul tavolo di Mira c’è un sacco di farina, legato con cura. Il nodo è fatto al contrario.\n\n«L’ho trovato stamattina davanti alla porta. Berta dice di non averlo mandato.» Mira ci appoggia la mano. «Il nodo lo riconosco. Le mie noci sono sparite di nuovo.»\n\nNon ride, ma quasi.\n\n«Da quando hai messo mano a quella campana, chi era stato chiamato ha ricominciato a camminare. Tornano verso casa. Solo che non sanno più quale sia.»",
	T.DWARF:"Mira ti prende la mano e la appoggia allo stipite della porta. Dentro il legno, i chiodi vibrano.\n\nSei colpi. Poi niente. Poi altri sei.\n\n«Da ieri notte. Viene dal monte. È come se qualcuno provasse a dire una cosa e si fermasse sempre alla stessa parola.»\n\nTiene la mano lì ancora un poco.\n\n«Da quando hai messo mano a quella campana, chi era stato chiamato ha ricominciato a camminare. Tornano verso casa. Solo che non sanno più quale sia.»",
	5:T.Orco.CALL+WALK,
	6:T.Goblin.CALL+WALK,
	7:T.Poggiano.CALL+WALK,
	8:T.Ferrigno.CALL+WALK,
	9:T.Mezzelfo.CALL+WALK,
	10:T.Mezzorco.CALL+WALK,
	11:T.Troll.CALL+WALK,
}
# By the choice of the first chapter; the first for whoever skipped it.
const RECALL := {
	T.DEAD:["La pietra ti aspetta, pulita.","Sulla pietra c’è ancora «Il campanaro». Qualcuno ci ha posato un fiore di campo.","La pietra è bianca, come l’avevi promessa."],
	T.ELF:["Tra i rami spogli si muove una cosa sola.","L’ultima foglia, nella tua borsa, si è scaldata.","L’ultima foglia, quella affidata al cervo, è appoggiata tra le radici."],
	T.FERAL:["Il branco è seduto in cerchio e ti guarda.","Il corno è tra i giacigli, lucido. Lo hanno suonato ogni alba, a turno.","Il corno, alla tua cintura, sa ancora di lei."],
	T.MAN:["Il terzo piatto è pulito.","Il terzo piatto è dove lo avevi raddrizzato. Dentro c’è una crosta di pane.","Hai ancora il suo cucchiaio. Lo appoggi a sinistra del piatto."],
	T.DWARF:["Il settimo martello è al suo posto.","Il settimo martello è al suo posto. «Il Battitore», dice il manico, con la tua calligrafia.","Hai ancora il settimo martello alla cintura. Lo riappendi, e il ferro smette di tremare."],
	5:T.Orco.RECALL,
	6:T.Goblin.RECALL,
	7:T.Poggiano.RECALL,
	8:T.Ferrigno.RECALL,
	9:T.Mezzelfo.RECALL,
	10:T.Mezzorco.RECALL,
	11:T.Troll.RECALL,
}
const PAGES := {
	"dead_teodora":["TEODORA   •   CUSTODE","«È arrivato all’alba. Sta davanti al cancello e bussa sul ferro, piano. Gli ho aperto. Non entra.»\n\nTeodora ha il registro sotto il braccio, aperto alla riga vuota.\n\n«Dice che non vuole disturbare, se non è casa sua. Gli ho detto che lo è. Mi ha chiesto: di chi?»\n\n«Io non glielo so dire. Ma quei tre fuori dal muro ti hanno preso in simpatia. Richiedi a loro. Un pezzo per ciascuno, magari, lo hanno tenuto.»",[["«Che non se ne vada.»","gift"]]],
	"dead_name":["LA LAPIDE BIANCA","È venuto fin qui. Sta in piedi accanto alla sua tomba come un ospite che non sa dove mettere le mani.\n\n{pick}\n\n«Ti riconosco dal passo» dice. «Hai trovato qualcosa?»\n\nComincia come il sale. In mezzo ci sta il vero. Finisce come un ruscello.",[["«Silverio.»","wrong"],["«Saverio.»","next"],["«Salvatore.»","wrong"]]],
	"dead_end":["SAVERIO","Lo pensi soltanto, e la pietra lo sa già. Lui invece ti guarda e aspetta.\n\n«Prima che tu lo dica» fa. «Quella notte, all’abbazia, io la corda l’ho riannodata. Ricordo le mani, non il perché. Se mi dai il nome, torna anche il resto.»\n\nGuarda le tombe in fila, i lumi, il cancello aperto.\n\n«Qui si sta bene anche senza. Tu che dici?»",[["Digli come si chiama\nRicorderà tutto, e potrà finalmente dormire",1],["Tieni tu il nome\nVeglierà sui Cipressi, leggero, e un giorno glielo dirai",2]]],
	"elf_corrado":["CORRADO   •   CACCIATORE","«Due notti che non dormo. Canta. Bene, eh. Ma arriva a metà e si ferma, e io resto lì con il fiato in gola ad aspettare il resto.»\n\nCorrado versa due tazze e ne spinge una verso di te.\n\n«Sono andato a vedere. C’è uno dei tuoi, sotto la quercia. Gli ho chiesto perché non finisce. Mi ha detto: l’altra metà non è mia.»\n\nTi guarda. «Non è che è tua?»",[["«Sì. È la mia.»","gift"]]],
	"elf_oak":["LA VECCHIA QUERCIA","La veglia si fa in due. Lo avevi dimenticato, e adesso ti sembra impossibile: un verso per uno, tutta la notte, perché nessuno dei due si addormentasse.\n\n{pick}\n\nLui è seduto dove sedeva sempre. Canta la sua metà con gli occhi chiusi. Quando tocca a te, tace e aspetta.\n\nIl canto gira come il giorno. Nasce a nord-est, nel freddo. Scende a sud-est, nel caldo. Si spegne a sud-ovest, dove va il sole.",[["Canta la tua metà","next"]]],
	"elf_end":["ONTANO","Sul ramo più basso è spuntata una foglia. È piccola, storta e verdissima. C’è scritto «Ontano».\n\nLui non la vede. Guarda te.\n\n«Ho portato qualcosa all’abbazia» dice. «Un canto. Qualcuno me lo ha chiesto con gentilezza, e io gliel’ho insegnato. Credo che poi lo abbiano dato a una campana.»\n\nSi stringe nelle spalle. «Se mi dici chi sono, dovrò anche sapere che cosa ho fatto.»",[["Digli come si chiama\nRicorderà tutto, e la Selva lo riavrà intero",1],["Tieni tu il nome\nCanterà ogni notte, sereno, e la foglia aspetterà",2]]],
	"feral_livia":["LIVIA   •   PASTORA","«Sette ciotole, e stamattina vuote tutte e sette. La settima era ghiacciata.»\n\nTi mostra il fondo. C’è ancora la brina, a forma di lingua.\n\n«Il branco non ha abbaiato. Si sono spostati, tutti insieme, per fare posto. E in quel posto non c’era niente, ma l’erba si è piegata.»\n\nLivia abbassa la voce. «Non ho avuto paura. Avevo voglia di dirle bentornata, e non sapevo come si chiama.»",[["Cerca la scia","gift"]]],
	"feral_name":["LA SETTIMA","È seduta dove finiva l’odore. Il muso bianco, la zampa che zoppicava posata dritta. Attraverso di lei si vede l’erba.\n\nTi annusa la mano. Ci mette molto, come chi legge una lettera vecchia.\n\n{pick}\n\nNel branco il nome è un odore. Gli altri sei li conosci: resina, latte, cenere, pioggia, cuoio, miele. Il suo giaciglio, quella mattina, sapeva di una cosa sola.",[["Cenere","wrong"],["Neve","next"],["Miele","wrong"]]],
	"feral_end":["NEVE","Si gira tre volte sul suo giaciglio, in mezzo agli altri. Nessuno si sveglia. Qualcuno, nel sonno, le appoggia il muso sul fianco.\n\nTi guarda, e capisci tutto senza parole: ha corso verso l’abbazia perché credeva che la campana fosse uno di voi, rimasto indietro. Lo ha cercato finché ha avuto fiato.\n\nSe le ridai il nome saprà di non averlo trovato. E saprà di essere morta.",[["Chiamala con il suo nome\nRicorderà tutto, e correrà via libera",1],["Tieni tu il nome\nDormirà tra i suoi ogni notte, senza sapere",2]]],
	"man_berta":["BERTA   •   MUGNAIA","«Parte da solo. Tutte le notti, prima dell’alba. Acqua, pietra, vento, nell’ordine giusto.»\n\nBerta non ha paura. Ha infornato tre pani.\n\n«Scendo, e non c’è nessuno. C’è la farina già nei sacchi e le noci sbucciate sul davanzale. E impronte che vanno fuori.»\n\nTi mette in mano un indumento ancora caldo di forno. «Io non ce la faccio, a seguirle. E se poi finiscono?»",[["«Le seguo io.»","gift"]]],
	"man_circle":["IL CERCHIO DI PIETRE","È seduto sotto la pietra con le tacche. Troppo grande per starci comodo, come allora.\n\n«Chi si perde aspetta qui» dice. «L’ho letto. Mi è sembrato un buon consiglio.»\n\nTi guarda come si guarda qualcuno su una strada affollata.\n\n«Tu mi conosci. Allora dimmi una cosa facile. Con che mano tengo il cucchiaio?»",[["«Con la destra.»","wrong"],["«Con la sinistra.»","next"]]],
	"man_end":["TONIO","Berta ha portato il pane e non riesce a dire niente. Lui si siede sulla sedia zoppa, e la sedia non balla.\n\n{pick}\n\nSotto il tavolo, dal suo lato, c’è inciso un nome. Lo leggi con le dita: Tonio.\n\n«Ho portato io la corda, vero?» chiede lui. «All’abbazia. Dodici sacchi e una corda nuova. Un uomo gentile ha pagato prima.» Si guarda le mani. «Se mi dici chi sono, poi devo pensarci.»",[["Digli come si chiama\nRicorderà tutto, e deciderà lui dove andare",1],["Tieni tu il nome\nAvrà il pane, il mulino e una sedia, senza pesi",2]]],
	"dwarf_agnese":["AGNESE   •   GUIDA DEL MONTE","«È risalito ieri notte. La cassa non l’aveva più. Camminava a tempo, sei passi e una sosta, e alla sosta si guardava intorno.»\n\nAgnese aggiunge un ciocco al fuoco.\n\n«Gli ho chiesto se si era perso. Mi ha detto: no, manca un passo. Poi ha trovato la porta da solo, e la porta si è aperta.»\n\nTi passa una borraccia. «Vai. Quel rumore non fa dormire neanche le pietre.»",[["«Vado a finire il conto.»","gift"]]],
	"dwarf_door":["LA PORTA DI FONDOCORVO","Appoggi la mano al ferro. Da dentro arriva il martello: sei colpi, e una sosta.\n\nNella sosta bussi una volta sola.\n\nLa porta si apre come se l’avessi detto in parole.",[["Entra","next"]]],
	"dwarf_borla":["BORLA   •   FUOCHISTA","«È all’incudine. Non mangia, non parla, non ci vede. Batte sei colpi, alza il martello per il settimo, e resta così.»\n\nBorla ha gli occhi rossi, e non è per il fumo.\n\n«Mi sono ricordata una cosa. Non lui, purtroppo. I suoi. Il padre era rame, la madre era stagno. In casa ridevano: di due cose tenere ne è venuta una che suona.»\n\n«Vai a battere con lui. In due, magari, ci arriva.»",[["«Fino al settimo.»","next"]]],
	"dwarf_name":["LA GRANDE INCUDINE","Il martello è fermo. Il fuoco respira.\n\nLui si guarda le mani, poi guarda le tue. «Sette» dice, con la voce di chi non la usa da tempo. «Erano sette. Il settimo era il mio.»\n\nPoi, piano: «Mio di chi?»\n\nSuo padre era rame. Sua madre era stagno. Di due cose tenere ne era venuta una che suona.",[["«Ghisa.»","wrong"],["«Bronzo.»","next"],["«Ottone.»","wrong"]]],
	"dwarf_end":["SETTE MARTELLI","{pick}\n\nBronzo, dentro di te, suona ancora. Lui no: ha sentito un bel rumore, e aspetta che tu lo ripeta.\n\n«Il batacchio l’avevamo tolto noi» dice dall’incudine. «Tre padri fa. Perché quella campana non chiamasse più nessuno. E io l’ho riportato indietro sulle spalle, contando i passi.»\n\nBorla, Dorno, Ghisa e Tufo ti guardano. «Se glielo dici,» fa Borla «se lo porterà addosso per sempre.»",[["Incidi «Bronzo» sul manico\nRicorderà tutto, e il monte lo saluterà per nome",1],["Tieni tu il nome\nBatterà il tempo per tutti, con il cuore leggero",2]]],
}
const CHOSEN := {
	T.DEAD:["","«Saverio» • Sorride, saluta le tombe una per una, e si sdraia nella sua","Prende un lume e comincia il giro • «Buonasera a tutti» dice, e nessuno si offende"],
	T.ELF:["","«Ontano» • Piange un poco, poi canta il verso finale. Una foglia verde ti cade in mano","Chiude gli occhi e riprende da capo • Questa notte la veglia tocca a lui"],
	T.FERAL:["","«Neve» • Si alza, scrolla via il freddo e corre. Per un momento nevica","Sospira nel sonno • Sette giacigli, sette fianchi che respirano"],
	T.MAN:["","«Tonio» • Resta zitto a lungo. Poi mangia tutto il pane, e chiede scusa a Berta","Tonio, senza saperlo, ti ruba una noce • Berta fa finta di niente"],
	T.DWARF:["","«Bronzo» • Il settimo colpo fa tremare il monte. Poi il martello è di nuovo solo un martello","Sette colpi, e una pausa, e sette colpi • Fondocorvo riprende a respirare"],
	5:T.Orco.BACK_CHOSEN,
	6:T.Goblin.BACK_CHOSEN,
	7:T.Poggiano.BACK_CHOSEN,
	8:T.Ferrigno.BACK_CHOSEN,
	9:T.Mezzelfo.BACK_CHOSEN,
	10:T.Mezzorco.BACK_CHOSEN,
	11:T.Troll.BACK_CHOSEN,
}
const TITLES := ["VALBRUMA","IL POZZO DEI NOMI","IL PASSO DEL SALE","L’ARCHIVIO DELLE CAMPANE"]
# Four moments of the story that everybody shares, in the words of each people.
# The last depends on what was done with the name.
const MOMENTS := {
	T.DEAD:["Una lapide per ogni casa, ecco che cosa servirebbe qui. Conti le porte e ti fermi a ventidue.\n\nA casa sai chi dorme e dove. A Valbruma dormono tutti nel posto sbagliato. Teodora ti ha insegnato a cominciare sempre dallo stesso punto: si bussa, e si chiede permesso.","I nomi salgono dal pozzo come il fiato d’inverno. Li ripeti a bassa voce, uno per uno, come nel giro della sera.\n\nNon ne salti nessuno. Teodora sarebbe contenta.","Nera ed Elio sono insieme. Due nomi sulla stessa pietra: ai Cipressi si usa per chi si è aspettato.\n\nSul sale, dove erano loro, qualcuno ha lasciato due impronte pulite.",
		["In fondo al registro delle campane c’è scritto: «Saverio, campanaro. Ha annodato la corda. L’ha anche tagliata.»\n\nAdesso è in ordine. Chiudi il libro piano, per non svegliarlo.","In fondo al registro delle campane c’è una riga bianca, e tu sai che cosa ci andrebbe.\n\nPrendi la penna. Poi la posi. Quella riga sta facendo il giro dei lumi, ai Cipressi, e fischietta."]],
	T.ELF:["Nessun albero, a Valbruma, sa più di chi è l’ombra che fa.\n\nPassi la mano su un tronco vicino alla porta. Ci hanno inciso le altezze dei bambini. Gli alberi ricordano ancora le tacche. I nomi no.","I nomi salgono dal pozzo, e per un momento sembrano foglie: tante, leggere, tutte diverse.\n\nNe segui una con gli occhi finché non la distingui più. La Vecchia quercia ne avrebbe fatto posto per tutte.","Nera ed Elio hanno cantato la stessa strofa da due pietre lontane, e nessuno dei due sentiva l’altro.\n\nSai com’è, avere solo metà di una canzone. Adesso è intera.",
		["Tra gli spartiti dell’archivio trovi il canto della veglia. Sotto, una nota: «Insegnato da Ontano, in buona fede.»\n\nLo pieghi e lo metti via. Lo riporterai alla quercia, dove appartiene.","Tra gli spartiti dell’archivio trovi il canto della veglia. Sotto c’è una riga bianca.\n\nLa foglia con il nome aspetta sul ramo più basso. Lui canta, nella Selva, e non sa di essere stato perdonato."]],
	T.FERAL:["Valbruma non ha odore. È questa la cosa che ti rizza il pelo.\n\nPane, cani, camini, bambini: dovrebbe esserci tutto. Fiuti ancora. In fondo, sotto la nebbia, sette case diverse hanno la stessa paura.","I nomi salgono dal pozzo e ciascuno ha un odore: fumo, mele, cuoio bagnato, sapone.\n\nPer un momento Valbruma è un branco. Poi il vento gira.","Nera ed Elio si sono ritrovati a voce, senza vedersi. È così che si fa.\n\nAlzi il muso e chiami una volta, piano, verso est. Da lontanissimo ti rispondono.",
		["Tra le carte dell’archivio c’è un ciuffo di pelo bianco, legato con un filo. Nessuna scritta.\n\nNon serve. Sa di neve, e di qualcuno che è corso a salvarti.","Tra le carte dell’archivio c’è un ciuffo di pelo bianco, legato con un filo. Nessuna scritta.\n\nSai di chi è. Lei no, e dorme in mezzo agli altri con la pancia piena. Lo rimetti dov’era."]],
	T.MAN:["Conosci queste case. Ci portavi la farina, con qualcuno che bussava sempre con la mano sinistra.\n\nLe tavole sono apparecchiate. Conti i piatti senza volerlo, porta dopo porta, e ogni volta sono giusti. Mancano le persone.","I nomi salgono dal pozzo, e molti li avevi scritti tu, sui sacchi, con il pennello.\n\nFornaia, un sacco e mezzo. Scuola, due. Li dici tutti ad alta voce, come alla consegna.","Nera ed Elio si sono aspettati dove si erano persi. Qualcuno deve averlo insegnato anche a loro.\n\nPrima di andare incidi due tacche nella pietra, vicine.",
		["Tra le ricevute dell’archivio ce n’è una con la spiga: «Dodici sacchi e una corda. Consegna di Tonio.» La firma pende a sinistra.\n\nSul retro ha scritto: «Paga troppo. Non mi piace.» Aveva capito anche lui, solo un po’ tardi.","Tra le ricevute dell’archivio ce n’è una con la spiga: «Dodici sacchi e una corda.» Dove c’era la firma, la carta è bianca.\n\nLa pieghi in quattro e la metti in tasca. A casa c’è chi mangia pane senza pensieri, e ci è voluto tanto."]],
	T.DWARF:["Il lavoro è buono. Muri dritti, chiavi di volta tagliate bene, neanche una crepa. Eppure Valbruma sta crollando da dentro.\n\nBatti sei colpi con le nocche su uno stipite. Aspetti il settimo. Nessuno risponde.","I nomi salgono dal pozzo, e tu cerchi con gli occhi una parete abbastanza grande.\n\nNella Sala dei Nomi c’è ancora posto. Lo dirai a Tufo: una pietra per ciascuno, e niente lapidi bianche.","Nera ed Elio battono lo stesso tempo, adesso. Lo senti nelle suole.\n\nIl sale, sotto l’arco, ha smesso di scricchiolare. Il monte approva.",
		["In fondo all’archivio c’è un batacchio, appoggiato su un panno. Sul ferro qualcuno ha inciso: «Riportato da Bronzo. Che gli dèi lo perdonino.»\n\nSotto, con un chiodo, aggiungi sei tacche. E poi la settima.","In fondo all’archivio c’è un batacchio, appoggiato su un panno. L’iscrizione è bianca a metà: «Riportato da…»\n\nSotto, con un chiodo, incidi sette tacche. Lui capirebbe. È giusto che non debba."]],
	5:T.Orco.MOMENTS,
	6:T.Goblin.MOMENTS,
	7:T.Poggiano.MOMENTS,
	8:T.Ferrigno.MOMENTS,
	9:T.Mezzelfo.MOMENTS,
	10:T.Mezzorco.MOMENTS,
	11:T.Troll.MOMENTS,
}
const NEXT := ["Prosegui","Prosegui","Prosegui","Chiudi il libro"]

# A page of a way back home, wherever it is written.
static func page(id: String) -> Array:
	for one in T.NEW:
		if one.BACK_PAGES.has(id):
			return one.BACK_PAGES[id]
	return PAGES[id]
