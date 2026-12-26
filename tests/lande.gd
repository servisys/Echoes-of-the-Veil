extends SceneTree

# The open lands: old journeys load where they were, the ground holds the
# hero, tracks and crossings can be walked, camps, errands, towers and chests
# work and are kept.
const Terra = preload("res://lande_terra.gd")
const Foe = preload("res://branco.gd")
var g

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

# Follows the arrow of the route; sideways for a while when something is there.
func walk(goal: Vector3,limit:=150.) -> bool:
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
	print("not reached ",goal," from ",g.hero.position)
	return false

# A phone offers the key of an errand only where the key does something.
func honest(i: int):
	g.lands.follow(g,i)
	var goal: Vector3 = g.lands.target(g)
	for d in 17:
		g.hero.position = g.land.terra.on(goal.x+d*.5,goal.z)
		g.quest.describe(g)
		g.speaker.follow(g)
		assert(g.deck.offered(KEY_E)==(g.lands.verb(g)!=""),"%d at %.1f"%[i,d*.5])

func run():
	g = preload("res://world.tscn").instantiate()
	g.file = "user://lande-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	await process_frame
	g.set_physics_process(false)
	var land = g.land
	var terra = land.terra
	var l = g.lands
	# The road is level and keeps its places; the ridge keeps its height.
	for z in range(-38,114,3):
		for x in [-13,0,13]:
			assert(terra.at(x,z)==0.)
	assert(land.walkable(Vector3(13,0,39),Vector3(14,0,39)).x==13.)
	assert(land.walkable(Vector3(14,1,50),Vector3(15,1,50)).y>.4)
	assert(land.walkable(Vector3(-13,0,31),Vector3(-14,0,31)).z<25.6)
	# Nobody leaves the lands, and nobody walks on the river.
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	var steepest := 0.
	for i in 90:
		var p := Vector3([-30.,30.][i%2],0,[0.,90.][i/2%2]) if i<60 else Terra.Monte.line[(i-60)*12+6]
		var way := Vector3.FORWARD.rotated(Vector3.UP,rng.randf()*TAU)
		for k in 500:
			var from := p
			p = land.walkable(p,p+way*.7)
			if p.x<Terra.Monte.EDGE and from.distance_to(p)>.1:
				# Rock is climbed by the paths, never straight up.
				steepest = maxf(steepest,(p.y-from.y)/maxf(.1,p.slide(Vector3.UP).distance_to(from.slide(Vector3.UP))))
			assert(p.is_finite() and p.x>= -606. and p.x<=Terra.REACH+3. and p.z>=-39.1 and p.z<=118.1,str(p))
			if absf(p.x)>13. and p.x>Terra.Monte.POOL and not land.Ridge.upon(p) and absf(p.z-Terra.river(p.x))<5.:
				assert(Terra.CROSSINGS.any(func(c): return absf(p.x-c.x)<c.y+.5),str(p))
	print("steepest climb ",steepest)
	# Both ways up the mountain are free from end to end.
	for path in [Terra.Monte.line,Terra.Monte.stairs]:
		for p in path:
			var free: Vector3 = land.walkable(p,p)
			assert(free.slide(Vector3.UP).distance_to(p.slide(Vector3.UP))<1.2 and not terra.sheer(p.x,p.z),"blocked %s %s"%[p,free])
	# Every track is dry and free from end to end.
	for line in Terra.TRACKS:
		for k in line.size()-1:
			for i in 30:
				var at: Vector2 = line[k].lerp(line[k+1],i/30.)
				var p := Vector3(at.x,0,at.y)
				var free: Vector3 = land.walkable(p,p)
				assert(free.slide(Vector3.UP).distance_to(p)<1.6,"blocked %s %s"%[p,free])
	# Guided from the village to every house, tower and camp, and home again.
	var goals := []
	for p in l.HOMES.slice(0,10)+[l.BELL,Vector2(-104,-12),Vector2(112,-8),Vector2(102,88)]:
		goals.append(p)
	for b in l.Scene.BEACONS.slice(0,9):
		goals.append(b+Vector2(0,3.4))
	for spec in l.TRAIL+l.STRAYS+l.Scene.LANTERNS+[Vector2(-248,-13),Vector2(262,-9),Vector2(236,86),Vector2(284,68)]:
		goals.append(spec)
	for spec in l.scene.monte.CAIRNS+[l.CAMPS[l.MINERS][0],l.scene.monte.FROZEN,l.scene.monte.VIEWPOINT]:
		goals.append(spec)
	for p in goals:
		g.hero.position = Vector3(0,0,10)
		assert(walk(terra.on(p.x,p.y),260.),"to %s"%p)
		assert(walk(Vector3(0,0,10),260.),"home from %s"%p)
	# A journey from before the lands: no section, same place.
	g.hero.position = Vector3(5,0,72)
	assert(g.save())
	var old = g.Heroes.read(g.file)
	old.erase_section("lande")
	l.restore(old)
	assert(l.lit==0 and l.opened==0 and l.tasks.size()==18 and l.tasks.all(func(t): return t==0) and l.tracked==-1)
	assert(land.walkable(Vector3(5,0,72),Vector3(5,0,72)).is_equal_approx(Vector3(5,0,72)))
	# Wolves: a ring, one bite at a time, and flight without their leader.
	g.stage = 1
	g.remaining = g.wave()
	g.spawn()
	stand(Vector2(-46,4))
	assert(l.verb(g)=="Parla" or l.at(g)<0)
	stand(l.HOMES[0]+Vector2(1,1))
	g.interact()
	assert(g.panel.name=="Tale")
	l.take(g,0)
	assert(l.tasks[0]==1 and l.guiding(g) and g.waypoint().x<-90.)
	stand(Vector2(-90,-9))
	still(4)
	assert(g.foes.has(7000) and g.foes[7000].family==Foe.ALPHA)
	var biting := 0
	for i in 160:
		still(1)
		var turns: int = g.foes.values().filter(func(f): return f is Foe and f.turn).size()
		biting = maxi(biting,turns)
		assert(turns<=1)
	assert(biting==1)
	slay(7000)
	assert(l.tasks[0]==2 and g.foes[7001].fled and g.wardens()==3)
	still(180)
	assert(not g.foes.has(7001) and l.rests[7001]>0.)
	stand(l.HOMES[0]+Vector2(1,1))
	still(1)
	l.talk(g,0)
	assert(l.tasks[0]==3)
	g.close()
	# Toll men take crowns; whoever is caught gives them back.
	stand(Vector2(112,-8))
	g.satchel.coins = 50
	still(4)
	var thief = g.foes[7031]
	thief.alert = true
	for i in 400:
		if thief.fled:
			break
		g.guard = 0.
		thief.actor.position = g.hero.position+Vector3(1.2,0,0)
		still(1)
	assert(thief.fled and thief.purse==12 and g.satchel.coins<=38)
	var left: int = g.satchel.coins
	slay(7031)
	assert(g.satchel.coins>=left+12)
	# Three sacks.
	l.sweep(g)
	l.take(g,1)
	for p in l.SACKS:
		stand(p)
		assert(l.verb(g)=="Prendi")
		g.interact()
	assert(l.tasks[1]==2)
	# The drowned wait in the mud until somebody comes near.
	stand(Vector2(-97,84))
	still(3)
	assert(not g.foes.has(7050))
	stand(Vector2(-97,77))
	still(1)
	assert(g.foes.has(7050) and g.foes[7050].rising>0.)
	still(30)
	assert(g.foes[7050].actor.look.position.y==0.)
	l.sweep(g)
	l.take(g,2)
	stand(l.BELL+Vector2(1,0))
	for i in 3:
		assert(l.verb(g)=="Suona")
		g.interact()
		for key in g.foes.keys():
			if key>=l.WAVES:
				slay(key)
	assert(l.tasks[2]==2)
	# She calls them back, and stops with her.
	l.sweep(g)
	l.take(g,3)
	stand(Vector2(102,84))
	still(3)
	assert(g.foes.has(7080) and g.foes.has(7081))
	g.foes[7080].root = 99.
	slay(7081)
	for i in 110:
		g.foes[7080].root = 99.
		still(1)
	assert(g.foes.has(7081) and g.foes[7081].has_meta("raised"))
	slay(7081)
	assert(l.calls.is_empty())
	slay(7080)
	assert(l.tasks[3]==2)
	l.sweep(g)
	# The far lands: a trail, three sheep, three lanterns, four stones.
	l.take(g,4)
	for p in l.TRAIL:
		stand(p)
		assert(l.verb(g)=="Osserva",str(p))
		g.interact()
		l.sweep(g)
	assert(l.tasks[4]==2)
	l.take(g,5)
	for p in l.STRAYS:
		stand(p+Vector2(1,0))
		assert(l.verb(g)=="Richiama",str(p))
		g.interact()
		l.sweep(g)
	assert(l.tasks[5]==2 and l.flocks[2].position.x<210.)
	l.take(g,6)
	stand(l.Scene.LANTERNS[0]+Vector2(1.5,0))
	assert(l.verb(g)=="Accendi")
	g.interact()
	assert(l.burning==1 and g.waypoint().is_finite())
	l.drip(g,99.)
	assert(l.burning==0)
	for p in l.Scene.LANTERNS:
		stand(p+Vector2(1.5,0))
		g.interact()
		l.sweep(g)
	assert(l.tasks[6]==2)
	l.take(g,7)
	honest(7)
	stand(l.Scene.tomb(1)+Vector2(0,1.2))
	assert(l.verb(g)=="Tocca")
	g.interact()
	assert(l.names==0 and g.foes.has(l.UNREST))
	slay(l.UNREST)
	slay(l.UNREST+1)
	for i in l.ORDER:
		stand(l.Scene.tomb(i)+Vector2(0,1.2))
		g.interact()
	assert(l.tasks[7]==2)
	# The mountain: heaps of stones to put up again, a lamp to win back.
	l.take(g,8)
	honest(8)
	for i in 3:
		var p: Vector2 = l.scene.monte.CAIRNS[i]
		stand(p+Vector2(1.4,0))
		assert(l.verb(g)=="Rialza",str(i))
		g.interact()
		assert(l.scene.monte.cairns[i][1].visible and not l.scene.monte.cairns[i][0].visible)
		l.sweep(g)
	assert(l.tasks[8]==2)
	l.take(g,9)
	stand(l.CAMPS[l.MINERS][0]+Vector2(6,0))
	still(3)
	assert(g.foes.has(7230))
	slay(7230)
	assert(l.tasks[9]==2)
	l.sweep(g)
	# A rock comes down: who stands still is hit once, who steps aside is not.
	for aside in [false,true]:
		l.slides[0] = 0.
		g.hero.position = Terra.Monte.line[55]
		g.health = 100
		g.guard = 0.
		var low := 100
		for i in 300:
			l.tumble(g,.05)
			low = mini(low,g.health)
			g.health = 100
			if aside and i==4:
				g.hero.position += (Terra.Monte.line[56]-Terra.Monte.line[55]).cross(Vector3.UP).normalized()*3.
		assert(l.falling<0 and (low==100)==aside,"%s %s %s"%[aside,low,l.falling])
	# The story counts only its own guardians.
	assert(g.wardens()==3 and g.stage==1)
	# Towers, chests, the ring of stones.
	for i in 9:
		stand(l.Scene.BEACONS[i]+Vector2(0,3.))
		assert(l.beacon(g)==i,str(i))
		g.interact()
		assert(l.lit&(1<<i) and l.scene.fires[i].visible)
	assert(l.refuge(terra.on(-140,30)).x<-100.)
	for i in 19:
		var p: Vector3 = l.scene.chests[i][2]
		g.hero.position = land.walkable(p+Vector3(0,0,1.6),p+Vector3(0,0,1.6))
		l.sweep(g)
		assert(l.chest(g)==i,str(i))
		if i==3:
			g.interact()
			assert(not l.opened&8)
			stand(l.Scene.CIRCLE+Vector2(2,2))
			l.listen(g)
			g.hero.position = land.walkable(p+Vector3(0,0,1.6),p+Vector3(0,0,1.6))
		g.interact()
		assert(l.opened&(1<<i),str(i))
	for id in g.loot.FINDS.size():
		if g.loot.owned[id]:
			assert(g.loot.FINDS[id][2]<=2)
	# Kept by a save, by an export and by nobody who writes nonsense.
	stand(Vector2(-150,96))
	assert(g.save())
	var data = g.Heroes.read(g.file)
	var tasks: Array = l.tasks.duplicate()
	l.restore(data)
	assert(l.lit==511 and l.opened==524287 and l.cairns==7 and l.tasks==tasks)
	assert(not data.get_value("battle","remaining").keys().any(func(k): return k>=1000))
	assert(g.Heroes.where(data)=="Acquitrini")
	g.who = "Prova"
	var out = g.Heroes.inspect(g.Heroes.encode(g.snapshot()),g.snapshot())
	assert(out!=null and out.get_value("hero","position").distance_to(g.hero.position)<.1 and out.get_value("lande","lit")==511)
	# Four errands, from before the far lands.
	data.set_value("lande","tasks",[3,1,0,2])
	l.restore(data)
	assert(l.tasks==[3,1,0,2,0,0,0,0,0,0,0,0,0,0,0,0,0,0])
	for bad in [[1],["x",2,3,4],7,null]:
		data.set_value("lande","tasks",bad)
		data.set_value("lande","lit",-4)
		data.set_value("lande","tracked",bad)
		l.restore(data)
		assert(l.lit==0 and l.tracked==-1)
	# Beyond the Veil there is nobody.
	g.spirit = true
	g.refresh()
	assert(l.verb(g)=="" and not l.actors[0].visible)
	DirAccess.remove_absolute(g.file)
	g.free()
	await create_timer(.6).timeout
	print("PASS lande")
	quit()
