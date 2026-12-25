extends SceneTree

# Every discipline learnt at its place and every evolution from the first
# rumour to the rite, with defeat, reload and the refusal of what is not due.
const Rise = preload("res://rise.gd")
const Lessons = preload("res://lessons.gd")
const Evolutions = preload("res://evolutions.gd")
const Disciplines = preload("res://disciplines.gd")
const Vocations = preload("res://vocations.gd")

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

func answers(g) -> Array:
	return g.panel.find_children("*","Button",true,false) if g.panel else []

func press(g,label: String):
	for b in answers(g):
		if label in str(b.get_meta("answer","")) or label in b.text or b.find_children("*","Label",true,false).any(func(l): return label in l.text):
			b.pressed.emit()
			return
	assert(false,"no answer "+label)

func slay(g,key: int):
	g.battle_bar.clear()
	g.cancel_motion()
	g.strike = 0.
	g.rest_left = 0.
	g.remaining[key] = 1
	g.guard = 5.
	# On open ground, with the others out of the way.
	g.hero.position = Vector3(0,0,-16)
	for other in g.foes:
		g.foes[other].actor.position = Vector3(0,0,-17.5) if other==key else Vector3(-9,0,-30)
	g.attack(false)
	g.impact.advance(g,.72)
	assert(not g.foes.has(key),"%d stands"%key)

func stand(g,at: Vector3):
	g.hero.position = at
	g.cancel_motion()

func grant(g,need: Array):
	var p = g.path
	match need[0]:
		"any": grant(g,need[1])
		"level": p.renown = maxi(p.renown,38)
		"deed": p.deeds[need[1]] = float(need[2])
		"curse":
			p.known[need[1]] = true
			p.curse = need[1]
		"known": p.known[need[1]] = true
		"lore": p.lore[need[1]] = float(Disciplines.RANKS[need[2]-1])
		"master": p.taught = true
		"verses": p.verses = 4
		"fact":
			match need[1]:
				"king": g.land.road.tower.ending = 1
				"sea": g.sea.ending = 1
				"cloister": p.verses = 4
				"oath": g.sides.sworn = 1
				"archive": g.archive.choice = 1
				"depths": g.descent.completed = 1
				"letters": g.land.road.town.read = 7

func run():
	var file := "user://rise-%d.cfg"%Time.get_ticks_usec()
	var g = start(file)
	g.path.choose("bardo")
	g.refresh()
	# Nothing before the story opens, and nothing named to who knows nothing.
	stand(g,Lessons.ALL.marziale.at)
	assert(g.rise.verb(g)=="" and g.rise.clues(g).is_empty())
	g.stage = 3
	g.remaining = {}
	for key in g.foes.keys():
		g.foes[key].actor.queue_free()
	g.foes = {}
	g.archive.choice = 1
	g.descent.completed = 1
	g.land.road.tower.ending = 1
	g.refresh()
	for d in Lessons.ALL:
		for at in [Lessons.ALL[d].at]+Lessons.ALL[d].get("trail",[]):
			assert(at.distance_to(g.land.walkable(at,at))<.6,"%s %s"%[d,at])
	for r in Lessons.RITES:
		if r!="senzavolto":
			assert(Lessons.RITES[r][0].distance_to(g.land.walkable(Lessons.RITES[r][0],Lessons.RITES[r][0]))<.6,r)
	# ------------------------------------------------------- disciplines
	var learnt := 0
	for d in Lessons.ALL:
		# Whoever may learn it: the bard, else a warrior.
		g.path.choose("bardo")
		if not Disciplines.fits(d,g.path.page()):
			assert(not g.rise.can_track(g,"disc:"+d))
			g.path.choose("guerriero" if Disciplines.fits(d,Vocations.page("guerriero")) else "mago")
		g.path.study = []
		g.path.deeds.erase("vittorie")
		g.health = 100
		var l: Dictionary = Lessons.ALL[d]
		if d=="morte":
			assert(not g.rise.can_track(g,"disc:morte"))
			g.path.deeds["vittorie"] = 20.
		g.rise.track(g,"disc:"+d)
		assert(g.rise.want=="disc:"+d and g.waypoint()==l.at,d)
		stand(g,l.at)
		assert(g.rise.verb(g)=="Ascolta",d)
		g.interact()
		assert(g.panel,d)
		match l.kind:
			"book":
				press(g,l.answers[0])
				assert(not g.path.lore.has(d))
				g.close()
				g.interact()
				press(g,l.answers[l.right])
			"duel":
				press(g,l.act)
				step(g,.5)
				assert(g.foes.has(Rise.TEACHER))
				slay(g,Rise.TEACHER)
			"vigil":
				press(g,l.act)
				step(g,4.)
				g.hero.position.x += .6
				step(g,1.)
				assert(g.rise.trial=="vigil" and g.rise.clock<2.)
				step(g,l.time+.5)
			"trace":
				press(g,l.act)
				step(g,l.time+.5)
				assert(g.rise.trial=="" and not g.path.lore.has(d))
				stand(g,l.at)
				g.interact()
				press(g,l.act)
				var far := 0.
				var from: Vector3 = l.at
				for at in l.trail:
					far += from.distance_to(at)
					from = at
					stand(g,at)
					step(g,.1)
				# At a run, with a little to spare.
				assert(far/l.time<4.2,"%s %.1f"%[d,far/l.time])
			"beat":
				press(g,l.act)
				g.interact()
				assert(g.rise.count==0)
				for i in l.hits:
					while g.rise.clock<l.pace*(i+1)-.03:
						g._physics_process(1./30.)
					assert(g.rise.verb(g)=="Batti")
					g.interact()
			"offer":
				g.health = 20
				press(g,l.act)
				assert(not g.path.lore.has(d) and g.health==20)
				g.health = 100
				g.interact()
				press(g,l.act)
				assert(g.health<=100-l.cost+2)
			"relic":
				press(g,l.act)
		assert(g.path.lore.has(d) and d in g.path.study and g.rise.want=="",d)
		assert(g.panel)
		g.close()
		learnt += 1
	assert(learnt==12)
	# Two at a time.
	g.path.choose("bardo")
	g.path.study = []
	var could: Array = Disciplines.ALL.keys().filter(func(x): return Disciplines.fits(x,g.path.page()))
	assert(g.path.examine(could[0]) and g.path.examine(could[1]) and not g.path.examine(could[2]))
	# -------------------------------------------------------- evolutions
	for e in Evolutions.ALL:
		var page: Dictionary = Evolutions.page(e)
		g.path.lore = {}
		g.path.study = []
		g.path.deeds = {}
		g.path.clues = []
		g.path.risen = []
		g.path.rise = ""
		g.path.renown = 3
		g.path.curse = 0
		g.path.known = [true,false,false]
		g.path.taught = false
		g.path.verses = 0
		g.land.road.tower.ending = 0
		g.sea.ending = 0
		g.sides.sworn = 0
		g.archive.choice = 0
		g.descent.completed = 0
		g.land.road.town.read = 0
		g.path.choose("barbaro")
		for need in page.needs:
			if need[0]=="any":
				for part in need.slice(1):
					if part[0] in ["master","verses"]:
						g.path.choose(Vocations.TRUNKS[part[1]])
		g.rise.told = {}
		assert(not g.rise.ready(g,e) and not g.rise.can_track(g,"rise:"+e),e)
		g.rise.track(g,"rise:"+e)
		assert(g.rise.want=="" and not g.path.evolve(e),e)
		var pending: Array = page.needs.duplicate()
		while pending:
			var need: Array = pending.pop_back()
			assert(g.rise.tell(g,need)!="",e)
			grant(g,need)
			assert(g.rise.met(g,need),"%s %s"%[e,need])
			g.rise.listen(g)
			assert(pending.is_empty() or not g.rise.ready(g,e) or pending.all(func(n): return g.rise.met(g,n)),e)
		assert(e in g.path.clues and e in g.rise.clues(g) and g.rise.ready(g,e),e)
		g.refresh()
		g.rise.track(g,"rise:"+e)
		assert(g.rise.want=="rise:"+e,e)
		if page.rite.place=="senzavolto":
			g.archive.choice = 1
			g.land.road.knocked = true
			g.land.road.keeper = true
			g.land.road.town.met = true
			g.land.road.town.stones = true
			g.refresh()
		var place: Vector3 = g.rise.spot()[0]
		assert(place.distance_to(g.land.walkable(place,place))<.6,e)
		stand(g,place)
		assert(g.rise.verb(g)=="Rito",e)
		g.interact()
		press(g,page.rite.name)
		assert(g.rise.trial=="rite" and g.foes.has(Rise.FIRST) and g.remaining[Rise.FIRST]==page.rite.life,e)
		# A defeat gives it back untouched.
		if e in ["morte","incubi"]:
			g.rise.fallback(g)
			assert(not g.foes.has(Rise.FIRST) and g.rise.trial=="" and not e in g.path.risen)
			stand(g,place)
			g.interact()
			press(g,page.rite.name)
		assert(not g.rise.change(g,""),e)
		g.remaining[Rise.FIRST] = page.rite.life/2
		step(g,.2)
		assert(g.foes.has(Rise.GHOST) and g.foes.has(Rise.GHOST+1),e)
		for key in [Rise.GHOST,Rise.GHOST+1,Rise.FIRST]:
			slay(g,key)
		await process_frame
		await process_frame
		assert(e in g.path.risen and g.path.rise=="" and g.panel and not g.foes.has(Rise.GHOST),e)
		press(g,"Accogli")
		assert(g.path.rise==e and g.rise.want=="" and g.path.title()==page.name,e)
		step(g,.1)
		assert(g.craft.c.evolution==e and g.craft.offers(4),e)
	# ------------------------------------------------- kept, left, taken again
	g.path.earn("lama")
	assert(g.rise.change(g,"lama") and g.path.rise=="lama")
	g.save()
	g.queue_free()
	await process_frame
	g = start(file)
	assert(g.path.rise=="lama" and g.path.risen.size()==2 and g.path.clues.size()>0)
	assert(g.rise.change(g,"") and g.path.rise=="" and "lama" in g.path.risen)
	g.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(file))
	print("PASS rise")
	quit()
