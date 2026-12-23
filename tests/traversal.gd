extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var game = preload("res://world.tscn").instantiate()
	game.file = "user://walk-%s.cfg"%Time.get_ticks_usec()
	root.add_child(game)
	game.set_physics_process(false)
	game.action(KEY_E)
	game.stick = Vector2.UP
	# Walking into a living guardian now stops forward travel until it falls.
	for i in 900:
		game._physics_process(1.0/60)
		if game.near(game.land.ABBEY,.3):
			break
		if i%3==0:
			game.action(KEY_J)
		if i%120==0:
			await process_frame
	assert(game.near(game.land.ABBEY,2))
	game.stick = Vector2.ZERO
	for i in 240:
		game._physics_process(1.0/60)
		game.action(KEY_J)
	# The final strike now resolves on contact, eight physics ticks after input.
	for frame in 8:
		game._physics_process(1./60)
	assert(game.stage==2)
	game.action(KEY_E)
	game.stick = Vector2.DOWN
	for i in 465:
		game._physics_process(1.0/60)
	game.action(KEY_E)
	assert(game.phase==1)
	for i in 380:
		game._physics_process(1.0/60)
	assert(game.near(game.land.PORT))
	assert(game.land.walkable(Vector3(6,0,25),Vector3(6,0,25.1)).z==25)
	assert(game.land.walkable(Vector3(2,0,30),Vector3(2.1,0,30)).x==2)
	DirAccess.remove_absolute(game.file)
	game.free()
	await create_timer(1.2).timeout
	print("PASS traversal")
	quit()
