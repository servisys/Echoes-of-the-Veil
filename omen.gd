extends RefCounted

const Foley = preload("res://foley.gd")

# Where an enemy is about to strike, the ground itself breaks: cracks run
# outward and glow from below, embers rise, and the mark cools after the blow.
const EMBERS := 44
# Glow of the cracks: hell fire, or the cold light of the dead.
const FIRE := [Color("ff4a12"),Color("ffc46a")]
const COLD := [Color("2f63d8"),Color("b8e6ff")]
const VEIL := [Color("8a35d6"),Color("f0b6ff")]
static var ground: ArrayMesh

static func mesh() -> ArrayMesh:
	if ground:
		return ground
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in EMBERS+1:
		for corner in [Vector2(-1,-1),Vector2(1,-1),Vector2(1,1),Vector2(-1,1)]:
			# The first square lies on the ground, the others are embers.
			tool.set_color(Color(fmod(i*.6180339,1.),fmod(i*.7548776+.3,1.),fmod(i*.5698402+.1,1.),0. if i==0 else 1.))
			tool.set_uv(corner*.5+Vector2(.5,.5))
			tool.set_normal(Vector3.UP)
			tool.add_vertex(Vector3(corner.x,0,corner.y))
		for k in [0,1,2,0,2,3]:
			tool.add_index(i*4+k)
	ground = tool.commit()
	ground.custom_aabb = AABB(Vector3(-1.1,-.1,-1.1),Vector3(2.2,2.,2.2))
	return ground

static func lay(actor: Node3D,mark: MeshInstance3D,paint: ShaderMaterial,glow: Array):
	paint.shader = preload("res://omen.gdshader")
	paint.set_shader_parameter("cracks",preload("res://assets/materials/cracks.png"))
	paint.set_shader_parameter("ember",glow[0])
	paint.set_shader_parameter("core",glow[1])
	mark.mesh = mesh()
	mark.material_override = paint
	mark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	actor.add_child(mark)
	mark.top_level = true
	# Lock the ground to world axes even when the actor starts facing south.
	mark.basis = Basis.IDENTITY
	mark.hide()

# A mark without a figure of its own: a wave, or the co-op sentinel.
static func field(land: Node3D,at: Vector3,radius: float,glow: Array) -> MeshInstance3D:
	var mark := MeshInstance3D.new()
	lay(land,mark,ShaderMaterial.new(),glow)
	mark.position = at
	mark.scale = Vector3(radius,1.,radius)
	return mark

static func ripen(mark: MeshInstance3D,shown: bool,progress: float):
	if mark.visible and not shown and progress>=1.:
		strike(mark.get_parent(),mark)
	mark.visible = shown
	mark.material_override.set_shader_parameter("progress",clampf(progress,0.,1.))
	mark.material_override.set_shader_parameter("perfect",progress>.72)

# The blow lands: a last burst of light, then the cracks cool down.
static func strike(land: Node3D,mark: MeshInstance3D):
	if not mark.is_inside_tree():
		return
	# A sweep cuts the air, anything else comes down on the ground.
	var size := mark.global_basis.get_scale().x
	if int(mark.material_override.get_shader_parameter("pattern") if mark.material_override.get_shader_parameter("pattern")!=null else 0)==5:
		Foley.at(land,mark.global_position,"swing",2.,.72)
	else:
		Foley.at(land,mark.global_position,"slam",clampf(size-4.,-3.,3.),clampf(1.2-.06*size,.75,1.1))
	var scar := MeshInstance3D.new()
	scar.mesh = mark.mesh
	scar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var paint: ShaderMaterial = mark.material_override.duplicate()
	paint.set_shader_parameter("perfect",false)
	paint.set_shader_parameter("progress",1.)
	scar.material_override = paint
	land.add_child(scar)
	scar.global_transform = mark.global_transform
	var tween := scar.create_tween()
	tween.tween_method(func(t: float): paint.set_shader_parameter("spent",t),0.001,1.,.75)
	tween.tween_callback(scar.queue_free)
