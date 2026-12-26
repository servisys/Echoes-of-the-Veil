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
	# The arrow agrees with what the map shows ahead of the hero, not with the view.
	for view in [0.,.9,-2.5]:
		map.angle = view
		for turn in [0.,PI/2,-2.,3.]:
			game.hero.rotation.y = turn
			var ahead: Vector2 = map.project(map.center-game.hero.basis.z)
			assert(Vector2.UP.rotated(map.bearing()).dot(ahead.normalized())>.999)
	game.hero.rotation.y = 0.
	assert(game.hero.has_node("Cloak/Sun"))
	assert(game.hero.has_node("Arm-1") and game.hero.has_node("Arm1"))
	assert(game.land.atmosphere.sky.sky_material is ShaderMaterial)
	assert(not game.land.lights.visible)
	var lanterns := 0
	for child in game.land.get_children():
		if child is OmniLight3D and child.is_visible_in_tree() and child.distance_fade_enabled:
			lanterns += 1
	assert(lanterns==game.land.lamps.size() and lanterns>0)
	assert(game.land.atmosphere.fog_light_color.is_equal_approx(game.land.MIST))
	assert(game.hero.get_node("Armour").material_override.shader==preload("res://tempered.gdshader"))
	assert(game.land.scenery.glow.shader==preload("res://leaded_glass.gdshader"))
	assert(game.land.scenery.lit.get_shader_parameter("grain") is ImageTexture)
	var water = game.land.get_node("CrossingWater").material_override
	assert(water.shader==preload("res://river.gdshader"))
	assert(water.get_shader_parameter("grain")==game.land.scenery.lit.get_shader_parameter("grain"))
	for stall in game.satchel.stalls:
		assert(stall.mesh.get_surface_count()==1)
		assert(stall.material_override.shader==preload("res://stall.gdshader"))
		assert(stall.material_override.get_shader_parameter("grain")==game.land.scenery.lit.get_shader_parameter("grain"))
	assert(game.vitals.last_health==100 and game.vitals.mouse_filter==Control.MOUSE_FILTER_IGNORE)
	game.health = 23
	game.echo = 4
	game.view()
	assert(game.vitals.last_health==23 and game.cooldowns[KEY_K].fraction==0)
	game.echo = 2
	game.view()
	assert(is_equal_approx(game.cooldowns[KEY_K].fraction,.5))
	game.echo = 0
	game.view()
	assert(game.cooldowns[KEY_K].fraction==1 and game.cooldowns[KEY_K].peak==0)
	assert(game.cooldowns[KEY_K].mouse_filter==Control.MOUSE_FILTER_IGNORE)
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
	game.spirit = false
	game.refresh()
	assert(game.land.atmosphere.fog_light_color.is_equal_approx(game.land.MIST))
	assert(is_equal_approx(game.land.atmosphere.fog_density,game.land.HAZE))
	game.free()
	print("PASS art")
	quit()
