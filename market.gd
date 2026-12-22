extends RefCounted

# Bake the timber, canvas and wares into one opaque surface per shop.
var surface := SurfaceTool.new()
var cube := BoxMesh.new()
var round_part := CylinderMesh.new()

func piece(at: Vector3,size: Vector3,tint: String,tilt:=0.,round_mesh:=false):
	var mesh: PrimitiveMesh = round_part if round_mesh else cube
	var arrays := mesh.get_mesh_arrays()
	var basis := Basis(Vector3.RIGHT,tilt)*Basis.from_scale(size)
	var normals := basis.inverse().transposed()
	var color := Color(tint)
	for index in arrays[Mesh.ARRAY_INDEX]:
		var p: Vector3 = basis*arrays[Mesh.ARRAY_VERTEX][index]+at
		surface.set_normal((normals*arrays[Mesh.ARRAY_NORMAL][index]).normalized())
		surface.set_color(color.darkened(.055+.05*sin(17*p.x+9*p.y)))
		surface.add_vertex(p)

func build(land,site: Vector3,id: int):
	round_part.radial_segments = 10
	round_part.rings = 0
	round_part.height = 1.
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var dye := "883e2c" if id==0 else "276360"
	var pale := "b77b51" if id==0 else "77978a"
	for s in [-1,1]:
		for z in [-.45,.42]:
			piece(Vector3(s*1.17,1.19,z),Vector3(.1,2.38,.1),"503c31")
			piece(Vector3(s*1.17,.23,z),Vector3(.143,.46,.143),"524c47")
		piece(Vector3(s*1.17,2.16,-.02),Vector3(.11,.12,1.7),"664e36")
		piece(Vector3(s*1.17,1.93,.36),Vector3(.08,.75,.08),"806447",-.79)
	for i in 6:
		piece(Vector3(0,.14+i*.13,.43),Vector3(2.31,.123,.064),"614335" if i%2 else "70513a")
		piece(Vector3(0,.88,-.41+i*.17),Vector3(2.55,.085,.163),"916f4c")
	for y in [.11,.75,2.25]:
		piece(Vector3(0,y,.49),Vector3(2.55,.095,.105),"423332")
	for j in 17:
		var x := (j-8)*.16
		var cloth := pale if j in [1,3,13,15] else dye
		var sag := .11*(1.-x*x/1.7)
		piece(Vector3(x,2.55-sag,0),Vector3(.161,.064,2.06),cloth,.32)
		piece(Vector3(x,2.15-sag,.97),Vector3(.162,.17+.04*cos(j*1.57),.048),cloth,.09)
		piece(Vector3(x,2.075-sag+.02*-cos(j*1.57),.98),Vector3(.162,.024,.05),"cfaa68")
	for j in 3:
		piece(Vector3(0,1.04+j*.36,-.43),Vector3(2.3,.058,.24),"70513a")
	if id==0:
		# Tool rack, forged blades and a stepped anvil.
		for j in 5:
			var x := (j-2)*.36
			piece(Vector3(x,1.45,-.22),Vector3(.077,.91,.04),"abb2ac",-.13)
			piece(Vector3(x,1.91,-.28),Vector3(.31,.05,.07),"b68a50")
			piece(Vector3(x,2.04,-.29),Vector3(.057,.2,.05),"47352b")
		for row in [[.99,.64],[1.10,.35],[1.23,.76],[1.32,.93]]:
			piece(Vector3(-.44,row[0],.22),Vector3(row[1],.12,.34),"62636a")
		piece(Vector3(.64,1.01,.26),Vector3(.65,.072,.07),"aa7546")
		piece(Vector3(.88,1.04,.26),Vector3(.145,.217,.22),"686973")
	else:
		for j in 16:
			var x := -.9+(j%8)*.255
			var y := 1.08+floorf(j/8.)*.36
			var color: String = ["647e6e","ab6933","7b4540","627687"][j%4]
			piece(Vector3(x,y+.09,-.37),Vector3(.14,.18,.14),color,0.,true)
			piece(Vector3(x,y+.205,-.37),Vector3(.069,.07,.069),"caa779",0.,true)
		for j in 5:
			var x := (j-2)*.39
			piece(Vector3(x,1.03,.22),Vector3(.34,.21,.34),"9b734d",0.,true)
			piece(Vector3(x,1.14,.22),Vector3(.30,.055,.30),["c8b487","7a8653","a54b37","b98d45","787093"][j],0.,true)
	var node := MeshInstance3D.new()
	node.mesh = surface.commit()
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.roughness = .86
	node.material_override = material
	node.position = site+Vector3(-1.35 if id==0 else 1.35,0,0)
	node.rotation.y = PI/2 if id==0 else -PI/2
	node.visibility_range_end = 42
	land.add_child(node)
	# A shaded brass lamp picks out the wares at dusk.
	var lamp := OmniLight3D.new()
	node.add_child(lamp)
	lamp.position = Vector3(.86,1.76,.91)
	lamp.light_color = Color("ffc084")
	lamp.light_energy = 1.25
	lamp.omni_range = 2.9
	lamp.distance_fade_enabled = true
	lamp.distance_fade_begin = 9.
	lamp.distance_fade_length = 5.
	land.shape(node,Vector3(.86,1.81,.78),Vector3(.15,.26,.15),"ffcb78",1)
	for y in [1.66,1.96]:
		land.shape(node,Vector3(.86,y,.78),Vector3(.21,.055,.21),"453526",1)
	land.shape(node,Vector3(.86,2.07,.78),Vector3(.025,.19,.025),"423332")
	return node
