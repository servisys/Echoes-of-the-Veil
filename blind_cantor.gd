extends "res://stride.gd"

# The blind cantor: a great moth with the skull of one who used to sing, a
# furred body and a light that swells in its throat while it chants.
const Beasts = preload("res://beasts.gd")
const Look = preload("res://champion.gd")
static var down: ArrayMesh
static var ruff: ArrayMesh
static var shell: ArrayMesh
static var plumes: ArrayMesh
static var membranes := {}
var body: Node3D
var skull: Node3D
var feelers := []
var wings := []
var silk := ShaderMaterial.new()
var core: MeshInstance3D

func build(land):
	land.add_child(self)
	body = Node3D.new()
	add_child(body)
	Beasts.fleece(body,fluff(),pelt())
	var husk := MeshInstance3D.new()
	husk.mesh = legs()
	husk.material_override = horn()
	body.add_child(husk)
	# Ribs hold the light. The finds are modelled on the hero facing +Z.
	var ribs := bone(body,"Ribs")
	ribs.scale = Vector3(1.05,1.05,.95)
	ribs.position = Vector3(0.,-1.29,-.15)
	core = land.shape(body,Vector3(0,-.03,-.27),Vector3(.126,.284,.107),"79fff1","sphere")
	skull = Node3D.new()
	body.add_child(skull)
	skull.position = Vector3(0.,.33,-.16)
	var mask := bone(skull,"Skull")
	mask.scale = Vector3.ONE*1.22
	mask.position = Vector3(0.,-1.60*1.22,0.)
	Beasts.fleece(skull,mane(),pelt())
	for s in [-1,1]:
		var feeler := MeshInstance3D.new()
		feeler.mesh = plume()
		feeler.material_override = horn()
		skull.add_child(feeler)
		feeler.position = Vector3(s*.07,.20,-.10)
		feeler.scale.x = s
		feelers.append(feeler)
	silk.shader = preload("res://moth.gdshader")
	for hind in [false,true]:
		var mesh = membrane(hind)
		for s in [-1,1]:
			var wing := MeshInstance3D.new()
			body.add_child(wing)
			wing.mesh = mesh
			wing.material_override = silk
			wing.position = Vector3(s*.121,-.046 if hind else .125,.107 if hind else .038)
			wing.scale.x = s
			wings.append(wing)
	animate(0.,0.,0.)

static func bone(parent: Node3D,id: String) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	mesh.mesh = Look.model(id)
	mesh.material_override = Look.surface("finds")
	mesh.rotation.y = PI
	parent.add_child(mesh)
	return mesh

static func pelt() -> ShaderMaterial:
	var fur: ShaderMaterial = Beasts.coat(false).duplicate()
	fur.set_shader_parameter("reach",.085)
	fur.set_shader_parameter("grain",64.)
	fur.set_shader_parameter("lift",1.35)
	fur.set_shader_parameter("comb",Vector3(0.,-.7,.2))
	return fur

static func horn() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.roughness = .5
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.emission_enabled = true
	m.emission = Color(.05,.05,.06)
	return m

# A round body along a bent line: rows of height, width, depth, z, colour, fur.
static func turned(tool: SurfaceTool,rows: Array,base: int) -> int:
	var n := 20
	for i in rows.size():
		var row: Array = rows[i]
		for k in n+1:
			var angle := TAU*k/n
			var out := Vector3(sin(angle),0.,cos(angle))
			var before: Array = rows[maxi(0,i-1)]
			var after: Array = rows[mini(rows.size()-1,i+1)]
			var slope: float = (before[1]-after[1])/maxf(.001,after[0]-before[0])
			tool.set_normal((out+Vector3.UP*clampf(slope,-3.,3.)).normalized())
			tool.set_color(Color(Color(row[4]),row[5]))
			tool.set_uv(Vector2.ZERO)
			tool.add_vertex(Vector3(out.x*row[1],row[0],row[3]+out.z*row[2]))
			if i<rows.size()-1 and k<n:
				for q in [0,n+1,1,1,n+1,n+2]:
					tool.add_index(base+i*(n+1)+k+q)
	return base+rows.size()*(n+1)

static func fluff() -> ArrayMesh:
	if down:
		return down
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Abdomen in rings, tapering backwards.
	var rows := []
	for i in 25:
		var t := i/24.
		var r := .155*pow(sin(PI*(.06+.60*t)),.8)*(1.+.07*sin(t*TAU*6.))
		var pale := .5+.5*sin(t*TAU*6.)
		rows.append([-.98+t*.84,r,r*1.05,.42*pow(1.-t,1.6),Color("2c2024").lerp(Color("8a7058"),pale*.8).to_html(false),.42])
	var base := turned(tool,rows,0)
	# Thorax, and the ruff that closes around the skull.
	rows = []
	for i in 17:
		var t := i/16.
		var r := .035+.20*pow(sin(PI*clampf(.04+.93*t,0.,1.)),.7)
		rows.append([-.24+t*.60,r,r*.92,.07-.05*t,Color("3a2a2c").lerp(Color("b8a184"),smoothstep(.55,.95,t)).to_html(false),1.])
	turned(tool,rows,base)
	down = tool.commit()
	return down

# The ruff of a moth hides the hem of the hood and turns with the face.
static func mane() -> ArrayMesh:
	if ruff:
		return ruff
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rows := []
	for i in 11:
		var t := i/10.
		var r := sin(PI*(.10+.68*t))
		rows.append([-.36+t*.46,.06+.20*r,.04+.17*r,.155,Color("4a3834").lerp(Color("c8b290"),t).to_html(false),1.])
	turned(tool,rows,0)
	ruff = tool.commit()
	return ruff

# A tube through points: x, y, z, thickness.
static func tube(tool: SurfaceTool,line: Array,base: int,from: Color,to: Color) -> int:
	var n := 8
	for i in line.size():
		var a: Vector4 = line[maxi(0,i-1)]
		var b: Vector4 = line[mini(line.size()-1,i+1)]
		var way := Vector3(b.x-a.x,b.y-a.y,b.z-a.z).normalized()
		var side := way.cross(Vector3.BACK if absf(way.z)<.9 else Vector3.UP).normalized()
		var top := side.cross(way)
		var p: Vector4 = line[i]
		for k in n+1:
			var out := side*cos(TAU*k/n)+top*sin(TAU*k/n)
			tool.set_normal(out)
			tool.set_color(from.lerp(to,float(i)/(line.size()-1)))
			tool.add_vertex(Vector3(p.x,p.y,p.z)+out*p.w)
			if i<line.size()-1 and k<n:
				for q in [0,1,n+1,1,n+2,n+1]:
					tool.add_index(base+i*(n+1)+k+q)
	return base+line.size()*(n+1)

# Six jointed legs, folded under the breast, with hooked ends.
static func legs() -> ArrayMesh:
	if shell:
		return shell
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var base := 0
	for s in [-1,1]:
		for j in 3:
			var w := .24+.10*j
			base = tube(tool,[Vector4(s*.11,-.02-.05*j,-.10+.05*j,.030),Vector4(s*w*.7,.06-.03*j,-.24+.06*j,.030),
				Vector4(s*w,.09-.05*j,-.31+.08*j,.026),Vector4(s*(w+.03),.03-.06*j,-.36+.09*j,.030),
				Vector4(s*(w+.03),-.12-.08*j,-.40+.11*j,.018),Vector4(s*w*.95,-.27-.09*j,-.41+.13*j,.014),
				Vector4(s*w*.93,-.31-.09*j,-.42+.13*j,.019),Vector4(s*w*.80,-.46-.10*j,-.47+.14*j,.009),
				Vector4(s*w*.72,-.52-.10*j,-.52+.14*j,.002)],base,Color("4a372f"),Color("1c1416"))
	shell = tool.commit()
	return shell

# A feathered feeler: a bent stem and two combs of fine teeth.
static func plume() -> ArrayMesh:
	if plumes:
		return plumes
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var at := func(t: float) -> Vector3: return Vector3(.46*t+.06*sin(PI*t),.52*t-.20*t*t,-.10*sin(PI*t)-.10*t)
	var line := []
	for i in 13:
		var p: Vector3 = at.call(i/12.)
		line.append(Vector4(p.x,p.y,p.z,.012*(1.-.8*i/12.)))
	var base := tube(tool,line,0,Color("6a5240"),Color("a08768"))
	for i in 34:
		var t := .10+.88*i/33.
		var p: Vector3 = at.call(t)
		var way: Vector3 = (at.call(t+.02)-p).normalized()
		var wide := .135*pow(sin(PI*clampf(t*.93+.05,0.,1.)),.7)
		for s in [-1.,1.]:
			var out: Vector3 = (way.cross(Vector3.BACK)*s+way*.55).normalized()
			for q in [p-way*.0045,p+way*.0045,p+out*wide]:
				tool.set_normal(Vector3.FORWARD)
				tool.set_color(Color("8a6f56"))
				tool.add_vertex(q)
				tool.add_index(base)
				base += 1
	plumes = tool.commit()
	return plumes

static func membrane(hind: bool) -> ArrayMesh:
	if membranes.has(hind):
		return membranes[hind]
	var skin := SurfaceTool.new()
	skin.begin(Mesh.PRIMITIVE_TRIANGLES)
	var wide := 28
	var deep := 8
	for i in wide+1:
		for j in deep+1:
			var u := float(i)/wide
			var v := float(j)/deep
			var fan := pow(maxf(0.,sin(PI*u)),.58)
			var hem := .035*cos(u*TAU*5.)*v*v
			var x := u*(1.09 if hind else 1.56)
			var y := (-.71 if hind else .84)*u+(.56-v)*fan*(.94 if hind else 1.2)+hem
			if hind:
				y -= .57*smoothstep(.72,1.,u)
				x -= .28*smoothstep(.7,1.,u)
			skin.set_uv(Vector2(u,v))
			# The veins stretch the skin between them.
			skin.add_vertex(Vector3(x,y,.23*fan+.16*u*v+.022*sin(v*TAU*2.5)*fan))
			if i<wide and j<deep:
				var q := i*(deep+1)+j
				for k in [0,deep+1,1,1,deep+1,deep+2]:
					skin.add_index(q+k)
	skin.generate_normals()
	membranes[hind] = skin.commit()
	return membranes[hind]

func pose(dt: float,travel: float,_strike: float,_echo: float,_rush: float,_jump:=0.,_roll:=0.,_pace:=0.):
	animate(dt,travel,0.)

func animate(dt: float,travel: float,t: float):
	weight = move_toward(weight,1. if travel>0. else 0.,dt*6.)
	recoil = maxf(0.,recoil-dt)
	breathing += dt
	var chant := smoothstep(.08,.72,t)*(1.-smoothstep(.88,1.,t))
	phase = fmod(phase+dt*(9.+5.*weight+6.*chant),TAU)
	body.position.y = 1.51+.115*sin(breathing*3.)+.35*chant+.043*cos(phase)
	body.rotation.x = -.21-.32*weight+.33*chant-.45*sin(PI*recoil/.3)
	core.scale = Vector3(.126,.284,.107)*(1.+.45*chant)
	# The face lifts to sing and otherwise listens, tilted.
	skull.rotation = Vector3(.16+.30*weight-.10*chant,.10*sin(breathing*.9),.10*sin(breathing*1.3)*(1.-chant))
	for i in 2:
		feelers[i].rotation.z = (1. if i else -1.)*(.06*sin(breathing*2.1+i)+.22*chant)
	silk.set_shader_parameter("charge",chant)
	for i in 4:
		var side := 1. if i%2 else -1.
		var beat := sin(phase-(.7 if i>=2 else 0.))
		wings[i].rotation.y = -side*(.29+(.61-.32*chant)*beat)
		wings[i].rotation.z = side*(.12*beat+.22*chant)
