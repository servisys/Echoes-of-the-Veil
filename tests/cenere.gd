extends SceneTree

# The ash lands beside the grave road: closed until the abbey lets one pass,
# held by their hills, walkable along every track, with camps, errands, towers
# and chests of their own, and burning people who burst after they fall.
const Terra = preload("res://lande_terra.gd")
const Foe = preload("res://branco.gd")
var g
var l

func _initialize():
	run.call_deferred()

func still(steps: int,dt:=.05):
	for i in steps:
		g.health = 100
		g.lands.tick(g,dt)
		g.enemies(dt)
		g.message_time = 0.

func slay(key: int):
	var foe = g.foes[key]
	g.foes.erase(key)
	g.remaining.erase(key)
	foe.warning.hide()
	g.land.road.fell(g,key,foe)
	foe.actor.queue_free()

func stand(p: Vector2):
	g.hero.position = g.land.terra.on(p.x,p.y)

func walk(goal: Vector3,limit:=200.) -> bool:
	var time := 0.
	var last: Vector3 = g.hero.position
	var stuck := 0.
	var side := -1.
	while time<limit:
		if g.hero.position.slide(Vector3.UP).distance_to(goal.slide(Vector3.UP))<3.4:
			return true
		var way: Vector3 = (g.route_over_land(goal)-g.hero.position).slide(Vector3.UP).normalized()
		if stuck>0.:
			way = way.rotated(Vector3.UP,1.3*side)
			stuck -= .05
		g.hero.position = g.land.walkable(g.hero.position,g.hero.position+way*.4)
		time += .05
		if int(time*20.)%10==0:
			if last.distance_to(g.hero.position)<1. and stuck<=0.:
				stuck = .9
				side = -side
			last = g.hero.position
	print("not reached ",goal," from ",g.hero.position," aiming ",g.route_over_land(goal))
	return false

func run():
	g = preload("res://world.tscn").instantiate()
	g.file = "user://cenere-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	await process_frame
	g.set_physics_process(false)
	var land = g.land
	var terra = land.terra
	var Cenere = Terra.Cenere
	l = g.lands
	var page = preload("res://quest_guide.gd").new()
	assert(l.PEOPLE.size()==18 and l.PEOPLE.size()==l.tasks.size())
	for list in [l.TRADES,l.HOMES,l.TASKS,l.ICONS,l.TINTS,l.ASKS,l.HINTS,l.WAITS,l.THANKS,l.LATER,l.actors]:
		assert(list.size()==18)
	assert(l.LOOKOUTS.size()==17 and l.scene.fires.size()==17 and l.scene.chests.size()==34)
	# At the beginning the gate of the abbey is shut: no way round it.
	for x in [0.,-13.,13.,-60.,200.]:
		var p := Vector3(x,terra.at(x,-36.),-36.)
		for k in 80:
			p = land.walkable(p,p+Vector3(.2,0,-.5))
		assert(p.z>-45.,str(p))
	g.land.road.rehearse(g,"cenere")
	g.refresh()
	assert(terra.Cenere.within(g.hero.position) and land.north_limit<-140.)
	# The road stays level, and the ground joins it without a step.
	for z in range(-148,-50,2):
		for x in [-14,-13,0,13,14]:
			assert(terra.at(x,z)==0.,"%d %d %f"%[x,z,terra.at(x,z)])
	# Nobody leaves the ash lands but by the road.
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for i in 60:
		var p: Vector3 = terra.on([-60.,60.,-250.,250.][i%4],-100.)
		var way := Vector3.FORWARD.rotated(Vector3.UP,rng.randf()*TAU)
		for k in 700:
			p = land.walkable(p,p+way*.7)
			assert(p.is_finite() and absf(p.x)<=Cenere.REACH+2.,str(p))
			if absf(p.x)<=13.5 and p.z>-47.:
				# Out by the gate of the abbey.
				break
			assert(p.z<=-46. and p.z>=-151.,str(p))
	for line in Cenere.TRACKS:
		for k in line.size()-1:
			for i in 30:
				var at: Vector2 = line[k].lerp(line[k+1],i/30.)
				var p := Vector3(at.x,0,at.y)
				var free: Vector3 = land.walkable(p,p)
				assert(free.slide(Vector3.UP).distance_to(p)<1.6,"blocked %s %s"%[p,free])
	# Guided from the road to every house, tower and thing to find, and back,
	# from the green lands too.
	var goals := []
	for i in range(10,14):
		goals.append(l.HOMES[i])
	for i in range(9,13):
		goals.append(l.Scene.BEACONS[i]+Vector2(0,3.4))
	for list in l.scene.cenere.POINTS:
		goals.append_array(list)
	for c in range(26,38):
		goals.append(l.CAMPS[c][0])
	for p in goals:
		g.hero.position = Vector3(0,0,-52)
		assert(walk(terra.on(p.x,p.y)),"to %s"%p)
		assert(walk(Vector3(0,0,-52)),"home from %s"%p)
	stand(Vector2(-43.6,12.))
	assert(walk(terra.on(l.HOMES[10].x,l.HOMES[10].y)))
	assert(walk(Vector3(0,0,10)))
	# With the whole game running nobody on this side is sent away and made
	# again at every step: that alone would halve the pace of a phone.
	# One newcomer at a time, and camps wake from further away than they did.
	stand(Vector2(-40,-66))
	for i in 20:
		g._physics_process(.016)
	assert(g.foes.has(7260))
	var body = g.foes[7260].actor
	for i in 10:
		g._physics_process(.016)
	assert(g.foes.has(7260) and g.foes[7260].actor==body)
	l.sweep(g)
	# Whoever burns bursts after falling: it hurts who stays, friend or foe,
	# spares who steps back, and never kills.
	# The foundry has a life of its own now: these are at the rift.
	stand(Vector2(160,-98))
	still(12)
	assert(g.foes.has(7340) and g.foes[7340].family==Foe.BURNER)
	for near_ in [true,false]:
		stand(Vector2(160,-92))
		for key in [7340,7341,7342]:
			if not g.foes.has(key):
				l.rests.erase(key)
		still(12)
		var spot: Vector3 = g.foes[7340].actor.position
		var other: Vector3 = g.foes[7341].actor.position
		g.foes[7341].actor.position = spot+Vector3(1,0,0)
		var had: int = g.remaining[7341]
		slay(7340)
		assert(l.bursts.size()==1)
		g.hero.position = spot+Vector3(1. if near_ else 5.,0,0)
		g.guard = 0.
		g.health = 9 if near_ else 100
		for i in 40:
			l.smoulder(g,.05)
		assert(l.bursts.is_empty())
		assert(g.health==1 if near_ else g.health==100,str(g.health))
		assert(g.remaining[7341]<had and g.remaining[7341]>0)
		g.foes[7341].actor.position = other
	l.sweep(g)
	# Three stones to read.
	for i in 3:
		l.take(g,10+i)
		assert(l.marks>>i*3&7==0)
		for k in 3:
			stand(l.scene.cenere.POINTS[i][k]+Vector2(1.2,.6))
			assert(l.verb(g)==["Leggi","Spegni","Raccogli"][i],"%d %d %s"%[i,k,l.verb(g)])
			assert(l.guiding(g) and g.waypoint().distance_to(g.hero.position)<2.5)
			assert(l.guide(g,page)!=null)
			g.interact()
			if i==1:
				assert(g.foes.has(7720+k*10) and g.foes[7720+k*10].family==Foe.BURNER)
				assert(not l.scene.cenere.signs[0][k].visible)
			l.sweep(g)
		assert(l.tasks[10+i]==2)
	# The caster of bells calls two of his own at half life.
	l.take(g,13)
	stand(Vector2(-289,-70))
	still(3)
	assert(g.foes.has(7300) and g.foes[7300].family==Foe.FOUNDER)
	g.foes[7300].alert = true
	g.remaining[7300] = g.foes[7300].vital/2
	still(1)
	assert(g.foes.has(7700) and g.foes.has(7701) and g.foes[7300].called)
	slay(7300)
	assert(l.tasks[13]==2)
	l.sweep(g)
	# The singer of the pit raises her own.
	stand(Vector2(-234,-100))
	still(12)
	assert(g.foes.has(7290) and g.foes.has(7291))
	g.foes[7290].root = 99.
	slay(7291)
	assert(l.calls.size()==1)
	slay(7290)
	l.sweep(g)
	for i in range(10,14):
		stand(l.HOMES[i]+Vector2(1,1))
		assert(l.verb(g)=="Parla" and l.at(g)==i,str(i))
		l.talk(g,i)
		assert(l.tasks[i]==3)
		g.close()
	for i in range(9,13):
		stand(l.Scene.BEACONS[i]+Vector2(0,3.))
		assert(l.beacon(g)==i,str(i))
		g.interact()
		l.sweep(g)
		assert(l.lit&(1<<i) and l.scene.fires[i].visible)
	for i in range(19,27):
		var p: Vector3 = l.scene.chests[i][2]
		g.hero.position = land.walkable(p+Vector3(0,0,1.6),p+Vector3(0,0,1.6))
		l.sweep(g)
		assert(l.chest(g)==i,str(i))
		g.interact()
		assert(l.opened&(1<<i),str(i))
	# One wakes by a fire on this side of the hills, or at the gate.
	assert(l.refuge(terra.on(-150,-100)).z<-120.)
	assert(l.refuge(terra.on(-150,0)).z>0.)
	l.lit = 0
	assert(l.refuge(terra.on(-150,-100)).is_equal_approx(Vector3(0,0,-48.5)))
	# Kept by a save and by an export; a save from before has nothing here.
	stand(Vector2(-150,-100))
	assert(g.save())
	var data = g.Heroes.read(g.file)
	assert(g.Heroes.where(data)=="Dune di Cenere")
	g.who = "Prova"
	assert(g.Heroes.inspect(g.Heroes.encode(g.snapshot()),g.snapshot())!=null)
	var kept: int = l.opened
	l.restore(data)
	assert(l.opened==kept and l.marks==511 and l.tasks.slice(10)==[3,3,3,3,0,0,0,0])
	data.set_value("lande","tasks",[3,3,3,3,3,3,3,3,1,0])
	data.set_value("lande","marks",511)
	l.restore(data)
	assert(l.tasks[8]==1 and l.tasks[10]==0 and l.marks==0)
	page.free()
	DirAccess.remove_absolute(g.file)
	g.free()
	await create_timer(.6).timeout
	print("PASS cenere")
	quit()
