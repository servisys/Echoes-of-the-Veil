extends SceneTree

# Pictures of the strigi, the copies of wax and the champions, and of the two
# pages where the twelve levels are read.
# godot --script res://tests/capture_champions.gd -- FOLDER [scene...]
const Foe = preload("res://branco.gd")
const Ranks = preload("res://ranks.gd")
const STEP := 1./30.
var g
var folder := ""

# No picture is drawn while the fight is played: it needs --fixed-fps 60.
func _initialize():
	run.call_deferred()

func shot(name_: String):
	RenderingServer.render_loop_enabled = true
	for i in 5:
		await process_frame
	root.get_texture().get_image().save_jpg(folder+"/"+name_+".jpg",.92)
	RenderingServer.render_loop_enabled = false

func wanted(name_: String) -> bool:
	var list := OS.get_cmdline_user_args().slice(1)
	return list.is_empty() or name_ in list

func stage(at: Vector2,yaw: float,list: Array,far:=6.):
	for key in g.foes.keys():
		g.land.road.remove(g,key)
	g.battle_bar.clear()
	g.hero.position = g.land.terra.on(at.x,at.y)
	g.yaw = yaw
	g.facing = Vector3.FORWARD.rotated(Vector3.UP,yaw)
	g.hero.rotation.y = yaw
	var made := []
	for i in list.size():
		var side := Vector3.RIGHT.rotated(Vector3.UP,yaw)*(i*2.6-1.3*(list.size()-1))
		var foe = g.lands.add(g,7990+i,list[i],g.hero.position+g.facing*(far+.6*(i%2))+side)
		foe.alert = true
		made.append(foe)
	g.battle_bar.selected = made[0].actor.get_instance_id()
	return made

func pass_time(seconds: float,until:=Callable()):
	for i in ceili(seconds/STEP):
		g.health = 100
		g._physics_process(STEP)
		if until.is_valid() and until.call():
			return

func run():
	folder = OS.get_cmdline_user_args()[0]
	seed(5)
	g = preload("res://world.tscn").instantiate()
	g.file = "user://champions-look.cfg"
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame
	g.duel.begin(g,null)
	g.land.road.rehearse(g,"campioni")
	g.file = ""
	g.duel.lessons = 4
	g.duel.welcomed = true
	g.path.choose("guerriero")
	g.path.follow("condottiero")
	g.skin.touch = true
	g.skin.arrange()
	g.refresh()
	g.close()
	for c in g.lands.CAMPS.size()+g.lands.LAIRS.size():
		for i in 10:
			g.lands.rests[g.lands.base(c)+i] = 9999.
	if "telefono" in OS.get_cmdline_user_args():
		preload("res://glass.gd").trial = PackedFloat64Array([62.,62.,21.,440.])
	g.zoom = 7.4
	if wanted("strigi"):
		var list = stage(Vector2(132,-102),0.,[Foe.STRIGE,Foe.STRIGE,Foe.STRIGE],5.)
		pass_time(1.2)
		await shot("strigi")
		pass_time(9.,func(): return list.any(func(f): return f.wind>0. and f.wind<.5))
		await shot("picchiata")
		g.hero.position += Vector3(4,0,0)
		pass_time(5.,func(): return list.any(func(f): return f.root>1. and f.root<2.6))
		await shot("a-terra")
	if wanted("madre"):
		var list = stage(Vector2(-390,-12),1.2,[Foe.MOTHER,Foe.STRIGE,Foe.STRIGE],6.)
		Ranks.crown(g,list[0],g.lands.NAMED[4][1],g.lands.NAMED[4][0],1.35)
		pass_time(1.6)
		await shot("nonna-civetta")
	if wanted("cera"):
		var list = stage(Vector2(60,-118),0.,[Foe.WAX,Foe.WAX,Foe.WAX],4.2)
		pass_time(.7)
		await shot("copie-di-cera")
		g.remaining[7990] = list[0].vital/2-1
		pass_time(.5)
		await shot("si-divide")
	if wanted("calco"):
		var list = stage(Vector2(216,-120),0.,[Foe.MOULD,Foe.WAX,Foe.WAX],4.2)
		Ranks.crown(g,list[0],g.lands.NAMED[2][1],g.lands.NAMED[2][0],1.35)
		pass_time(.8)
		await shot("il-calco")
	if wanted("campione"):
		var list = stage(Vector2(60,-118),0.,[Foe.FALLEN,Foe.FALLEN,Foe.FALLEN],4.2)
		Ranks.crown(g,list[0],[Ranks.ARMOUR,Ranks.FURY])
		pass_time(.8)
		list[0].cracks = 3
		list[0].fading = 9.
		g.remaining[7990] = list[0].vital*2/5
		pass_time(.2)
		await shot("campione")
	for key in g.foes.keys():
		g.land.road.remove(g,key)
	g.battle_bar.clear()
	pass_time(4.)
	for i in 7:
		g.path.learn([0,0,0,0,2,2,1][i],[0,1,2,3,0,1,0][i])
	if wanted("talenti"):
		g.CharacterSheet.open(g,3)
		await shot("talenti")
		g.close()
	if wanted("classe"):
		g.CharacterSheet.Calls.leaf[10] = 2
		g.CharacterSheet.open(g,10)
		await shot("classe")
		g.close()
	if wanted("diario"):
		g.CharacterSheet.open(g,6)
		await shot("diario")
	quit()
