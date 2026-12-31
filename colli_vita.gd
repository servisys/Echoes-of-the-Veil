extends "res://contrada.gd"

# The living hills of the cypresses: a village where the living have the day
# and the dead the night, each at the same bench, and a countess whom nobody
# dared to tell that she died forty years ago. The data of contrada.gd; the
# words are in colli_vita_testi.gd, what is seen in colli_vita_scena.gd, the
# ground in valle_terra.gd.
const PARLOUR := Vector2(309,62)
# The bell of the procession: seconds to the next toll, and how long one has
# stood since it.
var toll := 0.
var hush := 0.

func _init():
	id = "colli"
	title = "Colli dei Cipressi"
	icon = "grave-stone"
	tint = "77707f"
	first = 30000
	zone = "alta"
	hearth = Vector2(274.,99.4)
	day = 1.
	herb_name = "crisantemo selvatico"
	TAKEN = []
	KIN = []
	FORT = {"name":"Salotto dei Lutti","at":PARLOUR,"stores":[Vector2(301.4,59.),Vector2(309.,54.4),Vector2(317.,60.)],"verb":"Rompi il lacrimatoio","count":"lacrimatoi",
		"burnt":"Un lacrimatoio è in pezzi • %d su 3","weak":"Senza lacrime da versare le prefiche si asciugano gli occhi • Metà se ne va, Ifigenia resta","away":44.,"build":1200.,"peace":1500.,"story":"funerale","again":"ritorno_colli",
		"back":"Un pianto a levante, perfettamente intonato • Al Salotto si ricomincia","defended":"Il Salotto tace per la seconda volta","song":["Ultimo saluto",3]}
	BLOWS = [
		["ring",false,7.6,2.8,1.4,false,"Strascico • Entra accanto a lei"],
		["fan",false,5.2,0.,1.2,false,"Ventaglio nero • Passa alle spalle"],
		["ring",true,2.9,0.,1.2,true,"Inchino • Esci: ci metterà a rialzarsi"],
	]
	STUCK_WORD = "Si è inchinata troppo • Ifigenia è scoperta: colpisci!"
	SECOND = {"say":"Ifigenia • «Piangete! PIANGETE! Vi pago per questo!»   Le lacrime gelano dove cadono",
		"call":[[Foe.BLADE,Vector2(-3.,2.),"Prefica a contratto",Beast.FALLEN]],"pools":2,"cold":true,"word":"Via dalle lacrime gelate"}
	ROLL = [
		[0,Foe.OFFICER,Vector2(309.,63.),"unico","held",[],"Contessa Ifigenia",Beast.TURNED,1],
		[1,Foe.HEAD,Vector2(314.,65.4),"banditi","held",[],"Maestro di cerimonie",Beast.CHIEF],
		[2,Foe.BLADE,Vector2(304.,65.6),"banditi","held",[],"Portatore",Beast.TOLL],
		[3,Foe.SINGER,Vector2(309.4,67.6),"banditi","held",[],"Prima prefica",Beast.WEEPER],
		[4,Foe.BLADE,Vector2(301.,63.),"banditi","full",[],"Portatore",Beast.TOLL],
		[5,Foe.BLADE,Vector2(317.,64.),"banditi","full",[],"Portatore",Beast.TOLL],
		[6,Foe.BLADE,Vector2(313.,57.4),"banditi","full",[],"Portatore",Beast.TOLL],
		[100,Foe.BURIED,Vector2(196.,50.),"velo","",[],"Chi ha perso il turno"],
		[101,Foe.BURIED,Vector2(200.,53.),"velo","night",[],"Chi ha perso il turno"],
		[110,Foe.PREY,Vector2(214.,108.),"predatore","night",[Vector2(214,108),Vector2(222,106)],"Lupo dei cipressi",Beast.WOLF],
		[111,Foe.PREY,Vector2(211.,106.),"predatore","night",[Vector2(211,106),Vector2(219,109)],"Lupo dei cipressi",Beast.WOLF],
		[120,Foe.BLADE,Vector2(240.,62.),"banditi","held",[Vector2(240,62),Vector2(250,64)],"Portatore",Beast.TOLL],
		[121,Foe.HEAD,Vector2(243.,65.),"banditi","held",[Vector2(243,65),Vector2(253,67)],"Chi prende le misure",Beast.CHIEF],
		[130,Foe.BURIED,Vector2(258.,72.),"velo","",[],"Vignaiolo caduto"],
		[131,Foe.SINGER,Vector2(261.,75.),"velo","",[],"Prefica dei filari",Beast.WEEPER],
		[140,Foe.PREY,Vector2(322.,84.),"predatore","",[Vector2(322,84),Vector2(320,78)],"Strige dei cipressi",Beast.STRIGE],
		[141,Foe.PREY,Vector2(319.,81.),"predatore","night",[Vector2(319,81),Vector2(323,76)],"Strige dei cipressi",Beast.STRIGE],
		[200,Foe.BLADE,Vector2(182.,54.),"unico","",[Vector2(182,54),Vector2(190,52)],"Il Vedovo di Tutte",Beast.FALLEN,2,[Ranks.FURY,Ranks.CALLER]],
		[600,Foe.HEAD,Vector2(309.,63.),"unico","again",[],"Il nuovo maestro di cerimonie",Beast.CHIEF,1],
		[601,Foe.BLADE,Vector2(304.,65.6),"unico","again",[],"Portatore",Beast.TOLL],
		[602,Foe.SINGER,Vector2(309.4,67.6),"unico","again",[],"Prima prefica",Beast.WEEPER],
		[603,Foe.BLADE,Vector2(314.,65.4),"unico","again",[],"Portatore",Beast.TOLL],
	]
	EVENTS = {
		"corteo":{"kind":"air","time":75.,"mist":.3,"at":[],"begin":"Passa un corteo che nessuno vede • Quando suona il rintocco, fermati e togliti il cappello","good":{"say":"Il corteo è passato • Qualcuno, in fondo, ti ha salutato","love":2,"fame":1},"sound":"bell","pitch":.5},
		"lupi":{"kind":"foes","time":170.,"at":[Vector2(254.,102.),Vector2(294.,94.)],"begin":"Ululati intorno a Buonriposo • Ai morti non fanno niente, ai vivi sì","foes":[[Foe.PREY,Vector2.ZERO,"Lupo affamato",Beast.WOLF],[Foe.PREY,Vector2(2.4,1.),"Lupo affamato",Beast.WOLF]],
			"good":{"love":5,"coins":15,"say":"I lupi se ne vanno • Eleuterio offre da bere a tutti e due i turni"},"bad":{"love":-2,"say":"I lupi hanno preso i prosciutti di Eleuterio"},"sound":"howl"},
		"carro":{"kind":"foes","time":180.,"at":[Vector2(262.,56.),Vector2(222.,60.)],"prop":"carro","begin":"Un carro funebre va verso il Salotto • Chi c’è sopra chiede di scendere","foes":[[Foe.BLADE,Vector2(2.6,1.),"Portatore",Beast.TOLL],[Foe.HEAD,Vector2(0,3.),"Chi prende le misure",Beast.CHIEF]],
			"good":{"love":7,"coins":30,"mark":["carro_fermato"],"say":"Dalla cassa esce un notaio furibondo • Era solo addormentato"},"bad":{"love":-3,"say":"Il carro è arrivato al Salotto • Stasera si piange su ordinazione"}},
		"turno":{"kind":"foes","time":200.,"if":"night","at":[Vector2(244.,84.),Vector2(290.,72.)],"begin":"Qualcuno sale dal camposanto senza lanterna • Non è di Buonriposo","foes":[[Foe.BURIED,Vector2.ZERO,"Senza turno"],[Foe.BURIED,Vector2(3.,1.),"Senza turno"],[Foe.SINGER,Vector2(1.,-2.),"Chi li ha svegliati",Beast.WEEPER]],
			"good":{"love":3,"herbs":2,"tonics":1,"say":"Tornano a dormire • Orlando segna i nomi, per quando vorranno lavorare"},"bad":{"say":"Se ne vanno da soli, all’alba"},"pitch":.6},
		"fiore":{"kind":"lost","time":260.,"who":"fiore","at":[Vector2(246.,80.),Vector2(300.,84.)],"home":Vector2(274.,98.),"if":"night","begin":"A Buonriposo chiamano Fiore • È morta da poco e non sa ancora bene la strada","found":"Fiore • «Mi ero fermata a guardare le stelle. Da sotto non si vedevano.»   Riportala in paese",
			"good":{"love":8,"find":true,"mark":["fiore_salva"],"say":"Fiore è in paese • Silvio le ha tenuto da parte un panino al miele"},"bad":{"say":"Fiore è tornata da sola, un attimo prima dell’alba"}},
		"viandante":{"kind":"air","time":240.,"at":[],"begin":"Un uomo vestito a lutto cammina verso ponente, fischiando","good":{}},
	}
	HIDDEN = [
		["La bottiglia del notaio",Vector2(278.,72.),"Raccogli",{"tonics":2},"Due bottigliette in un libro cavo • Il libro è la raccolta delle leggi","Vicino alla villa senza nome un notaio nascondeva da bere"],
		["La lapide allegra",Vector2(248.,106.),"Leggi",{"fame":1,"love":2},"«Ve l’avevo detto che stavo male» • Qualcuno ci ha lasciato un fiore, e una risata","Dietro il camposanto c’è una lapide che fa ridere"],
		["Il ditale d’oro",Vector2(222.,82.),"Raccogli",{"find":true},"Un ditale d’oro, e quello che ci stava cucendo dentro","Dalle parti di Teodora una sarta ha perso il ditale"],
		["La panca dei due cipressi",Vector2(214.,56.),"Siediti",{"heal":60,"fame":1},"L’ombra di uno arriva fino all’altro • Si sta bene","Sulla strada delle vigne due cipressi tengono l’ombra a una panca"],
		["L’obolo dimenticato",Vector2(196.,88.),"Raccogli",{"coins":35},"Trentacinque corone, tutte da una • Nessun traghettatore è passato a prenderle","Vicino alla fornace qualcuno ha messo da parte gli oboli"],
		["La meridiana dei due turni",Vector2(300.,102.),"Osserva",{"fame":2,"reveal":[Vector2(290,80),45.]},"Una meridiana con le ore della notte • Funziona con la luna","Prima della Vedetta dei cipressi c’è una meridiana che lavora anche di notte"],
	]
	HERBS = [Vector2(188.,58.),Vector2(198.,76.),Vector2(214.,90.),Vector2(222.,52.),Vector2(234.,70.),Vector2(246.,48.),Vector2(254.,84.),Vector2(268.,66.),Vector2(274.,48.),Vector2(294.,68.),Vector2(298.,96.),Vector2(318.,92.),Vector2(256.,108.),Vector2(200.,106.)]
	NOTES = ["Sui Colli dei Cipressi, al Salotto dei Lutti, la Contessa Ifigenia compra lacrime e non lascia finire nessun funerale. Si può vincere con la forza, rompere i tre lacrimatoi, o dirle quello che nessuno osa.","I lacrimatoi sono rotti e metà della servitù se n’è andata. Ifigenia resta.","Il Salotto è chiuso. A Buonriposo i funerali durano di nuovo un pomeriggio.","Il Salotto adesso è una sala da ballo. Il giovedì si balla in due turni.","Al Salotto dei Lutti si piange di nuovo a pagamento."]
	learn(preload("res://colli_vita_testi.gd"))

func within(p: Vector3) -> bool:
	return p.x>170. and p.x<334. and p.z>42. and p.z<118.5

func daylight(_p: Vector3) -> float:
	return day

# A funeral passes unseen. At every toll one stands still, bare-headed.
func moments(g,dt: float):
	if event!="corteo" or g.duel.fighting or g.panel:
		toll = 6.
		hush = 0.
		return
	if hush>0.:
		hush -= dt
		if hush<1.6 and g.travel().length()>.1:
			hush = 0.
			g.health = maxi(1,g.health-9)
			g.skin.wound = .5
			g.say("Una mano fredda ti ferma • «Un po’ di rispetto»")
			Foley.play(g.land,"moan",-6.)
		return
	toll -= dt
	if toll<=0.:
		toll = 7.
		# The first eight tenths are for noticing.
		hush = 2.4
		Foley.play(g.land,"bell",-4.,.55)

func order(g) -> String:
	return "Rintocco: fermati" if hush>0. else super(g)
