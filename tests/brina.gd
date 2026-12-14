extends SceneTree

func _initialize():
	run.call_deferred()

func start(file):
	var g = preload("res://world.tscn").instantiate()
	g.file = file
	root.add_child(g)
	g.set_physics_process(false)
	return g

func run():
	for bond in [1,2]:
		var file := "user://brina-%d.cfg"%Time.get_ticks_usec()
		var g = start(file)
		g.stage = 4
		g.phase = 4
		g.village.started = true
		g.village.found = 7
		g.village.choice = 1
		g.salt.found = 3
		g.salt.complete = true
		g.archive.notes = 3
		g.archive.choice = 1
		g.path.owned[0] = true
		g.feather = true
		g.save()
		g.free()
		var data := ConfigFile.new()
		data.load(file)
		data.erase_section("brina")
		data.save(file)
		g = start(file)
		assert(g.feather and g.next_point()==g.land.MIRA and not g.brina.fox)
		g.action(KEY_E)
		assert(g.brina.step==1 and g.brina.fox.visible)
		g.action(KEY_K)
		assert(g.brina.step==1)
		for i in 3:
			for frame in 250:
				g.objective()
				if g.quest.ready_here:
					break
				g.action(KEY_N)
				g.hero.position = g.land.walkable(g.hero.position,g.hero.position+g.facing*.09)
				g.brina.tick(g,1./60)
			assert(g.quest.ready_here and g.next_point()==g.brina.TRACKS[i])
			g.echo = 0
			g.action(KEY_K)
			g.free()
			g = start(file)
			assert(g.brina.step==i+2 and g.brina.fox.visible)
		assert(g.brina.choosing(g) and not g.brina.trace.visible)
		g.view()
		assert("Notte" in g.buttons[KEY_F].text)
		g.action(KEY_E if bond==1 else KEY_F)
		g.free()
		g = start(file)
		assert(g.brina.bond==bond and g.path.renown==3)
		g.action(KEY_E)
		assert(g.path.renown==3)
		g.remaining = {-30:300}
		g.spawn()
		g.hero.position = Vector3(1,0,-30)
		g.health = 60
		g.echo = 3
		for i in 3:
			g.strike = 0
			g.action(KEY_J)
			g.impact.advance(g,.41)
		assert(g.health==(66 if bond==1 else 60))
		assert(g.echo==(3. if bond==1 else 2.25))
		g.spirit = true
		g.refresh()
		assert(not g.brina.fox.visible)
		g.spirit = false
		g.refresh()
		g.hero.position = g.salt.ALTAR
		g.brina.tick(g,.1)
		assert(g.brina.fox.position.distance_to(g.hero.position)<2)
		g.free()
		DirAccess.remove_absolute(file)
	await create_timer(1.3).timeout
	print("PASS brina")
	quit()
