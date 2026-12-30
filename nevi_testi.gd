extends RefCounted

# What stands and what is said in the Nevi Mute. The rules are in nevi.gd.
const Ground = preload("res://nevi_terra.gd")
const TITLE := "Nevi Mute"
const CHAPTER := "Le Nevi Mute"
const ICON := "snowflake"
const TINT := "5a7fa8"
const SPARK := "bfe6ff"
const BODIES := ["mira","smith","rune","ferry","husk","grave","bell"]
const MUSIC := ["isola","riva","isola","riva"]
# ---------------------------------------------------------- where things are
const TOWERS := [[Vector2(-168,-70),"Vedetta del ghiaione"],[Vector2(96,132),"Vedetta del bosco bianco"],[Vector2(66,-138),"Vedetta delle canne"],[Vector2(184,92),"Vedetta del coro"]]
const HOARDS := [Vector2(-190,46),Vector2(-40,138),Vector2(26,-148),Vector2(178,-122),Vector2(-146,-118),Vector2(156,116),Vector2(-14,2),Vector2(-94,132),Vector2(18,-66),Vector2(130,-20)]
const SIGNS := [[Vector2(-70,48),["Lago di Vetro","Sottovoce"]],[Vector2(-73,-3),["Il Fischio","Canne"]],[Vector2(79,45),["Coro","Canne"]],[Vector2(-171,107),["Sottovoce"]],[Vector2(20,-22),["Canne","Priorato"]],[Vector2(20,110),["Bosco bianco"]]]
const PLACES := ["Canne di Ghiaccio","Lago di Vetro","Il Fischio"]
const SITE_REACH := [15.,58.,14.]
const REHEARSE := Vector2(-17,0)
# Name, trade, place, body, colour of the clothes, hair, size.
const FOLK := [
	["Ondina","MAESTRA DI SCUOLA",Vector2(-86.5,51),"mira",Color(.55,.72,.95),Color("8a5a3a")],
	["Zeno","PASTORE",Vector2(-114.6,66),"smith",Color(.62,.58,.5),Color(.7,.68,.66)],
	["Elvira","LAMPIONAIA",Vector2(-86.4,71),"mira",Color(1.05,.8,.5),Color("4a3428")],
	["Tarcisio","TAGLIALEGNA",Vector2(-103.6,47.4),"smith",Color(.8,.42,.34),Color(.3,.24,.2)],
	["Madre Clelia","CAMPANARA SENZA CAMPANA",Vector2(-96,44),"mira",Color(.85,.86,.95),Color("b8b4b0")],
	["Anselmo","IL PIÙ VECCHIO",Vector2(-80.8,60.6),"ferry",Color(.6,.66,.74),Color(1.7,1.7,1.7)],
	["Sibilla","SINDACA DI SOTTOVOCE",Vector2(-96,66),"rune",Color(.5,.62,.85),Color("9a948c")],
	["Maestro Evaristo","DIRETTORE DEL CORO",Vector2(156,20),"ferry",Color(.9,.95,1.1),Color(1.6,1.6,1.7)],
]
# ------------------------------------------------------------------- the way
const BOARD := "In slitta"
const BOARD_NEW := "In slitta, verso il silenzio"
const BOARD_YES := "Sali sulla slitta"
const BOARD_HEAD := "UNA SLITTA SENZA PADRONE"
const BOARD_WORDS := ["Accanto al rifugio c’è una slitta. Il cavallo è attaccato, bardato, e sta fermo come una statua.\n\nHa un campanello al collo, avvolto in uno straccio. Qualcuno ha voluto che non suonasse.\n\nSul legno è inciso, con la punta di un chiodo: «Chi sale parli piano. Chi scende non parli affatto.»","Il cavallo ti riconosce e sbuffa. Senza rumore, naturalmente."]
const WAY := ["Raggiungi la slitta al rifugio di Monte Corvo","F Sali in slitta","La slitta è accanto al rifugio di Agnese, ai piedi del Monte Corvo, a ovest."]
const BACK_WAY := "Torna alla slitta"
const MEET_HELP := "Sottovoce è il paese in fondo alla pista. Sibilla è vicino al pozzo."
# ----------------------------------------------------------------- the story
const WISE_ASK := "Perché parlate così piano?"
const WISE_YES := "Riporto le tre voci"
const WISE := [
	"Una donna alza una mano prima che tu apra bocca. Poi sussurra, e il fiato le cade dalle labbra in piccoli pezzi di ghiaccio, che raccoglie con cura.\n\n«Piano. Qui ogni parola gela, e quelle gridate cadono. Hanno già ammazzato un mulo.»\n\n«Io sono Sibilla. Questa è Sottovoce. Prima aveva un altro nome, ma era lungo.»",
	"«Il Maestro Evaristo aveva il coro più bello del mondo. Quaranta voci. Una notte d’inverno le ha portate davanti alla montagna e ha chiesto l’ultima nota, quella che non si era mai sentita.»\n\n«L’hanno trovata. La montagna è venuta giù ad ascoltare. La chiesa era piena.»\n\n«Da allora ha paura di ogni suono. Ha fatto gelare l’aria, perché non succeda più. Tre voci però gli sono scappate: una nelle canne, una sotto il lago, una nel fischio del vento. Se le riporti, il coro dovrà rispondere.»"]
const WISE_STEPS := ["«Le canne a nord-est, il lago qui davanti, il fischio in cima al canalone. Vai dove vuoi per primo. Ma vai piano.»","«Le hai tutte e tre. Le sento che spingono, nella tua sacca, come gattini.»\n\n«Evaristo è a levante, con quello che resta del coro. Non gridargli contro. Lo fa già da solo, dentro.»","«Tace. Per la prima volta non perché ha paura. Vai da lui: tocca a te dire che cosa si sente, da domani.»"]
const WISE_AFTER := ["","«Stamattina ho gridato un nome dalla finestra. Così, per niente. È arrivato fino al lago ed è tornato indietro.»\n\n«Dovremo spalare fango fino a giugno. Che meraviglia.»","«Parliamo ancora piano. Ma adesso è una scelta, come togliersi le scarpe in casa.»\n\n«E la notte guardiamo su. Nessuno dice niente. È la cosa più rumorosa che abbia mai visto.»","«Ti si è rotta la voce sull’ultima nota. Lo abbiamo sentito tutti. È stato il momento migliore.»\n\n«Adesso cantano i bambini. Malissimo. Nessuna montagna si è mossa.»"]
const FREED := ["Le canne suonano da sole • Una voce ti è entrata nella sacca","La voce sotto il lago è tua • Il ghiaccio smette di ascoltare","Il fischio ha un nome • La montagna trattiene la neve"]
const ALL_FREED := "Le tre voci sono riunite • Il Maestro ti aspetta al coro"
const TRIALS_HELP := "Tre voci, in ordine libero: le canne a nord-est, il lago al centro, il fischio in cima al canalone."
const FOE_HELP := "I dormienti nel ghiaccio non vedono, ma sentono. L’Eco e i colpi li svegliano, il passo lento no."
const BOSS_HEAD := "MAESTRO EVARISTO"
const BOSS_WORDS := "Quaranta persone di ghiaccio stanno in piedi a semicerchio, con la bocca aperta. Davanti a loro un uomo tiene alzata una bacchetta, e non la abbassa da cinquant’anni.\n\n«Shhh» dice.\n\n«Se la abbasso, attaccano. Se attaccano, viene giù il resto. Capisci? Io li sto salvando. Li salvo ogni secondo.»\n\nPoi sente le tre voci nella tua sacca, e la mano comincia a tremargli.\n\n«No. No, no. Non adesso. Non sono pronti.»"
const DARE := "Evaristo • «Dal principio. Tutti insieme.»   Attento a quello che cade"
const BEATEN := "Evaristo • «Potete… potete riposare.»"
const ARENA := "Il coro di ghiaccio"
const ARENA_WAY := "Raggiungi il Maestro Evaristo"
const ARENA_HELP := "A ogni nota alta cadono ghiaccioli dove il ghiaccio si illumina: spostati. A metà della sua vita la tormenta chiude il cerchio: resta vicino al centro."
const CHOICE_WAY := "Parla con il Maestro Evaristo"
const KNEELING := "La bacchetta cade. Fa un rumore piccolissimo, e lui aspetta che venga giù il mondo.\n\nNon viene giù niente.\n\n«Li ho tenuti in silenzio per cinquant’anni» dice. «Credevo che fosse la cosa più gentile. Ma non ho mai chiesto a loro.»\n\nQuaranta bocche aperte aspettano. Le tre voci si agitano nella tua sacca.\n\n«Dimmelo tu, che cosa si fa con l’ultima nota.»"
# Button, title, words, short name for the diary.
const CHOICES := [
	["Fai cantare il coro • Eco +4","IL CORO CANTA","Apri la sacca. Le tre voci tornano a casa di corsa.\n\nEvaristo alza la mano, senza bacchetta. Il coro attacca piano, poi non più piano. La montagna ascolta. Si vede che ci pensa. Poi, da qualche parte, comincia a gocciolare.\n\nUno alla volta i quaranta finiscono il fiato che avevano preso cinquant’anni fa, e si siedono nella neve bagnata, e sono soltanto neve.","Il coro ha cantato"],
	["Lasciali nel silenzio • Colpo +3","IL SILENZIO SCELTO","Tieni chiusa la sacca. Evaristo capisce, e si toglie il cappello.\n\nChiudete le bocche del coro una per una, con due dita, come si fa con gli occhi. Ci vuole tutta la notte. Alla fine non è più una paura: è una veglia.\n\nIl cielo si apre verde e viola sopra di voi. Non fa nessun rumore, e lo sentite tutti.","Il silenzio è una scelta"],
	["Canta tu l’ultima nota • Sangue +2","LA TUA VOCE","Non sei intonato. Lo sai tu, lo sa Evaristo, lo sa la montagna.\n\nCanti lo stesso. Sull’ultima nota la voce ti si spezza in due, e in mezzo ci passa tutto quello che non hai detto a nessuno.\n\nEvaristo piange e ride. «Era quella» dice. «Era quella, la nota. Doveva essere brutta.»","Hai cantato tu"]]
const RELICS := ["","Dono • Eco +4","Dono • Colpo +3","Dono • Ogni crepa rende 2 vita in più"]
const GIFTS := [{},{"eco":4},{"colpo":3},{"sangue":2}]
const SPOILS := [39,35,38,32]
const FALLEN_LATER := ["","«Sto imparando a stare zitto senza trattenere il fiato. È tutta un’altra cosa.»","«Vengo ogni sera a salutarli. Non dirigo niente. Guardo in su con loro.»","«Ho un coro di sei bambini. Stonano come campane rotte. Non correggo nessuno.»"]
const JOURNAL := ["Una slitta aspetta accanto al rifugio di Monte Corvo.","Cerca qualcuno nel paese in fondo alla pista.","Riporta le tre voci scappate dal coro","Il Maestro Evaristo aspetta davanti al suo coro.","Decidi che cosa fare dell’ultima nota.",""]
# Sky, fog and light: before the end, and after each of the three.
const AIR := [
	{"low":"8b98ad","mid":"5e6d86","top":"3a475f","hill":"66738a","fog":.0105,"mist":"7f8da3","shade":"8392ab","from":Vector3(-34,150,0),"light":"b9cdee","force":.62,"cloud":1.,"stars":0.},
	{"low":"e8c9a6","mid":"8fb0d0","top":"3f6fa8","hill":"8ea4bd","fog":.0045,"mist":"b9c3cc","shade":"8f9db0","from":Vector3(-28,150,0),"light":"ffe6c0","force":1.05,"cloud":.45,"sun":1.},
	{"low":"27425c","mid":"132540","top":"060c1c","hill":"1d2f46","fog":.004,"mist":"1f3348","shade":"4a6485","from":Vector3(-46,150,0),"light":"a8d4e8","force":.5,"cloud":.1,"stars":1.,"silk":.95,"dusk":.35,"veil":"1fae74","sun":.0},
	{"low":"f0b9a0","mid":"a992b8","top":"485c92","hill":"9a90a8","fog":.0055,"mist":"b8a9b6","shade":"8f8fae","from":Vector3(-20,150,0),"light":"ffd2b0","force":.9,"cloud":.6,"sun":.8}]
# --------------------------------------------------------------- the errands
const ERRANDS := [
	{"kind":"gather","icon":"book-open-variant","tint":"4f86b4","task":"Parole gelate","points":[Vector2(-122,-2),Vector2(-20,92),Vector2(60,-46),Vector2(108,8)],"verb":"Ascolta","sound":"page","words":"Hai raccolto una parola",
		"ask":"«A scuola facciamo dettato con i sassi. Una lettera, un sasso. Ci vuole una mattina per scrivere “buongiorno”.»\n\nOndina ha un grembiule pieno di schegge di ghiaccio, ognuna con una sillaba dentro.\n\n«La gente, prima di ammutolire, ha detto delle cose. Sono cadute in giro e sono ancora lì, intere. Me ne porti quattro? Vorrei che i bambini sapessero come suonavamo.»",
		"yes":"Le raccolgo io","wait":"«Una verso il Fischio, una sopra il lago, una prima delle canne, una sulla via del coro. Scaldale con la mano e senti.»","hint":"Raccogli quattro parole gelate. Brillano nella neve, lungo le piste.","go":"Trova le parole nella neve",
		"thanks":"Ondina le posa sul davanzale, al sole che non c’è.\n\nI bambini si avvicinano. Una scheggia si scioglie e dice «ti aspetto a cena», con la voce di un uomo che non c’è più da cinquant’anni.\n\nNessuno ride. Poi una bambina risponde, piano: «Arrivo.»","later":"«Le abbiamo messe in ordine alfabetico. “Amore” e “asino” sono vicine. Ci sembra giusto.»",
		"sheets":[["UNA PAROLA NELLA NEVE","Il ghiaccio si scalda nella tua mano e parla con una voce di donna:\n\n«Chiudi la stalla, che si raffredda il vitello.»"],["UNA PAROLA NELLA NEVE","Una voce di uomo, a mezza strada tra il riso e la vergogna:\n\n«Ti aspetto a cena. Ho bruciato tutto. Vieni lo stesso.»"],["UNA PAROLA NELLA NEVE","Una voce di bambino, lontana, che chiama:\n\n«Guardate! Guardate come scivolo!»"],["UNA PAROLA NELLA NEVE","Molte voci insieme, poi una sola, tranquilla:\n\n«Shhh. Adesso comincia.»"]]},
	{"kind":"seek","icon":"paw","tint":"7a5a3a","task":"Il cane senza voce","points":[Vector2(-132,38),Vector2(-160,6),Vector2(-176,-34),Vector2(-150,-92)],"area":[Vector2(-126,42),Vector2(-156,10),Vector2(-172,-30),Vector2(-146,-88)],"verb":"Osserva","sound":"cloth",
		"ask":"«Si chiama Tuono. Abbaiava che tremavano i vetri. Poi un giorno ha aperto la bocca e gli è caduto l’abbaio per terra, come un sasso.»\n\nZeno tiene in mano un guinzaglio vuoto.\n\n«Si è offeso. È andato via. Non posso chiamarlo, capisci? Se lo chiamo il nome gela e cade. Ma le impronte ci sono. Quelle non fanno rumore.»",
		"yes":"Seguo le impronte","wait":"«Le impronte partono a ovest del paese. Tre zampe leggere e una pesante: è lui.»","hint":"Segui le impronte del cane, a ovest del paese. Ogni traccia dice dove andare dopo.",
		"clues":["Le prime impronte partono a ovest di Sottovoce, dove la neve è più alta.","Le impronte girano due volte su se stesse, poi scendono verso ponente.","Qui si è sdraiato. La neve ha la forma di un cane grande. Poi ha ripreso verso nord.","Peli grigi su un sasso, e un odore di lana. Le impronte salgono verso il ghiaione."],"near":["Cerca a ovest del paese","Segui le impronte verso ponente","Segui le impronte verso nord","Segui le impronte fino al ghiaione"],
		"sheets":[["LE PRIME IMPRONTE","Tre zampe leggere e una pesante. Il cane ha girato due volte su se stesso, come fanno prima di decidere.\n\nPoi ha deciso: ponente."],["UN GIACIGLIO","La neve ha la forma di un cane grande. In mezzo c’è un pezzo di ghiaccio, tondo. Lo avvicini all’orecchio.\n\n«Bau.»\n\nLo metti in tasca."],["PELI SUL SASSO","Si è grattato qui. Poi ha sentito qualcosa, e ha corso verso il ghiaione."],["TUONO","Il cane è seduto davanti a un agnello mezzo sepolto, e lo tiene al caldo con la pancia. Non si è offeso: stava lavorando.\n\nGli dai il pezzo di ghiaccio. Lo mastica, ci pensa. Poi abbaia, una volta sola, e dal ghiaione scende un filo di neve.\n\nTorna verso il paese senza aspettarti, con l’agnello per la collottola."]],
		"thanks":"Tuono è già accanto al fuoco, e fa finta di niente.\n\nZeno gli gratta la testa. Apre la bocca per chiamarlo, si ferma, e invece batte due volte la mano sulla gamba. Il cane si alza subito.\n\n«Ma guarda. Bastava questo.»","later":"«Ha abbaiato alla luna. Un pezzo di grondaia è venuto giù. Bravo, Tuono.»"},
	{"kind":"timed","icon":"candle","tint":"c79a3a","task":"Le lampade nella tormenta","points":[Vector2(-78,82),Vector2(-88,100),Vector2(-108,106),Vector2(-128,98),Vector2(-136,80),Vector2(-130,60)],"lap":19.,"begin":"Lampade • Accendi le altre prima che la prima si spenga","late":"La prima lampada si è spenta • Ricomincia dal principio","go":"Raggiungi la lampada",
		"ask":"«Sei lampade intorno al paese. Quando sono tutte accese chi torna dal bosco vede un cerchio, e sa che dentro c’è la minestra.»\n\nElvira ha i guanti bruciati sulle dita.\n\n«Ma il vento è furbo. Io accendo la sesta e lui spegne la prima. Sono sessant’anni che mi prende in giro. Tu corri più di me.»",
		"yes":"Le accendo io","wait":"«Parti da quella vicino a casa mia e fai il giro. Non fermarti a guardare quanto è bello.»","hint":"Tocca le sei lampade in ordine, di corsa. Il tempo parte dalla prima.",
		"thanks":"Dalla porta di Elvira si vede un cerchio di sei fuochi, intero.\n\nLei lo guarda finché non le lacrimano gli occhi, e dà la colpa al vento.\n\n«Sessant’anni. Adesso mi toccherà trovarmi un altro nemico.»","later":"«Ieri sono tornati in due che non aspettavamo. Hanno visto il cerchio.»"},
	{"kind":"watch","icon":"axe","tint":"8c4a3a","task":"La notte di guardia","points":[Vector2(52,132)],"ring":9.,"lap":42.,"waves":[[0,0],[1,0,0],[1,1,2]],"verb":"Ravviva","sound":"gush","begin":"Il fuoco prende • Resta nel cerchio finché non fa giorno","late":"Il fuoco si è spento • Riaccendilo e resta vicino","go":"Raggiungi il fuoco nel bosco bianco",
		"ask":"«Nel bosco bianco ho lasciato un fuoco e sei tronchi. Il fuoco serve a chi si perde. I tronchi servono a me.»\n\nBruno parla guardandosi le mani, che sono grandi e non sanno stare ferme.\n\n«Quelli nel ghiaccio lo sentono scoppiettare e vengono a spegnerlo. Non sono cattivi. Hanno paura del rumore. Io però ho paura di loro. Mi tieni acceso il fuoco per un po’?»",
		"yes":"Faccio io la guardia","wait":"«A sud-est, oltre il lago. Ravvivalo e resta vicino. Se ti allontani lo spengono.»","hint":"Ravviva il fuoco nel bosco bianco e resta nel cerchio per quarantadue secondi. Verranno a spegnerlo.",
		"thanks":"«Ho visto il fumo tutta la notte.» Tarcisio ti mette in mano una tazza calda.\n\n«Stamattina è uscita una dal bosco. Era persa da tre giorni. Ha detto: c’era una luce. Io non le ho detto che eri tu. Dovevo?»\n\nCi pensa. «Glielo dico.»","later":"«Adesso facciamo i turni. Il mio è il mercoledì.»"},
	{"kind":"hunt","icon":"music-note","tint":"5a4a9c","task":"Le tre prime voci","camps":[8,7,6],"go":"Trova una delle tre prime voci",
		"ask":"«Il coro aveva tre prime voci: il Basso, la Contralto e il Tenore. Sono uscite dal ghiaccio e girano. Cantano da sole, ognuna per conto suo, ed è una cosa terribile da sentire.»\n\nMadre Clelia tiene una corda in mano. In cima non c’è più niente.\n\n«Non sono loro. Sono la nota che gli è rimasta dentro. Falla finire. Io di solito suonerei la campana, per questo. Fai tu.»",
		"yes":"Le faccio tacere","wait":"«Il Basso sta a nord-ovest, sotto il ghiaione. La Contralto a sud-est. Il Tenore a nord-est, più in là delle canne. Ovviamente: più in là di tutti.»","hint":"Tre nemici con un nome portano l’ultima nota del coro: a nord-ovest, a sud-est e a nord-est.",
		"thanks":"Madre Clelia tira la corda tre volte, piano, con il braccio di chi l’ha fatto per tutta la vita.\n\nNon suona niente. Lei ascolta lo stesso, fino in fondo a tutti e tre i rintocchi.\n\n«Ecco. Adesso sono morti bene.»","later":"«Mi hanno promesso una campana nuova. Piccola. Con una voce da capra.»"},
	{"kind":"gather","icon":"treasure-chest","tint":"b5803f","task":"Regali sotto la neve","points":[Vector2(140,122),Vector2(16,-134),Vector2(-34,-8)],"verb":"Scava","sound":"open","words":"Hai trovato un regalo","trap":[0,1],
		"ask":"«Era la notte dei regali, quando è venuta giù. Ognuno aveva nascosto il suo. Io so dove, perché facevo la spia. Avevo sette anni.»\n\nAnselmo ti disegna una mappa sul palmo della mano, con un dito gelato.\n\n«Ne mancano tre. Le persone a cui andavano sono vecchie come me, o sono in chiesa. Portameli. Poi decidiamo se è meglio saperlo o no.»",
		"yes":"Vado a scavare","wait":"«Uno sotto il bosco bianco, uno al priorato, uno sulla strada delle canne. Scava piano. C’è sempre qualcuno che dorme lì vicino.»","hint":"Scava i tre regali: nel bosco bianco, al priorato e sulla strada delle canne. Il rumore sveglia chi dorme.","go":"Raggiungi un regalo sepolto",
		"thanks":"Un trenino di legno. Un paio di guanti rossi, minuscoli. Una lettera chiusa, con scritto «a Sibilla».\n\nAnselmo li guarda a lungo.\n\n«La lettera è di suo marito. Era in chiesa. Lei non sa che c’è. Ha smesso di aspettare qualcosa trent’anni fa, e le è costato molto.»\n\n«Io ho sempre fatto la spia. Stavolta non so.»",
		"ends":[["Dai la lettera a Sibilla","Sibilla la apre con il coltello del pane. Legge. La piega. La riapre.\n\n«C’è scritto che ha comprato il pesce per domani» dice. «Solo questo. E che gli dispiace per ieri. Non mi ricordo che cosa era successo ieri.»\n\nRide, e i pezzi di ghiaccio le cadono tutti intorno, e nessuno le dice di fare piano."],["Tieni la lettera sotto la neve","Anselmo annuisce. Rimette la lettera dov’era e ci batte sopra la neve con la mano, come si fa con una coperta.\n\n«Allora questo segreto è di due persone. Pesa la metà.»\n\nI guanti rossi li tiene lui. Dice che gli stanno. Non gli stanno."]],
		"later":["«Sibilla ha comprato il pesce. Ne ha preso per due. Poi mi ha invitato.»","«Il segreto sta bene. Ogni tanto passo a trovarlo.»"]},
]
