extends SceneTree

# What living Valbruma costs, without a picture: opening, memory, nodes, and
# the time of one step of the game in its busiest places. It also runs on the
# version of before (where "viva" does not exist), to compare. The numbers are
# of the machine that runs it, not of a phone.
func _initialize():
	run.call_deferred()

func run():
	var was := Time.get_ticks_usec()
	var g = preload("res://world.tscn").instantiate()
	g.file = "user://misure-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	await process_frame
	print("apertura ms ",(Time.get_ticks_usec()-was)/1000)
	g.set_physics_process(false)
	g.land.road.rehearse(g,"campioni")
	g.file = ""
	g.close()
	var alive: bool = "viva" in g
	var worst := 0.
	for spot in [["villaggio",Vector2(12,96)],["bosco",Vector2(-60,100)],["dogana",Vector2(112,96)],["fuori",Vector2(0,20)]]:
		g.hero.position = g.land.terra.on(spot[1].x,spot[1].y)
		if alive:
			g.viva.clock.hour = 10.
		for i in 120:
			g.health = 100
			g._physics_process(1./30.)
		var list := []
		for i in 400:
			g.health = 100
			g.close()
			# Round in a small circle, as somebody who plays.
			g.stick = Vector2.from_angle(i*.05)
			var t := Time.get_ticks_usec()
			g._physics_process(1./30.)
			list.append((Time.get_ticks_usec()-t)/1000.)
		g.stick = Vector2.ZERO
		list.sort()
		var sum := 0.
		for x in list:
			sum += x
		worst = maxf(worst,sum/400.)
		print("%s: media %.2f ms, 95%% entro %.2f ms, nemici %d, persone in vista %d"%[spot[0],sum/400.,list[380],g.foes.size(),g.viva.folk.PEOPLE.keys().filter(func(id): return g.viva.folk.shown(id)).size() if alive else 0])
	print("memoria MB %.0f, nodi %d"%[OS.get_static_memory_usage()/1048576.,Performance.get_monitor(Performance.OBJECT_NODE_COUNT)])
	# A step may take 33 ms at thirty frames a second, and a phone is several
	# times slower than this: there must be room.
	print("PASS valbruma_misure" if worst<6. else "FAILED valbruma_misure %.2f"%worst)
	quit(0 if worst<6. else 1)
