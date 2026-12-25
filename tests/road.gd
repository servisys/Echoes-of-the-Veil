extends SceneTree

# The grave road from the abbey door to the walls of Senzavolto.
const Road = preload("res://lapidi.gd")

func _initialize():
	run.call_deferred()

func start(file):
	var game = preload("res://world.tscn").instantiate()
	game.file = file
	root.add_child(game)
	game.set_physics_process(false)
	return game

func commons(g) -> Array:
	return g.foes.keys().filter(func(key): return key>=Road.FIRST)

# Follows the guide with the same controls a player has.
func walk(g,stop: Callable,limit:=60.):
	for i in int(limit*60):
		if stop.call():
			g.stick = Vector2.ZERO
			return true
		g.action(KEY_N)
		g.look_pitch = INF
		g.stick = Vector2.UP
		g._physics_process(1./60)
		g.health = 100
	g.stick = Vector2.ZERO
	return false

func fight(g,stop: Callable,limit:=90.) -> bool:
	for i in int(limit*60):
		if stop.call():
			g.stick = Vector2.ZERO
			return true
		if i%8==0:
			g.action(KEY_N)
		var foe = preload("res://combat_guide.gd").focus(g)
		g.stick = Vector2.ZERO if foe and g.near(foe.actor.position,1.9) else Vector2.UP
		if foe and g.near(foe.actor.position,g.melee_radius()):
			g.attack(false)
		g._physics_process(1./60)
		g.health = 100
	return false

func run():
	var file := "user://road-%d.cfg"%Time.get_ticks_usec()
	var g = start(file)
	var road = g.land.road
	# Closed until the Archive has been settled.
	g.hero.position = Vector3(0,0,-38)
	for i in 60:
		g.hero.position = g.land.walkable(g.hero.position,g.hero.position+Vector3.FORWARD*.1)
	assert(g.hero.position.z==-39. and not road.guiding(g) and commons(g).is_empty())
	g.stage = 3
	g.phase = 4
	g.village.started = true
	g.village.found = 7
	g.village.choice = 1
	g.salt.found = 3
	g.salt.complete = true
	g.archive.notes = 3
	g.archive.choice = 1
	g.refresh()
	g.view()
	assert(road.guiding(g) and g.quest.chapter=="Il Re Senza Nome")
	# From a corner of the nave the guide still finds the door.
	g.hero.position = Vector3(9,0,-31)
	assert(walk(g,func(): return g.hero.position.z<-48.,20.))
	assert(not commons(g).is_empty() and g.foes.size()<=6)
	assert(g.land.walkable(Vector3(6,0,-42),Vector3(6,0,-43)).z>-42.8)
	# Enemies are never written to the save.
	assert(g.save())
	var data := ConfigFile.new()
	assert(data.load(file)==OK and data.get_value("battle","remaining",{}).is_empty())
	# A harmless walk away heals and forgets.
	var id: int = commons(g)[0]
	var foe = g.foes[id]
	g.remaining[id] = 5
	foe.alert = true
	foe.actor.position = foe.post+Vector3(0,0,Road.Husk.LEASH+1.)
	foe.tick(g,.016)
	assert(not foe.alert and g.remaining[id]==foe.vital)
	# Nine names, then the digger.
	assert(fight(g,func(): return road.names==Road.NEED,280.))
	assert(road.tally<4 and road.rests.size()>=1)
	g.loot.ground.map(func(item): item.node.queue_free())
	g.loot.ground.clear()
	assert(fight(g,func(): return g.foes.has(Road.BOSS) and g.foes[Road.BOSS].alert,120.))
	var boss = g.foes[Road.BOSS]
	g.remaining[Road.BOSS] = boss.vital/2
	road.tick(g,.016)
	assert(boss.called and g.foes.has(Road.HELPER) and g.foes.has(Road.HELPER+1))
	# Every pattern hits only inside its marker.
	for i in 3:
		boss.prepare(g.hero.position)
		var edge: Vector3 = boss.center+Vector3(boss.cut.x,0,boss.cut.y)*(boss.radius-.1)
		assert(boss.contains(edge) and not boss.contains(edge*1.+Vector3(boss.cut.x,0,boss.cut.y)))
		assert(boss.contains(boss.center)==(boss.inner==0.))
	boss.stagger()
	assert(fight(g,func(): return road.keeper,120.))
	assert(g.loot.ground.any(func(item): return item.id>=0) or g.loot.count()>0)
	for key in commons(g):
		road.remove(g,key)
	assert(walk(g,func(): return g.near(Road.DOOR,3.),30.))
	assert(g.quest.keys==[KEY_E])
	# A traveller saved at the door finds the pill to knock on a phone.
	g.save()
	g.free()
	g = start(file)
	road = g.land.road
	assert(road.keeper and not road.knocked and g.near(Road.DOOR,3.6))
	g.skin.fingers()
	for i in 2:
		g._physics_process(1./60)
	assert(g.buttons[KEY_E].text=="T   Bussa" and g.deck.offered(KEY_E))
	# The quest names its own key wherever no place does.
	assert(g.speaker.asked(g,KEY_E,"T","Agisci")=="Bussa" and g.speaker.asked(g,KEY_F,"F","Scelta")=="Scelta")
	var pill: Vector2 = g.deck.center(KEY_E)
	assert(g.deck.at(pill)==KEY_E)
	for down in [true,false]:
		var finger := InputEventScreenTouch.new()
		finger.position = pill
		finger.pressed = down
		root.push_input(finger,true)
	assert(road.knocked and g.panel and g.panel.name=="Tale")
	g.close()
	assert(road.guiding(g) and g.land.north_limit<-190.)
	g.save()
	g.free()
	g = start(file)
	road = g.land.road
	assert(road.names==Road.NEED and road.keeper and road.knocked and g.hero.position.z<-140.)
	# Losing on the road returns to its gate and keeps the names.
	road.tick(g,.016)
	g.hero.position = Vector3(0,0,-60)
	road.tick(g,.016)
	id = commons(g)[0]
	foe = g.foes[id]
	g.guard = 0.
	g.jump = 0.
	g.hero.position = foe.actor.position+Vector3(0,0,1.2)
	foe.prepare(g.hero.position)
	g.health = 1
	foe.wind = .001
	g.enemies(.016)
	assert(g.spirit and g.passage.walking and g.hero.position.z==Road.GATE.z-1.5)
	g.interact(true)
	assert(g.hero.position.z==Road.GATE.z-1.5 and g.health==100 and not g.spirit and commons(g).is_empty())
	# Entering a hall leaves nobody behind.
	road.tick(g,.016)
	g.hero.position = Vector3(0,0,-50)
	g.descent.completed = 1
	for i in 5:
		road.tick(g,.016)
	road.clear(g)
	g.descent.enter(g,1)
	assert(g.descent.level==1 and g.descent.survivors.is_empty())
	g.descent.leave(g)
	g.free()
	# The shortcut offered on the public page.
	g = start("user://road-trial-%d.cfg"%Time.get_ticks_usec())
	g.land.road.rehearse(g)
	g.refresh()
	g.view()
	assert(g.land.road.guiding(g) and g.quest.chapter=="Il Re Senza Nome" and g.save())
	g.free()
	for i in 3:
		await process_frame
	# Let the last sounds finish before the mixer closes.
	await create_timer(1.2).timeout
	print("PASS road")
	quit()
