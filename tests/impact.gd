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
		var hp = game.remaining[-30]
		game.action(KEY_J)
		assert(game.hero.overhead==(hit==2))
		assert(game.combo==hit+1 and game.hero.hand==[1,-1,1][hit])
		for frame in 7:
			game._physics_process(1./60)
		assert(game.remaining[-30]==hp)
		game._physics_process(1./60)
		assert(game.remaining[-30]<hp and game.remaining[-5]==55 and boss.recoil>0)
		assert(game.facing.is_equal_approx(Vector3.LEFT))
		assert(game.hero.position==origin)
		game.action(KEY_J)
		assert(game.combo==hit+1)
		for frame in 18:
			game._physics_process(1./60)
	assert(game.remaining[-30]==58)
	game.action(KEY_K)
	game.action(KEY_B)
	game._physics_process(.3)
	assert(game.impact.waves[-1].age==0 and game.remaining[-30]==58)
	game.close()
	game.impact.advance(game,.18)
	assert(game.remaining[-30]==16 and game.remaining[-5]==55)
	game.impact.advance(game,.04)
	assert(game.remaining[-30]==16 and game.remaining[-5]==13)
	assert(game.impact.sounds.size()==3 and game.impact.ribbons.size()==3)
	for frame in 60:
		game._physics_process(1./60)
	game.hero.position = boss.position
	game.action(KEY_J)
	game.impact.advance(game,.14)
	assert(game.combo==1 and not game.foes.has(-30))
	game.hero.position = game.land.START
	game.strike = 0
	game.action(KEY_J)
	assert(game.combo==0 and game.impact.sounds.size()==3)
	game.impact.advance(game,.8)
	assert(game.impact.waves.is_empty())
	game.strike = 0
	game.hero.position = game.foes[-5].actor.position
	game.action(KEY_J)
	game.evade()
	game.impact.advance(game,.16)
	assert(game.strike==0 and game.combo==0 and game.remaining[-5]==13)
	game.action(KEY_J)
	game.foes[-5].actor.position += Vector3.RIGHT*4
	game.impact.advance(game,.16)
	assert(game.combo==0 and game.remaining[-5]==13)
	game.echo = 0
	game.action(KEY_K)
	game.spirit = true
	game.refresh()
	assert(game.impact.waves.is_empty() and game.remaining[-5]==13)
	await create_timer(1.2).timeout
	assert(not is_instance_valid(boss))
	DirAccess.remove_absolute(game.file)
	game.free()
	await create_timer(.25).timeout
	print("PASS impact")
	quit()
