extends RefCounted

# The hold of Saverna's ship. Three rooms divided by sluices, each with a
# mirror of standing water, then the open belly where the sea is kept: a wall
# of water all round. Lengths in metres around C.
const Coast = preload("res://mare_scena.gd")
const Glow = preload("res://passage.gd")
const Town = preload("res://secca_scena.gd")
const C := Vector3(0,0,-2300)
const ENTRY := Vector3(0,0,43.)
const DOORS := [22.5,3.5,-15.5]
const GLASSES := [Vector3(-3.9,0,25.4),Vector3(3.9,0,6.4),Vector3(-3.9,0,-12.6)]
const HEART := Vector3(0,0,-34.)
const RADIUS := 12.6
const WIDE := 5.7
const HIGH := .78
const ROCKS := [Vector3(0,0,-41.),Vector3(-6.1,0,-30.5),Vector3(6.1,0,-30.5)]
var stage: Node3D
var solid := []
var sluices := []
var mirrors := []
var beacons := []
var bilge: MeshInstance3D
var wall: MeshInstance3D
var veil := ShaderMaterial.new()

# How high one stands: the crates come out of the tide.
static func height(v: Vector3) -> float:
	var top := 0.
	for rock in ROCKS:
		top = maxf(top,HIGH*smoothstep(1.75,1.15,Vector2(v.x-rock.x,v.z-rock.z).length()))
	return top

static func dry(v: Vector3) -> bool:
	return height(v)>HIGH*.5

func hold(v: Vector3,glass: int) -> Vector3:
	v.y = 0.
	var limit := -99.
	for i in 3:
		if not glass&(1<<i):
			limit = DOORS[i]+.8
			break
	v.z = clampf(v.z,limit,ENTRY.z+.6)
	for block in solid:
		var away := Vector3(v.x-block.x,0,v.z-block.z)
		if away.length()<block.y:
			v = Vector3(block.x,0,block.z)+(away.normalized() if away.length()>.001 else Vector3.BACK)*block.y
	var round_ := (v-HEART).slide(Vector3.UP)
	if v.z<-23.:
		v = HEART+round_.limit_length(RADIUS)
	elif round_.length()>RADIUS:
		var side := WIDE
		for z in DOORS:
			if absf(v.z-z)<.9:
				side = 1.45
		v.x = clampf(v.x,-side,side)
	v.y = height(v)
	return v

# The eye stays inside the ship.
func frame(eye: Vector3) -> Vector3:
	var v := eye-C
	v.y = minf(v.y,6.2)
	var round_ := (v-HEART).slide(Vector3.UP)
	if v.z<-22.:
		var y := v.y
		v = HEART+round_.limit_length(15.2)
		v.y = y
	elif round_.length()>15.2:
		v.x = clampf(v.x,-5.6,5.6)
	v.z = minf(v.z,46.5)
	return C+v

func plant(land,coast,_grain: Texture2D):
	stage = Node3D.new()
	stage.name = "HoldStage"
	land.add_child(stage)
	stage.position = C
	stage.visible = false
	body(coast)
	bilge = MeshInstance3D.new()
	var sheet := PlaneMesh.new()
	sheet.size = Vector2(44.,104.)
	sheet.subdivide_width = 10
	sheet.subdivide_depth = 24
	bilge.mesh = sheet
	bilge.material_override = coast.water
	bilge.position = Vector3(0,.035,0)
	bilge.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.add_child(bilge)
	land.mirror.add(bilge,coast.water)
	for i in 3:
		mirrors.append(mirror(coast,GLASSES[i],-1. if GLASSES[i].x>0. else 1.))
		solid.append(Vector3(GLASSES[i].x*1.12,.9,GLASSES[i].z))
		sluices.append(sluice(coast,DOORS[i]))
	sea()
	rocks(coast)
	for i in 6:
		var at := Vector3(4.7 if i%2 else -4.7,3.9,40.-i*9.2)
		if at.z>-18.:
			lantern(coast,at)

func body(coast):
	var rng := RandomNumberGenerator.new()
	rng.seed = 23
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ring := func(k: float) -> Vector3:
		var a := k*PI
		return Vector3(-cos(a)*7.3*(1.-.12*sin(a)),-.4+7.3*pow(sin(a),.8),0)
	for j in 17:
		var z := 47.-j*4.1
		for k in 13:
			# Planks missing near the open belly let its light in.
			if rng.randf()<.03+.3*smoothstep(-8.,-22.,z):
				continue
			var p: Vector3 = ring.call((k+.5)/13.)
			var along: Vector3 = ring.call((k+1.)/13.)-ring.call(k/13.)
			var wet := Color(.62,.66,.64).lerp(Color(1.25,1.3,1.3),smoothstep(1.5,0.,p.y))
			Coast.beam_box(st,p+Vector3(0,0,z),p+Vector3(rng.randf_range(-.05,.05),rng.randf_range(-.05,.05),z-4.12),.08,along.length()*.97,wet*rng.randf_range(.75,1.1),along.normalized())
	for j in 23:
		var z := 46.-j*3.
		var last: Vector3 = ring.call(0.)*.965
		for k in range(1,13):
			var p: Vector3 = ring.call(k/12.)*.965
			Coast.beam_box(st,last+Vector3(0,0,z),p+Vector3(0,0,z),.3,.34,Color(.5,.5,.48),Vector3.BACK)
			last = p
	# Ribs of the open belly, bent outward under the weight of the sea.
	for j in 16:
		var a := TAU*(j+.5)/16.
		if cos(a)>.82:
			continue
		var out := Vector3(sin(a),0,cos(a))
		var last := HEART+out*13.6
		for k in range(1,8):
			var t := k/7.
			var p := HEART+out*(13.6+1.5*sin(t*2.4))+Vector3.UP*t*9.5
			Coast.beam_box(st,last,p,.42,.36,Color(.6,.6,.58),out.cross(Vector3.UP))
			last = p
	for j in 22:
		var a := TAU*j/22.
		if cos(a)>.84 or cos(a+TAU/22.)>.84:
			continue
		for y in [.35,.95]:
			Coast.beam_box(st,HEART+Vector3(sin(a),0,cos(a))*13.4+Vector3.UP*y,HEART+Vector3(sin(a+TAU/22.),0,cos(a+TAU/22.))*13.4+Vector3.UP*y,.12,.55,Color(.8,.8,.78)*rng.randf_range(.7,1.1),Vector3.UP)
	# Mast foot and barrels, left where the water dropped them.
	for spec in [[4.4,38.,.95],[-4.6,33.,.8],[4.7,29.,.7],[-4.6,16.,.95],[4.5,14.4,.7],[4.6,-3.6,.9],[-4.7,-1.,.75]]:
		Town.crate(st,Vector3(spec[0],0,spec[1]),spec[2],rng.randf())
		solid.append(Vector3(spec[0],spec[2]*.75,spec[1]))
	st.generate_normals()
	var node := MeshInstance3D.new()
	node.mesh = st.commit()
	node.material_override = coast.timber
	node.extra_cull_margin = 1.
	stage.add_child(node)

func mirror(coast,at: Vector3,side: float) -> Node3D:
	var root := Node3D.new()
	stage.add_child(root)
	root.position = at+Vector3(-side*.35,0,0)
	root.rotation.y = side*PI/2.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 16:
		var a := TAU*i/16.
		var b := TAU*(i+1)/16.
		Coast.beam_box(st,Vector3(sin(a)*1.12,1.75+cos(a)*1.55,0),Vector3(sin(b)*1.12,1.75+cos(b)*1.55,0),.2,.22,Color(1.3,1.05,.6)*(1. if i%2 else .8),Vector3.BACK)
	Coast.beam_box(st,Vector3(-1.1,.1,0),Vector3(1.1,.1,0),.4,.3,Color(.8,.7,.55))
	st.generate_normals()
	var frame_ := MeshInstance3D.new()
	frame_.mesh = st.commit()
	frame_.material_override = coast.timber
	root.add_child(frame_)
	var glass := MeshInstance3D.new()
	glass.name = "Glass"
	var quad := QuadMesh.new()
	quad.size = Vector2(2.3,3.2)
	glass.mesh = quad
	glass.position = Vector3(0,1.75,.02)
	var surface := ShaderMaterial.new()
	surface.shader = preload("res://glasswater.gdshader")
	glass.material_override = surface
	glass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(glass)
	var shine := OmniLight3D.new()
	shine.name = "Shine"
	root.add_child(shine)
	shine.position = Vector3(0,1.8,1.3)
	shine.light_color = Color("5fe8c8")
	shine.light_energy = 1.7
	shine.omni_range = 6.5
	shine.distance_fade_enabled = true
	shine.distance_fade_begin = 20.
	shine.distance_fade_length = 8.
	return root

# A frame that stands open to the eye, and a grate that does not let through.
func sluice(coast,z: float) -> Node3D:
	var frame_ := SurfaceTool.new()
	frame_.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side in [-1.,1.]:
		for j in 4:
			Coast.beam_box(frame_,Vector3(side*(2.5+j*1.1),-.2,z),Vector3(side*(2.5+j*1.1),1.9-.12*j,z),1.05,.12,Color(.7,.7,.68),Vector3.BACK)
		Coast.beam_box(frame_,Vector3(side*1.85,-.2,z),Vector3(side*1.85,4.4,z),.3,.3,Color(.6,.58,.55))
	Coast.beam_box(frame_,Vector3(-2.3,4.3,z),Vector3(2.3,4.3,z),.3,.3,Color(.6,.58,.55))
	frame_.generate_normals()
	var still := MeshInstance3D.new()
	still.mesh = frame_.commit()
	still.material_override = coast.timber
	stage.add_child(still)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 7:
		Coast.beam_box(st,Vector3(-1.62+i*.54,-.1,0),Vector3(-1.62+i*.54,3.1,0),.1,.1,Color(.55,.5,.46))
	for y in [.5,1.5,2.6]:
		Coast.beam_box(st,Vector3(-1.8,y,.04),Vector3(1.8,y,.04),.13,.1,Color(.55,.5,.46))
	st.generate_normals()
	var grate := MeshInstance3D.new()
	grate.mesh = st.commit()
	grate.material_override = coast.timber
	stage.add_child(grate)
	grate.position.z = z
	return grate

func sea():
	wall = MeshInstance3D.new()
	var tube := CylinderMesh.new()
	tube.top_radius = 17.5
	tube.bottom_radius = 16.2
	tube.height = 15.
	tube.radial_segments = 48
	tube.rings = 6
	tube.cap_bottom = false
	tube.cap_top = false
	wall.mesh = tube
	veil.shader = preload("res://seawall.gdshader")
	veil.set_shader_parameter("heart",C+HEART)
	wall.material_override = veil
	wall.position = HEART+Vector3.UP*7.2
	wall.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.add_child(wall)
	for i in 3:
		var a := TAU*i/3.+PI
		var light := OmniLight3D.new()
		stage.add_child(light)
		light.position = HEART+Vector3(sin(a)*10.5,4.2,cos(a)*10.5)
		light.light_color = Color("4fe0c4")
		light.light_energy = 2.2
		light.omni_range = 15.
		light.distance_fade_enabled = true
		light.distance_fade_begin = 34.
		light.distance_fade_length = 12.

func rocks(coast):
	for rock: Vector3 in ROCKS:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for spec in [[Vector3(-.55,0,-.5),.8,.1],[Vector3(.5,0,-.42),.78,.5],[Vector3(-.4,0,.52),.78,-.3],[Vector3(.56,0,.5),.8,.2]]:
			Town.crate(st,spec[0],spec[1],spec[2])
		Coast.beam_box(st,Vector3(1.25,-.1,-.9),Vector3(1.05,3.2,-.9),.14,.14,Color(.65,.6,.56))
		st.generate_normals()
		var pile := MeshInstance3D.new()
		pile.mesh = st.commit()
		pile.material_override = coast.timber
		stage.add_child(pile)
		pile.position = rock
		var sign_ := Node3D.new()
		stage.add_child(sign_)
		sign_.position = rock
		Glow.light(sign_,Vector3(1.05,3.25,-.9),Vector2(1.7,1.7),Color("ffc060"),false)
		Glow.light(sign_,Vector3(0,.95,0),Vector2(3.,1.1),Color("ffb050"),false)
		sign_.hide()
		beacons.append(sign_)

func lantern(coast,at: Vector3):
	Glow.light(stage,at,Vector2(1.15,1.15),Color("8affd0") if at.z<10. else Color("ffb060"),false)
	var lit: OmniLight3D = coast.lamp(stage,at,8.5)
	if at.z<10.:
		lit.light_color = Color("6fe8c4")
