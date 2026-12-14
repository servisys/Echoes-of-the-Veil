extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var g = preload("res://world.tscn").instantiate()
	g.file = "user://resonance-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	g.stage = 4
	g.path.owned[0] = true
	g.remaining = {-30:500}
	g.spawn()
	g.hero.position = Vector3(1,0,-30)
	for i in 3:
		g.strike = 0
		g.action(KEY_J)
		g.impact.advance(g,.1)
		assert(g.resonance==0)
		g.impact.advance(g,.3)
	assert(g.remaining[-30]==408 and g.resonance==5)
	g.view()
	assert("+12" in g.buttons[KEY_K].text)
	g.action(KEY_P)
	assert("5.5 m" in g.panel.find_child("EchoPower",true,false).text)
	g._physics_process(.25)
	assert(g.resonance==5)
	g.close()
	g.echo = .2
	g.action(KEY_K)
	assert(g.resonance==5)
	g.echo = 0
	g.action(KEY_K)
	assert(g.resonance==0 and g.impact.waves[-1].sigil.material_override.get_shader_parameter("charged"))
	g.impact.advance(g,.72)
	assert(g.remaining[-30]==321)
	g.path.hybrid = true
	g.echo = 0
	g.action(KEY_K)
	assert(g.impact.waves[-1].spin<0 and g.impact.waves[-1].fx.material_override.get_shader_parameter("hybrid"))
	g.impact.advance(g,.73)
	g.path.hybrid = false
	g.resonance = .01
	g._physics_process(.02)
	assert(g.resonance==0)
	g.path.origin = 1
	for job in 6:
		g.path.job = job
		g.path.secret = true
		g.echo = 0
		g.action(KEY_K)
		var cast = g.impact.waves[-1]
		assert(cast.radius==(5.5 if job==3 else 6.5))
		assert(cast.sigil.mesh.get_surface_count()==1 and not cast.payload.charged)
		g.impact.advance(g,.73)
	assert(g.impact.sigils.cache.size()==6 and g.impact.waves.is_empty())
	g.resonance = 4
	g.spirit = true
	g.refresh()
	assert(g.resonance==0)
	await create_timer(1.3).timeout
	DirAccess.remove_absolute(g.file)
	g.free()
	await create_timer(.3).timeout
	print("PASS resonance")
	quit()
