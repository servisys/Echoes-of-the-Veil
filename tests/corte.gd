extends SceneTree

# The court: gate, stair, roll call and the end of the Herald.
const Court = preload("res://corte.gd")

func _initialize():
	run.call_deferred()

func start(file):
	var game = preload("res://world.tscn").instantiate()
	game.file = file
	root.add_child(game)
	game.set_physics_process(false)
	return game

# A careful player: walks by the guide, fights, and keeps silent when called.
func play(g,stop: Callable,limit:=120.,careful:=true) -> bool:
	for i in int(limit*60):
		if stop.call():
			g.stick = Vector2.ZERO
			return true
		if i%6==0:
			g.action(KEY_N)
		var foe = preload("res://combat_guide.gd").focus(g)
		g.stick = Vector2.ZERO if (foe and g.near(foe.actor.position,2.3)) or g.quest.ready_here and not foe else Vector2.UP
		var boss = g.foes.get(Court.HERALD)
		var hush: bool = careful and boss!=null and boss.calling
		if foe and not hush and g.near(foe.actor.position,g.melee_radius()):
			g.attack(false)
		g._physics_process(1./60)
		g.health = 100
	print("Fermo a ",g.hero.position," verso ",g.next_point()," • ",g.quest.instruction)
	return false

func run():
	var file := "user://court-%d.cfg"%Time.get_ticks_usec()
	var g = start(file)
	var road = g.land.road
	var court = road.court
	road.rehearse(g,"corte")
	g.refresh()
	for i in 200:
		g.hero.position = g.land.walkable(g.hero.position,g.hero.position+Vector3.FORWARD*.1)
	assert(is_equal_approx(g.hero.position.z,road.town.LIMIT))
	g.view()
	assert(road.guiding(g) and g.quest.keys==[KEY_E])
	g.action(KEY_E)
	assert(court.opened)
	g.close()
	# Up the stair, between its walls, onto the raised floor.
	assert(is_equal_approx(g.land.walkable(Vector3(0,.8,-202),Vector3(5,.8,-202)).x,3.3))
	assert(play(g,func(): return g.hero.position.z<-210.,30.))
	assert(is_equal_approx(g.hero.position.y,Court.HIGH) and g.foes.has(Court.HERALD))
	for i in 3:
		# A lucky blow can fell one of them on the way in.
		if g.foes.has(Court.GUARD+i):
			assert(is_equal_approx(g.foes[Court.GUARD+i].actor.position.y,Court.HIGH))
			road.remove(g,Court.GUARD+i)
		else:
			assert(road.rests[Court.GUARD+i]>0.)
		road.rests[Court.GUARD+i] = 99.
	var boss = g.foes[Court.HERALD]
	boss.alert = true
	g.hero.position = boss.actor.position+Vector3(0,0,2.)
	# Answering the call hurts and heals him.
	g.remaining[Court.HERALD] = 3000
	g.strike = 0.
	g.echo = 0.
	boss.wait = 9.
	boss.sequence = 3
	boss.prepare(g.hero.position)
	assert(boss.calling and not boss.warning.visible)
	for i in 60:
		boss.tick(g,1./60)
	g.attack(false)
	var hit := false
	for i in 20:
		hit = hit or boss.tick(g,1./60)
	assert(hit and boss.answered and g.remaining[Court.HERALD]==3000+boss.DRINK)
	# Silence leaves him open. Automatic attack pauses on its own.
	g.impact.clear()
	g.strike = 0.
	g.battle_bar.auto = true
	boss.sequence = 3
	boss.prepare(g.hero.position)
	for i in int(boss.CALL*60)+3:
		assert(not boss.tick(g,1./60))
	assert(boss.root>1. and not boss.calling and g.remaining[Court.HERALD]==3000+boss.DRINK)
	# Two summons, then the end.
	assert(play(g,func(): return court.summoned==2,200.))
	assert(g.foes.has(Court.HELPER))
	assert(play(g,func(): return court.silenced,200.))
	assert(not g.foes.has(Court.HERALD) and not g.foes.has(Court.HELPER))
	assert(play(g,func(): return g.quest.ready_here,40.))
	g.action(KEY_E)
	assert(court.seen and road.guiding(g))
	g.close()
	# Back to the square through the gate, then a clean reload.
	g.save()
	g.free()
	g = start(file)
	court = g.land.road.court
	assert(court.seen and g.hero.position.z<-230. and is_equal_approx(g.land.walkable(g.hero.position,g.hero.position).y,Court.HIGH))
	for i in 1200:
		var goal: Vector3 = g.land.road.steer(g.hero.position,Vector3(0,0,-186))
		g.hero.position = g.land.walkable(g.hero.position,g.hero.position.move_toward(goal,.09))
	assert(g.hero.position.z> -190. and g.hero.position.y==0.)
	g.free()
	for i in 3:
		await process_frame
	await create_timer(1.2).timeout
	print("PASS corte")
	quit()
