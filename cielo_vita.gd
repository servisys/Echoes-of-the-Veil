extends "res://approdo.gd"

# Above the clouds, round the tower of the king. When the main story is over
# and the first bell is quiet, whoever was waiting for an audience can be seen
# at last: the queue had grown so long that its tail became a town,
# Soprabruma, where people live inside the bells that no longer ring. At its
# head a chamberlain nobody told that the king is gone goes on calling
# numbers. The data of contrada.gd, from the middle of the tower; the words
# are in cielo_vita_testi.gd, what is seen in cielo_vita_scena.gd. The terrace
# of the king stays as torre.gd made it, with its bell in the middle.
const Torre = preload("res://torre.gd")
const PLOTS := [
	[Vector2(11,0),Vector2(30,0),3.2],[Vector2(-11,0),Vector2(-32,0),3.2],
	[Vector2(40,0),Vector2(56,-4),17.],
	[Vector2(56,-16),Vector2(56,-38),5.],[Vector2(52,-44),Vector2(52,-44.5),10.],
	[Vector2(50,-44),Vector2(10,-48),5.],[Vector2(10,-48),Vector2(-22,-46),5.5],[Vector2(-22,-46),Vector2(-44,-24),5.],
	[Vector2(50,12),Vector2(46,24),5.],[Vector2(46,24),Vector2(22,38),5.],[Vector2(14,46),Vector2(14,46.5),9.],
	[Vector2(14,46),Vector2(-16,46),6.],[Vector2(-16,46),Vector2(-34,22),5.],[Vector2(-34,22),Vector2(-44,6),5.],
	[Vector2(-46,-8),Vector2(-58,-10),18.],
]
# The seven lesser towers of torre.gd that come up through the clouds.
const SPIRES := [Vector2(10.5,32.4),Vector2(40.,15.4),Vector2(44.6,-26.8),Vector2(4.7,-33.7),Vector2(-29.9,-30.9),Vector2(-51.8,4.5),Vector2(-18.5,28.5)]
# Posts with a rope, along every way: one holds on to them when the wind comes.
const POSTS := [Vector2(20.,2.4),Vector2(-20.,-2.4),Vector2(29.,-6.),Vector2(40.,-11.),Vector2(53.,2.),Vector2(60.6,-7.),Vector2(52.4,-20.),Vector2(59.6,-30.),Vector2(47.,-37.),Vector2(34.,-41.6),Vector2(20.,-51.),Vector2(2.,-43.6),Vector2(-12.,-50.4),Vector2(-27.,-46.),Vector2(-40.6,-24.),
	Vector2(52.6,16.),Vector2(42.,29.6),Vector2(29.,38.6),Vector2(19.4,41.),Vector2(4.,50.4),Vector2(-10.,41.6),Vector2(-27.6,38.),Vector2(-34.,14.6),Vector2(-36.,-13.),Vector2(-50.,-22.),Vector2(-66.,-1.)]
# A gust: how often, how long one has to reach a post, how many before the
# wind gives up, how far it carries who holds on to nothing.
const GUST := 6.5
const GATHER := 3.6
const HELD_ON := 4
const CARRY := 5.5
var post_ := -1
var gather := 0.
var pause_ := 2.
var held_ := 0
var blown := 0.
var way_ := Vector3.ZERO
var ring_: Node3D
var streaks: CPUParticles3D

func _init():
	settle_at(Torre.CENTER)
	id = "cielo"
	title = "Soprabruma"
	icon = "bell"
	tint = "9aa8c8"
	first = 39000
	zone = "cielo"
	hearth = Vector2(47.,.6)
	herb_name = "fior di nembo"
	kind_of_sky = 3.
	bright = [Color("dfe2ea"),Color("93a2b8"),.0065]
	FORT = {"name":"Anticamera","at":Vector2(-53,-9),"stores":[Vector2(-40.,-19.),Vector2(-37.,1.4),Vector2(-64.6,3.)],"verb":"Strappa il rullo","count":"rulli",
		"burnt":"Un rullo di numeri in meno • %d su 3","weak":"Finiti i numeri, finita la fila • Metà della sala va a casa, il Ciambellano resta","build":1200.,"peace":1500.,"story":"udienza","again":"ritorno_cielo",
		"back":"Un campanello, da ponente • L’Anticamera ha ricominciato a chiamare i numeri","defended":"La sala è vuota • Qualcuno, per abitudine, dice «prego»","song":["Un momento di attesa",3]}
	BLOWS = [
		["fan",false,5.4,0.,1.1,false,"Riverenza larga • Passa alle spalle"],
		["spear",false,9.,0.,1.2,false,"In fila indiana • Scansati di lato"],
		["ring",true,3.,0.,1.2,true,"Prego, si accomodi • Esci: pianterà il bastone"],
	]
	STUCK_WORD = "Il bastone si è piantato fra due pietre • Il Ciambellano è scoperto: colpisci!"
	SECOND = {"say":"Ser Cerimonio • «Avanti il prossimo!»   Vengono in due, e litigano per la precedenza",
		"call":[[Foe.BLADE,Vector2(-3.2,2.),"Dopo di lei",Beast.TOLL],[Foe.BLADE,Vector2(3.4,2.),"No, dopo di lei",Beast.TOLL]],"pools":0}
	ROLL = [
		[0,Foe.OFFICER,Vector2(-58.,-9.),"unico","held",[],"Ser Cerimonio, ciambellano",Beast.CHIEF,1],
		[1,Foe.HEAD,Vector2(-50.,-3.),"banditi","held",[],"Maestro di sala",Beast.CHIEF],
		[2,Foe.BLADE,Vector2(-62.,-15.),"banditi","held",[],"Valletto in livrea",Beast.TOLL],
		[3,Foe.SINGER,Vector2(-55.,-18.),"banditi","held",[],"Chi annuncia gli altri",Beast.WEEPER],
		[4,Foe.BLADE,Vector2(-43.,-3.),"banditi","full",[],"Valletto in livrea",Beast.TOLL],
		[5,Foe.BLADE,Vector2(-64.,-3.),"banditi","full",[],"Valletto in livrea",Beast.TOLL],
		[6,Foe.BLADE,Vector2(-46.,-17.),"banditi","full",[],"Valletto in livrea",Beast.TOLL],
		[100,Foe.PREY,Vector2(-2.,-46.),"predatore","night",[Vector2(-2,-46),Vector2(6,-49)],"Cornacchia di corte",Beast.STRIGE],
		[101,Foe.PREY,Vector2(4.,-50.),"predatore","night",[Vector2(4,-50),Vector2(-6,-48)],"Cornacchia di corte",Beast.STRIGE],
		[110,Foe.BLADE,Vector2(-26.,32.),"banditi","held",[Vector2(-26,32),Vector2(-20,41)],"Valletto in cerca di posti",Beast.TOLL],
		[111,Foe.HEAD,Vector2(-22.,38.),"banditi","held",[Vector2(-22,38),Vector2(-30,27)],"Capofila",Beast.CHIEF],
		[120,Foe.BURIED,Vector2(-14.,-45.),"velo","",[],"Vuoto d’aria"],
		[121,Foe.BURIED,Vector2(-22.,-48.),"velo","night",[],"Vuoto d’aria"],
		[130,Foe.BLADE,Vector2(-6.,47.),"velo","night",[],"Chi ha perso il posto",Beast.DROWNED],
		[200,Foe.BLADE,Vector2(30.,-46.),"unico","",[Vector2(30,-46),Vector2(22,-47)],"La Cometa Zoppa",Beast.FERRYMAN,2,[Ranks.FURY,Ranks.BLOOD]],
		[600,Foe.HEAD,Vector2(-58.,-9.),"unico","again",[],"Donna Precedenza",Beast.WEEPER,1],
		[601,Foe.BLADE,Vector2(-63.,-5.),"unico","again",[],"Valletto supplente",Beast.TOLL],
		[602,Foe.SINGER,Vector2(-55.,-17.),"unico","again",[],"Chi annuncia gli altri",Beast.WEEPER],
		[603,Foe.BLADE,Vector2(-49.,-5.),"unico","again",[],"Valletto supplente",Beast.TOLL],
	]
	EVENTS = {
		"vento":{"kind":"air","time":80.,"mist":.1,"at":[],"begin":"Si alza il vento, quello grosso • Quando fischia, corri al palo che si accende e tieniti alla corda","good":{"say":"Il vento passa oltre • Qualcuno conta i cappelli: ne avanza uno"},"sound":"gush","pitch":.6},
		"valletti":{"kind":"foes","time":180.,"at":[Vector2(-20.,44.),Vector2(34.,30.),Vector2(24.,-46.)],"prop":"sedie","begin":"Un campanello, lontano • I valletti dell’Anticamera girano con un carro di sedie: vengono a riprendersi la fila","foes":[[Foe.BLADE,Vector2(2.6,1.),"Valletto con la sedia",Beast.TOLL],[Foe.HEAD,Vector2(0,2.6),"Capofila",Beast.CHIEF]],"if":"!free",
			"good":{"love":7,"coins":35,"mark":["sedie_salve"],"say":"Il carro di sedie resta al paese • Finalmente ci si siede per riposare"},"bad":{"love":-3,"say":"Hanno riportato in fila tre persone e un cane • Il cane ha avuto un numero migliore"}},
		"spifferi":{"kind":"foes","time":200.,"if":"night","at":[Vector2(-14.,45.),Vector2(-8.,-47.),Vector2(56.,-26.)],"begin":"Stanotte dalle nuvole sale chi non ha mai trovato la porta • Bussa, ma non c’è niente a cui bussare","foes":[[Foe.BLADE,Vector2.ZERO,"Chi ha sbagliato piano",Beast.DROWNED],[Foe.BLADE,Vector2(3.,1.),"Chi ha sbagliato piano",Beast.DROWNED],[Foe.SINGER,Vector2(1.,-2.),"Uno spiffero",Beast.WEEPER]],
			"good":{"love":3,"herbs":2,"tonics":1,"say":"Le nuvole si richiudono • Da sotto, qualcuno dice «scusate»"},"bad":{"say":"All’alba sono ridiscesi • Hanno chiuso piano, per educazione"},"pitch":.6},
		"cornacchie":{"kind":"foes","time":180.,"at":[Vector2(50.,-42.),Vector2(14.,47.),Vector2(-20.,-46.)],"begin":"Le cornacchie di corte hanno preso il bucato • Una ha già addosso un cappello","foes":[[Foe.PREY,Vector2.ZERO,"Cornacchia col cappello",Beast.STRIGE],[Foe.PREY,Vector2(3.,1.),"Cornacchia di corte",Beast.STRIGE],[Foe.PREY,Vector2(-2.6,1.6),"Cornacchia di corte",Beast.STRIGE]],
			"good":{"love":5,"coins":25,"say":"Bucato recuperato • Manca un calzino. Manca sempre un calzino"},"bad":{"love":-2,"say":"Sono volate via vestite • Zenobia dice che almeno avevano gusto"}},
		"perso":{"kind":"lost","time":260.,"who":"dodici","at":[Vector2(10.,48.),Vector2(-18.,-45.)],"home":Vector2(46.,-4.),"begin":"A Soprabruma non si trova Dodici • Alla conta erano undici, e poi tredici","found":"Dodici • «Mi ero messo in fila. Non c’era nessuno. Ero il primo!»   Riportalo al paese",
			"good":{"love":8,"find":true,"mark":["dodici_salvo"],"say":"Dodici è a casa • Racconta a tutti di essere stato il primo"},"bad":{"say":"Dodici è tornato da solo • È arrivato dodicesimo, dice, e nessuno sa di che cosa"}},
		"caduto":{"kind":"air","time":240.,"at":[],"begin":"Un signore è appena caduto a Soprabruma • Dal basso","good":{}},
	}
	HIDDEN = [
		["La sedia numero uno",Vector2(-70.,-14.),"Siediti",{"heal":60,"fame":1},"Una sedia dorata, impolverata, col cartellino: «Lei è il prossimo» • Ti siedi. Non succede niente. È bellissimo","In fondo all’Anticamera c’è una sedia che nessuno ha mai osato usare"],
		["Il cestino dei desideri",Vector2(70.,-9.),"Fruga",{"coins":60},"Sessanta corone, lanciate dalla valle da qualcuno con molta forza • E un biglietto: «se arriva, tenete il resto»","Al bordo di levante c’è una rete tesa sotto il parapetto"],
		["Il nido sulla corda",Vector2(19.,50.),"Guarda",{"herbs":3,"love":2},"Un nido fatto di spaghi di aquilone • Dentro tre piume e una lettera d’amore, usata come materasso","Alla terrazza degli aquiloni qualcuno ha fatto il nido con la posta"],
		["Il registro dei cognomi",Vector2(-47.,-23.),"Leggi",{"love":2,"fame":1},"Una colonna di nomi, una di numeri. In fondo, in una grafia incerta: «Cerimonio, numero zero. In attesa di istruzioni»","Dietro le sedie dell’Anticamera c’è un registro caduto"],
		["La lente della lampionaia",Vector2(57.,-51.),"Raccogli",{"find":true},"Una lente grossa come una mano, consumata al centro • Chi guarda sempre la stessa stella la consuma un po’","Al belvedere, dietro le lampade, brilla un vetro"],
		["La scala che manca",Vector2(-34.,-40.),"Affacciati",{"tonics":2,"reveal":[Vector2(0,0),70.]},"Dodici gradini, poi il cielo • Da qui si vede tutta la valle, piccola, con le luci accese. Una la conosci","A nord-ovest c’è una scala che scende e poi cambia idea"],
		["Il posto del re",Vector2(0.,-10.6),"Siediti",{"heal":60,"love":3},"La pietra è fredda, e più bassa di quanto sembri. Sotto il bracciolo qualcuno ha inciso, con un’unghia: «che noia»","Sul seggio del re non si è più seduto nessuno"],
	]
	HERBS = [Vector2(66.,3.6),Vector2(36.,-5.6),Vector2(50.,-16.),Vector2(57.,9.),Vector2(58.,-22.),Vector2(44.,-46.),Vector2(16.,-45.),Vector2(-8.,-43.),Vector2(-36.,-35.),Vector2(48.,20.),Vector2(34.,34.),Vector2(8.,42.),Vector2(-12.,49.),Vector2(-38.,20.)]
	NOTES = ["Nell’Anticamera Ser Cerimonio chiama numeri per un’udienza che non ci sarà. Si può vincere con la forza, strappare i tre rulli dei numeri, o portargli la lettera di dimissioni del re: forse è rimasta al suo posto, sulla torre.","I numeri sono finiti e metà della sala è andata a casa. Il Ciambellano resta.","L’Anticamera è chiusa. Nessuno aspetta più nessuno.","Dietro la porta dell’udienza hanno messo due panche e una balaustra: ci si va a guardare il tramonto. Senza numero.","Donna Precedenza ha riaperto l’Anticamera."]
	learn(preload("res://cielo_vita_testi.gd"))

func place(g):
	return g.land.road.tower

func grown(g) -> bool:
	return place(g).ending!=0

func make_ground():
	var out = preload("res://approdo_terra.gd").new(Torre.CENTER,PLOTS)
	for p in SPIRES:
		out.block(out.spot(p),3.7)
	return out

func make_scene():
	return preload("res://cielo_vita_scena.gd").new()

func within(p: Vector3) -> bool:
	return Torre.within(p)

# How the story of the king ended.
func one_holds(w: String) -> bool:
	match w:
		"spezzata": return place(world.get_ref()).ending==Torre.BREAK
		"vegliata": return place(world.get_ref()).ending==Torre.WATCH
		"intrecciata": return place(world.get_ref()).ending==Torre.WEAVE
	return super(w)

# For who starts from here, to try it.
func rehearse(g):
	var tower = place(g)
	g.land.road.court.seen = true
	tower.greeted = true
	tower.fallen = true
	if not tower.ending:
		tower.ending = tower.WEAVE

# ------------------------------------------------------ the wind, by the gust

func moments(g,dt: float):
	if blown>0.:
		blown -= dt
		var here: Vector3 = g.hero.position
		g.hero.position = g.land.walkable(here,here+way_*CARRY*dt*2.)
	if event!="vento" or g.panel or g.duel.fighting:
		still()
		held_ = 0
		return
	if post_<0:
		pause_ -= dt
		if pause_<=0.:
			whistle(g)
		return
	gather -= dt
	Omen.ripen(ring_,true,1.-gather/GATHER)
	if gather>0.:
		return
	var safe := flat(g.hero.position).distance_to(POSTS[post_])<2.3
	Foley.play(g.land,"gush",-3.,.5)
	streak(g)
	still()
	if not safe:
		blown = .5
		g.say("Il vento ti porta via • Alla prossima, più vicino al palo")
		return
	held_ += 1
	if held_<HELD_ON:
		g.health = mini(100,g.health+5)
		g.say("Tenuto • %d di %d"%[held_,HELD_ON])
		return
	held_ = 0
	var gain := apply(g,{"love":4,"herbs":2,"tonics":1,"mark":["vento"]})
	g.say("Il vento ti lascia un cappello in mano, e se ne va offeso • "+gain)
	end_event(g,false)

# The nearest post that is still a run away.
func whistle(g):
	var here := flat(g.hero.position)
	var least := INF
	for i in POSTS.size():
		var gap := here.distance_to(POSTS[i])
		if gap>3.5 and gap<least:
			least = gap
			post_ = i
	pause_ = GUST-GATHER
	if least>16.:
		post_ = -1
		return
	gather = GATHER
	way_ = Vector3.RIGHT.rotated(Vector3.UP,clock.rng.randf()*TAU)
	ring_ = Omen.field(g.land,at(POSTS[post_])+Vector3.UP*.1,2.2,Omen.COLD)
	ring_.show()
	Foley.at(g.land,at(POSTS[post_]),"echo",-4.,1.7)

func streak(g):
	if not is_instance_valid(streaks):
		streaks = CPUParticles3D.new()
		tools.stage.add_child(streaks)
		streaks.one_shot = true
		streaks.emitting = false
		streaks.amount = 60
		streaks.lifetime = .7
		streaks.explosiveness = .5
		streaks.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		streaks.emission_box_extents = Vector3(9,2.4,9)
		streaks.particle_flag_align_y = true
		streaks.gravity = Vector3.ZERO
		streaks.spread = 2.
		streaks.initial_velocity_min = 22.
		streaks.initial_velocity_max = 30.
		var thread := BoxMesh.new()
		thread.size = Vector3(.025,1.5,.025)
		var pale := StandardMaterial3D.new()
		pale.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		pale.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		pale.albedo_color = Color(.9,.94,1.,.4)
		thread.material = pale
		streaks.mesh = thread
	streaks.position = g.hero.position-way_*6.+Vector3.UP*2.
	streaks.direction = way_
	streaks.restart()
	streaks.emitting = true

func still():
	if is_instance_valid(ring_):
		ring_.queue_free()
	ring_ = null
	post_ = -1

func leave(g):
	still()
	blown = 0.
	super(g)

func order(g) -> String:
	if event=="vento" and calm(g) and not g.duel.fighting and post_>=0:
		return "Corri al palo acceso • %d di %d"%[held_,HELD_ON]
	return super(g)
