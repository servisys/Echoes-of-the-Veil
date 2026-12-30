extends Node

# Writes down the pieces and the lamps of the archive for art/bounce.py.
# godot --rendering-driver opengl3 res://art/bounce.tscn -- OUT.json

func _ready():
	var g = load("res://world.tscn").instantiate()
	add_child(g)
	await get_tree().process_frame
	g.land.road.rehearse(g,"archivio")
	g.close()
	g.refresh()
	var room: Node3D = g.archive.room
	var pieces := []
	var lamps := []
	for node in room.get_children():
		if node is OmniLight3D:
			if node!=g.archive.glow:
				lamps.append(numbers(node.position)+[node.light_color.r,node.light_color.g,node.light_color.b,node.light_energy,node.omni_range,node.omni_attenuation])
		elif node is MultiMeshInstance3D and node.multimesh.use_colors:
			var glass: bool = node.material_override==g.land.scenery.glow
			if not glass and node.material_override!=g.land.scenery.lit:
				continue
			for i in node.multimesh.instance_count:
				var at: Transform3D = node.transform*node.multimesh.get_instance_transform(i)
				var box: AABB = node.multimesh.mesh.get_aabb()
				var tint: Color = node.multimesh.get_instance_color(i)
				pieces.append(numbers(at*box.get_center())+numbers(at.basis.x*box.size.x)+numbers(at.basis.y*box.size.y)+numbers(at.basis.z*box.size.z)+[tint.r,tint.g,tint.b,1 if glass else 0])
	for rack in g.archive.racks:
		# The books, one dark brown row behind the other.
		var at: Transform3D = rack[0]
		pieces.append(numbers(at*Vector3(0,2.8,.02))+numbers(at.basis.x*rack[1])+numbers(at.basis.y*5.2)+numbers(at.basis.z*.6)+[.30,.19,.15,0])
	FileAccess.open(OS.get_cmdline_user_args()[0],FileAccess.WRITE).store_string(JSON.stringify({"pieces":pieces,"lamps":lamps}))
	print(pieces.size()," pieces, ",lamps.size()," lamps")
	get_tree().quit()

func numbers(v: Vector3) -> Array:
	return [v.x,v.y,v.z]
