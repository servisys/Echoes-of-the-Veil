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
	game.salt.found = 3
	game.salt.complete = true
	game.refresh()
	game.hero.position = Vector3(0,0,108.7)
	game.action(KEY_F)
	game.message_time = 0
	game.hero.position = Vector3(-3.6,0,104.5)
	game.yaw = .72
	game.hero.rotation.y = .72
	game.zoom = 7.6
	game.chorus.advance(3)
	game.view()
	for i in 4:
		await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/tmp/chorus.png")
	quit()
