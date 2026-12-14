extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var game = preload("res://world.tscn").instantiate()
	game.file = "user://blows-%d.cfg"%Time.get_ticks_usec()
	root.add_child(game)
	game.set_physics_process(false)
	game.interact()
	game.hero.position = Vector3(2,0,-30)
	var boss = game.foes[-30].actor
	game.foes[-5].actor.position = Vector3(2,0,-32.6)
	game.foes[-5].root = 5.
	var origin = game.hero.position
	for hit in 3:
		game.action(KEY_J)
		assert(game.combo==hit+1 and game.hero.hand==[1,-1,1][hit])
		assert(game.remaining[-5]==55 and boss.recoil>0)
		assert(game.facing.is_equal_approx(Vector3.LEFT))
		assert(game.hero.position==origin)
		game.action(KEY_J)
		assert(game.combo==hit+1)
		for frame in 26:
			game._physics_process(1./60)
	assert(game.remaining[-30]==58)
	game.action(KEY_K)
	assert(game.remaining[-30]==16 and game.remaining[-5]==13)
	assert(game.impact.sounds.size()==2)
	for frame in 60:
		game._physics_process(1./60)
	game.hero.position = boss.position
	game.action(KEY_J)
	assert(game.combo==1 and not game.foes.has(-30))
	game.hero.position = game.land.START
	game.strike = 0
	game.action(KEY_J)
	assert(game.combo==0 and game.impact.sounds.size()==3)
	await create_timer(1.2).timeout
	assert(not is_instance_valid(boss))
	DirAccess.remove_absolute(game.file)
	game.free()
	await create_timer(.25).timeout
	print("PASS impact")
	quit()
