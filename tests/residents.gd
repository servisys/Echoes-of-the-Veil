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
	for ending in [1,2]:
		var filename := "user://people-%d-%d.cfg"%[ending,Time.get_ticks_usec()]
		var game = start(filename)
		assert(game.speaker.heading=="Mira" and game.speaker.verb=="Parla")
		assert(game.land.mira.has_node("Resident"))
		# Nobody in the valley is drawn as the armour of the first version.
		for old in game.find_children("Armour","MeshInstance3D",true,false):
			assert(old.layers==0)
		var guide = game.land.guide
		guide.show()
		preload("res://pilgrim.gd").attend(guide,guide.position+Vector3(0,0,3),.1)
		assert(guide.look.clip=="folk/Talk" and guide.look.player.has_animation("folk/Wait"))
		assert(guide.get_meta("lamp").position.y>.3 and guide.get_meta("lamp").position.y<1.6)
		guide.hide()
		var mira = game.land.mira
		assert(mira.get_bone_count()==10 and mira.get_node("Resident").skin.get_bind_count()==10)
		var greet = preload("res://resident.gd")
		var local_time: float = (3.18-mira.get_meta("phase"))/.94
		greet.greet(mira,local_time-.8,7.)
		greet.greet(mira,local_time-.75,3.)
		greet.greet(mira,local_time,2.,.4)
		assert(mira.get_bone_pose_rotation(6).get_angle()>1.9)
		assert(mira.get_bone_pose_rotation(2).get_euler().y>.2)
		assert(mira.get_bone_pose_scale(9).y<.7)
		greet.greet(mira,local_time+8.,2.)
		assert(mira.get_bone_pose_rotation(6).get_angle()<.5)
		greet.greet(mira,local_time+9.,8.)
		assert(not mira.has_meta("welcome"))
		assert(mira.get_bone_pose_rotation(6).get_angle()<.5)
		assert(mira.get_bone_pose_position(0)==Vector3.ZERO)
		var arm = mira.get_bone_pose_rotation(4)
		preload("res://resident.gd").greet(mira,.5,2.)
		assert(not arm.is_equal_approx(mira.get_bone_pose_rotation(4)))
		game.stage = 3
		game.phase = 2
		game.hero.position = game.land.PORT
		game.refresh()
		game.view()
		assert(game.speaker.heading=="Ivo" and game.buttons[KEY_F].text.contains("Veglia"))
		game.action(KEY_E)
		game.hero.position = game.land.MIRA
		game.action(KEY_E)
		game.hero.position = game.village.GATE
		game.view()
		assert(game.speaker.heading=="Leda")
		game.action(KEY_E)
		game.village.found = 7
		game.hero.position = game.village.WELL
		game.action(KEY_E if ending==1 else KEY_F)
		var before = game.path.renown
		for i in [2,0,1,1]:
			game.hero.position = game.village.SITES[i]
			game.view()
			assert(game.speaker.heading==game.village.RESIDENTS[i])
			assert(game.speaker.verb==("Parla" if ending==1 else "Ascolta"))
			game.action(KEY_E)
			game.free()
			game = start(filename)
			assert(game.village.journal(game).contains(game.village.ACCOUNTS[i]))
		assert(game.path.renown==before+3)
		game.spirit = true
		game.refresh()
		game.view()
		assert(not game.speaker.current)
		game.free()
		DirAccess.remove_absolute(filename)
	await create_timer(1.2).timeout
	print("PASS residents")
	quit()
