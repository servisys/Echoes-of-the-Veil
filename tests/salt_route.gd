extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var filename := "user://crossing-%d.cfg"%Time.get_ticks_usec()
	var game = preload("res://world.tscn").instantiate()
	game.file = filename
	root.add_child(game)
	game.set_physics_process(false)
	game.phase = 4
	game.stage = 3
	game.village.started = true
	game.village.found = 7
	game.hero.position = Vector3(0,0,108.7)
	game.action(KEY_E)
	for step in 3000:
		game.action(KEY_N)
		game.stick = Vector2.UP
		if game.near(game.salt.ALTAR,2.7):
			game.action(KEY_E)
			break
		for i in 2:
			if not (game.salt.found & (1<<i)) and game.near(game.salt.STONES[i],2.7):
				game.stick = Vector2.ZERO
				game.action(KEY_K)
		game._physics_process(1.0/60)
		if step%180==0:
			await process_frame
	assert(game.salt.complete,"Stuck at %s heading for %s"%[game.hero.position,game.next_point()])
	assert(game.path.renown==8)
	game.action(KEY_F)
	assert(game.ride.mode==game.ride.CART)
	game.ride.finish(game)
	assert(game.ride.stop(game)==0)
	game.free()
	DirAccess.remove_absolute(filename)
	await create_timer(1.2).timeout
	print("PASS salt_route")
	quit()
