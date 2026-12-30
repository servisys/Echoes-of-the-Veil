extends SceneTree

const Quests = preload("res://quests.gd")
# What every newer land must do: the journey without a stop in the picture,
# nobody out of bounds, every place within reach, the errands, the save and
# the map. nevi.gd and palude.gd add their trials and their last fight.
var g
var s
func _initialize():
	run.call_deferred()

func step(seconds: float,safe:=true):
	for i in int(seconds*30):
		if safe:
			g.guard = 1.
		g._physics_process(1./30.)

func press(label: String):
	for b in g.panel.find_children("*","Button",true,false):
		if b.get_meta("answer","")==label or label in b.text:
			b.pressed.emit()
			return
	assert(false,label)

func stand(p: Vector2):
	g.hero.position = s.spot(p)
	g.view()

func beside(at: Vector3):
	g.hero.position = s.hold(at,at+Vector3(1.4,0,.6))
	g.view()

# On the glass "Agisci" shows only where something answers.
func act(word: String):
	assert(s.verb(g)==word,"%s, not %s"%[s.verb(g),word])
	g.quest.describe(g)
	g.speaker.follow(g)
	assert(g.speaker.verb==word and g.deck.offered(KEY_E))
	g.interact()

func slay(key: int):
	g.battle_bar.clear()
	g.cancel_motion()
	g.strike = 0.
	g.echo = 0.
	g.remaining[key] = 1
	g.hero.position = g.land.walkable(g.foes[key].actor.position,g.foes[key].actor.position+Vector3(0,0,1.5))
	g.attack(false)
	g.impact.advance(g,.72)

func empty():
	for key in g.foes.keys():
		g.land.road.remove(g,key)

# Follows the arrow; sideways for a moment when something is in the way.
func walk(goal: Vector3,limit: float) -> bool:
	var last: Vector3 = g.hero.position
	var stuck := 0
	var side := -1.
	for i in int(limit*15):
		var here: Vector3 = g.hero.position
		if here.slide(Vector3.UP).distance_to(goal.slide(Vector3.UP))<2.6:
			return true
		var way: Vector3 = (s.next(g,goal)-here).slide(Vector3.UP).limit_length(.38)
		if stuck>0:
			stuck -= 1
			way = way.rotated(Vector3.UP,1.3*side)
		g.hero.position = g.land.walkable(here,here+way)
		if i%10==9:
			if last.distance_to(g.hero.position)<1. and stuck<=0:
				stuck = 14
				side = -side
			last = g.hero.position
	print("stopped at ",g.hero.position-s.C," toward ",goal-s.C)
	return false


# What each land adds.
func land():
	return null

func leave():
	pass

func story():
	pass

func run():
	g = preload("res://world.tscn").instantiate()
	g.file = "user://reame-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	await process_frame
	g.set_physics_process(false)
	s = land()
	assert(not s.open(g) and s.verb(g)=="" and not s.guiding(g) and not s.scene)
	g.land.road.rehearse(g,"alba")
	g.alba.tracked = -1
	g.refresh()
	assert(s.open(g) and not s.guiding(g))
	s.track(g)
	assert(s.guiding(g) and g.waypoint()==s.quay(g) and not s.scene)
	g.quest.describe(g)
	step(.1)
	leave()
	assert(g.ride.passive() and g.ride.realm==s and s.step==s.MEET)
	var longest := 0.
	for i in 1500:
		var from := Time.get_ticks_usec()
		g._physics_process(1./30.)
		if i>5:
			longest = maxf(longest,(Time.get_ticks_usec()-from)/1000.)
		if not g.ride.passive():
			print("crossing: %.0f s"%(i/30.))
			break
	print("longest step of the crossing: %.0f ms"%longest)
	assert(longest<150.)
	assert(not g.ride.passive() and s.built() and s.within(g.hero.position) and g.hero.position.distance_to(s.landing)<.1)
	step(.2)
	assert(s.scene.stage.visible and s.verb(g)=="Torna" and s.people.size()==s.T.FOLK.size())
	assert(g.atlas.space_at(g.hero.position)==g.atlas.ALBA+s.index and g.atlas.known(g.hero.position) and g.Heroes.where(g.snapshot())==s.T.TITLE)
	bounds()
	places()
	# The story, as whoever leads the village tells it.
	empty()
	beside(s.spot(s.T.FOLK[s.elder()][2]))
	step(.1)
	act("Parla")
	press(s.T.WISE_ASK)
	assert(s.step==s.TRIALS)
	press(s.T.WISE_YES)
	story()
	endings()
	errands()
	home()
	finds()
	await map()
	saves()
	DirAccess.remove_absolute(g.file)
	g.free()
	await create_timer(.6).timeout
	print("PASS "+s.id)
	quit()

# Nobody leaves, whichever way they go.
func bounds():
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 40:
		var p: Vector3 = s.spot([s.T.FOLK[0][2],s.sites[0],s.sites[2],s.arena][i%4])
		var way := Vector3.FORWARD.rotated(Vector3.UP,rng.randf()*TAU)
		for k in 420:
			p = g.land.walkable(p,p+way*.7)
			var q: Vector3 = p-s.C
			assert(p.is_finite() and absf(q.x)<=s.Ground.EAST+3. and absf(q.z)<=s.Ground.FAR+3.,str(q))

func places():
	var goals: Array = [] if s.sites.is_empty() else [s.arena+Vector2(-6,0)]
	for f in s.T.FOLK:
		goals.append(f[2]+Vector2(0,1.8))
	for p in s.sites:
		goals.append(p+Vector2(0,2.))
	for p in s.T.HOARDS:
		goals.append(p+Vector2(0,1.8))
	for t in s.T.TOWERS:
		goals.append(t[0]+Vector2(0,3.4))
	for c in s.camps:
		goals.append(c[0])
	for e in s.T.ERRANDS:
		for p in e.get("points",[]):
			goals.append(p+Vector2(.4,1.7))
	for p in goals:
		g.hero.position = s.landing
		assert(walk(s.spot(p),170.),"to %s"%p)
		assert(walk(s.landing+Vector3(3,0,0),170.),"home from %s"%p)

func endings():
	assert(s.step==s.CHOICE)
	empty()
	step(.2)
	beside(s.spot(s.T.FOLK[s.fallen()][2]))
	g.quest.describe(g)
	act("Avvicinati")
	press(s.T.CHOICES[2][0])
	assert(s.step==s.DONE and s.ending==3)
	g.close()
	step(.3)
	for i in 3:
		s.ending = i+1
		g.refresh()
		step(.1)
		for key in s.T.GIFTS[i+1]:
			assert(g.loot.bonus(g,key)>=s.T.GIFTS[i+1][key])
		beside(s.spot(s.T.FOLK[s.elder()][2]))
		step(.1)
		act("Parla")
		assert(g.panel)
		g.close()

func take(i: int):
	empty()
	beside(s.people[i].position)
	step(.1)
	act("Parla")
	press(s.T.ERRANDS[i].yes)
	assert(s.tasks[i]==1 and s.tracked==i)
	if g.panel:
		g.close()
	g.quest.describe(g)
	diary(i)

# The errand is in the list of the diary, which can put it aside and take it up.
func diary(i: int):
	var id: String = s.tag+str(i)
	var lines := Quests.list(g)
	assert(lines[0].id==id and lines[0].followed and lines[0].has("quit"),str(lines[0].id))
	assert(lines.any(func(e): return e.id==s.tag+"Story" and not e.followed) or s.step==s.DONE)
	assert(lines.all(func(e): return e.off==not e.id.begins_with(s.tag)))
	Quests.rest(g)
	assert(s.tracked<0 and s.tasks[i]==1)
	Quests.follow(g,id)
	assert(s.tracked==i and Quests.now(g)==id)

func finish(i: int):
	var e: Dictionary = s.T.ERRANDS[i]
	assert(s.tasks[i]==2,e.task)
	empty()
	beside(s.people[i].position)
	step(.1)
	act("Parla")
	if e.has("ends"):
		press(e.ends[1][0])
		assert(s.answers[i]==2)
	assert(s.tasks[i]==3 and s.tracked!=i)
	g.close()
	beside(s.people[i].position)
	act("Parla")

func errands():
	s.ending = 0
	s.step = s.TRIALS
	s.nails = 0
	g.refresh()
	for i in s.tasks.size():
		var e: Dictionary = s.T.ERRANDS[i]
		take(i)
		match e.kind:
			"gather","seek":
				for k in e.points.size():
					empty()
					stand(e.points[k]+Vector2(.5,1.3))
					step(.1)
					assert(s.scene.things[i][k].visible)
					act(e.verb)
					if g.panel:
						g.close()
			"hunt":
				for c in e.camps:
					empty()
					stand(s.camps[c][0]+Vector2(18,0))
					step(.4)
					assert(g.foes.has(s.first+c*10) and g.foes[s.first+c*10].chief())
					slay(s.first+c*10)
			"timed":
				lap(i,e)
			"watch":
				watch(i,e)
		finish(i)
	assert(s.tasks.all(func(t): return t==3))

# At the pace of a hero who runs, from lamp to lamp.
func lap(i: int,e: Dictionary):
	stand(e.points[0]+Vector2(0,1.4))
	step(.1)
	assert(s.lap>=0. and s.marks[i]==1)
	stand(e.points[0]+Vector2(0,9.))
	for k in 40*30:
		empty()
		step(1./30.)
	assert(s.marks[i]==0,"the first goes out")
	stand(e.points[0]+Vector2(0,1.4))
	var took := 0.
	for k in 60*30:
		empty()
		var goal: Vector3 = s.spot(e.points[mini(s.marks[i],e.points.size()-1)])
		var here: Vector3 = g.hero.position
		g.hero.position = g.land.walkable(here,here+(goal-here).slide(Vector3.UP).limit_length(5.4*1.55/30.))
		s.race(g,1./30.,i,e)
		took = maxf(took,s.lap)
		if s.tasks[i]==2:
			break
	print("%s: %.0f s of %.0f"%[e.task,took,e.lap])
	assert(s.tasks[i]==2 and took<e.lap-3.)

func watch(i: int,e: Dictionary):
	stand(e.points[0]+Vector2(1.4,1.2))
	act(e.verb)
	assert(s.lap>=0.)
	step(6.)
	assert(g.foes.keys().any(func(k): return k>=s.first+s.WAVES and k<=s.first+s.LAST))
	stand(e.points[0]+Vector2(0,e.ring+5.))
	step(.1)
	assert(s.lap<0. and s.tasks[i]==1 and not g.foes.keys().any(func(k): return k>=s.first+s.WAVES and k<=s.first+s.LAST))
	stand(e.points[0]+Vector2(1.4,1.2))
	act(e.verb)
	for k in int(e.lap)+1:
		step(1.)
	assert(s.tasks[i]==2)

# Back to the valley, which must look as before.
func home():
	empty()
	s.tracked = -1
	g.hero.position = s.landing
	g.view()
	act("Torna")
	assert(g.ride.passive() and not g.ride.out)
	g.ride.finish(g)
	step(.2)
	assert(not s.inside and not s.scene.stage.visible and g.hero.position.distance_to(s.quay(g))<.3)
	assert(g.land.atmosphere.sky.sky_material.get_shader_parameter("hour")==0)
	# The open lands have a thinner mist of their own.
	assert(s.gate or is_equal_approx(g.land.atmosphere.fog_density,g.land.HAZE))
	assert(not g.foes.keys().any(func(k): return k>=s.first and k<=s.first+s.LAST))

func finds():
	stand(s.T.FOLK[0][2]+Vector2(3,0))
	step(.2)
	for t in s.T.TOWERS:
		empty()
		stand(t[0]+Vector2(0,3.3))
		act("Accendi")
	for p in s.T.HOARDS:
		empty()
		stand(p+Vector2(0,1.5))
		act("Apri")
	assert(s.lit==15 and s.opened==1023 and s.entries(g).size()==1)
	assert(s.refuge(s.spot(s.T.TOWERS[1][0])).distance_to(s.spot(s.T.TOWERS[1][0]))<4.)

func map():
	stand(s.T.FOLK[0][2]+Vector2(3,0))
	assert(g.ride.outdoors(g))
	g.atlas.open(g)
	assert(g.panel.name=="Atlas" and g.panel.space==g.atlas.ALBA+s.index)
	await process_frame
	g.panel.look(false)
	assert(g.panel.pins.size()>4,str(g.panel.pins.size()))
	g.panel.look(true)
	g.close()

func saves():
	s.step = s.DONE
	s.ending = 2
	stand(s.T.FOLK[0][2]+Vector2(3,0))
	assert(g.save())
	var data = g.Heroes.read(g.file)
	var tasks: Array = s.tasks.duplicate()
	s.restore(data)
	assert(s.step==s.DONE and s.ending==2 and s.tasks==tasks and s.lit==15 and s.opened==1023 and s.answers.max()==2)
	g.who = "Prova"
	var out = g.Heroes.inspect(g.Heroes.encode(g.snapshot()),g.snapshot())
	assert(out!=null and out.get_value("hero","position").distance_to(g.hero.position)<.1 and out.get_value(s.id,"ending")==2)
	# Nothing wild gets in.
	for bad in [null,-4,"x",[9,"x"],99]:
		for key in s.KEPT:
			data.set_value(s.id,key,bad)
		s.restore(data)
		assert(s.step>=0 and s.step<=s.DONE and s.tasks.size()==6 and s.tasks.all(func(t): return t>=0 and t<=3) and s.tracked==-1 and s.ending<=3)
	data.erase_section(s.id)
	s.restore(data)
	assert(s.step==s.CALL and s.nails==0 and s.lit==0 and s.tasks==[0,0,0,0,0,0])
