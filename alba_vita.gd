extends "res://lontana.gd"

# The living Terre dell'Alba: a town that keeps its habits at one minute to
# six, a bank where minutes are pawned, a man who lives one minute ahead. The
# data of contrada.gd, from the middle of the land; the words are in
# alba_vita_testi.gd, what is seen in alba_vita_scena.gd.
const Land = preload("res://alba_terra.gd")
# Minutes that fell from a broken chest: [place, taken].
var loose := []

func _init():
	settle_down(0)
	id = "alba"
	title = "Terre dell’Alba"
	icon = "candelabra"
	tint = "c07a5a"
	first = 26000
	zone = "lago"
	hearth = Vector2(-83.6,17.)
	quiet = Land.FACE
	herb_name = "belladonna dell’alba"
	FORT = {"name":"Banco dei Minuti","at":Land.BANK,"stores":[Vector2(-55.,-86.),Vector2(-37.,-97.),Vector2(-51.,-102.)],"verb":"Apri la cassa","count":"casse",
		"burnt":"Una cassa di minuti è tornata ai suoi padroni • %d su 3","weak":"Le casse sono vuote • Metà degli esattori non ha più di che essere pagata e se ne va, Basilio resta","build":1200.,"peace":1500.,"story":"banco","again":"ritorno_alba",
		"back":"Un rumore di monete, da nord • Il Banco ha riaperto lo sportello","defended":"Il Banco è fallito per la seconda volta","song":["Interessi maturati",3]}
	BLOWS = [
		["ring",false,7.6,3.,1.3,false,"Giro di catena • Entra accanto a lui"],
		["ring",true,3.2,0.,1.15,true,"Cassaforte a terra • Esci: resterà incatenato"],
		["fan",false,5.4,0.,1.05,false,"Lancetta larga • Passa alle spalle"],
	]
	STUCK_WORD = "La catena è tesa • Basilio è scoperto: colpisci!"
	SECOND = {"say":"Basilio • «Riscuoto tutto! Adesso!»   Dal cielo cadono pesi d’orologio: non fermarti",
		"call":[[Foe.BURIED,Vector2(-3.4,2.),"Chi ha impegnato tutto"],[Foe.BLADE,Vector2(3.4,2.),"Esattore",Beast.TOLL]],"rain":6.,"word":"Via dai pesi che cadono"}
	ROLL = [
		[0,Foe.OFFICER,Vector2(-47.,-93.),"unico","held",[],"Basilio Strozzaminuti",Beast.CHIEF,1],
		[1,Foe.HEAD,Vector2(-40.,-90.),"banditi","held",[],"Capo cassiere",Beast.CHIEF],
		[2,Foe.BLADE,Vector2(-53.,-93.),"banditi","held",[],"Esattore",Beast.TOLL],
		[3,Foe.SINGER,Vector2(-43.,-99.),"banditi","held",[],"Chi legge i contratti",Beast.WEEPER],
		[4,Foe.BLADE,Vector2(-57.,-91.),"banditi","full",[],"Esattore",Beast.TOLL],
		[5,Foe.BLADE,Vector2(-36.,-91.),"banditi","full",[],"Esattore",Beast.TOLL],
		[6,Foe.BLADE,Vector2(-46.,-84.),"banditi","full",[],"Esattore",Beast.TOLL],
		[100,Foe.BURIED,Vector2(-40.,12.),"velo","night",[],"Chi doveva morire ieri"],
		[101,Foe.BLADE,Vector2(-36.,15.),"velo","night",[Vector2(-36,15),Vector2(-42,8)],"Attardato di guardia",Beast.FALLEN],
		[110,Foe.BLADE,Vector2(-16.,-84.),"banditi","held",[Vector2(-16,-84),Vector2(-6,-68)],"Portatore di casse",Beast.TOLL],
		[111,Foe.HEAD,Vector2(-19.,-87.),"banditi","held",[Vector2(-19,-87),Vector2(-9,-71)],"Chi conta i secondi",Beast.CHIEF],
		[120,Foe.SINGER,Vector2(-150.,40.),"velo","",[],"Vedova di un minuto",Beast.WEEPER],
		[121,Foe.BLADE,Vector2(-154.,44.),"velo","",[Vector2(-154,44),Vector2(-146,38)],"Attardato di guardia",Beast.FALLEN],
		[122,Foe.BURIED,Vector2(-146.,46.),"velo","",[],"Chi doveva morire ieri"],
		[130,Foe.PREY,Vector2(-28.,-126.),"predatore","",[Vector2(-28,-126),Vector2(-18,-130)],"Strige dell’ultima ora",Beast.STRIGE],
		[131,Foe.PREY,Vector2(-33.,-122.),"predatore","night",[Vector2(-33,-122),Vector2(-40,-130)],"Strige dell’ultima ora",Beast.STRIGE],
		[140,Foe.BLADE,Vector2(56.,18.),"velo","",[Vector2(56,18),Vector2(64,12)],"Attardato di guardia",Beast.FALLEN],
		[141,Foe.BURIED,Vector2(61.,21.),"velo","",[],"Chi doveva morire ieri"],
		[150,Foe.PREY,Vector2(138.,-18.),"predatore","",[Vector2(138,-18),Vector2(128,-10)],"Lupo delle betulle",Beast.WOLF],
		[151,Foe.PREY,Vector2(142.,-22.),"predatore","",[Vector2(142,-22),Vector2(132,-14)],"Lupo delle betulle",Beast.WOLF],
		[152,Foe.PREY,Vector2(135.,-24.),"predatore","night",[Vector2(135,-24),Vector2(146,-16)],"Lupo delle betulle",Beast.WOLF],
		[160,Foe.SINGER,Vector2(104.,-122.),"velo","",[],"Vedova di un minuto",Beast.WEEPER],
		[161,Foe.BLADE,Vector2(100.,-126.),"velo","",[Vector2(100,-126),Vector2(92,-124)],"Attardato di guardia",Beast.FALLEN],
		[170,Foe.BURIED,Vector2(64.,134.),"velo","",[],"Chi doveva morire ieri"],
		[171,Foe.BLADE,Vector2(69.,130.),"velo","",[Vector2(69,130),Vector2(60,138)],"Attardato di guardia",Beast.FALLEN],
		[200,Foe.PREY,Vector2(-150.,-88.),"unico","",[Vector2(-150,-88),Vector2(-144,-76)],"Il Cuculo delle Sei",Beast.MOTHER,3,[Ranks.CALLER,Ranks.FURY]],
		[600,Foe.HEAD,Vector2(-47.,-93.),"unico","again",[],"Il socio di Basilio",Beast.CHIEF,1],
		[601,Foe.BLADE,Vector2(-53.,-93.),"unico","again",[],"Esattore",Beast.TOLL],
		[602,Foe.SINGER,Vector2(-43.,-99.),"unico","again",[],"Chi legge i contratti",Beast.WEEPER],
		[603,Foe.BLADE,Vector2(-40.,-90.),"unico","again",[],"Esattore",Beast.TOLL],
	]
	EVENTS = {
		"minuti":{"kind":"air","time":32.,"at":[],"prop":"minuti","begin":"Una cassa di minuti si è rotta in volo • Raccoglili prima che passino","good":{"say":"I minuti sono passati • Come fanno sempre"},"sound":"coins","pitch":1.6},
		"ferma":{"kind":"air","time":100.,"mist":1.,"at":[],"begin":"L’aria si ferma • Anche il respiro resta lì, davanti alla bocca","good":{"say":"L’aria riparte • Qualcuno finisce uno sbadiglio","love":1},"sound":"click","pitch":.4},
		"attardati":{"kind":"foes","time":170.,"at":[Vector2(-54.,1.),Vector2(-114.,8.)],"begin":"Gente in ritardo bussa a Quasigiorno • Sono in ritardo per la tomba","foes":[[Foe.BLADE,Vector2.ZERO,"Attardato di guardia",Beast.FALLEN],[Foe.BURIED,Vector2(2.4,1.),"Chi doveva morire ieri"],[Foe.BURIED,Vector2(-1.6,2.),"Chi doveva morire ieri"]],
			"good":{"love":5,"coins":30,"say":"Riposano • Tosca segna l’ora sul registro: le sei meno uno, come sempre"},"bad":{"love":-2,"say":"Hanno preso le sedie davanti all’osteria e si sono seduti • Ci vorrà un po’"},"sound":"gush"},
		"carro":{"kind":"foes","time":180.,"at":[Vector2(-36.,-12.),Vector2(-10.,-76.),Vector2(20.,0.)],"prop":"carro","begin":"Un carro del Banco ticchetta lungo la strada","foes":[[Foe.BLADE,Vector2(2.6,1.),"Esattore",Beast.TOLL],[Foe.BLADE,Vector2(-2.6,1.),"Esattore",Beast.TOLL],[Foe.HEAD,Vector2(0,3.),"Capo cassiere",Beast.CHIEF]],
			"good":{"love":7,"coins":45,"mark":["minuti_resi"],"say":"Le casse si aprono • In paese una vecchia ride per un minuto intero"},"bad":{"love":-3,"say":"Il carro è passato • A qualcuno, stasera, mancherà la fine di una frase"}},
		"milo":{"kind":"lost","time":260.,"who":"milo","at":[Vector2(-30.,-2.),Vector2(-128.,16.)],"home":Vector2(-80.,15.),"begin":"Milo è andato a cercare il suo compleanno • Da solo","found":"Milo • «Dev’essere da queste parti. Mamma ha detto: arriva domani.»   Riportalo in paese",
			"good":{"love":8,"find":true,"mark":["milo_salvo"],"say":"Milo è a casa • Cleofe gli mette una candelina in una mela"},"bad":{"say":"Milo è tornato da solo • Con nove anni, come ieri"}},
		"viandante":{"kind":"air","time":240.,"at":[],"begin":"Dalla strada del lago arriva un uomo che guarda l’orologio","good":{}},
	}
	HIDDEN = [
		["Il cucù senza tetto",Vector2(-118.,28.),"Carica",{"love":2,"coins":40},"Il cucù esce, ti guarda, rientra • Ha lasciato cadere qualcosa","C’è un orologio a cucù nel bosco, verso il lago"],
		["La merenda di cent’anni fa",Vector2(-34.,22.),"Assaggia",{"heal":100},"Il tè è ancora caldo • Naturalmente","Due sorelle facevano merenda oltre il prato di levante"],
		["La lapide in anticipo",Vector2(12.,60.),"Osserva",{"fame":1},"C’è il tuo nome • La data è graffiata via, e il fiore è fresco","Vicino al ruscello fermo c’è una lapide che nessuno vuole leggere"],
		["Il cannocchiale",Vector2(166.,-70.),"Guarda",{"reveal":[Vector2(130,-92),60.]},"Si vede la stessa luce rosa, più da vicino • Qualcuno ha scritto sul legno: «Non è lontana. È ferma»","A levante, sotto le colline, c’è un cannocchiale puntato sull’alba"],
		["Il debito d’onore",Vector2(-14.,-46.),"Raccogli",{"coins":60,"find":true},"Una borsa con un biglietto: «Per chi mi ha prestato un quarto d’ora. Non ha voluto dirmi il nome»","Lungo la strada della Meridiana qualcuno ha restituito un prestito"],
		["La botte ferma a mezz’aria",Vector2(-96.,64.),"Assaggia",{"tonics":2},"Il vino resta sospeso tra la botte e il bicchiere • Basta mettere la bocca nel mezzo","A Ercole è caduta una botte. Non è ancora arrivata a terra"],
	]
	HERBS = [Vector2(-128.,20.),Vector2(-140.,0.),Vector2(-110.,-16.),Vector2(-98.,-40.),Vector2(-60.,-20.),Vector2(-40.,-24.),Vector2(-12.,-10.),Vector2(8.,-24.),Vector2(30.,-20.),Vector2(-24.,16.),Vector2(-50.,24.),Vector2(-90.,40.),Vector2(-112.,40.),Vector2(-70.,-48.),Vector2(56.,2.),Vector2(-128.,-24.)]
	NOTES = ["A nord c’è il Banco dei Minuti: Basilio Strozzaminuti presta tempo a chi non ne ha, e lo rivuole con gli interessi. Si può chiudere con la forza, cassa per cassa, o con la prima ricevuta che firmò.","Le casse sono aperte e metà degli esattori se n’è andata. Basilio resta.","Il Banco è fallito. I minuti impegnati tornano a casa da soli, uno alla volta.","Al posto del Banco c’è un giardino con una panchina. Ci si può stare quanto si vuole: è gratis.","Il Banco ha riaperto lo sportello."]
	learn(preload("res://alba_vita_testi.gd"))

func start_event(g,one: String):
	super.start_event(g,one)
	if one=="minuti":
		strew(g)

# Six of them in a ring, wherever the ground can be walked.
func strew(g):
	loose.clear()
	var here := flat(g.hero.position)
	for i in 6:
		var p := here
		for reach in [15.,12.,9.,6.]:
			var q: Vector2 = here+Vector2.from_angle(i*TAU/6.+.4)*reach
			if land.walkable(at(q),at(q)).distance_to(at(q))<.3:
				p = q
				break
		loose.append([p,p==here])
	lay()

func lay():
	for i in loose.size():
		var ball: Node3D = scene.props.minuti.get_child(i)
		ball.visible = not loose[i][1]
		ball.position = at(loose[i][0])+Vector3.UP*1.1-scene.props.minuti.position

func moments(g,dt: float):
	if event!="minuti" or loose.is_empty() or g.panel:
		return
	var here := flat(g.hero.position)
	for i in loose.size():
		if not loose[i][1] and here.distance_to(loose[i][0])<1.6:
			loose[i][1] = true
			# Each of them gives a little time to reach the next.
			event_left += 5.
			Foley.play(g.land,"coins",-8.,1.4+.08*i)
			g.impact.sparks(g.land,at(loose[i][0])+Vector3.UP,Color("ffd890"))
			lay()
	if loose.all(func(one): return one[1]):
		loose.clear()
		g.say("Tutti e sei • I minuti ti si posano in mano   "+apply(g,{"coins":60,"heal":60,"love":3}))
		event = ""
		event_left = 0.
		dress(g)
		folk.refresh(g)
