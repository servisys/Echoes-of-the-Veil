extends SceneTree

# Models that are not in the game yet, standing in the borgo di Mira by the
# light of the game, all brought to one height.
# godot --script res://tests/capture_models.gd -- FOLDER_IN /tmp/out [name,turn,height,camera ...]
var g

func _initialize():
	run.call_deferred()

func run():
	var args := OS.get_cmdline_user_args()
	g = preload("res://world.tscn").instantiate()
	g.file = "user://capture-%s.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	await process_frame
	g.set_physics_process(false)
	g.land.road.rehearse(g,"mare")
	g.hud.hide()
	RenderingServer.render_loop_enabled = false
	var here := Vector3(0,0,24)
	if OS.has_environment("SPOT"):
		var at := OS.get_environment("SPOT").split_floats(",")
		here = Vector3(at[0],0,at[1])
	g.hero.position = here
	g.view()
	var lamp := OmniLight3D.new()
	lamp.omni_range = 14.
	lamp.light_energy = 2.6
	g.add_child(lamp)
	g.hero.hide()
	for shot in args.slice(2):
		var spec := shot.split(",")
		var doc := GLTFDocument.new()
		var state := GLTFState.new()
		if doc.append_from_file(args[0]+"/"+spec[0]+".glb",state)!=OK:
			print("no ",shot)
			continue
		var model: Node3D = doc.generate_scene(state)
		var holder := Node3D.new()
		g.add_child(holder)
		holder.add_child(model)
		var box := AABB()
		for m: MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
			var b: AABB = m.global_transform*m.get_aabb()
			for i in m.mesh.get_surface_count():
				# Scans keep their colours in the points.
				var mat := m.mesh.surface_get_material(i) as BaseMaterial3D
				if mat and not mat.albedo_texture and m.mesh.surface_get_format(i) & Mesh.ARRAY_FORMAT_COLOR:
					mat.vertex_color_use_as_albedo = true
			box = box.merge(b) if box.size!=Vector3.ZERO else b
		var tall := float(spec[2])
		var k := tall/box.size.y
		model.position = -(box.get_center()-Vector3(0,box.size.y*.5,0))
		holder.scale = Vector3.ONE*k
		holder.position = here
		holder.rotation.y = deg_to_rad(float(spec[1]))
		print(shot," box ",box.size)
		var way: Vector3 = [Vector3(3.5,.35,-1.3),Vector3(2.4,.4,-3.4)][int(spec[3])]
		g.camera.position = here+way+Vector3.UP*1.2
		g.camera.look_at(here+Vector3.UP*minf(1.2,tall*.5))
		lamp.position = g.camera.position+Vector3(0,2,0)
		RenderingServer.render_loop_enabled = true
		for i in 3:
			await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s-%s-%s.png"%[args[1],spec[0],spec[3]])
		RenderingServer.render_loop_enabled = false
		holder.free()
	quit()
