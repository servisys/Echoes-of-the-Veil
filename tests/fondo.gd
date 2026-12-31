extends SceneTree

# The city under the mountain before and after it opens: a closed door and
# solid walls until the aviary is free, then a way in for everybody, rooms
# where there was rock, saves that reopen where they were made, and a ceiling
# that falls on whoever stands still and pays whoever moves.
const Deep = preload("res://fondocorvo.gd")
var g
var bad := 0

func _initialize():
	run.call_deferred()

func check(good: bool,what: String):
	if not good:
		bad += 1
		print("  - ",what)

func steps(time: float):
	for i in int(time*20.):
		g.health = 100
		g._physics_process(.05)

func begin(file: String):
	if g:
		g.free()
		await process_frame
	g = preload("res://world.tscn").instantiate()
	g.file = file
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame

func run():
	var file := "user://fondo-%d.cfg"%Time.get_ticks_usec()
	await begin(file)
	g.land.road.rehearse(g,"lande")
	g.path.origin = 0
	var life = g.vite.called("fondo")
	var door: Vector3 = g.land.terra.on(Deep.DOOR.x,Deep.DOOR.y)
	g.hero.position = door
	steps(.3)
	check(g.deep.verb(g)=="Ascolta" and g.deep.interact(g,false) and not Deep.within(g.hero.position),"la porta è già aperta")
	# A dwarf at home, before: the walls are walls.
	g.path.origin = Deep.DWARF
	check(g.deep.verb(g)=="Entra","un Nano non entra a casa sua")
	g.deep.interact(g,false)
	steps(.3)
	check(g.deep.inside and g.deep.scene.shut.visible and not life.ready and Deep.rooms.size()==Deep.ROOMS.size(),"le sale nuove ci sono già")
	var home := Vector3(-9.5,0,Deep.MIDDLE-2.)
	var out: Vector3 = g.land.walkable(home,home-Vector3(3,0,0))
	check(out.x>-10.1,"si passa attraverso il muro")
	# The aviary is free: the door opens to everybody.
	g.path.origin = 0
	g.hero.position = door
	steps(.3)
	var mountain = g.vite.called("monte")
	mountain.camp = mountain.FREED
	mountain.since = 0.
	check(g.deep.verb(g)=="Entra","la porta non si apre agli amici")
	g.deep.interact(g,false)
	steps(.5)
	check(life.ready and life.has("porta") and not g.deep.scene.shut.visible and Deep.rooms.size()>Deep.ROOMS.size(),"le sale nuove non si aprono")
	# From the gate to the inn by the arrow alone.
	for i in 900:
		var here: Vector3 = g.hero.position
		if here.distance_to(life.at(life.hearth))<2.:
			break
		g.hero.position = g.land.walkable(here,here+(life.lead(g,life.at(life.hearth))-here).slide(Vector3.UP).limit_length(.4))
	check(g.hero.position.distance_to(life.at(life.hearth))<2.,"dalla porta non si arriva al paese")
	steps(.5)
	check(g.Heroes.where(g.snapshot())=="Fondocorvo","il salvataggio non dice Fondocorvo")
	# Everywhere the camera stays in the rooms.
	for room in Deep.LOWER:
		var c: Vector2 = room[0].get_center()
		var p := Vector3(c.x,1.6,c.y+Deep.MIDDLE)
		for i in 12:
			var eye: Vector3 = Deep.frame(p+Vector3(9.*sin(i*.52),4.,9.*cos(i*.52)),p)
			check(Deep.room(Deep.flat(eye),.65)>=0 and eye.y<12.,"la vista esce dalla roccia in %s"%c)
	# Threatened again, the mountain does not close the city.
	mountain.camp = mountain.THREATENED
	steps(.3)
	check(life.open(g),"la città si è richiusa")
	# A save made below reopens below.
	var place: Vector3 = life.at(Vector2(-50.,30.))
	g.hero.position = place
	steps(.5)
	g.save()
	await begin(file)
	life = g.vite.called("fondo")
	check(g.hero.position.distance_to(place)<.5,"il salvataggio riapre altrove")
	steps(.5)
	check(life.ready and g.hero.position.distance_to(place)<.5,"il paese non riapre")
	# The ceiling: standing still one is hit, stepping away it ends well.
	life.next_event = 999.
	for moving in [true,false]:
		life.start_event(g,"assesto")
		var was: int = life.esteem
		var spot: Vector3 = life.at(Vector2(-46.,48.))
		g.hero.position = spot
		var hurt := 0
		for turn in 1400:
			if moving and life.drops:
				# Away from every mark on the ground.
				for k in 16:
					var p: Vector3 = g.land.walkable(spot,spot+Vector3(3.4*(1+k/8),0,0).rotated(Vector3.UP,k*TAU/8.))
					if life.drops.all(func(one): return p.distance_to(one[0])>life.WIDE+.3):
						g.hero.position = p
						break
			g.health = 100
			g._physics_process(.05)
			hurt += int(g.health<100)
			if life.event!="assesto":
				break
		check(life.has("assesto") if moving else hurt>5,"il soffitto non fa quello che dice (%s)"%moving)
		check(not moving or hurt==0 and life.esteem>was,"spostarsi non paga (%d colpi)"%hurt)
		life.event = ""
		steps(2.)
		check(life.drops.is_empty(),"restano segni a terra")
	# And out again.
	g.hero.position = Vector3(Deep.GATE.x,0,Deep.GATE.y+Deep.MIDDLE)
	steps(.2)
	check(g.deep.verb(g)=="Esci" and g.deep.interact(g,false) and not Deep.within(g.hero.position),"non si esce più")
	steps(.3)
	check(not life.inside and not life.tools.stage.visible,"fuori si vede ancora la città")
	print("PASS fondo" if not bad else "FAILED fondo %d"%bad)
	DirAccess.remove_absolute(file)
	g.free()
	quit(mini(bad,1))
