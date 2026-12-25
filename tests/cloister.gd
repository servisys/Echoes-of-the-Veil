extends SceneTree

func _initialize():
	run.call_deferred()

func start(file):
	var game = preload("res://world.tscn").instantiate()
	game.file = file
	root.add_child(game)
	game.set_physics_process(false)
	return game

func walk(game,distance):
	for step in 480:
		if game.near(game.next_point(),distance):
			game.stick = Vector2.ZERO
			return
		game.action(KEY_N)
		game.stick = Vector2.UP
		game._physics_process(1./60)
		if step%120==0:
			await process_frame
	assert(false,"Stuck %s toward %s"%[game.hero.position,game.next_point()])

func run():
	for job in 6:
		var file := "user://lake-%d.cfg"%Time.get_ticks_usec()
		var game = start(file)
		game.path.job = job
		game.path.renown = 3
		game.stage = 3
		game.hero.position = game.land.ABBEY
		game.action(KEY_F)
		assert(game.spirit)
		await walk(game,2.1)
		game.action(KEY_E)
		assert(game.discovered)
		await walk(game,2.)
		game.action(KEY_E)
		assert(game.path.owned[1] and game.cloister.gateway.visible)
		game.action(KEY_E)
		assert(game.cloister.inside(game))
		game.action(KEY_E)
		assert(game.path.verses==0)
		for verse in 4:
			await walk(game,1.8)
			game.action(KEY_E)
			assert(game.path.verses==verse+1)
			if verse==1 and job==0:
				game.free()
				game = start(file)
				assert(game.cloister.inside(game) and game.path.verses==2)
		game.action(KEY_F)
		assert(not game.spirit and game.hero.position==game.land.ABBEY)
		assert(not game.cloister.chamber.visible)
		game.path.hybrid = true
		game.action(KEY_P)
		assert(game.CharacterSheet.Folio.use(game,"Secret"))
		assert(game.path.secret and not game.path.hybrid)
		game.free()
		game = start(file)
		assert(game.path.secret and game.path.title()==game.path.SECRETS[job])
		game.remaining = game.wave()
		game.spawn()
		var foe = game.foes[-5]
		game.hero.position = foe.actor.position
		game.health = 50
		match job:
			0:
				game.echo = 4
				foe.prepare(game.hero.position)
				foe.tick(game,.6)
				game.evade()
				assert(game.echo==0 and is_equal_approx(game.dash,1.55))
			1:
				game.attack(true)
				game.impact.advance(game,.72)
				# The way of the mage is the Teurgo of evolutions/: its Echo is an eighth stronger.
				assert(game.path.rise=="teurgo" and game.health==99 and game.remaining[-5]==8)
			2:
				game.attack(true)
				game.impact.advance(game,.72)
				assert(game.echo==2.5 and game.remaining[-5]==31)
			3:
				game.hero.position.z+=5
				game.attack(true)
				game.impact.advance(game,.72)
				assert(game.remaining[-5]==55 and game.path.damage(true,3)==70)
			4:
				game.echo = 4.
				game.attack(false)
				game.impact.advance(game,.72)
				assert(game.echo==3.5 and game.remaining[-5]==41)
			5:
				game.health = 6
				game.attack(true)
				game.impact.advance(game,.72)
				assert(game.echo==0 and game.health==6)
				game.health = 50
				game.attack(true)
				game.impact.advance(game,.72)
				assert(game.health==69 and foe.root==2.)
		game.free()
		DirAccess.remove_absolute(file)
		await process_frame
	await create_timer(1.2).timeout
	print("PASS cloister")
	quit()
