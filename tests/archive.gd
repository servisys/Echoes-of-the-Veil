extends SceneTree

func _initialize():
	run.call_deferred()

func start(file):
	var game = preload("res://world.tscn").instantiate()
	game.file = file
	root.add_child(game)
	game.set_physics_process(false)
	return game

func run():
	for ending in [1,2]:
		var file := "user://archive-%d.cfg"%Time.get_ticks_usec()
		var game = start(file)
		for i in 6:
			assert(game.hero.outfit==i)
			game.change("job",6)
			game.close()
		game.stage = 4
		game.phase = 4
		game.village.started = true
		game.village.found = 7
		game.village.choice = ending
		game.salt.found = 3
		game.salt.complete = true
		game.path.hybrid = true
		game.path.renown = 48
		game.hero.position = Vector3(0,0,-29)
		game.save()
		game.free()
		var legacy := ConfigFile.new()
		assert(legacy.load(file)==OK)
		legacy.erase_section("archive")
		legacy.save(file)
		game = start(file)
		assert(game.path.hybrid and game.path.renown==48)
		assert(game.buttons[KEY_E].text.contains("Entra"))
		game.action(KEY_E)
		assert(game.archive.inside(game))
		for i in 4:
			for step in 300:
				if game.near(game.next_point(),2.4):
					break
				game.action(KEY_N)
				game.stick = Vector2.UP
				game._physics_process(1./60)
			game.stick = Vector2.ZERO
			assert(game.near(game.archive.target(),2.4))
			if i==0:
				game.action(KEY_F)
				assert(game.archive.notes==0)
			game.action(KEY_F if i==1 or (i>=2 and ending==2) else KEY_E)
			if i==0:
				game.action(KEY_B)
				game.panel.find_child("LeaveArchive",true,false).pressed.emit()
				assert(not game.archive.inside(game))
				game.action(KEY_E)
			if i==1:
				game.free()
				game = start(file)
				assert(game.archive.notes==2 and game.archive.inside(game))
		assert(game.archive.choice==ending and game.path.renown==52)
		assert(not game.archive.inside(game))
		game.free()
		game = start(file)
		assert(game.archive.choice==ending and game.path.renown==52)
		game.action(KEY_E)
		assert(not game.archive.inside(game) and game.remaining.size()==3)
		game.free()
		DirAccess.remove_absolute(file)
		await process_frame
	await create_timer(1.2).timeout
	print("PASS archive")
	quit()
