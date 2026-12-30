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
	button(MOUSE_BUTTON_RIGHT,down)

func button(index: MouseButton,down: bool):
	var event := InputEventMouseButton.new()
	event.button_index = index
	event.position = Vector2(500,230)
	event.pressed = down
	event.button_mask = (1<<(index-1)) if down else 0
	root.push_input(event,true)

func mouse(delta: Vector2,held:=true,mask:=MOUSE_BUTTON_MASK_RIGHT):
	var event := InputEventMouseMotion.new()
	event.screen_relative = delta
	event.button_mask = mask if held else 0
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
	g.zoom = 7.4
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

func ahead(g) -> Vector3:
	return Vector3.FORWARD.rotated(Vector3.UP,g.yaw)

func steps(g,count: int,fps:=60) -> Vector3:
	var from: Vector3 = g.hero.position
	for i in count:
		g._physics_process(1./fps)
	return g.hero.position-from

func classic(g):
	var home: Vector3 = g.hero.position
	for fps in [30,120]:
		# Left button looks around. W then walks along the old heading while
		# the camera returns behind the character.
		g.hero.position = home
		g.yaw = 0.
		g.hero.rotation.y = 0.
		button(MOUSE_BUTTON_LEFT,true)
		mouse(Vector2(200,0),true,MOUSE_BUTTON_MASK_LEFT)
		assert(g.orbiting and g.yaw<-1. and g.travel_yaw==0.)
		key(KEY_W,true)
		var moved := steps(g,fps/4,fps)
		assert(moved.z<-1. and is_zero_approx(moved.x) and g.yaw<-1.)
		button(MOUSE_BUTTON_LEFT,false)
		steps(g,fps*3,fps)
		assert(absf(g.yaw)<.01 and absf(g.hero.rotation.y)<.01)
		# Right button steers: the walk bends with the view at once.
		g.hero.position = home
		right_button(true)
		mouse(Vector2(150,0))
		assert(is_zero_approx(g.orbit_offset) and g.yaw<-.8)
		moved = steps(g,fps/4,fps)
		assert(moved.normalized().dot(ahead(g))>.999)
		assert(absf(angle_difference(g.hero.rotation.y,g.yaw))<.01)
		right_button(false)
		moved = steps(g,2,fps)
		assert(moved.normalized().dot(ahead(g))>.999)
		key(KEY_W,false)
	# Steering turns a standing character too, and makes A and D sidestep.
	g.hero.position = home
	g.yaw = 0.
	right_button(true)
	mouse(Vector2(-100,0))
	assert(steps(g,20).is_zero_approx() and is_equal_approx(g.hero.rotation.y,.6))
	key(KEY_D,true)
	var side := steps(g,6)
	assert(absf(side.normalized().dot(ahead(g)))<.001 and is_equal_approx(g.yaw,.6))
	key(KEY_D,false)
	# Both buttons run forward.
	button(MOUSE_BUTTON_LEFT,true)
	assert(steps(g,6).normalized().dot(ahead(g))>.999)
	button(MOUSE_BUTTON_LEFT,false)
	right_button(false)
	assert(steps(g,6).is_zero_approx() and not g.mouse_look and not g.orbiting)
	# Q and E sidestep, S backs away, always facing the heading.
	g.hero.position = home
	g.yaw = 0.
	steps(g,30)
	g.hero.position = home
	key(KEY_E,true)
	assert(steps(g,6).x>.4 and g.yaw==0. and absf(g.hero.rotation.y)<.001)
	key(KEY_E,false)
	key(KEY_Q,true)
	assert(steps(g,6).x<-.4 and g.yaw==0. and absf(g.hero.rotation.y)<.001)
	key(KEY_Q,false)
	assert(g.stage==0)
	g.hero.position = home
	key(KEY_W,true)
	var pace: float = -steps(g,6).z
	key(KEY_W,false)
	key(KEY_S,true)
	var retreat := steps(g,6)
	assert(retreat.z>.2 and retreat.z<pace*.7 and absf(g.hero.rotation.y)<.001)
	key(KEY_S,false)
	key(KEY_NUMLOCK,true)
	key(KEY_NUMLOCK,false)
	assert(g.autorun and steps(g,6).z<-.4)
	key(KEY_W,true)
	key(KEY_W,false)
	assert(not g.autorun and steps(g,6).is_zero_approx())
	g.hero.position = home
	g.yaw = 0.
	g.hero.rotation.y = 0.
	g.facing = Vector3.FORWARD
	g.look_pitch = INF
	g.view()

func run():
	var g = preload("res://world.tscn").instantiate()
	g.file = "user://camera-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame
	free_look(g)
	classic(g)
	var home: Vector3 = g.hero.position
	var initial: Vector3 = g.camera.position
	for binding in [&"camera_left",&"camera_right",&"interact"]:
		for event in InputMap.action_get_events(binding):
			for other in [&"camera_left",&"camera_right",&"interact"]:
				if other!=binding:
					assert(not InputMap.action_has_event(other,event))
	key(KEY_D,true)
	for i in 15:
		g._physics_process(1./45.)
	assert(is_equal_approx(g.yaw,-PI/3.) and g.camera.position.x<initial.x)
	assert(g.stage==0 and g.hero.position==home)
	key(KEY_A,true)
	g._physics_process(.1)
	assert(is_equal_approx(g.yaw,-PI/3.))
	key(KEY_D,false)
	for i in 20:
		g._physics_process(1./60.)
	assert(is_zero_approx(g.yaw))
	key(KEY_L,true)
	key(KEY_L,false)
	g._physics_process(.2)
	assert(g.panel.get_meta("page")==6 and is_zero_approx(g.yaw))
	# C shows what is worn from any page and closes it again; Y runs and walks.
	var pace: bool = g.running
	for page in [6,2]:
		g.CharacterSheet.open(g,page)
		key(KEY_C,true)
		key(KEY_C,false)
		assert(g.panel.get_meta("page")==0)
	assert(g.panel.find_child("Worn",true,false).get_child_count()==1 and g.running==pace)
	key(KEY_C,true)
	key(KEY_C,false)
	assert(not g.panel)
	# The pages of World of Warcraft: each key opens its own and closes it.
	for pair in [[KEY_B,0],[KEY_N,3],[KEY_P,5],[KEY_L,6],[KEY_M,9]]:
		key(pair[0],true)
		key(pair[0],false)
		assert(g.panel.get_meta("page")==pair[1])
	key(KEY_M,true)
	key(KEY_M,false)
	assert(not g.panel)
	# Ctrl dodges, also with W held. L does no longer.
	key(KEY_W,true)
	key(KEY_CTRL,true)
	key(KEY_CTRL,false)
	assert(g.roll>0. and g.dash>0.)
	g.roll = 0.
	g.dash = 0.
	key(KEY_W,false)
	key(KEY_Y,true)
	key(KEY_Y,false)
	assert(g.running!=pace and not g.panel)
	g.running = pace
	key(KEY_W,true)
	for i in 12:
		g._physics_process(1./60.)
	assert(g.yaw>0 and g.hero.position.x<home.x and g.hero.position.z<home.z)
	key(KEY_A,false)
	key(KEY_W,false)
	var last: float = g.yaw
	g._physics_process(.1)
	assert(g.yaw==last)
	g.hero.position = home
	assert(g.buttons[KEY_E].text.begins_with("F"))
	key(KEY_F,true)
	key(KEY_F,false)
	assert(g.stage==1)
	g.yaw = 0.
	right_button(true)
	mouse(Vector2(270,0))
	key(KEY_W,true)
	g.evade()
	assert(g.roll>0 and g.facing.is_equal_approx(ahead(g)))
	key(KEY_W,false)
	right_button(false)
	DirAccess.remove_absolute(g.file)
	g.free()
	await create_timer(.8).timeout
	print("PASS camera_keys")
	quit()
