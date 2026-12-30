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
	# Every place lies in a zone, every zone has places, and no two overlap.
	var held := 0
	for i in Atlas.ZONES.size():
		var z: Array = Atlas.ZONES[i]
		assert(z[3] in preload("res://emblem_names.gd").NAMES,z[0])
		var many: int = a.places(i).y
		held += many
		assert(many>0 and Atlas.plot(i).size()>=Atlas.ENOUGH*2,z[0])
		for p in Atlas.border(i):
			assert(Rect2(Vector2.ZERO,Atlas.WORLD).has_point(Atlas.onto(z[1],p)),z[0])
	assert(held==Atlas.PLACES.size())
	for p in Atlas.PLACES:
		assert(Atlas.zone_on(Atlas.globe(p[2]))==Atlas.zone_of(p[2]),p[0])
		var there := Atlas.ground(p[1],Atlas.globe(p[2]))
		assert(there.distance_to(Vector2(p[2].x,p[2].z))<.01)
	for s in Atlas.SPACES:
		for name_ in s[0]:
			assert(ResourceLoader.exists("res://assets/atlas/%s.webp"%name_))
	var zone := {}
	for i in Atlas.ZONES.size():
		zone[Atlas.ZONES[i][0]] = i
	# A new journey knows the village only.
	a.recall(g)
	assert(a.known(Vector3(0,0,8)) and not a.known(Vector3(0,0,120)) and not a.known(Vector3(0,0,-150)))
	assert(a.visited(zone["Valle di Mira"]) and not a.visited(zone["Valbruma"]) and not a.visited(zone["Pineta Vecchia"]) and not a.visited(zone["Isola dei Sei"]))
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
	assert(a.known(Vector3(-5,0,9)) and a.known(Vector3(15,0,9)) and not a.known(Vector3(-469,0,33)) and not a.visited(zone["Monte Corvo"]))
	a.reveal(Vector3(-469,92,33),72.)
	assert(a.known(Vector3(-469,0,33)) and a.known(Vector3(-520,0,33)) and a.visited(zone["Monte Corvo"]) and not a.known(Vector3(-320,0,33)))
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
		assert(page.name=="Atlas" and page.whole and absf(page.scale_-page.cover())<.001)
		page.look(false)
		assert(not page.whole and page.pins.size()>=1)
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
		# The world: every zone has its name, one touch goes in where one has been.
		page.find_child("AtlasWorld",true,false).pressed.emit()
		page.land()
		assert(page.whole and page.labels.size()>=Atlas.ZONES.size()-4)
		var tap := func(at: Vector3):
			var on: Vector2 = page.to_screen(Atlas.globe(at))
			finger(page,0,on,true)
			finger(page,0,on,false)
		tap.call(Vector3(5,0,30))
		assert(page.flight and page.whole)
		await create_timer(.7).timeout
		assert(not page.whole and page.space==0 and page.current()==zone["Valle di Mira"] and not page.flight)
		# One never visited stays dark: only its name, how wide, and where.
		page.find_child("AtlasWorld",true,false).pressed.emit()
		page.land()
		tap.call(Vector3(0,0,-3900))
		assert(page.whole and page.chosen.title=="Bassa dei Lumi" and page.chosen.line.begins_with("Mai visitata") and not page.find_child("Act",true,false))
		for k in 30:
			page.move(Vector2.ZERO,1.2,page.to_screen(Atlas.globe(Vector3(0,0,-3900))))
		assert(page.whole)
		# Two fingers: close enough one is inside, stepping back one is out,
		# and the ground under the fingers stays where it was.
		page.look(true)
		var spot := Atlas.globe(Vector3(0,0,8))
		var on: Vector2 = page.to_screen(spot)
		var turns := 0
		while page.whole and turns<40:
			page.move(Vector2.ZERO,1.12,on)
			turns += 1
		assert(not page.whole and page.space==0 and page.to_screen(Vector2(0,8)).distance_to(on)<60.)
		turns = 0
		while not page.whole and turns<40:
			page.move(Vector2.ZERO,1./1.12,on)
			turns += 1
		assert(page.whole and page.scale_>page.cover())
		# The two buttons do the same.
		page.look(true)
		page.find_child("AtlasNear",true,false).pressed.emit()
		page.land()
		assert(page.scale_>page.cover()*1.6)
		page.find_child("AtlasFar",true,false).pressed.emit()
		page.land()
		assert(absf(page.scale_-page.cover())<.01)
		page.find_child("AtlasRegion",true,false).pressed.emit()
		page.land()
		assert(not page.whole and page.space==Atlas.space_at(before))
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
	# Every task in hand has its sign, also where nobody has been, and asking
	# where it is changes nothing of what the screen follows.
	const Tasks = preload("res://quest_places.gd")
	g.land.road.rehearse(g,"alba")
	a.recall(g)
	for i in 3:
		g.sides.take(g,i)
	for i in g.lands.tasks.size():
		g.lands.tasks[i] = 1+i%2
	for far in g.land.realms:
		for i in far.tasks.size():
			far.tasks[i] = 1+i%2
	g.bane.want = 1
	g.hero.position = Vector3(1,0,-12)
	g.refresh()
	var led: String = Tasks.Quests.now(g)
	var next: Vector3 = g.waypoint()
	var list: Array = Tasks.Quests.list(g)
	var tasks: Array = Tasks.all(g)
	assert(tasks.size()>=list.size()-1 and tasks.size()>35,"%d of %d"%[tasks.size(),list.size()])
	assert(Tasks.Quests.now(g)==led and g.waypoint()==next)
	for task in tasks:
		assert(Atlas.bounds(Atlas.space_at(task.at)).has_point(Vector2(task.at.x,task.at.z)),task.id)
		var far = g.land.realm_of(task.id)
		assert(not far or Atlas.space_at(task.at)==Atlas.ALBA+g.land.realms.find(far) or task.id=="Alba%d"%g.land.alba.LETTERS,task.id)
	a.open(g)
	await process_frame
	await process_frame
	var sheet = g.panel
	var many := 0
	for flag_ in sheet.flags:
		many += flag_.tasks.size()
	assert(sheet.whole and many==tasks.size() and not sheet.been[zone["Nevi Mute"]])
	sheet.touch(sheet.to_screen(Atlas.globe(Vector3(0,0,-3300))))
	assert(sheet.whole and sheet.chosen.line.contains("Da fare qui"))
	# In a zone a touch on the sign tells the task, and it can be followed there.
	sheet.look(false,Vector3(0,0,-20))
	var one: Array = sheet.flags.filter(func(f): return f.tasks.size()==1 and not f.tasks[0].followed and f.at.y>100. and f.at.y<560.)
	assert(one)
	var wanted: Dictionary = one[0].tasks[0]
	sheet.touch(one[0].at-Vector2(0,31))
	assert(sheet.chosen.title==wanted.title)
	sheet.find_child("Act",true,false).pressed.emit()
	assert(not g.panel and Tasks.Quests.now(g)==wanted.id)
	await process_frame
	# The small map looks closer and further, and remembers it.
	var c = g.compass
	assert(c.level==1 and absf(c.dots-3.25)<.001)
	var foot: Transform2D = c.get_global_transform()
	assert(c.press(foot*c.SIGNS[0]) and c.level==2 and c.reach>30.)
	assert(c.press(foot*c.SIGNS[0]) and c.press(foot*c.SIGNS[0]) and c.level==3)
	assert(not c.press(foot*c.MID))
	assert(g.save())
	assert(g.Heroes.read(g.file).get_value("map","reach",0)==3)
	for k in 3:
		c.press(foot*c.SIGNS[1])
	assert(c.level==0)
	c.look(1)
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
