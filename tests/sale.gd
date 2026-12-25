extends SceneTree

# The salt lands beside the Passo del Sale: shut while the wind blows, open
# through four breaches once it drops, walkable along every track, with statues
# that move only when nobody looks, and a wind one can shelter from.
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
	g.file = "user://sale-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	await process_frame
	g.set_physics_process(false)
	var land = g.land
	var terra = land.terra
	var Sale = Terra.Sale
	l = g.lands
	var page = preload("res://quest_guide.gd").new()
	assert(l.PEOPLE.size()==18 and l.PEOPLE.size()==l.tasks.size())
	for list in [l.TRADES,l.HOMES,l.TASKS,l.ICONS,l.TINTS,l.ASKS,l.HINTS,l.WAITS,l.THANKS,l.LATER,l.actors]:
		assert(list.size()==18)
	assert(l.LOOKOUTS.size()==17 and l.Scene.BEACONS.size()==17 and l.scene.fires.size()==17 and l.scene.chests.size()==34)
	assert(l.CAMPS.size()<50 and l.points().size()==l.THREES.size() and l.DEEDS.size()==l.THREES.size())
	# While the two children are lost the wind shuts every breach.
	land.road.rehearse(g,"sale")
	g.salt.complete = false
	g.refresh()
	for gate in Sale.GATES:
		var p := Vector3(0,0,gate.y)
		for k in 80:
			p = land.walkable(p,p+Vector3(gate.x*.5,0,0))
		assert(absf(p.x)<=13.01 and g.salt.wind.visible,str(p))
	g.salt.complete = true
	g.refresh()
	assert(not g.salt.wind.visible)
	for gate in Sale.GATES:
		var p := Vector3(0,0,gate.y)
		for k in 70:
			p = land.walkable(p,p+Vector3(gate.x*.5,0,0))
		assert(absf(p.x)>28.,str(p))
	# Nowhere else through the cliffs, and never into the green lands.
	for z in [126.,146.,152.,172.,180.]:
		var p := Vector3(12.,0,z)
		for k in 40:
			p = land.walkable(p,p+Vector3(.5,0,0))
		assert(absf(p.x)<=13.01,str(p))
	for z in range(120,190,2):
		for x in [-14,-13,0,13,14]:
			assert(terra.at(x,z)==0.,"%d %d %f"%[x,z,terra.at(x,z)])
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for i in 60:
		var p: Vector3 = terra.on([-60.,60.,-250.,250.][i%4],158.)
		var way := Vector3.FORWARD.rotated(Vector3.UP,rng.randf()*TAU)
		for k in 700:
			p = land.walkable(p,p+way*.7)
			assert(p.is_finite() and absf(p.x)<=Sale.REACH+2.,str(p))
			if absf(p.x)<=13.5:
				break
			assert(p.z>=127. and p.z<=189.,str(p))
	for line in Sale.TRACKS:
		for k in line.size()-1:
			for i in 30:
				var at: Vector2 = line[k].lerp(line[k+1],i/30.)
				var p := Vector3(at.x,0,at.y)
				var free: Vector3 = land.walkable(p,p)
				assert(free.slide(Vector3.UP).distance_to(p)<1.6,"blocked %s %s"%[p,free])
	# Guided from the road to every house, tower and thing to find, and back.
	var goals := []
	for i in range(14,18):
		goals.append(l.HOMES[i])
	for i in range(13,17):
		goals.append(l.Scene.BEACONS[i]+Vector2(0,-3.4))
	for list in l.scene.sale.POINTS:
		goals.append_array(list)
	for c in range(38,l.CAMPS.size()):
		goals.append(l.CAMPS[c][0])
	for p in goals:
		g.hero.position = Vector3(0,0,150)
		assert(walk(terra.on(p.x,p.y)),"to %s"%p)
		assert(walk(Vector3(0,0,150)),"home from %s"%p)
	stand(Vector2(43.6,12.))
	assert(walk(terra.on(l.HOMES[14].x,l.HOMES[14].y)))
	assert(walk(Vector3(0,0,80)))
	# One newcomer at a time, and none of them made anew at every step.
	stand(Vector2(-78,145))
	still(1)
	assert(g.foes.has(7380) and not g.foes.has(7381))
	still(1)
	assert(g.foes.has(7381) and g.foes[7380].family==Foe.SALT and g.foes[7380].crust)
	var body = g.foes[7380].actor
	for i in 10:
		g._physics_process(.016)
	assert(g.foes[7380].actor==body)
	# A statue stands still under the eyes and walks behind the back.
	var one = g.foes[7380]
	l.rests[7381] = 99.
	land.road.remove(g,7381)
	one.actor.position = terra.on(-78,166)
	one.alert = true
	stand(Vector2(-78,158))
	g.yaw = PI
	var was: Vector3 = one.actor.position
	still(20)
	assert(one.actor.position.is_equal_approx(was))
	g.yaw = 0.
	still(20)
	assert(one.actor.position.distance_to(was)>1.)
	# The crust turns the blade; Echo breaks it.
	assert(g.sea.struck(g,7380,false,{"finisher":false},50)==10 and one.crust)
	assert(g.sea.struck(g,7380,true,{"finisher":false},50)==25 and not one.crust)
	assert(g.sea.struck(g,7380,false,{"finisher":false},50)==50)
	slay(7380)
	l.sweep(g)
	# Wind: heard first, pushes in the open, not behind a rock, and passes.
	stand(Vector2(-129,160.6))
	l.gale = 2.5
	still(4)
	assert(l.told and l.gust==0.)
	still(76)
	var from: Vector3 = g.hero.position
	assert(l.gust>.9)
	still(10)
	assert(g.hero.position.distance_to(from)>.3 and not l.sheltered(g.hero.position))
	assert(l.storm.size()==3 and l.storm[0].visible)
	assert(l.sheltered(terra.on(-117.4,171.6)))
	still(120)
	assert(l.gust==0.)
	stand(Vector2(0,150))
	still(2)
	assert(not l.storm[0].visible)
	# Three sluices, three people, three bones.
	for i in [14,15,16]:
		l.take(g,i)
		var slot: int = l.THREES.find(i)
		assert(l.marks>>slot*3&7==0)
		for k in 3:
			var p: Vector2 = l.points()[slot][k]
			stand(p+Vector2(1.2,.6))
			assert(l.verb(g)==["Alza","Libera","Raccogli"][i-14],"%d %d %s"%[i,k,l.verb(g)])
			assert(l.scene.sale.signs[i-14][k].visible)
			assert(l.guiding(g) and g.waypoint().distance_to(g.hero.position)<2.5)
			assert(l.guide(g,page)!=null)
			g.interact()
			assert(not l.scene.sale.signs[i-14][k].visible or l.tasks[i]==2)
			assert(g.foes.has(7810)==(i==15 and k==1))
			l.sweep(g)
		assert(l.tasks[i]==2)
	assert(l.tasks[10]==0 and l.marks&511==0)
	# The bride wakes two guests when half of her is gone.
	l.take(g,17)
	stand(Vector2(-289,166))
	assert(l.guide(g,page)!=null)
	still(4)
	assert(g.foes.has(7420) and g.foes[7420].family==Foe.TURNED and g.foes[7420].crust)
	g.foes[7420].alert = true
	g.remaining[7420] = g.foes[7420].vital/2
	still(1)
	assert(g.foes.has(7800) and g.foes.has(7801) and g.foes[7420].called)
	slay(7420)
	assert(l.tasks[17]==2)
	l.sweep(g)
	for i in range(14,18):
		stand(l.HOMES[i]+Vector2(1,1))
		assert(l.verb(g)=="Parla" and l.at(g)==i,str(i))
		l.talk(g,i)
		assert(l.tasks[i]==3)
		g.close()
	for i in range(13,17):
		stand(l.Scene.BEACONS[i]+Vector2(0,-3.))
		assert(l.beacon(g)==i,str(i))
		g.interact()
		l.sweep(g)
		assert(l.lit&(1<<i) and l.scene.fires[i].visible)
	for i in range(27,34):
		var p: Vector3 = l.scene.chests[i][2]
		g.hero.position = land.walkable(p+Vector3(0,0,1.6),p+Vector3(0,0,1.6))
		l.sweep(g)
		assert(l.chest(g)==i,str(i))
		g.interact()
		assert(l.opened&(1<<i),str(i))
	# One wakes by a fire on this side of the hills, or on the road of the pass.
	assert(l.refuge(terra.on(-160,150)).z>170.)
	assert(l.refuge(terra.on(-150,100)).z<20.)
	l.lit = 0
	assert(l.refuge(terra.on(-160,150)).is_equal_approx(Vector3(0,0,124)))
	# Kept by a save and by an export; a save from before has nothing here.
	stand(Vector2(-160,150))
	assert(g.save())
	var data = g.Heroes.read(g.file)
	assert(g.Heroes.where(data)=="Saline di Ponente")
	g.who = "Prova"
	assert(g.Heroes.inspect(g.Heroes.encode(g.snapshot()),g.snapshot())!=null)
	var kept: int = l.opened
	l.restore(data)
	assert(l.opened==kept and l.marks>>9==511 and l.tasks.slice(14)==[3,3,3,3])
	data.set_value("lande","tasks",[3,3,3,3,3,3,3,3,3,3,1,0,3,3])
	data.set_value("lande","marks",1)
	l.restore(data)
	assert(l.tasks[10]==1 and l.tasks[14]==0 and l.marks==1|7<<6,str(l.marks))
	page.free()
	DirAccess.remove_absolute(g.file)
	g.free()
	await create_timer(.6).timeout
	print("PASS sale")
	quit()
