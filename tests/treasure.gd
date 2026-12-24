extends SceneTree

func _initialize():
	run.call_deferred()

func start(file):
	var g = preload("res://world.tscn").instantiate()
	g.file = file
	root.add_child(g)
	g.set_physics_process(false)
	return g

func walk(g):
	for i in 1300:
		g.objective()
		if g.quest.ready_here:
			break
		g.action(KEY_N)
		var here = g.hero.position
		g.hero.position = g.land.walkable(here,here+g.facing*.09)
	assert(g.quest.ready_here,"Stuck at %s targeting %s"%[g.hero.position,g.next_point()])
	g.view()
	if g.quest.keys==[KEY_E]:
		assert("Apri" in g.buttons[KEY_E].text)
	g.action(g.quest.keys[0])

func run():
	var file = "user://treasure-%d.cfg"%Time.get_ticks_usec()
	var g = start(file)
	g.Relics.open(g)
	assert(g.panel.find_child("Item1",true,false).locked and not g.CharacterSheet.Folio.use(g,"Item1"))
	assert(g.panel.find_child("Item3",true,false).locked and not g.CharacterSheet.Folio.use(g,"Item3"))
	assert(g.CharacterSheet.Folio.use(g,"Item2"))
	assert(g.seeking==2 and not g.panel)
	g.Relics.track(g,2)
	assert(not g.seeking and g.next_point()==g.land.MIRA)
	g.stage = 4
	g.phase = 3
	g.refresh()
	g.land.ridge.tracked = true
	for item in [3,2,1]:
		g.Relics.open(g)
		assert(g.CharacterSheet.Folio.use(g,"Item%d"%item))
		assert(g.seeking==item)
		g.free()
		g = start(file)
		assert(g.seeking==item)
		if item==1:
			walk(g)
			assert(g.spirit and g.seeking==1)
		walk(g)
		assert(g.path.owned[item] and not g.seeking)
		assert(g.land.ridge.tracked)
	g.free()
	DirAccess.remove_absolute(file)
	await create_timer(1.3).timeout
	print("PASS treasure")
	quit()
