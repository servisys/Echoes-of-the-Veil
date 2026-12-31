extends SceneTree

# The arrow on the ground that comes up around an older place (approdo.gd
# lead): following it, and nothing else, one reaches the stronghold, the
# village, every hidden place and the older street, from both ends.
var g

func _initialize():
	run.call_deferred()

func walk(life,from: Vector3,to: Vector3) -> String:
	g.hero.position = g.land.walkable(from,from)
	var gone := 0.
	for i in 900:
		var here: Vector3 = g.hero.position
		if here.distance_to(to)<3.2:
			return ""
		var next: Vector3 = life.lead(g,to)
		var way: Vector3 = (next-here).slide(Vector3.UP).limit_length(.4)
		if i%60==0:
			gone = here.distance_to(to)
		g.hero.position = g.land.walkable(here,here+way)
		if g.hero.position.distance_to(here)<.02 and here.distance_to(next)>.5:
			return "fermo a %s verso %s"%[life.flat(here),life.flat(next)]
	return "non arriva, ferma a %s"%life.flat(g.hero.position)

func run():
	g = preload("res://world.tscn").instantiate()
	g.file = "user://approdo-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame
	var bad := 0
	for id in ["isola","mare","secca","cielo","fondo","citta"]:
		g.land.road.rehearse(g,id+"viva")
		var life = g.vite.called(id)
		var was := Time.get_ticks_usec()
		life.chart()
		print("%s: la carta si fa in %d ms"%[id,(Time.get_ticks_usec()-was)/1000])
		var ends := [life.at(life.hearth),life.at(life.FORT.at)]
		for from in ends:
			var goals := [["fortezza",life.at(life.FORT.at)],["paese",life.at(life.hearth)],["centro",life.at(Vector2(0,8) if id=="cielo" else Vector2(3,26) if id=="citta" else Vector2(0,20))]]
			for one in life.HIDDEN:
				goals.append([one[0],life.at(one[1])])
			for one in goals:
				if life.has_method("up") and life.up(one[1]):
					# Up the ladder: the arrow stops at its foot.
					one[1] = life.Town.C+life.Town.QUAY
				var said := walk(life,from,one[1])
				if said:
					bad += 1
					print("  - %s, %s da %s: %s"%[id,one[0],life.flat(from),said])
	g.free()
	for i in 3:
		await process_frame
	print("PASS approdo" if not bad else "FAILED approdo %d"%bad)
	quit(0 if not bad else 1)
