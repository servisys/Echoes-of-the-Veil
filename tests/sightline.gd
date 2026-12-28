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
	# Mira stands between the camera and the hero, and stays in the picture.
	var look = mira.get_meta("look")
	assert(mesh.material_override==solid and look.visible)
	assert(Sight.obstruction(g.camera.global_position,g.hero.global_position,mira.global_position)>.9)
	# The camera steps aside until both are seen, without touching the yaw.
	var direction = g.yaw
	for i in 90:
		g._physics_process(1./60)
		assert(look.visible)
	assert(g.yaw==direction and absf(g.land.sightline.aside)>.2)
	assert(Sight.obstruction(g.camera.global_position,g.hero.global_position,mira.global_position)<.1)
	assert(g.speaker.visible)
	# Seen from the other side there is nobody to avoid.
	g.yaw = direction+PI
	for i in 90:
		g._physics_process(1./60)
	assert(is_zero_approx(g.land.sightline.aside) and mesh.material_override==solid)
	g.yaw = direction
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
		var body = actor.get_meta("look")
		# Only a lens inside the body hides it, and it comes back at once.
		g.land.sightline.update(point+Vector3(0,1.6,.3),point+Vector3.FORWARD*3)
		assert(entry.mesh.material_override==entry.faded and not body.visible)
		g.land.sightline.update(point+Vector3(0,1.9,2),point+Vector3.FORWARD*3)
		assert(entry.mesh.material_override==entry.solid and body.visible)
		assert(entry.mesh.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_ON)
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
