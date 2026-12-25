extends RefCounted

# Every open fire of the game: tongues, bed of coals and burning wood. The
# materials are shared, each fire takes its own rhythm from where it stands.
const WARM := "warm"
const RED := "red"
const COLD := "cold"
const TINTS := {
	WARM:[Color(1.,.93,.66),Color(1.,.47,.08),Color(.72,.09,.015),Color(1.,.27,.04)],
	RED:[Color(1.,.72,.42),Color(1.,.17,.05),Color(.5,.01,.03),Color(1.,.09,.04)],
	COLD:[Color(.66,.97,.95),Color(.12,.72,.8),Color(.02,.2,.42),Color(.07,.75,.85)]
}
static var paints := {}
static var card: QuadMesh
static var disc: PlaneMesh
static var speck: QuadMesh

static func paint(kind: String,tint: String,small:=false) -> ShaderMaterial:
	var key := kind+tint+str(small)
	if not paints.has(key):
		var m := ShaderMaterial.new()
		var plan: Array = TINTS[tint]
		if kind=="flame":
			m.shader = preload("res://flame.gdshader")
			m.set_shader_parameter("core",plan[0])
			m.set_shader_parameter("body",plan[1])
			m.set_shader_parameter("edge",plan[2])
			m.set_shader_parameter("sparks",0. if small else 1.)
		else:
			m.shader = preload("res://coals.gdshader")
			m.set_shader_parameter("glow",plan[3])
		paints[key] = m
	return paints[key]

# The foot of the fire stands at the given point.
static func flame(parent: Node3D,at: Vector3,size: Vector2,tint:=WARM,small:=false) -> MeshInstance3D:
	if not card:
		card = QuadMesh.new()
		card.custom_aabb = AABB(Vector3(-.7,-.1,-.7),Vector3(1.4,1.3,1.4))
	var node := MeshInstance3D.new()
	node.mesh = card
	node.material_override = paint("flame",tint,small)
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.visibility_range_end = 20. if small else 60.
	parent.add_child(node)
	node.position = at
	node.scale = Vector3(size.x,size.y,size.x)
	return node

static func coals(parent: Node3D,at: Vector3,radius: float,tint:=WARM) -> MeshInstance3D:
	if not disc:
		disc = PlaneMesh.new()
		disc.size = Vector2.ONE*2.
	var node := MeshInstance3D.new()
	node.mesh = disc
	node.material_override = paint("coals",tint)
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.visibility_range_end = 45.
	parent.add_child(node)
	node.position = at
	node.scale = Vector3.ONE*radius
	return node

# Coals, charred wood leaning together and the fire over them.
static func bed(land,parent: Node3D,at: Vector3,radius: float,height: float,tint:=WARM,wood: Node3D=null) -> MeshInstance3D:
	coals(parent,at+Vector3.UP*.015,radius,tint)
	# Wood that stays when the fire is out belongs to somebody else.
	var pile: Node3D = wood if wood else parent
	var base := at+(parent.position if wood else Vector3.ZERO)
	for i in 4:
		var a := i*TAU/4.+.5+.3*sin(i*2.1)
		var way := Vector3(sin(a),0,cos(a))
		var log_: MeshInstance3D = land.shape(pile,base+way*radius*.36+Vector3.UP*radius*.24,Vector3(radius*.2,radius*1.05,radius*.2),"110d0c",1)
		log_.basis = Basis(Quaternion(Vector3.UP,(Vector3.UP*(.62+.12*(i%2))-way).normalized())).scaled_local(log_.scale)
	for i in 7:
		var a := i*TAU/7.+.2
		land.shape(pile,base+Vector3(sin(a),0,cos(a))*radius*(.68+.1*sin(i*3.))+Vector3.UP*radius*.05,Vector3(.28,.2,.25)*radius,"151110","stone").rotation.y = i*1.7
	return flame(parent,at+Vector3.UP*.02,Vector2(radius*2.35,height),tint)

static func mote() -> QuadMesh:
	if not speck:
		speck = QuadMesh.new()
		var m := ShaderMaterial.new()
		m.shader = preload("res://mote.gdshader")
		speck.material = m
	return speck
