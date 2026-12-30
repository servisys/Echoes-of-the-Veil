extends RefCounted

# What stands and what is asked in Il Largo, apart from its village: that is
# in largo_vita_testi.gd. The rules are in aperto.gd and largo.gd.
const Husk = preload("res://husk.gd")
const TITLE := "Il Largo"
const CHAPTER := "Il Largo"
const ICON := "compass-rose"
const TINT := "4f7f92"
const SPARK := "bfe6ea"
const BODIES := ["mira","smith","rune","ferry","husk"]
const MUSIC := ["riva","riva","riva","riva"]
enum {CRAB,SAILOR,WRECKER,PILOT,DIVER,QUEEN}
const FOES := [
	["Sciacallo di relitti",Husk.HUSK,95,13,"4a6a72",false,""],
	["Marinaio insabbiato",Husk.HUSK,120,14,"c8c0a8",false,""],
	["Fiocinatore a secco",Husk.HARPOONER,130,15,"5a7a86",false,""],
	["Il Pilota Cieco",Husk.CAPTAIN,430,17,"c8c0a8",true,"Rotta di collisione"],
	["Il Palombaro Vuoto",Husk.DIGGER,470,18,"3f6a7a",true,"Passo di piombo"],
	["La Regina dei Granchi",Husk.MOURNER,390,17,"a4564e",true,"Chele e corona"],
]
const CAMPS := [
	[Vector2(-18,-48),[CRAB,CRAB]],
	[Vector2(134,18),[SAILOR,SAILOR,WRECKER]],
	[Vector2(-60,-6),[CRAB,WRECKER]],
	[Vector2(54,136),[PILOT,SAILOR,SAILOR]],
	[Vector2(168,-116),[DIVER,SAILOR,WRECKER]],
	[Vector2(-92,-104),[QUEEN,CRAB,CRAB]],
	[Vector2(-70,136),[CRAB,CRAB,WRECKER]],
	[Vector2(164,98),[SAILOR,WRECKER,SAILOR]],
	[Vector2(18,-124),[SAILOR,SAILOR]],
]
# ---------------------------------------------------------- where things are
const TOWERS := [[Vector2(-176,-20),"Vedetta del banco alto"],[Vector2(54,146),"Vedetta delle navi"],[Vector2(178,-40),"Vedetta di levante"],[Vector2(-50,-104),"Vedetta dell’orlo"]]
const HOARDS := [Vector2(-166,-66),Vector2(-128,142),Vector2(26,140),Vector2(176,110),Vector2(140,22),Vector2(178,-124),Vector2(-100,-104),Vector2(-24,-54),Vector2(72,90),Vector2(-190,40)]
const SIGNS := [[Vector2(-117,92),["Chiglia","Boa Secca"]],[Vector2(0,55),["Le Navi Ferme","La Balena"]],[Vector2(-104,8),["Bosco di corallo","La Fossa"]],[Vector2(-10,-12),["Asta del Mare","La Fossa"]],[Vector2(122,64),["La Balena","Asta del Mare"]]]
const PLACES := []
const REHEARSE := Vector2(6,6)
# Name, trade, place, body, colour of the clothes, hair, size.
const FOLK := [
	["Barbara","CERCA NAVI",Vector2(-24,63.4),"mira",Color(.55,.7,.75),Color("5a4636")],
	["Fedro","CORRE COL VENTO",Vector2(-159,109.6),"smith",Color(.75,.55,.35),Color(.3,.22,.16)],
	["Teresa","LEGGE LE BOTTIGLIE",Vector2(-30.4,-3.6),"rune",Color(.8,.75,.9),Color("b8a894")],
	["Rosso Nevio","ULTIMO FARISTA",Vector2(111,69.4),"ferry",Color(.8,.35,.3),Color(1.1,.95,.85)],
]
# ------------------------------------------------------------------- the way
const BOARD := "Salpa"
const BOARD_YES := "Molla gli ormeggi"
const BOARD_HEAD := "LA VELA SULLE RUOTE"
const BOARD_WORDS := ["Una barca senza chiglia, montata su quattro ruote da carro. La vela tira verso ponente, dove il fondale scende e non si vede più la fine.\n\nSul timone qualcuno ha inciso: «Di qua si andava al largo. Si va ancora.»","La vela sulle ruote ti aspetta. Il vento, qui, soffia sempre dalla stessa parte. A tornare ci pensa lui, con un giro largo."]
const WAY := ["Raggiungi la vela sulle ruote, oltre l’arco di sale","F Sali sulla vela","È sulla riva del mare senza acqua, vicino all’arco."]
const BACK_WAY := "Torna alla vela sulle ruote"
const BACK_DO := "Torna a riva"
const BACK_HELP := "Il fondo del mare aperto: un paese dentro le chiglie, le navi ferme, il bosco di corallo, la Fossa a nord."
const JOURNAL := ["Una vela sulle ruote aspetta oltre l’arco di sale.","Il fondo del mare aperto."]
const GIFTS := [{},{},{},{}]
const FALLEN_LATER := ["","","",""]
const FOE_HELP := ""
# Sky, fog and light: high, white, with the haze of something that evaporated.
const AIR := [
	{"low":"c4b6a2","mid":"7d98a6","top":"32506a","hill":"8b9290","fog":.0068,"mist":"94a09e","shade":"c2ccd2","from":Vector3(-42,150,0),"light":"ffe8cc","force":.92,"cloud":.4,"sun":.5,"stars":.0,"thick":3.4,"noon":.5}]
# --------------------------------------------------------------- the errands
const ERRANDS := [
	{"kind":"hunt","icon":"skull","tint":"8c4a3a","task":"Tre che navigano ancora","camps":[3,4,5],"go":"Trova uno dei tre",
		"ask":"«Io cerco navi. Le trovo, le segno, prendo il nome e il porto. A casa qualcuno aspetta ancora, e un nome è già qualcosa da mettere nel cassetto.»\n\nBarbara ha un quaderno gonfio di sabbia.\n\n«Ma ce ne sono tre che non si lasciano segnare. Il Pilota crede di essere in mare. Il Palombaro cammina in fondo alla Fossa. E i granchi, nel corallo, si sono fatti una regina. Fermali, e io chiudo tre pagine.»",
		"yes":"Li fermo io","wait":"«Il Pilota è a sud, tra le navi. Il Palombaro in fondo alla Fossa, a levante. La Regina a nord, oltre il corallo.»","hint":"Tre nomi da segnare: a sud tra le navi, a nord nel corallo e in fondo alla Fossa.",
		"thanks":"Barbara scrive tre nomi, con calma, la lingua tra i denti.\n\n«Il Pilota aveva una moglie a Senzavolto. Il Palombaro non aveva nessuno, l’ho scritto lo stesso.» Volta pagina.\n\n«La Regina era la gatta di bordo della Santa Prudenza. Con la corona, hai visto? Gliel’avevano fatta i mozzi, con un barattolo.»","later":"«Centododici navi. Me ne mancano poche. Poi faccio il giro delle case.»"},
	{"kind":"timed","icon":"run-fast","tint":"b5803f","task":"Bordeggio a terra","horse":true,"points":[Vector2(-140,103),Vector2(-128,130),Vector2(-86,141),Vector2(-40,127),Vector2(-2,96),Vector2(-10,57),Vector2(-52,60)],"lap":31.,"begin":"Gavitelli • Passali tutti prima che il vento cambi","late":"Il vento è girato • Ricomincia dal primo","go":"Raggiungi il gavitello",
		"ask":"«Tu vedi sabbia. Io vedo un campo di regata.»\n\nFedro ha il naso spellato e una bandierina in tasca per sentire il vento.\n\n«Sette gavitelli, li hanno lasciati a segnare un canale. Mio padre li faceva in barca. Io in vela, con le ruote. Trentun secondi. A cavallo non ci ha mai provato nessuno, perché a nessuno serve. Per questo te lo chiedo.»",
		"yes":"Preparo il cavallo","wait":"«Dal gavitello qui a levante, poi giù a sud e su di nuovo verso il paese. A cavallo, eh. A piedi il vento ride.»","hint":"A cavallo, passa i sette gavitelli in ordine. Il tempo parte dal primo.",
		"thanks":"«L’ho visto dalla polvere!» Fedro salta sul posto. «Hai tagliato il quarto a filo. A filo! Come mio padre.»\n\nSi ferma, tira fuori la bandierina, la guarda pendere.\n\n«Lui diceva che il vento non se n’è andato con l’acqua. È rimasto. E uno che resta, prima o poi, ti porta da qualche parte.»","later":"«Ventinove secondi, ieri. In vela. Ma ho barato: era discesa.»"},
	{"kind":"gather","icon":"script-text","tint":"6a7ac0","task":"Posta mai arrivata","points":[Vector2(-44,18),Vector2(28,8),Vector2(-150,-34),Vector2(-34,-74),Vector2(62,16)],"verb":"Apri","sound":"cloth","words":"Hai preso una bottiglia","go":"Trova una bottiglia con dentro un foglio",
		"sheets":[["PRIMA BOTTIGLIA","«A chi trova: siamo su un’isola. È bella. Non venite, siamo in due e stiamo bene. Mandate solo del caffè.»"],["SECONDA BOTTIGLIA","«Capitano, ho sbagliato rotta tre giorni fa e non sapevo come dirglielo. Glielo scrivo qui, così l’ho detto.»"],["TERZA BOTTIGLIA","Il disegno di un bambino: una casa, quattro persone, un cane più grande della casa. Dietro, un indirizzo di Valbruma."],["QUARTA BOTTIGLIA","«Oggi il mare era così piatto che ho avuto paura. Come quando uno trattiene il fiato prima di dirti una cosa.»"],["QUINTA BOTTIGLIA","Un foglio bianco. Qualcuno l’ha arrotolato, chiuso, affidato al mare. In fondo, piccola, una firma."]],
		"ask":"«Quando è andata via l’acqua sono rimaste le bottiglie. Centinaia. Ognuno che scrive pensa di essere il solo.»\n\nTeresa ha gli occhiali legati con uno spago e una sporta piena di tappi.\n\n«Io le leggo. Tutte. Non rispondo a nessuno, ma le leggo a voce alta, così una volta sono arrivate. Me ne porti cinque? Le mie gambe non fanno più i banchi.»",
		"yes":"Te le porto","wait":"«Si fermano dove il fondo fa un gradino. Due tra qui e le navi, una sul banco alto, una verso la Fossa, una a levante.»","hint":"Cinque bottiglie ferme nella sabbia, al centro e a ponente del Largo.",
		"thanks":"Teresa le legge in piedi, a voce alta, una per una. Il vento prova a portarle via il foglio e lei non lo lascia.\n\nLa quinta, quella bianca, la tiene più a lungo delle altre.\n\n«Ricevuto» dice alla fine. E la rimette in tasca, non nella sporta.","later":"«Il disegno col cane l’ho mandato a Valbruma. Hanno risposto! Il bambino ha quarant’anni e il cane si chiamava Bue.»"},
	{"kind":"watch","icon":"lighthouse-on","tint":"b0506a","task":"L’ultimo faro","points":[Vector2(150,79)],"ring":9.,"lap":42.,"waves":[[0,1],[1,2,0],[0,1,2]],"verb":"Accendi","sound":"gush","begin":"Il fanale prende • Resta nel cerchio finché la lente non è calda","late":"Il fanale si è spento • Riaccendilo e resta vicino","go":"Raggiungi il fanale di Nevio",
		"ask":"«Il mio faro era su uno scoglio. Lo scoglio è lassù.» Indica una montagna di sabbia, molto lontana e molto in alto.\n\nRosso Nevio ha portato giù la lente a spalle. Ci ha messo un anno.\n\n«L’ho montata qui a levante. Ma gli insabbiati, appena vedono luce, credono che ci sia un porto, e corrono. Non sono cattivi. Hanno fretta di arrivare. Tienimeli lontani finché la lente si scalda.»",
		"yes":"Accendo il fanale","wait":"«Poco a levante della balena, sulla strada. Accendi, e resta lì sotto.»","hint":"Accendi il fanale a levante della balena e resta nel cerchio per quarantadue secondi.",
		"thanks":"La luce fa un giro, poi un altro. Passa sulle navi ferme, una per una, come una mano su una fila di teste.\n\n«Ecco» dice Nevio. «Adesso, se qualcuno ha deciso di tornare, sa dove siamo.»\n\nSta zitto per tre giri interi.",
		"ends":[["«Tienila sempre accesa.»","«Sempre è lungo» dice lui. «Va bene.»\n\nLa notte dopo, dal paese, i bambini contano i giri per addormentarsi. Nessuno è mai arrivato oltre venti."],["«Spegnila a mezzanotte. Lasciali dormire.»","Nevio ci pensa. Guarda gli insabbiati, seduti in fila oltre la luce, con la faccia tranquilla di chi vede la costa.\n\n«Hai ragione» dice. «Un porto, la notte, sta zitto.»"]],
		"later":["«Diciassette giri al minuto… no, diciassette all’ora. Non sono più bravo con i numeri. Con la luce sì.»","«A mezzanotte la spengo. Loro si siedono, e aspettano la mattina. Prima camminavano sempre.»"]},
]
