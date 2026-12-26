extends SceneTree

# Pictures of the raid on a phone, one for each moment.
# xvfb-run godot --rendering-driver opengl3 --fixed-fps 60 --resolution 1408x648 --script res://tests/capture_raid.gd -- FOLDER [class] [moment...]
const Scene = preload("res://raid_scena.gd")
const Glass = preload("res://glass.gd")
var g
var wanted := []

func _initialize():
	run.call_deferred()

func shot(name_: String):
	if wanted and not name_ in wanted:
		return
	RenderingServer.render_loop_enabled = true
	for i in 5:
		await process_frame
	root.get_texture().get_image().save_jpg(OS.get_cmdline_user_args()[0]+"/raid_"+name_+".jpg",.92)
	RenderingServer.render_loop_enabled = false

func play(seconds: float,still:=false):
	var d = g.duel
	for i in int(seconds*30.):
		if not still and d.casting.is_empty() and d.advised and d.gcd<=0.:
			var key: int = d.advised
			if key in [KEY_5,KEY_6,KEY_7]:
				g.battle_bar.activate(4+key-KEY_5)
			else:
				g.action(key)
		g._physics_process(1./30.)
		g.health = maxi(g.health,46)
		if i%10==0:
			await process_frame

func run():
	var args := OS.get_cmdline_user_args()
	# The iPhone 16 Pro Max on the whole screen.
	Glass.trial = PackedFloat64Array([62.,62.,21.,440.])
	var id: String = args[1] if args.size()>1 else "ladro"
	wanted = Array(args.slice(2))
	# Only the frames of the pictures are drawn. Needs --fixed-fps 60, and must
	# go if the game ever uses GPU particles.
	RenderingServer.render_loop_enabled = false
	g = preload("res://world.tscn").instantiate()
	g.file = "user://raid-look.cfg"
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame
	g.land.road.rehearse(g,"raid")
	g.file = ""
	g.duel.begin(g,null)
	g.skin.touch = true
	g.skin.arrange()
	g.zoom = 7.4
	var r = g.raid
	r.trial = false
	g.path.choose(id)
	g.refresh()
	g.close()
	g.hero.position = r.door(g)+Vector3(1.5,0,4.5)
	await play(.7,true)
	await shot("porta")
	# The camp in front of the door, already beaten.
	for key in g.foes.keys():
		g.land.road.remove(g,key)
	r.enter(g)
	await play(.1,true)
	for i in 100:
		await process_frame
	await shot("compagnia")
	g.close()
	await play(1.5,true)
	await shot("ingresso")
	r.start(g)
	g.hero.position = r.boss.actor.position+Vector3(1.2,0,7. if g.duel.far(g) else 3.)
	for key in [KEY_J,KEY_K,KEY_V,KEY_L,KEY_H,KEY_5,KEY_6,KEY_7]:
		g.duel.seen[g.duel.Lore.shown(g,key)] = true
	await play(9.)
	await shot("prima")
	g.remaining[r.boss.key] = int(r.boss.vital*.655)
	await play(6.)
	await shot("scorie")
	g.remaining[r.boss.key] = int(r.boss.vital*.325)
	await play(6.4,true)
	await shot("rintocco")
	g.hero.position = Scene.refuge(maxi(0,r.choice))
	await play(1.2,true)
	await shot("riparo")
	await play(6.,true)
	g.remaining[r.boss.key] = 1
	g.arts.hit(g,r.boss.key,500.)
	await play(2.,true)
	await shot("vittoria")
	await play(9.,true)
	for i in 30:
		await process_frame
	await shot("pagina")
	quit()
