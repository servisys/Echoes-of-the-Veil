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
	for curse in [1,2]:
		var file := "user://forms-test-%s.cfg"%Time.get_ticks_usec()
		var game = start(file)
		assert(not game.buttons[KEY_R].visible)
		for index in curse:
			game.change("curse",3)
		game.close()
		game.action(KEY_E)
		game.action(KEY_J)
		game.impact.advance(game,.72)
		assert(game.forms.charge==0)
		for i in 3:
			game.hero.position = Vector3(0,0,-4 if i<2 else -15)
			game.strike = 0
			game.action(KEY_J)
			game.impact.advance(game,.72)
			assert(game.forms.charge==i+1)
		game.view()
		assert(game.buttons[KEY_R].visible and not game.buttons[KEY_R].disabled)
		game.action(KEY_R)
		game.hero.position = Vector3(0,0,-29)
		game.health = 40
		var hp = game.remaining[-30]
		if curse==1:
			assert(game.forms.wings.visible and not game.forms.wolf.visible)
			game.action(KEY_K)
			game.impact.advance(game,.72)
			assert(game.health==48 and game.remaining[-30]==hp-66)
			game.hero.position = game.land.lamps[0]
			game.forms.tick(1.0,Vector3.ZERO,game)
			assert(game.forms.illuminated and game.forms.left==7)
		else:
			assert(game.forms.wolf.visible and not game.hero.get_node("Leg1").visible)
			assert(game.hero.get_node("Contact").visible and game.hero.get_node("Contact").scale.z>1.5)
			game.action(KEY_K)
			game.impact.advance(game,.72)
			assert(game.echo==0 and game.remaining[-30]==hp)
			game.hero.position = Vector3(0,0,-26.5)
			game.strike = 0
			game.action(KEY_J)
			game.impact.advance(game,.72)
			assert(game.remaining[-30]==hp-56)
			game.hero.position = game.land.START
			game.reach_left = 0.
			game.stick = Vector2.UP
			game._physics_process(0.1)
			assert(is_equal_approx(game.hero.position.z,9.19))
		assert(game.forms.charge==0)
		game.save()
		var duration = game.forms.left
		game.free()
		game = start(file)
		assert(game.forms.curse==curse and is_equal_approx(game.forms.left,duration))
		assert(game.forms.beast()==(curse==2))
		game.forms.tick(11,Vector3.ZERO,game)
		assert(game.forms.left==0 and game.hero.get_node("Leg1").visible)
		for i in 3:
			game.forms.hit()
		game.action(KEY_R)
		game.action(KEY_R)
		assert(game.forms.left==0 and game.forms.charge==0)
		game.forms.hit()
		game.change("curse",3)
		assert(game.forms.charge==0)
		game.free()
		DirAccess.remove_absolute(file)
		await process_frame
	await create_timer(1.1).timeout
	print("PASS forms")
	quit()
