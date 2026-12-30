extends SceneTree

# Pictures of what tells the classes apart: the step of the abilities in the
# creation, the three trees, the sheet, the record of a fight, the page of the
# class and a master. On the glass of a phone or of a computer:
# --resolution 1408x648 … -- /tmp/out left right bottom height [class]
const Glass = preload("res://glass.gd")
const Roster = preload("res://roster.gd")

func _initialize():
	run.call_deferred()

func shoot(path: String):
	for i in 4:
		await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(path,.9)

func run():
	var args := OS.get_cmdline_user_args()
	Glass.trial = PackedFloat64Array([float(args[1]),float(args[2]),float(args[3]),float(args[4])])
	var id: String = args[5] if args.size()>5 else "ladro"
	var g = preload("res://world.tscn").instantiate()
	g.file = "user://capture-%s.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	await process_frame
	g.set_physics_process(false)
	g.skin.touch = float(args[4])<700.
	Roster.create(g)
	Roster.draft.merge({"origin":1,"step":2,"vocation":id},true)
	Roster.forge(g)
	await shoot(args[0]+"/creazione.jpg")
	g.choosing = false
	g.path.origin = 1
	g.path.renown = 150
	g.stage = 3
	g.path.choose(id)
	g.path.follow(g.path.page().specs.keys()[0])
	g.CharacterSheet.Trade.Talents.plant(g.path)
	g.path.talents.erase("0.6")
	g.path.skills = {"open":2,"art0":3,"new0":1}
	g.satchel.coins = 900
	var Dice = g.CharacterSheet.Trade.Dice
	Dice.record = ["Arma su Guscio • d20 14+5 contro CA 13: a segno • 21 danni","Guscio: d20 6+5 contro la tua CA 15 • mancato","Stoccata su Guscio • critico • 88 danni","Guscio: salvezza su Destrezza, d20 15+6 contro 12 • riuscita, 9 danni","Arma su Guscio • d20 3+5 contro CA 13: di striscio • 9 danni"]
	for tab in [[3,0],[3,1],[3,2],[10,0],[10,2]]:
		g.CharacterSheet.Calls.leaf[tab[0]] = tab[1]
		g.CharacterSheet.open(g,tab[0])
		await shoot("%s/pagina-%d-%d.jpg"%[args[0],tab[0],tab[1]])
	quit()
