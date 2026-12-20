extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var g = preload("res://world.tscn").instantiate()
	g.file = "user://descent-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	var d = g.descent
	var home = g.hero.position
	var coins = g.satchel.coins
	g.interact()
	assert(g.stage==1)
	d.enter(g,2)
	d.enter(g,d.TRAIL)
	assert(not d.level)
	g.action(KEY_B)
	g.panel.find_child("Descent1",true,false).pressed.emit()
	assert(d.level==1 and g.foes.size()==2)
	var file := ConfigFile.new()
	assert(file.load(g.file)==OK and file.get_value("hero","position")==home)
	assert(file.get_value("battle","remaining")==g.wave())
	var f = g.foes[-5]
	g.hero.position = f.actor.position+Vector3.BACK
	f.prepare(g.hero.position)
	f.wind = .18
	g.action(KEY_L)
	assert(g.riposte>0.)
	g.cancel_motion()
	g.attack(false)
	g.impact.advance(g,.21)
	assert(f.wind==0 and f.root>0 and g.riposte==0.)
	assert(g.remaining[-5]==d.HEALTH[-5]-28-14)
	for key in [-5,-16]:
		g.hero.position = g.foes[key].actor.position+Vector3.RIGHT
		for i in 6:
			g.strike = 0.
			g.attack(false)
			g.impact.advance(g,.41)
			if not g.foes.has(key):
				break
	assert(g.foes.is_empty() and d.completed==1 and g.satchel.coins==coins+12 and g.stage==1)
	g.hero.position = d.GATE
	g.action(KEY_E)
	assert(d.level==2)
	var boss = g.foes[-30]
	boss.prepare(g.hero.position)
	assert(boss.center==g.hero.position)
	boss.prepare(g.hero.position)
	assert(boss.inner>0)
	boss.prepare(g.hero.position)
	assert(boss.inner==0 and boss.radius>4.)
	g.hero.position = boss.actor.position+Vector3.BACK
	g.combat_zoom = 9.2
	g.health = 1
	g.guard = 0.
	g.enemies(1.)
	assert(g.combat_zoom==0.)
	assert(not d.level and g.hero.position==home and g.remaining==g.wave() and not g.spirit)
	d.enter(g,2)
	boss = g.foes[-30]
	g.hero.position = boss.actor.position+Vector3.RIGHT
	for i in 50:
		if d.king:
			assert(not g.foes.has(-30) and not g.remaining.has(-30))
		g.hero.position = g.waypoint()+Vector3.RIGHT
		g.strike = 0.
		g.attack(false)
		g.impact.advance(g,.41)
		if g.foes.is_empty():
			break
	assert(d.invoked and not d.king and d.completed==2 and g.satchel.coins==coins+36)
	d.victory(g)
	assert(g.satchel.coins==coins+36)
	g.action(KEY_F)
	assert(g.stage==1 and g.foes.size()==3 and g.hero.position==home)
	assert(file.load(g.file)==OK and file.get_value("descent","completed")==2)
	# Unlock ownership is derived from cleared rooms for older saves.
	var restored = preload("res://satchel.gd").new()
	file.set_value("satchel","charm",2)
	restored.restore(file,1)
	assert(restored.charm==0)
	g.satchel.equip_charm(g,2)
	assert(g.hero.has_node("Armour/Amulet"))
	assert(file.load(g.file)==OK)
	restored.restore(file,2)
	assert(restored.charm==2)
	d.enter(g,2)
	g.hero.position = g.foes[-30].actor.position+Vector3.RIGHT
	g.riposte = 1.
	g.strike = 0.
	g.combo = 0
	g.attack(false)
	g.satchel.equip_charm(g,1)
	g.impact.advance(g,.41)
	assert(g.remaining[-30]==d.HEALTH[-30]-60)
	g.health = 50
	for i in 2:
		g.strike = 0.
		g.attack(false)
		if i==1:
			g.satchel.equip_charm(g,0)
		g.impact.advance(g,.41)
	assert(g.health==54 and not g.hero.has_node("Armour/Amulet"))
	d.bind_king(g)
	var trap = weakref(d.prison)
	d.leave(g)
	await process_frame
	assert(not trap.get_ref() and not d.king and g.remaining==g.wave())
	for side in [-1,1]:
		g.action(KEY_B)
		g.panel.find_child("Urns",true,false).pressed.emit()
		assert(d.level==d.TRAIL and not d.trail.blessing)
		g.action(KEY_E)
		assert(not d.trail.blessing)
		for target in [Vector3.BACK,Vector3(7*side,0,1),Vector3(7*side,0,-7),Vector3(0,0,-7)]:
			for i in 180:
				var delta: Vector3 = d.CENTER+target-g.hero.position
				if delta.length()<.2:
					break
				g.stick = Vector2(delta.x,delta.z).normalized()
				g._physics_process(1./60)
				assert(d.trail.inside(g.hero.position-d.CENTER))
			assert(g.near(d.CENTER+target,.2))
			if target.x and target.z==1:
				g.action(KEY_E)
				assert(d.trail.blessing==side)
		g.action(KEY_E)
		assert(d.level==2 and d.trail.blessing==side)
		g.hero.position = g.foes[-30].actor.position+Vector3.RIGHT
		g.strike = 0.
		g.attack(false)
		g.impact.advance(g,.41)
		assert(g.remaining[-30]==d.HEALTH[-30]-(33 if side<0 else 28))
		var before = g.remaining[-30]
		g.echo = 0.
		g.attack(true)
		g.impact.advance(g,.61)
		assert(before-g.remaining[-30]==g.path.damage(true,g.stage)+(12 if side>0 else 0))
		g.action(KEY_F)
		assert(not d.trail.blessing and g.hero.position==home)
	DirAccess.remove_absolute(g.file)
	g.free()
	await create_timer(.8).timeout
	print("PASS descent")
	quit()
