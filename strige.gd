extends Node3D

# The strige of the old tales: an owl as tall as a person, with a pale face
# that is almost somebody's. Body, head, tail and the two wings are modelled
# once and shared; feathers are the layers of beasts.gd.
const Beasts = preload("res://beasts.gd")
static var shapes := {}
static var plumage: ShaderMaterial
var body: Node3D
var head: Node3D
var wings := []

static func colour(base: Color,down: float,glow:=0.) -> Array:
	return [Color(base,down),Vector2(glow,0)]

# A grid of points turned into a mesh. "make" gives [place, colour, uv].
static func sheet(tool: SurfaceTool,first: int,rows: int,cols: int,make: Callable,both:=false) -> int:
	for r in rows+1:
		for c in cols+1:
			var v: Array = make.call(r/float(rows),c/float(cols))
			tool.set_color(v[1])
			tool.set_uv(v[2])
			tool.add_vertex(v[0])
	for r in rows:
		for c in cols:
			var q := first+r*(cols+1)+c
			for n in ([0,1,cols+1,1,cols+2,cols+1] if not both else [0,cols+1,1,1,cols+1,cols+2]):
				tool.add_index(q+n)
	return first+(rows+1)*(cols+1)

static func close_mesh(tool: SurfaceTool) -> ArrayMesh:
	tool.generate_normals()
	return tool.commit()

static func bark(at: Vector3,dark: Color,pale: Color) -> Color:
	# Bars across the feathers, broken here and there.
	var bar := .5+.5*sin(at.y*62.+2.*sin(at.x*23.)+1.6*sin(at.z*19.))
	return dark.lerp(pale,smoothstep(.35,.8,bar)*(.7+.3*sin(at.x*41.+at.z*37.)))

static func torso() -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	sheet(tool,0,22,26,func(v: float,u: float) -> Array:
		var a := u*TAU
		var r := .335*pow(sin(PI*clampf(v*.93+.035,0.,1.)),.72)*(1.-.22*v)
		var at := Vector3(sin(a)*r*1.06,.34+.98*v,cos(a)*r*.92-.07*sin(v*PI)+.1*(1.-v))
		var front := smoothstep(-.1,-.75,cos(a))
		return [at,Color(bark(at,Color("2c2420"),Color("7b6a58")).lerp(bark(at*1.3,Color("8d7c68"),Color("d8ccb6")),front),.85),Vector2.ZERO],true)
	return close_mesh(tool)

static func skull() -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var next := sheet(tool,0,26,34,func(v: float,u: float) -> Array:
		var a := u*TAU
		var polar := v*PI
		var way := Vector3(sin(polar)*sin(a),-cos(polar),sin(polar)*cos(a))
		var at := way*Vector3(.32,.285,.27)
		# Two shallow plates around the eyes, a ridge between them.
		var disc := 0.
		for side in [-1.,1.]:
			var d := Vector2(way.x-side*.36,way.y-.04).length()
			disc = maxf(disc,1.-smoothstep(.44,.6,d))
		if way.z>-.1:
			disc = 0.
		at.z += .045*disc
		var hollow := 0.
		for side in [-1.,1.]:
			hollow = maxf(hollow,1.-smoothstep(.13,.27,Vector2(way.x-side*.36,way.y-.07).length()))
		if way.z>0.:
			hollow = 0.
		at.z += .03*hollow
		var rim := smoothstep(.02,.4,disc)*(1.-smoothstep(.4,.95,disc))
		var tone := bark(at*1.2,Color("2c2420"),Color("8a7863"))
		tone = tone.lerp(Color("e6dcc8"),smoothstep(.45,.95,disc))
		tone = tone.lerp(Color("1b1310"),maxf(rim*.75,hollow*.9))
		return [at,Color(tone,.75*(1.-disc)),Vector2.ZERO],true)
	for side in [-1.,1.]:
		# Tufts over the ears.
		next = sheet(tool,next,6,8,func(v: float,u: float) -> Array:
			var a := u*TAU
			var r := .062*(1.-v)
			var at := Vector3(side*(.18+.08*v)+cos(a)*r,.2+.2*v,.0+.05*v+sin(a)*r*.6)
			return [at,Color(Color("2c2420").lerp(Color("6a5a4a"),.5+.5*sin(v*20.)),.5),Vector2.ZERO],true)
	# The beak, bent down.
	sheet(tool,next,8,10,func(v: float,u: float) -> Array:
		var a := u*TAU
		var r := .042*pow(1.-v,.7)
		var at := Vector3(cos(a)*r*.8,-.03-.13*v+sin(a)*r,-.225-.075*sin(v*PI*.62))
		return [at,Color(Color("3a3026").lerp(Color("0f0c0a"),v),0.),Vector2.ZERO],true)
	return close_mesh(tool)

# One wing, opened to the side from the shoulder. The edge ends in quills.
static func wing(side: float) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var next := 0
	for face in 2:
		next = sheet(tool,next,12,60,func(v: float,u: float) -> Array:
			var quill := fmod(u*11.,1.)
			var notch := pow(absf(quill*2.-1.),3.)
			var long := lerpf(.52,.8,sin(u*PI*.85))*(1.-.62*pow(u,5.))-notch*lerpf(.05,.3,u)
			var lead := .16*sin(u*PI)-.32*u*u
			var at := Vector3(side*(1.5*u),.1*sin(u*PI)-.05*v,-lead+long*v)
			at.y += .02*sin(quill*PI)*v+(.006 if face==0 else -.006)
			var tone := bark(Vector3(0,at.z*.75+u*.2,0),Color("2a221e"),Color("8b7965"))
			if face==1:
				tone = tone.lerp(Color("cbbda6"),.55)
			tone = tone.darkened(.35*notch*v)
			return [at,Color(tone,.3*(1.-v)),Vector2.ZERO],(face==0)==(side>0.))
	return close_mesh(tool)

static func tail() -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var next := 0
	for face in 2:
		next = sheet(tool,next,8,30,func(v: float,u: float) -> Array:
			var a := (u-.5)*1.15
			var long := .5-.09*pow(absf(fmod(u*7.,1.)*2.-1.),3.)
			var at := Vector3(sin(a)*(.08+long*v),.42-.16*v+(.005 if face==0 else -.005),.2+cos(a)*long*v)
			return [at,Color(bark(Vector3(0,at.z*.8,0),Color("2a221e"),Color("9a8871")),0.),Vector2.ZERO],face==1)
	return close_mesh(tool)

static func claws() -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var next := 0
	for side in [-1.,1.]:
		next = sheet(tool,next,6,8,func(v: float,u: float) -> Array:
			var a := u*TAU
			var r := lerpf(.07,.035,v)
			return [Vector3(side*.13+cos(a)*r,.46-.38*v,-.02+sin(a)*r),Color(Color("6d5a44"),.4*(1.-v)),Vector2.ZERO],true)
		for toe in 4:
			var way := Vector3(sin(-.6+.6*toe),0,-cos(-.6+.6*toe)) if toe<3 else Vector3(0,0,1)
			next = sheet(tool,next,8,6,func(v: float,u: float) -> Array:
				var a := u*TAU
				var r := .026*(1.-v*v)
				var across := way.cross(Vector3.UP)
				var at := Vector3(side*.13,.09+.045*sin(v*PI)-.085*v,-.02)+way*.21*v+(across*cos(a)+Vector3.UP*sin(a))*r
				return [at,Color(Color("4a3c2e").lerp(Color("0c0a09"),smoothstep(.5,.8,v)),0.),Vector2.ZERO],true)
	return close_mesh(tool)

static func shape(id: String) -> ArrayMesh:
	if not shapes.has(id):
		match id:
			"torso": shapes[id] = torso()
			"skull": shapes[id] = skull()
			"left": shapes[id] = wing(-1.)
			"right": shapes[id] = wing(1.)
			"tail": shapes[id] = tail()
			"claws": shapes[id] = claws()
	return shapes[id]

static func coat() -> ShaderMaterial:
	if not plumage:
		plumage = ShaderMaterial.new()
		plumage.shader = preload("res://fur.gdshader")
		plumage.set_shader_parameter("layers",float(Beasts.LAYERS))
		plumage.set_shader_parameter("reach",.05)
		plumage.set_shader_parameter("grain",44.)
		plumage.set_shader_parameter("comb",Vector3(0,-.9,.3))
		plumage.set_shader_parameter("lift",1.5)
	return plumage

static func plain(parent: Node3D,id: String) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = shape(id)
	node.material_override = coat()
	parent.add_child(node)
	return node

# Modelled while the game loads, not when the first one appears.
static func ready_shapes():
	for id in ["torso","skull","left","right","tail","claws"]:
		shape(id)

func build(gaze:=Color("ffb02e")):
	body = Node3D.new()
	add_child(body)
	Beasts.fleece(body,shape("torso"),coat())
	plain(body,"tail")
	plain(body,"claws")
	head = Node3D.new()
	body.add_child(head)
	head.position = Vector3(0,1.42,-.06)
	Beasts.fleece(head,shape("skull"),coat())
	for side in [-1,1]:
		Beasts.eye(head,Vector3(side*.112,.024,-.226),.027,gaze)
		var joint := Node3D.new()
		body.add_child(joint)
		joint.position = Vector3(side*.2,1.14,.04)
		plain(joint,"left" if side<0 else "right")
		wings.append(joint)

# "high" is how far it is from the ground, "dive" how much it leans forward,
# "spread" whether the wings are open.
func fly(clock: float,high: float,dive: float,spread: float,look: float):
	position.y = high+.12*sin(clock*5.2)*minf(1.,high)
	body.rotation.x = -.35*minf(1.,high)-.75*dive
	head.rotation = Vector3(.3*minf(1.,high)+.6*dive,look,0)
	var beat := sin(clock*(9. if dive<.2 else 3.))*(.55 if dive<.2 else .12)*minf(1.,high+.15*spread)
	for i in 2:
		var side: float = i*2.-1.
		wings[i].scale = Vector3(lerpf(.62,1.,spread),1.,1.)
		# Folded along the flank, or open.
		wings[i].rotation = Vector3(lerpf(.12,0.,spread),lerpf(-side*.25,-side*.45*dive,spread),lerpf(-side*1.38,side*(.22+beat),spread))
