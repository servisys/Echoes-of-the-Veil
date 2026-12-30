extends Node3D

# What carries a rider: the horse and the animals of the other
# origins, made from ready models by art/ready.py, all on the same bones. Every leg is
# solved from where its hoof has to be, so the hooves stay on the ground at
# any speed and slope.
#
# Height and depth of the joints; the hips; how much the gait swings the
# trunk; whether it grazes; how the tail hangs. Then what a rider needs: where
# the hips sit, how wide the body is where the legs hang (height of the
# middle, half width, half height), the top of the stirrup leathers, the
# hands, and the rein from the bit along the neck. The points belong to the
# right side and to the resting pose, as art/ready.py prints them.
# "ready" is how light the picture of the hide is on the whole.
const HORSE := {"file":"horse","ready":.21,"hips":Vector2(1.44,.5),"swing":1.,"graze":1.,"tail":1.,
	"fore":[Vector2(1.171,-.498),Vector2(.634,-.474),Vector2(.192,-.489)],"thigh":[Vector2(1.248,.577),Vector2(.706,.874),Vector2(.192,.769)],
	"seat":Vector3(0,1.87,.03),"girth":Vector3(1.31,.34,.36),"leather":Vector3(.26,1.59,-.05),"hands":Vector3(.085,2.04,-.39),
	"bit":Vector3(.095,1.73,-1.435),"rein":[Vector3(.11,1.78,-1.02),Vector3(.16,1.88,-.72)]}
const STAG := {"file":"stag","ready":.38,"hips":Vector2(1.38,.44),"swing":1.1,"graze":.9,"tail":.15,
	"fore":[Vector2(1.06,-.49),Vector2(.56,-.545),Vector2(.15,-.575)],"thigh":[Vector2(1.12,.52),Vector2(.68,.74),Vector2(.15,.69)],
	"seat":Vector3(0,1.79,.03),"girth":Vector3(1.24,.31,.34),"leather":Vector3(.2,1.5,-.05),"hands":Vector3(.085,1.95,-.39),
	"bit":Vector3(.075,1.6,-1.44),"rein":[Vector3(.19,1.66,-1.03),Vector3(.12,1.77,-.73)]}
const RAM := {"file":"ram","ready":.38,"hips":Vector2(1.214,.544),"swing":.9,"graze":.75,"tail":.15,
	"fore":[Vector2(.92,-.449),Vector2(.46,-.468),Vector2(.138,-.44)],"thigh":[Vector2(1.012,.517),Vector2(.57,.774),Vector2(.147,.664)],
	"seat":Vector3(0,1.69,.03),"girth":Vector3(1.09,.37,.38),"leather":Vector3(.27,1.4,-.05),"hands":Vector3(.085,1.86,-.39),
	"bit":Vector3(.1,1.55,-1.06),"rein":[Vector3(.27,1.6,-.82),Vector3(.24,1.72,-.62)]}
const CAT := {"file":"cat","ready":.5,"hips":Vector2(1.163,.578),"swing":1.5,"graze":0.,"tail":.35,"cat":true,"chin":.42,
	"fore":[Vector2(1.004,-.603),Vector2(.465,-.557),Vector2(.13,-.603)],"thigh":[Vector2(.977,.606),Vector2(.391,.857),Vector2(.13,.745)],
	"seat":Vector3(0,1.67,.03),"girth":Vector3(1.05,.31,.41),"leather":Vector3(.21,1.38,-.05),"hands":Vector3(.085,1.83,-.39),
	"bit":Vector3(.22,1.02,-.79),"rein":[Vector3(.22,1.25,-.72),Vector3(.15,1.5,-.6)]}
const BONES := {"file":"bones","ready":1.,"hips":Vector2(1.472,.6),"swing":1.,"graze":0.,"tail":.8,
	"fore":[Vector2(1.012,-.468),Vector2(.552,-.403),Vector2(.156,-.376)],"thigh":[Vector2(1.38,.784),Vector2(.589,.931),Vector2(.156,.876)],
	"seat":Vector3(0,1.92,.03),"girth":Vector3(1.33,.31,.38),"leather":Vector3(.23,1.63,-.05),"hands":Vector3(.085,2.08,-.39),
	"bit":Vector3(.06,1.73,-1.18),"rein":[Vector3(.08,1.82,-.95),Vector3(.09,1.95,-.68)]}
const WOLF := {"file":"wolf","hips":Vector2(1.321,.466),"ready":.4,"swing":1.4,"graze":0.,"tail":.3,"cat":true,
	"fore":[Vector2(1.023,-.408),Vector2(.484,-.44),Vector2(.121,-.473)],"thigh":[Vector2(1.023,.504),Vector2(.428,.736),Vector2(.121,.699)],
	"seat":Vector3(0,1.68,.03),"girth":Vector3(1.13,.29,.35),"leather":Vector3(.23,1.4,-.05),"hands":Vector3(.085,1.85,-.39),
	"bit":Vector3(.07,1.47,-1.2),"rein":[Vector3(.31,1.54,-.88),Vector3(.3,1.66,-.65)]}
const PONY := {"file":"pony","hips":Vector2(1.188,.514),"ready":.4,"swing":1.,"graze":1.,"tail":.4,
	"fore":[Vector2(.855,-.455),Vector2(.475,-.488),Vector2(.162,-.464)],"thigh":[Vector2(.95,.542),Vector2(.475,.666),Vector2(.162,.628)],
	"seat":Vector3(0,1.56,.03),"girth":Vector3(1,.39,.36),"leather":Vector3(.28,1.28,-.05),"hands":Vector3(.085,1.73,-.39),
	"bit":Vector3(.09,1.25,-1.12),"rein":[Vector3(.15,1.37,-.83),Vector3(.27,1.51,-.62)]}
const BOAR := {"file":"boar","ready":.22,"swing":.9,"graze":.7,"tail":.15,"hips":Vector2(1.2,.34),
	"fore":[Vector2(.78,-.63),Vector2(.42,-.63),Vector2(.13,-.65)],"thigh":[Vector2(.85,.37),Vector2(.42,.59),Vector2(.13,.54)],
	"seat":Vector3(0,1.64,.03),"girth":Vector3(.99,.4,.45),"leather":Vector3(.3,1.36,-.05),"hands":Vector3(.085,1.81,-.39),
	"bit":Vector3(.1,1.24,-1.32),"rein":[Vector3(.25,1.39,-.95),Vector3(.17,1.56,-.69)]}
const BEAR := {"file":"bear","ready":.27,"swing":1.1,"graze":0.,"tail":0.,"cat":true,"hips":Vector2(1.25,.47),
	"fore":[Vector2(.9,-.46),Vector2(.46,-.43),Vector2(.13,-.41)],"thigh":[Vector2(.85,.6),Vector2(.42,.77),Vector2(.13,.82)],
	"seat":Vector3(0,1.71,.03),"girth":Vector3(1.01,.47,.5),"leather":Vector3(.32,1.43,-.05),"hands":Vector3(.085,1.88,-.39),
	"bit":Vector3(.12,1.3,-1.3),"rein":[Vector3(.3,1.46,-.94),Vector3(.1,1.63,-.68)]}
const MOOSE := {"file":"moose","ready":.2,"swing":1.,"graze":.8,"tail":.1,"hips":Vector2(1.33,.343),
	"fore":[Vector2(.95,-.616),Vector2(.532,-.635),Vector2(.152,-.607)],"thigh":[Vector2(.997,.4),Vector2(.589,.666),Vector2(.152,.628)],
	"seat":Vector3(0,1.77,.03),"girth":Vector3(1.2,.39,.37),"leather":Vector3(.25,1.49,-.05),"hands":Vector3(.085,1.94,-.39),
	"bit":Vector3(.1,1.45,-1.35),"rein":[Vector3(.19,1.57,-.97),Vector3(.09,1.72,-.7)]}
const BISON := {"file":"bison","ready":.2,"swing":.8,"graze":.6,"tail":.15,"hips":Vector2(1.188,.333),
	"fore":[Vector2(.807,-.787),Vector2(.427,-.787),Vector2(.133,-.778)],"thigh":[Vector2(.902,.4),Vector2(.494,.628),Vector2(.133,.542)],
	"seat":Vector3(0,1.77,.03),"girth":Vector3(1.07,.48,.5),"leather":Vector3(.29,1.49,-.05),"hands":Vector3(.085,1.94,-.39),
	"bit":Vector3(.12,1.05,-1.6),"rein":[Vector3(.27,1.33,-1.12),Vector3(.36,1.59,-.78)]}
const RHINO := {"file":"rhino","ready":.29,"swing":.7,"graze":.6,"tail":.15,"hips":Vector2(1.14,.428),
	"fore":[Vector2(.76,-.569),Vector2(.418,-.531),Vector2(.133,-.54)],"thigh":[Vector2(.855,.571),Vector2(.399,.761),Vector2(.133,.676)],
	"seat":Vector3(0,1.73,.03),"girth":Vector3(.99,.6,.53),"leather":Vector3(.29,1.45,-.05),"hands":Vector3(.085,1.9,-.39),
	"bit":Vector3(.16,1,-1.42),"rein":[Vector3(.32,1.28,-1.01),Vector3(.29,1.54,-.72)]}
# Horns and tusks keep their own colour under a coat that says nothing of them.
const HORN := {"boar":["2a1c10","b8a684","f0e6cc"],"moose":["1c140e","6a5540","b8a488"],"bison":["0a0807","2e2722","8a7a66"],"rhino":["1a1512","5e5246","a8977e"]}
# One for each origin, in the order of path.gd.
const KINDS := [HORSE,STAG,RAM,CAT,BONES,BOAR,WOLF,PONY,BEAR,MOOSE,BISON,RHINO]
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
		if mesh.name!="Horse":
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
			"Horse":
				mesh.material_override = drawn(spec.file,coat,"body",spec.ready)
			"Armour":
				mesh.material_override = drawn("tack",{"id":"steel","steel":["22252b","8b919b","eef0f4"]},"steel",.3)
			"Saddle","Loose","Straps","Harness":
				mesh.material_override = drawn("tack",{},"",0.)
			"Cloth":
				mesh.material_override = drawn("tack",coat,"cloth",.17)
			"Hair","Mane":
				mesh.material_override = pelt(spec.file+"Hair"+str(coat.get("id","")),coat.hair) if coat.has("hair") else plain(harness)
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
		var horns: Array = coat.get("horns",HORN.get(file,[]) if coat.has("body") else [])
		if horns and part=="body":
			m.set_shader_parameter("horned",1.)
			for i in 3:
				m.set_shader_parameter(["horn_deep","horn","horn_bright"][i],Color(horns[i]))
		if coat.has(part):
			m.set_shader_parameter("dyed",1.)
			m.set_shader_parameter("usual",usual)
			var three: Array = coat[part] if coat[part] is Array else [Color(coat[part]).darkened(.6),coat[part],Color(coat[part]).lightened(.35)]
			for i in 3:
				m.set_shader_parameter(["deep","middle","bright"][i],Color(three[i]))
		skins[id] = m
	return skins[id]

# Hair in three colours from dark to light in place of those of the mesh.
static func pelt(id: String,three: Array) -> ShaderMaterial:
	if not skins.has(id):
		var m: ShaderMaterial = plain(false).duplicate()
		m.set_shader_parameter("dyed",1.)
		m.set_shader_parameter("gain",15.)
		for i in 3:
			m.set_shader_parameter(["deep","middle","bright"][i],Color(three[i]))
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
