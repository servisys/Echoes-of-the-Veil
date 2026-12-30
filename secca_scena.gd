extends RefCounted

# Secca, a town between two ships that stayed upright. The hulls lean over the
# street and are its roof; the houses are cut into their sides.
# Lengths in metres around C.
const Coast = preload("res://mare_scena.gd")
const Hearth = preload("res://hearth.gd")
const Glow = preload("res://passage.gd")
const C := Vector3(0,0,-2000)
const ENTRY := Vector3(0,0,22.5)
const QUAY := Vector3(0,0,-22.5)
const WELL := Vector3(0,0,-9.)
const ORSOLA := Vector3(-2.3,0,3.)
const AGATA := Vector3(3.9,0,12.)
const NILDE := Vector3(-3.4,0,-6.6)
const FOSCO := Vector3(3.7,0,-1.4)
const ROLL := Vector3(-4.2,0,-15.2)
const IDLERS := [Vector3(-3.9,0,15.6),Vector3(3.4,0,-14.2),Vector3(-4.1,0,9.)]
const WIDE := 4.7
var stage: Node3D
var solid := []
var signal_light: Node3D
var ladder: Node3D
var roll: Node3D

func plant(land,coast,grain: Texture2D):
	stage = Node3D.new()
	stage.name = "SeccaStage"
	land.add_child(stage)
	stage.position = C
	stage.visible = false
	var floor_ := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(190.,190.)
	floor_.mesh = plane
	var salt := ShaderMaterial.new()
	salt.shader = preload("res://saltpan.gdshader")
	salt.set_shader_parameter("grain",grain)
	salt.set_shader_parameter("cracks",preload("res://assets/materials/cracks.png"))
	salt.set_shader_parameter("heart",C)
	floor_.material_override = salt
	floor_.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.add_child(floor_)
	var hull: ArrayMesh = Coast.wreck(12,47.,6.2,9.4,.05,true)
	for side in [-1.,1.]:
		timbered(coast,hull,Vector3(side*10.6,-.6,0),Vector3(0,0. if side<0. else PI,-.05))
	timbered(coast,street(),Vector3.ZERO,Vector3.ZERO)
	timbered(coast,quay(),QUAY+Vector3(0,0,-1.6),Vector3.ZERO)
	ladder = Node3D.new()
	stage.add_child(ladder)
	ladder.position = QUAY+Vector3(0,0,-2.4)
	var steps := SurfaceTool.new()
	steps.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side in [-.42,.42]:
		Coast.beam_box(steps,Vector3(side,0,0),Vector3(side*.8,7.4,-1.9),.06,.06,Color(1.2,1.1,.95))
	for i in 15:
		Coast.beam_box(steps,Vector3(-.42,.45+i*.48,-.11*i),Vector3(.42,.45+i*.48,-.11*i),.09,.06,Color(.9,.82,.75))
	steps.generate_normals()
	var climb := MeshInstance3D.new()
	climb.mesh = steps.commit()
	climb.material_override = coast.timber
	ladder.add_child(climb)
	well(coast)
	lights(coast)
	# The ship of Saverna, close and dark, with a green light at the stern.
	timbered(coast,hull,Vector3(3.,-1.,-45.),Vector3(0,1.25,.05)).scale = Vector3.ONE*1.35
	signal_light = Node3D.new()
	stage.add_child(signal_light)
	signal_light.position = Vector3(-2.,11.,-34.)
	Glow.light(signal_light,Vector3.ZERO,Vector2(7.,7.),Color("4affb0"),false)
	Glow.light(signal_light,Vector3.ZERO,Vector2(1.6,1.6),Color("d0ffe8"),false)
	var far: MultiMeshInstance3D = coast.hulks.duplicate()
	stage.add_child(far)
	far.position = Vector3.ZERO
	# The page of the crew list nailed to a door.
	roll = page(stage,ROLL+Vector3(-.75,1.55,0),PI/2.)

static func page(parent: Node3D,at: Vector3,turn: float) -> Node3D:
	var root := Node3D.new()
	parent.add_child(root)
	root.position = at
	root.rotation.y = turn
	var sheet := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(.42,.56)
	sheet.mesh = quad
	var paper := StandardMaterial3D.new()
	paper.albedo_color = Color("d8c79c")
	paper.emission_enabled = true
	paper.emission = Color("4a3c22")
	paper.cull_mode = BaseMaterial3D.CULL_DISABLED
	sheet.material_override = paper
	root.add_child(sheet)
	var ink := StandardMaterial3D.new()
	ink.albedo_color = Color("3a2a1c")
	for i in 7:
		var line := MeshInstance3D.new()
		var bar := BoxMesh.new()
		bar.size = Vector3(.3-.07*absf(sin(i*2.7)),.012,.004)
		line.mesh = bar
		line.material_override = ink
		root.add_child(line)
		line.position = Vector3(-.02*sin(i),.2-i*.062,.005)
	Glow.light(root,Vector3(0,0,.25),Vector2(1.3,1.3),Color("ffcf7a"),false)
	return root

func timbered(coast,mesh: Mesh,at: Vector3,turn: Vector3) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = coast.timber
	node.position = at
	node.rotation = turn
	node.extra_cull_margin = 1.
	stage.add_child(node)
	return node

# Boards underfoot, fronts of the houses, ropes across the street.
func street() -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = 40
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 104:
		var z := 24.-i*.46
		if Vector2(0,z-WELL.z).length()<2.1:
			continue
		var bend := .5*sin(z*.21)
		Coast.beam_box(st,Vector3(-1.9+bend+rng.randf_range(-.2,.2),.02,z),Vector3(1.9+bend+rng.randf_range(-.2,.2),.02+rng.randf_range(0.,.03),z+rng.randf_range(-.05,.05)),.41,.07,Color(1.,.95,.9)*rng.randf_range(.72,1.05),Vector3.UP)
	for side in [-1.,1.]:
		for h in 6:
			var z := 19.-h*7.4
			front(st,rng,side,z,h)
	# Lines from hull to hull, with cloth put out to dry in air that is always dry.
	for i in 5:
		var z := 17.-i*8.6
		var last := Vector3(-5.4,5.4,z)
		for j in range(1,9):
			var t := j/8.
			var p := Vector3(lerpf(-5.4,5.4,t),5.4-sin(t*PI)*.75,z+.5*t)
			Coast.beam_box(st,last,p,.035,.035,Color(1.3,1.2,1.))
			last = p
		if i%2==0:
			for j in 4:
				var x := -2.9+j*1.7
				var y := 5.4-sin((x+5.4)/10.8*PI)*.75
				var drop := rng.randf_range(.8,1.35)
				var tone: Color = [Color(1.5,1.42,1.3),Color(.75,1.05,1.15),Color(1.35,.72,.55),Color(1.1,1.1,1.)][(i+j)%4]
				st.set_smooth_group(-1)
				for c in [Vector3(x,y,z),Vector3(x+.95,y+.02,z),Vector3(x+.05,y-drop,z+.12),Vector3(x+.95,y+.02,z),Vector3(x+.92,y-drop*.94,z+.08),Vector3(x+.05,y-drop,z+.12)]:
					st.set_color(tone)
					st.set_uv(Vector2(c.y,c.x))
					st.add_vertex(c)
	# Barrels and crates.
	for spec in [[-4.4,18.9,.8],[4.5,5.4,.95],[4.2,6.4,.7],[-4.5,-2.6,.9],[4.4,-18.2,.8],[-4.4,-19.4,.7]]:
		crate(st,Vector3(spec[0],0,spec[1]),spec[2],rng.randf()*.8)
		solid.append(Vector3(spec[0],spec[2]*.75,spec[1]))
	st.generate_normals()
	return st.commit()

static func crate(st: SurfaceTool,at: Vector3,size: float,turn: float):
	var spin := Basis(Vector3.UP,turn)
	for side in 4:
		var way := Basis(Vector3.UP,turn+side*PI/2.)
		for j in 4:
			var y := size*(.125+j*.25)
			Coast.beam_box(st,at+way*Vector3(-size*.5,y,size*.5),at+way*Vector3(size*.5,y,size*.5),.05,size*.235,Color(.9,.82,.74),Vector3.UP)
		Coast.beam_box(st,at+way*Vector3(size*.5,0,size*.5),at+way*Vector3(size*.5,size,size*.5),.12,.12,Color(.66,.6,.56))
	for j in 4:
		Coast.beam_box(st,at+spin*Vector3(-size*.5,size,size*(-.375+j*.25)),at+spin*Vector3(size*.5,size,size*(-.375+j*.25)),size*.235,.05,Color(.95,.87,.78),Vector3.UP)

func front(st: SurfaceTool,rng: RandomNumberGenerator,side: float,z: float,h: int):
	var face := side*5.35
	var tone := Color(.92,.86,.8)*rng.randf_range(.75,1.1)
	for j in 14:
		var at := z-2.7+j*.4
		# Room for the door.
		var low := 2.15 if absf(at-z-.7)<.5 else 0.
		Coast.beam_box(st,Vector3(face,low,at),Vector3(face-side*.05,3.35+rng.randf_range(-.08,.08),at),.385,.09,tone*rng.randf_range(.86,1.1),Vector3.RIGHT)
	# Door, frame, step.
	for j in 3:
		Coast.beam_box(st,Vector3(face+side*.12,0,z+.4+j*.3),Vector3(face+side*.12,2.1,z+.4+j*.3),.28,.07,Color(.5,.42,.4) if h%2 else Color(.42,.62,.62),Vector3.RIGHT)
	for x in [.18,1.22]:
		Coast.beam_box(st,Vector3(face-side*.08,0,z+x),Vector3(face-side*.08,2.25,z+x),.14,.14,Color(.6,.55,.52))
	Coast.beam_box(st,Vector3(face-side*.1,2.25,z+.05),Vector3(face-side*.1,2.25,z+1.35),.18,.16,Color(.6,.55,.52))
	Coast.beam_box(st,Vector3(face-side*.35,.08,z+.2),Vector3(face-side*.35,.08,z+1.2),.5,.14,Color(1.1,1.05,1.),Vector3.UP)
	# Window frame: the light behind it is a separate, glowing piece.
	for y in [1.15,2.05]:
		Coast.beam_box(st,Vector3(face-side*.1,y,z-1.9),Vector3(face-side*.1,y,z-.7),.12,.1,Color(.6,.55,.52))
	for x in [-1.9,-1.3,-.7]:
		Coast.beam_box(st,Vector3(face-side*.1,1.15,z+x),Vector3(face-side*.1,2.05,z+x),.08,.08,Color(.6,.55,.52))
	# A little roof made of oars.
	for j in 9:
		var at := z-2.6+j*.64
		Coast.beam_box(st,Vector3(face+side*.1,3.55,at),Vector3(face-side*1.05,3.05+.06*sin(j*2.),at+.06),.62,.06,Color(1.05,1.,.95)*rng.randf_range(.7,1.1),Vector3.UP)
	for at in [-2.5,2.5]:
		Coast.beam_box(st,Vector3(face-side*.95,0,z+at),Vector3(face-side*.95,3.05,z+at),.13,.13,Color(.7,.65,.6))

func quay() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 12:
		Coast.beam_box(st,Vector3(-3.3+i*.6,.05,2.3),Vector3(-3.3+i*.6,.05,-1.4),.56,.1,Color(.95,.9,.86),Vector3.UP)
	for side in [-1.,1.]:
		for z in [2.,0.]:
			Coast.beam_box(st,Vector3(side*3.4,-.2,z),Vector3(side*3.4,1.5,z),.26,.26,Color(.6,.56,.54))
		Coast.beam_box(st,Vector3(side*3.4,1.1,2.),Vector3(side*3.4,1.1,-1.),.05,.05,Color(1.3,1.2,1.))
	st.generate_normals()
	return st.commit()

func well(coast):
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 14:
		var a := TAU*i/14.
		var b := TAU*(i+1)/14.
		for y in [.17,.5,.83]:
			Coast.beam_box(st,WELL+Vector3(sin(a)*1.25,y,cos(a)*1.25),WELL+Vector3(sin(b)*1.25,y,cos(b)*1.25),.32,.22,Color(1.45,1.48,1.5)*(1. if i%2 else .82),Vector3(sin(a),0,cos(a)))
	for side in [-1.,1.]:
		Coast.beam_box(st,WELL+Vector3(side*1.3,0,0),WELL+Vector3(side*1.2,2.9,0),.18,.18,Color(.65,.6,.56))
	Coast.beam_box(st,WELL+Vector3(-1.5,2.8,0),WELL+Vector3(1.5,2.8,0),.2,.2,Color(.65,.6,.56))
	Coast.beam_box(st,WELL+Vector3(0,2.8,0),WELL+Vector3(0,1.2,0),.04,.04,Color(1.3,1.2,1.))
	st.generate_normals()
	timbered(coast,st.commit(),Vector3.ZERO,Vector3.ZERO)
	solid.append(Vector3(WELL.x,1.85,WELL.z))
	var water := MeshInstance3D.new()
	var disc := CylinderMesh.new()
	disc.top_radius = 1.2
	disc.bottom_radius = 1.2
	disc.height = .02
	disc.radial_segments = 24
	disc.rings = 0
	water.mesh = disc
	water.material_override = coast.water
	water.position = WELL+Vector3.UP*.72
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.add_child(water)
	stage.get_parent().mirror.add(water,coast.water)

func lights(coast):
	var glass := StandardMaterial3D.new()
	glass.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glass.albedo_color = Color("ffb45e")
	var panes := MultiMesh.new()
	panes.transform_format = MultiMesh.TRANSFORM_3D
	var pane := BoxMesh.new()
	pane.size = Vector3(.04,.86,1.16)
	panes.mesh = pane
	panes.instance_count = 12
	for i in 12:
		var side := -1. if i%2 else 1.
		panes.set_instance_transform(i,Transform3D(Basis.IDENTITY,Vector3(side*5.3,1.6,19.-(i/2)*7.4-1.3)))
	var windows := MultiMeshInstance3D.new()
	windows.multimesh = panes
	windows.material_override = glass
	windows.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.add_child(windows)
	for i in 5:
		var at := Vector3(.9*sin(i*2.4),4.35,17.2-i*8.6)
		var bulb := MeshInstance3D.new()
		var ball := SphereMesh.new()
		ball.radius = .17
		ball.height = .42
		ball.radial_segments = 10
		ball.rings = 5
		bulb.mesh = ball
		bulb.material_override = glass
		stage.add_child(bulb)
		bulb.position = at
		Glow.light(stage,at,Vector2(2.4,2.4),Color("ffb060"),false)
		var lit: OmniLight3D = coast.lamp(stage,at-Vector3.UP*.5,9.)
		lit.light_energy = 1.9

func hold(v: Vector3) -> Vector3:
	v.y = 0.
	v.z = clampf(v.z,QUAY.z-.6,ENTRY.z+.6)
	for block in solid:
		var away := Vector3(v.x-block.x,0,v.z-block.z)
		if away.length()<block.y:
			v = Vector3(block.x,0,block.z)+(away.normalized() if away.length()>.001 else Vector3.BACK)*block.y
	var edge := 3.1 if v.z<-20.4 else WIDE
	v.x = clampf(v.x,-edge,edge)
	return v
