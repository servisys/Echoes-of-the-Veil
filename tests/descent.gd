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
	d.enter(g,3)
	d.enter(g,d.TRAIL)
	assert(not d.level)
	g.action(KEY_B)
	g.panel.find_child("Descent1",true,false).pressed.emit()
	assert(d.level==1 and g.foes.size()==2)
	var file := ConfigFile.new()
	assert(file.load(g.file)==OK and file.get_value("hero","position")==home)
	assert(file.get_value("battle","remaining")==g.wave())
	var f = g.foes[-5]
	assert(d.outside[-5].actor.has_node("Armour") and d.outside[-16].actor.has_node("Armour"))
	assert(f.actor.limbs.size()==4 and f.actor.has_node("Contact"))
	var here = f.actor.position
	var goal = here+Vector3.BACK*4.
	f.prepare(goal)
	f.tick(g,.4)
	assert(f.actor.position==here and f.actor.chest.position.y<.85)
	f.tick(g,.28)
	assert(f.actor.airborne and f.actor.chest.position.y>2.)
	assert(f.warning.global_position.is_equal_approx(goal+Vector3.UP*.075))
	for leg in f.actor.limbs:
		assert(leg[5].position.y>1. and leg[2].scale.y<.56)
	g.hero.position = goal
	assert(f.tick(g,.24))
	assert(not f.actor.airborne and f.actor.position==goal and not f.warning.visible)
	f.tick(g,.14)
	assert(f.actor.position.distance_to(goal)>.5 and f.actor.limbs[0][5].position.y>.16)
	f.tick(g,.14)
	assert(f.actor.position.distance_to(goal)>1.52 and g.near(f.actor.position,g.melee_radius()))
	assert(f.center==goal and f.recovery==0.)
	for direction in [Vector3.LEFT,Vector3.RIGHT,Vector3.FORWARD,Vector3.BACK]:
		f.center = d.CENTER+direction*8.
		f.launch = f.center
		g.hero.position = f.center
		f.actor.position = f.center
		f.recover_space(g)
		assert(f.recovery>0. and f.retreat.distance_to(d.CENTER)<8.001)
		assert(not g.near(f.retreat,1.51))
	f.actor.position = goal
	g.hero.position = goal
	f.prepare(here)
	f.tick(g,.68)
	f.stagger()
	assert(not f.actor.airborne and not f.warning.visible and f.actor.chest.position.y<1.2)
	f.actor.position = here
	f.root = 0.
	var moth = g.foes[-16]
	assert(moth.actor.wings.size()==4 and moth.actor.has_node("Contact"))
	moth.prepare(goal)
	moth.tick(g,.82)
	assert(moth.center==goal and moth.actor.silk.get_shader_parameter("charge")>.9)
	moth.stagger()
	assert(moth.actor.silk.get_shader_parameter("charge")==0.)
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
	g.hero.position = d.GATE
	g.action(KEY_E)
	assert(d.level==d.CROSSING)
	var cross = d.crossing
	var gate = weakref(cross.grille)
	assert(not cross.inside(Vector3(0,0,-5)))
	var west = g.foes[cross.WEST]
	var east = g.foes[cross.EAST]
	west.prepare(west.actor.position+Vector3.RIGHT)
	assert(west.contains(west.actor.position+Vector3.RIGHT*3))
	assert(not west.contains(west.actor.position+Vector3.LEFT))
	g.hero.position = east.actor.position+Vector3.BACK*4.5
	east.prepare(g.hero.position)
	g.facing = Vector3.BACK
	var retreat = preload("res://combat_guide.gd").exit_vector(g)
	assert(retreat.length()>2.85 and cross.inside(g.hero.position+retreat-d.CENTER))
	east.prepare(g.hero.position)
	assert(east.inner>0 and not east.contains(east.actor.position))
	# Both orders, with a mid-room retreat and no extra campaign rewards.
	for order in [[cross.EAST,cross.WEST],[cross.WEST,cross.EAST]]:
		for key in order:
			g.hero.position = g.foes[key].actor.position+Vector3.BACK
			for i in 16:
				g.strike = 0.
				g.attack(false)
				g.impact.advance(g,.41)
				if not g.foes.has(key):
					break
			assert(not cross.locks.has(key))
			if key==order[0]:
				assert(not cross.inside(Vector3(0,0,-5)))
				g.health = 40
		assert(g.health==75 and cross.inside(Vector3(0,0,-5)))
		assert(d.completed==2 and g.satchel.coins==coins+36)
		g.hero.position = d.CENTER+cross.EXIT
		g.action(KEY_E)
		assert(d.level==3 and g.foes.has(-40))
		d.start(g,d.CROSSING)
		assert(cross.locks.size()==2)
	g.hero.position = g.foes[cross.EAST].actor.position+Vector3.BACK
	for i in 16:
		g.strike = 0.
		g.attack(false)
		g.impact.advance(g,.41)
		if not g.foes.has(cross.EAST):
			break
	assert(cross.locks.size()==1)
	g.action(KEY_F)
	assert(cross.locks.is_empty() and not cross.grille)
	await process_frame
	assert(not gate.get_ref())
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
	# Count the halls' own rewards, without what their foes left on the floor.
	g.loot.ground.clear()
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
		# Spoils of the earlier halls would add to the base damage.
		g.loot.worn = [-1,-1,-1]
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
	d.enter(g,d.TRAIL)
	g.hero.position = d.CENTER+Vector3(-7,0,1)
	g.action(KEY_E)
	g.hero.position = d.CENTER+Vector3(7,0,1)
	g.action(KEY_E)
	assert(d.trail.passage)
	g.stick = Vector2.RIGHT
	for i in 60:
		g._physics_process(1./60)
	assert(g.hero.position.x-d.CENTER.x<10.)
	g.hero.position = d.CENTER+Vector3(10,0,1)
	g.action(KEY_SPACE)
	for i in 66:
		g._physics_process(1./60)
	assert(g.hero.position.x-d.CENTER.x>15.)
	g.action(KEY_E)
	assert(g.path.mastery==1 and not d.trail.passage)
	g.action(KEY_F)
	assert(file.load(g.file)==OK and file.get_value("descent","mastery")==1)
	g.menu(true)
	g.panel.find_child("Mastery2",true,false).pressed.emit()
	assert(g.path.mastery==2)
	g.panel.find_child("Mastery3",true,false).pressed.emit()
	assert(g.path.mastery==3)
	g.close()
	d.enter(g,3)
	assert(d.level==3 and g.foes.has(-40))
	var reaper = g.foes[-40]
	var at = reaper.actor.position
	reaper.prepare(at)
	assert(reaper.contains(at+Vector3.RIGHT*4) and not reaper.contains(at+Vector3(3,0,3)))
	reaper.prepare(at)
	assert(not reaper.contains(at+Vector3.RIGHT*4) and reaper.contains(at+Vector3(3,0,3)))
	reaper.prepare(at)
	assert(not reaper.contains(at) and reaper.contains(at+Vector3.RIGHT*4))
	reaper.tick(g,1.4)
	assert(reaper.actor.position!=at)
	g.hero.position = reaper.actor.position+Vector3.RIGHT
	g.echo = 0.
	g.attack(true)
	assert(g.guard>=.8)
	g.impact.advance(g,.61)
	for i in 40:
		g.strike = 0.
		g.attack(false)
		g.impact.advance(g,.41)
		if g.foes.is_empty():
			break
	assert(d.completed==3 and g.satchel.coins==coins+72)
	d.victory(g)
	assert(g.satchel.coins==coins+72)
	g.action(KEY_F)
	g.satchel.equip_charm(g,3)
	assert(file.load(g.file)==OK and file.get_value("descent","mastery")==3)
	restored.restore(file,2)
	assert(restored.charm==0)
	restored.restore(file,3)
	assert(restored.charm==3)
	d.enter(g,3)
	g.hero.position = g.foes[-40].actor.position+Vector3.RIGHT
	g.echo = 0.
	g.attack(true)
	g.satchel.equip_charm(g,0)
	g.impact.advance(g,.61)
	assert(g.foes[-40].root>=1.4)
	g.action(KEY_F)
	var reload_game = preload("res://world.tscn").instantiate()
	reload_game.file = g.file
	root.add_child(reload_game)
	reload_game.set_physics_process(false)
	assert(reload_game.path.mastery==3 and reload_game.descent.completed==3)
	assert(reload_game.hero.position==home and not reload_game.descent.level)
	reload_game.free()
	DirAccess.remove_absolute(g.file)
	g.free()
	await create_timer(.8).timeout
	print("PASS descent")
	quit()
