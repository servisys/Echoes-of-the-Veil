extends SceneTree

# The map: it knows where the hero is, keeps what was seen, answers fingers,
# and never moves anybody.
const Atlas = preload("res://atlas.gd")

func _initialize():
	run.call_deferred()

func finger(page,index: int,at: Vector2,down: bool):
	var e := InputEventScreenTouch.new()
	e.index = index
	e.position = at
	e.pressed = down
	page._input(e)

func slide(page,index: int,at: Vector2):
	var e := InputEventScreenDrag.new()
	e.index = index
	e.position = at
	page._input(e)

func run():
	var g = preload("res://world.tscn").instantiate()
	g.file = "user://atlas-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	await process_frame
	g.set_physics_process(false)
	var a = g.atlas
	# Every place, stop and region lies on its own picture.
	for p in Atlas.PLACES:
		assert(Atlas.space_at(p[2])==p[1],p[0])
		assert(Atlas.bounds(p[1]).has_point(Vector2(p[2].x,p[2].z)),p[0])
		assert(p[3] in preload("res://emblem_names.gd").NAMES,p[0])
	for i in Atlas.REGIONS.size():
		var r: Array = Atlas.REGIONS[i]
		assert(Atlas.region_of(Atlas.space_at(r[5]),r[5].z)==i)
		assert(Rect2(Vector2.ZERO,Atlas.WORLD).has_point(Atlas.globe(r[5])))
		assert(Atlas.globe(r[5]).distance_to(r[6])<90.,r[0])
	for s in Atlas.SPACES:
		for name_ in s[0]:
			assert(ResourceLoader.exists("res://assets/atlas/%s.webp"%name_))
	# On the picture of the world the road never jumps.
	for z in range(-285,175):
		assert(Atlas.along(z).distance_to(Atlas.along(z+1))<6.)
	# A new journey knows the village only.
	a.recall(g)
	assert(a.known(Vector3(0,0,8)) and not a.known(Vector3(0,0,120)) and not a.known(Vector3(0,0,-150)))
	assert(a.visited(2) and not a.visited(3) and not a.visited(4))
	# Walking uncovers it, and only around the steps.
	g.hero.position = Vector3(0,0,60)
	a.clock = 0.
	a.tick(g,.1)
	assert(a.known(Vector3(0,0,70)) and not a.known(Vector3(0,0,110)))
	# What was seen survives a save, a damaged entry does not break it.
	var kept: PackedInt64Array = a.seen.duplicate()
	a.pin(Vector3(2,0,40))
	assert(g.save())
	var data = g.Heroes.read(g.file)
	a.seen.fill(0)
	a.unpin()
	a.restore(g,data)
	assert(a.seen==kept and a.marked and a.mark==Vector3(2,0,40))
	for bad in [[1,2],["x"],7]:
		data.set_value("map","seen",bad)
		a.restore(g,data)
		assert(a.known(Vector3(0,0,8)))
	# A map from before the open lands had eighteen columns: it moves aside.
	var old := []
	old.resize(Atlas.FORMER)
	old.fill(0)
	old[29] = 1<<9|1<<10
	data.set_value("map","seen",old)
	data.erase_section_key("map","breadth")
	a.restore(g,data)
	assert(a.known(Vector3(5,0,9)) and a.known(Vector3(15,0,9)) and not a.known(Vector3(-105,0,9)))
	# With the first open lands they were thirty-six.
	old[29] = 1<<18|1<<35
	data.set_value("map","seen",old)
	data.set_value("map","breadth",36)
	a.restore(g,data)
	assert(a.known(Vector3(5,0,9)) and a.known(Vector3(175,0,9)) and not a.known(Vector3(-335,0,9)))
	a.reveal(Vector3(-320,0,9))
	a.reveal(Vector3(320,0,9))
	assert(a.known(Vector3(-320,0,9)) and a.known(Vector3(320,0,9)))
	# Then two words for each row, before there was the mountain.
	old.resize(Atlas.FORMER*2)
	old.fill(0)
	old[29] = 1<<33
	old[29+Atlas.FORMER] = 1<<1
	data.set_value("map","seen",old)
	data.set_value("map","breadth",68)
	a.restore(g,data)
	assert(a.known(Vector3(-5,0,9)) and a.known(Vector3(15,0,9)) and not a.known(Vector3(-469,0,33)) and not a.visited(8))
	a.reveal(Vector3(-469,92,33),72.)
	assert(a.known(Vector3(-469,0,33)) and a.known(Vector3(-520,0,33)) and a.visited(8) and not a.known(Vector3(-320,0,33)))
	g.hero.position = g.land.terra.on(-469,40)
	assert(Atlas.title(a.area_of(g))[0]=="Monte Corvo" and Atlas.space_at(g.hero.position)==Atlas.MONTE)
	kept = a.seen.duplicate()
	assert(g.save())
	a.seen.fill(0)
	a.restore(g,g.Heroes.read(g.file))
	assert(a.seen==kept and g.Heroes.where(g.Heroes.read(g.file))=="Monte Corvo")
	g.who = "Prova"
	assert(g.Heroes.inspect(g.Heroes.encode(g.snapshot()),g.snapshot())!=null)
	a.reveal(Vector3(5,0,9))
	# A tower that burns opens the land around it.
	a.reveal(Vector3(-140,0,14),72.)
	assert(a.known(Vector3(-165,0,40)) and a.known(Vector3(-90,0,0)) and a.known(Vector3(5,0,9)))
	g.hero.position = Vector3(-60,0,0)
	assert(Atlas.title(a.area_of(g))[0]=="Pineta Vecchia")
	g.hero.position = Vector3(90,0,95)
	assert(Atlas.title(a.area_of(g))[0]=="Vigne di Valbruma")
	g.hero.position = g.land.terra.on(-200,-100)
	assert(Atlas.title(a.area_of(g))[0]=="Dune di Cenere" and Atlas.space_at(g.hero.position)==Atlas.TERRA)
	g.hero.position = g.land.terra.on(200,-100)
	assert(Atlas.title(a.area_of(g))[0]=="Terre Spaccate" and not a.known(g.hero.position))
	a.reveal(g.hero.position)
	assert(a.known(g.hero.position))
	g.hero.position = Vector3(0,0,60)
	data.erase_section("map")
	a.restore(g,data)
	assert(a.known(Vector3(0,0,8)) and not a.marked)
	# An exported journey is accepted, and so is one from before the map.
	g.who = "Prova"
	var text: String = g.Heroes.encode(g.snapshot())
	assert(g.Heroes.inspect(text,g.snapshot())!=null)
	# The page.
	for chapter in ["","mare"]:
		if chapter:
			g.land.road.rehearse(g,chapter)
			a.recall(g)
		a.unpin()
		var before: Vector3 = g.hero.position
		g.action(KEY_M)
		await process_frame
		await process_frame
		var page = g.panel
		assert(page.name=="Atlas" and page.pins.size()>=1)
		var middle: Vector2 = page.desk.size*.5
		var was: Vector2 = page.middle
		finger(page,0,middle,true)
		slide(page,0,middle+Vector2(0,60))
		slide(page,0,middle+Vector2(0,120))
		finger(page,0,middle+Vector2(0,120),false)
		assert(page.middle.y<was.y and page.chosen.is_empty())
		var close_: float = page.scale_
		finger(page,0,middle-Vector2(40,0),true)
		finger(page,1,middle+Vector2(40,0),true)
		slide(page,1,middle+Vector2(100,0))
		finger(page,0,middle,false)
		finger(page,1,middle,false)
		assert(page.scale_>close_ and page.chosen.is_empty())
		page.look(false,Vector3(0,0,8))
		var shown: Array = page.pins.filter(func(p): return p.shown and p.title=="Borgo di Mira")
		finger(page,0,shown[0].at,true)
		finger(page,0,shown[0].at,false)
		assert(page.chosen.title=="Borgo di Mira")
		page.find_child("Act",true,false).pressed.emit()
		assert(a.marked and a.pinned_here(g)==(Atlas.space_at(before)==0))
		page.look(true)
		await process_frame
		assert(page.whole and page.pins.size()==Atlas.REGIONS.size())
		var land: Dictionary = page.pins.filter(func(p): return p.region==2)[0]
		page.touch(land.at)
		page.touch(land.at)
		assert(not page.whole and page.space==0)
		assert(g.hero.position==before)
		g.action(KEY_M)
		await process_frame
		assert(not g.panel and not root.disable_3d)
	# The world may be asked before the page has taken its size.
	a.open(g)
	g.panel.look(true)
	await process_frame
	await process_frame
	assert(g.panel.middle.is_finite() and Rect2(Vector2.ZERO,Atlas.WORLD).has_point(g.panel.middle))
	g.close()
	await process_frame
	# From the bag as well, and rooms below ground show their door.
	g.CharacterSheet.open(g,9)
	assert(g.panel.name=="Atlas")
	g.close()
	g.hero.position = g.archive.CENTER
	assert(Atlas.spot(g)==g.Valley.ABBEY and a.area_of(g)==Atlas.ARCHIVE)
	DirAccess.remove_absolute(g.file)
	g.free()
	await create_timer(.6).timeout
	print("PASS atlas")
	quit()
