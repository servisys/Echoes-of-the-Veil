extends "res://tests/reame.gd"

# A wide land without a tale to finish (aperto.gd): the journey, the ground,
# the errands, the finds, the map and the save. "-- largo" names the land,
# "--part=0" only the ground, "--part=1" the rest.
func land():
	var args := OS.get_cmdline_user_args()
	return g.land.get(args[0] if args.size() else "largo")

func leave():
	step(.1)
	assert(s.vessel(g).position.distance_to(g.hero.position)<5.)
	# By the black boat one chooses among the lands, elsewhere there is one.
	if s.gate:
		act(s.T.BOARD)
	else:
		assert(g.isle.verb(g)==s.T.BOARD)
		g.interact()
	press(s.T.BOARD_YES if s.gate else s.T.BOARD_NEW)

func run():
	g = preload("res://world.tscn").instantiate()
	g.file = "user://aperto-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	await process_frame
	g.set_physics_process(false)
	s = land()
	assert(not s.open(g) and s.verb(g)=="" and not s.scene)
	g.land.road.rehearse(g,s.id)
	g.refresh()
	var q: Vector3 = s.quay(g)
	g.hero.position = g.land.terra.on(q.x,q.z)
	g.view()
	assert(s.open(g))
	leave()
	assert(g.ride.passive() and g.ride.realm==s)
	var longest := 0.
	for i in 1500:
		var from := Time.get_ticks_usec()
		g._physics_process(1./30.)
		if i>5:
			var took := (Time.get_ticks_usec()-from)/1000.
			longest = maxf(longest,took)
			if took>80.:
				print("step %d: %.0f ms"%[i,took])
		if not g.ride.passive():
			break
	print("longest step of the crossing: %.0f ms"%longest)
	assert(longest<150.)
	assert(not g.ride.passive() and s.built() and s.within(g.hero.position) and g.hero.position.distance_to(s.landing)<.1)
	step(.2)
	assert(s.step==s.DONE and s.scene.stage.visible and s.verb(g)=="Torna")
	assert(g.atlas.space_at(g.hero.position)==g.atlas.ALBA+s.index or g.atlas.known(g.hero.position))
	assert(g.Heroes.where(g.snapshot())==s.T.TITLE)
	var part := OS.get_cmdline_user_args()
	if not "--part=1" in part:
		bounds()
		places()
	if not "--part=0" in part:
		errands()
		if s.id=="arcipelago":
			tide()
		home()
		finds()
		await map()
		saves()
	DirAccess.remove_absolute(g.file)
	g.free()
	await create_timer(.6).timeout
	print("PASS aperto")
	quit()

func errands():
	for i in s.tasks.size():
		var e: Dictionary = s.T.ERRANDS[i]
		take(i)
		match e.kind:
			"gather","seek":
				for k in e.points.size():
					empty()
					stand(e.points[k]+Vector2(.5,1.3))
					step(.1)
					act(e.verb)
					if g.panel:
						g.close()
			"hunt":
				for c in e.camps:
					empty()
					stand(s.camps[c][0]+Vector2(18,0))
					step(.4)
					slay(s.first+c*10)
			"timed":
				lap(i,e)
			"watch":
				watch(i,e)
		finish(i)
	assert(s.tasks.all(func(t): return t==3))

func saves():
	stand(s.T.FOLK[0][2]+Vector2(3,0))
	assert(g.save())
	var data = g.Heroes.read(g.file)
	var tasks: Array = s.tasks.duplicate()
	s.restore(data)
	assert(s.step==s.DONE and s.tasks==tasks and s.lit==15 and s.opened==1023)
	g.who = "Prova"
	var out = g.Heroes.inspect(g.Heroes.encode(g.snapshot()),g.snapshot())
	assert(out!=null and out.get_value("hero","position").distance_to(g.hero.position)<.1)
	for bad in [null,-4,"x",[9,"x"],99]:
		for key in s.KEPT:
			data.set_value(s.id,key,bad)
		s.restore(data)
		assert(s.step in [s.CALL,s.DONE] and s.tasks.size()==tasks.size() and s.tasks.all(func(t): return t>=0 and t<=3) and s.tracked==-1 and s.ending==0)
	data.erase_section(s.id)
	s.restore(data)
	assert(s.step==s.CALL and s.lit==0 and s.tasks.all(func(t): return t==0))

# As in reame.gd, but whoever finds a long wall walks further along it.
func walk(goal: Vector3,limit: float) -> bool:
	var last: Vector3 = g.hero.position
	var stuck := 0
	var side := -1.
	var tries := 0
	for i in int(limit*15):
		var here: Vector3 = g.hero.position
		if here.slide(Vector3.UP).distance_to(goal.slide(Vector3.UP))<2.6:
			return true
		var way: Vector3 = (s.next(g,goal)-here).slide(Vector3.UP).limit_length(.38)
		if stuck>0:
			stuck -= 1
			way = way.rotated(Vector3.UP,1.5*side)
		g.hero.position = g.land.walkable(here,here+way)
		if i%10==9:
			if last.distance_to(g.hero.position)<1. and stuck<=0:
				tries += 1
				stuck = 14+tries*8
				side = -side
			last = g.hero.position
	print("stopped at ",g.hero.position-s.C," toward ",goal-s.C)
	return false

func bounds():
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 40:
		var p: Vector3 = s.spot([s.T.FOLK[0][2],s.camps[1][0],s.camps[4][0],s.T.HOARDS[i%s.T.HOARDS.size()]][i%4])
		var way := Vector3.FORWARD.rotated(Vector3.UP,rng.randf()*TAU)
		for k in 420:
			p = g.land.walkable(p,p+way*.7)
			var q: Vector3 = p-s.C
			assert(p.is_finite() and absf(q.x)<=s.Ground.EAST+3. and absf(q.z)<=s.Ground.FAR+3.,str(q))

# On horseback where it is asked, at a gallop that does not find the best line.
func lap(i: int,e: Dictionary):
	if not e.get("horse",false):
		super.lap(i,e)
		return
	stand(e.points[0]+Vector2(0,1.4))
	step(.1)
	assert(s.marks[i]==0,"not on foot")
	var foot: int = g.ride.mode
	for go in 2:
		g.ride.mode = g.ride.HORSE
		s.race(g,1./30.,i,e)
		assert(s.lap>=0. and s.marks[i]==1)
		var took := 0.
		for k in 60*30:
			var goal: Vector3 = s.spot(e.points[mini(s.marks[i],e.points.size()-1)])
			var here: Vector3 = g.hero.position
			if go:
				g.hero.position = g.land.walkable(here,here+(goal-here).slide(Vector3.UP).limit_length(.75*g.ride.GALLOP/30.))
			s.race(g,1./30.,i,e)
			took = maxf(took,s.lap)
			if s.tasks[i]==2 or s.marks[i]==0:
				break
		if not go:
			assert(s.tasks[i]==1,"standing still does not win")
		else:
			print("%s: %.0f s of %.0f"%[e.task,took,e.lap])
			assert(s.tasks[i]==2 and took<e.lap-1.)
		stand(e.points[0]+Vector2(0,1.4))
	g.ride.mode = foot

# The high tide takes whoever stays on the sand, not whoever goes up, and
# leaves the sea where it was.
func tide():
	var life = g.vite.called("arcipelago")
	for low in [true,false]:
		empty()
		life.start_event(g,"marea")
		var full: int = g.health
		var least := full
		var top := 0.
		for i in 80*30:
			empty()
			g.guard = 0.
			g.hero.position = s.spot(Vector2(-42,34) if low else Vector2(-84,64))
			g._physics_process(1./30.)
			least = mini(least,g.health)
			g.health = full
			top = maxf(top,life.lift)
			if life.event!="marea":
				break
		assert(top>.95 and life.lift==0. and life.event!="marea",str([top,life.lift]))
		assert(least<full if low else least==full,"low" if low else "high")
		assert(is_equal_approx(s.scene.sea.position.y,s.Land.SEA))
