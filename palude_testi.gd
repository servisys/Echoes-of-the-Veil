extends RefCounted

# What stands and what is said in the Bassa dei Lumi. The rules are in palude.gd.
const Ground = preload("res://palude_terra.gd")
const TITLE := "Bassa dei Lumi"
const CHAPTER := "La Bassa dei Lumi"
const ICON := "mushroom"
const TINT := "3f8f86"
const SPARK := "7ff0d0"
const BODIES := ["mira","smith","rune","ferry","husk","grave","name"]
const MUSIC := ["isola","riva","isola","isola"]
# ---------------------------------------------------------- where things are
const TOWERS := [[Vector2(-150,14),"Vedetta del fiume"],[Vector2(64,142),"Vedetta dei cappelli"],[Vector2(-60,-128),"Vedetta dei giunchi"],[Vector2(180,56),"Vedetta del vuoto"]]
const HOARDS := [Vector2(-150,-40),Vector2(-40,138),Vector2(-30,-148),Vector2(156,-126),Vector2(166,136),Vector2(24,6),Vector2(-88,144),Vector2(124,-54),Vector2(176,-154),Vector2(-52,-26)]
const SIGNS := [[Vector2(-59,63),["I Tre Funghi","Fondolume"]],[Vector2(-99,5),["Fuochi fatui","Fondolume"]],[Vector2(15,48),["Bracieri","Cerchio"]],[Vector2(80,28),["Palco spento","Cerchio"]],[Vector2(-152,115),["Fondolume"]],[Vector2(-1,-22),["Bracieri","Fuochi fatui"]]]
const PLACES := ["Fuochi fatui","Via dei bracieri","Cerchio dei funghi"]
const SITE_REACH := [18.,14.,14.]
const REHEARSE := Vector2(-16,2)
# Name, trade, place, body, colour of the clothes, hair, size.
const FOLK := [
	["Cosima","RETAIA",Vector2(-76.5,63),"mira",Color(.55,.85,.8),Color("4a3428")],
	["Nino","SETTE ANNI",Vector2(-96.5,64.4),"smith",Color(.8,.62,.35),Color(.4,.28,.18),.66],
	["Gualtiero","BARCAIOLO",Vector2(-105,80),"ferry",Color(.6,.5,.42),Color(1.2,1.15,1.1)],
	["Gemma","SPEZIALE DEI FUNGHI",Vector2(-77.4,77.6),"mira",Color(.85,.62,1.05),Color("c08a4a")],
	["Don Celso","PARROCO SENZA CHIESA",Vector2(-90.4,60),"smith",Color(.35,.36,.42),Color(.75,.74,.72)],
	["Zelinda","ASPETTA",Vector2(-72.4,69.6),"rune",Color(.95,.75,.7),Color("b8b4b0")],
	["Delfina","CUSTODE DEL REGISTRO",Vector2(-86,75.6),"rune",Color(.6,.9,.85),Color("9a948c")],
	["La Smemora","QUELLA CHE TIENE",Vector2(160,-24),"rune",Color(.7,.6,1.1),Color("d8d4e8")],
]
# ------------------------------------------------------------------- the way
const BOARD := ""
const BOARD_NEW := "Bassa dei Lumi, giù per il fiume"
const BOARD_YES := "Lascia andare la barca"
const BOARD_HEAD := "LA BARCA NERA"
const BOARD_WORDS := ["La barca nera tira la corda verso sud, dove il lago si svuota in un fiume senza nome.\n\nLaggiù ci sono delle luci. Tante, basse, verdi e viola. Ogni tanto una si spegne, e tu non ricordi più quale fosse.","La barca conosce la strada. Anche se la strada non conosce più sé stessa."]
const WAY := ["Raggiungi la barca nera sulla riva di Mira","F Scegli la Bassa dei Lumi",""]
const BACK_WAY := "Torna alla barca nera"
const MEET_HELP := "Fondolume sta sulle palafitte, in fondo al pontile. Delfina è al centro della piazza."
# ----------------------------------------------------------------- the story
const WISE_ASK := "Che cosa avete dimenticato?"
const WISE_YES := "Riporto i tre lumi"
const WISE := [
	"Una donna tiene in braccio un registro grande come un bambino. Lo apre per scrivere il tuo nome. Tutte le pagine sono bianche.\n\n«Benvenuto a Fondolume. Io sono Delfina. Ce l’ho scritto sulla mano, guarda.»\n\n«Qui si sta bene. Nessuno litiga, perché nessuno si ricorda di che cosa. Però ogni sera, a una certa ora, piangiamo tutti insieme. E nessuno sa perché.»",
	"Delfina abbassa la voce, come se il registro potesse sentirla.\n\n«Una cosa la so. L’ho incisa sotto il tavolo, prima che la nebbia passasse. C’è scritto: “L’abbiamo chiamata noi.”»\n\n«La nebbia ha un nome. La Smemora. Si è presa tre lumi, e in quei lumi c’è quello che le abbiamo dato. Uno è tra i fuochi fatui, uno in fondo ai bracieri, uno nel cerchio dei funghi.»\n\n«Riportali. Se poi non ci piace, vorrà dire che ce lo meritiamo.»"]
const WISE_STEPS := ["«Tre lumi. I fuochi fatui a ovest, i bracieri a nord, il cerchio a levante. Me lo sono scritta sul braccio, così se me lo richiedi non faccio brutta figura.»","«Adesso mi ricordo una barca. C’erano dei bambini, sulla barca. E noi…»\n\nChiude il registro.\n\n«Vai al palco spento, a levante. Lei è lì. Chiedile il resto. Io non sono sicura di volerlo scrivere.»","«La nebbia si è seduta. Non l’avevo mai vista seduta. Ha un’aria molto stanca, per essere una cosa che non c’è.»"]
const WISE_AFTER := ["","«L’abbiamo scritto tutto. Ventitré nomi. Non li sapevamo, siamo andati a leggerli sulla barca.»\n\n«Adesso la sera piangiamo sapendo perché. Fa più male. È molto meglio.»","«Stamattina ho aperto il registro e ho cominciato una pagina nuova. Ho scritto: “Bel tempo.”»\n\n«C’è una sedia vuota a ogni tavolo. Non sappiamo per chi. Le teniamo pulite.»","«Tu lo sai, vero? Quello che abbiamo fatto. Lo vedo da come ci guardi. Con gentilezza.»\n\n«Non dircelo. Però torna a trovarci, ogni tanto. Così pesa un po’ meno.»"]
const FREED := ["Il fuoco vero ti segue • «Avevano una lanterna sola, sulla barca»","Il grande braciere arde • «Vedevano le nostre luci. Venivano verso di noi»","I cinque funghi respirano insieme • «Le abbiamo spente noi, le luci»"]
const ALL_FREED := "I tre lumi sono riuniti • La Smemora ti aspetta al palco spento"
const TRIALS_HELP := "Tre lumi, in ordine libero: i fuochi fatui a ovest, i bracieri a nord, il cerchio dei funghi a levante."
const FOE_HELP := "Gli annegati sono legati a due a due. Se ne cade uno solo, l’altro lo ritira su: falli cadere vicini nel tempo."
const BOSS_HEAD := "LA SMEMORA"
const BOSS_WORDS := "Un palco di legno in mezzo all’acqua. Quattro lanterne ai lati. Al centro la nebbia ha preso la forma di una donna, come si prende in prestito un cappotto.\n\n«Mi hanno chiamata loro. Una notte, tutti insieme, a voce bassa. Dicevano: toglicelo. Non riusciamo a dormire.»\n\n«C’era una barca, con gente che scappava. Avevano paura di chi la inseguiva. Hanno spento le lampade, perché la barca non trovasse il pontile. E la barca non l’ha trovato.»\n\n«Io ho preso tutto. Lo tengo io. Pesa, sai. Ma guarda come dormono bene.»\n\n«E adesso arrivi tu, con le tue lucine.»"
const DARE := "La Smemora • «Dimmi il tuo nome. No? Vedi, ho già cominciato.»   Resta nella luce"
const BEATEN := "La Smemora • «Lo sento ancora. Lo sento tutto.»"
const ARENA := "Il palco spento"
const ARENA_WAY := "Raggiungi la Smemora"
const ARENA_HELP := "Fuori dalla luce delle lanterne la vita se ne va piano. Lei le spegne: avvicinati e riaccendile. A metà della sua vita ne spegne due per volta."
const CHOICE_WAY := "Parla con la Smemora"
const KNEELING := "La nebbia si siede sul bordo del palco e lascia penzolare i piedi nell’acqua. Non fanno cerchi.\n\n«Ventitré» dice. «Il più piccolo si chiamava Olmo. Aveva paura del buio. Lo so solo io, capisci? Se lo lascio andare, o torna a loro, o non lo sa più nessuno.»\n\nIn fondo alla palude Fondolume brilla, tranquillo come un presepe.\n\n«Io ho fatto quello che mi hanno chiesto. Adesso chiedo a te. Dove lo metto, tutto questo?»"
const CHOICES := [
	["Restituisci la memoria • Vittoria +6, Difesa +2","SI RICORDANO","La nebbia si alza e va verso il paese, piano, come chi riporta una cosa rotta.\n\nPer un po’ non succede niente. Poi una finestra si accende. Poi un’altra. Qualcuno esce sul pontile e grida, e non è una parola.\n\nPrima che faccia chiaro hanno acceso tutte le lampade che hanno. Ne hanno acceso anche di nuove. La fila arriva fino al fiume.\n\nNon serve più a nessuno. La tengono accesa lo stesso.","Fondolume ricorda"],
	["Lascia che dimentichino • Eco +3, Critico +5%","LA NEBBIA RESTA","«Anche Olmo?» chiede lei.\n\nTu dici di sì. È una parola piccola e ci mette tanto a uscire.\n\nLa Smemora apre le mani e ventitré lucciole salgono, si confondono con le altre, e non sai più quali siano. Il paese dorme. Dorme benissimo.\n\n«Grazie» dice la nebbia. «Di che cosa, non me lo ricordo.»","Nessuno ricorda più"],
	["Porta tu il ricordo • Colpo +3, Sangue +1","LO PORTI TU","Ti mette in mano qualcosa che non si vede. È freddo, e pesa come un bambino che dorme.\n\nVentitré nomi. Adesso li sai. Li saprai quando ti svegli e quando mangi, e quando qualcuno a Fondolume ti offrirà da bere sorridendo.\n\n«Uno solo che ricorda per tutti» dice la Smemora. «Non è giusto. Ma è una bella cosa.»\n\nSe ne va leggera. Tu un po’ meno.","Ricordi tu per loro"]]
const RELICS := ["","Dono • Ogni vittoria cura 6 vita in più, Difesa +2","Dono • Eco +3, Critico +5%","Dono • Colpo +3, ogni crepa rende 1 vita in più"]
const GIFTS := [{},{"cura":6,"difesa":2},{"eco":3,"critico":5},{"colpo":3,"sangue":1}]
const SPOILS := [39,35,38,32]
const FALLEN_LATER := ["","","«Ci conosciamo? Hai una faccia che fa bene.»",""]
const JOURNAL := ["La barca nera conosce un’altra strada, verso sud.","Cerca qualcuno nel paese sulle palafitte.","Riporta i tre lumi presi dalla nebbia","La Smemora aspetta sul palco spento.","Decidi che cosa fare del ricordo di Fondolume.",""]
# Sky, fog and light: before the end, and after each of the three.
const AIR := [
	{"low":"1f4a4c","mid":"14263c","top":"070c1c","hill":"173338","fog":.0115,"mist":"1b3d42","shade":"7fb2bc","from":Vector3(-48,150,0),"light":"a4d4e6","force":.75,"cloud":.55,"stars":.6,"silk":.12,"dusk":.35,"noon":.7,"thick":4.,"veil":"3a8f9a"},
	{"low":"d99a72","mid":"6d6a86","top":"26365a","hill":"6b5a66","fog":.007,"mist":"8a7270","shade":"7f8296","from":Vector3(-20,150,0),"light":"ffd0a0","force":.75,"cloud":.6,"sun":.8,"stars":.25},
	{"low":"5a7480","mid":"33485a","top":"14202f","hill":"3c5560","fog":.017,"mist":"4a636c","shade":"6b8a94","from":Vector3(-55,150,0),"light":"bcd4dc","force":.42,"cloud":.9,"stars":.2,"dusk":.5,"thick":3.},
	{"low":"24305c","mid":"141c44","top":"060818","hill":"1a2444","fog":.0065,"mist":"1c2848","shade":"55689a","from":Vector3(-40,150,0),"light":"a8b8ec","force":.48,"cloud":.2,"stars":1.,"silk":.25,"dusk":.4,"thick":4.,"veil":"5a4ac0"}]
# --------------------------------------------------------------- the errands
const ERRANDS := [
	{"kind":"gather","icon":"candle","tint":"3a7f86","task":"Lanterne alla deriva","points":[Vector2(-126,42),Vector2(-22,28),Vector2(38,96),Vector2(-120,120)],"verb":"Raccogli","sound":"latch","words":"Hai ripreso una lanterna","go":"Cerca le lanterne vicino all’acqua",
		"ask":"«Le mie reti non prendono pesci. Prendono lanterne. Ne ho trovate quattro in un mese, e non sono nostre. Il vetro è diverso, da viaggio.»\n\nCosima tiene il filo tra i denti mentre parla.\n\n«Ne ho viste passare altre quattro. Vanno e vengono con la corrente, si fermano nei giunchi. Me le porti? Non mi piace che stiano fuori da sole.»",
		"yes":"Le riporto","wait":"«Stanno dove l’acqua fa le curve. Una vicino al fiume, le altre tra gli isolotti intorno al paese.»","hint":"Raccogli quattro lanterne da viaggio, ferme tra i giunchi intorno a Fondolume.",
		"thanks":"Cosima le pulisce con la gonna e le mette in fila. Sotto ognuna c’è inciso un nome.\n\n«Ada. Pietro. Rosa. Olmo.» Legge piano. «Non conosco nessuno che si chiami così.»\n\nPoi si asciuga la faccia, e guarda la mano bagnata come se fosse di un’altra.","later":"«Le accendo la sera. Non so perché quattro. Mi sembrano poche.»"},
	{"kind":"seek","icon":"music-note","tint":"4d8f55","task":"Il rospo che sa una canzone","points":[Vector2(-58,96),Vector2(-24,112),Vector2(-42,132),Vector2(-78,132)],"area":[Vector2(-60,92),Vector2(-28,108),Vector2(-40,128),Vector2(-74,134)],"verb":"Ascolta","sound":"whistle",
		"ask":"«C’è un rospo che canta una canzone vera. Con le parole! Cioè, le parole no. Ma si capisce che ci sono.»\n\nNino ha gli stivali di due misure diverse.\n\n«Io non posso uscire dalle assi, sennò la nonna si dimentica che sono uscito e chiude. Vai tu? Canta sempre da un posto diverso. Devi stare zitto e andare dove suona.»",
		"yes":"Vado ad ascoltarlo","wait":"«A sud del paese! Senti il gracidio. Quello bello, non quelli brutti.»","hint":"Segui il canto del rospo a sud di Fondolume. Ogni volta si sposta un po’.",
		"clues":["Il canto viene da sud-est del paese, appena oltre le assi.","Il canto si è spostato a levante, dove passa il sentiero.","Adesso viene da sud. È più lento, come se il rospo pensasse.","Il canto viene da ponente, vicino all’acqua. È l’ultima strofa."],"near":["Cerca a sud-est del paese","Segui il canto lungo il sentiero","Segui il canto verso sud","Segui il canto verso ponente"],
		"sheets":[["PRIMA STROFA","Un rospo grande come una pagnotta gonfia la gola. Quattro note, tonde. Poi ti guarda, salta, e ricomincia più in là."],["SECONDA STROFA","È una ninna nanna. La conosci, o conosci qualcuno che la conosceva."],["TERZA STROFA","Il rospo sbaglia una nota, si ferma, torna indietro e la rifà giusta. Qualcuno gliel’ha insegnata con pazienza."],["ULTIMA STROFA","Sotto il rospo c’è un’assa di barca, e sull’assa una coperta da bambino, piccola, piegata bene.\n\nIl rospo ci dorme sopra. Non ha imparato la canzone in paese."]],
		"thanks":"Fischi a Nino le quattro strofe. Lui le ripete, e alla terza ti corregge.\n\n«Quella la so già. Me la cantava…» Si ferma. «Boh. Qualcuno con le mani fredde.»\n\nLa canta lo stesso, fino in fondo, dondolando gli stivali sull’acqua.","later":"«Gliene ho insegnata una io! Parla di un rospo.»"},
	{"kind":"timed","icon":"run-fast","tint":"b5803f","task":"Il giro dei pali","points":[Vector2(-50,64),Vector2(-26,44),Vector2(4,40),Vector2(26,54),Vector2(6,66),Vector2(-24,68)],"lap":23.,"begin":"Pali • Accendi gli altri prima che il primo si spenga","late":"Il primo palo si è spento • Ricomincia dal principio","go":"Raggiungi il palo",
		"ask":"«Sei pali con la lampada in cima. Segnano il canale buono. Io li accendevo tutti in mezzo minuto, da giovane, saltando da un sasso all’altro.»\n\nGualtiero si guarda le ginocchia con rancore.\n\n«Adesso, quando accendo l’ultimo, il primo si è già spento. E una barca che vede cinque luci va a sbattere sulla sesta. Mi pare che sia già successo. O forse l’ho sognato.»",
		"yes":"Li accendo io","wait":"«Si comincia da quello appena fuori dal paese, a levante. Poi in cerchio.»","hint":"Tocca i sei pali in ordine, di corsa. Il tempo parte dal primo.",
		"thanks":"Dal pontile si vedono sei luci, in fila, ferme.\n\nGualtiero le conta. Le riconta.\n\n«Così sì. Così uno arriva a casa.» E si volta in fretta verso il fiume, dove non c’è nessuna barca.","later":"«Li accendo ogni sera. Uso il bastone lungo. Le ginocchia ringraziano.»"},
	{"kind":"gather","icon":"mushroom","tint":"8a4f9c","task":"Tre cappelli viola","points":[Vector2(128,-62),Vector2(-144,-28),Vector2(-28,-136)],"verb":"Taglia","sound":"cloth","words":"Hai preso un cappello viola","trap":[0,0],"go":"Trova un fungo viola",
		"ask":"«Questo per la tosse. Questo per il mal d’amore. Questo non lo so, me lo sono dimenticata, ma quando lo do alla gente sta meglio.»\n\nGemma etichetta i vasetti con disegni, perché le parole la tradiscono.\n\n«Mi serve il viola. Cresce dove l’acqua è più nera, e agli annegati piace dormirci sotto. Tagliali e fai un passo indietro. Uno grande.»",
		"yes":"Vado a tagliarli","wait":"«Uno a levante, uno a ponente lungo il fiume, uno in fondo a nord. Brillano. E quando li tagli, preparati.»","hint":"Taglia tre funghi viola: a levante, a ponente e in fondo a nord. Il taglio sveglia due annegati.",
		"thanks":"Gemma ne assaggia un pezzetto e resta con la bocca aperta.\n\n«Ah. Ecco a che cosa serve.» Si siede. «Serve a ricordare. Una cosa sola, piccola.»\n\n«Mio padre aveva i baffi.»\n\nChiude il vasetto e ci disegna sopra due baffi.","later":"«Ne do una punta a chi me la chiede. Non me la chiede quasi nessuno.»"},
	{"kind":"hunt","icon":"skull","tint":"8c4a3a","task":"Tre che non passano","camps":[4,5,6],"go":"Trova uno dei tre",
		"ask":"«Ho perso la chiesa. Era qui, poi un giorno non mi ricordavo dove. Però le preghiere mi sono rimaste, e non so per chi dirle.»\n\nDon Celso ha una stola fatta con un pezzo di vela.\n\n«Ci sono tre annegati più grossi degli altri. Uno rema, una aspetta, uno fa pagare. Girano in tondo da anni. Tu mettili a terra. Alle parole penso io.»",
		"yes":"Li fermo io","wait":"«L’Ultimo Remo è a nord-est. La Sposa a sud-est. Il Doganiere a nord, sotto la vedetta dei giunchi.»","hint":"Tre annegati con un nome: a nord-est, a sud-est e a nord. Quando cadono, smettono di girare.",
		"thanks":"Don Celso dice tre preghiere, in fila. Alla fine ne aggiunge altre, sottovoce. Le conti: sono venti.\n\n«Mi sono venute da sole» dice. «È come quando uno mette a tavola un piatto in più.»\n\nVenti e tre fa ventitré.","later":"«Ho ritrovato la chiesa. Era una barca. Mi ero confuso.»"},
	{"kind":"watch","icon":"heart","tint":"b0506a","task":"Quella che aspetta","points":[Vector2(-34,-20)],"ring":9.,"lap":44.,"waves":[[0,0],[1,1,0],[0,0,2]],"verb":"Accendi","sound":"gush","begin":"Il falò prende • Resta nel cerchio finché non brucia tutto","late":"Il falò si è spento • Riaccendilo e resta vicino","go":"Raggiungi il falò di Zelinda",
		"ask":"«Io aspetto. È il mio lavoro. Non mi ricordo chi, ma so che arriva dall’acqua e che ha freddo.»\n\nZelinda ha preparato due sedie, due tazze e una coperta.\n\n«Ho fatto una catasta a nord, sull’isolotto. Se la accendi si vede dal fiume. Però quelli con la corda vengono a spegnerla sempre. Chissà che cosa gli ha fatto, la luce.»",
		"yes":"Accendo il falò","wait":"«L’isolotto a nord del paese, sulla via tra i bracieri e i fuochi fatui. Accendi e non muoverti di lì.»","hint":"Accendi il falò a nord del paese e resta nel cerchio per quarantaquattro secondi. Gli annegati verranno a spegnerlo.",
		"thanks":"«L’ho visto. Era bello alto.»\n\nZelinda versa due tazze. Tra le ceneri hai trovato un anello da uomo, con dentro inciso il suo nome. Era sulla barca. Tornava a casa.\n\nLei ti guarda la mano chiusa.\n\n«Hai trovato qualcosa?»",
		"ends":[["Dalle l’anello","Lo gira tre volte. Se lo infila sul pollice, perché è troppo grande.\n\n«Aldo no. Tito no.» Chiude gli occhi. «Armando.»\n\nRestate seduti finché il tè non è freddo. Poi lei prende la seconda sedia e la porta dentro.\n\n«Grazie. Adesso so che cosa ho perso. È già qualcosa da tenere.»"],["Dille che non c’era niente","«Ah» dice. «Allora sarà domani.»\n\nTi versa la seconda tazza. È buona. L’anello in tasca ti pesa come un sasso.\n\nQuando te ne vai lei è già seduta, girata verso l’acqua, e canta sottovoce. Sembra felice. Lo sembra davvero."]],
		"later":["«Si chiamava Armando. Russava. Mi manca anche quello.»","«Oggi l’acqua è calma. È un buon giorno per arrivare.»"]},
]
