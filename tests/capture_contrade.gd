extends Node

# Pictures of the living lands made of data:
# godot res://tests/capture_contrade.tscn -- FOLDER land [name...]
# hero, where the camera looks, hour, distance, and what must be true: camp,
# "flags", "event", "fight" (who stands there).
const SHOTS := {
	"borgo":{
		"mattina":[Vector2(28.,12.6),Vector2(40,13),9.,8.,{}],"notte":[Vector2(40.,14.),Vector2(28,13),22.,9.,{}],"fiume":[Vector2(43.,12.),Vector2(32,14),11.,9.,{}],"torta":[Vector2(33.,15.),Vector2(27,13),18.4,7.,{"flags":["festa_oggi"]}],
		"banco":[Vector2(-22.,47.),Vector2(-29,55),17.,8.,{}],"cauto":[Vector2(-26.,46.),Vector2(-28,53),14.,8.,{"fight":true}],"porta":[Vector2(26.4,-20.4),Vector2(22.6,-26),18.6,6.,{"flags":["casa_ricordata"]}],"piazza":[Vector2(9.,18.),Vector2(24,14),12.,12.,{}]},
	"mare":{
		"speranza":[Vector2(-34.6,5.),Vector2(-39,10.6),11.,6.,{"flags":["speranza_scesa","orizzonte_scatola"]}],"riga":[Vector2(0.,-16.),Vector2(3,-38),10.,8.,{"flags":["orizzonte_su"]}],
		"mattina":[Vector2(-38.,8.),Vector2(-54,2),9.,13.,{}],"notte":[Vector2(-44.,10.),Vector2(-54,-2),22.,10.,{}],"passaggio":[Vector2(-14.,8.),Vector2(-34,8),10.,12.,{}],
		"cantiere":[Vector2(46.,-11.),Vector2(52,-30),17.,7.,{}],"varata":[Vector2(58.,-20.),Vector2(82,-30),11.,7.,{"camp":3,"flags":["varata"]}],"domani":[Vector2(47.,-11.),Vector2(50,-21),14.,8.,{"fight":true}],
		"barche":[Vector2(44.,20.),Vector2(54,22),18.4,10.,{}],"acqua":[Vector2(-40.,8.),Vector2(-54,6),11.,11.,{"sea":1}],"dune":[Vector2(-44.,-22.),Vector2(-52,-36),10.,11.,{}]},
	"secca":{
		"mattina":[Vector2(36.,22.),Vector2(56,2),9.,13.,{}],"notte":[Vector2(44.,17.),Vector2(58,2),22.,10.,{}],"incrocio":[Vector2(0.,40.),Vector2(0,20),11.,11.,{"flags":["vicini"]}],
		"mutua":[Vector2(-42.,20.),Vector2(-52,-4),17.,11.,{}],"perito":[Vector2(-46.,16.),Vector2(-49,8),14.,8.,{"fight":true}],"ballo":[Vector2(-43.,16.),Vector2(-46,4),19.,10.,{"camp":3}],
		"prua":[Vector2(49.,-22.),Vector2(54,-36),20.,10.,{}],"pompa":[Vector2(-2.,44.),Vector2(-7,50),12.,7.,{}],"acqua":[Vector2(20.,29.),Vector2(40,14),11.,11.,{"sea":1}],"case":[Vector2(48.,3.),Vector2(58,-7),10.,6.,{}],
		"stiva":[Vector2(0.,-260.),Vector2(-1,-276),12.6,6.,{}],"brande":[Vector2(0.,-280.),Vector2(0,-290),12.,6.,{"flags":["arrivati"]}],"giornale":[Vector2(-1.,-322.),Vector2(1,-330),12.,6.,{}]},
	"fondo":{
		"piazza":[Vector2(-30.,42.),Vector2(-46,34),10.,12.,{}],"notte":[Vector2(-34.,46.),Vector2(-44,30),22.,10.,{}],"locanda":[Vector2(-34.,38.),Vector2(-29,28),10.,7.,{}],"ingresso":[Vector2(-26.,37.4),Vector2(-40,38),10.,8.,{}],
		"scavo":[Vector2(-42.,-36.),Vector2(-58,-48),9.,11.,{}],"mastro":[Vector2(-44.,-36.),Vector2(-52,-42),14.,8.,{"fight":true}],"giardino":[Vector2(34.,38.),Vector2(54,46),16.,12.,{}],"lago":[Vector2(45.,41.),Vector2(56,47),20.,8.,{}],
		"vena":[Vector2(44.,-30.),Vector2(48,-46),12.,11.,{}],"domenica":[Vector2(-48.,-38.),Vector2(-57,-48),16.,9.,{"camp":3}]},
	"citta":{
		"piazza":[Vector2(60.,14.),Vector2(74,-2),9.,11.,{}],"notte":[Vector2(62.,15.),Vector2(72,-2),22.,10.,{}],"specchi":[Vector2(74.,8.),Vector2(86,14),16.,8.,{}],"passaggio":[Vector2(36.,29.2),Vector2(60,20),10.,9.,{}],
		"teatro":[Vector2(65.,-30.),Vector2(63,-44),17.,11.,{}],"stampi":[Vector2(83.,-26.),Vector2(86,-38),11.,10.,{}],"guardaroba":[Vector2(-56.,12.),Vector2(-78,-6),17.,11.,{}],"gruccia":[Vector2(-69.,-3.),Vector2(-78,-5),14.,8.,{"fight":true}],
		"libero":[Vector2(-62.,2.),Vector2(-80,-8),16.,10.,{"camp":3}],"cereria":[Vector2(-64.,-36.),Vector2(-63,-48),21.,9.,{}],"sguardo":[Vector2(66.,-2.),Vector2(56,-4),20.6,9.,{"event":"sguardo"}]},
	"cielo":{
		"ponte":[Vector2(14.,.6),Vector2(40,-2),10.,12.,{}],"mattina":[Vector2(36.,4.),Vector2(60,-8),9.,12.,{}],"notte":[Vector2(41.,1.),Vector2(60,-8),22.,10.,{}],"case":[Vector2(48.,4.),Vector2(42,-15),16.,8.,{}],
		"anticamera":[Vector2(-32.,-6.),Vector2(-60,-10),12.,12.,{}],"ciambellano":[Vector2(-53.,-6.),Vector2(-60,-10),14.,8.,{"fight":true}],"porta":[Vector2(-58.,-8.),Vector2(-73,-10),18.6,9.,{"camp":3}],
		"belvedere":[Vector2(54.,-34.),Vector2(52,-50),21.5,10.,{}],"aquiloni":[Vector2(14.,38.),Vector2(14,54),11.,9.,{}],"lontano":[Vector2(14.,40.),Vector2(-40,0),9.,22.,{}]},
	"isola":{
		"mattina":[Vector2(-41.,2.),Vector2(-56,-8),9.,12.,{}],"notte":[Vector2(-46.,0.),Vector2(-56,-8),22.,9.,{}],"mangano":[Vector2(-47.,1.),Vector2(-45,5),11.,7.,{}],"passerella":[Vector2(-16.,-3.),Vector2(-40,-6),10.,12.,{}],
		"scuola":[Vector2(39.,-5.),Vector2(52,-12),17.,11.,{}],"libera":[Vector2(44.,-3.),Vector2(51,-14),11.,10.,{"camp":3}],"prospero":[Vector2(47.,-4.),Vector2(50,-13),14.,8.,{"fight":true}],"panca":[Vector2(-5.,-34.),Vector2(-7,-39),18.4,8.,{}],"cerchio":[Vector2(0.,16.),Vector2(0,0),11.,13.,{}],"gita":[Vector2(-24.,-3.),Vector2(-34,-4),10.,9.,{"event":"gita"}]},
	"delta":{
		"tornacqua":[Vector2(-275.,82.),Vector2(-277,98),9.,12.,{}],"tornacqua_notte":[Vector2(-270.,98.),Vector2(-277,94),22.,9.,{}],"rese":[Vector2(-275.6,97.),Vector2(-270,91.6),11.,7.,{}],
		"reti":[Vector2(-236.,94.),Vector2(-222,98),17.,12.,{}],"traghetto":[Vector2(-234.,96.),Vector2(-224,97),11.,10.,{"camp":3}],"osvaldo":[Vector2(-226.,102.),Vector2(-221,95),14.,8.,{"fight":true}],
		"piena":[Vector2(-256.,72.),Vector2(-264,80),13.,9.,{"event":"piena"}]},
	"colli":{
		"buonriposo":[Vector2(284.,89.),Vector2(273,99),9.,12.,{}],"buonriposo_notte":[Vector2(270.,95.),Vector2(280,102),22.,9.,{}],"forno_notte":[Vector2(271.,96.),Vector2(270.6,90),21.,7.,{}],
		"salotto":[Vector2(309.,73.),Vector2(309,58),18.4,10.,{}],"ballo":[Vector2(305.,71.),Vector2(309,61),21.,10.,{"camp":3}],"ifigenia":[Vector2(306.,67.),Vector2(310,59),14.,8.,{"fight":true}]},
	"pineta":{
		"mattina":[Vector2(-79.,3.),Vector2(-79,16),9.,12.,{}],"notte":[Vector2(-84.,12.),Vector2(-78,18),22.,9.,{}],"gocce":[Vector2(-82.,17.),Vector2(-81,23),17.,7.,{}],
		"segheria":[Vector2(-44.,-6.),Vector2(-44,-22),16.,12.,{}],"vivaio":[Vector2(-48.,-7.),Vector2(-44,-18),11.,11.,{"camp":3}],"pigna":[Vector2(-50.,-5.),Vector2(-55,-15),11.,14.,{"camp":3,"flags":["pino_cresciuto"]}],"anselmo":[Vector2(-47.,-11.),Vector2(-43,-20),14.,8.,{"fight":true}],"tronchi":[Vector2(-104.,8.),Vector2(-104,16),10.,10.,{}]},
	"campi":{
		"mattina":[Vector2(139.,-4.),Vector2(145,-18),9.,12.,{}],"notte":[Vector2(142.,-13.),Vector2(147,-19),22.,9.,{}],"cippo":[Vector2(135.,-20.),Vector2(131,-26),11.,8.,{}],
		"forno":[Vector2(73.,-9.),Vector2(72,-26),17.,12.,{}],"mensa":[Vector2(74.,-11.),Vector2(72,-20),12.,10.,{"camp":3}],"crispino":[Vector2(70.,-14.),Vector2(73,-22),14.,8.,{"fight":true}],"gino":[Vector2(117.,-27.),Vector2(114,-32),11.,8.,{}]},
	"selva":{
		"mattina":[Vector2(-188.,-15.),Vector2(-184,-30),9.,11.,{}],"notte":[Vector2(-190.,-24.),Vector2(-181,-30),22.,9.,{}],"filare":[Vector2(-197.,-24.),Vector2(-209,-31),11.,10.,{"flags":["nome_dato","innesto"]}],
		"carbonaia":[Vector2(-283.,-13.),Vector2(-282,-32),17.4,12.,{}],"alberelli":[Vector2(-284.,-16.),Vector2(-281,-32),11.,11.,{"camp":3}],"elvio":[Vector2(-284.,-20.),Vector2(-281,-29),14.,8.,{"fight":true}],
		"acero":[Vector2(-166.,-16.),Vector2(-160,-23),12.,8.,{}],"carro":[Vector2(-241.,3.),Vector2(-248,7),9.,8.,{"event":"carro"}]},
	"piana":{
		"mattina":[Vector2(218.,-10.),Vector2(219,-26),9.,11.,{}],"notte":[Vector2(222.,-18.),Vector2(215,-24),22.,9.,{}],"torta":[Vector2(221.,-16.),Vector2(218,-21),10.,7.,{"flags":["dieci_compiuti"],"camp":2}],
		"torre":[Vector2(258.,2.),Vector2(263,-18),17.,12.,{}],"granaio":[Vector2(262.,-1.),Vector2(264,-14),11.,10.,{"camp":3}],"fulgenzio":[Vector2(259.,-5.),Vector2(264,-14),14.,8.,{"fight":true}],
		"campo":[Vector2(287.,5.),Vector2(298,8),18.6,8.,{}],"controra":[Vector2(240.,2.),Vector2(226,-12),13.,9.,{"event":"controra"}]},
	"cenere":{
		"mattina":[Vector2(204.6,-99.6),Vector2(214,-104),8.2,9.,{}],"notte":[Vector2(206.,-101.4),Vector2(219,-100.6),22.,8.,{}],
		"forno":[Vector2(214.4,-100.6),Vector2(219.6,-101),17.6,6.,{}],"ricostruito":[Vector2(207.6,-99.6),Vector2(215,-109),11.,10.,{"camp":3,"flags":["nomi_scritti","campana_nuova"]}],
		"fonderia":[Vector2(-104.,-76.),Vector2(-113,-88),17.,10.,{}],"campane":[Vector2(-104.,-76.),Vector2(-111,-88),10.,10.,{"camp":3}],
		"ilario":[Vector2(-112.,-80.),Vector2(-112,-88),14.,8.,{"fight":true}],"pioggia":[Vector2(190.,-97.),Vector2(212,-103),12.,9.,{"event":"pioggia"}],
		"volto":[Vector2(291.4,-117.),Vector2(294.6,-127),16.,9.,{"flags":["volto_dato"]}],"duna":[Vector2(-93.4,-90.4),Vector2(-112,-90),19.4,8.,{}],
		"carro":[Vector2(78.,-86.),Vector2(83,-88.5),9.,8.,{"event":"convoglio"}]},
	"nevi":{
		"fuoco":[Vector2(32.,66.),Vector2(37.,72),18.6,7.,{"flags":["fuoco_campo","slitta"]}],"fucili":[Vector2(32.,67.),Vector2(37.,72),11.,6.,{"flags":["tutti_fuori"]}],
		"mattina":[Vector2(-104.,67.),Vector2(-92,56),9.,11.,{}],"notte":[Vector2(-104.,54.),Vector2(-90,66),22.,10.,{}],"alba":[Vector2(-116.,78.),Vector2(-96,62),6.8,10.,{"flags":["nome_vecchio"]}],
		"cava":[Vector2(92.,68.),Vector2(110,84),15.,12.,{}],"ascolto":[Vector2(98.,80.),Vector2(110,82),12.,10.,{"camp":3}],"ottavio":[Vector2(104.,76.),Vector2(110,90),13.,8.,{"fight":true}],
		"volta":[Vector2(-75.,73.),Vector2(-66.4,79),18.4,7.,{"flags":["volta_rende","puntelli"]}],"carro":[Vector2(14.,72.),Vector2(20,78),21.,8.,{"event":"carro"}],"montagna":[Vector2(-66.,52.),Vector2(20,34),12.,14.,{"event":"ascolto"}]},
	"alba":{
		"torta":[Vector2(-86.6,1.6),Vector2(-93.4,6.8),11.,6.,{"flags":["dieci_fatti","ora_piazza"]}],"candele":[Vector2(-88.,3.),Vector2(-92.6,6.6),19.6,5.,{"flags":["dieci_candele"]}],
		"mattina":[Vector2(-77.,25.),Vector2(-82,6),9.,12.,{}],"giorno":[Vector2(-77.,25.),Vector2(-82,6),11.,12.,{"ending":1}],"notte":[Vector2(-77.,25.),Vector2(-82,6),22.5,12.,{"ending":3}],
		"nozze":[Vector2(-90.,14.),Vector2(-78,0),14.,9.,{"flags":["nozze_fatte"]}],"telaio":[Vector2(-72.,5.),Vector2(-64,12),14.,8.,{}],
		"banco":[Vector2(-34.,-80.),Vector2(-50,-98),16.,12.,{}],"giardino":[Vector2(-38.,-84.),Vector2(-47,-93),11.,10.,{"camp":3}],"basilio":[Vector2(-42.,-86.),Vector2(-47,-93),14.,8.,{"fight":true}],
		"minuti":[Vector2(-40.,2.),Vector2(-30,2),10.,9.,{"event":"minuti"}],"ferma":[Vector2(-77.,25.),Vector2(-82,6),9.,12.,{"event":"ferma"}],"arazzo":[Vector2(-58.,3.),Vector2(-66,1),10.,8.,{"flags":["tela_cielo"]}]},
	"arcipelago":{
		"mattina":[Vector2(-108.,66.),Vector2(-84,60),9.,11.,{}],"notte":[Vector2(-72.,62.),Vector2(-86,58),22.,10.,{}],"pini":[Vector2(24.,26.),Vector2(36,2),16.,13.,{}],"schiena":[Vector2(-92.,-36.),Vector2(-122,-66),10.,14.,{}],
		"testa":[Vector2(-146.,-72.),Vector2(-164,-80),17.5,10.,{}],"facce":[Vector2(-30.,-92.),Vector2(-18,-112),12.,12.,{}],"faro":[Vector2(100.,-48.),Vector2(112,-66),19.,13.,{}],"vero":[Vector2(140.,82.),Vector2(159,98),18.,13.,{}],"arrivo":[Vector2(-162.,110.),Vector2(-130,100),8.,12.,{}],"lingua":[Vector2(-50.,36.),Vector2(-20,28),12.,12.,{}]},
	"largo":{
		"polena":[Vector2(-97.,69.4),Vector2(-101.4,76),11.,6.,{"flags":["polena_sorella"]}],"vela":[Vector2(-64.,52.),Vector2(-72,56),11.,8.,{"flags":["rotta_vela","rotta_passi"]}],
		"mattina":[Vector2(-114.,84.),Vector2(-92,66),9.,11.,{}],"notte":[Vector2(-80.,64.),Vector2(-94,68),22.,10.,{}],"navi":[Vector2(-8.,56.),Vector2(20,92),16.,13.,{}],"balena":[Vector2(80.,51.),Vector2(104,56),10.,10.,{}],
		"corallo":[Vector2(-106.,-26.),Vector2(-118,-62),17.5,11.,{}],"fossa":[Vector2(-12.,-112.),Vector2(60,-126),12.,14.,{}],"asta":[Vector2(70.,-26.),Vector2(86,-42),16.,12.,{}],"onda":[Vector2(-20.,50.),Vector2(10,48),10.,9.,{"event":"onda"}],"arrivo":[Vector2(-160.,112.),Vector2(-172,116),8.,12.,{}]},
	"palude":{
		"ospite":[Vector2(-83.,68.),Vector2(-79,62),20.,7.,{"flags":["ospite_nome","ospite_tavola","lidia_busta"]}],"ignazio":[Vector2(145.,-5.),Vector2(150,-10),20.,8.,{"flags":["festa_fatta"]}],
		"mattina":[Vector2(-101.,79.),Vector2(-86,70),9.,11.,{}],"notte":[Vector2(-98.,64.),Vector2(-84,74),22.,10.,{}],"tavolo":[Vector2(-91.,87.),Vector2(-81,78),13.,8.,{"flags":["ventiquattro"]}],
		"distilleria":[Vector2(56.,-14.),Vector2(67,-34),16.,12.,{}],"pozzo":[Vector2(57.,-17.),Vector2(65,-28),11.,10.,{"camp":3}],"perla":[Vector2(60.,-20.),Vector2(64,-28),14.,8.,{"fight":true}],
		"lume":[Vector2(-61.,57.),Vector2(-48,57),22.,8.,{"event":"lume"}],"albero":[Vector2(-36.,86.),Vector2(-29,80),21.,9.,{"flags":["fulmine_albero"]}],"nebbia":[Vector2(-98.,60.),Vector2(-86,72),8.,10.,{"event":"oblio"}]},
	"monte":{
		"mattina":[Vector2(-349.,-4.),Vector2(-347,-16),9.2,9.,{}],"notte":[Vector2(-350.,-8.),Vector2(-343,-15),21.,8.,{}],
		"ricostruito":[Vector2(-357.,-13.),Vector2(-345,-11),11.,10.,{"camp":3,"flags":["faro"]}],
		"voliera":[Vector2(-407.,74.),Vector2(-428,82),17.,10.,{}],"aperta":[Vector2(-443.,88.),Vector2(-426,82),10.,9.,{"camp":3}],
		"ugo":[Vector2(-433.,86.),Vector2(-427,80),14.,8.,{"fight":true}],"bufera":[Vector2(-498.,-24.),Vector2(-480,-28),13.,9.,{"event":"bufera"}],
		"vetta":[Vector2(-463.,41.),Vector2(-470,32),18.4,9.,{"camp":2}],"carro":[Vector2(-506.,-24.),Vector2(-498,-24),9.,8.,{"event":"carro"}]},
	"sale":{
		"mattina":[Vector2(-232.,173.),Vector2(-233,166),9.2,9.,{}],"notte":[Vector2(-229.,172.4),Vector2(-233,166),21.,8.,{}],
		"ricostruito":[Vector2(-228.,172.),Vector2(-232,163),11.,10.,{"camp":3,"flags":["gino_voci"]}],
		"macine":[Vector2(-134.,164.6),Vector2(-117,167),17.,10.,{}],"sveglia":[Vector2(-113.,173.4),Vector2(-119,168),10.,9.,{"camp":3}],
		"bianca":[Vector2(-117.,174.),Vector2(-117,166),14.,8.,{"fight":true}],"vento":[Vector2(-236.,170.),Vector2(-229,177),13.,9.,{"event":"vento"}],
		"mare":[Vector2(-196.4,164.6),Vector2(-196,154),18.4,9.,{"flags":["mare_chiamato"]}],"carro":[Vector2(-186.,162.),Vector2(-180,158),9.,8.,{"event":"carro"}]},
}
var g

func _ready():
	g = preload("res://world.tscn").instantiate()
	g.file = "user://contrade-foto.cfg"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.file))
	add_child(g)
	g.set_physics_process(false)
	for node in g.get_children():
		if node is CanvasLayer and node!=g.hud and node.get_script()==preload("res://overture.gd"):
			node.queue_free()
	var args := OS.get_cmdline_user_args()
	g.path.choose("guerriero")
	g.land.road.rehearse(g,args[1]+"viva")
	g.duel.welcomed = true
	g.refresh()
	g.file = ""
	for one in args.slice(2) if args.size()>2 else SHOTS[args[1]].keys():
		await shoot(args[1],one,args[0])
	get_tree().quit()

func shoot(land: String,id: String,folder: String):
	var spec: Array = SHOTS[land][id]
	var more: Dictionary = spec[4]
	var v = g.vite.called(land)
	g.close()
	g.land.road.clear(g)
	v.next_event = 999.
	v.clock.rests.clear()
	g.viva.clock.hour = spec[2]-.2
	g.viva.clock.days = 1
	v.camp = more.get("camp",0)
	v.flags = more.get("flags",[]).duplicate()
	v.event = ""
	v.known = true
	g.viva.fog = v.EVENTS[more.event].get("mist",0.) if more.has("event") else 0.
	v.age(g.viva.clock,0.)
	g.hero.position = v.at(spec[0])
	if more.has("sea"):
		g.sea.ending = more.sea
		g.sea.refresh(g)
	if more.has("ending"):
		v.realm(g).ending = more.ending
		v.realm(g).step = v.realm(g).DONE
	if more.has("event"):
		v.event = more.event
		v.event_left = 99.
		var e: Dictionary = v.EVENTS[more.event]
		if e.has("prop"):
			v.scene.props[e.prop].position = v.at(e.at[0]) if e.at else v.at(spec[1])+Vector3.UP*1.1
	g.viva.lent = 0.
	g.viva.light(g,0.)
	g.refresh()
	for who in v.folk.PEOPLE:
		v.folk.state[who].erase("seen")
		v.folk.state[who].place = ""
	g.zoom = spec[3]
	var way: Vector2 = spec[1]-spec[0]
	g.yaw = atan2(-way.x,-way.y)
	g.travel_yaw = g.yaw
	g.facing = Vector3(way.x,0,way.y).normalized()
	g.hero.rotation.y = g.yaw
	RenderingServer.render_loop_enabled = false
	for i in 160:
		g.health = 100
		g._physics_process(.05)
		for foe in g.foes.values():
			foe.alert = false
	print(id," camp ",v.camp," ",g.foes.keys()," event ",v.event)
	if more.has("fight"):
		g.land.road.clear(g)
		var here: Vector2 = Vector2(g.hero.position.x,g.hero.position.z)-v.C
		var row := 0
		for one in v.ROLL.slice(0,4):
			var p: Vector2 = here+way.normalized()*(5.6 if row==0 else 7.)+way.normalized().orthogonal()*[0.,3.,-3.,5.][row]
			var foe = v.summon(g,v.first+one[0],one[1],p,{"name":one[6],"body":one[7]})
			foe.actor.visible = true
			foe.face(g.hero.position,1.)
			if row==2:
				foe.raise()
			for i in 6:
				foe.actor.pose(.05,0.,0.,0.,0.)
			row += 1
		g.battle_bar.selected = g.foes[v.first].actor.get_instance_id()
		g.foes[v.first].weigh(g.hero.position)
		g.hud.show()
	else:
		g.hud.hide()
	RenderingServer.render_loop_enabled = true
	for i in 6:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png"%[folder,id])
	print(id," draws ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)," tri ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
