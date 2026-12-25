extends SceneTree

const Sight = preload("res://sightline.gd")

func _initialize():
	run.call_deferred()

func run():
	var g = preload("res://world.tscn").instantiate()
	g.file = "user://sightline-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	var mira = g.land.mira
	var mesh = mira.get_node("Resident")
	var solid = mesh.material_override
	assert(g.land.sightline.residents.size()==16)
	assert(solid.albedo_color.a==1.)
	g.Relics.track(g,2)
	assert(g.speaker.current==mira and mira.visible and "Parla" in g.buttons[KEY_E].text)
	assert(mesh.material_override.albedo_color.a<.2 and not g.speaker.visible)
	var faded = mesh.material_override
	var direction = g.yaw
	g.yaw = 0.
	g.view()
	assert(mesh.material_override==solid and mesh.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_ON)
	g.yaw = direction
	g.view()
	assert(mesh.material_override==faded)
	g.zoom = 14
	g.view()
	assert(mesh.material_override==solid)
	g.zoom = 5
	g.hero.position = g.land.CHESTS[1]+Vector3(1.3,0,-1.9)
	g.action(KEY_N)
	g.view()
	assert(g.camera.position.y>4.5)
	assert(g.camera.is_position_in_frustum(g.land.CHESTS[1]+Vector3.UP))
	assert(g.quest.keys==[KEY_E] and "Apri" in g.buttons[KEY_E].text)
	g.action(KEY_E)
	g.view()
	assert(g.seeking==0 and g.zoom==5 and g.camera.position.y>4.5)
	for i in 25:
		g._physics_process(1./60)
	assert(g.camera.position.y<3)
	for entry in g.land.sightline.residents:
		var actor = entry.actor
		actor.visible = true
		var point = actor.global_position
		var eye = point+Vector3(0,1.9,2)
		g.land.sightline.update(eye,point+Vector3.FORWARD*3)
		assert(entry.mesh.material_override==entry.faded)
		g.land.sightline.update(eye,point+Vector3.RIGHT*5)
		assert(entry.mesh.material_override==entry.solid)
	assert(Sight.obstruction(Vector3(0,2,5),Vector3.ZERO,Vector3(0,0,-1))==0.)
	assert(Sight.obstruction(Vector3(0,2,5),Vector3.ZERO,Vector3(0,0,6))==0.)
	assert(Sight.obstruction(Vector3(0,8,5),Vector3.ZERO,Vector3(0,0,4))==0.)
	g.hero.position = Vector3(0,0,-7)
	g.yaw = 0.
	g.zoom = 5.
	g.combat_zoom = 0.
	g.remaining = {-5:g.wave()[-5]}
	g.spawn()
	var guard = g.foes[-5].actor
	var sight = g.land.sightline
	g.view()
	var low := float(g.camera.position.y)
	assert(g.land.canopy.get_shader_parameter("player_chest").is_equal_approx(g.hero.position+Vector3.UP*1.12))
	sight.advance(.1,g)
	assert(sight.combat_lift>0. and sight.combat_lift<1.)
	sight.advance(.2,g)
	g.view()
	assert(g.camera.position.y>low+2 and g.yaw==0. and g.zoom==5.)
	g.look_pitch = .21
	g.view()
	assert(is_equal_approx(-g.camera.rotation.x,.21))
	sight.advance(.5,g)
	assert(sight.combat_lift==0.)
	g.look_pitch = INF
	sight.advance(.3,g)
	assert(sight.combat_lift>.99)
	# Beside the foe the camera stands at the flank, then returns.
	assert(sight.beside>.9)
	guard.position.x = 6.
	sight.advance(1.2,g)
	g.view()
	assert(sight.combat_lift==0. and is_equal_approx(low,g.camera.position.y))
	DirAccess.remove_absolute(g.file)
	await create_timer(1.2).timeout
	g.free()
	await create_timer(.35).timeout
	print("PASS sightline")
	quit()
