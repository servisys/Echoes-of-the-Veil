extends SceneTree

# Pictures of the pages about the classes: creation, Classe and Velo.
# godot --script res://tests/capture_calling.gd -- FOLDER [touch]
func _initialize():
	run.call_deferred()

func shot(name_: String):
	# A name asked for by hand skips the rest.
	var only := Array(OS.get_cmdline_user_args()).slice(1).filter(func(a): return a!="touch")
	if only and not only.any(func(o): return o in name_):
		return
	for i in 8:
		await process_frame
	root.get_texture().get_image().save_jpg(OS.get_cmdline_user_args()[0]+"/"+name_+".jpg",.9)

func run():
	var g = preload("res://world.tscn").instantiate()
	g.file = "user://calling-look.cfg"
	root.add_child(g)
	g.set_physics_process(false)
	if "touch" in OS.get_cmdline_user_args():
		g.skin.touch = true
		g.skin.arrange()
	var Roster = preload("res://roster.gd")
	for view in [["architetto","morte",""],["druido","Tank","tempesta"],["mago","Magia",""]]:
		Roster.picked = 0
		Roster.draft = {"name":"Vesna","origin":2,"vocation":view[0],"shelf":view[1],"side":view[2],"step":1,"reading":view[2]!=""}
		Roster.forge(g)
		await shot("crea_"+view[0])
	g.close()
	g.choosing = false
	g.stage = 3
	g.path.choose("tessitore")
	g.path.renown = 10
	g.path.follow("echi")
	g.refresh()
	g.CharacterSheet.open(g,10)
	await shot("classe")
	g.archive.choice = 1
	g.path.lore = {"arcana":44.,"marziale":3.,"sogno":200.}
	g.path.study = ["arcana","marziale"]
	g.path.deeds = {"uso":170.,"vittorie":26.}
	g.path.risen = ["lama"]
	g.path.renown = 30
	g.rise.listen(g)
	g.path.evolve("lama")
	g.refresh()
	g.CharacterSheet.open(g,11)
	await shot("velo")
	g.CharacterSheet.open(g,5)
	await shot("patto")
	g.close()
	g.hero.position = Vector3(0,0,4)
	g.refresh()
	g.view()
	g.craft.c.pool = 2.
	for i in 4:
		g._physics_process(1./30)
		await process_frame
	await shot("barra_anime")
	g.path.choose("stregone")
	g.path.follow(g.path.page().specs.keys()[0])
	g.refresh()
	g.craft.c.pool = 78.
	for i in 6:
		g._physics_process(1./30)
		await process_frame
	await shot("barra_stregone")
	quit()
