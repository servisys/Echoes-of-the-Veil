extends "res://lontana.gd"

# The living Largo: Chiglia, whose houses are hulls, an auction where those
# who turned to salt are sold by the piece, a wave that nobody sees and that
# still knocks people down. The data of contrada.gd, from the middle of the
# land; the words are in largo_vita_testi.gd, what is seen in
# largo_vita_scena.gd.
const Land = preload("res://largo_terra.gd")
# The wave: how far it starts, how fast it comes, how many of them in an event.
const START := 52.
const SPEED := 15.
const WAVES := 5
const PAUSE := 4.5
var crest := 0.
var gone := 0
var leapt := 0
var line := 0.
var sway := 0.

func _init():
	settle_down(3)
	id = "largo"
	title = "Il Largo"
	icon = "compass-rose"
	tint = "4f7f92"
	first = 31000
	zone = "largo"
	hearth = Vector2(-90.,72.)
	herb_name = "alga secca"
	FORT = {"name":"Asta del Mare","at":Land.MARKET,"stores":[Vector2(74.,-43.),Vector2(95.,-43.),Vector2(88.,-22.)],"verb":"Taglia la gomena","count":"argani",
		"burnt":"Un argano gira a vuoto • %d su 3","weak":"Le statue sono a terra • Metà dei facchini ha visto che faccia avevano, Evandro resta","build":1200.,"peace":1500.,"story":"asta","again":"ritorno_largo",
		"back":"Tre colpi di martello, da levante • L’asta ha riaperto","defended":"Il martello è rotto per la seconda volta","song":["Chi offre di più",3]}
	BLOWS = [
		["fan",false,5.6,0.,1.05,false,"E uno • Martello largo, passa alle spalle"],
		["ring",false,7.6,3.,1.3,false,"E due • Giro di martello, entra accanto a lui"],
		["ring",true,3.2,0.,1.15,true,"E tre • Aggiudicato! Esci: il martello resterà piantato"],
	]
	STUCK_WORD = "Il martello è piantato nel banco • Evandro è scoperto: colpisci!"
	SECOND = {"say":"Evandro • «Lotto unico: tutto quello che vedete!»   Via dal sale che cola",
		"call":[[Foe.BURIED,Vector2(-3.4,2.),"Statua già venduta"],[Foe.BLADE,Vector2(3.4,2.),"Facchino d’asta",Beast.TOLL]],"pools":3,"word":"Via dal sale che cola"}
	ROLL = [
		[0,Foe.OFFICER,Vector2(84.,-37.),"unico","held",[],"Evandro Tre Colpi, Banditore",Beast.CHIEF,1],
		[1,Foe.HEAD,Vector2(90.,-32.),"banditi","held",[],"Capofacchino",Beast.CHIEF],
		[2,Foe.BLADE,Vector2(78.,-37.),"banditi","held",[],"Facchino d’asta",Beast.TOLL],
		[3,Foe.SINGER,Vector2(87.,-44.),"banditi","held",[],"Chi alza la mano",Beast.WEEPER],
		[4,Foe.BLADE,Vector2(74.,-33.),"banditi","full",[],"Facchino d’asta",Beast.TOLL],
		[5,Foe.BLADE,Vector2(94.,-35.),"banditi","full",[],"Facchino d’asta",Beast.TOLL],
		[6,Foe.BLADE,Vector2(82.,-25.),"banditi","full",[],"Facchino d’asta",Beast.TOLL],
		[100,Foe.BURIED,Vector2(-54.,56.),"velo","night",[],"Chi rema nella sabbia"],
		[101,Foe.BURIED,Vector2(-49.,60.),"velo","night",[],"Chi rema nella sabbia"],
		[110,Foe.BLADE,Vector2(44.,-22.),"banditi","held",[Vector2(44,-22),Vector2(28,-12)],"Portatore di statue",Beast.TOLL],
		[111,Foe.HEAD,Vector2(40.,-19.),"banditi","held",[Vector2(40,-19),Vector2(24,-10)],"Chi fa le stime",Beast.CHIEF],
		[120,Foe.PREY,Vector2(-108.,-22.),"predatore","",[Vector2(-108,-22),Vector2(-108,-4)],"Lupo di corallo",Beast.WOLF],
		[121,Foe.PREY,Vector2(-102.,-26.),"predatore","",[Vector2(-102,-26),Vector2(-106,-8)],"Lupo di corallo",Beast.WOLF],
		[122,Foe.PREY,Vector2(-112.,-28.),"predatore","night",[Vector2(-112,-28),Vector2(-110,-12)],"Lupo di corallo",Beast.WOLF],
		[130,Foe.PREY,Vector2(98.,50.),"predatore","",[Vector2(98,50),Vector2(112,56)],"Gabbiano senza mare",Beast.STRIGE],
		[131,Foe.PREY,Vector2(110.,60.),"predatore","night",[Vector2(110,60),Vector2(96,54)],"Gabbiano senza mare",Beast.STRIGE],
		[140,Foe.SINGER,Vector2(20.,78.),"velo","",[],"Vedova di polena",Beast.WEEPER],
		[141,Foe.BLADE,Vector2(26.,84.),"velo","",[Vector2(26,84),Vector2(27,92)],"Quartiermastro insabbiato",Beast.DROWNED],
		[142,Foe.BURIED,Vector2(22.,88.),"velo","",[],"Chi rema nella sabbia"],
		[150,Foe.BLADE,Vector2(-24.,-92.),"velo","",[Vector2(-24,-92),Vector2(-40,-94)],"Guardia dell’orlo",Beast.DROWNED],
		[151,Foe.BURIED,Vector2(-30.,-88.),"velo","",[],"Chi rema nella sabbia"],
		[160,Foe.SINGER,Vector2(100.,-120.),"velo","",[],"Chi canta in fondo",Beast.WEEPER],
		[161,Foe.BLADE,Vector2(106.,-126.),"velo","",[Vector2(106,-126),Vector2(120,-122)],"Guardia dell’orlo",Beast.DROWNED],
		[170,Foe.PREY,Vector2(148.,-26.),"predatore","",[Vector2(148,-26),Vector2(160,-30)],"Gabbiano senza mare",Beast.STRIGE],
		[200,Foe.HEAD,Vector2(-160.,-54.),"unico","",[Vector2(-160,-54),Vector2(-146,-60)],"Il Nostromo delle Correnti",Beast.FERRYMAN,3,[Ranks.SHIELDED,Ranks.CALLER]],
		[600,Foe.HEAD,Vector2(84.,-37.),"unico","again",[],"Il nuovo banditore",Beast.CHIEF,1],
		[601,Foe.BLADE,Vector2(78.,-37.),"unico","again",[],"Facchino d’asta",Beast.TOLL],
		[602,Foe.SINGER,Vector2(87.,-44.),"unico","again",[],"Chi alza la mano",Beast.WEEPER],
		[603,Foe.BLADE,Vector2(90.,-32.),"unico","again",[],"Facchino d’asta",Beast.TOLL],
	]
	EVENTS = {
		"onda":{"kind":"air","time":95.,"at":[],"prop":"onda","begin":"Le conchiglie tacciono tutte insieme • Arriva qualcosa da levante: salta quando ti passa sotto","good":{"say":"Il fondo torna fermo"},"sound":"crush","pitch":.4},
		"libeccio":{"kind":"air","time":110.,"mist":1.,"at":[],"begin":"Si alza il libeccio • La sabbia cammina, e per un po’ non si vede il paese","good":{"say":"Il vento è calato • Qualche relitto ha cambiato faccia","love":1},"sound":"cloth","pitch":.4},
		"insabbiati":{"kind":"foes","time":170.,"at":[Vector2(-60.,62.),Vector2(-100.,38.)],"begin":"Remi nella sabbia • Qualcuno crede che Chiglia sia una scialuppa","foes":[[Foe.BLADE,Vector2.ZERO,"Quartiermastro insabbiato",Beast.DROWNED],[Foe.BURIED,Vector2(2.4,1.),"Chi rema nella sabbia"],[Foe.BURIED,Vector2(-1.6,2.),"Chi rema nella sabbia"]],
			"good":{"love":5,"coins":35,"say":"I remi si fermano • Renata ti saluta con due dita al berretto"},"bad":{"love":-2,"say":"Si sono portati via una porta • L’hanno messa in acqua, e l’acqua non c’era"},"sound":"gush"},
		"carro":{"kind":"foes","time":180.,"at":[Vector2(116.,-20.),Vector2(-12.,8.),Vector2(130.,40.)],"prop":"carro","begin":"Un carro di statue va verso un compratore • Una ha ancora la mano alzata per salutare","foes":[[Foe.BLADE,Vector2(2.6,1.),"Portatore di statue",Beast.TOLL],[Foe.BLADE,Vector2(-2.6,1.),"Portatore di statue",Beast.TOLL],[Foe.HEAD,Vector2(0,3.),"Compratore di città",Beast.CHIEF]],
			"good":{"love":7,"coins":50,"mark":["statue_tornate"],"say":"Le statue tornano in piedi dov’erano • Qualcuno, a Chiglia, riconosce un cappotto"},"bad":{"love":-3,"say":"Il carro è partito • In un salotto, lontano, qualcuno ci appoggerà un vaso"}},
		"corallina":{"kind":"lost","time":260.,"who":"corallina","at":[Vector2(-48.,50.),Vector2(-94.,28.)],"home":Vector2(-88.,68.),"begin":"Marisa chiama Corallina • Risponde soltanto l’eco delle chiglie","found":"Corallina • «Stavo aspettando un’onda. Me ne basta una.»   Riportala in paese",
			"good":{"love":8,"find":true,"mark":["corallina_salva"],"say":"Corallina è a casa • Marisa le svuota le scarpe: due conchiglie e mezza duna"},"bad":{"say":"Corallina è tornata da sola • Dice che l’onda era in ritardo"}},
		"viandante":{"kind":"air","time":240.,"at":[],"begin":"Un postino arriva a piedi, con le scarpe in mano","good":{}},
	}
	HIDDEN = [
		["Il cassetto del nostromo",Vector2(-131.,112.),"Apri",{"coins":70,"tonics":1},"Corone, un pettine e la paga di un mese mai distribuita","Tra la boa e il paese è spuntato un cassetto di bordo"],
		["Il punto esatto",Vector2(-34.,44.),"Osserva",{"fame":1,"reveal":[Vector2(-34,44),60.]},"Un chiodo di rame con una targa: «Qui il mare era profondo cento braccia» • Alzi gli occhi","Sulla strada delle navi c’è un chiodo di rame piantato nel nulla"],
		["Il portafortuna",Vector2(12.,72.),"Raccogli",{"find":true},"Un anello legato a una cima, perché non cadesse in mare","Tra le navi ferme qualcuno ha legato qualcosa per non perderlo"],
		["La vasca della balena",Vector2(96.,64.),"Lavati la faccia",{"heal":90,"love":2},"Acqua dolce, fredda, raccolta in una vertebra • La gente di Chiglia ci porta i neonati","Vicino alla balena c’è un osso che tiene l’acqua"],
		["La cambusa sepolta",Vector2(58.,122.),"Assaggia",{"tonics":2},"Rum. Trent’anni di sabbia e nessun rancore","A sud, tra gli scafi, una botte affiora fino al rubinetto"],
		["Il corallo che suona",Vector2(-124.,-50.),"Ascolta",{"find":true},"Un ramo cavo ti risponde • Dentro, qualcuno ci aveva nascosto il suo anello di nozze","Nel bosco di corallo c’è un ramo che risponde"],
	]
	HERBS = [Vector2(-134.,98.),Vector2(-112.,96.),Vector2(-68.,74.),Vector2(-46.,54.),Vector2(-22.,48.),Vector2(12.,40.),Vector2(-112.,30.),Vector2(-118.,-6.),Vector2(-92.,-20.),Vector2(-110.,-80.),Vector2(-36.,-12.),Vector2(-24.,10.),Vector2(20.,-22.),Vector2(66.,60.),Vector2(136.,58.),Vector2(-96.,146.)]
	NOTES = ["A levante si vende all’asta chi è diventato sale: Evandro Tre Colpi stima, batte e aggiudica. Si può fermare con la forza, argano per argano, o mostrandogli il primo lotto che non ha mai avuto il coraggio di vendere.","Gli argani girano a vuoto e metà dei facchini ha posato i guanti. Evandro resta.","L’asta è chiusa. In paese c’è un uomo che era di sale fino a ieri, e chiede che anno è.","Dove si batteva il martello adesso le statue guardano il largo, in fila, all’ombra. Ogni tanto una si scioglie.","Il martello batte di nuovo."]
	learn(preload("res://largo_vita_testi.gd"))

func start_event(g,one: String):
	super.start_event(g,one)
	if one=="onda":
		gone = 0
		leapt = 0
		sway = PAUSE

# A wave from the east. It is not there, and it knocks down whoever keeps a
# foot on the ground when it passes. A hull or the whale break it.
func moments(g,dt: float):
	if event!="onda" or g.panel:
		return
	var here := flat(g.hero.position)
	var o: Node3D = scene.props.onda
	if crest<=0.:
		o.hide()
		sway -= dt
		if sway<=0.:
			if gone>=WAVES:
				settle_sea(g)
				return
			crest = 2.*START
			line = here.y
		return
	var before := crest-START
	crest -= dt*SPEED
	var now := crest-START
	# The place of the crest moves with the hero, so that it always arrives.
	o.position = at(Vector2(here.x+now,line))
	o.position.y = maxf(o.position.y,at(here).y-1.)
	o.show()
	if before>0. and now<=0.:
		gone += 1
		sway = PAUSE
		if g.jump>0. or lee(here) or g.guard>0.:
			leapt += 1
			g.impact.sparks(g.land,g.hero.position+Vector3.UP*.3,Color("bfe6ea"))
			g.say("Passata sotto • %d di %d"%[gone,WAVES])
		else:
			realm(g).hurt(g,13,at(here+Vector2(3,0)),"L’onda ti prende alle gambe • La prossima, salta quando arriva")
	if now< -34.:
		crest = 0.

# Behind something big enough.
func lee(p: Vector2) -> bool:
	return p.distance_to(Land.TOWN)<24. or p.distance_to(Land.WHALE)<14. or Land.FLEET.any(func(s): return p.distance_to(s)<11.)

func settle_sea(g):
	g.say("L’onda è passata   "+(apply(g,{"find":true,"love":2,"fame":1}) if leapt==WAVES else "• %d su %d senza cadere"%[leapt,WAVES]))
	event = ""
	event_left = 0.
	dress(g)
	folk.refresh(g)
