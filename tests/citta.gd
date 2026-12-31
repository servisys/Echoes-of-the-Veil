extends SceneTree

# Both sides of Senzavolto before and after the king: boards and rocks while
# the story lasts, two quarters when it is over, a way there by the arrow
# alone, saves that reopen where they were made, statues that see whoever
# moves and never whoever stands still.
const Citta = preload("res://citta_vita.gd")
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

func walk(life,to: Vector3) -> bool:
	for i in 900:
		var here: Vector3 = g.hero.position
		if here.distance_to(to)<2.6:
			return true
		g.hero.position = g.land.walkable(here,here+(life.lead(g,to)-here).slide(Vector3.UP).limit_length(.4))
	return false

func run():
	var file := "user://citta-%d.cfg"%Time.get_ticks_usec()
	await begin(file)
	var life = g.vite.called("citta")
	var town = g.land.road.town
	# While the king is there nothing has changed.
	g.land.road.rehearse(g,"finale")
	g.land.road.refresh(g)
	g.refresh()
	g.close()
	g.hero.position = Vector3(6.,0,-168.3)
	steps(.5)
	check(not life.ready and town.fences.visible and town.crags.visible,"i quartieri ci sono prima della fine")
	for side in [-1.,1.]:
		var p := Vector3(6.*side,0,-168.3)
		for i in 60:
			p = g.land.walkable(p,p+Vector3(.4*side,0,0))
		check(absf(p.x)>5. and absf(p.x)<13.5 and p.z< -160.,"si esce da Senzavolto prima della fine (%s)"%p)
	# It is over: the boards come down.
	life.rehearse(g)
	steps(.5)
	check(life.ready and life.open(g) and not town.fences.visible and not town.crags.visible,"i quartieri non aprono")
	g.hero.position = g.land.walkable(town.ODA,town.ODA)
	check(life.daylight(g.hero.position)==0.,"a Senzavolto cambia la luce")
	check(walk(life,life.at(life.hearth)),"da Senzavolto non si arriva a Facciavista")
	check(g.Heroes.where(g.snapshot())=="Facciavista" and life.daylight(g.hero.position)==1.,"Facciavista non ha nome o luce")
	check(g.atlas.title(g.atlas.area_of(g))[0]=="Facciavista","la mappa non dice Facciavista")
	check(walk(life,life.at(Vector2(-55.6,14.6))),"da Facciavista non si arriva al Guardaroba")
	check(g.Heroes.where(g.snapshot())=="Guardaroba del Re" and g.atlas.title(g.atlas.area_of(g))[0]=="Guardaroba del Re","il Guardaroba non ha nome")
	# The court between them is as it was.
	var p := Vector3(0,1.7,-215)
	for i in 80:
		p = g.land.walkable(p,p+Vector3(.4,0,0))
	check(absf(p.x)<11.6 and p.y>1.,"si passa attraverso i muri della corte (%s)"%p)
	p = life.at(Vector2(50.,2.))
	for i in 200:
		p = g.land.walkable(p,p+Vector3(-.4,0,0))
	check(p.x>40.,"si attraversano le rocce (%s)"%p)
	# A save made there reopens there.
	var place: Vector3 = life.at(Vector2(62.,14.))
	g.hero.position = place
	steps(.5)
	g.save()
	await begin(file)
	life = g.vite.called("citta")
	town = g.land.road.town
	steps(.5)
	check(life.ready and g.hero.position.distance_to(place)<.6,"il salvataggio riapre altrove: %s"%g.hero.position)
	# The statues.
	life.next_event = 999.
	for wise in [true,false]:
		life.start_event(g,"sguardo")
		g.hero.position = life.at(Vector2(72.,8.))
		var was: int = life.esteem
		var hurt := 0
		for turn in 1590:
			if life.phase==0 or not wise:
				var here: Vector3 = g.hero.position
				g.hero.position = g.land.walkable(here,here+Vector3(.15,0,0).rotated(Vector3.UP,turn*.05))
			g.health = 100
			g._physics_process(.05)
			hurt += int(g.health<100)
			if life.event!="sguardo":
				break
		if wise:
			check(life.has("sguardo") and hurt==0 and life.esteem>was,"chi sta fermo non è premiato (%d colpi)"%hurt)
		else:
			check(hurt>4,"chi si muove non viene visto (%d colpi)"%hurt)
		life.event = ""
		steps(1.)
		check(life.phase==0 and not life.scene.lamps[0].visible,"gli occhi restano accesi")
	# Away from there the old rocks are back.
	g.hero.position = Vector3(0,0,-100)
	steps(.5)
	check(town.crags.visible and not life.tools.stage.visible,"da lontano si vedono ancora i quartieri")
	print("PASS citta" if not bad else "FAILED citta %d"%bad)
	DirAccess.remove_absolute(file)
	g.free()
	quit(mini(bad,1))
