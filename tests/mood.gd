extends SceneTree

# The look of the picture: colours, remains, baked pools of light, air.
func _initialize():
	run.call_deferred()

func run():
	var g = preload("res://world.tscn").instantiate()
	g.file = "user://mood-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame
	var land = g.land
	var sky: Environment = land.atmosphere
	assert(sky.tonemap_mode==Environment.TONE_MAPPER_FILMIC and sky.glow_enabled)
	# Under the interface, and never in the way of a finger.
	assert(land.mood.layer<0 and land.mood.film.mouse_filter==Control.MOUSE_FILTER_IGNORE)
	# Remains are drawn with the scenery and lie clear of the bridge.
	var kinds := {}
	var Remains = preload("res://remains.gd")
	for sector in land.scenery.groups.values():
		for key in sector:
			var id = Remains.made.find_key(key[0])
			if id:
				kinds[id] = true
				for piece in sector[key]:
					var at: Vector3 = piece[0].origin
					assert(not (at.z>24.5 and at.z<38.5) or id=="chain")
	assert(kinds.size()==Remains.made.size() and kinds.size()>=12)
	for mesh: ArrayMesh in Remains.made.values():
		assert(mesh.surface_get_array_len(0)<3000)
	# The chart is bright under a lamp, dark at the foot of a wall.
	var chart: Image = land.soil.get_shader_parameter("pools").get_image()
	var place: Vector4 = land.soil.get_shader_parameter("pools_at")
	var read := func(at: Vector3) -> Color:
		return chart.get_pixel(int((at.x-place.x)/place.z*chart.get_width()),int((at.z-place.y)/place.w*chart.get_height()))
	assert(read.call(Vector3(3,0,10)).r>.25)
	assert(read.call(Vector3(-14,0,-5)).r<.05)
	assert(read.call(Vector3(4.6,0,4)).g>.4)
	# The light of a spell comes and goes by itself, and only where it can.
	var air = land.air
	air.thin(1.)
	air.burst(Vector3.UP,Color.RED,4.,6.,.3)
	assert(air.flash.visible)
	# A weaker one does not put out a strong one.
	air.burst(Vector3.UP,Color.BLUE,1.,6.,.3)
	assert(air.flash.light_color==Color.RED)
	for i in 60:
		air._process(1./30.)
	assert(not air.flash.visible)
	air.thin(.2)
	air.burst(Vector3.UP,Color.RED,4.,6.,.3)
	assert(not air.flash.visible)
	# Every land under the sky has a colour of its own, the closed places none.
	var mood = land.mood
	for z in [0.,-223.,-500.,-820.,-1250.,-1700.,-2000.,-2700.,-3300.,-3900.,-5700.,-6300.]:
		assert(not mood.roofed(Vector3(0,3,z)))
	for at in [Vector3(0,3,-1000),Vector3(0,3,-2300),Vector3(-1600,3,0),Vector3(1600,3,-12)]:
		assert(mood.roofed(at))
	# The island and the sea have a day and a night of their own; whoever goes
	# away finds the sky and the light of the story again.
	var Approdo = preload("res://approdo.gd")
	var shore := ShaderMaterial.new()
	shore.shader = preload("res://keep.gdshader")
	shore.set_shader_parameter("foot",Vector2(9.,-1.))
	land.heavens.look()
	var story: Dictionary = land.heavens.row.duplicate()
	var moon: float = land.moon.light_energy
	Approdo.open_up(land,Vector2(2.,1.),shore)
	land.heavens.look()
	assert(land.heavens.row.low!=story.low)
	Approdo.open_up(land,Vector2(1.,0.),shore)
	land.heavens.look()
	assert(land.moon.light_energy<moon and land.heavens.row.low==land.heavens.BEYOND.low)
	Approdo.open_up(land,Vector2.ZERO,shore)
	land.heavens.look()
	assert(land.heavens.row==story and is_equal_approx(land.moon.light_energy,land.road.tower.LIGHTS[0]))
	g.free()
	await create_timer(.2).timeout
	print("PASS mood")
	quit()
