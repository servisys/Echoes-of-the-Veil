extends SceneTree

# The shore beyond the salt arch, from the first crossing to the lighthouse.
const Scene = preload("res://mare_scena.gd")
const Husk = preload("res://husk.gd")

func _initialize():
	run.call_deferred()

func start(file):
	var g = preload("res://world.tscn").instantiate()
	g.file = file
	root.add_child(g)
	g.set_physics_process(false)
	return g

func step(g,seconds: float,safe:=true):
	for i in int(seconds*30):
		if safe:
			g.guard = 1.
		g._physics_process(1./30.)

func press(g,label: String):
	for b in g.panel.find_children("*","Button",true,false):
		if b.get_meta("answer","")==label or label in b.text or b.find_children("*","Label",true,false).any(func(l): return label in l.text):
			b.pressed.emit()
			return
	assert(false,label)

func slay(g,key: int):
	g.battle_bar.clear()
	g.cancel_motion()
	g.strike = 0.
	g.echo = 0.
	g.remaining[key] = 1
	g.hero.position = g.land.walkable(g.foes[key].actor.position,g.foes[key].actor.position+Vector3(0,0,1.5))
	g.attack(false)
	g.impact.advance(g,.72)

func look(g,at: Vector3,toward: Vector3):
	g.hero.position = at
	var way := toward-at
	g.yaw = atan2(-way.x,-way.z)
	g.hero.rotation.y = g.yaw
	g.view()

func run():
	var file := "user://mare-%d.cfg"%Time.get_ticks_usec()
	var g = start(file)
	var s = g.sea
	assert(not s.open(g) and s.verb(g)=="" and not s.guiding(g))
	g.land.road.rehearse(g,"mare")
	g.refresh()
	assert(s.open(g) and s.guiding(g) and g.waypoint()==s.PASS)
	g.hero.position = s.PASS
	g.view()
	assert("Oltrepassa" in g.buttons[KEY_E].text)
	g.interact()
	press(g,"Attraversa l’arco")
	assert(s.within(g.hero.position) and s.step==s.LAMPS)
	step(g,.1)
	assert(s.scene.stage.visible and s.tullio)
	# Every place can be reached and nothing leads out of the pan.
	for at in [Scene.TULLIO+Vector3(1.4,0,.4),Scene.FOOT,Scene.ARENA,Scene.RIBS,Scene.GATE+Vector3(0,0,2),Scene.LAMPS[0]+Vector3(0,0,1.4),Scene.LAMPS[1]+Vector3(0,0,1.4),Scene.LAMPS[2]+Vector3(0,0,1.4)]:
		assert((s.C+at).distance_to(s.hold(s.C+at))<.05,str(at))
	for i in 40:
		var far: Vector3 = s.hold(s.C+Vector3(sin(i*.157),0,cos(i*.157))*90.)-s.C
		assert(absf(far.x)<=Scene.shore(far.z)+.01 and absf(far.z)<58.)
	# The way from the arch to the gate is open for someone who walks straight.
	g.hero.position = s.LAND
	for goal in [Scene.RIBS+Vector3(0,0,10),Scene.RIBS,Scene.RIBS-Vector3(0,0,10),Scene.ARENA,Scene.GATE+Vector3(0,0,2)]:
		for i in 900:
			var way: Vector3 = s.C+goal-g.hero.position
			if way.length()<.4:
				break
			g.hero.position = g.land.walkable(g.hero.position,g.hero.position+way.limit_length(.1))
		assert(g.hero.position.distance_to(s.C+goal)<.5,str(goal))
	s.clear(g)
	g.hero.position = s.C+Scene.TULLIO+Vector3(1.4,0,.4)
	g.interact()
	press(g,"Riprendi il cammino")
	assert(s.greeted)
	# ------------------------------------------ a statue under one's eyes
	var spot: Vector3 = s.C+Scene.LAMPS[0]+Vector3(-7,0,3)
	look(g,spot,s.C+Scene.LAMPS[0])
	step(g,.1)
	var key: int = s.FIRST
	var f = g.foes[key]
	assert(f.kind==Husk.STATUE and f.crust and g.gore.bleeds(f.actor)==false)
	f.actor.position = s.hold(s.C+Vector3(3,0,24))
	f.post = f.actor.position
	for other in [key+1,key+2]:
		g.land.road.remove(g,other)
		s.rests[other] = 99.
	look(g,f.actor.position+Vector3(0,0,7),f.actor.position)
	var before: Vector3 = f.actor.position
	f.alert = true
	step(g,1.)
	assert(s.watched(g,f.actor.position) and f.actor.position.distance_to(before)<.001)
	look(g,g.hero.position,g.hero.position*2.-f.actor.position)
	step(g,1.)
	assert(not s.watched(g,f.actor.position) and f.actor.position.distance_to(before)>1.)
	# The blade slips on the salt, the Echo opens it.
	var full: int = g.remaining[key]
	assert(s.struck(g,key,false,{"finisher":false,"counter":false},50)==10 and f.crust)
	assert(s.struck(g,key,true,{"finisher":false,"counter":false},50)==25 and not f.crust)
	assert(g.gore.bleeds(f.actor))
	assert( g.remaining[key]==full)
	s.clear(g)
	# ------------------------------------------------- the harpoon
	g.hero.position = s.C+Vector3(-3,0,26)
	step(g,.05)
	s.clear(g)
	var h = s.foe(g,s.FIRST+10,Husk.HARPOONER,Vector3(-3,0,18))
	h.prepare(g.hero.position)
	assert(h.fan and h.edge>.9 and h.contains(g.hero.position) and not h.contains(g.hero.position+Vector3(2.4,0,0)))
	var gap: float = h.actor.position.distance_to(g.hero.position)
	g.health = 100
	g.guard = 0.
	step(g,1.6,false)
	assert(g.health<100 and h.actor.position.distance_to(g.hero.position)<gap-3.)
	g.health = 100
	s.clear(g)
	# ------------------------------------------------------- the lanterns
	for i in 3:
		g.hero.position = s.hold(s.C+Scene.LAMPS[i]+Vector3(0,0,1.9))
		step(g,.1)
		var guards: Array = g.foes.keys().filter(func(k): return k>=s.FIRST+i*10 and k<s.FIRST+i*10+3)
		assert(guards.size()==3)
		s.interact(g,false)
		assert(not s.lit&(1<<i))
		for k in guards:
			slay(g,k)
		g.hero.position = s.hold(s.C+Scene.LAMPS[i]+Vector3(0,0,1.9))
		assert(s.verb(g)=="Accendi")
		g.interact()
		assert(s.lit&(1<<i) and s.scene.flames[i].visible)
	assert(s.step==s.DUEL)
	g.save()
	g.free()
	g = start(file)
	s = g.sea
	assert(s.step==s.DUEL and s.lit==7 and s.within(g.hero.position))
	# ------------------------------------------------------- the boatswain
	look(g,s.C+Scene.ARENA+Vector3(0,0,4),s.C+Scene.ARENA)
	step(g,.1)
	assert(g.foes.has(s.BOSUN))
	g.remaining[s.BOSUN] = 300
	step(g,.1)
	assert(g.foes[s.BOSUN].called and g.foes.has(s.HELPER) and g.foes[s.HELPER].crust)
	step(g,6.)
	slay(g,s.BOSUN)
	assert(s.step==s.WAKE and not g.foes.has(s.HELPER))
	# Falling here brings back to the arch, and the spirit stays by the sea.
	s.clear(g)
	g.passage.begin(g,s.LAND)
	g.refresh()
	step(g,.2)
	assert(g.spirit and s.within(g.hero.position) and not g.cloister.inside(g))
	g.interact(true)
	assert(not g.spirit and s.within(g.hero.position))
	g.hero.position = s.C+Scene.FOOT
	assert(s.verb(g)=="Accendi")
	g.interact()
	press(g,"Accendi il faro")
	assert(s.step==s.DONE and s.scene.beacon.visible)
	press(g,"Continua")
	g.hero.position = s.C+Scene.GATE+Vector3(0,0,1.5)
	g.interact()
	press(g,"Riprendi il cammino")
	g.hero.position = s.LAND
	g.interact()
	step(g,.1)
	assert(g.hero.position.distance_to(s.PASS)<4. and not s.scene.stage.visible and not s.guiding(g))
	assert(is_equal_approx(g.land.atmosphere.fog_density,g.land.HAZE))
	g.save()
	g.free()
	g = start(file)
	assert(g.sea.step==g.sea.DONE)
	g.free()
	DirAccess.remove_absolute(file)
	await create_timer(1.4).timeout
	print("PASS mare")
	quit()
