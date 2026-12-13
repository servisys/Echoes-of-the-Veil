extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var game = preload("res://world.tscn").instantiate()
	root.add_child(game)
	var party = game.party
	if "--duplicate" in OS.get_cmdline_user_args():
		while not party.stopped:
			await process_frame
		assert(party.players.is_empty() and party.resume_key=="")
		print("PASS duplicate")
		quit()
		return
	while not party.players.has(1) or party.resume_key=="":
		await process_frame
	var proof = party.resume_key
	game.action(KEY_P)
	party.command.rpc_id(1,KEY_G)
	game.stick = Vector2.DOWN
	while game.hero.position.z<16:
		await process_frame
	game.stick = Vector2.ZERO
	await create_timer(0.35).timeout
	var origin = game.hero.position
	assert(party.players[1].ready)
	party.socket.close()
	while not party.waiting:
		await process_frame
	party.retry_in = 5
	print("PAUSED")
	while not party.players.has(1):
		await process_frame
	assert(party.resume_key==proof and game.hero.position.is_equal_approx(origin))
	assert(not party.players[1].ready and party.players[1].job==0)
	assert(game.stick==Vector2.ZERO and party.actors[1].visible)
	print("PASS resumed")
	while not party.waiting:
		await process_frame
	while not party.players.has(1) or party.resume_key==proof:
		await process_frame
	assert(party.players[1].job==0 and game.hero.position.z==9)
	print("PASS restarted")
	quit()
