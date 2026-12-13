extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var game = preload("res://world.tscn").instantiate()
	root.add_child(game)
	var party = game.party
	var seat = party.slot
	while not party.players.has(seat):
		await process_frame
	if "--restore" in OS.get_cmdline_user_args():
		assert(party.players[seat].wins==1 and party.players[seat].job==0)
		print("PASS restore ",seat)
		quit()
		return
	game.action(KEY_P)
	party.command.rpc_id(1,KEY_G)
	while party.players.size()!=2 or not party.players[1].ready or not party.players[2].ready:
		await process_frame
	assert(party.players[seat].job==0)
	game.action(KEY_G)
	assert(game.panel)
	game.close()
	if party.leader==seat:
		game.action(KEY_F)
	game.stick = Vector2.UP
	while game.hero.position.z>2.5:
		await process_frame
	game.stick = Vector2.ZERO
	while party.boss>0:
		game.action(KEY_J)
		await create_timer(0.15).timeout
	assert(party.rally==1 and party.players[seat].wins==1)
	assert(party.players[3-seat].wins==1)
	print("PASS battle ",seat)
	await create_timer(0.8).timeout
	quit()
