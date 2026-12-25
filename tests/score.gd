extends SceneTree

# The place, a fight and its end each ask for the right music.
func _initialize():
	run.call_deferred()

func run():
	var g = preload("res://world.tscn").instantiate()
	g.file = "user://score-test.cfg"
	DirAccess.remove_absolute(g.file)
	root.add_child(g)
	g.set_physics_process(false)
	var s = g.score
	s.set_process(false)
	for name_ in s.TRACKS:
		assert(FileAccess.file_exists("res://assets/music/%s.mp3"%name_),name_)
	for spot in [[10,"valle"],[60,"riva"],[-100,"strada"],[-500,"strada"],[-1250,"isola"]]:
		g.hero.position = Vector3(0,0,spot[0])
		assert(s.wanted(.25)==spot[1],str(spot))
	# A common enemy first, then one with a name joins.
	g.stage = 4
	var road = g.land.road
	g.hero.position = Vector3(0,0,-100)
	var low = road.add(g,road.FIRST+900,s.Husk.HUSK,Vector3(0,0,-104))
	assert(s.wanted(.25)=="strada")
	low.alert = true
	s.track = s.wanted(.25)
	assert(s.track=="scontro")
	var high = road.add(g,road.FIRST+901,s.Husk.HERALD,Vector3(2,0,-104))
	high.alert = true
	s.track = s.wanted(.25)
	assert(s.track=="re")
	high.alert = false
	assert(s.wanted(.25)=="re")
	low.alert = false
	assert(s.wanted(1.)=="re")
	assert(s.wanted(s.HOLD)=="strada")
	s.track = "re"
	s.rest = 4.
	g.spirit = true
	assert(s.wanted(.25)=="isola")
	g.spirit = false
	# The choice in the options is kept.
	var before: int = s.level
	s.cycle()
	var again = s.get_script().new()
	again.setup(g)
	assert(again.level==(before+1)%3)
	s.cycle()
	s.cycle()
	print("PASS score")
	g.free()
	quit()
