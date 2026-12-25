extends SceneTree

# Secca: the town between two ships, its three errands and the way to the hold.
const Shore = preload("res://mare_scena.gd")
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

func run():
	var file := "user://secca-%d.cfg"%Time.get_ticks_usec()
	var g = start(file)
	var s = g.sea
	var t = s.town
	var T = t.Scene
	g.land.road.rehearse(g,"mare")
	s.lit = 7
	s.step = s.TOWN
	s.greeted = true
	g.refresh()
	g.hero.position = s.C+Shore.GATE+Vector3(0,0,1.5)
	step(g,.1)
	assert(g.waypoint()==s.C+Shore.GATE)
	open_sheet(g,"Entra a Secca")
	step(g,.1)
	assert(s.place(g.hero.position)==s.TOWNSHIP and t.scene.stage.visible and not s.scene.stage.visible and t.actors.size()==7)
	# The street is open from the gate to the quay, and everyone can be reached.
	stroll(g,[t.C+Vector3(0,0,4),t.C+Vector3(2.3,0,-6),t.C+Vector3(2.3,0,-12),t.C+T.QUAY])
	for person in t.FOLK:
		assert(g.land.walkable(g.hero.position,t.C+person[4]*.8+Vector3(0,0,person[4].z*.2)).distance_to(t.C+person[4])<2.4)
	assert(s.verb(g)=="Sali")
	open_sheet(g,"Torna in paese")
	assert(s.place(g.hero.position)==s.TOWNSHIP)
	g.hero.position = t.C+T.ORSOLA+Vector3(1.3,0,0)
	open_sheet(g,"Riprendi il cammino")
	assert(t.met)
	# ---------------------------------------------------------- the errands
	g.hero.position = t.C+T.NILDE+Vector3(1.3,0,0)
	open_sheet(g,"Ci penso io")
	g.hero.position = t.C+T.AGATA+Vector3(-1.3,0,0)
	open_sheet(g,"Vado da Berto")
	g.satchel.coins = 100
	g.satchel.tonics = 2
	g.hero.position = t.C+T.FOSCO+Vector3(-1.3,0,0)
	open_sheet(g,"Cerco i fogli")
	assert(t.asked==7)
	g.interact()
	press(g,"Tonico")
	assert(g.satchel.tonics==3 and g.satchel.coins==92)
	press(g,"Cassa di mare")
	assert(g.satchel.coins==32 and g.loot.ground.size()==1)
	g.interact()
	press(g,"Cassa di mare")
	assert(g.satchel.coins==32 and g.loot.ground.size()==1)
	# ---------------------------------------------------------- reflections
	g.hero.position = t.C+T.WELL+Vector3(0,0,2.3)
	step(g,.05)
	assert(s.verb(g)=="Affacciati")
	open_sheet(g,"Tocca l’acqua")
	var key: int = t.REFLECTED
	for other in [key+1,key+2]:
		g.land.road.remove(g,other)
	var f = g.foes[key]
	assert(f.sunk and not f.actor.look.visible and not g.gore.bleeds(f.actor))
	var blow := {"finisher":false,"counter":false}
	assert(s.struck(g,key,false,blow,60)<=1)
	step(g,.1)
	assert(f.sunk)
	assert(s.struck(g,key,true,blow,60)==30 and not f.sunk and f.actor.look.visible)
	assert(s.struck(g,key,false,blow,60)==60)
	# It goes back under, comes up to strike, and stays within reach a while.
	var under := false
	var above := 0
	for i in 300:
		step(g,1./30.)
		if f.sunk:
			under = true
		elif under and f.wind<=0.:
			above += 1
	assert(under and above>40)
	slay(g,key) if not f.sunk else null
	if g.foes.has(key):
		s.ship.immerse(g,f,false)
		f.wait = 2.
		slay(g,key)
	assert(t.calm&1 and t.fight<0)
	g.hero.position = t.C+T.NILDE+Vector3(1.3,0,0)
	open_sheet(g,"Riprendi il cammino")
	assert(t.done==1)
	g.hero.position = t.C+T.ROLL+Vector3(1.,0,0)
	assert(s.verb(g)=="Leggi")
	open_sheet(g,"Conserva")
	assert(t.pages==1)
	g.save()
	g.free()
	g = start(file)
	s = g.sea
	t = s.town
	assert(t.met and t.asked==7 and t.done==1 and t.pages==1 and s.place(g.hero.position)==s.TOWNSHIP)
	# ------------------------------------------------------ back on the shore
	g.hero.position = t.C+T.ENTRY
	step(g,.1)
	g.interact()
	step(g,.1)
	assert(s.place(g.hero.position)==s.SHORE and s.scene.stage.visible)
	for i in 2:
		g.hero.position = s.hold(s.C+t.SHEETS[i]+Vector3(0,0,1.2))
		assert(s.verb(g)=="Leggi",str(i))
		open_sheet(g,"Conserva")
	assert(t.pages==7)
	s.clear(g)
	g.hero.position = s.hold(s.C+t.BERTO+Vector3(1.6,0,0))
	assert(s.verb(g)=="Tocca")
	open_sheet(g,"Avvicinati")
	assert(t.fight==t.HUSBAND and s.verb(g)!="Tocca")
	for i in 3:
		slay(g,t.GUARDS+i)
	g.hero.position = s.hold(s.C+t.BERTO+Vector3(1.6,0,0))
	assert(s.verb(g)=="Decidi")
	open_sheet(g,"Chiamalo per nome")
	press(g,"Riprendi il cammino")
	assert(t.berto==1 and not t.husband.visible)
	s.clear(g)
	s.travel(g,t.C+T.ENTRY,0.)
	step(g,.1)
	for at in [T.AGATA+Vector3(-1.3,0,0),T.FOSCO+Vector3(-1.3,0,0),T.ORSOLA+Vector3(1.3,0,0)]:
		g.hero.position = t.C+at
		open_sheet(g,"Riprendi il cammino")
	assert(t.done==7 and s.step==s.HOLD and s.guiding(g) and g.waypoint()==t.C+T.QUAY)
	g.hero.position = t.C+T.QUAY
	open_sheet(g,"Sali sulla nave")
	step(g,.1)
	assert(s.place(g.hero.position)==s.ABOARD and s.ship.scene.stage.visible and not t.scene.stage.visible)
	# Falling here brings back to the ladder.
	assert(s.landing(g.hero.position).distance_to(s.ship.C+s.ship.Scene.ENTRY)<2.)
	g.free()
	DirAccess.remove_absolute(file)
	await create_timer(1.4).timeout
	print("PASS secca")
	quit()
