extends SceneTree

# Both rites from the Pact to the choice, with refusal, defeat and reload.
const Bane = preload("res://bane.gd")

func _initialize():
	run.call_deferred()

func start(file):
	var g = preload("res://world.tscn").instantiate()
	g.file = file
	root.add_child(g)
	g.set_physics_process(false)
	return g

func slay(g,key: int):
	g.battle_bar.clear()
	g.cancel_motion()
	g.strike = 0.
	g.remaining[key] = 1
	g.hero.position = g.foes[key].actor.position+Vector3(0,0,1.6)
	g.attack(false)
	g.impact.advance(g,.72)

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

func run():
	var file := "user://bane-%d.cfg"%Time.get_ticks_usec()
	var g = start(file)
	var b = g.bane
	b.track(g,1)
	assert(b.want==0 and not b.can_start(g))
	g.stage = 3
	g.path.curse = 0
	for spot in [Bane.TOMB+Vector3(0,0,2.),Bane.ALTAR+Vector3(-2.,0,0)]:
		assert(spot.distance_to(g.land.walkable(spot,spot))<.05)
	for path in Bane.RUNS:
		for at in path:
			assert(at.distance_to(g.land.walkable(at,at))<.05,str(at))
	# ------------------------------------------------------------ vampire
	b.track(g,1)
	assert(b.want==1 and g.waypoint()==Bane.TOMB)
	g.hero.position = Bane.TOMB+Vector3(0,0,2.)
	g.view()
	assert("Apri" in g.buttons[KEY_E].text)
	g.interact()
	assert(b.step==1 and g.foes.size()==3)
	step(g,.4)
	assert(g.foes.size()==3)
	# A defeat and a quick return start the fight again.
	g.passage.begin(g,g.land.ABBEY)
	g.refresh()
	g.interact(true)
	assert(b.step==0 and g.foes.is_empty() and b.want==1)
	g.hero.position = Bane.TOMB+Vector3(0,0,2.)
	g.interact()
	for i in 3:
		slay(g,Bane.HUNTER+i)
		assert(b.chalice==i+1)
	assert(b.step==2 and g.foes.is_empty())
	await process_frame
	assert(b.cup.visible)
	# Light burns the blood, the dark does not.
	g.hero.position = Vector3(3,0,-12)
	step(g,.5)
	assert(b.hot and b.step==2)
	step(g,1.2)
	assert(b.step==0 and b.chalice==3 and not b.cup.visible)
	g.hero.position = Bane.TOMB+Vector3(0,0,2.)
	g.interact()
	assert(b.step==2)
	# There is a dark way across the path.
	for at in [Vector3(-9.6,0,-14),Vector3(-9.5,0,-4.5),Vector3(0,0,-4.6),Vector3(7.8,0,-4.6)]:
		for lamp in g.land.lamps:
			assert(Vector2(at.x-lamp.x,at.z-lamp.z).length()>Bane.GLARE,str(at))
	g.save()
	g.free()
	g = start(file)
	b = g.bane
	assert(b.want==1 and b.step==2 and b.chalice==3)
	g.hero.position = Bane.ALTAR+Vector3(-2.,0,0)
	g.interact()
	assert(g.panel and g.panel.name=="Tale")
	var fame: int = g.path.renown
	press(g,"Versa")
	assert(not b.want and b.refused==1 and g.path.curse==0 and not g.path.known[1] and g.path.renown==fame+3)
	b.track(g,1)
	b.chalice = 3
	b.step = 2
	g.hero.position = Bane.ALTAR+Vector3(-2.,0,0)
	g.interact()
	press(g,"Bevi")
	assert(g.path.curse==1 and g.path.known[1] and g.forms.vampire() and not b.want)
	# --------------------------------------------------------------- wolf
	g.forms.reset()
	b.track(g,2)
	g.hero.position = Bane.LAIRS[0]+Vector3(0,0,4)
	for run in 3:
		step(g,.1)
		assert(b.step==run*2+1 and g.foes.has(Bane.BEAST),str(b.step))
		assert(not g.gore.bleeds(g.foes[Bane.BEAST].actor) and not g.foes[Bane.BEAST].actor.look.skeleton.is_visible_in_tree())
		slay(g,Bane.BEAST)
		assert(not g.foes.has(Bane.BEAST) and b.step==run*2+2,str([run,b.step,g.foes.keys(),g.remaining,g.strike,g.hero.position]))
		await process_frame
		if run<2:
			assert(b.running and b.wolf.visible and b.drops.visible and b.way.size()<60)
			step(g,.3)
			var goal: Vector3 = b.target(g)
			assert(goal.distance_to(g.hero.position)<18.)
			for at in b.way.duplicate():
				if b.step==run*2+2:
					g.hero.position = at
					step(g,.5)
	assert(b.step==6 and b.wolf.visible)
	g.save()
	g.free()
	g = start(file)
	b = g.bane
	assert(b.want==2 and b.step==6 and b.wolf.visible)
	g.hero.position = Bane.LAIRS[2]+Vector3(-2,0,0)
	g.interact()
	press(g,"Porgi")
	assert(g.path.curse==2 and g.path.known==[true,true,true] and g.forms.beast())
	g.save()
	g.free()
	# Old saves keep the curse they had.
	var data := ConfigFile.new()
	data.load(file)
	data.erase_section_key("path","known")
	data.save(file)
	g = start(file)
	assert(g.path.known==[true,false,true])
	g.free()
	DirAccess.remove_absolute(file)
	await create_timer(3.4).timeout
	print("PASS bane")
	quit()
