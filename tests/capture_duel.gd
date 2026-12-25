extends SceneTree

# Pictures of the slow fight with the classes, on a phone.
# godot --script res://tests/capture_duel.gd -- FOLDER class/path/evolution...
func _initialize():
	run.call_deferred()

func shot(name_: String):
	for i in 4:
		await process_frame
	root.get_texture().get_image().save_jpg(OS.get_cmdline_user_args()[0]+"/"+name_+".jpg",.9)

func run():
	var args := OS.get_cmdline_user_args()
	var g = preload("res://world.tscn").instantiate()
	g.file = "user://duel-look.cfg"
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame
	g.land.road.rehearse(g,"scontro")
	g.file = ""
	if not "mouse" in args:
		g.skin.touch = true
		g.skin.arrange()
	if "scelta" in args:
		g.welcome()
		await shot("duello_scelta")
		g.duel.offer_group(g,"natura","","")
		await shot("duello_scelta2")
		g.duel.paths(g,"architetto")
		await shot("duello_scelta3")
		g.duel.evolutions(g,"architetto","colosso")
		await shot("duello_scelta4")
		g.close()
	var d = g.duel
	for row in args.slice(1):
		if not "/" in row:
			continue
		var way: PackedStringArray = row.split("/")
		g.path.renown = 38
		d.choose(g,way[0])
		if "pagina" in args:
			await shot("duello_%s_pagina"%way[0])
		g.path.spec = way[1]
		g.path.risen = [way[2]] if way.size()>2 else []
		g.path.evolve(way[2] if way.size()>2 else "")
		g.close()
		g.refresh()
		d.restart(g,3)
		d.lessons = 4
		for key in [KEY_J,KEY_K,KEY_V,KEY_L,KEY_H,KEY_5,KEY_6,KEY_7]:
			d.seen[d.Lore.shown(g,key)] = true
		var foe = g.foes.values()[0]
		g.hero.position = foe.actor.position+Vector3(0,0,8. if d.far(g) else 2.4)
		g.zoom = 7.4
		for i in 105:
			if d.casting.is_empty() and d.advised and i<95:
				var key: int = d.advised
				if key in [KEY_5,KEY_6,KEY_7]:
					g.battle_bar.activate(4+key-KEY_5)
				else:
					g.action(key)
			g._physics_process(1./30.)
			if i%7==0:
				await process_frame
		await shot("duello_"+way[0])
	quit()
