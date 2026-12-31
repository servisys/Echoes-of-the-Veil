extends Node3D

# Only the visual children move. World coordinates remain authoritative.
const Motion = preload("res://movement.gd")
var rest := {}
# hand is the sweep direction. The weapon stays in the right hand.
var hand := 1
var overhead := false
var recoil := 0.
var brace := 0.
var outfit := -1
var phase := 0.0
var weight := 0.0
var breathing := 0.0
var cast := 0.0
var previous_echo := 0.0
var sampled := false
var speed := 0.0
var sample_age := 0.0
var balance := 0.
var last_yaw := 0.
var bank := 0.
var threatened := false
var stance := 0.
# Optional skinned character drawn over this rig.
var look: Node3D

# Plant the lead foot ahead of the rear foot and solve both knees as the
# pelvis loads the swing. Only the visual rig moves relative to the hitbox.
func guard_leg(leg: Node3D,side: int,blend: float,sink: float,shift: float):
	var knee := leg.get_node("Knee") as Node3D
	var ankle := knee.get_node("Ankle") as Node3D
	var forward := -side*.146-shift
	var down := .784-sink/1.07
	var flex := acos(clampf((forward*forward+down*down-.47*.47-.314*.314)/(2.*.47*.314),-1.,1.))
	var hip := atan2(forward,down)+atan2(.314*sin(flex),.47+.314*cos(flex))
	leg.position.y -= sink*blend
	leg.position.z = -shift*blend
	leg.rotation.x += hip*blend
	knee.rotation.x -= flex*blend
	ankle.rotation.x += (flex-hip)*blend

# Solve the thigh and shin in the sagittal plane, in unscaled mesh units.
# During stance the ankle moves backward by exactly the distance travelled.
func step_leg(leg: Node3D,side: int,pace: float,drop: float,surge: float):
	var knee := leg.get_node("Knee") as Node3D
	var ankle := knee.get_node("Ankle") as Node3D
	var angle := wrapf(phase-(PI if side==1 else 0.),-PI,PI)
	var rate := lerpf(2.65,2.14,pace)*1.07
	var contact := lerpf(.92,.79,pace)
	var forward := -angle/rate
	var height := 0.
	var toe := 0.
	if absf(angle)>contact:
		var t := fposmod(angle-contact,TAU)/(TAU-2.*contact)
		var arc := sin(PI*t)
		forward = lerpf(-contact/rate,contact/rate,smoothstep(.04,.94,t))-.077*sin(TAU*t)
		height = arc*(.24+.13*pace+.068*sin(TAU*t))
		toe = arc*(-.52-.31*pace+.72*smoothstep(.28,.8,t))
	var down := .784+drop/1.07-height
	var bend := acos(clampf((forward*forward+down*down-.47*.47-.314*.314)/(2.*.47*.314),-1.,1.))
	var thigh := atan2(forward,down)+atan2(.314*sin(bend),.47+.314*cos(bend))
	leg.rotation.x = thigh*weight+.32*surge
	knee.rotation.x = -bend*weight-.67*surge
	ankle.rotation.x = (toe-thigh+bend)*weight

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
	breathing = fmod(breathing+dt*1.93,TAU*100.)
	var turn := angle_difference(last_yaw,rotation.y)
	last_yaw = rotation.y
	bank = lerpf(bank,clampf(turn/maxf(dt,.001),-5.,5.)*.028,1.-exp(-dt*9.))
	var moving := clampf(travel/maxf(.001,dt*4.),0,1)
	weight = move_toward(weight,moving,dt*9)
	phase = fmod(phase+minf(travel,dt*9.6)*lerpf(2.65,2.14,pace),TAU)
	var wave := sin(phase)*weight*(1.+.27*pace)
	var idle := (1.-weight)*(1.-smoothstep(.0,.08,strike))
	balance = sin(breathing*.47)*.032*idle
	var sway := -.036*cos(phase)*weight+balance
	var breath := (.033*sin(breathing)+.011*sin(breathing*2.))*idle
	$Cloak.material_override.set_shader_parameter("speed",weight*(.5+.5*pace))
	var lift := sin(PI*cast/.56)
	var time := 1.-clampf(strike/.4,0,1)
	var swing := smoothstep(.05,.36,time)*(1.-smoothstep(.48,1.,time))
	var wind := sin(PI*minf(1.,time/.29))
	var chop := 1. if overhead else 0.
	var follow := smoothstep(.3,.55,time)*(1.-smoothstep(.55,1.,time))
	var twist := hand*(.48*swing-.32*wind+.2*follow)*(1.-chop*.78)
	recoil = maxf(0,recoil-dt)
	brace = maxf(0.,brace-dt)
	var block := smoothstep(.0,.21,brace)
	var flinch := sin(PI*recoil/.3)
	var surge := sin(PI*clampf(rush/.26,0,1))
	var flight := pow(absf(sin(phase)),6.)
	var drop := lerpf(-.111,.007+.037*pace,flight)
	var heave := .011*sin(breathing)*idle+drop*weight-.09*surge-.08*wind-.065*lift
	stance = move_toward(stance,1. if threatened else 0.,dt*(4. if threatened else 2.4))
	var ready := smoothstep(0.,1.,stance)*(1.-weight)*(1.-surge) if jump<=0. and roll<=0. else 0.
	var sink := .062+.012*sin(breathing*1.6)+.041*block+.032*follow
	var shift := .075*swing-.041*wind-.049*flinch
	var poise := ready*(1.-maxf(lift,maxf(swing,wind)))
	heave -= sink*ready
	twist += (.19+.038*sin(breathing*1.4))*poise
	for piece in [$Armour,$Cloak]:
		piece.position.x = sway
		piece.position.y = heave
		piece.rotation.y = .135*sin(phase-.22)*weight+twist+breath+.7*balance
		piece.rotation.z = -.078*flinch+.044*wave+.065*hand*swing+bank*weight-.55*balance
		piece.rotation.x = .15*flinch-.10*swing+.06*lift-(.073+.135*pace)*weight+chop*(.18*wind-.24*follow)+breath*.35
		piece.rotation.x -= .09*ready
		piece.position.x += .94*sin(piece.rotation.z)
		piece.position.z = sin(piece.rotation.x)*-.91-.09*flinch-.04*swing
		piece.position.z -= shift*ready
	for side in [-1,1]:
		var leg := get_node("Leg"+str(side)) as Node3D
		var arm := get_node("Arm"+str(side)) as Node3D
		leg.position.y = .988+drop*weight
		leg.position.x = .158*side+sway*.52
		leg.rotation.z = -sway*.52
		leg.rotation.y = -side*.092*(1.-weight)
		step_leg(leg,side,pace,drop,surge)
		leg.position.z = 0.
		if ready>0.:
			guard_leg(leg,side,ready,sink,shift)
		# Rotate the shoulder sockets with the cuirass through the stroke.
		arm.position.x = .397*side*cos(twist)+sway-.47*sin($Armour.rotation.z)
		arm.position.y = 1.501+heave+.397*side*sin($Armour.rotation.z)
		var drive := 1.42*swing-.39*wind if side==1 else -.32*swing+.31*wind
		if overhead and side==1:
			drive = 1.93*wind+1.51*swing-.56*follow
		var pump := sin(phase-.19)*weight*(.53+.18*pace)
		arm.rotation.x = -side*pump+1.6*lift+drive-.68*surge-.12*weight+idle*(.045*sin(breathing-.44*side)-.06)
		arm.rotation.y = -.12*wave+twist
		if side==1:
			arm.rotation.y += hand*(.58*follow-.66*wind)*(1.-chop)
		arm.position.z = -.397*side*sin($Armour.rotation.y)-(.043+.071*pace)*weight
		if side==1:
			arm.position.z -= .085*swing
		arm.rotation.z = side*(.085+breath+.83*lift+.15*weight+.32*wind+.26*swing*(1.-chop))
		arm.get_node("Elbow").rotation.x = .24+.052*side*idle+breath+.6*weight+.25*lift+.23*swing+.44*pace*weight-.23*side*sin(phase-.43)*weight
		arm.position.z -= shift*ready
		arm.rotation.x += (.39 if side==1 else .27)*poise
		arm.rotation.y += side*.28*poise
		arm.rotation.z += side*.16*poise
		arm.get_node("Elbow").rotation.x += (.87 if side==1 else .62)*poise
		if block>0.:
			arm.rotation.x = lerpf(arm.rotation.x,.75,block)
			arm.rotation.y = side*.59*block
			arm.rotation.z = side*.14*block
			var elbow := arm.get_node("Elbow") as Node3D
			elbow.rotation.x = lerpf(elbow.rotation.x,1.49,block)

	if jump>0 or roll>0:
		acrobatic_pose(jump,roll)
	if look:
		look.follow(self,dt,travel,strike,jump,roll,pace)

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
			var ankle = knee.get_node("Ankle")
			rest[ankle] = ankle.transform
			ankle.rotation.x = lerpf(ankle.rotation.x,-.17,maxf(air,curl))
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
	# A figure copied from another brings its patch along: with two of them the
	# people stood on a black hole.
	if has_node("Contact"):
		return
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
