extends Node3D

# Only the visual children move. World coordinates remain authoritative.
var hand := 1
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

func sample(next: Vector3):
	# A snapshot spans 50 ms. Ignore joins, respawns and crypt travel.
	var travel := position.distance_to(next)
	speed = minf(6.21,travel/maxf(.05,sample_age)) if sampled and travel<1.6 else 0.0
	sample_age = 0.0
	sampled = true
	position = next

func network_pose(dt: float,player):
	sample_age += dt
	if sample_age>.14:
		speed = 0.0
	pose(dt,speed*dt,player.strike,player.echo,player.rush)

func pose(dt: float,travel: float,strike: float,echo: float,rush: float):
	if echo>previous_echo+.25:
		cast = .56
	previous_echo = echo
	cast = maxf(0,cast-dt)
	breathing = fmod(breathing+dt*2.35,TAU)
	var moving := clampf(travel/maxf(.001,dt*4.),0,1)
	weight = move_toward(weight,moving,dt*9)
	phase = fmod(phase+minf(travel,dt*6.21)*2.65,TAU)
	var wave := sin(phase)*weight
	var lift := sin(PI*cast/.56)
	var time := 1.-clampf(strike/.4,0,1)
	var swing := smoothstep(.05,.36,time)*(1.-smoothstep(.48,1.,time))
	var wind := sin(PI*minf(1.,time/.29))
	recoil = maxf(0,recoil-dt)
	var flinch := sin(PI*recoil/.3)
	var surge := sin(PI*clampf(rush/.26,0,1))
	var heave := .013*sin(breathing)*(1.-weight)-.064*wave*wave-.09*surge-.08*wind-.065*lift
	for piece in [$Armour,$Cloak]:
		piece.position.y = heave
		piece.rotation.y = .094*wave+hand*(.48*swing-.32*wind)
		piece.rotation.x = .15*flinch-.10*swing+.06*lift
		piece.position.z = -.09*flinch-.04*swing
	for side in [-1,1]:
		var leg := get_node("Leg"+str(side)) as Node3D
		var arm := get_node("Arm"+str(side)) as Node3D
		var fold := maxf(0,side*cos(phase))*weight
		leg.position.y = .925+minf(0,heave)
		leg.rotation.x = side*wave*.54+.42*fold+.32*surge
		leg.get_node("Knee").rotation.x = -.99*fold-.67*surge
		arm.position.y = 1.409+heave
		arm.rotation.x = -.42*side*wave+1.6*lift+(1.46*swing-.56*wind if side==hand else -.41*swing)-.68*surge
		arm.rotation.y = side*(.47*swing if side==hand else .0)
		arm.position.z = -.26*swing if side==hand else .07*swing
		arm.rotation.z = side*(.03+.83*lift+.15*weight+.32*wind)
		arm.get_node("Elbow").rotation.x = .13+.62*weight+.25*lift+.23*swing

func _ready():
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
