extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var game = preload("res://world.tscn").instantiate()
	game.file = "user://capture-%d.cfg"%Time.get_ticks_usec()
	root.add_child(game)
	game.set_physics_process(false)
	for i in 3:
		if i>0:
			game.stage = 3
			game.phase = i*2
			game.hero.position = Vector3(1.7,0,39) if i==1 else Vector3(0,0,65.6)
			game.yaw = PI
			game.hero.rotation.y = PI
			game.refresh()
		for j in 35:
			game._physics_process(1.0/60)
		for j in 4:
			await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("/tmp/person%d.png"%i)
	quit()
