extends SceneTree

# What the living regions cost, without a picture: opening, memory, nodes and
# the time of one step of the game in their busiest places. The numbers are of
# the machine that runs it, not of a phone: run it alone.
const SPOTS := {
	"borgo":[["rivastorta",Vector2(32,14)],["banco",Vector2(-26,47)]],
	"mare":[["paese",Vector2(-46,5)],["cantiere",Vector2(47,-12)]],
	"secca":[["paese",Vector2(48,14)],["mutua",Vector2(-48,14)]],
	"fondo":[["paese",Vector2(-38,46)],["scavo",Vector2(-42,-30)]],
	"citta":[["paese",Vector2(64,14)],["guardaroba",Vector2(-60,6)]],
	"cielo":[["paese",Vector2(48,4)],["anticamera",Vector2(-48,-2)]],
	"isola":[["paese",Vector2(-50,-1)],["scuola",Vector2(46,-2)]],
	"delta":[["tornacqua",Vector2(-277,92)],["reti",Vector2(-228,104)]],
	"colli":[["buonriposo",Vector2(270,95)],["salotto",Vector2(304,70)]],
	"pineta":[["goccialenta",Vector2(-79,8)],["segheria",Vector2(-48,-10)]],
	"campi":[["tavolalunga",Vector2(141,-13)],["forno",Vector2(74,-13)]],
	"selva":[["ceppovivo",Vector2(-186,-22)],["carbonaia",Vector2(-280,-18)]],
	"piana":[["nonaspiga",Vector2(218,-19)],["torre",Vector2(258,-6)]],
	"cenere":[["borgo",Vector2(212,-102)],["fonderia",Vector2(-104,-78)],["dune",Vector2(-60,-84)]],
	"monte":[["rifugio",Vector2(-349,-6)],["voliera",Vector2(-410,75)],["vetta",Vector2(-463,40)]],
	"sale":[["borgo",Vector2(-232,170)],["cataste",Vector2(-132,165)],["abbazia",Vector2(268,158)]],
	"nevi":[["sottovoce",Vector2(-92,54)],["cava",Vector2(104,78)]],
	"palude":[["fondolume",Vector2(-90,66)],["distilleria",Vector2(60,-20)]],
	"arcipelago":[["riparo",Vector2(-88,52)],["faro",Vector2(108,-50)]],
	"largo":[["chiglia",Vector2(-88,72)],["asta",Vector2(80,-28)]],
	"alba":[["quasigiorno",Vector2(-83,17)],["banco",Vector2(-42,-86)]],
}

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
	g.refresh()
	g.file = ""
	g.close()
	var worst := 0.
	for land in SPOTS:
		var life = g.vite.called(land)
		if life.has_method("grown"):
			life.rehearse(g)
			life.prepare(g)
		elif life.C:
			life.realm(g).prepare()
		for spot in SPOTS[land]:
			g.hero.position = life.at(spot[1])
			g.viva.clock.hour = 10.
			for i in 120:
				g.health = 100
				g._physics_process(1./30.)
			var list := []
			for i in 300:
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
			worst = maxf(worst,sum/list.size())
			print("%s, %s: media %.2f ms, 95%% entro %.2f ms, nemici %d, persone in vista %d"%[land,spot[0],sum/list.size(),list[int(list.size()*.95)],g.foes.size(),life.folk.PEOPLE.keys().filter(func(id): return life.folk.shown(id)).size()])
	print("memoria MB %.0f, nodi %d"%[OS.get_static_memory_usage()/1048576.,Performance.get_monitor(Performance.OBJECT_NODE_COUNT)])
	# A step may take 33 ms at thirty frames a second, and a phone is several
	# times slower than this: there must be room.
	print("PASS contrade_misure" if worst<6. else "FAILED contrade_misure %.2f"%worst)
	quit(0 if worst<6. else 1)
