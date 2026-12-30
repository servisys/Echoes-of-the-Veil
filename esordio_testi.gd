extends RefCounted

# Every word of the first chapters, one for each people, and where they
# happen. "steps" is played from top to bottom by esordio.gd; a new people
# needs a line here, its pages in PAGES and, if it wants things of its own to
# look at, a corner in esordio_scena.gd.
#
# kind   talk   somebody of the open lands ("who", see lande.gd PEOPLE)
#        touch  one place ("at"), a word on the button, then a page
#        three  three places; "echo" asks for Eco instead of the button
#        fight  whoever waits at "at"
#        watch  stay inside "ring" for "lap" seconds while they come
#        lead   follow the stag from point to point
#        mira   the end: the village where all the roads meet
# id     named only where esordio_scena.gd puts something of its own
# foes   family (branco.gd), place from "at", name, share of its usual life;
#        in a "three" the first number says which place wakes it, in a "watch"
#        the second at which it comes.
const Foe = preload("res://branco.gd")
const Terra = preload("res://lande_terra.gd")
const ELF := 1
const DEAD := 4
const TEODORA := 7
const CORRADO := 4

const RACES := {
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
			{"kind":"fight","at":Vector2(236,75),"foes":[[0,Foe.WEEPER,Vector2(0,-5),"Colei che cancella",1.5]],"travel":"Affronta Colei che cancella","help":"È lei che passa di tomba in tomba e porta via i nomi. Quando canta, interrompila con V. Esci dai segni rossi prima che si chiudano."},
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
}

const OPENING := {
	DEAD:["IL CAMPOSANTO DEI CIPRESSI","I Morvani non temono i morti: li tengono in ordine. Ogni sera, da quando sai camminare, passi tra le tombe e saluti ciascuno per nome.\n\nPoco prima dell’alba è suonata una campana. Un colpo solo, lontano, verso l’abbazia. Lassù nessuno la suona da anni.\n\nHai rifatto il giro. Una lapide è diventata bianca. Ieri c’era un nome, e tu quel nome lo sapevi."],
	ELF:["LA VECCHIA QUERCIA","Gli Elfi del crepuscolo contano gli anni con le foglie di una quercia sola. Stanotte la veglia toccava a te.\n\nPoco prima dell’alba è suonata una campana. Un colpo solo, lontano, verso l’abbazia. Lassù nessuno la suona da anni.\n\nLa quercia ha avuto un brivido. Poi ha cominciato a perdere le foglie. Tutte."],
}
const WELCOME := {
	DEAD:"Mira guarda la polvere bianca che hai sulle mani, e non chiede di che cosa sia.\n\n«Vieni dal camposanto dei Cipressi. Teodora mi scriveva ogni autunno: quanti morti nuovi, quanti nomi. Quest’anno la lettera era bianca.»\n\nLe racconti del campanaro, e lei si siede.\n\n«Saliva qui a prendere il pane, prima di andare alla corda. So che lo faceva. Non so più come lo chiamavo.»",
	ELF:"Mira è sulla porta, con una ciotola d’acqua in mano. Il cervo non c’è più, ma la ciotola è mezza vuota.\n\n«Viene da me da quando ero bambina. Mai di giorno. Mai con qualcuno dietro.»\n\nLe racconti della quercia. Lei si tocca il polso, come chi cerca un bracciale che non c’è.\n\n«Stamattina ho apparecchiato per due. Non so per chi fosse l’altro piatto.»",
}
const TOLL := "\n\n«Quella campana porta via i nomi. Tre custodi la tengono sveglia, a nord, sulla strada dell’abbazia. Finché vegliano, suonerà ancora.»"
const EARLY := {
	DEAD:"«Hai lasciato una candela accesa da qualche parte» dice Mira. «Si vede da come ti volti. Se vuoi finire quello che hai cominciato, io resto qui. Se vuoi restare, il lavoro non manca.»",
	ELF:"«C’è un cervo che ti aspetta» dice Mira, guardando il bosco dietro di te. «Loro non aspettano mai nessuno. Se vuoi andare, io resto qui. Se vuoi restare, il lavoro non manca.»",
}

# title, words, rows: [answer, what follows]. "next" goes on, "wrong" stays,
# a number is a choice that is kept, "gift" goes on and gives something to wear.
const PAGES := {
	"stone":["LA LAPIDE BIANCA","Il marmo è liscio, come se nessuno l’avesse mai toccato. Ci passi sopra le dita e cerchi le lettere.\n\nDa sotto, qualcuno bussa. Tre colpi educati.\n\n«Scusa» dice una voce. «So che è presto. Sapresti dirmi come mi chiamo?»\n\nApri la bocca per rispondere. Non esce niente.",[["«Lo chiedo a Teodora. Non andare via.»","next"]]],
	"teodora":["TEODORA   •   CUSTODE","Teodora sfoglia il registro fino alla pagina giusta. C’è una riga vuota tra due righe piene.\n\n«L’ho scritta io. È la mia calligrafia, prima e dopo. In mezzo ho scritto qualcuno, e non so chi.»\n\nChiude il libro piano, per non svegliarlo.\n\n«I vivi dimenticano. Chiedi ai tre che stanno fuori dal muro: loro non hanno altro da fare che ricordare. E copriti, che la gente senza nome ha freddo e si attacca.»",[["«Vado a chiedere.»","gift"]]],
	"riddle":["LA LAPIDE BIANCA","«Sei di nuovo tu» dice la voce. «Ti riconosco dal passo. È bello riconoscere qualcuno.»\n\nGli racconti le mani segnate dalla canapa, i rintocchi contati con le dita, la corda nuova portata all’abbazia.\n\n«Allora, che cosa facevo?»",[["«Il pescatore: tiravi le reti.»","wrong"],["«Il campanaro: suonavi la campana.»","next"],["«Il carrettiere: legavi i carichi.»","wrong"]]],
	"rope":["LA FORNACE DI PONENTE","È la corda di una campana, vecchia e nera di mani. In cima il taglio è netto: un colpo solo, con una lama buona.

Accanto c’è un mattone ancora crudo. Qualcuno ci ha scritto con un chiodo, in fretta.

«L’ho tagliata perché non suoni più. Se suona, non sono io.»

Sotto c’era una firma. Adesso c’è solo il segno di un pollice.",[["Riporta la notizia al camposanto","next"]]],
	"carve":["LA LAPIDE BIANCA","Colei che cancella non ha lasciato niente, soltanto gesso sull’erba.\n\n«Il campanaro» ripete la voce. «Sì. E la corda l’ho tagliata io, prima di morire. Quella campana non può suonare.»\n\nUn silenzio lungo.\n\n«Eppure stanotte l’ho sentita anch’io. Vai da Mira, al borgo oltre il ponte: abita sotto l’abbazia da sempre. E la pietra… fai tu. Mi fido.»",[["Incidi «Il campanaro»\nQualcosa resta, anche se non è il nome",1],["Lascia la pietra bianca\nPrometti di tornare col nome vero",2]]],
	"valbruma":["VALBRUMA","Bussi. La porta si apre da sola.\n\nLa tavola è apparecchiata e il pane è tagliato. Sul muro c’è una fila di chiodi con sopra i nomi di chi ci appendeva il cappello. I nomi sono bianchi.\n\nEsci e provi la casa accanto. E quella dopo.\n\nNel tuo camposanto manca un nome. Qui mancano tutti.",[["Guarda le case rimaste aperte","next"]]],
	"oak":["LA VECCHIA QUERCIA","La corteccia è fredda. Sotto, dove di solito senti salire la linfa, c’è solo il ricordo di un rumore.\n\nLa quercia sapeva i nomi di tutti gli Elfi nati nella Selva, uno per foglia. Adesso stanno per terra, e non riesci a leggerne nemmeno uno.\n\nIntorno al tronco, tre germogli sono ancora chiusi. Dormono. Forse loro hanno sentito qualcosa.",[["Svegliali con l’Eco","next"]]],
	"corrado":["CORRADO   •   CACCIATORE","«Bianco, con una foglia sola tra le corna. È passato adesso.»\n\nCorrado non ha più la balestra in mano da anni, ma le mani ancora la cercano.\n\n«Non è l’unico che lo ha visto. Due bracconieri gli stanno dietro da stanotte, e hanno acceso fuochi nella pineta per spingerlo dove vogliono loro.»\n\nStacca qualcosa dal muro. «Prendi. A me stava stretto già quando ero giovane. A est, sul sentiero.»",[["«Grazie. Lo trovo prima di loro.»","gift"]]],
	"shrine":["LA CAPPELLA DEI CACCIATORI","Sulla pietra c’è un cervo scolpito, e sotto una regola che qualcuno ha ricopiato per tre secoli, sempre con la stessa cura.

«Chi caccia dica il nome della bestia prima di tirare. Se non lo sa, non tiri.»

Nella ciotola delle offerte non ci sono monete. C’è una foglia di quercia, e l’acqua si muove ancora.",[["Riprendi il sentiero","next"]]],
	"ledger":["IL REGISTRO DEL LACCIO","Pelli, corna, denti. Una riga per ogni bestia, una somma per ogni riga.

L’ultima ordinazione è diversa. «Un cervo bianco, vivo o morto, purché con la foglia. Pagamento anticipato. Consegna all’abbazia, a nord.»

Le monete sono in un sacchetto. Hanno il bordo consumato e nessuna faccia sopra. Il nome di chi le ha date è una macchia bianca.",[["Chiudi il registro","next"]]],
	"free":["IL CERVO BIANCO","Tagli l’ultima corda. Il cervo si alza e non scappa.\n\nAbbassa la testa finché l’ultima foglia della quercia ti sfiora la fronte. C’è scritto un nome, e per un momento lo leggi: è il tuo.\n\nPoi l’inchiostro comincia a sbiadire.",[["Prendi la foglia\nLa terrai tu al sicuro",1],["Lasciala tra le sue corna\nSa dove portarla",2]]],
}
const WRONG := "La voce ci pensa • «No. Me lo ricorderei dalle mani.»"
const KEPT := {DEAD:"La candela è finita • Qualcuno la guarda, dal buio",ELF:"Hai resistito • Il bosco torna a respirare"}
const CHOSEN := {
	DEAD:["","Hai inciso «Il campanaro» • La voce, piano: «Fa già meno freddo.»","La pietra resta bianca • «Allora ti aspetto. Non ho impegni.»"],
	ELF:["","Hai l’ultima foglia della quercia • È tiepida, come una mano","Il cervo tiene la foglia • Fa tre passi, e si volta a vedere se lo segui"],
}

static func by_trial(id: String) -> int:
	for race in RACES:
		if RACES[race].trial==id:
			return race
	return -1
