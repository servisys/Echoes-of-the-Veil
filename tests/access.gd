extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var game = preload("res://world.tscn").instantiate()
	root.add_child(game)
	var party = game.party
	var args = OS.get_cmdline_user_args()
	while not party.players.has(party.slot):
		await process_frame
	if "--newcomer" in args:
		assert(party.players[1].job==-1 and party.players[1].wins==0)
		assert(party.guilds.membership(1)==-1 and party.guilds.charters[0].members==[0])
		game.action(KEY_P)
		while party.players[1].job!=0:
			await process_frame
		game.action(KEY_P)
		while party.players[1].job!=1:
			await process_frame
		print("PASS newcomer")
	elif "--moved" in args:
		assert(party.slot==3 and party.players[3].job==0)
		assert(party.guilds.membership(3)==0 and party.guilds.charters[0].members==[3])
		print("PASS moved")
	elif "--observer" in args:
		var proof = party.resume_key
		while not party.players.has(1):
			await process_frame
		print("PAIR READY")
		while party.players.has(1):
			await process_frame
		assert(party.players.has(2) and party.leader==2)
		print("REVOKED PEER LEFT")
		while not party.players.has(1):
			assert(party.players.has(2) and not party.waiting)
			await process_frame
		assert(party.players[1].job==0 and party.resume_key==proof)
		print("PASS observer")
	elif "--renewed" in args:
		assert(party.players[1].job==0)
		print("PASS renewed")
		await create_timer(.6).timeout
	else:
		game.action(KEY_P)
		while party.players[1].job!=0:
			await process_frame
		game.send_guild("found",0)
		while party.guilds.membership(1)!=0:
			await process_frame
		print("FIRST READY")
		while not party.waiting and not party.stopped:
			await process_frame
		assert(party.players.is_empty())
		print("PASS revoked")
	quit()
