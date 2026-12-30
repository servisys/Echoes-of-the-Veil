extends SceneTree

# What a hero costs to draw: godot --headless --script res://tests/cost_people.gd -- <origin>
# Triangles, surfaces (one draw each) and picture memory, in the first clothes
# and in the gear of the first class.
const Heroes = preload("res://heroes.gd")
const Visage = preload("res://visage.gd")

func _initialize():
	run.call_deferred()

func run():
	var origin := int(OS.get_cmdline_user_args()[0])
	for whole in [false,true]:
		for sex in 2:
			var p := Heroes.Portrait.new()
			p.path.origin = origin
			p.path.choose(load("res://races.gd").classes(origin)[0])
			p.path.visage = Visage.plain()
			p.path.visage[Visage.SEX] = sex
			p.whole = whole
			var box := Control.new()
			root.add_child(box)
			var start := Time.get_ticks_msec()
			load("res://character_sheet.gd").portrait(p,box,Vector2(200,300))
			start = Time.get_ticks_msec()-start
			var look: Node3D = box.find_child("Preview",true,false).look
			var sum := [0,0,0]
			var seen := {}
			for mesh: MeshInstance3D in look.find_children("*","MeshInstance3D",true,false):
				if not mesh.mesh or not mesh.is_visible_in_tree():
					continue
				for s in mesh.mesh.get_surface_count():
					var a := mesh.mesh.surface_get_arrays(s)
					sum[0] += (a[Mesh.ARRAY_INDEX].size() if a[Mesh.ARRAY_INDEX] else a[Mesh.ARRAY_VERTEX].size())/3
					sum[1] += 1
					pictures(mesh.get_active_material(s),seen)
			for t: Texture2D in seen:
				sum[2] += t.get_image().get_data_size() if t.get_image() else 0
			print("COST %s %s: %d triangles, %d draws, %d pictures of %.1f MB, %d bones, dressed in %d ms"%["gear" if whole else "start","woman" if sex else "man",sum[0],sum[1],seen.size(),sum[2]/1048576.,look.skeleton.get_bone_count(),start])
			box.free()
	quit()

func pictures(m: Material,seen: Dictionary):
	if m is ShaderMaterial:
		for u in m.shader.get_shader_uniform_list():
			var v = m.get_shader_parameter(u.name)
			if v is Texture2D:
				seen[v] = true
	elif m is BaseMaterial3D:
		for i in BaseMaterial3D.TEXTURE_MAX:
			if m.get_texture(i):
				seen[m.get_texture(i)] = true
