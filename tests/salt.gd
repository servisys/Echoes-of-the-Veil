extends SceneTree

func _initialize():
	run.call_deferred()

func start(filename):
	var game = preload("res://world.tscn").instantiate()
	game.file = filename
	root.add_child(game)
	game.set_physics_process(false)
	return game

func run():
	for ending in [1,2]:
		var filename := "user://salt-%d-%d.cfg"%[ending,Time.get_ticks_usec()]
		var game = start(filename)
		assert(game.land.walkable(Vector3(0,0,117),Vector3(0,0,124)).z==118)
		game.phase = 4
		game.stage = 3
		game.village.started = true
		game.village.found = 7
		game.village.choice = ending
		game.hero.position = Vector3(3,0,115)
		game.save()
		game.free()
		var old := ConfigFile.new()
		assert(old.load(filename)==OK)
		old.erase_section("salt")
		old.save(filename)
		game = start(filename)
		assert(game.land.south_limit==181 and not game.salt.lock.visible)
		game.hero.position = Vector3(0,0,108.7)
		for step in 180:
			var dir = game.hero.position.direction_to(game.next_point())
			game.stick = Vector2(dir.x,dir.z)
			game._physics_process(1.0/60)
		assert(game.hero.position.z>118)
		game.hero.position = Vector3(11,0,129.99)
		game.stick = Vector2.DOWN
		game._physics_process(.02)
		assert(game.hero.position.z<129)
		game.facing = Vector3.BACK
		game.evade()
		for j in 17:
			game._physics_process(1.0/60)
		assert(game.hero.position.z>130)
		game.stick = Vector2.ZERO
		for i in 2:
			if i==1:
				game.hero.position = Vector3(0,0,149.98)
				game.salt.clock = 0
				game.stick = Vector2.DOWN
				game._physics_process(.02)
				assert(game.hero.position.z>150)
			game.hero.position = game.salt.STONES[i]
			game.action(KEY_K)
			game.free()
			game = start(filename)
			assert(game.salt.found==[1,3][i])
			assert(not game.salt.curtains[i].visible and game.salt.wisps[i].visible)
		game.hero.position = game.salt.ALTAR
		game.action(KEY_E)
		game.action(KEY_E)
		assert(game.salt.complete and game.path.renown==3)
		# Ivo's cart covers the way back, and carries on after a reload.
		game.action(KEY_F)
		assert(game.ride.mode==game.ride.CART and game.near(game.salt.ALTAR,12))
		game.ride.finish(game)
		assert(game.ride.stop(game)==0)
		game.hero.position = game.land.MIRA+Vector3(1,0,0)
		game.save()
		game.free()
		game = start(filename)
		assert(game.salt.complete)
		game.action(KEY_F)
		assert(game.ride.mode==game.ride.CART)
		game.ride.finish(game)
		assert(game.ride.stop(game)==4)
		game.menu(false)
		game.free()
		DirAccess.remove_absolute(filename)
	await create_timer(1.2).timeout
	print("PASS salt")
	quit()
