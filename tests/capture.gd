extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var game = preload("res://world.tscn").instantiate()
	game.file = "user://capture-%s.cfg"%Time.get_ticks_usec()
	root.add_child(game)
	game.set_physics_process(false)
	for z in [10,0,-12,-6]:
		game.hero.position.z = z
		if z==-6:
			game.hero.position.x = -3.2
			game.yaw = -.19
			game.hero.rotation.y = -.19
		game.view()
		for i in 3:
			await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("/tmp/game%d.png"%z)
		game.hud.hide()
	quit()
