extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	for oath in [KEY_E,KEY_F]:
		var g = preload("res://world.tscn").instantiate()
		g.file = "user://path-check-%d.cfg"%Time.get_ticks_usec()
		root.add_child(g)
		g.set_physics_process(false)
		g.hero.position = g.land.ABBEY
		g.stage = 2
		g.action(oath)
		# Walk one normal physics stride per iteration, with hazard timers
		# frozen so both paths test navigation independently of combat.
		for step in 11:
			for i in 800:
				g.objective()
				if g.quest.ready_here:
					break
				var here = g.hero.position
				g.action(KEY_N)
				g.hero.position = g.land.walkable(here,here+g.facing*.09)
			if not g.quest.ready_here or g.quest.keys.is_empty():
				push_error("Blocked on step %d at %s going to %s" % [step,g.hero.position,g.next_point()])
				quit(1)
				return
			g.action(g.quest.keys[0])
			g.echo = 0
		assert(g.village.choice==1)
		DirAccess.remove_absolute(g.file)
		g.free()
	await create_timer(1.3).timeout
	print("PASS guided_walk")
	quit()
