extends "res://lontana.gd"

# The living Bassa dei Lumi: Fondolume by its hours, a still-house where
# forgetting is bottled and sold, a light that walks the wrong way every
# night. The data of contrada.gd, from the middle of the land; the words are
# in palude_vita_testi.gd, what is seen in palude_vita_scena.gd.
const Land = preload("res://palude_terra.gd")
# The good will-o'-wisp walks along one of these while somebody follows it.
const ROUTES := [
	[Vector2(-54.,58.),Vector2(-20.,50.),Vector2(-16.,92.),Vector2(-34.,130.)],
	[Vector2(20.,44.),Vector2(18.,14.),Vector2(4.,-26.),Vector2(-44.,-22.)],
	[Vector2(-104.,8.),Vector2(-112.,-26.),Vector2(-132.,-56.),Vector2(-108.,-84.)],
	[Vector2(84.,26.),Vector2(116.,0.),Vector2(118.,-46.),Vector2(110.,-94.)],
	[Vector2(89.,74.),Vector2(118.,110.),Vector2(158.,128.)],
]
const LEAD := 7.
var route := []
var leg := 0

func _init():
	settle_down(2)
	id = "palude"
	title = "Bassa dei Lumi"
	icon = "mushroom"
	tint = "3f8f86"
	first = 25000
	zone = "palude"
	hearth = Vector2(-90.,66.)
	quiet = Land.STAGE
	herb_name = "muschio lume"
	FORT = {"name":"Distilleria","at":Land.STILL,"stores":[Vector2(55.,-20.),Vector2(73.,-32.),Vector2(60.,-36.)],"verb":"Rovescia il tino","count":"tini",
		"burnt":"Un tino rovesciato • %d su 3","weak":"I tini sono vuoti • Metà dei garzoni si è ricordata di avere una casa, Donna Perla resta","build":1200.,"peace":1500.,"story":"quiete","again":"ritorno_palude",
		"back":"Un odore dolce, da levante • I tini bollono di nuovo","defended":"I tini sono asciutti per la seconda volta","song":["Bevi e passa",3]}
	BLOWS = [
		["fan",false,5.4,0.,1.05,false,"Pertica larga • Passa alle spalle"],
		["ring",false,7.8,3.,1.3,false,"Giro di pertica • Entra accanto a lei"],
		["ring",true,3.1,0.,1.1,true,"Damigiana • Esci: resterà a mani vuote"],
	]
	STUCK_WORD = "La pertica è nel fango • Perla è scoperta: colpisci!"
	SECOND = {"say":"Perla • «Un sorso per uno, offre la casa!»   Via dall’acqua che fa dimenticare",
		"call":[[Foe.BURIED,Vector2(-3.4,2.),"Chi ha bevuto troppo"],[Foe.BLADE,Vector2(3.4,2.),"Garzone senza nome",Beast.DROWNED]],"pools":3,"word":"Via dall’acqua che fa dimenticare"}
	ROLL = [
		[0,Foe.OFFICER,Vector2(63.,-26.),"unico","held",[],"Donna Perla Svuotafiaschi",Beast.CHIEF,1],
		[1,Foe.HEAD,Vector2(70.,-24.),"banditi","held",[],"Capotino",Beast.CHIEF],
		[2,Foe.BLADE,Vector2(57.,-28.),"banditi","held",[],"Garzone senza nome",Beast.TOLL],
		[3,Foe.SINGER,Vector2(66.,-32.),"banditi","held",[],"Chi assaggia",Beast.WEEPER],
		[4,Foe.BLADE,Vector2(54.,-25.),"banditi","full",[],"Garzone senza nome",Beast.TOLL],
		[5,Foe.BLADE,Vector2(74.,-27.),"banditi","full",[],"Garzone senza nome",Beast.TOLL],
		[6,Foe.BLADE,Vector2(65.,-17.),"banditi","full",[],"Garzone senza nome",Beast.TOLL],
		[100,Foe.BURIED,Vector2(-52.,56.),"velo","night",[],"Annegato sciolto"],
		[101,Foe.BURIED,Vector2(-47.,60.),"velo","night",[],"Annegato sciolto"],
		[110,Foe.BLADE,Vector2(40.,-40.),"banditi","held",[Vector2(40,-40),Vector2(24,-34)],"Portatore di damigiane",Beast.TOLL],
		[111,Foe.HEAD,Vector2(36.,-37.),"banditi","held",[Vector2(36,-37),Vector2(22,-31)],"Chi tiene il conto",Beast.CHIEF],
		[120,Foe.SINGER,Vector2(-66.,-16.),"velo","",[],"Prefica dei canali",Beast.WEEPER],
		[121,Foe.BLADE,Vector2(-70.,-12.),"velo","",[Vector2(-70,-12),Vector2(-80,-6)],"Annegato di guardia",Beast.DROWNED],
		[122,Foe.BURIED,Vector2(-74.,-9.),"velo","",[],"Chi dorme sotto le assi"],
		[130,Foe.PREY,Vector2(6.,42.),"predatore","",[Vector2(6,42),Vector2(20,44)],"Strige dei lumi",Beast.STRIGE],
		[131,Foe.PREY,Vector2(11.,45.),"predatore","night",[Vector2(11,45),Vector2(0,44)],"Strige dei lumi",Beast.STRIGE],
		[140,Foe.BLADE,Vector2(-122.,-70.),"velo","",[Vector2(-122,-70),Vector2(-114,-80)],"Annegato di guardia",Beast.DROWNED],
		[141,Foe.BURIED,Vector2(-126.,-66.),"velo","",[],"Chi dorme sotto le assi"],
		[150,Foe.PREY,Vector2(118.,-22.),"predatore","",[Vector2(118,-22),Vector2(116,-8)],"Lupo d’acqua",Beast.WOLF],
		[151,Foe.PREY,Vector2(121.,-26.),"predatore","",[Vector2(121,-26),Vector2(117,-12)],"Lupo d’acqua",Beast.WOLF],
		[152,Foe.PREY,Vector2(115.,-29.),"predatore","night",[Vector2(115,-29),Vector2(118,-16)],"Lupo d’acqua",Beast.WOLF],
		[160,Foe.SINGER,Vector2(120.,114.),"velo","",[],"Prefica dei canali",Beast.WEEPER],
		[161,Foe.BLADE,Vector2(124.,116.),"velo","",[Vector2(124,116),Vector2(134,120)],"Annegato di guardia",Beast.DROWNED],
		[170,Foe.PREY,Vector2(-24.,-114.),"predatore","",[Vector2(-24,-114),Vector2(-28,-122)],"Strige dei lumi",Beast.STRIGE],
		[200,Foe.HEAD,Vector2(76.,-104.),"unico","",[Vector2(76,-104),Vector2(66,-100)],"Il Traghettatore Vuoto",Beast.FERRYMAN,3,[Ranks.SHIELDED,Ranks.CALLER]],
		[600,Foe.HEAD,Vector2(63.,-26.),"unico","again",[],"La nuova distillatrice",Beast.CHIEF,1],
		[601,Foe.BLADE,Vector2(57.,-28.),"unico","again",[],"Garzone senza nome",Beast.TOLL],
		[602,Foe.SINGER,Vector2(66.,-32.),"unico","again",[],"Chi assaggia",Beast.WEEPER],
		[603,Foe.BLADE,Vector2(70.,-24.),"unico","again",[],"Garzone senza nome",Beast.TOLL],
	]
	EVENTS = {
		"lume":{"kind":"air","time":150.,"at":[],"prop":"lume","begin":"Una luce sola, bassa, ti gira attorno • Sembra che voglia essere seguita","good":{"say":"La luce si stanca e si spegne"},"sound":"bell","pitch":1.7},
		"oblio":{"kind":"air","time":100.,"mist":1.,"at":[],"begin":"La nebbia passa in paese • Tieni stretto il tuo nome","good":{"say":"La nebbia è passata • Contate le sedie","love":1},"sound":"cloth","pitch":.4},
		"annegati":{"kind":"foes","time":170.,"at":[Vector2(-56.,58.),Vector2(-91.,42.)],"begin":"Mani bagnate sulle assi di Fondolume","foes":[[Foe.BLADE,Vector2.ZERO,"Annegato di guardia",Beast.DROWNED],[Foe.BURIED,Vector2(2.4,1.),"Annegato sciolto"],[Foe.BURIED,Vector2(-1.6,2.),"Annegato sciolto"]],
			"good":{"love":5,"coins":35,"say":"Le assi tornano asciutte • Oreste ti fa un nodo al dito, per ricordarsi di te"},"bad":{"love":-2,"say":"Gli annegati hanno preso una sedia • Una di quelle vuote"},"sound":"gush"},
		"carro":{"kind":"foes","time":180.,"at":[Vector2(74.,2.),Vector2(18.,44.),Vector2(-20.,-92.)],"prop":"carro","begin":"Un carro di damigiane scende verso il fiume • Dentro il vetro qualcosa piange piano","foes":[[Foe.BLADE,Vector2(2.6,1.),"Portatore di damigiane",Beast.TOLL],[Foe.BLADE,Vector2(-2.6,1.),"Portatore di damigiane",Beast.TOLL],[Foe.HEAD,Vector2(0,3.),"Compratore del Vespro",Beast.CHIEF]],
			"good":{"love":7,"coins":50,"mark":["damigiane_rotte"],"say":"Il vetro si rompe • In paese qualcuno si ferma a metà di una frase, e la finisce"},"bad":{"love":-3,"say":"Il carro è partito • Lontano, un generale dormirà benissimo"}},
		"mimi":{"kind":"lost","time":260.,"who":"mimi","at":[Vector2(-22.,60.),Vector2(-100.,24.)],"home":Vector2(-88.,63.),"begin":"Berenice conta i bambini sulle assi • Ne manca una, e non sa dire quale","found":"Mimì • «Io lo so chi sono. Sono loro che se lo scordano.»   Riportala in paese",
			"good":{"love":8,"find":true,"mark":["mimi_salva"],"say":"Mimì è a casa • Berenice le scrive il nome sul palmo, due volte"},"bad":{"say":"Mimì è tornata da sola • Ha dovuto dire il suo nome alla porta"}},
		"viandante":{"kind":"air","time":240.,"at":[],"begin":"Una donna con una valigia vuota arriva dal pontile","good":{}},
	}
	HIDDEN = [
		["Il cassetto galleggiante",Vector2(-126.,96.),"Apri",{"coins":70,"tonics":1},"Un cassetto pieno di corone, asciutto • Sul fondo: «Non ricordo perché le nascondo»","Un cassetto si è fermato vicino al pontile grande"],
		["La sedia di Olmo",Vector2(-40.,54.),"Siediti",{"heal":80,"love":2},"Una sedia da bambino, sola tra i giunchi • Qualcuno la tiene pulita","C’è una sedia piccola lungo la strada di levante"],
		["Il cappello del parroco",Vector2(-116.,-14.),"Raccogli",{"find":true},"Un tricorno pieno d’acqua • E nell’acqua, qualcosa che luccica","Il parroco ha perso il cappello prima della chiesa, verso i fuochi fatui"],
		["La prima mappa",Vector2(12.,-84.),"Osserva",{"fame":1,"reveal":[Vector2(20,-80),55.]},"Una mappa disegnata sul legno • Chi l’ha fatta ha segnato soltanto le strade per tornare","Dietro il primo braciere qualcuno ha inciso le strade"],
		["Il fungo cavo",Vector2(110.,92.),"Fruga",{"find":true},"Dentro il gambo c’è una tasca, e nella tasca un anello • I funghi non hanno dita","Oltre il cerchio c’è un fungo che suona vuoto"],
		["La botte della festa",Vector2(-38.,116.),"Assaggia",{"tonics":2},"È ancora buono • Era per una festa. Non sanno più quale","A mezzogiorno, sul giro lungo, c’è una botte per una festa"],
	]
	HERBS = [Vector2(-110.,92.),Vector2(-128.,102.),Vector2(-60.,62.),Vector2(-30.,48.),Vector2(-2.,46.),Vector2(36.,48.),Vector2(-18.,76.),Vector2(-24.,108.),Vector2(-60.,136.),Vector2(-92.,44.),Vector2(-100.,18.),Vector2(-84.,0.),Vector2(-20.,-24.),Vector2(12.,-40.),Vector2(98.,14.),Vector2(8.,106.)]
	NOTES = ["A levante bolle una distilleria: Donna Perla raccoglie la nebbia e la vende in bottiglia a chi ha qualcosa da scordare. Si può chiudere con la forza, tino per tino, o con quello che Perla stessa ha dimenticato.","I tini sono vuoti e metà dei garzoni è tornata a casa. Donna Perla resta.","La distilleria è spenta. In paese c’è un uomo che imbottigliava nebbia e adesso cerca il suo nome.","Dove c’erano i tini adesso si raccoglie acqua buona. Chi la beve ricorda che cosa ha mangiato ieri.","I tini bollono di nuovo."]
	learn(preload("res://palude_vita_testi.gd"))

func start_event(g,one: String):
	super.start_event(g,one)
	if one!="lume":
		return
	# It begins beside the hero, on the road nearest to them.
	var here := flat(g.hero.position)
	var best := INF
	for r in ROUTES:
		for i in r.size()-1:
			var gap: float = here.distance_to(r[i])
			if gap<best:
				best = gap
				route = r
				leg = i
	event_at = route[leg]
	scene.props.lume.position = at(event_at)+Vector3.UP*1.1

# The wisp waits for whoever follows, and leaves a gift where it stops.
func moments(g,dt: float):
	if event!="lume" or route.is_empty() or g.panel:
		return
	var here := flat(g.hero.position)
	if here.distance_to(event_at)<LEAD:
		event_at = event_at.move_toward(route[leg],dt*4.4)
		if event_at.distance_to(route[leg])<.1:
			leg += 1
	scene.props.lume.position = at(event_at)+Vector3.UP*(1.1+.18*sin(event_left*2.2))
	if leg>=route.size():
		route = []
		g.impact.sparks(g.land,at(event_at)+Vector3.UP,Color("ffd890"))
		g.say("La luce si posa su qualcosa   "+apply(g,{"find":true,"love":3}))
		end_quietly(g)

func end_quietly(g):
	event = ""
	event_left = 0.
	dress(g)
	folk.refresh(g)
