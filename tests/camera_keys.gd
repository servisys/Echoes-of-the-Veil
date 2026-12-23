extends SceneTree

func _initialize():
	run.call_deferred()

func key(code: Key,down: bool):
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func right_button(down: bool):
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_RIGHT
	event.pressed = down
	event.button_mask = MOUSE_BUTTON_MASK_RIGHT if down else 0
	root.push_input(event,true)

func mouse(delta: Vector2,held:=true):
	var event := InputEventMouseMotion.new()
	event.screen_relative = delta
	event.button_mask = MOUSE_BUTTON_MASK_RIGHT if held else 0
	root.push_input(event,true)

func free_look(g):
	var start: Vector3 = g.camera.position
	var home: Vector3 = g.hero.position
	mouse(Vector2(50,100),false)
	assert(g.yaw==0 and is_inf(g.look_pitch))
	right_button(true)
	mouse(Vector2(60,-100))
	g.view()
	assert(g.mouse_look and g.yaw<0 and g.camera.rotation.x>0)
	assert(g.camera.position.y<start.y and g.camera.position.y>.45)
	mouse(Vector2(-60,-1000))
	g.view()
	assert(is_equal_approx(g.camera.rotation.x,deg_to_rad(55)) and g.camera.position.y>.45)
	mouse(Vector2(0,1000))
	g.view()
	assert(is_equal_approx(g.camera.rotation.x,deg_to_rad(-80)) and g.camera.position.y>start.y)
	right_button(false)
	var pose: Transform3D = g.camera.transform
	mouse(Vector2(30,40),false)
	g.view()
	assert(not g.mouse_look and pose.is_equal_approx(g.camera.transform) and g.hero.position==home)
	right_button(true)
	g.action(KEY_B)
	assert(not g.mouse_look)
	right_button(true)
	mouse(Vector2(0,-100))
	assert(not g.mouse_look and is_equal_approx(g.look_pitch,deg_to_rad(80)))
	right_button(false)
	g.close()
	g.action(KEY_N)
	assert(is_inf(g.look_pitch))
	g.yaw = 0.
	g.view()
	assert(g.camera.position.is_equal_approx(start))
	# The same mouse travel must give the same view at different frame rates.
	var results := []
	for fps in [30,144]:
		g.yaw = 0.
		g.look_pitch = INF
		g.view()
		right_button(true)
		for frame in fps:
			mouse(Vector2(60,80)/fps)
			g._physics_process(1./fps)
		right_button(false)
		results.append(g.camera.transform)
	assert(results[0].is_equal_approx(results[1]))
	g.zoom = 14.
	g.view()
	assert(is_equal_approx(-g.camera.rotation.x,g.look_pitch))
	g.zoom = 5.55
	g.yaw = 0.
	g.look_pitch = INF
	g.descent.enter(g,1)
	var before: float = g.camera.rotation.x
	right_button(true)
	mouse(Vector2(0,40))
	g.view()
	assert(is_equal_approx(g.camera.rotation.x,before-.24))
	g._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	assert(not g.mouse_look)
	g.descent.leave(g)
	g.look_pitch = INF
	g.view()

func orbit_in_motion(g):
	var home: Vector3 = g.hero.position
	var zoom: float = g.zoom
	for fps in [30,120]:
		g.hero.position = home
		g.yaw = 0.
		g.hero.rotation.y = 0.
		g.running = fps==120
		key(KEY_W,true)
		g._physics_process(1./fps)
		right_button(true)
		mouse(Vector2(350,55))
		for i in fps/4:
			g._physics_process(1./fps)
		assert(g.yaw<-2. and g.facing.is_equal_approx(Vector3.FORWARD))
		assert(g.hero.position.z<home.z-1. and is_equal_approx(g.hero.position.x,home.x))
		right_button(false)
		g._physics_process(1./fps)
		assert(g.yaw<-2. and g.facing.is_equal_approx(Vector3.FORWARD))
		var before: Vector3 = g.hero.position
		key(KEY_UP,true)
		key(KEY_UP,false)
		g._physics_process(1./fps)
		assert(is_zero_approx(g.yaw) and is_inf(g.look_pitch) and g.zoom==zoom)
		assert(g.hero.position.z<before.z and is_equal_approx(g.hero.position.x,home.x))
		assert(g.camera.position.z>g.hero.position.z)
		key(KEY_W,false)
		g._physics_process(1./fps)
	g.running = false
	g.hero.position = home
	g.hero.rotation.y = .8
	right_button(true)
	mouse(Vector2(-190,10))
	key(KEY_UP,true)
	g._physics_process(.02)
	assert(is_equal_approx(g.yaw,.8) and g.hero.position==home and g.mouse_look)
	key(KEY_UP,false)
	right_button(false)
	g.yaw = 0.
	key(KEY_W,true)
	key(KEY_D,true)
	for i in 6:
		g._physics_process(.02)
	var heading: Vector3 = g.facing
	right_button(true)
	mouse(Vector2(160,0))
	key(KEY_UP,true)
	key(KEY_UP,false)
	right_button(false)
	g._physics_process(.02)
	assert(g.facing.is_equal_approx(heading))
	assert(Vector3.FORWARD.rotated(Vector3.UP,g.yaw).is_equal_approx(heading))
	key(KEY_D,false)
	key(KEY_W,false)
	g._physics_process(.02)
	assert(is_zero_approx(g.orbit_offset))
	g.hero.position = home
	g.yaw = 0.
	g.hero.rotation.y = 0.
	g.facing = Vector3.FORWARD
	g.view()

func run():
	var g = preload("res://world.tscn").instantiate()
	g.file = "user://camera-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame
	free_look(g)
	orbit_in_motion(g)
	var home: Vector3 = g.hero.position
	var initial: Vector3 = g.camera.position
	for binding in [&"camera_left",&"camera_right",&"interact"]:
		for event in InputMap.action_get_events(binding):
			for other in [&"camera_left",&"camera_right",&"interact"]:
				if other!=binding:
					assert(not InputMap.action_has_event(other,event))
	key(KEY_E,true)
	for i in 15:
		g._physics_process(1./30.)
	assert(is_equal_approx(g.yaw,-PI/3.) and g.camera.position.x<initial.x)
	assert(g.stage==0 and g.hero.position==home)
	key(KEY_Q,true)
	g._physics_process(.1)
	assert(is_equal_approx(g.yaw,-PI/3.))
	key(KEY_E,false)
	for i in 30:
		g._physics_process(1./60.)
	assert(is_zero_approx(g.yaw))
	key(KEY_B,true)
	key(KEY_B,false)
	g._physics_process(.2)
	assert(g.panel and is_zero_approx(g.yaw))
	g.close()
	key(KEY_W,true)
	for i in 12:
		g._physics_process(1./60.)
	assert(g.yaw>0 and g.hero.position.x<home.x and g.hero.position.z<home.z)
	key(KEY_Q,false)
	key(KEY_W,false)
	var last: float = g.yaw
	g._physics_process(.1)
	assert(g.yaw==last)
	g.hero.position = home
	assert(g.buttons[KEY_E].text.begins_with("T"))
	key(KEY_T,true)
	key(KEY_T,false)
	assert(g.stage==1)
	g.yaw = 0.
	right_button(true)
	mouse(Vector2(270,0))
	key(KEY_W,true)
	g.evade()
	assert(g.roll>0 and g.facing.is_equal_approx(Vector3.FORWARD))
	key(KEY_W,false)
	right_button(false)
	DirAccess.remove_absolute(g.file)
	g.free()
	await create_timer(.8).timeout
	print("PASS camera_keys")
	quit()
