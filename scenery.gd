extends RefCounted

# Static geometry is generated once. Only nearby sectors own render instances.
const WIDTH := 16
const FAR := 56.0
const PRELOAD := FAR+9
const EVICT := PRELOAD+8
var groups := {}
var active := {}
var lit := StandardMaterial3D.new()
var glow := StandardMaterial3D.new()
var last_z := INF
var total := 0

func _init():
	for material in [lit,glow]:
		material.vertex_color_use_as_albedo = true
		material.vertex_color_is_srgb = true
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

func collect(land):
	for node in land.get_children():
		if not node is MeshInstance3D:
			continue
		# Large ground planes, water and distant peaks span sector boundaries.
		if node.scale.x>=15 or node.material_override is ShaderMaterial:
			node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			continue
		var material: StandardMaterial3D = node.material_override
		var emissive := material.shading_mode==BaseMaterial3D.SHADING_MODE_UNSHADED
		var shadow: bool = not emissive and node.scale.y>0.08
		var sector := floori(node.position.z/WIDTH)
		if not groups.has(sector):
			groups[sector] = {}
		var batches: Dictionary = groups[sector]
		var key := [node.mesh,emissive,shadow]
		if not batches.has(key):
			batches[key] = []
		batches[key].append([node.transform,material.albedo_color])
		node.free()
		total += 1

func load_sector(land,index):
	var root := Node3D.new()
	root.name = "Sector_%d"%index
	land.add_child(root)
	active[index] = root
	for key in groups[index]:
		var pieces: Array = groups[index][key]
		var draw := MultiMeshInstance3D.new()
		var instances := MultiMesh.new()
		instances.transform_format = MultiMesh.TRANSFORM_3D
		instances.use_colors = true
		instances.mesh = key[0]
		instances.instance_count = pieces.size()
		for i in pieces.size():
			instances.set_instance_transform(i,pieces[i][0])
			instances.set_instance_color(i,pieces[i][1])
		draw.multimesh = instances
		draw.material_override = glow if key[1] else lit
		if not key[2]:
			draw.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(draw)

func follow(land,z: float):
	if absf(last_z-z)<1:
		return
	last_z = z
	for index in groups:
		var distance := absf(z-(index+0.5)*WIDTH)-WIDTH/2.0
		if distance<=PRELOAD and not active.has(index):
			load_sector(land,index)
		elif distance>EVICT and active.has(index):
			active[index].free()
			active.erase(index)
