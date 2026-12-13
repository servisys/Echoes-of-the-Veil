extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var game = preload("res://world.tscn").instantiate()
	game.file = "user://capture-%d.cfg"%Time.get_ticks_usec()
	root.add_child(game)
	game.set_physics_process(false)
	game.phase = 4
	game.stage = 3
	game.village.started = true
	game.village.found = 7
	game.village.choice = 1
	game.yaw = PI
	game.hero.rotation.y = PI
	for i in 2:
		game.hero.position = Vector3(0,0,123+42*i)
		game.salt.found = 3*i
		game.refresh()
		game.salt.tick(game,.45,game.hero.position)
		game.view()
		for j in 4:
			await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("/tmp/pass%d.png"%i)
		game.hud.hide()
	quit()
