extends SceneTree

func _initialize():
	run.call_deferred()

func start(file):
	var game = preload("res://world.tscn").instantiate()
	game.file = file
	root.add_child(game)
	game.set_physics_process(false)
	return game

func run():
	for ending in [3,4]:
		for fate in [1,2]:
			var file := "user://test-%s-%s-%s.cfg"%[ending,fate,Time.get_ticks_usec()]
			var game = start(file)
			var v = game.land
			game.menu(true)
			game.change("job",6)
			game.close()
			game.interact()
			assert(game.stage==1 and game.foes.size()==3)
			for z in [-5,-16,-30]:
				game.hero.position = Vector3(0,0,z+1)
				game.enemies(0.1)
				assert(game.foes[z].warning.visible)
				game.evade()
				game.enemies(0.8)
				assert(game.health==100)
				game.dash = 0
				game.echo = 0
				game.attack(true)
				game.impact.advance(game,.72)
				for i in 6:
					game.strike = 0
					game.attack(false)
					game.impact.advance(game,.72)
			assert(game.stage==2 and game.path.renown==3)
			game.hero.position = v.ABBEY
			game.interact(ending==4)
			game.interact(true)
			assert(game.spirit)
			game.hero.position = v.GUIDE
			game.interact()
			game.hero.position = v.CHESTS[0]
			game.interact()
			game.interact(true)
			assert(game.discovered and not game.spirit)
			game.hero.position = v.MIRA
			game.interact()
			game.hero.position = v.BEACONS[2]
			game.interact()
			assert(game.solved==0)
			for i in game.order():
				game.hero.position = v.BEACONS[i]
				game.interact()
			assert(game.phase==2)
			game.hero.position = v.PORT
			game.interact(fate==2)
			game.hero.position = v.MIRA
			game.interact()
			game.interact()
			game.equip(1)
			game.spend(2)
			game.free()
			game = start(file)
			assert(game.stage==ending and game.fate==fate and game.phase==4)
			assert(game.path.renown==7 and game.path.job==1 and game.path.worn[0]==1)
			assert(game.path.ranks[2]==1 and game.path.points()==1)
			game.free()
			DirAccess.remove_absolute(file)
			await process_frame
	print("PASS journey")
	quit()
