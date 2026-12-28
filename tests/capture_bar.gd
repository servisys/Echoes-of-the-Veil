extends SceneTree

# Pictures of the action bar of the computer: new hero, wounded beside a fire,
# grown hero in a fight, and the longest bar.
# godot --fixed-fps 60 --script res://tests/capture_bar.gd -- FOLDER
func _initialize():
	run.call_deferred()

func shot(g,name_: String):
	g.view()
	RenderingServer.render_loop_enabled = true
	for i in 5:
		await process_frame
	root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0]+"/"+name_+".png")
	RenderingServer.render_loop_enabled = false

func run():
	RenderingServer.render_loop_enabled = false
	var g = preload("res://world.tscn").instantiate()
	g.file = "user://bar-look.cfg"
	root.add_child(g)
	g.set_physics_process(false)
	for i in 3:
		await process_frame
	for node in g.get_children():
		if node.get_script()==preload("res://overture.gd"):
			node.queue_free()
	g.file = ""
	g.skin.touch = false
	g.path.choose("negromante")
	g.path.origin = 1
	g.craft.sync(g)
	g.duel.begin(g,null)
	g.close()
	await shot(g,"nuovo")
	g.duel.lessons = 2
	g.health = 87
	g.hero.position = g.land.START
	g._physics_process(1./30.)
	await shot(g,"ferito")
	g.duel.lessons = 4
	g.path.renown = 38
	g.path.follow(g.path.page().specs.keys()[0])
	g.path.risen = [g.Path.Evolutions.ALL.keys()[0]]
	g.path.evolve(g.path.risen[0])
	g.craft.sync(g)
	g.health = 100
	g.duel.energy = 100.
	g._physics_process(1./30.)
	await shot(g,"cresciuto")
	g.land.road.rehearse(g,"scontro")
	g.close()
	g.refresh()
	g.duel.restart(g,1)
	g.duel.lessons = 4
	for key in g.duel.COST:
		g.duel.seen[g.duel.Lore.shown(g,key)] = true
	g.hero.position = g.foes.values()[0].actor.position+Vector3(0,0,5.)
	for i in 60:
		if g.duel.casting.is_empty() and g.duel.advised:
			g.action(g.duel.advised)
		g._physics_process(1./30.)
		if i%7==0:
			await process_frame
	await shot(g,"scontro")
	quit()
