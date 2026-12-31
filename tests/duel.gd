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

# Every ability already presented, so that no page stops the fight.
func teach_all():
	for step in g.duel.Lore.STEPS:
		for key in step:
			g.duel.seen[g.duel.Lore.shown(g,key)] = true

func press(key: int):
	if key in [KEY_5,KEY_6,KEY_7]:
		g.battle_bar.activate(4+key-KEY_5)
	elif key:
		g.action(key)

# Plays until the packs are beaten or the hero falls. Who is careful leaves the
# marked ground and follows the advice on the screen. Returns seconds for each.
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
			if g.health>=100 and g.duel.energy>=100. and g.duel.due<=0.:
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
			if not careful:
				g.action(KEY_J)
			elif g.duel.casting.is_empty():
				press(g.duel.advised)
		var before: int = g.duel.beaten.size()
		g._physics_process(STEP)
		clock += STEP
		if g.duel.beaten.size()>before:
			times.append(clock-start)
	return times

func run():
	seed(11)
	# The fight of before the tactical one, still there by choice: see war.gd.
	load("res://duel.gd").style = "classico"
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
	g.welcome()
	assert(g.duel.on and g.panel and g.foes.size()==5)
	var d = g.duel
	d.choose(g,"guerriero")
	# The first page presents the two main blows. The rest cannot be used yet.
	assert(g.panel and g.path.job==0 and d.known(g,KEY_J) and d.known(g,KEY_K) and not d.known(g,KEY_V) and not d.known(g,KEY_5))
	g.close()
	teach_all()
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
	assert(d.energy==75. and d.gcd==d.PACE)
	g.action(KEY_J)
	assert(d.energy==75.)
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
	assert(foe.wind==0. and foe.root>2. and g.parry_wait==d.BREAK_REST)
	# A chant left alone wounds, wherever one stands.
	foe.root = 0.
	g.health = 100
	g.guard = 0.
	d.shell = 0.
	foe.begin("rintocco",g.hero.position)
	pass_time(3.)
	# The one of Wisdom takes something away from it.
	assert(g.health<90)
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
	# Who casts stands still: walking breaks the spell and costs nothing.
	d.choose(g,"mago")
	g.close()
	teach_all()
	foe = g.foes[d.FIRST]
	g.hero.position = foe.actor.position+Vector3(0,0,9.)
	d.rouse(g,0)
	foe.root = 9.
	g.battle_bar.selected = foe.actor.get_instance_id()
	d.swing = 99.
	g.action(KEY_J)
	assert(not d.casting.is_empty() and d.energy==100.)
	walk(Vector3.RIGHT)
	pass_time(.1)
	assert(d.casting.is_empty() and d.energy==100. and foe.cracks==0)
	g.stick = Vector2.ZERO
	pass_time(.5)
	life = g.remaining[foe.key]
	g.action(KEY_J)
	pass_time(2.2)
	assert(foe.cracks==1 and g.remaining[foe.key]<life)
	# Near, the staff strikes by itself and on request, never faster than that.
	g.hero.position = foe.actor.position+Vector3(0,0,2.)
	d.swing = 1.
	life = g.remaining[foe.key]
	var before: float = d.energy
	g.action(KEY_U)
	pass_time(.6)
	assert(g.remaining[foe.key]==life and d.shots.is_empty())
	pass_time(1.)
	assert(g.remaining[foe.key]<life and d.shots.is_empty() and d.energy>=before and d.swing>1.)
	d.swing = 99.
	g.hero.position = foe.actor.position+Vector3(0,0,9.)
	# The advice: cracks first, then the burst, and patience is counted.
	pass_time(1.,func(): return d.advised==KEY_6)
	assert(d.advised==KEY_6 and "Globo" in d.label(g,KEY_6))
	d.seen.erase(d.Lore.shown(g,KEY_6))
	pass_time(.1)
	assert(d.advised==KEY_J and d.reason!="")
	foe.cracks = 3
	foe.fading = 9.
	g.echo = 0.
	d.gcd = 0.
	d.energy = 100.
	pass_time(.1)
	assert(d.advised==KEY_K)
	# Away from the enemies the same weapon breaks what stands in the world.
	d.forget(g,0)
	var jar: Dictionary = g.land.debris.props.filter(func(p): return not p.broken and g.foes.values().all(func(f): return f.actor.position.distance_to(p.at)>14.))[0]
	g.battle_bar.clear()
	g.hero.position = jar.at+Vector3(0,0,1.4)
	g.facing = Vector3.BACK
	pass_time(.1)
	g.view()
	assert(not d.fighting)
	assert(d.near_ and g.deck.offered(KEY_U))
	pass_time(1.,func(): return g.strike<=0.)
	touch(g.deck.center(KEY_U),true)
	touch(g.deck.center(KEY_U),false)
	pass_time(.6)
	assert(jar.broken)
	# The tank suffers less than the thief from the same wound.
	g.path.choose("guerriero")
	var held: int = d.soak(g,foe,30)
	g.path.choose("ladro")
	assert(held<=23 and d.soak(g,foe,30)==30)
	# The healer has a squire: he takes the blows, Grazia goes to who is worse.
	d.choose(g,"chierico")
	g.close()
	teach_all()
	var mate = d.mate
	assert(mate and mate.up())
	foe = g.foes[d.FIRST]
	d.rouse(g,0)
	assert(d.prey(g)==mate.body.position)
	mate.life = 40.
	d.fighting = true
	g.battle_bar.selected = foe.actor.get_instance_id()
	g.battle_bar.cooldown = 0.
	assert("Oreste" in d.Lore.moment(g,KEY_5))
	press(KEY_5)
	# What the healer has of Wisdom adds a little.
	assert(mate.life>=75. and mate.life<82. and g.battle_bar.cooldown==5.)
	mate.wound(g,500)
	assert(not mate.up() and d.prey(g)==g.hero.position)
	# The whole road, read well and then badly.
	d.choose(g,"guerriero")
	g.close()
	teach_all()
	assert(d.mate==null)
	var times := play(true)
	assert(times.size()==4 and times[0]>6. and times[0]<25. and times[3]>35. and times[3]<130.)
	d.choose(g,"mago")
	g.close()
	teach_all()
	d.falls = 0
	assert(d.beaten.is_empty() and g.health==100)
	times = play(false)
	assert(times.size()<4 and d.falls==1 and g.panel)
	g.free()
	print("PASS duel")
	quit()
