extends Node3D

# Only the visual children move. World coordinates remain authoritative.
const Motion = preload("res://movement.gd")
var rest := {}
# hand is the sweep direction. The weapon stays in the right hand.
var hand := 1
var overhead := false
var recoil := 0.
var outfit := -1
var phase := 0.0
var weight := 0.0
var breathing := 0.0
var cast := 0.0
var previous_echo := 0.0
var sampled := false
var speed := 0.0
var sample_age := 0.0

func _process(dt: float):
	# Only the isolated portrait runs independently of the simulation.
	pose(dt,0.,0.,0.,0.)

func sample(next: Vector3):
	# A snapshot spans 50 ms. Ignore joins, respawns and crypt travel.
	var travel := position.distance_to(next)
	speed = minf(9.6,travel/maxf(.05,sample_age)) if sampled and travel<1.6 else 0.0
	sample_age = 0.0
	sampled = true
	position = next

func network_pose(dt: float,player):
	sample_age += dt
	if sample_age>.14:
		speed = 0.0
	pose(dt,speed*dt,player.strike,player.echo,player.rush,player.get("jump",0.),player.get("roll",0.),smoothstep(6.21,8.2,speed))

func pose(dt: float,travel: float,strike: float,echo: float,rush: float,jump:=0.,roll:=0.,pace:=0.):
	# Remove the last whole-body offset before composing the new local pose.
	for piece in rest:
		if is_instance_valid(piece):
			piece.transform = rest[piece]
	rest.clear()
	if echo>previous_echo+.25:
		cast = .56
	previous_echo = echo
	cast = maxf(0,cast-dt)
	breathing = fmod(breathing+dt*2.35,TAU)
	var moving := clampf(travel/maxf(.001,dt*4.),0,1)
	weight = move_toward(weight,moving,dt*9)
	phase = fmod(phase+minf(travel,dt*9.6)*lerpf(2.65,2.14,pace),TAU)
	var wave := sin(phase)*weight*(1.+.27*pace)
	var sway := .022*wave+.009*sin(breathing*.5)*(1.-weight)
	var breath := .024*sin(breathing)*(1.-weight)
	$Cloak.material_override.set_shader_parameter("speed",weight*(.5+.5*pace))
	var lift := sin(PI*cast/.56)
	var time := 1.-clampf(strike/.4,0,1)
	var swing := smoothstep(.05,.36,time)*(1.-smoothstep(.48,1.,time))
	var wind := sin(PI*minf(1.,time/.29))
	var chop := 1. if overhead else 0.
	var follow := smoothstep(.3,.55,time)*(1.-smoothstep(.55,1.,time))
	var twist := hand*(.48*swing-.32*wind+.2*follow)*(1.-chop*.78)
	recoil = maxf(0,recoil-dt)
	var flinch := sin(PI*recoil/.3)
	var surge := sin(PI*clampf(rush/.26,0,1))
	var heave := .013*sin(breathing)*(1.-weight)-.064*wave*wave-.09*surge-.08*wind-.065*lift
	for piece in [$Armour,$Cloak]:
		piece.position.x = sway
		piece.position.y = heave
		piece.rotation.y = .094*wave+twist+breath
		piece.rotation.z = -.078*flinch+.039*wave+.065*hand*swing
		piece.rotation.x = .15*flinch-.10*swing+.06*lift-.19*pace*weight+chop*(.18*wind-.24*follow)
		piece.position.x += .94*sin(piece.rotation.z)
		piece.position.z = sin(piece.rotation.x)*-.91-.09*flinch-.04*swing
	for side in [-1,1]:
		var leg := get_node("Leg"+str(side)) as Node3D
		var arm := get_node("Arm"+str(side)) as Node3D
		var fold := maxf(0,side*cos(phase))*weight
		leg.position.y = .988+minf(0,heave)
		leg.rotation.y = -side*.092*(1.-weight)
		leg.rotation.x = side*wave*.54+.42*fold+.32*surge
		leg.get_node("Knee").rotation.x = -(.99+.45*pace)*fold-.67*surge
		# Rotate the shoulder sockets with the cuirass through the stroke.
		arm.position.x = .397*side*cos(twist)+sway-.47*sin($Armour.rotation.z)
		arm.position.y = 1.501+heave+.397*side*sin($Armour.rotation.z)
		var drive := 1.42*swing-.39*wind if side==1 else -.32*swing+.31*wind
		if overhead and side==1:
			drive = 1.93*wind+1.51*swing-.56*follow
		arm.rotation.x = -.42*side*wave+1.6*lift+drive-.68*surge
		arm.rotation.y = -.12*wave+twist
		if side==1:
			arm.rotation.y += hand*(.58*follow-.66*wind)*(1.-chop)
		arm.position.z = .04*side*wave-.397*side*sin(twist)-.095*pace*weight
		if side==1:
			arm.position.z -= .085*swing
		arm.rotation.z = side*(.085+breath+.83*lift+.15*weight+.32*wind+.26*swing*(1.-chop))
		arm.get_node("Elbow").rotation.x = .18+breath+.62*weight+.25*lift+.23*swing+.53*pace*weight-.12*side*wave

	if jump>0 or roll>0:
		acrobatic_pose(jump,roll)

func acrobatic_pose(jump: float,roll: float):
	var t := 1.-roll/Motion.ROLL
	var curl := smoothstep(0.,.26,t)*(1.-smoothstep(.72,1.,t))
	var lift := Motion.height(jump)
	var air := lift/1.2
	var pivot := Vector3.UP*.94
	var turn := Basis(Vector3.RIGHT,-TAU*smoothstep(.03,.97,t)) if roll>0 else Basis.IDENTITY
	# Roll over the leading shoulder, with the centre of rotation moving
	# from the pelvis toward the folded chest during inversion.
	var center := pivot+Vector3(0.,.145,-.155)*curl
	var lift_off := sin(PI*smoothstep(.0,.27,t))*.215
	var shoulder := sin(PI*smoothstep(.3,.53,t))*.23
	var landing := smoothstep(.47,.575,t)*(1.-smoothstep(.78,.91,t))
	var offset := Vector3.UP*(lift-.183*curl+lift_off+shoulder-.136*landing)
	for piece in get_children():
		if not piece is Node3D or piece==get_node("Contact") or piece.name=="Light":
			continue
		rest[piece] = piece.transform
		var local: Transform3D = piece.transform
		var id := String(piece.name)
		if id.begins_with("Leg"):
			var lead := 1. if id=="Leg1" else .28
			local.basis = Basis(Vector3.RIGHT,lerpf(piece.rotation.x,1.66,curl)+lead*air)*Basis.from_scale(piece.scale)
			var knee = piece.get_node("Knee")
			rest[knee] = knee.transform
			knee.rotation.x = lerpf(knee.rotation.x,-2.16,curl)-air*(1.15-.45*lead)
		elif id.begins_with("Arm") and id!="Armour":
			var sign_arm := 1. if id=="Arm1" else -1.
			local.basis = Basis(Vector3.RIGHT,lerpf(piece.rotation.x,.94,curl)-air*.72*sign_arm)*Basis(Vector3.BACK,air*.78*sign_arm)*Basis.from_scale(piece.scale)
			var elbow = piece.get_node("Elbow")
			rest[elbow] = elbow.transform
			elbow.rotation.x = lerpf(elbow.rotation.x,1.56,curl)
			local.origin.z -= .34*curl
			local.origin.y -= .22*curl
		elif id=="Armour" or id=="Cloak":
			var bend := Basis(Vector3.RIGHT,-.83*curl-.14*air)
			if id=="Cloak":
				# Gather the loose hem against the back.
				local.origin.y += .54*curl
				local.basis = Basis.from_scale(Vector3(1.,1.-.36*curl,1.))*local.basis
			local.origin = pivot+bend*(local.origin-pivot)
			local.basis = bend*local.basis
		local.origin = pivot+offset+turn*(local.origin-center)
		local.basis = turn*local.basis
		piece.transform = local

func _ready():
	set_process(false)
	var patch := MeshInstance3D.new()
	patch.name = "Contact"
	var plane := PlaneMesh.new()
	plane.size = Vector2(1.86,1.68)
	plane.subdivide_width = 5
	plane.subdivide_depth = 5
	var ink := ShaderMaterial.new()
	ink.shader = preload("res://contact.gdshader")
	plane.material = ink
	patch.mesh = plane
	patch.position.y = .024
	patch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(patch)
