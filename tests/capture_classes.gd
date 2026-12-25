extends SceneTree

# Screenshots of the classes: godot --script res://tests/capture_classes.gd -- /tmp/out look emomante … or
# "fight emomante/martire/2" for the third of a second after an art (slot 0 1 3 4).
const Vocations = preload("res://vocations.gd")
var g

func _initialize():
	run.call_deferred()

func shoot(path: String):
	for i in 3:
		await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(path,.86)

func be(id: String,spec:=""):
	g.path.renown = 38
	g.path.choose(id)
	g.path.follow(spec if spec else Vocations.page(id).specs.keys()[0])
	g.path.risen = g.path.Evolutions.ALL.keys()
	g.refresh()
	g.hero.look.outfit(g)
	g.view()

func run():
	var args := OS.get_cmdline_user_args()
	g = preload("res://world.tscn").instantiate()
	g.file = "user://capture-%s.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	await process_frame
	g.set_physics_process(false)
	g.satchel.weapon = 1
	if args[1]=="look":
		g.hud.hide()
		for id in args.slice(2):
			g.hero.position = Vector3(0,0,8)
			g.hero.rotation.y = 0.
			be(id)
			for i in 30:
				g.hero.pose(1./60,0.,0.,0.,0.,0.,0.,0.)
			for side in ["a","b"]:
				var way := Vector3(.55,0,1.) if side=="b" else Vector3(.5,0,-1.)
				g.camera.position = g.hero.position+way.normalized()*3.3+Vector3.UP*1.5
				g.camera.look_at(g.hero.position+Vector3.UP*1.05)
				await shoot("%s/%s-%s.jpg"%[args[0],id,side])
	else:
		g.interact()
		for key in g.foes.keys():
			if key not in [-5,-16]:
				g.foes[key].actor.queue_free()
				g.foes.erase(key)
		for shot in args.slice(2):
			var p: PackedStringArray = shot.split("/")
			be(p[0],p[1])
			g.cancel_motion()
			g.craft.c.clear(true)
			g.path.rise = p[3] if p.size()>3 else ""
			g.craft.sync(g)
			g.craft.c.pool = g.craft.c.cap
			g.hero.position = Vector3(0,0,-6)
			g.yaw = 0.
			g.facing = Vector3.FORWARD
			for key in g.foes:
				g.foes[key].root = 60.
				g.remaining[key] = 4000
				g.foes[key].actor.position = Vector3(.5,0,-9.6) if key==-5 else Vector3(-2.2,0,-10)
			for slot in [0,1,int(p[2])]:
				g.arts.use(g,slot)
				for i in 20 if slot!=int(p[2]) else 8:
					g._physics_process(1./30)
				await process_frame
			await shoot("%s/%s-%s.jpg"%[args[0],p[0],p[1]])
	quit()
