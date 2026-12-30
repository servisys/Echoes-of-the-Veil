extends RefCounted

# What stands and what is asked in Le Affiorate, apart from its village: that
# is in arcipelago_vita_testi.gd. The rules are in aperto.gd.
const Husk = preload("res://husk.gd")
const TITLE := "Le Affiorate"
const CHAPTER := "Le Affiorate"
const ICON := "waves"
const TINT := "3f8a86"
const SPARK := "b8f0dc"
const BODIES := ["mira","smith","rune","ferry","husk"]
const MUSIC := ["riva","riva","riva","riva"]
enum {WASHED,HOOK,WRECKER,CAPTAIN,SPOUSE,HARPOON}
const FOES := [
	["Portato a riva",Husk.HUSK,70,10,"6fa39a",false,""],
	["Uncino della Falsaluce",Husk.HARPOONER,85,11,"a87a4a",false,""],
	["Chi spoglia gli affogati",Husk.THIEF,80,11,"7a5a6a",false,""],
	["Il Capitano Senza Scusa",Husk.CAPTAIN,310,13,"5a7f9a",true,"Era la rotta giusta"],
	["La Sposa dell’Alta Marea",Husk.MOURNER,290,13,"c8d8d0",true,"Velo d’acqua"],
	["L’Ultimo Baleniere",Husk.HARPOONER,340,14,"7a8a5a",true,"Fiocina e corda"],
]
const CAMPS := [
	[Vector2(-64,-6),[WASHED,WASHED]],
	[Vector2(190,6),[HOOK,WRECKER,WASHED]],
	[Vector2(48,-14),[WASHED,WRECKER]],
	[Vector2(20,136),[CAPTAIN,WASHED,WASHED]],
	[Vector2(172,-138),[SPOUSE,WASHED,WASHED]],
	[Vector2(-144,-144),[HARPOON,HOOK]],
	[Vector2(-188,8),[WASHED,WRECKER]],
	[Vector2(98,148),[WASHED,WASHED,HOOK]],
	[Vector2(64,-122),[WRECKER,WASHED]],
]
# ---------------------------------------------------------- where things are
const TOWERS := [[Vector2(-4,-128),"Vedetta delle facce"],[Vector2(176,-122),"Vedetta del velo"],[Vector2(2,140),"Vedetta del capitano"],[Vector2(194,18),"Vedetta delle isole"]]
const HOARDS := [Vector2(-150,122),Vector2(-192,20),Vector2(-108,-86),Vector2(-134,-146),Vector2(-34,-122),Vector2(74,-124),Vector2(156,-144),Vector2(166,108),Vector2(28,122),Vector2(44,40)]
const SIGNS := [[Vector2(-116,61),["Riparo","Molo"]],[Vector2(1,31),["Pini Grandi","Riparo"]],[Vector2(31,20),["Faro Falso","Faro Vero"]],[Vector2(-58,-14),["La Schiena","Le Facce"]],[Vector2(-14,125),["Riparo","Faro Vero"]]]
const PLACES := []
const REHEARSE := Vector2(6,6)
# Name, trade, place, body, colour of the clothes, hair, size.
const FOLK := [
	["Olimpia","DISEGNA CARTE",Vector2(-150,101),"mira",Color(.5,.7,.6),Color("4a3430")],
	["Ivetta","CORRE SULLA SABBIA",Vector2(8,24),"rune",Color(.95,.7,.45),Color("8a4a2a")],
	["Rosalba","STACCA LE TARGHE",Vector2(12,122),"mira",Color(.6,.6,.8),Color("a89a90")],
	["Sagrestano Pio","SUONA PER CHI TORNA",Vector2(-26,-104),"ferry",Color(.55,.5,.5),Color(1.1,1.05,1.)],
]
# ------------------------------------------------------------------- the way
const BOARD := "Salpa"
const BOARD_NEW := "Verso le isole che non c’erano"
const BOARD_YES := "Sali sulla barca"
const BOARD_HEAD := "LA BARCA NERA"
const BOARD_WORDS := ["La barca conosce una strada nuova. A nord, dove il lago finiva contro le rocce, adesso continua.\n\nC’è odore di sale.","La barca aspetta che tu dica una strada."]
const WAY := ["Raggiungi la barca nera sulla riva, a est del ponte","F Salpa verso le isole","A nord del lago sono affiorate delle isole."]
const BACK_WAY := "Torna alla barca nera, al molo"
const BACK_DO := "Torna a riva"
const BACK_HELP := "Isole affiorate a nord del lago: da una all’altra si va sulle lingue di sabbia. Dove l’acqua è scura non si passa."
const JOURNAL := ["A nord del lago sono affiorate delle isole. La barca nera sa la strada.","Isole affiorate, e il mare che era sparito."]
const GIFTS := [{},{},{},{}]
const FALLEN_LATER := ["","","",""]
const FOE_HELP := ""
# Sky, fog and light: a long evening over water, gold low down and green above.
const AIR := [
	{"low":"efc08a","mid":"84aba4","top":"2c5668","hill":"5f8686","fog":.0052,"mist":"9fb8ae","shade":"8fb0ac","from":Vector3(-34,118,0),"light":"ffe0ae","force":1.02,"cloud":.5,"sun":.6,"stars":.0,"thick":4.2,"noon":.5}]
# --------------------------------------------------------------- the errands
const ERRANDS := [
	{"kind":"hunt","icon":"skull","tint":"8c4a3a","task":"Tre isole senza nome","camps":[3,4,5],"go":"Trova chi tiene l’isola",
		"ask":"«Ho disegnato diciassette isole. Tre le ho dovute lasciare in bianco, perché ogni volta che sbarco qualcuno mi rincorre.»\n\nOlimpia ha inchiostro fino ai gomiti.\n\n«A sud c’è un capitano che spiega a tutti che la rotta era giusta. A nord-est una sposa bagnata. A nord-ovest uno con la fiocina, che cerca ancora la sua balena. Liberami le isole, e ci metto un nome.»",
		"yes":"Ti libero la carta","wait":"«Il Capitano a sud, la Sposa a nord-est, il Baleniere a nord-ovest, dietro la Schiena.»","hint":"Tre isole tenute da qualcuno: a sud, a nord-est e a nord-ovest.",
		"thanks":"Olimpia intinge la penna e scrive piano, con la lingua fuori: Isola del Torto. Isola del Velo. Isola di Chi Aspettava.\n\n«Una carta» dice «è l’unico posto dove si può restare senza dare fastidio a nessuno.»\n\nSoffia sull’inchiostro. «Ecco. Adesso ci sono.»","later":"«Stanotte ne è affiorata un’altra. Piccola. Ci sta una sedia. L’ho chiamata Sedia.»"},
	{"kind":"timed","icon":"run-fast","tint":"d0803f","task":"Prima che l’acqua copra","points":[Vector2(4,31),Vector2(11,54),Vector2(17,74),Vector2(18,92),Vector2(17,110),Vector2(9,126)],"lap":24.,"begin":"La sabbia è scoperta • Corri a sud","late":"L’acqua ha chiuso la strada • Riparti dal primo palo","go":"Raggiungi il palo",
		"ask":"«Il pane, le lettere, le medicine. Tutto a piedi, sulle lingue di sabbia, tra un’onda e quella dopo.»\n\nIvetta si allaccia le scarpe intorno al collo.\n\n«Verso sud ho messo sei pali. Se li tocchi tutti prima che l’acqua torni, il mestiere sai farlo. Il mio record è ventidue. Non battermi. O battimi, ma non dirlo in paese.»",
		"yes":"Vado io","wait":"«Il primo palo è qui, dove comincia la sabbia. Poi sempre a sud, e non guardare l’acqua: lei guarda te.»","hint":"Tocca i sei pali in ordine, di corsa verso sud. Il tempo parte dal primo.",
		"thanks":"«Le scarpe!» strilla Ivetta. «Hai corso CON LE SCARPE! Ma allora sei un mostro.»\n\nRide, ti guarda le orme che si riempiono d’acqua, una dopo l’altra.\n\n«Vedi? Dopo un minuto non si sa più chi è passato. Per questo mi piace. Portare le cose e non lasciare niente.»","later":"«Ventuno! Scalza, col pane sotto braccio. Il pane è bagnato. Però ventuno.»"},
	{"kind":"gather","icon":"script-text","tint":"6a7ac0","task":"Come si chiamavano","points":[Vector2(-10,123.6),Vector2(56,139.4),Vector2(97,141),Vector2(130,123),Vector2(17.8,97)],"verb":"Stacca","sound":"latch","words":"Hai staccato una targa","go":"Trova la targa di una barca",
		"sheets":[["LA PRIMA TARGA","«BUONA FORTUNA». Sotto, a coltello, una mano diversa: «grazie, altrettanto»."],["LA SECONDA TARGA","«TERESA II». Della Teresa I nessuno, in paese, vuole parlare."],["LA TERZA TARGA","«INAFFONDABILE». Il legno è gonfio d’acqua. Qualcuno, dopo, ha aggiunto un punto interrogativo."],["LA QUARTA TARGA","Il nome è stato raschiato via. Al suo posto, inciso con cura: «casa»."],["LA QUINTA TARGA","«PAZIENZA». È ancora inchiodata dritta."]],
		"ask":"«Quelli della Falsaluce prendono il carico. Il legno lo bruciano. La targa la lasciano, perché non si vende.»\n\nRosalba tiene un piede di porco come altri tengono un ombrello.\n\n«Io le raccolgo. Una barca che ha perso il nome non è mai arrivata e non è mai partita. Me ne mancano cinque, lungo la strada di sud. Le hanno inchiodate ai pali.»",
		"yes":"Le stacco io","wait":"«Lungo la strada di sud: una qui a ponente, una verso il lago di mezzo, le altre andando a levante, fino al Faro Vero.»","hint":"Cinque targhe di barche, lungo le lingue di sabbia del sud.",
		"thanks":"Rosalba le appoggia in fila contro un pino, col nome in fuori.\n\n«Buona Fortuna. Teresa. Inaffondabile. Casa. Pazienza.»\n\nLe legge due volte, come un appello. Alla seconda, giureresti che qualcosa, tra i rami, abbia risposto: presente.","later":"«Il proprietario della Inaffondabile è vivo! Fa il fornaio. Dice che di barche non vuole più sentir parlare.»"},
	{"kind":"watch","icon":"bell-ring","tint":"b08a40","task":"La campana di nebbia","points":[Vector2(-18,-122)],"ring":9.,"lap":40.,"waves":[[0,0],[2,0,1],[0,1,0]],"verb":"Suona","sound":"bell","begin":"La campana parla • Resta nel cerchio finché non arrivano","late":"La campana si è zittita • Suonala di nuovo e resta lì","go":"Raggiungi la campana tra le facce",
		"ask":"«Quando c’è nebbia, si suona. Lo sa anche un bambino. Uno in mare sente la campana e dice: di là.»\n\nIl sagrestano ha una fune arrotolata al polso, consumata.\n\n«Solo che la sentono anche quelli che in mare ci sono rimasti. E vengono su pure loro. Io non ho il cuore di cacciarli e non ho il braccio per tenerli. Suona tu. Quaranta secondi. Là fuori, stasera, c’è una barca vera.»",
		"yes":"Suono io","wait":"«In mezzo alle facce di pietra, dalla parte dell’acqua. Tira, e resta lì.»","hint":"Suona la campana a nord delle facce e resta nel cerchio per quaranta secondi.",
		"thanks":"Una barca viene fuori dalla nebbia come un dente. Dentro ci sono due ragazzi, un cane, e un silenzio enorme.\n\n«Di là» dice il più piccolo, e indica la campana. «Te l’avevo detto. Di là.»\n\nPio si gira a sciogliere un nodo che non c’è.",
		"ends":[["«Suonala ogni notte. Per tutti.»","«Anche per gli altri?»\n\nAnche per gli altri.\n\nDa allora certe mattine sulla riva ci sono impronte che escono dall’acqua, arrivano fino alle facce, si siedono, e tornano indietro. Non hanno mai fatto male a nessuno."],["«Suonala solo con la nebbia.»","Pio annuisce, con sollievo e con un po’ di vergogna.\n\n«Gli altri» dice «ormai dormono. Svegliarli per niente non è carità.»\n\nQuella notte il cielo è limpido, e nessuno sale."]],
		"later":["«Stanotte erano in undici, seduti. Uno batteva il tempo col piede.»","«Sereno da una settimana. Mi annoio. È una cosa bellissima.»"]},
]
