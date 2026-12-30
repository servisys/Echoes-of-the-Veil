extends SceneTree

# What living Valbruma remembers: the clock, who fell, who holds the custom
# house. Kills, walks away, comes back, saves, closes, opens again, and tries
# the journeys of before.
const T = preload("res://valbruma_terra.gd")
const Heroes = preload("res://heroes.gd")
var g
var bad := []
var file := "user://viva-%d.cfg"%Time.get_ticks_usec()

func _initialize():
	run.call_deferred()

func check(ok: bool,text: String):
	if not ok:
		bad.append(text)
		print("  - ",text)

func open(new:=false):
	if g:
		await process_frame
		g.free()
	g = preload("res://world.tscn").instantiate()
	g.file = file
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame
	if new:
		g.path.choose("guerriero")
		g.land.road.rehearse(g,"valbruma")
		g.duel.welcomed = true
	g.close()
	g.viva.next_event = 999.

func steps(time: float):
	for i in int(time*20.):
		g.health = 100
		g.close()
		g._physics_process(.05)

func at(p: Vector2):
	g.hero.position = g.viva.scene.at(p)

func slay(key: int):
	var foe = g.foes[key]
	g.foes.erase(key)
	g.remaining.erase(key)
	g.land.road.fell(g,key,foe)

func mine() -> Array:
	return g.foes.keys().filter(func(k): return k>=10000 and k<11000)

func run():
	await open(true)
	var v = g.viva
	# Walking, not appearing there, nobody shows up closer than one can see.
	at(Vector2(0,90))
	steps(2.)
	var near_ := INF
	for x in range(0,-62,-1):
		at(Vector2(x,86))
		var had := mine()
		g._physics_process(.05)
		steps(.2)
		for key in mine():
			if key not in had:
				near_ = minf(near_,g.foes[key].actor.position.distance_to(g.hero.position))
	check(near_>44. and near_<INF,"un nemico è comparso a %.1f m"%near_)
	check(g.foes.has(10110),"il branco del fondo non c’è: %s"%[mine()])
	for key in [10110,10111,10112]:
		if g.foes.has(key):
			slay(key)
	check(v.clock.rests[10110]>=1200. and v.clock.rests[10110]<=2400.,"attesa dei predatori %.0f"%v.clock.rests[10110])
	# Out and in again: still nobody.
	at(Vector2(40,20))
	steps(1.)
	check(mine().is_empty(),"i nemici restano fuori dalla regione: %s"%[mine()])
	at(Vector2(-46,96))
	steps(1.5)
	check(not g.foes.has(10110),"ripopolato uscendo e rientrando")
	# Saved, closed and opened: still nobody, and the same hour.
	var hour: float = v.clock.hour
	var left: float = v.clock.rests[10110]
	v.herbs = 2
	v.praise(17)
	g.save()
	await open()
	v = g.viva
	check(absf(v.clock.hour-hour)<.01 and absf(v.clock.rests.get(10110,0.)-left)<.1 and v.herbs==2 and v.esteem==17,"ora, attese, erbe o stima perse")
	at(Vector2(-46,96))
	steps(1.5)
	check(not g.foes.has(10110),"ripopolato ricaricando")
	# When the time has come, but never in front of the hero.
	v.clock.tick(2500.)
	at(Vector2(-72,97))
	v.landing = 0.
	v.last = g.hero.position
	steps(1.)
	check(not g.foes.has(10110),"ripopolato davanti agli occhi")
	at(Vector2(40,20))
	steps(1.)
	for x in range(-24,-34,-1):
		at(Vector2(x,86))
		steps(.2)
	check(g.foes.has(10110),"il territorio non si ripopola più")
	# The camps that were there before follow the same rule.
	var key := 7090
	at(Vector2(84,92))
	steps(2.)
	if g.foes.has(key):
		slay(key)
		check(g.lands.rests[key]>=600.,"attesa del vecchio campo %.0f"%g.lands.rests[key])
		g.save()
		await open()
		v = g.viva
		check(g.lands.rests.get(key,0.)>=500.,"il vecchio campo torna ricaricando")
	else:
		check(false,"il campo della prefica non c’è: %s"%[g.foes.keys()])

	# The custom house: taken, saved, closed, opened. A death is for good.
	at(Vector2(84,96))
	steps(2.)
	check(g.foes.has(10000),"Vidone non c’è")
	slay(10000)
	await process_frame
	steps(.5)
	check(v.camp==v.FREED and mine().filter(func(k): return k<10100).is_empty(),"la Dogana non è libera")
	g.save()
	await open()
	v = g.viva
	check(v.camp==v.FREED and v.has("vidone_morto"),"la Dogana torna occupata ricaricando")
	at(Vector2(100,96))
	steps(2.)
	check(not g.foes.keys().any(func(k): return k>=10000 and k<10100),"le guardie sono tornate")
	check(not v.scene.toll.visible and not v.wanted(g,"porta"),"la Dogana sembra ancora occupata")
	# A tampered save cannot bring the officer back, nor break the opening.
	v.camp = v.HELD
	g.save()
	await open()
	check(g.viva.camp==g.viva.FREED,"un capo morto è tornato")

	# Taken out to a file and brought back into another place of the roster.
	var out: ConfigFile = g.snapshot()
	out.set_value("who","name","Prova")
	var packed: String = Heroes.encode(out)
	var back = Heroes.inspect(packed,g.snapshot())
	check(back is ConfigFile and back.get_value("viva","camp",-1)==out.get_value("viva","camp",-2) and str(back.get_value("viva","clock",{}))==str(out.get_value("viva","clock",{})) and str(back.get_value("viva","tales",{}))==str(out.get_value("viva","tales",{})),"l’esportazione perde la regione")

	# A journey from before: the section is missing.
	g.save()
	g.file = ""
	var c := ConfigFile.new()
	var snap: ConfigFile = g.snapshot()
	snap.erase_section("viva")
	g.file = file
	Heroes.write(file,snap)
	await open()
	v = g.viva
	check(v.camp==v.HELD and v.clock.days==0 and v.flags.is_empty() and v.ready,"un viaggio di prima non parte dal primo giorno")
	check(g.village.choice==1 and g.path.vocation=="guerriero","un viaggio di prima ha perso qualcosa")
	# Rubbish in the section.
	snap = g.snapshot()
	for spec in [["clock",7],["camp",44],["flags","x"],["tales",[1]],["since",-5.],["camps",3],["lasting","y"]]:
		snap.set_value("viva",spec[0],spec[1])
	g.viva.restore(snap)
	check(g.viva.camp<=4 and g.viva.flags==[] and g.viva.since>=0. and g.viva.lasting==g.viva.PEACE,"valori impossibili accettati")

	# The people: a day of theirs, near and far.
	await open()
	v = g.viva
	at(Vector2(10,98))
	var seen := {}
	for h in range(24):
		v.clock.hour = h+.2
		v.clock.rests[RED()] = 1.
		steps(1.)
		for id in v.folk.PEOPLE:
			if v.folk.state[id].get("on",false):
				if not seen.has(id):
					seen[id] = {}
				seen[id][v.folk.wish(g,id)] = true
	for id in ["rosalba","duilio","nives","tullio","dina","fosco","oria","sabina","lapo","ines","tino"]:
		check(seen.has(id) and seen[id].size()>=3,"%s non ha una giornata: %s"%[id,seen.get(id)])
	# At night the houses are full, by day the street is.
	v.clock.hour = 3.
	steps(30.)
	var night: int = v.folk.PEOPLE.keys().filter(func(id): return v.folk.shown(id)).size()
	v.clock.hour = 10.3
	steps(20.)
	var day: int = v.folk.PEOPLE.keys().filter(func(id): return v.folk.shown(id)).size()
	check(night<=4 and day>=8,"di notte %d in strada, di giorno %d"%[night,day])
	# They walk, they do not jump.
	v.clock.hour = 12.45
	var was: Vector2 = v.folk.spot("fosco")
	var jump := 0.
	for i in 900:
		g.health = 100
		g._physics_process(.05)
		jump = maxf(jump,was.distance_to(v.folk.spot("fosco")))
		was = v.folk.spot("fosco")
	check(jump<.4,"Fosco salta di %.1f m"%jump)
	check(was.distance_to(v.folk.PLACES.banco[0])<.3 or v.clock.hour>13.4,"Fosco non arriva: %s"%was)
	# Trouble: indoors, and the guards come.
	v.clock.hour = 10.
	steps(1.)
	var wolf = v.summon(g,10399,v.Foe.PREY,v.folk.spot("sabina")+Vector2(3,3))
	wolf.alert = true
	steps(.7)
	check(v.folk.state.sabina.fear>0.,"nessuno ha paura")
	g.land.road.remove(g,10399)
	# Events: never twice in a row, never on top of the hero.
	at(Vector2(0,90))
	steps(7.)
	var list := []
	for i in 5:
		v.next_event = 0.
		steps(.3)
		if v.event:
			list.append(v.event)
			check(v.event=="nebbia" or v.event_at.distance_to(Vector2(0,90))>=49.,"evento addosso: "+v.event)
			v.end_event(g,false)
			for k in mine():
				g.land.road.remove(g,k)
	check(list.size()>=3 and range(1,list.size()).all(func(i): return list[i]!=list[i-1]),"eventi: %s"%[list])
	g.file = ""
	print("PASS valbruma_viva" if bad.is_empty() else "FAILED valbruma_viva %d"%bad.size())
	quit(0 if bad.is_empty() else 1)

func RED() -> int:
	return 10999
