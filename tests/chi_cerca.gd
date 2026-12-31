extends SceneTree

# Who looks for a hero that has grown: nobody before level 25, then the great
# stories of the lands that are open, the latest first, none already begun.
# The touch leaves a mark on the map and begins nothing.
# "-- picture.png" with a screen saves the page as well.
const Quests = preload("res://quests.gd")
var g

func _initialize():
	run.call_deferred()

func names() -> Array:
	return g.vite.calls(g).map(func(c): return c[1])

func run():
	var args := OS.get_cmdline_user_args()
	g = preload("res://world.tscn").instantiate()
	g.file = "user://chi-cerca-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame
	assert(names().is_empty())
	g.land.road.rehearse(g,"mareviva")
	assert(g.path.level()<25 and names().is_empty())
	g.path.grow_to(25)
	assert(names()==["mare_arrivi"],str(names()))
	g.path.grow_to(27)
	# The passenger waits for the yard to be closed.
	assert(names()==["largo_polena","mare_arrivi"],str(names()))
	g.vite.called("mare").free_camp(g,"prova")
	assert(names()==["largo_polena","mare_passeggero","mare_arrivi"],str(names()))
	g.vite.called("mare").tales.stage["mare_arrivi"] = 1
	assert(not "mare_arrivi" in names())
	g.path.grow_to(36)
	assert(Quests.calls(g).size()==Quests.CALLS and names()[0]=="palude_festa",str(names()))
	var one: Dictionary = Quests.calls(g).filter(func(e): return e.id=="Callmare_passeggero" or e.id=="Callnevi_guerra")[0]
	g.CharacterSheet.open(g,6)
	assert(g.panel.find_child("Quests",true,false).get_child_count()==Quests.list(g).size()+Quests.CALLS)
	if args:
		var rows: Control = g.panel.find_child("Quests",true,false)
		await process_frame
		(rows.get_parent() as ScrollContainer).ensure_control_visible(rows.get_child(-1))
		for i in 6:
			await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(args[0])
	var before := str(g.vite.lands.map(func(l): return l.tales.stage))
	one.act.call()
	assert(g.atlas.marked and g.atlas.mark!=Vector3.ZERO and str(g.vite.lands.map(func(l): return l.tales.stage))==before)
	# As kept with the character.
	var data := ConfigFile.new()
	g.atlas.store(data)
	var at: Vector3 = g.atlas.mark
	g.atlas.unpin()
	g.atlas.restore(g,data)
	assert(g.atlas.marked and g.atlas.mark==at)
	g.free()
	for i in 3:
		await process_frame
	print("PASS chi_cerca")
	quit()
