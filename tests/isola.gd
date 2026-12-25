extends SceneTree

# The island of the Six, from the boat to the answer given to the seventh.
const Scene = preload("res://isola_scena.gd")

func _initialize():
	run.call_deferred()

func start(file):
	var g = preload("res://world.tscn").instantiate()
	g.file = file
	root.add_child(g)
	g.set_physics_process(false)
	return g

func step(g,seconds: float):
	for i in int(seconds*30):
		g.guard = 1.
		g._physics_process(1./30.)

func press(g,label: String):
	for b in g.panel.find_children("*","Button",true,false):
		if b.get_meta("answer","")==label or label in b.text or b.find_children("*","Label",true,false).any(func(l): return label in l.text):
			b.pressed.emit()
			return
	assert(false,label)

func slay(g,key: int,special:=false):
	g.battle_bar.clear()
	g.cancel_motion()
	g.strike = 0.
	g.echo = 0.
	g.remaining[key] = 1
	g.hero.position = g.land.walkable(g.foes[key].actor.position,g.foes[key].actor.position+Vector3(0,0,1.5))
	g.attack(special)
	g.impact.advance(g,.72)

func run():
	var file := "user://isola-%d.cfg"%Time.get_ticks_usec()
	var g = start(file)
	var s = g.isle
	# Closed until the bell has been answered.
	assert(not s.open(g) and s.verb(g)=="" and not s.guiding(g))
	g.stage = 3
	g.phase = 4
	g.path.renown = 12
	g.path.job = 0
	g.refresh()
	assert(s.open(g) and s.skiff.visible)
	assert(s.BOAT.distance_to(g.land.walkable(s.BOAT,s.BOAT))<.05)
	s.track(g)
	assert(s.tracked and g.waypoint()==s.BOAT)
	g.hero.position = s.BOAT
	g.view()
	assert("Salpa" in g.buttons[KEY_E].text)
	g.interact()
	press(g,"Sali sulla barca")
	assert(g.ride.mode==g.ride.BOAT and not s.within(g.hero.position))
	g.ride.finish(g)
	assert(s.within(g.hero.position) and s.step==s.BELLS)
	step(g,.1)
	assert(s.scene.stage.visible and s.nives)
	# Every place can be reached and nothing leads into the water.
	for at in [Scene.PIER,Scene.NIVES+Vector3(1.6,0,0),Scene.RING,Scene.GRAVE+Vector3(0,0,2.2),Scene.BELLS[0]+Vector3(1.6,0,0),Scene.BELLS[1]+Vector3(-1.6,0,0),Scene.BELLS[2]+Vector3(1.6,0,0)]:
		assert((s.C+at).distance_to(s.hold(s.C+at))<.05,str(at))
	for i in 40:
		var far: Vector3 = s.hold(s.C+Vector3(sin(i*.157),0,cos(i*.157))*80.)-s.C
		assert(far.length()<34.)
	g.hero.position = s.C+Scene.NIVES+Vector3(1.6,0,0)
	g.interact()
	press(g,"Riprendi il cammino")
	# ------------------------------------------------------------ the bells
	for i in 3:
		g.hero.position = s.hold(s.C+Scene.BELLS[i]+Vector3(0,0,2.))
		step(g,.1)
		var guards: Array = g.foes.keys()
		assert(guards.size()==3)
		s.interact(g,false)
		assert(not (s.rung>>i)&1)
		for key in guards:
			slay(g,key)
		assert(g.foes.is_empty())
		g.hero.position = s.hold(s.C+Scene.BELLS[i]+Vector3(0,0,2.))
		g.interact()
		assert((s.rung>>i)&1)
	assert(s.step==s.STONE)
	# ----------------------------------------------- one lesson for each trade
	for job in 6:
		s.clear(g)
		s.step = s.STONE
		g.path.job = job
		g.path.hybrid = false
		g.path.taught = false
		g.health = 100
		g.refresh()
		g.hero.position = s.C+Scene.seat(job).lerp(Scene.RING,.3)
		assert(s.verb(g)=="Ascolta",str(job))
		g.interact()
		press(g,"Accetta la prova")
		assert(s.step==s.LESSON)
		for n in s.NEED[job]:
			for wait_ in 90:
				if g.foes.size()>1:
					break
				step(g,.1)
			assert(s.tally==n)
			var key: int = g.foes.keys().filter(func(k): return k>=s.PUPIL)[0]
			if job==2:
				g.riposte = 0.
				step(g,.05)
				g.riposte = 2.5
				step(g,.05)
			elif job==1:
				g.remaining[key] = 9999
				g.foes[key].vital = 9999
				g.battle_bar.clear()
				g.cancel_motion()
				g.echo = 0.
				g.foes[key].actor.position = s.C+Scene.RING+Vector3(0,0,-1.5)
				for other in g.foes.keys():
					if other!=key:
						g.land.road.remove(g,other)
				g.hero.position = s.C+Scene.RING
				g.attack(true)
				g.impact.advance(g,.72)
			else:
				if job==5:
					g.health = 50
				if job==3:
					g.foes[key].root = 2.
				slay(g,key,job==4)
			assert(s.tally==n+1 or s.step==s.DUEL,"%d %d"%[job,n])
		assert(s.step==s.DUEL and g.foes.is_empty())
		g.hero.position = s.C+Scene.RING+Vector3(0,0,3)
		step(g,3.)
		assert(g.foes.has(s.MASTER+job))
		# The whole series of blows, then the end of it.
		for i in 6:
			g.foes[s.MASTER+job].prepare(g.hero.position)
			assert(g.foes[s.MASTER+job].cue()!="" and g.foes[s.MASTER+job].wind>0.)
		slay(g,s.MASTER+job)
		assert(s.step==s.CHOICE)
		g.hero.position = s.C+Scene.seat(job).lerp(Scene.RING,.3)
		g.interact()
		if job<5:
			press(g,"Lascia che riposi")
			assert(not g.path.taught)
			# He can still be asked later.
			g.interact()
			assert(g.panel)
			g.close()
		else:
			press(g,"Impara il suo mestiere")
			assert(g.path.taught and g.path.hybrid)
		assert(s.step==s.GRAVE)
	g.menu(true)
	g.close()
	# ------------------------------------------------------ a fall and a reload
	g.hero.position = s.C+Scene.GRAVE+Vector3(0,0,2.4)
	step(g,.1)
	g.interact()
	press(g,"Tocca il nome")
	step(g,2.)
	assert(s.step==s.SEVENTH and g.foes.has(s.OTHER))
	var twin = g.foes[s.OTHER]
	var seen := {}
	for i in 24:
		seen[twin.school] = true
		twin.prepare(g.hero.position)
		twin.sequence = 0 if twin.sequence>=twin.SCHOOLS[twin.school].size() else twin.sequence
		if twin.sequence==0:
			twin.school = (twin.school+1)%6
	assert(seen.size()==6)
	twin.stagger()
	g.guard = 0.
	g.health = 1
	twin.center = g.hero.position
	twin.radius = 3.
	twin.inner = 0.
	twin.fan = false
	twin.root = 0.
	twin.wind = .01
	twin.duration = 1.
	g.enemies(.02)
	assert(g.spirit and g.passage.walking and g.hero.position==s.LAND)
	# The spirit walks on the island, not somewhere else.
	step(g,.2)
	assert(s.within(g.hero.position) and not g.cloister.inside(g))
	g.interact(true)
	assert(not g.spirit and s.step==s.GRAVE and g.foes.is_empty() and s.within(g.hero.position))
	g.save()
	g.free()
	g = start(file)
	s = g.isle
	assert(s.step==s.GRAVE and s.rung==7 and g.path.taught and g.path.hybrid and s.within(g.hero.position))
	step(g,.1)
	assert(s.scene.stage.visible)
	# --------------------------------------------------------- the answer
	g.hero.position = s.C+Scene.GRAVE+Vector3(0,0,2.4)
	g.interact()
	press(g,"Tocca il nome")
	step(g,2.)
	g.remaining[s.OTHER] = 300
	step(g,.1)
	assert(g.foes[s.OTHER].called)
	slay(g,s.OTHER)
	assert(s.step==s.MERCY)
	g.hero.position = s.C+Scene.GRAVE+Vector3(0,0,2.4)
	g.interact()
	press(g,"Accoglilo")
	assert(s.step==s.DONE and s.mercy==1)
	g.health = 0
	assert(s.breath(g) and g.health==1 and not s.breath(g))
	g.save()
	g.free()
	g = start(file)
	s = g.isle
	assert(s.step==s.DONE and s.mercy==1)
	step(g,.1)
	g.hero.position = s.LAND
	g.interact()
	step(g,.1)
	assert(s.within(g.hero.position))
	g.ride.finish(g)
	step(g,.1)
	assert(g.hero.position.distance_to(s.BOAT)<1. and not s.scene.stage.visible and not s.guiding(g))
	assert(is_equal_approx(g.land.atmosphere.fog_density,g.land.HAZE))
	g.free()
	DirAccess.remove_absolute(file)
	await create_timer(1.4).timeout
	print("PASS isola")
	quit()
