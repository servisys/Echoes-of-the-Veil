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
	assert(g.remaining[-5]==88-28-14)
	for key in [-5,-16]:
		g.hero.position = g.foes[key].actor.position+Vector3.RIGHT
		for i in 4:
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
	for i in 20:
		g.strike = 0.
		g.attack(false)
		g.impact.advance(g,.41)
		if g.foes.is_empty():
			break
	assert(d.completed==2 and g.satchel.coins==coins+36)
	d.victory(g)
	assert(g.satchel.coins==coins+36)
	g.action(KEY_F)
	assert(g.stage==1 and g.foes.size()==3 and g.hero.position==home)
	assert(file.load(g.file)==OK and file.get_value("descent","completed")==2)
	DirAccess.remove_absolute(g.file)
	g.free()
	await create_timer(.8).timeout
	print("PASS descent")
	quit()
