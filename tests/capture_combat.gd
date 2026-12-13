extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var game = preload("res://world.tscn").instantiate()
	game.file = "user://capture-%d.cfg"%Time.get_ticks_usec()
	root.add_child(game)
	game.set_physics_process(false)
	game.interact()
	game.message_time = 0
	game.combat_zoom = 9.2
	for z in [-5,-16,-30]:
		game.hero.position.z = z+(1.6 if z==-5 else 4)
		var foe = game.foes[z]
		foe.ring_next = true
		foe.prepare(game.hero.position)
		foe.tick(game,foe.duration*.64)
		game.view()
		for i in 4:
			await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("/tmp/guardian%d.png"%z)
		foe.tick(game,1)
	DirAccess.remove_absolute(game.file)
	quit()
