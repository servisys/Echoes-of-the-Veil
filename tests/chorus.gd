extends SceneTree

const Village = preload("res://valbruma.gd")

func _initialize():
	run.call_deferred()

func run():
	var chorus = preload("res://chorus.gd").new()
	assert(not chorus.call_well(Vector3.ZERO,72))
	assert(chorus.call_well(Village.WELL,72))
	chorus.answer(chorus.site(),72)
	assert(chorus.step==0)
	chorus.advance(9)
	chorus.answer(chorus.site(),39)
	assert(chorus.step==0 and chorus.caller==0)
	chorus.call_well(Village.WELL,72)
	assert(chorus.remaining==36)
	chorus.answer(chorus.site(),39)
	assert(chorus.step==1)
	chorus.advance(37)
	assert(chorus.step==0 and chorus.remaining==0 and chorus.credits.is_empty())
	var game = preload("res://world.tscn").instantiate()
	game.file = "user://chorus-%s.cfg"%Time.get_ticks_usec()
	root.add_child(game)
	game.set_physics_process(false)
	game.hero.position = Vector3(0,0,108.7)
	game.phase = 4
	game.stage = 4
	game.village.started = true
	game.village.choice = 1
	game.village.found = 7
	game.action(KEY_F)
	assert(game.chorus.remaining==0)
	game.salt.found = 3
	game.salt.complete = true
	game.refresh()
	game.action(KEY_F)
	assert(game.chorus.remaining==45)
	for i in 2700:
		game.action(KEY_N)
		game.stick = Vector2.UP
		if game.near(game.chorus.site(),2.6):
			game.stick = Vector2.ZERO
			game.action(KEY_K)
		game._physics_process(1.0/60)
		if game.chorus.blessing>0:
			break
	assert(game.chorus.blessing>0,"Stopped at %s"%game.hero.position)
	game.health = 50
	game.echo = 0
	game.action(KEY_K)
	assert(game.health==60)
	assert(not game.chorus.call_well(Village.WELL))
	game.chorus.advance(121)
	assert(game.chorus.call_well(Village.WELL))
	DirAccess.remove_absolute(game.file)
	game.free()
	await create_timer(1.1).timeout
	print("PASS chorus")
	quit()
