extends SceneTree

# Screenshots of creation, Classe and Velo on a given glass:
# --resolution 1670x648 … -- /tmp/out left right bottom height [classe …]
# The four numbers are the margins and the height of the page in CSS pixels.
const Glass = preload("res://glass.gd")
const Roster = preload("res://roster.gd")

func _initialize():
	run.call_deferred()

func shoot(path: String):
	for i in 4:
		await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(path,.88)

func run():
	var args := OS.get_cmdline_user_args()
	Glass.trial = PackedFloat64Array([float(args[1]),float(args[2]),float(args[3]),float(args[4])])
	var g = preload("res://world.tscn").instantiate()
	g.file = "user://capture-%s.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	await process_frame
	g.set_physics_process(false)
	Roster.create(g)
	for shot in [["guerriero",""],["tessitore","tessitore"],["branco","branco"]]:
		Roster.draft.vocation = shot[0]
		Roster.draft.shelf = "Mischia" if shot[0]=="branco" else ""
		Roster.draft.side = Roster.Calls.Vocations.page(shot[0]).specs.keys()[2] if shot[1] else ""
		Roster.forge(g)
		await shoot("%s/nuovo-%s.jpg"%[args[0],shot[0]])
	for i in 2:
		Roster.Heroes.create(i,["Tessa","Ulrico"][i],i,i,["ladro","forgiatore"][i])
	Roster.picked = 1
	Roster.open(g,"")
	await shoot(args[0]+"/personaggi.jpg")
	g.choosing = false
	g.path.renown = 38
	g.stage = 3
	g.path.choose("tessitore")
	g.path.follow(g.path.page().specs.keys()[0])
	for tab in [10,11,0,7]:
		g.CharacterSheet.open(g,tab)
		await shoot("%s/pagina-%d.jpg"%[args[0],tab])
	quit()
