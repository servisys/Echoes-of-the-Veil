extends SceneTree

# Screenshots of creation, Classe and Velo on a given glass:
# --resolution 1670x648 … -- /tmp/out left right bottom height [classe …]
# "peoples" after the numbers takes only the pages where the people matters.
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
	if "peoples" in args:
		for shot in [["razza-orco",0,5,"guerriero",""],["razza-goblin",0,6,"mago",""],["classe-poggiano",1,7,"ranger","natura"],["classe-negata",1,5,"paladino","acciaio"],["aspetto-orco",3,5,"barbaro",""]]:
			Roster.draft.merge({"step":shot[1],"origin":shot[2],"vocation":shot[3],"shelf":shot[4],"reading":false,"side":""},true)
			Roster.forge(g)
			await shoot("%s/%s.jpg"%[args[0],shot[0]])
		quit()
		return
	for shot in [["1-razza",0,"guerriero",""],["2-classe",1,"tessitore",""],["2-ruolo",1,"stregone","Magia"],["2-scopri",1,"tessitore","morte"],["2-valori",2,"mago",""],["3-aspetto",3,"ladro",""],["4-nome",4,"barbaro",""]]:
		Roster.draft.merge({"origin":mini(4,shot[1]),"step":shot[1],"vocation":shot[2],"shelf":shot[3],"reading":shot[0]=="2-scopri","side":""},true)
		Roster.forge(g)
		await shoot("%s/%s.jpg"%[args[0],shot[0]])
	g.panel.find_child("Step3",true,false).pressed.emit()
	g.panel.find_child("Shelf5",true,false).pressed.emit()
	await shoot(args[0]+"/3-capelli.jpg")
	Roster.Heroes.folder = "user://capture-%s"%Time.get_ticks_usec()
	for i in 4:
		Roster.Heroes.create(i,Roster.Heroes.NAMES[i],i,0,["ladro","forgiatore","mago","branco"][i])
	Roster.picked = 1
	Roster.open(g,"")
	await shoot(args[0]+"/personaggi.jpg")
	Roster.farewell(g,1)
	await shoot(args[0]+"/elimina.jpg")
	for i in 4:
		Roster.Heroes.erase(i)
	g.choosing = false
	g.path.renown = 38
	g.stage = 3
	g.path.choose("tessitore")
	g.path.follow(g.path.page().specs.keys()[0])
	for i in 9:
		g.loot.owned[i*3] = 1+i%2
	g.satchel.owned = g.satchel.owned.map(func(_o): return true)
	g.CharacterSheet.Wardrobe.chosen = 100
	for tab in [[0,0],[0,1],[0,2],[3,0],[3,1],[3,2],[6,0],[6,1],[6,2],[10,0]]:
		g.CharacterSheet.Calls.leaf[tab[0]] = tab[1]
		g.CharacterSheet.open(g,tab[0])
		await shoot("%s/pagina-%d-%d.jpg"%[args[0],tab[0],tab[1]])
	quit()
