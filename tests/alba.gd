extends SceneTree

# The eastern shore: the crossing, the three nails, the last fight, the three
# mornings, every errand, the save and the map.
const Foe = preload("res://alba_foe.gd")
const Scene = preload("res://alba_scena.gd")
const Ground = preload("res://alba_terra.gd")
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

func run():
	g = preload("res://world.tscn").instantiate()
	g.file = "user://alba-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	await process_frame
	g.set_physics_process(false)
	s = g.alba
	assert(not s.open(g) and s.verb(g)=="" and not s.guiding(g) and not s.scene)
	g.land.road.rehearse(g,"alba")
	g.refresh()
	assert(s.open(g) and s.guiding(g) and g.waypoint()==g.isle.BOAT and not s.scene)
	# The boat asks where to, and the shore is ready when it lands.
	g.hero.position = g.isle.BOAT
	g.view()
	assert(g.isle.verb(g)=="Salpa")
	g.interact()
	press("Verso la luce rosa")
	assert(g.ride.passive() and g.ride.far)
	var longest := 0.
	for i in 900:
		var from := Time.get_ticks_usec()
		g._physics_process(1./30.)
		if i>5:
			longest = maxf(longest,(Time.get_ticks_usec()-from)/1000.)
		if not g.ride.passive():
			break
	print("longest step of the crossing: %.0f ms"%longest)

	# The land rises a piece at a time, or the picture would stop.
	assert(longest<150.)
	assert(not g.ride.passive() and s.built() and s.within(g.hero.position) and g.hero.position.distance_to(s.LAND)<.1)
	step(.2)
	assert(s.step==s.MEET and s.scene.stage.visible and s.people.size()==7 and s.verb(g)=="Torna")
	assert(g.atlas.space_at(g.hero.position)==g.atlas.ALBA and g.atlas.known(g.hero.position) and g.Heroes.where(g.snapshot())=="Terre dell’Alba")
	# Nobody leaves the shore, whichever way they go.
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 40:
		var p: Vector3 = s.spot([Vector2(-60,10),Vector2(100,0),Vector2(-20,100),Vector2(60,-80)][i%4])
		var way := Vector3.FORWARD.rotated(Vector3.UP,rng.randf()*TAU)
		for k in 420:
			p = g.land.walkable(p,p+way*.7)
			var q: Vector3 = p-s.C
			assert(p.is_finite() and q.x<=Ground.EAST+3. and q.x>=Ground.shore(q.z)-17. and absf(q.z)<=Ground.FAR+3.,str(q))
	# Guided to every place and back.
	var goals: Array = [s.GINEPRO+Vector2(2,1),Ground.DIAL+Vector2(0,10),Ground.GLASS+Vector2(0,-9),Ground.NAVE+Vector2(-19,0),Ground.FACE+Vector2(-6,0),Ground.FARM+Vector2(-2.6,.6)]
	for p in s.HOMES+Scene.PROOFS+Scene.COMBS+Scene.HOARDS+Scene.NOOKS:
		goals.append(p+Vector2(0,1.8))
	for p in Scene.TOWERS:
		goals.append(p+Vector2(0,3.4))
	for c in s.CAMPS:
		goals.append(c[0])
	for p in goals:
		stand(Vector2(-168,13))
		assert(walk(s.spot(p),150.),"to %s"%p)
		assert(walk(s.LAND+Vector3(3,0,0),150.),"home from %s"%p)
	# Ginepro, and what he asks.
	beside(s.spot(s.GINEPRO))
	act("Parla")
	press("Che cosa è successo?")
	assert(s.step==s.NAILS)
	press("Tolgo i tre chiodi")
	# The mirrors.
	for i in 3:
		stand(Scene.MIRRORS[i]+Vector2(1.6,.5))
		var n := 0
		while s.turns[i] and n<7:
			act("Gira")
			n += 1
		assert(n in [2,3,4])
	assert(s.nails==1)
	# The hourglass: outside the ring it starts again.
	stand(Ground.GLASS+Vector2(4.4,0))
	act("Capovolgi")
	step(3.)
	assert(s.pour>2. and g.foes.keys().filter(func(k): return k>=s.WAVES and k<=s.LAST).size()==3)
	stand(Ground.GLASS+Vector2(0,-19))
	step(.1)
	assert(s.pour<0. and not g.foes.keys().any(func(k): return k>=s.WAVES and k<s.AMBUSH))
	stand(Ground.GLASS+Vector2(4.4,0))
	act("Capovolgi")
	step(48.)
	assert(s.nails==3)
	# The pendulum: the blades push back whoever does not wait.
	empty()
	stand(Ground.NAVE+Vector2(-9,0))
	g.guard = 0.
	var was: int = g.health
	for i in 60:
		g.guard = 0.
		s.swing += 1./30.
		s.pendulum(g)
		if g.health<was:
			break
	assert(g.health<was and g.hero.position.x<s.spot(Ground.NAVE).x-10.5)
	stand(Ground.NAVE+Vector2(14.6,0))
	act("Tira")
	assert(s.nails==7 and s.step==s.DUEL)
	# A late one gets up again unless somebody steps on his watch.
	stand(s.CAMPS[4][0]+Vector2(20,0))
	step(.4)
	assert(g.foes.has(s.FIRST+40))
	var key: int = s.FIRST+40
	slay(key)
	assert(not g.foes.has(key) and s.watches.size()==1)
	g.hero.position += Vector3(6,0,0)
	step(3.6)
	assert(g.foes.has(key) and s.watches.is_empty())
	slay(key)
	g.hero.position = s.watches[0].at
	step(.1)
	assert(s.watches.is_empty() and not g.foes.has(key) and s.rests[key]>300.)
	empty()
	# Costanza.
	stand(Ground.FACE+Vector2(-11,0))
	step(.2)
	assert(g.panel)
	press("Preparati")
	step(.3)
	assert(g.foes.has(s.BOSS))
	g.remaining[s.BOSS] = g.foes[s.BOSS].vital/3
	step(1.)
	assert(s.pace<0.)
	# The hand hurts, but never kills.
	g.health = 5
	g.guard = 0.
	s.bruise = 0.
	var out := Vector2(sin(s.minute),-cos(s.minute))*8.
	g.hero.position = s.spot(Ground.FACE+out)
	s.duel(g,.001)
	assert(g.health==1)
	g.health = 100
	slay(s.BOSS)
	assert(s.step==s.CHOICE)
	empty()
	step(.2)
	beside(s.spot(s.MOTHER))
	act("Avvicinati")
	press("Dona un’ora")
	assert(s.step==s.DONE and s.ending==3 and g.loot.bonus(g,"difesa")>=3)
	g.close()
	step(.3)
	assert(not s.awake(Foe.LATE) and s.scene.water.get_shader_parameter("flow")==1.)
	for i in 3:
		s.ending = i+1
		g.refresh()
		step(.1)
	errands()
	await places()
	saves()
	DirAccess.remove_absolute(g.file)
	g.free()
	await create_timer(.6).timeout
	print("PASS alba")
	quit()

func take(i: int,yes: String):
	empty()
	beside(s.people[i].position)
	step(.1)
	act("Parla")
	press(yes)
	assert(s.tasks[i]==1 and s.tracked==i)
	if g.panel:
		g.close()
	g.quest.describe(g)

func finish(i: int,answer:=""):
	assert(s.tasks[i]==2,s.T.TASKS[i])
	empty()
	beside(s.people[i].position)
	step(.1)
	act("Parla")
	if answer:
		press(answer)
	assert(s.tasks[i]==3)
	g.close()

func errands():
	s.ending = 0
	s.step = s.NAILS
	g.refresh()
	take(s.BREAD,"Prendo il miele")
	for i in 3:
		empty()
		stand(Scene.COMBS[i]+Vector2(.6,1.6))
		act("Prendi")
		assert(s.bees>0.)
	stand(Vector2(-60,Ground.brook(-60)))
	step(.1)
	assert(s.bees==0.)
	finish(s.BREAD)
	take(s.HIDE,"Conto fino a cento")
	for i in 4:
		stand(Scene.NOOKS[i]+Vector2(.8,1.2))
		step(.1)
		act("Trovata")
		if g.panel:
			g.close()
	finish(s.HIDE)
	take(s.CAPTAIN,"Leggo le tre carte")
	for i in 3:
		stand(Scene.PROOFS[i]+Vector2(.4,1.5))
		act("Leggi")
		g.close()
	finish(s.CAPTAIN,"Scrivi la verità")
	assert(s.verdict==1)
	take(s.MIDWIFE,"Ti accompagno")
	for i in 900:
		empty()
		g.hero.position = s.hold(s.people[s.MIDWIFE].position,s.people[s.MIDWIFE].position+Vector3(-2,0,1))
		step(.1)
		if not s.walking:
			break
	finish(s.MIDWIFE)
	take(s.WATCHES,"Li riporto io")
	for c in s.THIEVES:
		empty()
		stand(s.CAMPS[c][0]+Vector2(18,0))
		step(.3)
		slay(s.FIRST+c*10)
	finish(s.WATCHES)
	# The lap, ridden along the straight line from fire to fire.
	take(s.RACE,"Provo")
	stand(Scene.RACE[0]+Vector2(-14,3))
	step(.1)
	g.ride.fetch(g)
	g.ride.steed.position = g.hero.position
	g.ride.mounted(g)
	g.ride.heading = -PI*.5
	var took := 0.
	for i in 2400:
		empty()
		var goal: Vector3 = s.spot(Scene.RACE[s.lantern])
		var way: Vector3 = (goal-g.hero.position).slide(Vector3.UP).normalized()
		g.running = true
		g.hero.position = g.ride.gallop(g,1./30.,way)
		if s.lap>=0.:
			took = s.lap
		s.gallop(g,1./30.)
		if s.tasks[s.RACE]==2:
			break
	print("a clean lap takes %.0f s of %.0f"%[took,s.LAP])
	assert(took<s.LAP-4.)
	g.ride.leave(g)
	finish(s.RACE)
	take(s.LETTERS,"Le consegno io")
	assert(s.target(g)==s.LAND)
	stand(Vector2(-191,14))
	act("Torna")
	assert(g.ride.passive() and not g.ride.out)
	g.ride.finish(g)
	step(.2)
	assert(not s.inside and not s.scene.stage.visible and g.hero.position.distance_to(g.isle.BOAT)<.2)
	assert(g.land.atmosphere.sky.sky_material.get_shader_parameter("hour")==0 and is_equal_approx(g.land.atmosphere.fog_density,g.land.HAZE))
	for i in 3:
		empty()
		g.hero.position = g.lands.actors[s.READERS[i]].position+Vector3(1.4,0,.6)
		g.view()
		assert(s.reader(g)==i)
		act("Consegna")
		g.close()
	assert(s.tasks[s.LETTERS]==2 and s.target(g)==g.isle.BOAT)
	s.tasks[s.LETTERS] = 3
	s.tracked = -1

func places():
	stand(Vector2(-150,12))
	step(.2)
	for i in Scene.TOWERS.size():
		empty()
		stand(Scene.TOWERS[i]+Vector2(0,3.3))
		act("Accendi")
	for i in Scene.HOARDS.size():
		empty()
		stand(Scene.HOARDS[i]+Vector2(0,1.5))
		act("Apri")
	assert(s.lit==15 and s.opened==1023 and s.entries(g).size()==1)
	assert(s.refuge(s.spot(Vector2(180,-120))).distance_to(s.spot(Scene.TOWERS[1]))<4.)
	# The horse comes here too, the map opens, the diary lists the shore.
	stand(Vector2(-150,12))
	assert(g.ride.outdoors(g))
	g.atlas.open(g)
	assert(g.panel.name=="Atlas" and g.panel.space==g.atlas.ALBA)
	await process_frame
	g.panel.look(false)
	assert(g.panel.pins.size()>4,str(g.panel.pins.size()))
	g.panel.look(true)
	g.close()
	assert(preload("res://pages.gd").new()!=null)

func saves():
	s.step = s.DONE
	s.ending = 2
	stand(Vector2(100,2))
	assert(g.save())
	var data = g.Heroes.read(g.file)
	var tasks: Array = s.tasks.duplicate()
	s.restore(data)
	assert(s.step==s.DONE and s.ending==2 and s.tasks==tasks and s.lit==15 and s.opened==1023 and s.verdict==1)
	g.who = "Prova"
	var out = g.Heroes.inspect(g.Heroes.encode(g.snapshot()),g.snapshot())
	assert(out!=null and out.get_value("hero","position").distance_to(g.hero.position)<.1 and out.get_value("alba","ending")==2)
	# Nothing wild gets in.
	for bad in [null,-4,"x",[9,"x"],99]:
		for key in ["step","nails","ending","tasks","marks","finds","verdict","lit","opened","tracked","spoken"]:
			data.set_value("alba",key,bad)
		s.restore(data)
		assert(s.step>=0 and s.step<=s.DONE and s.tasks.size()==7 and s.tasks.all(func(t): return t>=0 and t<=3) and s.tracked==-1 and s.ending<=3)
	data.erase_section("alba")
	s.restore(data)
	assert(s.step==s.CALL and s.nails==0 and s.lit==0 and s.tasks==[0,0,0,0,0,0,0])
