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
	var file := "user://vesper-test-%d.cfg"%Time.get_ticks_usec()
	var game = start(file)
	game.call_vesper()
	assert(game.foes.is_empty())
	game.stage = 4
	game.phase = 4
	game.village.started = true
	game.village.found = 7
	game.village.choice = 2
	game.salt.found = 3
	game.salt.complete = true
	game.archive.notes = 3
	game.archive.choice = 1
	game.hero.position = game.land.ABBEY
	game.CharacterSheet.Calls.leaf[6] = 2
	game.action(KEY_B)
	assert(game.CharacterSheet.Folio.use(game,"Vesper"))
	assert(not game.panel and game.foes.size()==1)
	game.call_vesper()
	var foe = game.foes[-23]
	assert(game.next_point()==foe.actor.position and game.remaining[-23]==320)
	game.action(KEY_N)
	game.stick = Vector2.UP
	for i in 75:
		game._physics_process(1./60)
	game.stick = Vector2.ZERO
	assert(game.encounter.visible and foe.wind>0 and foe.vesper.pattern==3)
	assert(foe.contains(foe.center+Vector3(0,0,6)) and not foe.contains(foe.center+Vector3(2,0,2)))
	assert(not foe.contains(foe.center+Vector3(0,0,7.1)))
	game.hero.position = foe.center+Vector3(2,0,2)
	game.enemies(1.6)
	assert(game.health==100)
	foe.prepare(game.hero.position)
	assert(foe.inner>0 and not foe.contains(foe.center))
	game.enemies(1.6)
	assert(game.health==73)
	game.remaining[-23] = 149
	game.save()
	game.free()
	game = start(file)
	foe = game.foes[-23]
	assert(game.remaining[-23]==149 and not game.feather)
	game.enemies(.1)
	for pattern in [3,2,4,0]:
		assert(foe.vesper.pattern==pattern and foe.duration<1.2)
		if pattern==4:
			assert(foe.contains(foe.center+Vector3(2,0,2)))
			assert(not foe.contains(foe.center+Vector3(0,0,5)))
		game.guard = 2
		game.enemies(1.3)
		game.enemies(.7)
	game.hero.position = foe.actor.position+Vector3.BACK
	for i in 3:
		game.echo = 0
		game.action(KEY_K)
		game.impact.advance(game,.73)
	assert(game.feather and game.foes.is_empty() and game.path.renown==5)
	game.free()
	game = start(file)
	game.call_vesper()
	assert(game.foes.is_empty() and game.feather)
	assert(game.hero.has_node("Armour/Vesper"))
	game.hero.position = game.land.ABBEY
	game.action(KEY_E)
	assert(game.foes.size()==3)
	game.health = 50
	game.hero.position = game.foes[-5].actor.position
	game.foes[-5].prepare(game.hero.position)
	game.foes[-5].tick(game,.6)
	game.evade()
	assert(game.health==58)
	game.free()
	DirAccess.remove_absolute(file)
	await create_timer(1.2).timeout
	print("PASS vesper")
	quit()
