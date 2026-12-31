extends Node

# What the travelling light of rays_light.gd may meet: every solid thing near
# the camera, its colour and its glow, the lamps and the sky. Only in the
# installed game on a computer whose graphics card follows rays, see native.gd.
const LIGHT = preload("res://rays_light.gd")
const NEAR := 46.
# What lets light through is not one of the bare colours.
const THIN := 1<<11
const MOST := 14000
const SOLID := RenderingDevice.ACCELERATION_STRUCTURE_PREFER_FAST_TRACE_BIT
var light
var rd: RenderingDevice
var root: Node
var paints := SubViewport.new()
var eye := Camera3D.new()
# Each mesh once: its shape for the rays and where its sides begin.
var shapes := {}
var sides := PackedFloat32Array()
var averages := {}
var clock := 0.
var here := Vector3.INF
var stale := false
var used := []
var room_for := 0
var count := 0
var burning := []
# The round that is going on.
var under_way := false
var left := []
var lamps := []
var row := PackedFloat32Array()
var starts := PackedInt32Array()
var instances: Array[RDAccelerationStructureInstance] = []
var heap := []
var from_ := 0
# Called with a material and gives [colour, glow] or nothing: the game knows
# its own materials better than a guess.
var known := Callable()
var moon: DirectionalLight3D
var sky := Callable()
var air: Environment

# In the game: the renderer must be the full one and the card must follow rays.
static func begin(g):
	if g.has_node("Rays"):
		return g.get_node("Rays")
	if RenderingServer.get_current_rendering_method()!="forward_plus" or not able():
		return null
	var one = new()
	one.name = "Rays"
	g.add_child(one)
	one.setup(g,g.land.atmosphere)
	# What was worked out beforehand would be counted twice.
	g.archive.traced = true
	g.land.scenery.lit.set_shader_parameter("bounced",0.)
	one.moon = g.land.moon
	one.known = one.told.bind(g)
	one.sky = func(l):
		if g.archive.room and g.archive.inside(g):
			# Under the vaults only what the lamps and the windows give.
			l.low = Vector3(.004,.004,.006)
			l.mid = l.low
			l.top = l.low
			return
		for row in [["low","air_low"],["mid","air_mid"],["top","air_top"]]:
			var v = g.land.heavens.sky.get_shader_parameter(row[1])
			if v is Vector3:
				var c := Color(v.x,v.y,v.z).srgb_to_linear()
				# The clouds that glow are more than the bare air between them.
				l.set(row[0],Vector3(c.r,c.g,c.b)*3.+Vector3(.010,.012,.018))
	var film := Compositor.new()
	film.compositor_effects = [one.light]
	g.camera.compositor = film
	return one

# Water, mist, sparks and shadows drawn on the ground do not stop the light.
var kinds := {}
func told(material: Material,tint: Color,_node: Node,g):
	if not material is ShaderMaterial:
		return null
	var shader: Shader = material.shader
	if shader==g.land.scenery.lit.shader:
		# The shader darkens these tints, see masonry.gdshader.
		var c := tint.srgb_to_linear()
		return [Color(c.r*.62,c.g*.62,c.b*.62),Color.BLACK]
	if shader==g.land.scenery.glow.shader:
		var c := tint.srgb_to_linear()
		return [Color.BLACK,Color(c.r,c.g,c.b)*7.]
	if not kinds.has(shader):
		var text := shader.code
		# Grass has too many blades to meet the rays, but it takes their light.
		kinds[shader] = 1 if shader==g.land.wind.shader else 0
		if text.contains("blend_add") or text.contains("blend_mul") or text.contains("unshaded") or (text.contains("ALPHA") and not text.contains("ALPHA_SCISSOR")):
			kinds[shader] = 2
	if kinds[shader]:
		return kinds[shader]==2
	var c = material.get_shader_parameter("tint")
	if not c is Color:
		c = Color("6a6458")
	c = c.srgb_to_linear()
	return [Color(c.r*.7,c.g*.7,c.b*.7),Color.BLACK]

static func able() -> bool:
	return LIGHT.able()

func setup(world: Node,environment: Environment):
	root = world
	air = environment
	rd = RenderingServer.get_rendering_device()
	light = LIGHT.new()
	light.tlas = rd.tlas_create(MOST,RenderingDevice.ACCELERATION_STRUCTURE_PREFER_FAST_BUILD_BIT)
	# The bare colours of things, without any light: a second look at the same
	# world. The light of the rays is laid over them.
	paints.debug_draw = Viewport.DEBUG_DRAW_UNSHADED
	paints.use_hdr_2d = true
	paints.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	paints.positional_shadow_atlas_size = 0
	paints.mesh_lod_threshold = get_viewport().mesh_lod_threshold if get_viewport() else 1.
	var bare := Environment.new()
	bare.background_mode = Environment.BG_COLOR
	bare.background_color = Color.BLACK
	bare.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	eye.environment = bare
	eye.compositor = Compositor.new()
	paints.add_child(eye)
	add_child(paints)
	eye.make_current()

func _exit_tree():
	if not light:
		return
	var film: Compositor = get_viewport().get_camera_3d().compositor if get_viewport().get_camera_3d() else null
	if film:
		film.compositor_effects = []
	for one in [light.tlas,light.things,light.sides]:
		if one.is_valid():
			rd.free_rid(one)
	light.tlas = RID()
	for one in shapes.values():
		if one:
			rd.free_rid(one[0])
			rd.free_rid(one[2])
	light = null

func _process(dt: float):
	var from := get_viewport().get_camera_3d()
	if not from or not light:
		return
	# Blades of grass are thinner than a pixel: four samples, then the smoothing.
	var view := get_viewport()
	view.msaa_3d = maxi(view.msaa_3d,Viewport.MSAA_4X)
	view.screen_space_aa = Viewport.SCREEN_SPACE_AA_SMAA
	eye.global_transform = from.global_transform
	eye.fov = from.fov
	eye.keep_aspect = from.keep_aspect
	eye.near = from.near
	eye.far = from.far
	eye.cull_mask = from.cull_mask&~THIN
	var wide := Vector2i(Vector2(get_viewport().get_visible_rect().size)*get_viewport().get_screen_transform().get_scale()*get_viewport().scaling_3d_scale)
	if paints.size!=wide:
		paints.size = wide
	light.paint = RenderingServer.texture_get_rd_texture(paints.get_texture().get_rid())
	clock -= dt
	if here.distance_to(from.global_position)>40.:
		# Another place: what was near is no use here.
		count = 0
		under_way = false
	if not under_way and (clock<=0. or here.distance_to(from.global_position)>6.):
		clock = 1.5
		here = from.global_position
		under_way = true
		gather()
	if under_way:
		go_on(900)
	kindled()

# Lamps flicker, the sky turns and the ambient light changes at every frame.
func kindled():
	var lit := []
	for lamp in burning:
		if is_instance_valid(lamp) and lamp.is_visible_in_tree() and lamp.light_energy>0.:
			var p: Vector3 = lamp.global_position
			var c: Color = lamp.light_color.srgb_to_linear()*lamp.light_energy
			lit.append([Vector4(p.x,p.y,p.z,1./lamp.omni_range),Vector4(c.r,c.g,c.b,lamp.omni_attenuation)])
	light.lamps = lit
	if sky.is_valid():
		sky.call(light)
	if air:
		light.fog = air.fog_density if air.fog_enabled else 0.
		var even := air.ambient_light_color.srgb_to_linear()*air.ambient_light_energy*.7
		light.even = Vector3(even.r,even.g,even.b)
	light.sun = Vector3.ZERO
	if moon and moon.is_visible_in_tree():
		light.sun_way = moon.global_basis.z.normalized()
		var c := moon.light_color.srgb_to_linear()*moon.light_energy
		light.sun = Vector3(c.r,c.g,c.b)

# The world is gone through a little at each frame, so that no frame waits.
func gather():
	left = [root]
	lamps = []
	row = PackedFloat32Array()
	starts = PackedInt32Array()
	instances = []
	heap = []
	from_ = 0

# Goes on for so many microseconds; without a limit when nothing is there yet.
func go_on(most: int):
	var until := Time.get_ticks_usec()+most
	while left or heap:
		if heap:
			while from_<heap.size():
				var one: Array = heap[from_]
				if one[1].origin.distance_to(here)<NEAR+one[3]:
					put(one)
				from_ += 1
				if from_%64==0 and count and Time.get_ticks_usec()>until:
					return
			heap = []
			from_ = 0
		else:
			var node = left.pop_back()
			if is_instance_valid(node):
				walk(node)
		if count and Time.get_ticks_usec()>until:
			return
	left = []
	done()

func done():
	under_way = false
	if instances.is_empty():
		return
	lamps.sort_custom(func(a,b): return a[1]<b[1])
	burning = lamps.slice(0,LIGHT.LAMPS).map(func(one): return one[0])
	var bytes := row.to_byte_array()
	for i in starts.size():
		bytes.encode_s32(i*32+28,starts[i])
	if stale or not light.sides.is_valid():
		stale = false
		if light.sides.is_valid():
			rd.free_rid(light.sides)
		light.sides = rd.storage_buffer_create(sides.size()*4,sides.to_byte_array())
	if bytes.size()>room_for:
		if light.things.is_valid():
			rd.free_rid(light.things)
		room_for = mini(MOST*32,bytes.size()*2)
		light.things = rd.storage_buffer_create(room_for)
	rd.buffer_update(light.things,0,bytes.size(),bytes)
	rd.tlas_build(light.tlas,instances)
	count = instances.size()

func put(one: Array):
	var i := instances.size()
	if i>=MOST:
		return
	var skin: Array = one[2]
	row.append_array([skin[0].r,skin[0].g,skin[0].b,0.,skin[1].r,skin[1].g,skin[1].b,0.])
	starts.append(one[0][1])
	if i>=used.size():
		var fresh := RDAccelerationStructureInstance.new()
		fresh.flags = RenderingDevice.ACCELERATION_STRUCTURE_INSTANCE_TRIANGLE_FACING_CULL_DISABLE_BIT
		fresh.id = i
		fresh.hit_sbt_range = light.range_
		used.append(fresh)
	used[i].blas = one[0][0]
	used[i].transform = one[1]
	instances.append(used[i])

func walk(node: Node):
	if node is Node3D:
		if not node.visible:
			return
		if node is OmniLight3D:
			var away: float = node.global_position.distance_to(here)-node.omni_range
			if away<NEAR and node.light_energy>0.:
				lamps.append([node,away])
		elif node is GeometryInstance3D and not node.layers:
			# Pieces of the first figures, kept but not shown.
			pass
		elif node is MultiMeshInstance3D:
			many(node)
		elif node is MeshInstance3D and node.mesh:
			if not node.skeleton.is_empty() and node.get_node_or_null(node.skeleton) is Skeleton3D and node.skin:
				pass
			elif close(node.global_transform*node.get_aabb()):
				var skin = looks(node.material_override if node.material_override else node.get_active_material(0),Color.WHITE,node)
				if skin is bool:
					if skin:
						thin(node)
				else:
					var shape = shape_of(node.mesh)
					if shape:
						put([shape,node.global_transform,skin])
	for child in node.get_children():
		if not child is SubViewport and not child is CanvasItem and not child is CanvasLayer:
			left.append(child)

func thin(node: GeometryInstance3D):
	if node.layers==1:
		node.layers = THIN

func close(box: AABB) -> bool:
	return box.grow(NEAR).has_point(here)

func many(node: MultiMeshInstance3D):
	var set_ := node.multimesh
	if not set_ or not set_.mesh or not close(node.global_transform*node.get_aabb()):
		return
	var material: Material = node.material_override if node.material_override else set_.mesh.surface_get_material(0)
	var first = looks(material,Color.WHITE,node)
	if first is bool:
		if first:
			thin(node)
		return
	var shape = shape_of(set_.mesh)
	if not shape:
		return
	var much := set_.visible_instance_count if set_.visible_instance_count>=0 else set_.instance_count
	# The instances of one node are read once, they do not move.
	var key := [set_,much]
	if not node.has_meta("rays") or node.get_meta("rays")[0]!=key:
		var all := []
		for i in much:
			var at: Transform3D = node.global_transform*set_.get_instance_transform(i)
			all.append([shape,at,looks(material,set_.get_instance_color(i) if set_.use_colors else Color.WHITE,node),at.basis.get_scale().length()])
		node.set_meta("rays",[key,all])
	heap = node.get_meta("rays")[1]
	from_ = 0

# Vertices for the rays and one direction for each side.
func shape_of(mesh: Mesh):
	if shapes.has(mesh):
		return shapes[mesh]
	shapes[mesh] = null
	var faces := mesh.get_faces()
	if faces.is_empty():
		return null
	var bytes := faces.to_byte_array()
	if bytes.size()!=faces.size()*12:
		push_error("rays: vertices are not three floats")
		return null
	var points := rd.vertex_buffer_create(bytes.size(),bytes,RenderingDevice.BUFFER_CREATION_DEVICE_ADDRESS_BIT|RenderingDevice.BUFFER_CREATION_ACCELERATION_STRUCTURE_BUILD_INPUT_READ_ONLY_BIT)
	var geometry := RDAccelerationStructureGeometry.new()
	geometry.vertex_buffer = points
	geometry.vertex_count = faces.size()
	geometry.vertex_format = RenderingDevice.DATA_FORMAT_R32G32B32_SFLOAT
	geometry.vertex_stride = 12
	geometry.flags = RenderingDevice.ACCELERATION_STRUCTURE_GEOMETRY_OPAQUE_BIT
	var blas := rd.blas_create([geometry],SOLID)
	rd.blas_build(blas)
	var start := sides.size()/4
	for i in range(0,faces.size(),3):
		var n := (faces[i+2]-faces[i]).cross(faces[i+1]-faces[i]).normalized()
		sides.append_array([n.x,n.y,n.z,0.])
	stale = true
	shapes[mesh] = [blas,start,points]
	return shapes[mesh]

# The colour and the glow of a thing, both as light sees them; true for what
# lets light through, false for what the rays pass by.
func looks(material: Material,tint: Color,node: Node):
	if known.is_valid():
		var told = known.call(material,tint,node)
		if told!=null:
			return told
	if material is StandardMaterial3D:
		if material.transparency==BaseMaterial3D.TRANSPARENCY_ALPHA or material.blend_mode!=BaseMaterial3D.BLEND_MODE_MIX:
			return true
		var c: Color = material.albedo_color.srgb_to_linear()*average(material.albedo_texture)
		if material.vertex_color_use_as_albedo:
			c *= tint
		var g := Color.BLACK
		if material.shading_mode==BaseMaterial3D.SHADING_MODE_UNSHADED:
			g = c
		elif material.emission_enabled:
			g = material.emission.srgb_to_linear()*material.emission_energy_multiplier*(average(material.emission_texture) if material.emission_texture else Color.WHITE)
		return [c,g]
	return [Color(.18,.17,.16),Color.BLACK]

func average(texture: Texture2D) -> Color:
	if not texture:
		return Color.WHITE
	if not averages.has(texture):
		averages[texture] = Color(.25,.24,.23)
		var image := texture.get_image()
		if image and not image.is_empty():
			image = image.duplicate()
			if image.is_compressed():
				image.decompress()
			image.clear_mipmaps()
			image.resize(1,1,Image.INTERPOLATE_TRILINEAR)
			averages[texture] = image.get_pixel(0,0).srgb_to_linear()
	return averages[texture]
