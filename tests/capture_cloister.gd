extends SceneTree
func _initialize():
	run.call_deferred()

func run():
	var game = preload("res://world.tscn").instantiate()
	game.file = "user://capture-%d.cfg"%Time.get_ticks_usec()
	root.add_child(game)
	game.set_physics_process(false)
	game.stage = 3
	game.spirit = true
	game.discovered = true
	game.path.owned[1] = true
	game.hero.position = game.land.CHESTS[0]
	game.interact()
	game.zoom = 6.5
	for i in 3:
		if i==1:
			game.action(KEY_N)
			game.hero.rotation.y = game.yaw
			game.hud.hide()
		if i==2:
			game.hero.position = game.cloister.CENTER+Vector3.BACK*4
			game.zoom = 9.
			game.yaw = .25
		game.cloister.tick(.8)
		game.view()
		for j in 3:
			await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("/tmp/lake%d.png"%i)
	DirAccess.remove_absolute(game.file)
	quit()
