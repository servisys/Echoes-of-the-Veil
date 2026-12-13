extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var game = preload("res://world.tscn").instantiate()
	game.file = "user://art-%s.cfg"%Time.get_ticks_usec()
	root.add_child(game)
	game.set_physics_process(false)
	var map = game.hud.get_child(0)
	assert(map.mouse_filter==Control.MOUSE_FILTER_IGNORE)
	map.center = game.hero.position
	var marker = map.project(game.next_point())
	assert(marker.x>0 and marker.y<0)
	map.angle = PI/2
	assert(map.project(game.next_point()).is_equal_approx(marker.rotated(PI/2)))
	assert(game.hero.has_node("Cloak/Sun"))
	assert(game.hero.has_node("Arm-1") and game.hero.has_node("Arm1"))
	assert(game.land.atmosphere.sky.sky_material is ShaderMaterial)
	assert(not game.land.lights.visible)
	game.spirit = true
	game.refresh()
	assert(game.land.lights.visible)
	var camera = game.camera
	for distance in [4,5,12,16]:
		game.zoom = distance
		for i in 12:
			game.yaw = i*TAU/12
			game.view()
			assert(camera.is_position_in_frustum(game.hero.position+Vector3.UP))
	game.free()
	print("PASS art")
	quit()
