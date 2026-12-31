extends RefCounted

# More stories for the ash lands (how one is written: contrada_storie.gd).
const Foe = preload("res://valbruma_foe.gd")
const Beast = preload("res://branco.gd")
const NEWS := [
	["+pane_cenere","«Il pane di Amos è diventato bianco. Bianco! Berardo l’ha tenuto in mano per un’ora prima di morderlo.»"],
	["+pane_campana","«Quando Amos sforna, il pane fa din. Uno a uno. Dice che è il lievito. Non è il lievito.»"],
	["+applauso_dato","«Hanno battuto le mani a Berardo. Tre persone e un asino. Lui ha fatto l’inchino lo stesso.»"],
	["+applauso_chiuso","«Berardo adesso insegna a Lucetta a stare in guardia. Lei gli fa la telecronaca.»"],
	["+vetro_finestra","«C’è una finestra vera, al villaggio. Di là si vede il villaggio com’era. Di qua, com’è. Ci si passa davanti senza fretta.»"],
	["+vetro_lampada","«Orso ha regalato una lampada. Regalato, sì. Poi ha chiesto indietro lo stoppino.»"],
]
const TALES := {
	"lievito":{"title":"Il lievito della nonna","icon":"mortar-pestle","tint":"d8b080","giver":"amos",
		"offer":"Amos ti spezza un pane grigio. Fa il rumore di un coccio.\n\n«La cenere lievita male, dico a tutti. Non è vero. È che ho perso il lievito buono.»\n\nSi pulisce le mani nel grembiule.\n\n«Era un barattolo di pasta madre. Centoquarant’anni. Mia nonna lo portava in braccio quando scappavano, prima il barattolo e poi me. La notte del fuoco l’ho nascosto a ponente del villaggio, e dopo la cenere ha coperto tutto.» Abbassa la voce. «Però è vivo. Lo sento. Quando c’è vento, da quella parte, viene su odore di pane.»",
		"yes":"Seguo l’odore","steps":[
			{"help":"L’odore di pane viene da ponente. Annusa in tre punti, tra il villaggio e la Fenditura.","travel":"Segui l’odore del pane",
				"seek":[[Vector2(190.,-104.),"Annusa","Crosta • Poi zolfo. Poi ancora crosta"],[Vector2(176.,-106.),"Osserva","La cenere, qui, è gonfia come una pagnotta, e ha le bolle"],[Vector2(164.,-100.),"Osserva","La terra respira: su, giù • Sotto, qualcosa cresce da un anno senza che nessuno la impasti"]],
				"won":"Il lievito ha fatto quello che fanno i lieviti • È diventato enorme"},
			{"help":"Il lievito ha mangiato cenere per un anno, e adesso la cenere ha fame anche lei. Calmala, prima di arrivare al barattolo.","travel":"Raggiungi la terra che respira",
				"at":Vector2(160.,-104.),"from":Vector2(156.,-108.),"verb":"Affonda le mani","call":"La crosta si spacca • Escono con le braccia di pasta e cenere","pitch":.5,
				"fight":[[[Foe.BURIED,Vector2(-2.,0),"Impasto dimenticato"],[Foe.BURIED,Vector2(2.,0),"Impasto dimenticato"]],[[Foe.BURIED,Vector2(-2.4,0),"Impasto dimenticato"],[Foe.HEAD,Vector2(2.,0),"La Crosta",Beast.WAX]]],"again":"Lievita ancora","won":"In fondo alla buca c’è un barattolo col coperchio di stoffa • Fa una bolla. Sembra un saluto"},
			{"help":"Fuori dalla terra il lievito ha freddo: se si ferma, muore. Portalo di corsa al villaggio di vetro, tenendolo stretto. A piedi.","travel":"Prendi il barattolo",
				"race":[Vector2(162.,-103.),"Prendi il barattolo"],"gates":[Vector2(172.,-103.),Vector2(182.,-101.),Vector2(192.,-99.),Vector2(201.,-99.)],"time":16.,"tint":"ffe0b0",
				"call":"Il barattolo è tiepido come un bambino • Corri!","run":"Corri al villaggio","lost":"Le bolle si sono fermate • Lo rimetti sotto terra a scaldarsi. Riprova","won":"Il coperchio si alza da solo di un dito • Sa di domenica in tutto il villaggio"},
			{"help":"Amos ha acceso il forno buono, quello che non accendeva più.","who":"amos",
				"say":"Amos prende il barattolo in braccio. Prima il barattolo.\n\n«Eccoti» gli dice. «Ma guarda quanto sei cresciuto.»\n\nLo apre. Dentro la pasta non è più bianca: è grigia chiara, con delle vene di bronzo. Ha mangiato quello che c’era.\n\n«Se lo nutro di farina buona torna com’era in una settimana» dice. «Oppure lo lascio così. È sopravvissuto. Non so se ho il diritto di fargli dimenticare come.»",
				"choices":[{"row":"«Farina buona. Se l’è meritata»","fx":{"mark":["pane_cenere"],"love":7,"tonics":1},"end":[60,4,2,false],"then":"Il primo pane bianco dopo un anno.\n\nAmos lo mette in mezzo alla piazza e non lo tocca nessuno. Lo guardano. Matilde si toglie l’elmo.\n\n«Mangiate!» grida Amos. «È pane! Si mangia!» E allora, piano, qualcuno allunga una mano."},
					{"row":"«Lascialo com’è. Sa la strada»","fx":{"mark":["pane_campana"],"love":7,"fame":1},"end":[60,4,2,true],"then":"Il pane esce grigio, con la crosta che luccica.\n\nAmos ne batte uno con le nocche, come si fa per sentire se è cotto. Din.\n\nTutto il villaggio si volta. Una campana, qui, non la sentivano da un anno.\n\n«È buono» dice Casimira, con la bocca piena, e per una volta non sta contando."}]},
		]},
	"applauso":{"title":"Un’arena di cenere","icon":"fencing","tint":"c08a60","giver":"matilde","if":"nomi:100",
		"offer":"Matilde ti prende da parte, per quanto si possa stare da parte in un villaggio di undici case.\n\n«È Berardo. Di notte non monta la guardia: combatte. Da solo, contro la porta est. Si inchina. Aspetta.»\n\nSi gratta la cicatrice.\n\n«Aspetta l’applauso. Sai com’è, per uno che ha riempito le arene. Qui non batte le mani nessuno, abbiamo paura di fare rumore.» Poi, seria: «Ieri qualcuno, dal buio, ha applaudito. E la cenere, là fuori, ha preso la forma delle gradinate.»",
		"yes":"Vado a vedere chi applaude","steps":[
			{"help":"A levante del villaggio la cenere si è disposta in cerchio, come un’arena. Guarda chi c’è sulle gradinate.","travel":"Raggiungi l’arena di cenere",
				"read":[Vector2(246.,-102.),"Entra nell’arena"],"head":"Gradinate di cenere",
				"say":"File e file di posti. Ogni posto ha un cuscino, e su ogni cuscino c’è l’impronta di uno che non c’è più.\n\nQuando metti piede in mezzo, si sente un respiro grande, tutto insieme. Come quando sta per cominciare.\n\nUn cartello, scritto con la fuliggine: «STASERA BERARDO. Poi, per sempre, BERARDO.»\n\nVogliono lui. Non per fargli male. Perché non smetta mai.",
				"yes":"Stasera combatto io"},
			{"help":"Il pubblico vuole uno spettacolo. Resta al centro finché dura l’incontro: se esci, vanno a prendersi Berardo.","travel":"Presentati al centro dell’arena",
				"stand":[Vector2(248.,-100.),"Saluta il pubblico"],"radius":6.,"time":36.,"every":12.,"from":Vector2(254.,-96.),
				"waves":[[[Foe.BLADE,Vector2(-2.,0),"Lottatore di cenere",Beast.FALLEN],[Foe.BLADE,Vector2(2.,0),"Lottatore di cenere",Beast.FALLEN]],[[Foe.HEAD,Vector2.ZERO,"Il Campione di Prima",Beast.CHIEF]],[[Foe.PREY,Vector2(-2.,0),"Lupo dell’arena",Beast.WOLF],[Foe.PREY,Vector2(2.,0),"Lupo dell’arena",Beast.WOLF]]],
				"call":"Silenzio • Poi un boato di gente che non respira","run":"Resta al centro dell’arena","lost":"Fischi • Il pubblico comincia a guardare verso la porta est. Riprova","won":"Si alzano tutti in piedi • L’applauso alza la cenere, e quando ricade le gradinate non ci sono più"},
			{"help":"Berardo ha sentito tutto dalla porta est. Ha le mani ancora in guardia.","who":"berardo",
				"say":"«Era il pubblico di Senzavolto» dice Berardo. «Lo riconosco dal ritmo. Battevano sempre un po’ in ritardo.»\n\nAbbassa le mani, una alla volta.\n\n«Sai che cosa facevo, dopo ogni incontro? Mi sedevo negli spogliatoi e aspettavo che smettessero. E quando smettevano, mi veniva da piangere.» Ti guarda di traverso. «Com’erano? Hanno applaudito forte?»",
				"choices":[{"row":"Battigli le mani. Tu, adesso","fx":{"mark":["applauso_dato"],"love":8},"end":[60,5,2,false],"then":"Cominci da solo. In mezzo alla cenere il battito fa un rumore secco, piccolo.\n\nPoi Matilde. Poi Amos, con le mani infarinate, che fa la nuvola.\n\nBerardo si inchina. Resta giù un po’ più del necessario.\n\n«Basta, basta» dice, alla fine. «Che poi mi ci riabituo.»"},
					{"row":"«Insegna a qualcuno. È un altro applauso»","fx":{"mark":["applauso_chiuso"],"love":7,"fame":1},"end":[60,4,2,true],"then":"«A chi? Siamo in undici.»\n\nDa dietro il pozzo esce Lucetta, con un mestolo in guardia bassa. Bassissima. Tutta sbagliata.\n\nBerardo le sposta un piede. Le alza il gomito. Fa un passo indietro e la guarda.\n\n«Oh» dice. «Ma allora.» E per la prima volta da quando lo conosci, si dimentica che la strada, dietro di lui, è vuota."}]},
		]},
	"vetro":{"title":"La finestra che ricorda","icon":"flare","tint":"90c8d8","giver":"orso","if":"calm",
		"offer":"Orso ha sul banco una lastra di vetro, coperta da uno straccio. Non è da lui coprire la merce.\n\n«Vetro fuso. La notte del fuoco colava dalle finestre come miele. Ne ho sette casse, lo vendo a peso.»\n\nSolleva un angolo dello straccio.\n\n«Questa no. Guarda.»\n\nDentro il vetro c’è la piazza del villaggio. Con i tetti. Con la gente. Un uomo tira una carriola, sbadiglia, torna indietro, tira la carriola.\n\n«L’ultima cosa che ha visto prima di sciogliersi» dice Orso. «Quello con la carriola sono io. Ho provato a darle un prezzo. Non mi viene.»",
		"yes":"Ce ne saranno altre","steps":[
			{"help":"Quella finestra aveva quattro vetri. Gli altri tre sono colati via verso levante, dove la terra scendeva.","travel":"Cerca gli altri vetri a levante",
				"seek":[[Vector2(238.,-98.),"Raccogli","Un vetro con dentro una bambina che salta la corda • Conta. Non si sente, ma conta"],[Vector2(252.,-102.),"Raccogli","Un vetro con dentro una tavola apparecchiata • Qualcuno, fuori dal bordo, sta arrivando: spostano già una sedia"],[Vector2(268.,-104.),"Raccogli","Un vetro nero • In fondo, piccola, una luce che comincia"]],
				"won":"Quattro vetri, un pomeriggio intero • Il quarto è quello che viene dopo"},
			{"help":"Il vetro nero lo vuole qualcun altro: chi colleziona l’ultimo momento degli altri. Ti ha seguito.","travel":"Affronta chi ti ha seguito",
				"at":Vector2(262.,-106.),"from":Vector2(268.,-110.),"verb":"Nascondi i vetri","call":"«I primi tre te li lascio. Del bello non so che farmene»","pitch":.6,
				"fight":[[[Foe.BLADE,Vector2(-2.,0),"Lapicida",Beast.FALLEN],[Foe.BLADE,Vector2(2.,0),"Lapicida",Beast.FALLEN]],[[Foe.HEAD,Vector2(-1.8,0),"Collezionista di ultime ore",Beast.BURNER],[Foe.SINGER,Vector2(2.4,0),"Chi chiede una faccia",Beast.WEEPER]]],"again":"«È il pezzo che completa la serie!»","won":"Il collezionista si allontana con le mani vuote • Si volta a guardare il vetro della bambina, e resta lì un po’ troppo"},
			{"help":"Orso ha preparato una cornice di piombo. Quattro spazi.","who":"orso",
				"say":"Orso mette i vetri uno accanto all’altro. La bambina salta. La tavola aspetta. L’uomo della carriola sbadiglia.\n\n«Quella è mia nipote» dice, della bambina. Lo dice come se parlasse del tempo. «Quella era casa mia. Stavano spostando la sedia per me.»\n\nTocca il vetro nero, e ritira il dito.\n\n«Quattro posti, quattro vetri. O la metto intera, o la metto finta. Tu che dici? Io so solo i prezzi.»",
				"choices":[{"row":"Tutti e quattro. È andata così","fx":{"mark":["vetro_finestra"],"love":8},"end":[70,4,2,false],"then":"Il vetro nero va in basso, a destra. Orso ci appoggia la fronte.\n\nQuando il sole gira, la luce passa dagli altri tre e finisce lì dentro. In fondo al nero, adesso, si vede la bambina che salta.\n\n«Ah» dice Orso. «Così sì. Così ci posso passare davanti.»"},
					{"row":"Del quarto fanne una lampada","fx":{"mark":["vetro_lampada"],"love":6,"fame":1},"end":[70,4,2,true],"then":"Orso lavora di pinza fino a notte. Il vetro nero diventa un cappuccio, e sotto ci mette uno stoppino.\n\nQuando l’accende, il nero si fa blu, poi oro. Quella luce piccola, in fondo, adesso serve a qualcosa.\n\nLa porta da Casimira, che la notte conta al buio. «Quanto vuoi?» chiede lei.\n\n«Niente» dice Orso. E si tocca la gola, come se gli fosse andato qualcosa di traverso."}]},
		]},
}
