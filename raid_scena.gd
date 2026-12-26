extends RefCounted

# The Foundry under the dunes: a small room where a company gets ready, a
# passage with a portcullis, and the round hall where the first bell was cast.
# Built when the company goes in and thrown away when it leaves. Lengths in
# metres around C, the furnace is to the north.
const Hearth = preload("res://hearth.gd")
const Glow = preload("res://passage.gd")
const Torre = preload("res://torre.gd")
const Foley = preload("res://foley.gd")
const C := Vector3(1600,0,-12)
const RADIUS := 15.2
# The passage goes from the hall to the room before it.
const DOOR := 15.4
const PORCH := 19.6
const END := 30.
const HALF := 1.7
const WIDE := 4.6
const ENTRY := Vector3(0,0,28.6)
const START := Vector3(0,0,25.)
# Bells on the ground, the only thing that stops the voice of the great one.
const BELLS := [Vector3(8.2,0,6.6),Vector3(-8.2,0,6.6),Vector3(8.2,0,-6.6),Vector3(-8.2,0,-6.6)]
const GIRTH := 1.95
const SHADE := 13.45
const COVER := 1.8
# The crucible on its chains.
const CRUCIBLE := Vector3(-5.6,0,-12.6)
const DOORS := [Vector3(-14.4,0,0),Vector3(14.4,0,0)]
var stage: Node3D
var gate: Node3D
var great: Node3D
var bells := []
var covers := []
var pit := ShaderMaterial.new()
var lamps := []
var heat := .25

static func within(at: Vector3) -> bool:
	return absf(at.x-C.x)<60. and absf(at.z-C.z)<60.

# The place behind a bell where its voice does not arrive.
static func refuge(i: int) -> Vector3:
	return C+BELLS[i].normalized()*SHADE

static func inside(at: Vector3) -> bool:
	return within(at) and at.z-C.z<DOOR

# Where a step ends. "standing" has a bit for each bell still whole.
static func hold(before: Vector3,target: Vector3,shut: bool,standing: int) -> Vector3:
	var was := before-C
	var v := target-C
	v.y = 0.
	if was.z>DOOR:
		v.z = clampf(v.z,DOOR+.9 if shut else 0.,END)
		if v.z>PORCH:
			v.x = clampf(v.x,-WIDE,WIDE)
		elif was.z>PORCH and absf(v.x)>HALF:
			v.z = PORCH+.01
			v.x = clampf(v.x,-WIDE,WIDE)
		else:
			v.x = clampf(v.x,-HALF,HALF)
	elif shut or v.z<DOOR-1.5 or absf(v.x)>HALF:
		v = v.limit_length(RADIUS)
	for i in BELLS.size():
		if standing&(1<<i):
			var away: Vector3 = (v-BELLS[i]).slide(Vector3.UP)
			if away.length()<GIRTH:
				v = BELLS[i]+(away.normalized() if away.length()>.001 else Vector3.BACK)*GIRTH
	return C+v

# The eye stays between the walls.
static func frame(eye: Vector3,hero: Vector3,standing:=0) -> Vector3:
	var v := eye-C
	var from := hero-C
	if from.z<DOOR:
		v.y = minf(v.y,7.4)
		var flat := v.slide(Vector3.UP).limit_length(15.3)
		if absf(flat.x)<3.8:
			# The arch of the furnace stands out of the wall.
			flat.z = maxf(flat.z,-14.2)
		v = Vector3(flat.x,v.y,flat.z)
		var solid := [[CRUCIBLE,1.7,4.6]]
		for i in BELLS.size():
			if standing&(1<<i):
				solid.append([BELLS[i],1.75,3.7])
		for thing in solid:
			v = past(from+Vector3.UP*1.4,v,thing[0],thing[1],thing[2])
	else:
		v.y = minf(v.y,3.9)
		v.z = minf(v.z,END+.25)
		v.x = clampf(v.x,-WIDE,WIDE) if v.z>PORCH+.4 else clampf(v.x,-HALF,HALF)
	return C+v

# In front of a thing that stands between, or over it when there is no room.
static func past(from: Vector3,eye: Vector3,at: Vector3,wide: float,tall: float) -> Vector3:
	var a := Vector2(from.x-at.x,from.z-at.z)
	var b := Vector2(eye.x-at.x,eye.z-at.z)
	var t := Geometry2D.segment_intersects_circle(a,b,Vector2.ZERO,wide)
	if t<0. or lerpf(from.y,eye.y,t)>tall:
		return eye
	if from.distance_to(eye)*t>=2.6:
		return from.lerp(eye,t-.03)
	return Vector3(eye.x,maxf(eye.y,tall+1.2),eye.z)

func light(at: Vector3,tint: Color,force: float,reach: float):
	var lamp := OmniLight3D.new()
	lamp.light_color = tint
	lamp.light_energy = force
	lamp.omni_range = reach
	lamp.set_meta("force",force)
	stage.add_child(lamp)
	lamp.position = at
	lamps.append(lamp)

func bell(at: Vector3,size: float) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = cast_mesh()
	node.material_override = bronze()
	node.set_meta("apart",true)
	stage.add_child(node)
	node.position = at
	node.scale = Vector3.ONE*size
	return node

static var form: ArrayMesh
static func cast_mesh() -> ArrayMesh:
	if not form:
		form = Torre.bronze_bell()
	return form

static var metal: StandardMaterial3D
static func bronze() -> StandardMaterial3D:
	if not metal:
		metal = Torre.bronze()
	return metal

func build(land):
	stage = Node3D.new()
	stage.name = "Foundry"
	land.add_child(stage)
	stage.position = C
	pit.shader = preload("res://forge_floor.gdshader")
	pit.set_shader_parameter("grain",land.scenery.lit.get_shader_parameter("grain"))
	var ground := MeshInstance3D.new()
	var sheet := PlaneMesh.new()
	sheet.size = Vector2.ONE*36.
	ground.mesh = sheet
	ground.material_override = pit
	ground.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.add_child(ground)
	hall(land)
	furnace(land)
	porch(land)
	great = Node3D.new()
	stage.add_child(great)
	great.position = Vector3(0,8.6,0)
	var body := MeshInstance3D.new()
	body.mesh = cast_mesh()
	body.material_override = bronze()
	body.scale = Vector3.ONE*1.75
	great.add_child(body)
	land.shape(great,Vector3(0,8.4,0),Vector3(.2,6.4,.2),"27232b",1)
	for i in BELLS.size():
		bells.append(bell(BELLS[i]+Vector3.UP*.12,1.))
		for k in 3:
			var a := k*TAU/3.
			land.shape(stage,BELLS[i]+Vector3(sin(a)*1.2,.07,cos(a)*1.2),Vector3(.5,.16,1.3),"342730").rotation.y = a
		covers.append(cover(i))
	light(Vector3(0,3.4,-12.),Color("ff6a24"),5.5,15.)
	light(Vector3(-9.,4.6,3.),Color("ff9a52"),3.2,12.)
	light(Vector3(9.,4.6,3.),Color("ff9a52"),3.2,12.)
	light(Vector3(0,6.2,2.),Color("ffd9b0"),2.6,14.)
	light(Vector3(0,3.2,25.),Color("ffb070"),2.4,9.)
	land.scenery.settle(stage)

# Cold light on the ground behind a bell, shown when it matters.
func cover(i: int) -> Node3D:
	var node := Node3D.new()
	stage.add_child(node)
	node.position = refuge(i)-C
	var ring := MeshInstance3D.new()
	var loop := TorusMesh.new()
	loop.inner_radius = COVER-.13
	loop.outer_radius = COVER
	loop.rings = 40
	loop.ring_segments = 5
	ring.mesh = loop
	var paint := StandardMaterial3D.new()
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.albedo_color = Color("8fe4ff")
	ring.material_override = paint
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ring.position.y = .09
	node.add_child(ring)
	Glow.light(node,Vector3(0,2.2,0),Vector2(3.2,5.4),Color("6fd0ff"),true)
	node.hide()
	return node

func hall(land):
	for i in 22:
		var a := TAU*(i+.5)/22.
		var out := Vector3(sin(a),0,cos(a))
		if out.z>.985:
			continue
		var at := out*16.9
		var wall: MeshInstance3D = land.shape(stage,at+Vector3.UP*5.6,Vector3(4.95,11.4,1.1),"4a4650" if i%2 else "45434f")
		wall.rotation.y = a
		var post := Vector3(sin(a+PI/22.),0,cos(a+PI/22.))*16.1
		land.shape(stage,post+Vector3.UP*5.,Vector3(.85,10.,.85),"3a3036",.8)
		for y in [.35,7.6]:
			land.shape(stage,post+Vector3.UP*y,Vector3(1.25,.5,1.25),"5a5058",1)
		if out.z<-.86:
			continue
		# Moulds and bells that nobody came to take, on their hooks.
		if i%2:
			var size := .3+.09*(i%3)
			bell(out*15.75+Vector3.UP*(4.4+.5*(i%3)),size)
			land.shape(stage,out*15.75+Vector3.UP*(7.6+.2*(i%3)),Vector3(.07,4.4,.07),"27232b",1)
		else:
			land.shape(stage,out*16.2+Vector3.UP*2.6,Vector3(.3,.24,1.).rotated(Vector3.UP,0.),"27232b").rotation.y = a
			Hearth.flame(stage,out*15.8+Vector3.UP*2.7,Vector2(.55,1.),Hearth.WARM,true)
	for i in 10:
		# Beams that hold the roof and the great bell.
		var a := TAU*i/10.
		var beam: MeshInstance3D = land.shape(stage,Vector3(sin(a)*8.4,11.,cos(a)*8.4),Vector3(.55,.6,16.8),"342730")
		beam.rotation.y = a
	land.shape(stage,Vector3(0,12.2,0),Vector3(36.,.6,36.),"17151a",1)
	for q in [-1.,1.]:
		# The two mouths the slag comes out of.
		land.shape(stage,Vector3(q*16.2,1.4,0),Vector3(.5,2.8,2.6),"120b09")
		Hearth.coals(stage,Vector3(q*15.6,.06,0),1.1)
		land.shape(stage,Vector3(q*16.,3.,0),Vector3(.9,.5,3.4),"5a5058")

func furnace(land):
	for i in 4:
		land.shape(stage,Vector3(0,1.+i*2.6,-17.4),Vector3(9.4-i*1.3,2.7,4.8-i*.5),"5e3c33" if i%2 else "4a3230")
	land.shape(stage,Vector3(0,2.1,-15.15),Vector3(4.6,3.9,.5),"0e0807")
	for i in 7:
		var a := PI*(i/6.-.5)
		var block: MeshInstance3D = land.shape(stage,Vector3(sin(a)*2.75,2.2+cos(a)*2.3,-14.95),Vector3(1.05,.75,.7),"5a5058")
		block.rotation.z = -a
	for q in [-1.,1.]:
		land.shape(stage,Vector3(q*2.75,1.,-14.95),Vector3(.8,2.3,.7),"5a5058")
	Hearth.coals(stage,Vector3(0,.35,-14.3),2.)
	for i in 3:
		Hearth.flame(stage,Vector3(-1.4+i*1.4,.4,-14.5-.2*(i%2)),Vector2(1.9,3.+.7*(i%2)))
	# The crucible on its chains, beside the fire.
	land.shape(stage,Vector3(-5.6,3.4,-12.6),Vector3(2.2,2.,2.2),"3a3036",.86).rotation.x = PI
	Hearth.coals(stage,Vector3(-5.6,4.42,-12.6),1.02)
	for i in 3:
		var a := TAU*i/3.
		land.shape(stage,Vector3(-5.6+sin(a)*.95,7.6,-12.6+cos(a)*.95),Vector3(.07,6.4,.07),"27232b",1)
	# The anvil, and what he was making.
	land.shape(stage,Vector3(5.4,.5,-12.),Vector3(1.,1.,.8),"342730")
	land.shape(stage,Vector3(5.4,1.15,-12.),Vector3(1.9,.4,.7),"27232b")

func porch(land):
	land.shape(stage,Vector3(0,-.21,24.),Vector3(11.,.4,18.),"4a4650")
	for q in [-1.,1.]:
		land.shape(stage,Vector3(q*2.35,2.2,17.6),Vector3(1.,4.6,4.4),"45434f")
		land.shape(stage,Vector3(q*5.6,2.4,25.),Vector3(1.,5.,12.),"4a4650")
		land.shape(stage,Vector3(q*3.7,2.4,19.4),Vector3(3.2,5.,1.),"45434f")
		land.shape(stage,Vector3(q*4.4,.3,24.),Vector3(.8,.55,4.6),"342730")
		bell(Vector3(q*4.3,.06,28.4),.42)
	land.shape(stage,Vector3(0,2.4,31.3),Vector3(12.,5.,1.),"4a4650")
	land.shape(stage,Vector3(0,1.5,30.75),Vector3(2.4,3.,.2),"120b09")
	land.shape(stage,Vector3(0,4.9,24.),Vector3(12.,.5,17.),"17151a")
	land.shape(stage,Vector3(0,4.3,16.4),Vector3(6.,1.,2.),"45434f")
	Hearth.bed(land,stage,Vector3(0,0,22.),.42,1.1)
	gate = Node3D.new()
	stage.add_child(gate)
	gate.position = Vector3(0,0,15.9)
	for i in 7:
		land.shape(gate,Vector3((i-3)*.52,2.1,0),Vector3(.12,4.2,.12),"27232b",1)
	for y in [.7,1.9,3.1]:
		land.shape(gate,Vector3(0,y,0),Vector3(3.6,.12,.14),"27232b")
	land.scenery.settle(gate,false)

# "fire" is how hot the hall should be, "shut" whether the company is closed in.
func tick(time: float,dt: float,fire: float,shut: bool,ringing: float,threat: bool,standing: int):
	heat = move_toward(heat,fire,dt*.35)
	pit.set_shader_parameter("heat",heat)
	gate.position.y = move_toward(gate.position.y,0. if shut else 3.9,dt*(9. if shut else 2.5))
	great.rotation.z = ringing*.16*sin(time*3.4)
	for i in lamps.size():
		lamps[i].light_energy = lamps[i].get_meta("force")*(.8+.35*heat+.06*sin(time*7.+i*2.)+.04*sin(time*13.+i))
	for i in covers.size():
		covers[i].visible = threat and bool(standing&(1<<i))

func shatter(g,i: int):
	bells[i].hide()
	Foley.at(g.land,C+BELLS[i],"crush",3.,.6)
	Foley.at(g.land,C+BELLS[i],"bell",0.,.7)
	for j in 6:
		var a := TAU*j/6.
		g.heft.spray(g.land,C+BELLS[i]+Vector3.UP*(.5+.4*(j%3)),Vector3(sin(a),.5,cos(a)),Color("ffb45e"),true)

func mend():
	for node in bells:
		node.show()

func free_():
	if stage:
		stage.queue_free()
	stage = null
	gate = null
	great = null
	bells.clear()
	covers.clear()
	lamps.clear()
