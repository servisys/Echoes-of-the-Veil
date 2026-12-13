extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var game = preload("res://world.tscn").instantiate()
	game.file = "user://ridge-frame-%s.cfg"%Time.get_ticks_usec()
	root.add_child(game)
	game.set_physics_process(false)
	game.yaw = -PI/2
	game.zoom = 6.4
	for x in [17,32,46,49]:
		if x==49:
			game.yaw = PI/2
			game.zoom = 8.6
		game.hero.position = game.land.Ridge.ground(x,50)
		game.land.ridge.found = 3 if x>=46 else 0
		game.land.ridge.tick(.53)
		game.hero.rotation.y = game.yaw
		game.refresh()
		game.view()
		for i in 3:
			await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("/tmp/ridge%d.png"%x)
		game.hud.hide()
	quit()
