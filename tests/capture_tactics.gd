extends SceneTree

# Pictures of a group with duties: seen from afar, in the fight, one sent away.
# godot --fixed-fps 60 --script res://tests/capture_tactics.gd -- FOLDER [mouse]
func _initialize():
	run.call_deferred()

func shoot(path: String):
	RenderingServer.render_loop_enabled = true
	for i in 5:
		await process_frame
	root.get_texture().get_image().save_jpg(path,.9)
	RenderingServer.render_loop_enabled = false

func run():
	RenderingServer.render_loop_enabled = false
	var args := OS.get_cmdline_user_args()
	var g = preload("res://world.tscn").instantiate()
	g.file = "user://tactics-look.cfg"
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame
	g.duel.begin(g,null)
	g.land.road.rehearse(g,"strada")
	g.file = ""
	var name_ := "computer" if "mouse" in args else "telefono"
	if name_=="telefono":
		g.skin.touch = true
		g.skin.arrange()
	var d = g.duel
	d.welcomed = true
	d.briefed = true
	d.lessons = 4
	g.path.choose("mago")
	g.path.spec = "piromante" if g.Path.Vocations.has_spec("mago","piromante") else g.path.page().specs.keys()[0]
	g.refresh()
	g.close()
	var here := Vector3(0,0,-94)
	g.hero.position = here
	for c in 5:
		for i in 10:
			g.land.road.rests[1000+c*10+i] = 9999.
	for i in 3:
		g.land.road.add(g,1510+i,[1,0,0][i],here+Vector3(i*3.-3.,0,[-15.,-14.,-11.5][i]))
	for i in 20:
		g._physics_process(1./30.)
		await process_frame
	await shoot("%s/tattica_prima_%s.jpg"%[args[0],name_])
	for f in g.foes.values():
		f.alert = true
	g.battle_bar.selected = g.foes[1512].actor.get_instance_id()
	for i in 240:
		g.health = 90
		g._physics_process(1./30.)
		if i%5==0:
			await process_frame
		if g.foes.values().any(func(f): return f.singing() and f.wind<1.6):
			break
	await shoot("%s/tattica_canto_%s.jpg"%[args[0],name_])
	g.parry_wait = 0.
	g.action(KEY_V)
	for i in 150:
		if i>45 and not g.foes.values().any(func(f): return f.singing()):
			break
		g.health = 90
		g._physics_process(1./30.)
		if i%5==0:
			await process_frame
	g.duel.silence = 9.
	g.action(KEY_V)
	for i in 30:
		g.health = 90
		g._physics_process(1./30.)
		if i%5==0:
			await process_frame
	await shoot("%s/tattica_isola_%s.jpg"%[args[0],name_])
	d.briefed = false
	for i in 3:
		g._physics_process(1./30.)
	await shoot("%s/tattica_pagina_%s.jpg"%[args[0],name_])
	quit()
