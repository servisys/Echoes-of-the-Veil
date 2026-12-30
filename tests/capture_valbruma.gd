extends Node

# Pictures of living Valbruma: godot res://tests/capture_valbruma.tscn -- FOLDER [name...]
const Foe = preload("res://valbruma_foe.gd")
const T = preload("res://valbruma_terra.gd")
# hero, where the camera looks, hour, distance
const SHOTS := {
	"mattina":[Vector2(9,99),Vector2(20,95),7.4,9.],"mercato":[Vector2(14,95),Vector2(20,92),11.,7.],"fucina":[Vector2(17,89),Vector2(24,87),15.,7.],
	"tramonto":[Vector2(12,100),Vector2(26,101),19.2,8.],"notte":[Vector2(8,98),Vector2(24,99),22.5,8.],"tiglio":[Vector2(-10,102),Vector2(-20,105),10.,8.],
	"quercia":[Vector2(-31,98),T.OAK,9.,9.],"lucciole":[Vector2(-48,101),Vector2(-60,104),23.,9.],"rovina":[Vector2(-86,102),T.RUIN,21.,9.],
	"rossa":[Vector2(-116,103),T.RED,16.,9.],"altura":[Vector2(96,103),T.CAMP,12.,6.],"dogana":[Vector2(118,97),T.CAMP,17.5,9.],
	"vidone":[Vector2(134,100),Vector2(136,94.5),13.,8.],"ricostruita":[Vector2(120,97),T.CAMP,10.,9.],"pagina":[Vector2(14,95),Vector2(20,92),11.,7.],
	"nebbia":[Vector2(-8,86),Vector2(-30,85),4.,9.],"varco":[Vector2(147,110),T.BREACH,9.,8.]}
var g

func _ready():
	g = preload("res://world.tscn").instantiate()
	g.file = "user://valbruma-foto.cfg"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.file))
	add_child(g)
	g.set_physics_process(false)
	for node in g.get_children():
		if node is CanvasLayer and node!=g.hud and node.get_script()==preload("res://overture.gd"):
			node.queue_free()
	g.path.choose("guerriero")
	g.land.road.rehearse(g,"valbruma")
	g.duel.welcomed = true
	g.file = ""
	var args := OS.get_cmdline_user_args()
	for one in args.slice(1) if args.size()>1 else SHOTS.keys():
		await shoot(one,args[0])
	get_tree().quit()

func shoot(id: String,folder: String):
	var spec: Array = SHOTS[id]
	var v = g.viva
	g.close()
	g.land.road.clear(g)
	v.next_event = 999.
	v.clock.rests.clear()
	v.clock.hour = spec[2]-.2
	v.camp = v.REBUILT if id=="ricostruita" else v.HELD
	v.event = "nebbia" if id=="nebbia" else ""
	v.event_left = 99.
	v.fog = 1. if id=="nebbia" else 0.
	v.lent = 0.
	v.light(g,0.)
	g.refresh()
	g.hero.position = v.scene.at(spec[0])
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
	for i in 200:
		g.health = 100
		g._physics_process(.05)
		if g.foes.size() and id!="vidone":
			for foe in g.foes.values():
				foe.alert = false
	if id=="vidone":
		g.land.road.clear(g)
		for spec2 in [[10000,Foe.OFFICER,Vector2(136,94.5)],[10001,Foe.BLADE,Vector2(133.6,93)],[10003,Foe.SINGER,Vector2(138.6,94)],[10012,Foe.HEAD,Vector2(131.6,94.5)]]:
			var foe = v.summon(g,spec2[0],spec2[1],spec2[2])
			foe.actor.visible = true
			foe.face(g.hero.position,1.)
			if spec2[1]==Foe.BLADE:
				foe.raise()
			for i in 6:
				foe.actor.pose(.05,0.,0.,0.,0.)
		g.battle_bar.selected = g.foes[10000].actor.get_instance_id()
		g.foes[10000].page = 0
		g.foes[10000].weigh(g.hero.position)
	if id in ["vidone","pagina"]:
		g.hud.show()
	else:
		g.hud.hide()
	if id=="pagina":
		v.folk.talk(g,"sabina")
	RenderingServer.render_loop_enabled = true
	for i in 8:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png"%[folder,id])
	print(id," draws ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)," tri ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
