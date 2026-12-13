extends SceneTree

func _initialize():
	run.call_deferred()

func start(filename):
	var game = preload("res://world.tscn").instantiate()
	game.file = filename
	root.add_child(game)
	game.set_physics_process(false)
	return game

func walk(game, point, radius:=0.3):
	for i in 1200:
		if game.hero.position.distance_to(point)<radius:
			game.stick = Vector2.ZERO
			return
		var dir = game.hero.position.direction_to(point)
		game.stick = Vector2(dir.x,dir.z)
		game._physics_process(1.0/60)
	assert(false,"Stuck at %s going to %s"%[game.hero.position,point])

func run():
	for ending in [1,2]:
		var filename := "user://hamlet-%d-%d.cfg"%[ending,Time.get_ticks_usec()]
		var game = start(filename)
		game.stage = ending+2
		game.fate = ending
		game.phase = 3
		game.hero.position = game.land.PORT
		walk(game,game.village.GATE)
		game.action(KEY_E)
		assert(not game.village.started)
		walk(game,game.land.PORT)
		walk(game,game.land.MIRA)
		game.action(KEY_E)
		assert(game.phase==4)
		walk(game,game.land.START)
		walk(game,game.land.PORT)
		walk(game,game.village.GATE)
		game.action(KEY_E)
		assert(game.village.started)
		walk(game,Vector3(0,0,79))
		game.village.tide = 0.1
		game.village.tick(game,0.2)
		assert(game.health==76)
		game.evade()
		game.village.tide = 0.1
		game.village.tick(game,0.2)
		assert(game.health==76)
		game.rush = 0
		game.guard = 0
		for i in 3:
			var site = game.village.SITES[i]
			walk(game,Vector3(0,0,site.z))
			walk(game,site)
			game.action(KEY_K)
			assert(game.village.found & (1<<i))
			var hp = game.health
			for j in 540:
				game._physics_process(1.0/60)
			assert(game.health==hp)
			game.save()
			if i==1:
				game.free()
				game = start(filename)
				assert(game.village.found==3 and game.village.started)
			walk(game,Vector3(0,0,site.z))
		walk(game,game.village.WELL,2.4)
		game.action(KEY_F if ending==2 else KEY_E)
		game.action(KEY_E)
		assert(game.path.renown==9)
		game.free()
		game = start(filename)
		assert(game.village.choice==ending and game.village.people[0].visible==(ending==1))
		game.menu(false)
		game.close()
		game.health = 50
		game.action(KEY_K)
		assert(game.health==(75 if ending==1 else 60))
		game.free()
		DirAccess.remove_absolute(filename)
		await process_frame
	await create_timer(1.1).timeout
	print("PASS hamlet")
	quit()
