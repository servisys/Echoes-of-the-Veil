extends SceneTree

func _initialize():
	run.call_deferred()

func key(code: Key,down: bool):
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func run():
	var g = preload("res://world.tscn").instantiate()
	g.file = "user://camera-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame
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
	DirAccess.remove_absolute(g.file)
	g.free()
	await create_timer(.8).timeout
	print("PASS camera_keys")
	quit()
