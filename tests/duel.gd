extends SceneTree

# The slow fight of ?prova=scontro. A player who reads the warnings must win
# every pack with each kind of answer, one who ignores them must fall, and the
# public fight must not notice that any of this exists.
const Guide = preload("res://combat_guide.gd")
const STEP := 1./30.
var g

func _initialize():
	run.call_deferred()

func pass_time(seconds: float,seen: Callable=func(): return false) -> bool:
	for i in int(seconds/STEP):
		g._physics_process(STEP)
		if seen.call():
			return true
	return false

func touch(at: Vector2,down: bool):
	var e := InputEventScreenTouch.new()
	e.index = 0
	e.position = at
	e.pressed = down
	root.push_input(e,true)

func walk(way: Vector3):
	g.stick = Vector2(way.x,way.z).normalized().rotated(g.yaw)

# Plays until the packs are beaten or the hero falls. Returns seconds for each.
func play(careful: bool) -> Array:
	var times := []
	var clock := 0.
	var start := 0.
	var falls: int = g.duel.falls
	while clock<420. and g.duel.falls==falls and times.size()<g.duel.PACKS.size():
		var f = g.battle_bar.current()
		var here: Vector3 = g.hero.position
		g.stick = Vector2.ZERO
		if not g.duel.fighting:
			start = clock
			if g.health>=100 and g.duel.energy>=100.:
				walk(g.duel.target(g)-here)
		else:
			if careful and Guide.exposed(g,here):
				var out := Guide.exit_vector(g)
				if out!=Vector3.ZERO:
					walk(out)
			elif f and f.actor.position.distance_to(here)>g.duel.reach(g,f)-.3:
				var to: Vector3 = f.actor.position-here
				if not careful or not Guide.exposed(g,here+to.normalized()*.5):
					walk(to)
			if careful:
				var singer = g.duel.singer(g)
				if singer and singer.duration-singer.wind>.7 and g.parry_wait<=0.:
					g.action(KEY_V)
				if g.health<45:
					g.action(KEY_H)
				if f and f.cracks>1 and g.echo<=0.:
					g.action(KEY_K)
			g.action(KEY_J)
		var before: int = g.duel.beaten.size()
		g._physics_process(STEP)
		clock += STEP
		if g.duel.beaten.size()>before:
			times.append(clock-start)
	return times

func run():
	seed(11)
	g = preload("res://world.tscn").instantiate()
	g.file = "user://duel-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame
	# The public fight: no energy, no plates, the old recharge.
	assert(not g.duel.on and g.duel.hud==null and g.encounter.modulate.a==1.)
	g.attack(true)
	assert(g.echo>3. and g.echo<=6. and g.duel.energy==g.duel.FULL)
	g.evade()
	assert(g.dash<1.6 and g.duel.energy==g.duel.FULL)
	pass_time(1.)
	g.land.road.rehearse(g,"scontro")
	g.file = ""
	await process_frame
	assert(g.duel.on and g.panel and g.panel.name=="Duel" and g.foes.size()==5)
	var d = g.duel
	d.choose(g,0)
	assert(not g.panel and g.path.job==0)
	# A tap on the enemy chooses it and wakes nobody. The weapon does the rest.
	g.skin.fingers()
	var foe = g.foes[d.FIRST]
	g.hero.position = foe.actor.position+Vector3(0,0,2.2)
	pass_time(.2)
	assert(foe.alert and g.battle_bar.current()==foe)
	foe.wait = 60.
	var life: int = g.remaining[foe.key]
	assert(pass_time(3.,func(): return g.remaining[foe.key]<life))
	assert(foe.cracks==0)
	# Colpo costs energy, opens a crack and imposes a pause.
	d.energy = 100.
	pass_time(1.,func(): return g.strike<=0.)
	g.action(KEY_J)
	assert(d.energy==70. and d.gcd==d.PACE)
	g.action(KEY_J)
	assert(d.energy==70.)
	pass_time(.4)
	assert(foe.cracks==1)
	# Eco bursts the cracks: it wounds more than without them.
	var wounds := []
	for cracks in [0,3]:
		g.remaining[foe.key] = foe.vital
		foe.cracks = cracks
		foe.fading = 9.
		g.echo = 0.
		d.gcd = 0.
		d.energy = 100.
		d.swing = 9.
		pass_time(.5)
		life = g.remaining[foe.key]
		d.gcd = 0.
		g.action(KEY_K)
		assert(g.echo>5.)
		pass_time(.6)
		assert(foe.cracks==0)
		wounds.append(life-g.remaining[foe.key])
	assert(wounds[1]>=wounds[0]+60)
	# Without energy nothing leaves.
	d.energy = 5.
	d.gcd = 0.
	g.dash = 0.
	g.action(KEY_J)
	g.action(KEY_L)
	assert(d.gcd==0. and g.dash==0. and g.roll==0.)
	# The ground is left by walking or by dodging, never by interrupting.
	d.energy = 100.
	g.parry_wait = 0.
	foe.begin("falciata",g.hero.position)
	assert(foe.contains(g.hero.position) and d.singer(g)==null)
	g.action(KEY_V)
	assert(foe.wind>0. and g.parry_wait==0.)
	foe.wind = 0.
	foe.warning.hide()
	# A chant is broken from the button on the glass.
	foe.begin("rintocco",g.hero.position)
	g.view()
	var spot: Vector2 = g.deck.center(KEY_V)
	assert(g.deck.at(spot)==KEY_V and d.ready(g,KEY_V) and not foe.contains(g.hero.position))
	touch(spot,true)
	touch(spot,false)
	assert(foe.wind==0. and foe.root>2. and g.parry_wait==d.BREAK_REST and g.riposte>0.)
	# A chant left alone wounds, wherever one stands.
	foe.root = 0.
	g.health = 100
	g.guard = 0.
	foe.begin("rintocco",g.hero.position)
	pass_time(3.)
	assert(g.health<85)
	# The mourner heals the companion who has lost most.
	d.restart(g)
	var mourner = g.foes[d.FIRST+11]
	var friend = g.foes[d.FIRST+10]
	g.remaining[friend.key] = 200
	assert(mourner.choose(g)=="ricuce" and mourner.wounded(g)==friend)
	# Going away calms the pack and heals it.
	d.rouse(g,1)
	g.hero.position = d.HOME+Vector3.BACK*4.
	friend.actor.position = Vector3(0,0,-80)
	pass_time(.2)
	assert(not friend.alert and g.remaining[friend.key]==friend.vital)
	# The whole road, read well and then badly.
	d.restart(g)
	var times := play(true)
	assert(times.size()==4 and times[0]>9. and times[0]<25. and times[3]>50. and times[3]<130.)
	d.choose(g,1)

	assert(d.beaten.is_empty() and g.health==100)
	times = play(false)
	assert(times.size()<4 and d.falls==1 and g.panel)
	g.free()
	print("PASS duel")
	quit()
