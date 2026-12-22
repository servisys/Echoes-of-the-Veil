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
	var metal := tint in ["abb2ac","686973","62636a","b68a50","524c47"]
	var vertical := size.y>size.x
	for index in arrays[Mesh.ARRAY_INDEX]:
		var p: Vector3 = basis*arrays[Mesh.ARRAY_VERTEX][index]+at
		var normal: Vector3 = (normals*arrays[Mesh.ARRAY_NORMAL][index]).normalized()
		var u := p.z if absf(normal.x)>.7 else p.x
		var v := p.z if absf(normal.y)>.7 else p.y
		surface.set_uv(Vector2(v,u) if vertical else Vector2(u,v))
		surface.set_uv2(Vector2(2 if metal else (3 if round_mesh else 0),p.y))
		surface.set_normal(normal)
		surface.set_color(color.darkened(.055+.05*sin(17*p.x+9*p.y)))
		surface.add_vertex(p)

# Continuous fabric over the ridge and a loose, scalloped front hem.
func canvas_point(x: float,t: float) -> Vector3:
	var fall := maxf(0.,t-1.)
	var span := minf(t,1.)
	var fold := sin(21.*x+span*.7)+.4*sin(37.*x-span)
	var y := 2.91-.63*span-.11*(1.-x*x/1.85)-.085*sin(PI*span)
	y += .018*fold-fall*(.19+.026*cos(11.55*x))
	return Vector3(x,y,-1.+2.*span+fall*(.028*fold+.04))

func awning(dye: String,pale: String):
	for col in 68:
		var cloth := Color(pale if floori(col/4.) in [1,3,13,15] else dye)
		for row in 10:
			for corner in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.ZERO,Vector2.ONE,Vector2.DOWN]:
				var x: float = (col+corner.x-34)*.04
				var t: float = (row+corner.y)/8. if row<8 else [1.,1.86,2.][row-8+int(corner.y)]
				var p := canvas_point(x,t)
				var across := canvas_point(x+.005,t)-canvas_point(x-.005,t)
				var along := canvas_point(x,t+.005)-canvas_point(x,t-.005)
				surface.set_normal(along.cross(across).normalized())
				surface.set_color(Color("ae8952") if row==9 else cloth)
				surface.set_uv(Vector2(x,p.z-p.y))
				surface.set_uv2(Vector2(1,p.y))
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
			piece(Vector3(s*1.17,1.15,z),Vector3(.1,2.30,.1),"503c31")
			piece(Vector3(s*1.17,.23,z),Vector3(.143,.46,.143),"524c47")
		piece(Vector3(s*1.17,2.12,-.02),Vector3(.11,.12,1.7),"664e36")
		piece(Vector3(s*1.17,2.43,0),Vector3(.074,.085,1.98),"523e2f",.305)
		piece(Vector3(s*1.17,2.42,-.45),Vector3(.09,.32,.09),"503c31")
		piece(Vector3(s*1.17,1.93,.36),Vector3(.08,.75,.08),"806447",-.79)
	for i in 6:
		piece(Vector3(0,.14+i*.13,.43),Vector3(2.31,.123,.064),"614335" if i%2 else "70513a")
		piece(Vector3(0,.88,-.41+i*.17),Vector3(2.55,.085,.163),"916f4c")
	for y in [.11,.75,2.25]:
		piece(Vector3(0,y,.49),Vector3(2.55,.095,.105),"423332")
	awning(dye,pale)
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
			var h := .146+.034*cos(j*2.7)
			piece(Vector3(x,y+h*.5,-.37),Vector3(.14,h,.14),color,0.,true)
			piece(Vector3(x,y+h+.012,-.37),Vector3(.109,.026,.109),color,0.,true)
			piece(Vector3(x,y+h+.049,-.37),Vector3(.061,.053,.061),color,0.,true)
			piece(Vector3(x,y+h+.085,-.37),Vector3(.052,.026,.052),"caa779",0.,true)
			piece(Vector3(x,y+h*.56,-.37),Vector3(.142,.044,.142),"b99b6d",0.,true)
		for j in 5:
			var x := (j-2)*.39
			piece(Vector3(x,1.03,.22),Vector3(.34,.21,.34),"9b734d",0.,true)
			piece(Vector3(x,1.14,.22),Vector3(.30,.055,.30),["c8b487","7a8653","a54b37","b98d45","787093"][j],0.,true)
	var node := MeshInstance3D.new()
	node.mesh = surface.commit()
	var material := ShaderMaterial.new()
	material.shader = preload("res://stall.gdshader")
	material.set_shader_parameter("grain",land.scenery.lit.get_shader_parameter("grain"))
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
	lamp.light_energy = .83
	lamp.omni_range = 2.9
	lamp.distance_fade_enabled = true
	lamp.distance_fade_begin = 9.
	lamp.distance_fade_length = 5.
	land.shape(node,Vector3(.86,1.81,.78),Vector3(.15,.26,.15),"ffcb78",1)
	for y in [1.66,1.96]:
		land.shape(node,Vector3(.86,y,.78),Vector3(.21,.055,.21),"453526",1)
	land.shape(node,Vector3(.86,2.07,.78),Vector3(.025,.19,.025),"423332")
	return node
