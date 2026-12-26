extends SceneTree

# Whoever is struck from afar in the slow fight answers: guardians leave their
# place, companions close by come too, and running away heals them.
const Husk = preload("res://husk.gd")
const Guardian = preload("res://guardian.gd")
const STEP := 1./30.
const AWAY := 12.5
var g

func _initialize():
	run.call_deferred()

func put(foe,life: int):
	g.foes[foe.key] = foe
	g.remaining[foe.key] = life
	return foe

func empty():
	for foe in g.foes.values():
		foe.actor.free()
		if is_instance_valid(foe.warning):
			foe.warning.free()
	g.foes.clear()
	g.remaining.clear()
	g.battle_bar.clear()
	g.duel.hush()

# The hero stands still and shoots until it is wounded. Returns the seconds.
func shoot(foe,from: Vector3,limit:=12.) -> float:
	g.health = 100
	g.battle_bar.selected = foe.actor.get_instance_id()
	var clock := 0.
	while clock<limit:
		if g.panel:
			g.close()
		g.hero.position = from
		g.remaining[foe.key] = maxi(g.remaining[foe.key],g.encounter.full(g,foe)/2)
		if g.duel.casting.is_empty():
			g.action(KEY_J)
		g._physics_process(STEP)
		clock += STEP
		if g.health<100:
			return clock
	return INF

func run():
	seed(5)
	g = preload("res://world.tscn").instantiate()
	g.file = "user://afar-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame
	var d = g.duel
	d.begin(g,null)
	g.path.choose("warlock")
	d.lessons = 4
	d.welcomed = true
	g.refresh()
	g.close()
	empty()
	# The guardians of the valley, the Collector and the Vesper.
	for key in [-5,-16,-30,90,-23]:
		var foe = put(Guardian.new(g.land,key),g.wave().get(key,300))
		var home: Vector3 = foe.actor.position
		var from: Vector3 = home+Vector3(0,0,AWAY)
		# In sight but not struck, it keeps its place.
		g.hero.position = from
		for i in 30:
			g.enemies(STEP)
		assert(foe.actor.position==home and not d.engaged(g,foe))
		var time := shoot(foe,from)
		assert(time<9.,"guardian %d never answers"%key)
		assert(foe.hunted and d.engaged(g,foe) and foe.actor.position.distance_to(from)<9.)
		# Out of its sight it goes home and forgets the wounds.
		g.remaining[key] = 20
		g.hero.position = foe.actor.position+Vector3(0,0,30)
		g.enemies(STEP)
		assert(not foe.hunted and g.remaining[key]==g.encounter.full(g,foe))
		for i in 300:
			g.enemies(STEP)
		assert(foe.actor.position.distance_to(home)<1. and not foe.homing)
		# Who falls finds it wounded as it was.
		g.remaining[key] = 20
		foe.provoke()
		g.hero.position = foe.actor.position+Vector3(0,0,8)
		g.passage.begin(g,g.hero.position+Vector3(0,0,40))
		g.passage.walking = false
		g.spirit = false
		g.enemies(STEP)
		assert(not foe.hunted and g.remaining[key]==20)
		empty()
	# A companion near the one struck comes too; one too far to notice does not.
	var at := Vector3(0,0,-60)
	var struck = put(Husk.new(g.land,7900,Husk.SOLDIER,at,1),115)
	var friend = put(Husk.new(g.land,7901,Husk.SOLDIER,at+Vector3(3,0,-3),2),115)
	var other = put(Husk.new(g.land,7902,Husk.SOLDIER,at+Vector3(0,0,-16),3),115)
	d.wake(g,struck)
	assert(struck.alert and friend.alert and not other.alert)
	# The arts of a class wake them by another way.
	struck.alert = false
	friend.alert = false
	g.craft.rouse(struck.key)
	assert(struck.alert and friend.alert and not other.alert)
	empty()
	# The wardens of the transept leave their chapels.
	g.descent.completed = 3
	g.descent.start(g,g.descent.CROSSING)
	g.close()
	for key in [g.descent.crossing.WEST,g.descent.crossing.EAST]:
		assert(g.foes.has(key),"no warden %d"%key)
		var foe = g.foes[key]
		var home: Vector3 = foe.actor.position
		var from: Vector3 = Vector3(home.x-signf(home.x-g.descent.CENTER.x)*AWAY,home.y,g.descent.CENTER.z)
		assert(shoot(foe,from,14.)<14.,"warden %d never answers"%key)
		assert(foe.actor.position.distance_to(home)>2.)
		foe.actor.hide()
		foe.warning.hide()
		g.foes.erase(key)
		g.remaining.erase(key)
	DirAccess.remove_absolute(g.file)
	g.free()
	print("PASS afar")
	quit()
