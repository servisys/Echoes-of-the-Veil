extends SubViewport

# The second eye: where there is water in sight it draws the world once more,
# smaller, as seen from under the surface, and the water shows it. For
# computers only, see quality.gd; elsewhere the water repeats the sky.
# Only one water at a time, the nearest in sight, and nothing when there is none.
const FAR := 46.
# Things with this mark are not drawn there: the boxes under the road, which
# would stand between the eye and the world, the grass and the water itself.
const UNSEEN := 1<<10
var eye := Camera3D.new()
var air := Environment.new()
var land
# Each water: its node, its paint, and where it is really open (or nothing).
var waters := []
var share := 0.
var here := -1
var clock := 0.

func setup(valley):
	land = valley
	name = "Mirror"
	size = Vector2i(16,16)
	render_target_update_mode = SubViewport.UPDATE_DISABLED
	positional_shadow_atlas_size = 0
	msaa_3d = Viewport.MSAA_DISABLED
	mesh_lod_threshold = 4.
	eye.cull_mask = 1
	eye.environment = air
	air.background_mode = Environment.BG_SKY
	air.sky = land.atmosphere.sky
	air.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	# The same last pass as the great picture (mood.gd), so that no material
	# needs a version of its own; the colours are left as they are.
	air.adjustment_enabled = true
	air.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	add_child(eye)
	land.add_child(self)
	eye.make_current()
	for one in waters:
		ready_(one.paint)

# open(x,z): is there water at this point, not ground?
func add(node: GeometryInstance3D,paint: ShaderMaterial,open:=Callable()):
	node.layers = 1<<11
	waters.append({"node":node,"paint":paint,"open":open})
	# Some lands are made before there is a sky.
	if land:
		ready_(paint)

func ready_(paint: ShaderMaterial):
	if paint not in land.heavens.waters:
		land.heavens.water(paint)
		paint.set_shader_parameter("twin",get_texture())
	paint.set_shader_parameter("twinned",0.)

# How large the second picture is, from quality.gd. Nothing: only the sky.
func lean(part: float):
	share = part
	if share<=0.:
		rest(-1)

func rest(next: int):
	if next==here:
		return
	here = next
	render_target_update_mode = SubViewport.UPDATE_ALWAYS if here>=0 else SubViewport.UPDATE_DISABLED
	for one in waters:
		one.paint.set_shader_parameter("twinned",0.)
	if here>=0:
		waters[here].paint.set_shader_parameter("twinned",.94)
		for blades in land.meadow:
			blades.layers = UNSEEN

# The nearest water in the picture: a few looks through the screen down to it.
func sought(from: Camera3D) -> int:
	var best := FAR
	var found := -1
	var wide := from.get_viewport().get_visible_rect().size
	for i in waters.size():
		var one: Dictionary = waters[i]
		if not is_instance_valid(one.node) or not one.node.is_visible_in_tree():
			continue
		var level: float = one.node.global_position.y+one.node.get_aabb().end.y
		if from.global_position.y<level+.15:
			continue
		var box: AABB = one.node.global_transform*one.node.get_aabb()
		for row in [.12,.3,.45,.6,.75,.92]:
			for column in [.06,.28,.5,.72,.94]:
				var at := Vector2(column,row)*wide
				var way := from.project_ray_normal(at)
				if way.y>-.02:
					continue
				var p := from.project_ray_origin(at)
				p += way*(level-p.y)/way.y
				var away := p.distance_to(from.global_position)
				if away<best and p.x>box.position.x and p.x<box.end.x and p.z>box.position.z and p.z<box.end.z and (one.open.is_null() or one.open.call(p.x,p.z)):
					best = away
					found = i
	return found

func _process(dt: float):
	if share<=0. or not is_inside_tree():
		return
	var from := get_tree().root.get_camera_3d()
	if not from:
		return
	clock -= dt
	if clock<=0.:
		clock = .2
		rest(sought(from))
	if here<0 or not is_instance_valid(waters[here].node):
		return
	var seen := Vector2(get_tree().root.size)*get_tree().root.scaling_3d_scale*share
	var fit := Vector2i(maxi(64,int(seen.x)),maxi(64,int(seen.y)))
	if size!=fit:
		size = fit
	var level: float = waters[here].node.global_position.y+waters[here].node.get_aabb().end.y
	var b := from.global_basis
	var over := func(v: Vector3): return Vector3(v.x,-v.y,v.z)
	# A mirror turns left into right: the shader turns it back.
	eye.global_basis = Basis(-over.call(b.x),over.call(b.y),over.call(b.z))
	var p := from.global_position
	eye.global_position = Vector3(p.x,2.*level-p.y,p.z)
	eye.fov = from.fov
	eye.keep_aspect = from.keep_aspect
	eye.near = from.near
	eye.far = minf(from.far,130.)
	var true_air: Environment = land.atmosphere
	for key in ["ambient_light_color","ambient_light_energy","fog_enabled","fog_light_color","fog_density","fog_sky_affect","fog_light_energy"]:
		air.set(key,true_air.get(key))
