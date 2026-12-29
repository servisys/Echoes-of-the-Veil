extends RefCounted

# Fox and wolf, sculpted in art/beast.py. Fur is a few layers of the skin.
const LAYERS := 9
static var shapes := {}
static var coats := {}

static func part(parent: Node3D,id: String,at:=Vector3.ZERO) -> MultiMeshInstance3D:
	return fleece(parent,form(id),coat(id.begins_with("Fox")),at)

static func form(id: String) -> Mesh:
	if not shapes.has(id):
		var scene: Node3D = load("res://assets/characters/beasts.glb").instantiate()
		for mesh: MeshInstance3D in scene.find_children("*","MeshInstance3D",true,false):
			shapes[String(mesh.name)] = mesh.mesh
		scene.free()
	return shapes[id]

static func fleece(parent: Node3D,mesh: Mesh,fur: Material,at:=Vector3.ZERO) -> MultiMeshInstance3D:
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.mesh = mesh
	many.instance_count = LAYERS
	for i in LAYERS:
		many.set_instance_transform(i,Transform3D.IDENTITY)
	var node := MultiMeshInstance3D.new()
	node.multimesh = many
	node.material_override = fur
	node.position = at
	parent.add_child(node)
	return node

static func coat(fox: bool) -> ShaderMaterial:
	if not coats.has(fox):
		var fur := ShaderMaterial.new()
		fur.shader = preload("res://fur.gdshader")
		fur.set_shader_parameter("layers",float(LAYERS))
		fur.set_shader_parameter("reach",.034 if fox else .075)
		fur.set_shader_parameter("grain",150. if fox else 84.)
		fur.set_shader_parameter("ghost",.5 if fox else 0.)
		fur.set_shader_parameter("lift",1. if fox else 2.6)
		coats[fox] = fur
	return coats[fox]

static func eye(parent: Node3D,at: Vector3,size: float,tint: Color):
	var ball := SphereMesh.new()
	ball.radius = size
	ball.height = size*2.
	ball.radial_segments = 10
	ball.rings = 6
	var glow := StandardMaterial3D.new()
	glow.albedo_color = tint
	glow.emission_enabled = true
	glow.emission = tint
	glow.emission_energy_multiplier = 1.8
	ball.material = glow
	var node := MeshInstance3D.new()
	node.mesh = ball
	node.position = at
	parent.add_child(node)

# An open ring of cloth standing around the neck, higher at the back.
static func collar(fur: bool) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 28
	var m := 6
	for face in 1 if fur else 2:
		for j in m+1:
			var t := float(j)/m
			for i in n+1:
				var a := lerpf(-2.55,2.55,float(i)/n)
				var back := .5+.5*cos(a)
				var r := lerpf(.135,.185+.02*back,t) if not fur else .15+.085*sin(t*PI)+.02*back
				var y := 1.44+t*(.05+.15*pow(back,1.2)) if not fur else 1.5-.12*cos(t*PI)-.05*(1.-back)
				if not fur:
					y += .012*sin(a*9.)*t*back
				tool.set_color(Color("6d6470") if fur else (Color("5a0e1b") if face==0 else Color("170a12")))
				tool.set_uv(Vector2.ZERO)
				tool.add_vertex(Vector3(sin(a)*(r-.004*face)*1.12,y,cos(a)*(r-.004*face)-.01))
		var base := face*(m+1)*(n+1)
		for j in m:
			for i in n:
				var q := base+j*(n+1)+i
				for k in ([0,n+1,1,1,n+1,n+2] if (face==1 or fur) else [0,1,n+1,1,n+2,n+1]):
					tool.add_index(q+k)
	tool.generate_normals()
	return tool.commit()
