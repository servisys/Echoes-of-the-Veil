extends SceneTree

# Pictures of the pages about the fight: options, a level that teaches.
# godot --script res://tests/capture_war_pages.gd -- FOLDER [touch]
func _initialize():
	run.call_deferred()

func shot(name_: String):
	for i in 8:
		await process_frame
	root.get_texture().get_image().save_jpg(OS.get_cmdline_user_args()[0]+"/"+name_+".jpg",.9)

func run():
	var phone := "touch" in OS.get_cmdline_user_args()
	var g = preload("res://world.tscn").instantiate()
	g.file = "user://war-pages.cfg"
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame
	g.land.road.rehearse(g,"tattica")
	g.file = ""
	if phone:
		g.skin.touch = true
	g.skin.arrange()
	g.duel.yard.pick(g,"negromante",10,false)
	g.close()
	preload("res://war_pages.gd").open(g)
	await shot("pagina_combattimento"+("_tel" if phone else ""))
	g.close()
	preload("res://war_pages.gd").heart(g)
	await shot("pagina_classe"+("_tel" if phone else ""))
	g.close()
	g.duel.welcomed = false
	g.hero.position = g.foes.values()[0].actor.position+Vector3(0,0,12)
	g.duel.story(g)
	await shot("pagina_benvenuto"+("_tel" if phone else ""))
	g.close()
	g.duel.hud.teach("NUOVE ABILITÀ",g.duel.BAR.slice(0,2))
	await shot("pagina_impara"+("_tel" if phone else ""))
	quit()
