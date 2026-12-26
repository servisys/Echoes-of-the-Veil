extends SceneTree
const Motion = preload("res://movement.gd")

func _initialize():
	run.call_deferred()

func run():
	var g = preload("res://world.tscn").instantiate()
	g.file = "user://movement-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	var dt := 1./60.
	var start: Vector3 = g.hero.position
	var armour = g.hero.get_node("Armour")
	var shadow = g.hero.get_node("Contact")
	g.buttons[KEY_C].pressed.emit()
	g.stick = Vector2.UP
	for i in 30:
		g._physics_process(dt)
	assert(g.running and start.z-g.hero.position.z>3.7)
	g.action(KEY_C)
	g.stick = Vector2.ZERO
	g.buttons[KEY_SPACE].pressed.emit()
	for i in 21:
		g._physics_process(dt)
	var left: float = g.jump
	g.action(KEY_SPACE)
	assert(left==g.jump and g.hero.position.y==0 and shadow.position.y<.03)
	assert(Motion.over_ring(left) and armour.position.y>1.1)
	g.action(KEY_B)
	g._physics_process(.3)
	assert(g.jump==left)
	g.close()
	for i in 25:
		g._physics_process(dt)
	assert(g.jump==0 and absf(armour.position.y)<.02)
	g.hero.position.z = -3
	g.stick = Vector2.RIGHT
	g.action(KEY_L)
	g.stick = Vector2.ZERO
	for i in 15:
		g._physics_process(dt)
	assert(g.guard>0 and armour.basis.y.y<0 and is_equal_approx(g.hero.position.x,2.625))
	g.action(KEY_SPACE)
	assert(g.jump==0)
	for i in 20:
		g._physics_process(dt)
	assert(is_equal_approx(g.hero.position.x,3.5) and g.roll==0. and armour.basis.y.y>.99 and g.hero.rest.is_empty())
	g.hero.position = Vector3(0,0,-26)
	g.stage = 1
	g.remaining = {-30:150}
	g.spawn()
	var f = g.foes[-30]
	for i in 2:
		f.ring_next = true
		f.prepare(g.hero.position)
		assert(f.inner>0 and f.contains(g.hero.position))
		f.wind = .38
		g.view()
		assert(KEY_SPACE in g.quest.keys and "Salta" in g.task.text)
		g.jump = Motion.AIR/2 if i==0 else .03
		g.enemies(1.5)
		assert(g.health==(100 if i==0 else 72))
		g.jump = 0
	# After stepping in to strike, the hero always walks again. Many distances
	# and directions, because only some of them left a remainder behind.
	g.foes.clear()
	g.remaining.clear()
	g.guard = 99.
	var prey := Node3D.new()
	g.land.add_child(prey)
	for i in 120:
		g.stick = Vector2.ZERO
		g.hero.position = Vector3(0,0,-10)
		prey.position = g.hero.position+Vector3.FORWARD.rotated(Vector3.UP,i*.37)*(1.5+.011*i)
		g.close_in(prey)
		assert(g.reach_left>0.)
		for j in 14:
			g._physics_process(dt)
		var rest: Vector3 = g.hero.position
		g.stick = Vector2.UP if rest.z>-10. else Vector2.DOWN
		for j in 6:
			g._physics_process(dt)
		if g.hero.position.distance_to(rest)<.3:
			push_error("Held in place after lunge %d, remainder %s"%[i,g.reach_left])
			quit(1)
			return
	g.stick = Vector2.ZERO
	DirAccess.remove_absolute(g.file)
	g.free()
	await create_timer(.8).timeout
	print("PASS movement")
	quit()
