extends SceneTree

func _initialize():
	run.call_deferred()

func capture(name):
	for i in 5:
		await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://build/"+name+".png")

func run():
	var g = preload("res://world.tscn").instantiate()
	g.file = "user://capture-character-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	g.view()
	await capture("village")
	g.CharacterSheet.open(g)
	await capture("character")
	g.CharacterSheet.open(g,1)
	await capture("satchel")
	g.close()
	g.hero.position = g.satchel.SITES[0]
	g.view()
	g.action(KEY_E)
	await capture("merchant")
	g.free()
	quit()
