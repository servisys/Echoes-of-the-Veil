extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var game = preload("res://world.tscn").instantiate()
	game.file = "user://stride-%d.cfg"%Time.get_ticks_usec()
	root.add_child(game)
	game.set_physics_process(false)
	game.hero.position = Vector3(0,0,-6)
	game.hero.rotation.y = -1.16
	game.hud.hide()
	game.zoom = 4.3
	for frame in 4:
		game.hero.phase = frame*PI/2-.09*2.65
		game.hero.weight = 1
		game.hero.pose(1./60,.09,0,0,0)
		game.view()
		for i in 3:
			await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("/tmp/stride%d.png"%frame)
	quit()
