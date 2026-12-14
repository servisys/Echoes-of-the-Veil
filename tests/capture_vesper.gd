extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var game = preload("res://world.tscn").instantiate()
	game.file = "user://vesper-%s.cfg"%Time.get_ticks_usec()
	root.add_child(game)
	game.set_physics_process(false)
	game.stage = 4
	game.phase = 4
	game.archive.choice = 1
	game.hero.position = Vector3(0,0,-18)
	game.call_vesper()
	game.message_time = 0
	game.combat_zoom = 9.2
	var foe = game.foes[-23]
	game.remaining[-23] = 149
	for i in 4:
		foe.vesper.enraged = true
		foe.prepare(game.hero.position)
		foe.tick(game,.61)
		game.view()
		for j in 3:
			await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("/tmp/vesper%d.png"%i)
		game.hud.hide()
	DirAccess.remove_absolute(game.file)
	quit()
