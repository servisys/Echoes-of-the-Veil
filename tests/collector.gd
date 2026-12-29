extends SceneTree

func _initialize():
	run.call_deferred()

func start(file):
	var g = preload("res://world.tscn").instantiate()
	g.file = file
	root.add_child(g)
	g.set_physics_process(false)
	return g

func run():
	for ending in [1,2]:
		var file := "user://collector-%d.cfg"%Time.get_ticks_usec()
		var g = start(file)
		g.toggle_collector()
		assert(g.foes.is_empty())
		g.stage = 4
		g.phase = 4
		g.village.choice = ending
		g.village.started = true
		g.village.found = 7
		g.refresh()
		g.CharacterSheet.Calls.leaf[6] = 2
		g.action(KEY_B)
		assert(g.CharacterSheet.Folio.use(g,"Collector"))
		assert(not g.panel and g.next_point()==Vector3(0,0,24))
		g.hero.position.z = 94
		var f = g.foes[90]
		g.enemies(.1)
		g.view()
		assert(g.encounter.visible and "280/280" in g.encounter.title)
		assert("ventaglio" in g.quest.describe(g) and g.quest.keys==[KEY_L])
		assert(f.contains(g.hero.position) and not f.contains(Vector3(0,0,85)))
		assert(f.warning.global_basis.is_equal_approx(Basis.IDENTITY.scaled(Vector3(9,1,9))))
		assert(f.contains(Vector3(0,0,99)) and not f.contains(Vector3(0,0,99.1)))
		assert(f.paint.get_shader_parameter("pattern")==5 and f.paint.get_shader_parameter("axis")==Vector2.DOWN)
		g.hero.position.x = 2
		g.hero.position.z = 90
		assert("Al sicuro" in g.quest.describe(g) and g.quest.keys.is_empty())
		g.enemies(1.3)
		assert(g.health==100)
		g.enemies(1.2)
		assert(f.collector.reverse and f.paint.get_shader_parameter("pattern")==6)
		var gap = f.collector.axis
		assert("spicchio" in g.quest.describe(g))
		assert(f.warning.global_basis.z.is_equal_approx(Vector3(0,0,9)))
		var safe = f.center+Vector3(gap.x,0,gap.y)*4
		assert(not f.contains(safe) and f.contains(g.hero.position))
		g.enemies(1.6)
		assert(g.health==72)
		g.remaining[90] = 131
		g.save()
		g.free()
		g = start(file)
		assert(g.remaining[90]==131)
		f = g.foes[90]
		g.enemies(.1)
		assert(f.duration<1 and f.collector.angry)
		g.toggle_collector()
		assert(not g.foes.has(90) and g.land.wind.get_shader_parameter("collector_zone")==Vector4.ZERO)
		g.toggle_collector()
		assert(g.remaining[90]==280)
		for i in 4:
			g.echo = 0
			g.action(KEY_K)
			g.impact.advance(g,.75)
		assert(g.lantern and g.foes.is_empty() and g.path.renown==4)
		g.free()
		g = start(file)
		g.toggle_collector()
		assert(g.lantern and g.foes.is_empty())
		g.hero.position.z = -9
		g.remaining = g.wave()
		g.spawn()
		g.foes[-16].actor.position.z = -11
		g.dash = 1.
		g.action(KEY_K)
		g.impact.advance(g,.75)
		assert(g.dash==.5)
		g.free()
		DirAccess.remove_absolute(file)
	await create_timer(1.4).timeout
	print("PASS collector")
	quit()
