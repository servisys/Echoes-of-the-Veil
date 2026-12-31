extends Node

# Pictures of the first chapters:
# xvfb-run godot --rendering-driver opengl3 --resolution 1408x648 res://tests/capture_esordio.tscn -- FOLDER [name...]
const T = preload("res://esordio_testi.gd")
# people, step, hero, where the camera looks, distance, seconds, marks
const SHOTS := {
	"ro-anima":[5,107,Vector2(110.6,61.4),Vector2(109,58),6.,2.,0],"rg-anima":[6,108,Vector2(-233.6,12.4),Vector2(-236.4,10.8),6.,2.,0],"rp-anima":[7,107,Vector2(58.6,82.4),Vector2(61,80),6.,2.,0],
	"ri-anima":[8,107,Vector2(263,.8),Vector2(265,-2.6),6.,2.,0],"rx-anima":[9,108,Vector2(-182.6,-21),Vector2(-180.4,-22.8),6.,2.,0],"rz-anima":[10,108,Vector2(-251,98.4),Vector2(-253.6,96.6),6.,2.,0],"rt-anima":[11,108,Vector2(-133,63.4),Vector2(-135,61.4),7.,2.,0],"rt-sassi":[11,103,Vector2(-90,73),Vector2(-94,73),7.,2.,0],
	"g-lanterne2":[6,8,Vector2(-154,4),Vector2(-146,3),9.,1.2,0],"z-pesca2":[10,8,Vector2(-181.6,83),Vector2(-180,78),7.,2.,0],"t-sasso":[11,3,Vector2(-134,79),Vector2(-133,76.4),6.,2.,0],
	"g-inizio":[6,1,Vector2(-231.4,13.4),Vector2(-236.4,13),7.,2.,0],"g-forzieri":[6,3,Vector2(-228,9),Vector2(-226.6,13.4),7.,2.,0],"g-lanterne":[6,4,Vector2(-209,3),Vector2(-198,2),9.,1.2,0],
	"g-parte":[6,10,Vector2(-104,2),Vector2(-100.4,.6),6.,2.,0],"g-esattore":[6,9,Vector2(-131,9),Vector2(-122,8),8.,3.,-2],
	"p-inizio":[7,1,Vector2(54,85.4),Vector2(59.4,77),7.,2.,0],"p-colazione":[7,4,Vector2(58,81),Vector2(56.4,74),7.,2.,0],"p-storia":[7,8,Vector2(80,106),Vector2(80,98),10.,7.,-1],
	"p-prefica":[7,10,Vector2(46,100),Vector2(38,99),8.,3.,-2],"p-pagina":[7,2,Vector2(60.4,79),Vector2(62.6,77),6.,1.,0],
	"i-inizio":[8,1,Vector2(263,2),Vector2(262,-6),7.,2.,0],"i-linea":[8,5,Vector2(262,7),Vector2(262,14),10.,8.,-1],"i-marcia":[8,9,Vector2(198,6),Vector2(192,2),8.,2.4,1],"ri-marcia":[8,103,Vector2(207,1),Vector2(214,3),8.,2.4,1],"i-pagina":[8,3,Vector2(261,-3),Vector2(260.6,-6),6.,1.,0],
	"x-inizio":[9,1,Vector2(-184,-18),Vector2(-182,-24),7.,2.,0],"x-foglie":[9,3,Vector2(-182,-16.6),Vector2(-186,-16),6.,2.,0],"x-orme":[9,10,Vector2(-170,3),Vector2(-165,5),7.,2.,1],"x-lupo":[9,11,Vector2(-131,9),Vector2(-122,8),8.,3.,-2],"x-pagina":[9,2,Vector2(-187,-22),Vector2(-188.4,-24.4),6.,1.,0],
	"z-inizio":[10,1,Vector2(-277.4,98.4),Vector2(-275,103),7.,2.,0],"z-pesca":[10,3,Vector2(-250.6,98),Vector2(-252,93),7.,2.,0],"z-tronchi":[10,6,Vector2(-218,100),Vector2(-211,104),8.,2.,0],"z-barcaiolo":[10,9,Vector2(-159,95),Vector2(-150,95),8.,3.,-2],"z-borsa":[10,10,Vector2(-128,95),Vector2(-124.2,96),6.,2.,0],
	"t-inizio":[11,1,Vector2(-139,64),Vector2(-133,59),8.,2.,0],"t-campane":[11,2,Vector2(-134,64),Vector2(-133.6,69.6),8.,2.2,0],"t-nina":[11,5,Vector2(-122,76),Vector2(-120,79),7.,2.,0],"t-sassi":[11,4,Vector2(-128,75),Vector2(-122,71),8.,2.,0],"t-pagina":[11,5,Vector2(-122,76),Vector2(-120,79),6.,1.,0],
	"o-inizio":[5,1,Vector2(107.6,64),Vector2(112,60),7.,2.,0],"o-tacche":[5,4,Vector2(110,59),Vector2(111,55.4),6.,2.,0],
	"o-cerchio":[5,5,Vector2(110,66),Vector2(113,60),10.,6.,-1],"o-zuppa":[5,8,Vector2(110,63),Vector2(112,60),6.,2.,0],
	"o-barriere":[5,8,Vector2(99,41),Vector2(100.4,36),7.,2.,0],"o-vivandiere":[5,9,Vector2(98,17),Vector2(98,6),9.,3.,-2],"o-pagina":[5,4,Vector2(110,59),Vector2(111,55.4),6.,1.,0],
	"r-morvano":[T.DEAD,107,Vector2(239.4,87.6),Vector2(237.6,91.),6.,2.,0],"r-elfo":[T.ELF,107,Vector2(-293.6,9.6),Vector2(-297.4,12.4),6.,2.,0],
	"r-ferino":[T.FERAL,108,Vector2(215.8,3.6),Vector2(213,1.1),5.,2.,0],"r-umano":[T.MAN,107,Vector2(55.4,17.4),Vector2(58.4,14.6),6.,2.,0],
	"r-nano":[T.DWARF,105,Vector2(0,-4734.6),Vector2(1.2,-4739),6.,2.,0],"r-cerchio":[T.MAN,105,Vector2(95.4,-20),Vector2(94.4,-24),6.,2.,0],
	"r-canto":[T.ELF,104,Vector2(-291,1),Vector2(-288,-1.8),6.,2.,0],
	"f-inizio":[T.FERAL,1,Vector2(209.6,4.4),Vector2(213,1),7.,2.,0],"f-traccia":[T.FERAL,3,Vector2(235.6,8.4),Vector2(238,7),6.,2.,1],
	"f-branco":[T.FERAL,4,Vector2(284,7),Vector2(290,5),8.,3.,-2],"f-corno":[T.FERAL,5,Vector2(289.4,5.6),Vector2(291.2,4.2),4.,2.,0],
	"f-grigia":[T.FERAL,9,Vector2(247,10),Vector2(256,9),7.,1.,0],"f-gabbia":[T.FERAL,10,Vector2(163.4,4.8),Vector2(166,2.8),6.,2.,0],
	"f-pagina":[T.FERAL,8,Vector2(271,9),Vector2(269,7),6.,1.,0],"f-muto":[T.FERAL,7,Vector2(275,9),Vector2(270,8),8.,3.,-2],
	"u-inizio":[T.MAN,1,Vector2(59.4,15.4),Vector2(56.4,13),7.,2.,0],"u-leve":[T.MAN,4,Vector2(58,11),Vector2(56,8),7.,2.,1],
	"u-veglia":[T.MAN,5,Vector2(62,13),Vector2(62,6),10.,7.,-1],"u-farina":[T.MAN,6,Vector2(83.4,3.8),Vector2(86,2.4),6.,2.,1],
	"u-carro":[T.MAN,8,Vector2(112,-5),Vector2(115.2,-7.2),7.,2.,0],"u-canta":[T.MAN,9,Vector2(95,-15),Vector2(93,-22),8.,3.,-2],
	"u-lumi":[T.MAN,12,Vector2(43,13.4),Vector2(46,11),7.,2.,1],"u-pagina":[T.MAN,11,Vector2(58,14),Vector2(56.4,13),6.,1.,0],
	"n-inizio":[T.DWARF,1,Vector2(-3.6,-4701.6),Vector2(-6,-4705),6.,2.,0],"n-borla":[T.DWARF,2,Vector2(3,-4702),Vector2(6.2,-4703),6.,2.,0],
	"n-sala":[T.DWARF,3,Vector2(-4,-4722),Vector2(0,-4738),8.,2.,1],"n-incudine":[T.DWARF,4,Vector2(0,-4734.6),Vector2(0,-4738),7.,1.75,3],
	"n-forgia":[T.DWARF,5,Vector2(3,-4734),Vector2(0,-4750),9.,7.,-1],"n-nomi":[T.DWARF,6,Vector2(41,-4741),Vector2(45,-4733),7.,2.,1],
	"n-miniera":[T.DWARF,8,Vector2(-40,-4738),Vector2(-51,-4738),8.,3.,-2],"n-nicchia":[T.DWARF,9,Vector2(-51,-4743),Vector2(-54,-4745),6.,2.,0],
	"n-porta":[T.DWARF,12,Vector2(12,-4780),Vector2(10,-4789),8.,2.,0],"n-monte":[T.DWARF,13,Vector2(-431,-25),Vector2(-420,-24),9.,2.,0],
	"n-monte2":[T.DWARF,13,Vector2(-428.6,-27.6),Vector2(-430.4,-21.5),7.,2.,0],
	"m-inizio":[T.DEAD,"",Vector2(236,79),Vector2(236,93),8.,3.,0],"m-lapide":[T.DEAD,"",Vector2(236,89.6),Vector2(236,93),5.,2.,0],
	"m-tombe":[T.DEAD,"graves",Vector2(219.5,61.6),Vector2(222,58.6),7.,2.,0],"m-corda":[T.DEAD,"rope",Vector2(188.5,89),Vector2(186,92),6.,2.,0],
	"m-lumi":[T.DEAD,"lamps",Vector2(231,75),Vector2(228,71),7.,2.,5],"m-veglia":[T.DEAD,"watch",Vector2(236,77),Vector2(236,84),10.,6.,-1],
	"m-inciso":[T.DEAD,"lamps",Vector2(236,90),Vector2(236,93),4.,2.,0],"m-case":[T.DEAD,"doors",Vector2(0,86),Vector2(-4,90),7.,2.,0],
	"e-inizio":[T.ELF,"",Vector2(-295,11),Vector2(-300,4),10.,2.4,0],"e-germogli":[T.ELF,"shoots",Vector2(-291,1),Vector2(-288,-1.8),6.,2.,1],
	"e-canto":[T.ELF,"watch",Vector2(-292.4,15.6),Vector2(-299,4),10.,6.,-1],"e-cervo":[T.ELF,"follow",Vector2(-288.4,10.6),Vector2(-292,9),7.,2.,0],
	"e-corsa":[T.ELF,"follow",Vector2(-281,9),Vector2(-268,8.6),7.,1.1,1],"e-laccio":[T.ELF,"snares",Vector2(-205.6,6.6),Vector2(-208.8,5.2),6.,2.,0],
	"e-rete":[T.ELF,"net",Vector2(-155,6.6),Vector2(-152,5),6.,2.,0],"e-fuochi":[T.ELF,"fires",Vector2(-113,7),Vector2(-116.6,4.6),8.,2.,0],
	"e-carro":[T.ELF,"cart",Vector2(-96.4,5.2),Vector2(-93,3.6),7.,2.,0],"pagina":[T.DEAD,"page",Vector2(236,89.6),Vector2(236,93),6.,1.,0]}
var g

func _ready():
	var args := OS.get_cmdline_user_args()
	RenderingServer.render_loop_enabled = false
	for one in args.slice(1) if args.size()>1 else SHOTS.keys():
		await shoot(one,args[0])
	get_tree().quit()

func start(race: int):
	if g:
		g.free()
	g = preload("res://world.tscn").instantiate()
	g.file = ""
	add_child(g)
	g.set_physics_process(false)
	for node in g.get_children():
		if node is CanvasLayer and node!=g.hud and node.get_script()==preload("res://overture.gd"):
			node.queue_free()
	g.path.choose(["guerriero","ranger","guerriero","ranger","negromante","barbaro","ladro","burattinaio","guerriero","ladro","paladino","druido"][race])
	g.onset.rehearse(g,race)
	g.duel.welcomed = true

func shoot(id: String,folder: String):
	var spec: Array = SHOTS[id]
	if not g or g.onset.race!=spec[0]:
		start(spec[0])
	var o = g.onset
	g.close()
	o.clear(g)
	o.step = spec[1] if spec[1] is int else maxi(1,o.turn(spec[1]))
	if spec[1] is String and spec[1]=="follow":
		o.step = o.turn("watch")+1
	if spec[1] is String and spec[1]=="doors":
		o.step = 13
	o.told = id!="pagina"
	o.wait = 0.
	o.marks = spec[6]&7 if spec[6]>0 else 0
	o.down = 0
	o.burning = 0. if spec[6]==-1 else -1.
	o.pick = 1 if id=="m-inciso" else 0
	o.scene.falling = 0. if id=="e-inizio" else -1.
	o.ready_step()
	o.scene.dress(o)
	if id=="e-corsa":
		o.scene.friend.position = g.land.terra.on(-279,8.6)
	g.lands.refresh(g)
	o.refresh(g)
	g.hero.position = o.ground(spec[2].x,spec[2].y)
	g.zoom = spec[4]
	var way: Vector2 = spec[3]-spec[2]
	# A little aside, or the hero hides what there is to see.
	g.yaw = atan2(-way.x,-way.y)+(0. if id=="pagina" or spec[6]<0 else .38)
	g.travel_yaw = g.yaw
	g.facing = Vector3(way.x,0,way.y).normalized()
	g.hero.rotation.y = g.yaw
	g.hud.visible = id.ends_with("pagina") or id in ["m-inizio","m-veglia","f-pagina","u-pagina","u-leve","n-incudine","f-traccia"]
	for i in int(spec[5]/.05):
		g.health = 100
		g._physics_process(.05)
	if id.ends_with("-pagina"):
		o.page(g,o.plan().page)
	await get_tree().process_frame
	RenderingServer.render_loop_enabled = true
	for i in 4:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(folder+"/"+id+".jpg",.9)
	RenderingServer.render_loop_enabled = false
