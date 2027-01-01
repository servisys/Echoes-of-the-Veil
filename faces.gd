extends SubViewport

# The round portraits of the fight screen: one small picture of a head, taken
# once from the body that stands in the world and kept. A single camera serves
# everybody, one at a time, and sees only the layer on which that body is put
# for the length of one frame: nothing else of the world is drawn again.
const SIDE := 128
const LAYER := 1<<19
const Rounds = preload("res://rounds.gd")
static var mask: Image
var eye := Camera3D.new()
var made := {}
var queue := []
var busy := false

func _init():
	size = Vector2i(SIDE,SIDE)
	render_target_update_mode = SubViewport.UPDATE_DISABLED
	gui_disable_input = true
	msaa_3d = Viewport.MSAA_2X
	var air := Environment.new()
	air.background_mode = Environment.BG_COLOR
	air.background_color = Color("6b5138")
	air.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	air.ambient_light_color = Color("f2dcc0")
	air.ambient_light_energy = 1.6
	eye.environment = air
	eye.cull_mask = LAYER
	eye.near = .05
	eye.far = 12.
	eye.fov = 20.
	add_child(eye)

# The picture of this body, or nothing while it is being taken.
func of(id: String,body: Node3D) -> Texture2D:
	if made.has(id):
		return made[id]
	if DisplayServer.get_name()!="headless" and not queue.any(func(q): return q[0]==id):
		queue.append([id,body])
		take.call_deferred()
	return null

func forget(id: String): made.erase(id)

# A piece without layers is hidden on purpose (hero.gd keeps the old clothes so).
static func shapes(n: Node,out: Array) -> Array:
	if n is GeometryInstance3D and n.layers and n.name!=&"Contact" and not n is Label3D and not n is GPUParticles3D and n.is_visible_in_tree():
		out.append(n)
	for child in n.get_children():
		shapes(child,out)
	return out

# Where the head is, and how large: from the bones, or from the whole shape.
static func head(body: Node3D,list: Array) -> Array:
	for s in body.find_children("*","Skeleton3D",true,false):
		if not s.is_visible_in_tree():
			continue
		for i in s.get_bone_count():
			if s.get_bone_name(i).to_lower().trim_prefix("mixamorig:") in ["head","mixamorig_head"]:
				return [s.global_transform*s.get_bone_global_pose(i).origin+Vector3.UP*.1*body.scale.y,.44*body.scale.y]
	var top := -INF
	var low := INF
	for m in list:
		var box: AABB = m.global_transform*m.get_aabb()
		top = maxf(top,box.end.y)
		low = minf(low,box.position.y)
	if top==-INF:
		return [body.global_position+Vector3.UP*1.7*body.scale.y,.5]
	var tall := clampf(top-low,.4,4.)
	return [Vector3(body.global_position.x,top-tall*(.16 if tall>1.3 else .45),body.global_position.z),tall*(.34 if tall>1.3 else 1.)]

func take():
	if busy or queue.is_empty() or not is_inside_tree():
		return
	busy = true
	world_3d = get_tree().root.world_3d
	eye.current = true
	# Aim and picture in the same frame: a body that walks would leave the frame.
	await RenderingServer.frame_pre_draw
	var q: Array = queue[0]
	if is_instance_valid(q[1]) and q[1].is_visible_in_tree():
		var list := shapes(q[1],[])
		var where := head(q[1],list)
		var old := []
		for m in list:
			old.append(m.layers)
			m.layers |= LAYER
		var front: Vector3 = -q[1].global_basis.z.normalized()
		var from: Vector3 = where[0]+(front+q[1].global_basis.x.normalized()*.35).normalized()*(where[1]*.5/tan(deg_to_rad(eye.fov*.5)))
		eye.global_position = from+Vector3.UP*.04
		eye.look_at(where[0])
		# This frame is already being prepared: the camera is told at once.
		RenderingServer.camera_set_transform(eye.get_camera_rid(),eye.global_transform)
		render_target_update_mode = SubViewport.UPDATE_ONCE
		await RenderingServer.frame_post_draw
		for i in list.size():
			if is_instance_valid(list[i]):
				list[i].layers = old[i]
		made[q[0]] = ImageTexture.create_from_image(rounded(get_texture().get_image()))
	queue.pop_front()
	busy = false
	if queue:
		take.call_deferred()

# Cut to a disc once, so that it is drawn like any other picture.
static func rounded(from: Image) -> Image:
	if not mask:
		mask = Rounds.ring_of(0.).get_image()
		mask.clear_mipmaps()
		mask.resize(SIDE,SIDE)
	from.convert(Image.FORMAT_RGBA8)
	var out := Image.create_empty(SIDE,SIDE,false,Image.FORMAT_RGBA8)
	out.blend_rect_mask(from,mask,Rect2i(0,0,SIDE,SIDE),Vector2i.ZERO)
	out.generate_mipmaps()
	return out
