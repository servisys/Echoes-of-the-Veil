extends Node3D

# The horse, made by art/horse.py. Every leg is solved from where its hoof
# has to be, so the hooves stay on the ground at any speed and slope.
const UPPER := {"fore":Vector2(1.12,-.5),"thigh":Vector2(1.2,.52)}
const KNEE := {"fore":Vector2(.66,-.5),"thigh":Vector2(.68,.79)}
const HOOF := {"fore":Vector2(.2,-.485),"thigh":Vector2(.2,.73)}
# Moment each hoof lands within a stride: fore and hind, left and right.
const WALK := [.25,.75,0.,.5]
const TROT := [.5,0.,0.,.5]
const GALLOP := [.42,.56,0.,.13]
const LEGS := [["fore","knee","fetlock","_l"],["fore","knee","fetlock","_r"],["thigh","hock","heel","_l"],["thigh","hock","heel","_r"]]
# Where a rider sits (the hips), how wide the body is where the legs hang
# (height of the middle, half width, half height), the top of the stirrup
# leathers, the hands, and the rein from the bit along the neck. The points
# belong to the right side and to the resting pose.
const SEAT := Vector3(0,1.85,.02)
const GIRTH := Vector3(1.22,.36,.41)
const LEATHER := Vector3(.2,1.7,-.09)
const HANDS := Vector3(.085,2.02,-.4)
const BIT := Vector3(.075,1.72,-1.6)
const REIN := [Vector3(.17,1.75,-1.01),Vector3(.155,1.83,-.77)]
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
var held := {}
var straps: MultiMeshInstance3D
var irons: MultiMeshInstance3D
var ridden := false
var landed := [false,false,false,false]
var quiet := false

# Bay for riding, dun for the cart.
func build(harness:=false):
	var scene: Node3D = load("res://assets/characters/horse.glb").instantiate()
	add_child(scene)
	skeleton = scene.find_children("*","Skeleton3D",true,false)[0]
	for mesh: MeshInstance3D in scene.find_children("*","MeshInstance3D",true,false):
		parts[String(mesh.name)] = mesh
		mesh.extra_cull_margin = 1.
		# The shadow of the body is enough for what lies against it.
		if mesh.name!="Horse":
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mesh.material_override = coat(harness and mesh.name in ["Horse","Hair"])
	parts.Saddle.visible = not harness
	parts.Harness.visible = harness
	for id in ["Cloth","Loose"]:
		if parts.has(id):
			parts[id].visible = not harness
	for i in skeleton.get_bone_count():
		bones[skeleton.get_bone_name(i)] = i
		frames[skeleton.get_bone_name(i)] = skeleton.get_bone_global_rest(i).basis.orthonormalized()
	pose(.016,0.,0.)
	return self

static func coat(pale: bool) -> ShaderMaterial:
	if not skins.has(pale):
		var m := ShaderMaterial.new()
		m.shader = preload("res://hide.gdshader")
		m.set_shader_parameter("grain",grain())
		if pale:
			m.set_shader_parameter("cast",Color(.93,.95,1.))
		skins[pale] = m
	return skins[pale]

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
	var speed := moved/maxf(dt,.001)
	pace = lerpf(pace,speed,1.-exp(-dt*7.))
	bend = lerpf(bend,clampf(steer*.16,-.34,.34),1.-exp(-dt*6.))
	var going := smoothstep(.1,1.,pace)
	# 0 walk, 1 trot, 2 gallop
	gait = move_toward(gait,smoothstep(2.3,3.8,pace)+smoothstep(6.4,8.8,pace),dt*3.2)
	var trot := clampf(gait,0.,1.)
	var run := clampf(gait-1.,0.,1.)
	var stride := lerpf(lerpf(1.75,2.7,trot),5.4,run)+.12*maxf(0.,pace-10.)
	phase = fposmod(phase+moved/stride,1.)
	var ground := lerpf(lerpf(.62,.46,trot),.27,run)
	var reach := minf(stride*ground*.5,.66)*going
	var lift := lerpf(lerpf(.12,.24,trot),.4,run)*going
	var bob := .012*sin(clock*1.4)*(1.-going)
	bob += going*(1.-run)*lerpf(.016,.05,trot)*cos(TAU*2.*phase+.6)+run*.085*sin(TAU*(phase-.62))-going*.03-run*.05
	var tip := run*.085*sin(TAU*(phase-.42))+going*(1.-run)*(1.-trot)*.012*sin(TAU*2.*phase)
	var roll := going*(1.-run)*.02*sin(TAU*phase)-bend*.32*run
	var trunk := Basis(Vector3.BACK,roll)*pitch(tip)
	skeleton.set_bone_pose_position(bones.hips,Vector3(0,1.36+bob,.52)+Vector3(0,.0,0))
	turn("hips",trunk)
	turn("spine",Basis(Vector3.UP,bend*.18)*pitch(-tip*.25))
	turn("chest",Basis(Vector3.UP,bend*.25)*pitch(-tip*.3))
	# At rest the head comes down to the grass now and then.
	var hungry := (1.-going)*smoothstep(.35,.75,sin(clock*.21-1.1))*float(not quiet and not ridden)
	graze = move_toward(graze,hungry,dt*.45)
	var g := smoothstep(0.,1.,graze)
	var nod := going*(lerpf(.05,.03,trot)*sin(TAU*2.*phase+1.)*(1.-run)+run*.12*sin(TAU*(phase-.3)))
	var glance := (1.-going)*(1.-g)*.22*sin(clock*.37)*sin(clock*.83)
	turn("neck",Basis(Vector3.UP,bend*.6+glance)*pitch(-.05-run*.3-trot*.06*(1.-run)+nod*.6-g*1.12))
	turn("neck2",Basis(Vector3.UP,bend*.6+glance)*pitch(-run*.12+nod*.4-g*.62+.02*sin(clock*1.1)))
	turn("head",Basis(Vector3.UP,bend*.3+glance)*pitch(.05+run*.3-nod+g*.5+.02*sin(clock*1.7)))
	var swish := sin(clock*1.9)*.1+sin(clock*.6)*.09*(1.-going)
	turn("tail",Basis(Vector3.BACK,swish-bend*.5)*pitch(-going*.12-run*.62-.1*run*sin(TAU*phase)))
	turn("tail2",Basis(Vector3.BACK,swish*1.2)*pitch(-run*.42-.16*run*sin(TAU*phase-.8)-.04*going))
	turn("tail3",Basis(Vector3.BACK,swish*1.5)*pitch(run*.16-.2*run*sin(TAU*phase-1.6)))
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
	return carried("spine",SEAT)

# The ankle under the hip, outside the flank, with the knee a little bent.
func foothold(hand: float,hip: Vector3,long: float) -> Vector3:
	var goal := Vector3(0,0,hip.z-.03)
	var down := long*.9
	for i in 3:
		goal.y = hip.y-down
		var off := (goal.y-GIRTH.x)/GIRTH.z
		goal.x = hand*(GIRTH.y*sqrt(maxf(.12,1.-off*off))+.1)
		down = sqrt(maxf(.04,pow(long*.9,2.)-pow(goal.x-hip.x,2.)))
	return goal

func rein(hand: float) -> Vector3:
	return carried("spine",HANDS*Vector3(hand,1,1))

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
		var path := [carried("head",BIT*out),carried("neck2",REIN[0]*out),carried("neck",REIN[1]*out),held[["hand",hand]]]
		for i in 3:
			stretch(n,path[i],path[i+1],Vector2(.006,.018))
			n += 1
		stretch(n,carried("spine",LEATHER*out),ring,Vector2(.008,.032))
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
	var hip: Vector2 = UPPER[id]+Vector2(bob+(-(UPPER[id].y-.52))*sin(tip),0)
	var goal: Vector2 = HOOF[id]+Vector2(at.y,-at.x)
	var a: float = UPPER[id].distance_to(KNEE[id])
	var b: float = KNEE[id].distance_to(HOOF[id])
	var line := goal-hip
	var span := clampf(line.length(),.3,a+b-.004)
	var way := atan2(-line.y,-line.x)
	var one := acos(clampf((a*a+span*span-b*b)/(2.*a*span),-1.,1.))
	var two := acos(clampf((b*b+span*span-a*a)/(2.*b*span),-1.,1.))
	var rest_one := atan2(-(KNEE[id].y-UPPER[id].y),UPPER[id].x-KNEE[id].x)
	var rest_two := atan2(-(HOOF[id].y-KNEE[id].y),KNEE[id].x-HOOF[id].x)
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
	if quiet or not is_inside_tree() or not visible:
		return
	Foley.at(get_parent(),global_position,Foley.ground(global_position),lerpf(-9.,-3.,run)-(2. if i%2 else 0.),.62+.05*i)
