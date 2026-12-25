extends SceneTree

# The hold of Saverna's ship: mirrors, tides, the choice and its three ends.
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
	g.rest_left = 0.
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

func stroll(g,goals: Array):
	for goal: Vector3 in goals:
		for i in 1200:
			var way: Vector3 = (goal-g.hero.position).slide(Vector3.UP)
			if way.length()<.4:
				break
			g.hero.position = g.land.walkable(g.hero.position,g.hero.position+way.limit_length(.1))
		assert((g.hero.position-goal).slide(Vector3.UP).length()<.5,str(goal))

func open_sheet(g,label: String):
	g.interact()
	press(g,label)

func smash(g,i: int):
	var h = g.sea.ship
	g.hero.position = g.land.walkable(g.hero.position,h.C+h.Scene.GLASSES[i]+Vector3(-signf(h.Scene.GLASSES[i].x)*1.6,0,0))
	assert(g.sea.verb(g)=="Spezza",str(i))
	g.interact()
	assert(h.glass&(1<<i))

func run():
	var file := "user://stiva-%d.cfg"%Time.get_ticks_usec()
	var g = start(file)
	var s = g.sea
	var h = s.ship
	var H = h.Scene
	g.land.road.rehearse(g,"stiva")
	g.refresh()
	assert(s.place(g.hero.position)==s.ABOARD and s.step==s.HOLD and s.guiding(g))
	step(g,.05)
	assert(h.scene.stage.visible)
	# A closed sluice stops the hero, and the eye never leaves the ship.
	var beyond: Vector3 = g.land.walkable(h.C+Vector3(0,0,24),h.C+Vector3(0,0,10))
	assert(beyond.z-h.C.z>H.DOORS[0])
	for at in [h.C+Vector3(20,9,30),h.C+H.HEART+Vector3(30,3,-30)]:
		var eye: Vector3 = h.scene.frame(at)-h.C
		assert(eye.y<=6.2 and (absf(eye.x)<=5.61 or (eye-H.HEART).slide(Vector3.UP).length()<15.3))
	# -------------------------------------------------------- the two rooms
	for room in 2:
		g.hero.position = h.C+H.GLASSES[room]+Vector3(-H.GLASSES[room].x,0,6.)
		step(g,.1)
		var keys: Array = g.foes.keys().filter(func(k): return k>=h.FIRST and k<h.TWIN)
		assert(keys.size()==h.CREWS[room].size() and s.verb(g)=="")
		for key in keys:
			if g.foes[key].sunk:
				h.immerse(g,g.foes[key],false)
				g.foes[key].wait = 2.
			slay(g,key)
		assert(h.cleared&(1<<room))
		step(g,.2)
		assert(g.foes.is_empty())
		smash(g,room)
	g.save()
	g.free()
	g = start(file)
	s = g.sea
	h = s.ship
	assert(h.glass==3 and s.step==s.HOLD)
	# ---------------------------------------------------- one's own reflection
	g.hero.position = h.C+Vector3(0,0,-4.)
	step(g,.1)
	var twin = g.foes[h.TWIN]
	assert(twin.school==g.path.job and twin.actor.look.trophies==g.hero.look.trophies)
	step(g,3.)
	slay(g,h.TWIN)
	smash(g,2)
	assert(h.glass==7 and s.step==s.HELM)
	step(g,3.)
	stroll(g,[h.C+Vector3(0,0,-15.5),h.C+Vector3(0,0,-24.)])
	# ----------------------------------------------------------- the crates
	for rock: Vector3 in H.ROCKS:
		var on: Vector3 = g.land.walkable(g.hero.position,h.C+rock)
		assert(on.y>.7 and H.dry(on-h.C) and not H.dry(rock+Vector3(2.5,0,0)))
	step(g,.1)
	var f = g.foes[h.HELM]
	# ------------------------------------------------------------ the tides
	for tide in 2:
		g.remaining[h.HELM] = int(f.vital*h.TIDES[tide])
		step(g,.05)
		assert(h.tide>0. and h.tides==tide+1 and h.target(g).distance_to(g.hero.position)<20.)
		assert(s.struck(g,h.HELM,false,{"finisher":false,"counter":false},80)<=1)
		# The first finds the hero on the floor, the second on a crate.
		g.health = 100
		g.hero.position = h.C+H.HEART+Vector3(4,0,4) if tide==0 else g.land.walkable(g.hero.position,h.C+H.ROCKS[0])
		for key in g.foes.keys():
			if key!=h.HELM:
				g.land.road.remove(g,key)
		g.guard = 0.
		step(g,h.RISE+.2,false)
		assert(h.tide<0. and f.root>2.)
		assert(g.health<75 if tide==0 else g.health==100,str(g.health))
		assert(s.struck(g,h.HELM,false,{"finisher":false,"counter":false},80)==80)
		g.health = 100
		step(g,4.)
	assert(f.harm==Husk.HARM[Husk.HELM])
	# A last blow does not kill her.
	slay(g,h.HELM)
	step(g,.1)
	assert(s.step==s.CHOICE and h.saverna and not g.foes.has(h.HELM))
	g.save()
	g.free()
	# ----------------------------------------------------------- three ends
	for which in [1,2,3]:
		var other := "%s.%d.cfg"%[file,which]
		DirAccess.copy_absolute(file,other)
		g = start(other)
		s = g.sea
		h = s.ship
		assert(s.step==s.CHOICE)
		step(g,.1)
		assert(h.saverna)
		g.hero.position = g.land.walkable(g.hero.position,h.saverna.position+Vector3(0,0,2.))
		assert(s.verb(g)=="Decidi")
		var before: int = g.loot.bonus(g,"difesa")+g.loot.bonus(g,"cura")+g.loot.bonus(g,"eco")
		open_sheet(g,["","Restituisci","Lascia il mare","Dividi"][which])
		press(g,["","Gira la ruota","Rimettile","Girate la ruota"][which])
		assert(s.step==s.DONE and s.ending==which and (h.saverna!=null)==(which==h.KEEP))
		press(g,"Torna sulla riva")
		press(g,"Continua")
		step(g,.5)
		assert(s.place(g.hero.position)==s.SHORE and s.scene.tide.visible==(which!=h.KEEP) and s.scene.crowd[0].visible==(which!=h.RETURN))
		assert(g.loot.bonus(g,"difesa")+g.loot.bonus(g,"cura")+g.loot.bonus(g,"eco")>before)
		# Life goes on in all three places.
		for at in [s.LAND,s.town.C+s.town.Scene.ORSOLA+Vector3(1.3,0,0),s.C+s.Scene.TULLIO+Vector3(1.4,0,.4)]:
			g.hero.position = at
			step(g,.3)
			g.objective()
			if at!=s.LAND:
				open_sheet(g,"Riprendi il cammino")
		g.hero.position = s.landing(h.C)
		step(g,.2)
		assert((h.saverna!=null)==(which==h.KEEP))
		if which==h.KEEP:
			g.hero.position = g.land.walkable(g.hero.position,h.saverna.position+Vector3(0,0,2.))
			open_sheet(g,"Lasciala")
		g.save()
		g.free()
		g = start(other)
		assert(g.sea.step==g.sea.DONE and g.sea.ending==which)
		g.free()
		DirAccess.remove_absolute(other)
	DirAccess.remove_absolute(file)
	await create_timer(1.4).timeout
	print("PASS stiva")
	quit()
