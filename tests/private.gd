extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var game = preload("res://world.tscn").instantiate()
	root.add_child(game)
	var party = game.party
	if "--deny" in OS.get_cmdline_user_args():
		while not party.waiting and not party.stopped:
			assert(party.players.is_empty())
			await process_frame
		assert(party.resume_key=="")
		print("PASS denied")
	else:
		while party.players.size()<2:
			await process_frame
		assert(party.players.has(1) and party.players.has(2))
		assert(party.slot==party.session.seat)
		game.action(KEY_P)
		while party.players[1].job!=0 or party.players[2].job!=0:
			await process_frame
		print("PASS private ",party.slot)
		await create_timer(0.5).timeout
	quit()
