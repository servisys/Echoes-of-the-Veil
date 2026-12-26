extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var request := preload("res://private_session.gd").new()
	for invalid in ["ws://test:19347","wss://bad/user:19347","wss://user@test:19347","wss://test:0","wss://test:65536"]:
		assert(not request.parse(invalid+"#1-"+"f".repeat(64)))
	var heroes := preload("res://heroes.gd")
	heroes.create(0,"Prova",0,0)
	heroes.greeted = true
	assert(change_scene_to_file("res://world.tscn")==OK)
	await scene_changed
	var game = current_scene
	game.hero.position = Vector3(1,0,14)
	game.menu(true)
	game.invite_menu()
	var field = game.panel.find_child("Invite",true,false)
	assert(field.secret)
	field.text = OS.get_environment("ECHOES_INVITE")
	field.get_parent().get_child(2).pressed.emit()
	var confirm = game.panel.get_child(0)
	assert(field.text.is_empty() and not confirm.get_child(0).text.contains(OS.get_environment("ECHOES_INVITE").get_slice("#",1)))
	confirm.get_child(1).pressed.emit()
	await scene_changed
	game = current_scene
	assert(game.party.joined_from_menu)
	while not game.party.players.has(3):
		await process_frame
	# The character comes in with its own name and class.
	while game.party.called(3)!="Prova" or game.party.players[3].vocation!="guerriero":
		await process_frame
	game.action(KEY_G)
	assert(game.panel)
	game.return_to_campaign()
	await scene_changed
	assert(not current_scene.party)
	assert(current_scene.hero.position==Vector3(1,0,14))
	assert(not root.multiplayer.auth_callback.is_valid())
	print("PASS private menu")
	quit()
