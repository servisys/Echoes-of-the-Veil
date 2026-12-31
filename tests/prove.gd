extends SceneTree

# The address of a trial opens that trial and no other: "mareviva" once opened
# "mare", since the older name is the beginning of the new one.
const Lapidi = preload("res://lapidi.gd")
const Contrade = preload("res://contrade.gd")

func _initialize():
	run.call_deferred()

func run():
	for name in Lapidi.CHAPTERS:
		assert(Lapidi.asked("?prova="+name)==name,name)
		assert(Lapidi.asked("?v=12&prova="+name+"&x=1")==name,name)
	for name in Lapidi.READY:
		assert(name in Lapidi.CHAPTERS,name)
	for query in ["","?","?prova=","?prova=niente","?prova=marevivax","?riprova=mare"]:
		assert(Lapidi.asked(query)=="",query)
	# Every living land has its own, and the hero wakes up in its village.
	var g = preload("res://world.tscn").instantiate()
	g.file = "user://prove-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame
	var ids: Array = g.vite.lands.map(func(l): return l.id)
	g.free()
	for i in 3:
		await process_frame
	assert(ids.size()==Contrade.LANDS.size())
	for id in ids:
		assert(Lapidi.asked("?prova="+id+"viva")==id+"viva",id)
		g = preload("res://world.tscn").instantiate()
		g.file = "user://prove-%d.cfg"%Time.get_ticks_usec()
		root.add_child(g)
		g.set_physics_process(false)
		await process_frame
		g.land.road.rehearse(g,id+"viva")
		var l = g.vite.called(id)
		assert(l.within(g.hero.position) and g.hero.position.distance_to(l.at(l.hearth))<30.,id)
		g.free()
		for i in 3:
			await process_frame
	print("PASS prove")
	quit()
