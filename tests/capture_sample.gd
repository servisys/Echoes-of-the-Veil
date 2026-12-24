extends SceneTree

# Native screenshots of the sample stretch: village, road and first guardian.
# godot --script res://tests/capture_sample.gd -- /tmp/out village guard slash
var g

func _initialize():
	run.call_deferred()

func shoot(path: String):
	for i in 3:
		await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)

func settle(frames: int,travel:=0.,pace:=0.):
	for i in frames:
		g.hero.pose(1./60,travel,g.strike,g.echo,g.rush,g.jump,g.roll,pace)

func run():
	var args := OS.get_cmdline_user_args()
	var out := args[0]
	g = preload("res://world.tscn").instantiate()
	g.file = "user://capture-%s.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	await process_frame
	g.set_physics_process(false)
	for shot in args.slice(1):
		match shot:
			"village":
				settle(40)
			"mira":
				g.hero.position = g.land.MIRA+Vector3(-1.2,0,1.9)
				g.zoom = 3.4
				g.yaw = -.9
				settle(40)
			"run":
				g.hero.position = Vector3(0,0,1)
				settle(47,.09)
			"guard","slash","wind":
				if g.stage==0:
					g.stage = 1
					g.remaining = g.wave()
					g.spawn()
				g.hero.position = Vector3(.7,0,-2.9)
				g.hero.rotation.y = .35
				g.yaw = .75
				for i in 30:
					g.foes[-5].actor.threatened = true
					g.foes[-5].actor.look.casting = .7 if shot=="wind" else -1.
					g.foes[-5].actor.pose(.016,0.,0.,0.,0.)
				g.hero.threatened = true
				if shot=="slash":
					settle(20)
					g.attack(false)
					for i in 8:
						g.strike -= 1./60
						settle(1)
				else:
					settle(40)
		g.view()
		await shoot("%s/%s.png"%[out,shot])
	quit()
