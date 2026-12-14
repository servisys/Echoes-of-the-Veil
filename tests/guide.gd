extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var g = preload("res://world.tscn").instantiate()
	g.file = "user://guide-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	var q = g.quest
	g.view()
	assert(q.keys==[KEY_E] and "Parla" in g.buttons[KEY_E].text)
	g.phase = 1
	g.stage = 3
	g.objective()
	assert("ovest, sud, est" in q.detail)
	g.phase = 0
	g.stage = 2
	g.hero.position = g.land.ABBEY
	g.view()
	assert(q.keys==[KEY_E,KEY_F] and "Vincola" in g.buttons[KEY_F].text)
	g.action(KEY_F)
	g.view()
	assert(g.stage==4 and q.destination==g.land.MIRA and q.keys.is_empty())
	assert(q.bearing.y>0.9)
	g.action(KEY_B)
	assert("Mira" in g.panel.find_child("CurrentQuest",true,false).text)
	g.panel.find_child("QuestOrient",true,false).pressed.emit()
	assert(not g.panel and q.show_marker and q.bearing==Vector2.ZERO)
	g.hero.position = g.land.MIRA
	g.action(KEY_E)
	for i in [1,2,0]:
		g.objective()
		assert("est, sud, ovest" in q.detail)
		g.view()
		assert(q.destination==g.land.BEACONS[i])
		g.hero.position = q.destination
		g.view()
		assert(q.keys==[KEY_E] and "Spegni" in g.buttons[KEY_E].text)
		g.action(KEY_E)
	g.hero.position = g.land.PORT
	g.view()
	assert(q.keys==[KEY_E,KEY_F] and "Veglia" in g.buttons[KEY_F].text)
	g.action(KEY_F)
	g.hero.position = g.land.MIRA
	g.action(KEY_E)
	g.village.started = true
	g.hero.position = g.village.target(g)
	g.echo = 1.2
	g.view()
	assert(q.keys.is_empty() and "Resta" in q.instruction)
	g.echo = 0
	g.view()
	assert(q.keys==[KEY_K])
	g.village.found = 7
	g.village.choice = 1
	g.salt.complete = true
	g.hero.position = g.village.WELL
	g.view()
	assert(q.destination==g.land.ABBEY and "Coro" in g.buttons[KEY_F].text)
	g.hero.position = g.land.ABBEY+Vector3.BACK*6
	g.view()
	assert(q.keys==[KEY_E] and "Entra" in g.buttons[KEY_E].text)
	g.action(KEY_E)
	assert(g.archive.inside(g))
	g.hero.position = g.archive.target()
	g.view()
	assert(q.keys==[KEY_E,KEY_F] and "Sole" in g.buttons[KEY_E].text)
	g.action(KEY_E)
	g.view()
	assert(g.archive.notes==1 and q.destination==g.archive.SITES[1])
	await create_timer(1.2).timeout
	DirAccess.remove_absolute(g.file)
	g.queue_free()
	await create_timer(.35).timeout
	print("PASS guide")
	quit()
