extends Node3D

# What carries a rider: the horse made by art/horse.py and the animals of the
# other origins made by art/mounts.py, all on the same bones. Every leg is
# solved from where its hoof has to be, so the hooves stay on the ground at
# any speed and slope.
#
# Height and depth of the joints; the hips; how much the gait swings the
# trunk; whether it grazes; how the tail hangs. Then what a rider needs: where
# the hips sit, how wide the body is where the legs hang (height of the
# middle, half width, half height), the top of the stirrup leathers, the
# hands, and the rein from the bit along the neck. The points belong to the
# right side and to the resting pose, as art/mounts.py prints them.
const HORSE := {"file":"horse","ready":.21,"hips":Vector2(1.44,.5),"swing":1.,"graze":1.,"tail":1.,
	"fore":[Vector2(1.171,-.498),Vector2(.634,-.474),Vector2(.192,-.489)],"thigh":[Vector2(1.248,.577),Vector2(.706,.874),Vector2(.192,.769)],
	"seat":Vector3(0,1.87,.03),"girth":Vector3(1.31,.34,.36),"leather":Vector3(.26,1.59,-.05),"hands":Vector3(.085,2.04,-.39),
	"bit":Vector3(.095,1.73,-1.435),"rein":[Vector3(.11,1.78,-1.02),Vector3(.16,1.88,-.72)]}
const STAG := {"file":"stag","ready":.38,"hips":Vector2(1.38,.44),"swing":1.1,"graze":.9,"tail":.15,
	"fore":[Vector2(1.06,-.49),Vector2(.56,-.545),Vector2(.15,-.575)],"thigh":[Vector2(1.12,.52),Vector2(.68,.74),Vector2(.15,.69)],
	"seat":Vector3(0,1.79,.03),"girth":Vector3(1.24,.31,.34),"leather":Vector3(.2,1.5,-.05),"hands":Vector3(.085,1.95,-.39),
	"bit":Vector3(.075,1.6,-1.44),"rein":[Vector3(.19,1.66,-1.03),Vector3(.12,1.77,-.73)]}
const RAM := {"file":"ram","hips":Vector2(1.14,.44),"swing":.9,"graze":.75,"tail":.15,
	"fore":[Vector2(.9,-.42),Vector2(.5,-.42),Vector2(.155,-.41)],"thigh":[Vector2(.95,.44),Vector2(.53,.66),Vector2(.155,.6)],
	"seat":Vector3(0,1.65,.02),"girth":Vector3(1.06,.38,.4),"leather":Vector3(.22,1.48,-.1),"hands":Vector3(.085,1.86,-.4),
	"bit":Vector3(.1,1.45,-1.1),"rein":[Vector3(.2,1.56,-.78),Vector3(.15,1.68,-.6)]}
const CAT := {"file":"cat","ready":.5,"hips":Vector2(1.163,.578),"swing":1.5,"graze":0.,"tail":.35,"cat":true,"chin":.42,
	"fore":[Vector2(1.004,-.603),Vector2(.465,-.557),Vector2(.13,-.603)],"thigh":[Vector2(.977,.606),Vector2(.391,.857),Vector2(.13,.745)],
	"seat":Vector3(0,1.67,.03),"girth":Vector3(1.05,.31,.41),"leather":Vector3(.21,1.38,-.05),"hands":Vector3(.085,1.83,-.39),
	"bit":Vector3(.22,1.02,-.79),"rein":[Vector3(.22,1.25,-.72),Vector3(.15,1.5,-.6)]}
const BONES := {"file":"bones","ready":1.,"hips":Vector2(1.472,.6),"swing":1.,"graze":0.,"tail":.8,
	"fore":[Vector2(1.012,-.468),Vector2(.552,-.403),Vector2(.156,-.376)],"thigh":[Vector2(1.38,.784),Vector2(.589,.931),Vector2(.156,.876)],
	"seat":Vector3(0,1.92,.03),"girth":Vector3(1.33,.31,.38),"leather":Vector3(.23,1.63,-.05),"hands":Vector3(.085,2.08,-.39),
	"bit":Vector3(.06,1.73,-1.18),"rein":[Vector3(.08,1.82,-.95),Vector3(.09,1.95,-.68)]}
# One for each origin, in the order of path.gd.
const KINDS := [HORSE,STAG,RAM,CAT,BONES]
# Moment each hoof lands within a stride: fore and hind, left and right.
const WALK := [.25,.75,0.,.5]
const TROT := [.5,0.,0.,.5]
const GALLOP := [.42,.56,0.,.13]
const LEGS := [["fore","knee","fetlock","_l"],["fore","knee","fetlock","_r"],["thigh","hock","heel","_l"],["thigh","hock","heel","_r"]]
const Foley = preload("res://foley.gd")
static var skins := {}
var skeleton: Skeleton3D
var parts := {}
var bones := {}
var frames := {}
var phase := 0.
var gait := 0.
var pace := 0.
var clock := 0.
var bend := 0.
var graze := 0.
var spec := HORSE
var limb := 1.
var held := {}
var straps: MultiMeshInstance3D
var irons: MultiMeshInstance3D
var ridden := false
var landed := [false,false,false,false]
var quiet := false

# Bay for riding, dun for the cart. "coat" is one of the coats of mounts.gd.
func build(harness:=false,kind:=0,coat:={}):
	spec = KINDS[kind]
	limb = spec.fore[0].x/1.12
	var scene: Node3D = load("res://assets/characters/%s.glb"%spec.file).instantiate()
	add_child(scene)
	skeleton = scene.find_children("*","Skeleton3D",true,false)[0]
	for mesh: MeshInstance3D in scene.find_children("*","MeshInstance3D",true,false):
		parts[String(mesh.name)] = mesh
		mesh.extra_cull_margin = 1.
		# The shadow of the body is enough for what lies against it.
		if mesh.name not in ["Horse","Horns"]:
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for id in ["Saddle","Cloth","Loose"]:
		if parts.has(id):
			parts[id].visible = not harness
	if parts.has("Harness"):
		parts.Harness.visible = harness
	dress(harness,coat)
	if parts.has("Armour"):
		# The plates lie where the mane falls.
		parts.Armour.visible = coat.has("armour") and not harness
		parts.Mane.visible = not parts.Armour.visible
	for i in skeleton.get_bone_count():
		bones[skeleton.get_bone_name(i)] = i
		frames[skeleton.get_bone_name(i)] = skeleton.get_bone_global_rest(i).basis.orthonormalized()
	pose(.016,0.,0.)
	return self

# The same shapes in another coat.
func dress(harness: bool,coat: Dictionary):
	for id in parts:
		var mesh: MeshInstance3D = parts[id]
		match id:
			"Horse" when spec.has("ready"):
				mesh.material_override = drawn(spec.file,coat,"body",spec.ready)
			"Armour" when spec.has("ready"):
				mesh.material_override = drawn("tack",{"id":"steel","steel":["22252b","8b919b","eef0f4"]},"steel",.3)
			"Saddle","Loose","Straps","Harness" when spec.has("ready"):
				mesh.material_override = drawn("tack",{},"",0.)
			"Cloth" when spec.has("ready"):
				mesh.material_override = drawn("tack",coat,"cloth",.17)
			"Horse":
				if coat.has("body"):
					mesh.mesh = rested(mesh.mesh)
				mesh.material_override = pelt(spec.file+"Horse"+str(coat.get("id","")),coat,"body") if coat.has("body") else plain(harness)
			"Hair","Mane":
				mesh.material_override = pelt(spec.file+"Hair"+str(coat.get("id","")),coat,"hair") if coat.has("hair") else plain(harness)
			"Horns":
				mesh.material_override = pelt("Horns"+str(coat.get("id","")),coat,"horns") if coat.has("horns") else plain(false)
			"Cloth":
				mesh.material_override = pelt(spec.file+"Cloth"+str(coat.get("id","")),coat,"cloth") if coat.has("cloth") else plain(false)
			"Eyes":
				mesh.material_override = gazing(coat.eyes) if coat.has("eyes") else plain(false)
			"Glow":
				mesh.material_override = burning(coat.get("glow","6fd8ff"),true)
			"Flame":
				mesh.material_override = burning(coat.get("glow","6fd8ff"),false)
			_:
				mesh.material_override = plain(false)

static func plain(pale: bool) -> ShaderMaterial:
	if not skins.has(pale):
		var m := ShaderMaterial.new()
		m.shader = preload("res://hide.gdshader")
		m.set_shader_parameter("grain",grain())
		if pale:
			m.set_shader_parameter("cast",Color(.93,.95,1.))
		skins[pale] = m
	return skins[pale]

# Colour from the pictures that art/ready.py keeps beside the mesh. "usual" is
# how light the picture is on the whole.
static func drawn(file: String,coat: Dictionary,part: String,usual: float) -> ShaderMaterial:
	var id := "drawn"+file+part+str(coat.get("id",""))
	if not skins.has(id):
		var m := ShaderMaterial.new()
		m.shader = preload("res://skin.gdshader")
		m.set_shader_parameter("grain",grain())
		for slot in [["skin",""],["relief","_n"]]:
			var path := "res://assets/materials/mounts/%s%s.webp"%[file,slot[1]]
			if ResourceLoader.exists(path):
				m.set_shader_parameter(slot[0],load(path))
		m.set_shader_parameter("bone",1. if file=="bones" else 0.)
		if file=="tack":
			m.set_shader_parameter("fur",0.)
			m.set_shader_parameter("rough",.5)
		if part=="steel":
			m.set_shader_parameter("rough",.34)
		if coat.has("pattern") and part=="body":
			m.set_shader_parameter("pattern",coat.pattern)
			m.set_shader_parameter("mark",Color(coat.mark))
			m.set_shader_parameter("figure",load("res://assets/materials/coats.webp"))
		if coat.has("cast") and part=="body":
			m.set_shader_parameter("cast",Color(coat.cast))
		if coat.has("sock") and part=="body":
			m.set_shader_parameter("socks",1.)
			m.set_shader_parameter("sock",Color(coat.sock))
		if coat.has("horns") and part=="body":
			m.set_shader_parameter("horned",1.)
			for i in 3:
				m.set_shader_parameter(["horn_deep","horn","horn_bright"][i],Color(coat.horns[i]))
		if coat.has(part):
			m.set_shader_parameter("dyed",1.)
			m.set_shader_parameter("usual",usual)
			var three: Array = coat[part] if coat[part] is Array else [Color(coat[part]).darkened(.6),coat[part],Color(coat[part]).lightened(.35)]
			for i in 3:
				m.set_shader_parameter(["deep","middle","bright"][i],Color(three[i]))
		skins[id] = m
	return skins[id]

# Three colours from dark to light in place of those of the mesh, and a
# pattern: 1 stripes, 2 rosettes, 3 dapples.
static func pelt(id: String,coat: Dictionary,part: String) -> ShaderMaterial:
	if not skins.has(id):
		var m: ShaderMaterial = plain(false).duplicate()
		m.set_shader_parameter("dyed",1. if part!="cloth" else 2.)
		if part=="cloth":
			m.set_shader_parameter("middle",Color(coat.cloth))
		else:
			for i in 3:
				m.set_shader_parameter(["deep","middle","bright"][i],Color(coat[part][i]))
		if id.begins_with("horseHair"):
			m.set_shader_parameter("gain",15.)
		if part=="body" and coat.has("pattern"):
			m.set_shader_parameter("pattern",coat.pattern)
			m.set_shader_parameter("mark",Color(coat.mark))
			m.set_shader_parameter("figure",load("res://assets/materials/coats.webp"))
		skins[id] = m
	return skins[id]

static func gazing(tint: String) -> ShaderMaterial:
	return lit("gaze"+tint,preload("res://gaze.gdshader"),tint)

static func burning(tint: String,within: bool) -> ShaderMaterial:
	var m := lit("fire%s%s"%[tint,within],preload("res://ghostfire.gdshader"),tint)
	m.set_shader_parameter("orb",1. if within else 0.)
	return m

static func lit(id: String,shader: Shader,tint: String) -> ShaderMaterial:
	if not skins.has(id):
		var m := ShaderMaterial.new()
		m.shader = shader
		m.set_shader_parameter("tint",Color(tint))
		skins[id] = m
	return skins[id]

# The pattern must not slide while the legs move: the place of each point at
# rest travels along in the second pair of coordinates.
static var restful := {}
static func rested(mesh: Mesh) -> Mesh:
	if restful.has(mesh):
		return restful[mesh]
	var made := ArrayMesh.new()
	for i in mesh.get_surface_count():
		var arrays := mesh.surface_get_arrays(i)
		var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var side := PackedVector2Array()
		var deep := PackedVector2Array()
		side.resize(points.size())
		deep.resize(points.size())
		for k in points.size():
			side[k] = Vector2(points[k].z,points[k].y)
			deep[k] = Vector2(points[k].x,0)
		arrays[Mesh.ARRAY_TEX_UV] = side
		arrays[Mesh.ARRAY_TEX_UV2] = deep
		made.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	restful[mesh] = made
	return made

static func grain() -> Texture2D:
	if not skins.has("grain"):
		var noise := FastNoiseLite.new()
		noise.seed = 11
		noise.frequency = .045
		noise.fractal_octaves = 4
		var picture := noise.get_seamless_image(128,128)
		picture.generate_mipmaps()
		skins.grain = ImageTexture.create_from_image(picture)
	return skins.grain

# Turn a bone by an amount given in the axes of the animal.
func turn(id: String,by: Basis):
	var frame: Basis = frames[id]
	var i: int = bones[id]
	var up := skeleton.get_bone_parent(i)
	var above: Basis = frames[skeleton.get_bone_name(up)] if up>=0 else Basis.IDENTITY
	skeleton.set_bone_pose_rotation(i,(above.inverse()*by*frame).get_rotation_quaternion())

static func pitch(angle: float) -> Basis:
	return Basis(Vector3.RIGHT,angle)

# Where a hoof is, u after it landed: x ahead of its rest, y above the ground.
static func path(u: float,ground: float,reach: float,lift: float) -> Vector2:
	if u<ground:
		return Vector2(lerpf(reach,-reach,u/ground),0.)
	var t := (u-ground)/(1.-ground)
	return Vector2(lerpf(-reach,reach,smoothstep(.02,.96,t))-.1*reach*sin(TAU*t),lift*pow(sin(PI*pow(t,.82)),1.2))

# moved is the way covered in metres, steer the turn in radians per second.
func pose(dt: float,moved: float,steer: float):
	clock += dt
	# Shorter legs take more steps for the same way.
	var speed := moved/maxf(dt,.001)
	pace = lerpf(pace,speed,1.-exp(-dt*7.))
	bend = lerpf(bend,clampf(steer*.16,-.34,.34),1.-exp(-dt*6.))
	var going := smoothstep(.1,1.,pace)
	# 0 walk, 1 trot, 2 gallop
	gait = move_toward(gait,smoothstep(2.3,3.8,pace)+smoothstep(6.4,8.8,pace),dt*3.2)
	var trot := clampf(gait,0.,1.)
	var run := clampf(gait-1.,0.,1.)
	var stride := (lerpf(lerpf(1.75,2.7,trot),5.4,run)+.12*maxf(0.,pace-10.))*limb
	phase = fposmod(phase+moved/stride,1.)
	var ground := lerpf(lerpf(.62,.46,trot),.27,run)
	var reach := minf(stride*ground*.5,.66*limb)*going
	var lift := lerpf(lerpf(.12,.24,trot),.4,run)*going*limb
	var bob := .012*sin(clock*1.4)*(1.-going)
	bob += going*(1.-run)*lerpf(.016,.05,trot)*cos(TAU*2.*phase+.6)+run*.085*sin(TAU*(phase-.62))-going*.03-run*.05
	var tip := run*.085*sin(TAU*(phase-.42))+going*(1.-run)*(1.-trot)*.012*sin(TAU*2.*phase)
	tip *= spec.swing
	var roll := going*(1.-run)*.02*sin(TAU*phase)-bend*.32*run
	var trunk := Basis(Vector3.BACK,roll)*pitch(tip)
	skeleton.set_bone_pose_position(bones.hips,Vector3(0,spec.hips.x+bob,spec.hips.y))
	turn("hips",trunk)
	# The back of a cat closes and opens with every leap.
	var arch := .16*run*sin(TAU*(phase-.3)) if spec.has("cat") else 0.
	turn("spine",Basis(Vector3.UP,bend*.18)*pitch(-tip*.25+arch))
	turn("chest",Basis(Vector3.UP,bend*.25)*pitch(-tip*.3-arch))
	# At rest the head comes down to the grass now and then.
	var hungry := (1.-going)*smoothstep(.35,.75,sin(clock*.21-1.1))*float(not quiet and not ridden)*signf(spec.graze)
	graze = move_toward(graze,hungry,dt*.45)
	var g: float = smoothstep(0.,1.,graze)*spec.graze
	var nod := going*(lerpf(.05,.03,trot)*sin(TAU*2.*phase+1.)*(1.-run)+run*.12*sin(TAU*(phase-.3)))
	var glance := (1.-going)*(1.-g)*.22*sin(clock*.37)*sin(clock*.83)
	turn("neck",Basis(Vector3.UP,bend*.6+glance)*pitch(-.05-run*.12-trot*.06*(1.-run)+nod*.6-g*1.12))
	var chin: float = spec.get("chin",0.)
	turn("neck2",Basis(Vector3.UP,bend*.6+glance)*pitch(chin*.5-run*.12+nod*.4-g*.62+.02*sin(clock*1.1)))
	turn("head",Basis(Vector3.UP,bend*.3+glance)*pitch(chin*.5+.05+run*.3-nod+g*.5+.02*sin(clock*1.7)))
	var swish := sin(clock*1.9)*.1+sin(clock*.6)*.09*(1.-going)
	if spec.has("cat"):
		# Low and slow at rest, straight behind in the leap.
		var sly := sin(clock*1.1)
		turn("tail",Basis(Vector3.UP,sly*.22-bend*.6)*pitch(-.12*going-.2*run))
		turn("tail2",Basis(Vector3.UP,sin(clock*1.1-.9)*.4-bend*.5)*pitch(.05+.12*run*sin(TAU*phase)))
		turn("tail3",Basis(Vector3.UP,sin(clock*1.1-1.9)*.6)*pitch(-.35-.2*sin(clock*.7)+.3*going))
	else:
		var hangs: float = spec.tail
		turn("tail",Basis(Vector3.BACK,(swish-bend*.5)*hangs)*pitch((-going*.12-run*.62-.1*run*sin(TAU*phase))*hangs))
		turn("tail2",Basis(Vector3.BACK,swish*1.2*hangs)*pitch((-run*.42-.16*run*sin(TAU*phase-.8)-.04*going)*hangs))
		turn("tail3",Basis(Vector3.BACK,swish*1.5*hangs)*pitch((run*.16-.2*run*sin(TAU*phase-1.6))*hangs))
	for i in 4:
		var u := fposmod(phase-lerpf(lerpf(WALK[i],TROT[i],smoothstep(0.,1.,trot)),GALLOP[i],run),1.)
		var at := path(u,ground,reach,lift*(1. if i<2 else .82))
		step(i,at,u,ground,going,bob,tip,run)
		var down := u<ground*.5
		if down and not landed[i] and going>.5:
			knock(i,run)
		landed[i] = down

# ------------------------------------------------------------------- rider

# A point of the resting animal, carried by one of its bones.
func carried(bone: String,at: Vector3) -> Vector3:
	var i: int = bones[bone]
	return skeleton.get_bone_global_pose(i)*(skeleton.get_bone_global_rest(i).affine_inverse()*at)

func place() -> Vector3:
	return carried("spine",spec.seat)

# The ankle under the hip, outside the flank, with the knee a little bent.
func foothold(hand: float,hip: Vector3,long: float) -> Vector3:
	var goal := Vector3(0,0,hip.z-.03)
	var down := long*.9
	for i in 3:
		goal.y = hip.y-down
		var off: float = (goal.y-spec.girth.x)/spec.girth.z
		goal.x = hand*(spec.girth.y*sqrt(maxf(.12,1.-off*off))+.1)
		down = sqrt(maxf(.04,pow(long*.9,2.)-pow(goal.x-hip.x,2.)))
	return goal

func rein(hand: float) -> Vector3:
	return carried("spine",spec.hands*Vector3(hand,1,1))

func hang(hand: float,ball: Vector3):
	held[["foot",hand]] = ball

func take(hand: float,fist: Vector3):
	held[["hand",hand]] = fist
	if hand>0.:
		tackle()

# Reins and stirrups follow whoever sits there: eight stretched straps and two
# irons, two draws in all.
func tackle():
	if not parts.has("Loose"):
		return
	if not straps:
		var bar := BoxMesh.new()
		straps = many(bar,8,Color("2a1810"),0.,.7)
		irons = many(iron(),2,Color("8d8578"),.8,.4)
	var n := 0
	for hand in [-1.,1.]:
		var out := Vector3(hand,1,1)
		var ball: Vector3 = held[["foot",hand]]
		var ring := ball+Vector3(0,.115,0)
		var path := [carried("head",spec.bit*out),carried("neck2",spec.rein[0]*out),carried("neck",spec.rein[1]*out),held[["hand",hand]]]
		for i in 3:
			stretch(n,path[i],path[i+1],Vector2(.006,.018))
			n += 1
		stretch(n,carried("spine",spec.leather*out),ring,Vector2(.008,.032))
		n += 1
		irons.multimesh.set_instance_transform(0 if hand<0. else 1,Transform3D(Basis.IDENTITY,ball+Vector3(0,-.035,0)))
	saddled(true)

func stretch(i: int,a: Vector3,b: Vector3,thick: Vector2):
	var way := b-a
	var y := way.normalized()
	var z := Vector3.RIGHT.cross(y).normalized()
	straps.multimesh.set_instance_transform(i,Transform3D(Basis(y.cross(z)*thick.x,y*(way.length()+.01),z*thick.y),(a+b)*.5))

func saddled(on: bool):
	ridden = on
	if straps:
		straps.visible = on
		irons.visible = on
		parts.Loose.visible = not on

func many(mesh: Mesh,count: int,tint: Color,metal: float,rough: float) -> MultiMeshInstance3D:
	var all := MultiMeshInstance3D.new()
	all.multimesh = MultiMesh.new()
	all.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	all.multimesh.mesh = mesh
	all.multimesh.instance_count = count
	all.custom_aabb = AABB(Vector3(-2,-1,-3),Vector3(4,5,6))
	var m := StandardMaterial3D.new()
	m.albedo_color = tint
	m.metallic = metal
	m.roughness = rough
	all.material_override = m
	all.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(all)
	return all

# The iron, its tread at the origin.
static func iron() -> Mesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ring := [Vector3(0,.15,0),Vector3(-.045,.1,0),Vector3(-.065,0,0),Vector3(.065,0,0),Vector3(.045,.1,0),Vector3(0,.15,0)]
	for i in 5:
		var bar := BoxMesh.new()
		bar.size = Vector3(.013,ring[i].distance_to(ring[i+1])+.01,.045 if i==2 else .016)
		tool.append_from(bar,0,Transform3D(Basis(Quaternion(Vector3.UP,(ring[i+1]-ring[i]).normalized())),(ring[i]+ring[i+1])*.5))
	return tool.commit()

func step(i: int,at: Vector2,u: float,ground: float,going: float,bob: float,tip: float,run: float):
	var id: String = LEGS[i][0]
	var side := 1. if i<2 else -1.
	# The joint rides with the trunk, which tips around the hips.
	var upper: Vector2 = spec[id][0]
	var knee: Vector2 = spec[id][1]
	var hoof: Vector2 = spec[id][2]
	var hip: Vector2 = upper+Vector2(bob-(upper.y-spec.hips.y)*sin(tip),0)
	var goal: Vector2 = hoof+Vector2(at.y,-at.x)
	var a := upper.distance_to(knee)
	var b := knee.distance_to(hoof)
	var line := goal-hip
	var span := clampf(line.length(),.3,a+b-.004)
	var way := atan2(-line.y,-line.x)
	var one := acos(clampf((a*a+span*span-b*b)/(2.*a*span),-1.,1.))
	var two := acos(clampf((b*b+span*span-a*a)/(2.*b*span),-1.,1.))
	var rest_one := atan2(-(knee.y-upper.y),upper.x-knee.x)
	var rest_two := atan2(-(hoof.y-knee.y),knee.x-hoof.x)
	var high := way+one*side-rest_one
	var low := way-two*side-rest_two
	var fold := 0.
	if u>=ground:
		var t := (u-ground)/(1.-ground)
		fold = -sin(PI*pow(t,.7))*(1.15 if i<2 else .9)*going+.25*smoothstep(.75,1.,t)*going
	else:
		fold = -.5*smoothstep(.62,1.,u/ground)*going+.25*going*(1.-smoothstep(0.,.3,u/ground))
	var tail: String = LEGS[i][3]
	# Bones hang from the chest or the hips: take their turn away again.
	turn(id+tail,pitch(high-tip*(.45 if i<2 else 1.)))
	turn(LEGS[i][1]+tail,pitch(low-high))
	turn(LEGS[i][2]+tail,pitch(fold-low))

func knock(i: int,run: float):
	if quiet or spec.has("cat") or not is_inside_tree() or not visible:
		return
	Foley.at(get_parent(),global_position,Foley.ground(global_position),lerpf(-9.,-3.,run)-(2. if i%2 else 0.),.62+.05*i)
