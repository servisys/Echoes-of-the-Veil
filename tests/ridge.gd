extends SceneTree

func _initialize():
	run.call_deferred()

func start(filename):
	var game = preload("res://world.tscn").instantiate()
	game.file = filename
	root.add_child(game)
	game.set_physics_process(false)
	return game

func travel(game,goal):
	for i in 900:
		var old: Vector3 = game.hero.position
		if old.distance_to(goal)<1.9:
			game.stick = Vector2.ZERO
			return
		game.action(KEY_N)
		game.stick = Vector2.UP
		game._physics_process(1./60)
		assert(absf(game.hero.position.y-old.y)<.04)
		assert(is_equal_approx(game.hero.position.y,game.land.Ridge.elevation(game.hero.position.x)))
		if i%150==0:
			await process_frame
	assert(false,"Stopped at %s en route to %s"%[game.hero.position,goal])

func run():
	for ending in [1,2]:
		var filename := "user://ridge-%d.cfg"%Time.get_ticks_usec()
		var game = start(filename)
		var ridge = game.land.ridge
		assert(game.land.walkable(Vector3(13,0,39),Vector3(14,0,39)).x==13)
		assert(game.land.walkable(ridge.ORRERY,Vector3(57,0,63))==Vector3(54,8,60))
		game.hero.position = ridge.ORRERY
		game.hero.position.x -= 2
		game.yaw = PI/2
		game.view()
		assert(not ridge.star.visible)
		game.yaw = -PI/2
		game.view()
		assert(ridge.star.visible)
		game.action(KEY_E)
		assert(ridge.choice==0)
		game.hero.position = game.land.START
		game.CharacterSheet.Calls.leaf[6] = 1
		game.action(KEY_B)
		assert(game.CharacterSheet.Folio.use(game,"TrackRidge"))
		assert(ridge.tracked and not game.panel)
		await travel(game,Vector3(14,ridge.elevation(14),47))
		await travel(game,ridge.LENSES[0])
		game.action(KEY_K)
		assert(ridge.found==1)
		var saved: Vector3 = game.hero.position
		game.free()
		game = start(filename)
		ridge = game.land.ridge
		assert(ridge.found==1 and game.hero.position.is_equal_approx(saved))
		await travel(game,ridge.LENSES[1])
		game.action(KEY_K)
		assert(ridge.found==3)
		await travel(game,ridge.ORRERY)
		game.action(KEY_F if ending==2 else KEY_E)
		game.action(KEY_E)
		assert(ridge.choice==ending and game.path.renown==3)
		game.free()
		game = start(filename)
		ridge = game.land.ridge
		assert(ridge.choice==ending and game.path.renown==3)
		await travel(game,Vector3(13,0,47))
		game.hero.position = game.land.START
		game.interact()
		var guard = game.foes[-5]
		game.hero.position = guard.actor.position
		guard.prepare(game.hero.position)
		guard.tick(game,.6)
		game.health = 60
		game.evade()
		assert(game.health==(65 if ending==1 else 60))
		assert(is_equal_approx(game.dash,1.3 if ending==1 else 1.05))
		game.free()
		DirAccess.remove_absolute(filename)
	await create_timer(1.1).timeout
	print("PASS ridge")
	quit()
