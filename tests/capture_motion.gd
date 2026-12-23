extends SceneTree

# Run with --resolution 640x480 --script res://tests/capture_motion.gd -- before
func _initialize():
	run.call_deferred()

func run():
	var prefix := "before" if "before" in OS.get_cmdline_user_args() else "after"
	var g = preload("res://world.tscn").instantiate()
	g.file = "user://motion-capture-%s.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	g.hud.hide()
	var mira = g.land.mira
	for shot in ["stride","greet"]:
		g.hero.visible = shot=="stride"
		mira.visible = shot=="greet"
		mira.rotation.y = PI
		g.hero.rotation.y = -1.32
		g.hero.position = Vector3(-.6,0,-6)
		for i in 96:
			var t := i/24.
			var pace := smoothstep(1.7,2.1,t)*(1.-smoothstep(3.,3.45,t))
			var travel := 5.4*lerpf(1.,g.Motion.RUN,pace)/24. if t>.5 and t<3.45 else 0.
			if shot=="stride":
				g.hero.pose(1./24.,travel,0.,0.,0.,0.,0.,pace)
				g.camera.position = g.hero.position+Vector3(.4,1.22,3.04)
				g.camera.look_at(g.hero.position+Vector3.UP*1.03)
			else:
				preload("res://resident.gd").greet(mira,t,lerpf(6.,1.8,smoothstep(.15,1.2,t)))
				g.camera.position = mira.position+Vector3(.32,1.62,1.83)
				g.camera.look_at(mira.position+Vector3.UP*1.28)
			await RenderingServer.frame_post_draw
			var frame := root.get_texture().get_image()
			assert(frame.save_jpg("res://build/%s-%s-%03d.jpg"%[prefix,shot,i],.89)==OK)
	g.free()
	quit()
