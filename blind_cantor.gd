extends "res://stride.gd"

var body: Node3D
var wings := []
var silk := ShaderMaterial.new()
var core: MeshInstance3D

func build(land):
	land.add_child(self)
	var smith = preload("res://wanderer.gd").new()
	smith.surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 6:
		var y := -.78+.115*i
		var r := .075+.021*i
		smith.loft([[y,r*.48,r*.65,0,-y*.31],[y+.044,r,r,0,-y*.29,"ad835a"],
			[y+.119,r*.83,r*.82,0,-y*.24,"38324a"]],8)
	smith.loft([[-.24,.143,.136,0,.03],[-.05,.227,.268,0,0,"4b395a"],
		[.16,.258,.25,0,-.045,"553c54"],[.28,.182,.183,0,-.105,"988476"],
		[.35,.217,.227,0,-.12,"d3be99"],[.49,.148,.127,0,-.095,"ede1be"],
		[.516,.03,.021,0,-.061,"997a51"]])
	for s in [-1,1]:
		smith.loft([[.31,.064,.076,s*.115,-.156],[.51,.031,.044,s*.165,-.139,"84674f"],
			[.73,.024,.021,s*.36,-.14,"b5835a"],[.84,.004,.006,s*.55,-.2,"d3bd85"]],7)
		for j in 3:
			var x: float = s*(.33+.143*j)
			smith.loft([[-.56+.07*j,.005,.006,x*.87,-.46],[-.29+.08*j,.022,.03,x,-.32,"d5bd85"],
				[.08+.063*j,.038,.03,x*.82,-.15,"8c6b4c"],[.11,.052,.04,s*.166,-.05,"584354"]],7)
	body = smith.finish(self,"Thorax",Vector3.ZERO)
	core = land.shape(body,Vector3(0,.026,-.283),Vector3(.126,.284,.107),"79fff1","stone")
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

func membrane(hind: bool) -> ArrayMesh:
	var skin := SurfaceTool.new()
	skin.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 22:
		for j in 5:
			for corner in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.ONE,Vector2.DOWN,Vector2.ZERO]:
				var u: float = (i+corner.x)/22.
				var v: float = (j+corner.y)/5.
				var fan := pow(maxf(0.,sin(PI*u)),.58)
				var hem := .062*cos(u*TAU*6.)*v*v
				var x := u*(1.09 if hind else 1.56)
				var y := (-.71 if hind else .84)*u+(.56-v)*fan*(.94 if hind else 1.2)+hem
				if hind:
					y -= .57*smoothstep(.72,1.,u)
					x -= .28*smoothstep(.7,1.,u)
				skin.set_uv(Vector2(u,v))
				skin.set_normal(Vector3.FORWARD)
				skin.add_vertex(Vector3(x,y,.23*fan+.16*u*v))
	return skin.commit()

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
	core.scale = Vector3(.126,.284,.107)*(1.+chant)
	silk.set_shader_parameter("charge",chant)
	for i in 4:
		var side := 1. if i%2 else -1.
		var beat := sin(phase-(.7 if i>=2 else 0.))
		wings[i].rotation.y = -side*(.29+(.61-.32*chant)*beat)
		wings[i].rotation.z = side*(.12*beat+.22*chant)
