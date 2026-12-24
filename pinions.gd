extends RefCounted

# The vampire's wings: an arm, a wrist with a claw and four bent fingers, with
# skin stretched between them. Both wings are one mesh and grow from the back.
const ROOT := Vector3(.055,1.36,.13)
const ELBOW := Vector3(.4,1.6,.33)
const WRIST := Vector3(.66,2.,.3)
const HIP := Vector3(.07,.93,.2)
# End of each finger and how far it bends outward.
const FINGERS := [[Vector3(1.62,1.72,.5),Vector3(.1,.26,.1)],[Vector3(1.56,1.12,.66),Vector3(.26,.17,.14)],
	[Vector3(1.17,.72,.72),Vector3(.22,.06,.15)],[Vector3(.7,.62,.62),Vector3(.11,0.,.14)]]
static var shape: ArrayMesh
static var skin: ShaderMaterial

static func finger(i: int,t: float) -> Vector3:
	var tip: Vector3 = FINGERS[i][0]
	var bend: Vector3 = (WRIST+tip)*.5+FINGERS[i][1]
	return WRIST.lerp(bend,t).lerp(bend.lerp(tip,t),t)

# From the wrist back along the arm and down the spine.
static func flank(t: float) -> Vector3:
	var path := [WRIST,ELBOW,ROOT,HIP]
	var at := t*3.
	var i := mini(2,int(at))
	return path[i].lerp(path[i+1],at-i)

static func vertex(tool: SurfaceTool,at: Vector3,side: float,mask: Color,uv: Vector2):
	tool.set_color(mask)
	tool.set_uv(uv)
	tool.add_vertex(Vector3(at.x*side,at.y,at.z))

static func tube(tool: SurfaceTool,base: int,side: float,points: PackedVector3Array,thick: float,thin: float) -> int:
	const AROUND := 6
	for i in points.size():
		var t := float(i)/(points.size()-1)
		var along := (points[mini(i+1,points.size()-1)]-points[maxi(i-1,0)]).normalized()
		var across := along.cross(Vector3.BACK).normalized()
		var out := across.cross(along)
		# Knuckles stand out a little.
		var r := lerpf(thick,thin,t)*(1.+.25*maxf(0.,1.-absf(t-.5)*9.))
		for k in AROUND+1:
			var a := TAU*k/AROUND
			vertex(tool,points[i]+(across*cos(a)+out*sin(a))*r,side,Color(1,t,0),Vector2(float(k)/AROUND,t))
	for i in points.size()-1:
		for k in AROUND:
			var q := base+i*(AROUND+1)+k
			for n in [0,1,AROUND+1,1,AROUND+2,AROUND+1]:
				tool.add_index(q+n)
	return base+points.size()*(AROUND+1)

static func mesh() -> ArrayMesh:
	if shape:
		return shape
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var base := 0
	const ACROSS := 8
	const ALONG := 10
	for side in [-1.,1.]:
		base = tube(tool,base,side,PackedVector3Array([ROOT,ROOT.lerp(ELBOW,.5)+Vector3(0,.03,0),ELBOW]),.042,.034)
		base = tube(tool,base,side,PackedVector3Array([ELBOW,ELBOW.lerp(WRIST,.5)+Vector3(.03,0,0),WRIST]),.036,.028)
		base = tube(tool,base,side,PackedVector3Array([WRIST,WRIST+Vector3(.02,.1,-.02),WRIST+Vector3(-.03,.19,-.07)]),.026,.002)
		for i in 4:
			var line := PackedVector3Array()
			for j in 9:
				line.append(finger(i,j/8.))
			base = tube(tool,base,side,line,.024,.005)
		for i in 4:
			for j in ALONG+1:
				for k in ACROSS+1:
					var u := float(k)/ACROSS
					var t := float(j)/ALONG
					# The free edge hangs in an arc between two fingers.
					var reach := t*(1.-(.24 if i<3 else .34)*sin(u*PI))
					var a := finger(i,reach)
					var b := finger(i+1,reach) if i<3 else flank(reach)
					var at := a.lerp(b,u)+Vector3(0,0,.09*sin(u*PI)*sin(t*PI*.75))
					vertex(tool,at,side,Color(0,t,sin(u*PI)),Vector2(i+u,t))
			for j in ALONG:
				for k in ACROSS:
					var q := base+j*(ACROSS+1)+k
					for n in [0,1,ACROSS+1,1,ACROSS+2,ACROSS+1]:
						tool.add_index(q+n)
			base += (ALONG+1)*(ACROSS+1)
	tool.generate_normals()
	shape = tool.commit()
	return shape

static func pair(parent: Node3D) -> MeshInstance3D:
	if not skin:
		skin = ShaderMaterial.new()
		skin.shader = preload("res://pinions.gdshader")
	var node := MeshInstance3D.new()
	node.mesh = mesh()
	node.material_override = skin
	parent.add_child(node)
	return node
