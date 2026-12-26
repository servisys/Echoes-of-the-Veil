extends SceneTree

# Let the test host finish engine teardown instead of terminating its process.
# This also works with the Windows console launcher under Git Bash.
func _initialize():
	start.call_deferred()

func start():
	var game = preload("res://world.tscn").instantiate()
	root.add_child(game)
	# Windows ignores XDG_DATA_HOME. Assign the test save before any client poll.
	var save := OS.get_environment("ECHOES_TEST_SAVE")
	assert(not save.is_empty())
	game.party.save_file = save
	game.party.profile = ConfigFile.new()
	var result: int = game.party.profile.load(save)
	assert(result in [OK,ERR_FILE_NOT_FOUND])
	game.party.guilds.charters = game.party.profile.get_value("social","charters",{})
	var stop := OS.get_environment("ECHOES_TEST_STOP")
	var timer := Timer.new()
	root.add_child(timer)
	timer.wait_time = .1
	timer.timeout.connect(func():
		# tests/party_fight.gd plays the whole length: here a part of it.
		if game.party.boss>700 and not game.party.fight.threat.is_empty():
			game.party.boss = 700
		if FileAccess.file_exists(stop):
			quit())
	timer.start()
