extends RefCounted

# Static geometry is generated once. Only nearby sectors own render instances.
const CRYSTAL = preload("res://crystal.gdshader")
const WIDTH := 16
const FAR := 56.0
const PRELOAD := FAR+9
const EVICT := PRELOAD+8
var groups := {}
var meadows := {}
var near_grass: ArrayMesh
var far_grass: ArrayMesh
var active := {}
var lit := ShaderMaterial.new()
var glow := ShaderMaterial.new()
var last_z := INF
var last_x := INF
var total := 0
# Small things on the ground: no shadow, and nothing to draw from afar.
var small := {}
const CLOSE := 32.

func _init():
	lit.shader = preload("res://masonry.gdshader")
	dress(lit)
	glow.shader = preload("res://leaded_glass.gdshader")

static func dress(material: ShaderMaterial):
	material.set_shader_parameter("surface_color",preload("res://assets/materials/surfaces_color.webp"))
	material.set_shader_parameter("surface_relief",preload("res://assets/materials/surfaces_relief.webp"))

func finish(tint: Color) -> float:
	match tint.to_html(false):
		"c9bda0","b3a585":
			return 1.2
		"27232b","252537","2b2a30":
			return 1.4
		"d8c39a":
			return 1.6
		"6b6878","5a5868","74707e","625c68","5a3f3c","6e4c44","8a6a5c","a08f84","77594f","4a4650","393540","45434f","5a5664","4c4955","6f665c","62594f","4c4540","1b1a22","24222c","201c20","17151a","3a3036","b8ab94","a3957f","8a8073","776e64","6b6672","625d6a":
			return .06
		"2f2a2c":
			return .04
		"9e8170","8d8279","947464","a98d70":
			return .12
		"393748","3f394a","34313d","282939":
			return 1.0
		"676379","354458","4c6071","394859","515164","646072","363847","514655","544850","454256","494453","49576c":
			return .6
		"372b32","392b30","342730","342834","423133","633e32","64504a","422f30","6d554b","493137","664638","795641","554439","455853","743d35","51465a":
			return .3
	return 0.0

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
		batches[key].append([node.transform,material.albedo_color,finish(material.albedo_color)])
		node.free()
		total += 1

# One more piece for a sector, with a mesh of its own: see remains.gd.
func add(mesh: Mesh,at: Transform3D,tint: Color,emissive:=false,little:=false):
	if little:
		small[mesh] = true
	var sector := floori(at.origin.z/WIDTH)
	if not groups.has(sector):
		groups[sector] = {}
	var key := [mesh,emissive,not emissive and not little]
	if not groups[sector].has(key):
		groups[sector][key] = []
	groups[sector][key].append([at,tint,finish(tint)])
	total += 1

# Knobs, crystals and rings that glow stop being flat patches of colour.
func kindle(land):
	for tint in ["ffcb78","79fff1","ff554d"]:
		var old = land.materials.get(tint)
		if old is ShaderMaterial:
			continue
		var m := ShaderMaterial.new()
		m.shader = CRYSTAL
		m.set_shader_parameter("tint",Color(tint))
		land.materials[tint] = m
		if not old:
			continue
		for node: GeometryInstance3D in land.find_children("*","GeometryInstance3D",true,false):
			if node.material_override==old:
				node.material_override = m

# Merge the plain pieces of a room and give them stone, wood and slate, as in
# the valley. The room is cut in quarters: a phone lights each batch with four
# lamps at most.
func settle(root: Node3D,quarters:=true):
	var batches := {}
	for node in root.get_children():
		if not node is MeshInstance3D or node.get_child_count() or node.has_meta("apart"):
			continue
		var paint = node.material_override
		var emissive: bool = paint is ShaderMaterial and paint.shader==CRYSTAL
		if not emissive and (not paint is StandardMaterial3D or paint.albedo_texture):
			continue
		var tint: Color = paint.get_shader_parameter("tint") if emissive else paint.albedo_color
		var shadow: bool = not emissive and node.scale.y>.08
		var place: int = int(node.position.x>0)+2*int(node.position.z>0) if quarters else 0
		var key := [node.mesh,emissive,shadow,place]
		if not batches.has(key):
			batches[key] = []
		batches[key].append([node.transform,tint,finish(tint)])
		node.free()
	for key in batches:
		draw_batch(root,key,batches[key])

func load_sector(land,index):
	var root := Node3D.new()
	root.name = "Sector_%d"%index
	land.add_child(root)
	active[index] = root
	for key in groups[index]:
		draw_batch(root,key,groups[index][key])

func draw_batch(root: Node3D,key: Array,pieces: Array):
	var draw := MultiMeshInstance3D.new()
	var instances := MultiMesh.new()
	instances.transform_format = MultiMesh.TRANSFORM_3D
	instances.use_colors = true
	instances.use_custom_data = not key[1]
	instances.mesh = key[0]
	instances.instance_count = pieces.size()
	for i in pieces.size():
		instances.set_instance_transform(i,pieces[i][0])
		instances.set_instance_color(i,pieces[i][1])
		if not key[1]:
			instances.set_instance_custom_data(i,Color(pieces[i][2],0,0))
	draw.multimesh = instances
	draw.material_override = glow if key[1] else lit
	if small.has(key[0]):
		draw.visibility_range_end = CLOSE
	if not key[2]:
		draw.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(draw)

func follow(land,z: float,x:=0.):
	if absf(last_z-z)<1 and absf(last_x-x)<1:
		return
	last_z = z
	last_x = x
	# Seen from the open lands the road is far away, sideways.
	var aside := maxf(0.,absf(x)-15.)
	var reach := lerpf(PRELOAD,96.,clampf(aside/25.,0.,1.))
	# Wind bends each tuft into the ground beyond 21 m. Allow half
	# a 12 m strip and the 1 m update interval before skipping its draw.
	for batch in meadows:
		var gap := absf(z-meadows[batch])+aside
		batch.visible = gap<28
		if not batch.visible:
			continue
		# Two thresholds prevent flicker when orbiting on a strip boundary.
		var multi: MultiMesh = batch.multimesh
		if gap>15 and multi.mesh==near_grass:
			multi.mesh = far_grass
		elif gap<13 and multi.mesh==far_grass:
			multi.mesh = near_grass
	for index in groups:
		var distance := absf(z-(index+0.5)*WIDTH)-WIDTH/2.0
		if distance<=reach and not active.has(index):
			load_sector(land,index)
		elif distance>reach+EVICT-PRELOAD and active.has(index):
			active[index].free()
			active.erase(index)
		if active.has(index):
			active[index].visible = aside==0. or Vector2(maxf(0.,distance),aside).length()<reach
