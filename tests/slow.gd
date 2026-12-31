extends SceneTree

# The slow fight of duel.gd in the open game: every enemy of the story takes
# part in it with the life the saves know, a new character learns by fighting,
# and the world still answers to the Echo.
const Guide = preload("res://combat_guide.gd")
const Husk = preload("res://husk.gd")
const Guardian = preload("res://guardian.gd")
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

func put(foe,life: int):
	g.foes[foe.key] = foe
	g.remaining[foe.key] = life
	return foe

func press(key: int):
	if key in [KEY_5,KEY_6,KEY_7]:
		g.battle_bar.activate(4+key-KEY_5)
	elif key:
		g.action(key)

# Follows the advice until nobody is left. Returns the seconds it took.
func win() -> float:
	var d = g.duel
	var clock := 0.
	g.health = 100
	d.energy = 100.
	while clock<200. and not g.foes.is_empty():
		if g.panel:
			g.close()
		var f = g.battle_bar.current()
		if not f:
			f = g.foes.values()[0]
		var here: Vector3 = g.hero.position
		var way := Vector3.ZERO
		if Guide.exposed(g,here):
			way = Guide.exit_vector(g)
		elif f.actor.position.distance_to(here)>d.reach(g,f)-.3:
			way = f.actor.position-here
			if Guide.exposed(g,here+way.normalized()*.5):
				way = Vector3.ZERO
		g.stick = Vector2(way.x,way.z).normalized().rotated(g.yaw)
		if d.casting.is_empty():
			press(d.advised)
		g._physics_process(STEP)
		clock += STEP
	g.stick = Vector2.ZERO
	pass_time(1.)
	return clock

func run():
	seed(4)
	# The fight of before the tactical one, still there by choice: see war.gd.
	load("res://duel.gd").style = "classico"
	g = preload("res://world.tscn").instantiate()
	g.file = "user://slow-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame
	var d = g.duel
	assert(not d.on)
	d.begin(g,null)
	g.skin.fingers()
	assert(d.on and not d.trial and d.lessons==0)
	# Before the first fight only the weapon and the Echo of the story.
	g.view()
	assert(g.deck.offered(KEY_U) and g.deck.offered(KEY_K) and not g.deck.offered(KEY_J) and not g.deck.offered(KEY_5))
	# The bar of the computer shows the others closed, and says when they open.
	var row = g.battle_bar
	assert(row.locked(0) and not row.locked(1) and row.locked(2) and row.locked(6) and not row.locked(7))
	assert(d.wins(g,KEY_J)==0 and d.wins(g,KEY_V)==1 and d.wins(g,KEY_5)==2 and d.wins(g,KEY_6)==3)
	row.activate(2)
	assert("Interrompi" in g.note.text and "prossimo scontro" in g.note.text and g.parry_wait==0.)
	g.action(KEY_K)
	assert(g.echo>3. and g.echo<=6. and d.energy==100.)
	pass_time(1.)
	# The first enemy in sight brings the first page, once.
	var pine = put(Guardian.new(g.land,-5),55)
	g.hero.position = Vector3(0,0,7)
	pass_time(.2)
	assert(g.panel and d.lessons==1 and d.known(g,KEY_J) and not d.known(g,KEY_V))
	g.close()
	# Blows are announced for longer than in co-op, on the same ground.
	g.hero.position = Vector3(0,0,-3)
	assert(pass_time(4.,func(): return pine.wind>0.))
	assert(pine.duration<1. and d.left(pine)>1.4)
	var time := win()
	assert(time>4. and time<40. and g.health>40)
	# After the fight, the next two abilities. Nothing is lost by saving.
	pass_time(3.)
	assert(g.panel and d.lessons==2 and d.known(g,KEY_V) and d.known(g,KEY_L) and not d.known(g,KEY_5))
	assert(not row.locked(0) and not row.locked(3) and row.locked(4) and d.wins(g,KEY_5)==1)
	g.close()
	assert(g.save())
	var data := ConfigFile.new()
	assert(data.load(g.file)==OK and data.get_value("duel","lessons")==2)
	d.lessons = 4
	# The bell ringer sings every third blow: it is broken like any chant.
	g.hero.position = Vector3(0,0,-8)
	var bell = put(Guardian.new(g.land,-30),150)
	bell.actor.position = Vector3(0,0,-11)
	bell.blows = 2
	assert(pass_time(6.,func(): return bell.singing()))
	assert(not bell.contains(g.hero.position) and not bell.warning.visible and d.ready(g,KEY_V))
	g.parry_wait = 0.
	g.action(KEY_V)
	assert(bell.wind==0. and bell.root>2.)
	time = win()
	assert(time>12. and time<80.)
	# Left alone, a chant wounds from anywhere.
	bell = put(Guardian.new(g.land,-30),150)
	bell.actor.position = g.hero.position+Vector3(0,0,-3)
	bell.sing("Rintocco del Velo")
	g.health = 100
	g.guard = 0.
	d.shell = 0.
	pass_time(2.7)
	var before: int = g.health
	pass_time(.4)
	assert(g.health<before-10)
	bell.actor.queue_free()
	g.foes.clear()
	g.remaining.clear()
	g.battle_bar.clear()
	# Three common enemies never strike all together: at most one on the ground
	# and one that sings. Oreste comes and goes.
	g.path.choose("chierico")
	for i in 3:
		put(Husk.new(g.land,7900+i,Husk.SOLDIER,g.hero.position+Vector3(i*2-2,0,-4),i),115)
	# The page about the duties of the enemies comes once, before the blows.
	pass_time(.1)
	assert(g.panel and d.briefed)
	g.close()
	pass_time(1.)
	assert(d.fighting and d.mate and d.mate.here and d.prey(g)==d.mate.body.position)
	for i in 120:
		g._physics_process(STEP)
		var ready := 0
		for foe in g.foes.values():
			ready += int(foe.wind>0.)+int(foe.singing())*10
		if not ready in [0,1,11,12]:
			print("together ",ready,g.foes.values().map(func(f): return [f.duty,f.wind,f.chant,f.root]))
		assert(ready in [0,1,11,12])
	for foe in g.foes.values():
		foe.actor.queue_free()
		foe.warning.queue_free()
	g.foes.clear()
	g.remaining.clear()
	g.battle_bar.clear()
	pass_time(6.)
	assert(not d.fighting and not d.mate.here and d.prey(g)==g.hero.position)
	# While a name is called the weapon rests and the advice is to be silent.
	var herald = put(Husk.new(g.land,7910,Husk.HERALD,g.hero.position+Vector3(0,0,-3),1),3400)
	herald.alert = true
	herald.sequence = 3
	herald.wait = 0.
	assert(pass_time(2.,func(): return herald.calling))
	pass_time(.2)
	assert(d.advised==0 and "Non rispondere" in d.reason and d.pace(herald)==1.)
	assert(pass_time(4.,func(): return not herald.calling) and not herald.answered and herald.root>0.)
	DirAccess.remove_absolute(g.file)
	g.free()
	print("PASS slow")
	quit()
