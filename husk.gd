extends RefCounted

# Common enemies of the grave road. They answer to the same questions as a
# guardian, so target, parry, dodge and danger marker need no special case.
const Look = preload("res://champion.gd")
enum {HUSK,MOURNER,DIGGER,THIEF}
const TITLES := ["Svuotato","Prefica senza voce","Becchino","Ladro di volti"]
const LIFE := [130,95,1250,720]
const HARM := [13,15,24,18]
const SPEED := [2.9,2.2,2.6,4.1]
# Distance at which the figure starts to prepare a blow.
const REACH := [1.95,8.,2.9,2.6]
const NOTICE := 9.5
const LEASH := 19.
var key: int
var kind: int
var actor: Node3D
var post := Vector3.ZERO
var title: String
var vital: int
var harm: int
var warning := MeshInstance3D.new()
var paint := ShaderMaterial.new()
var wait := .15
var break_wait := 0.
var root := 0.
var wind := 0.
var duration := 1.
var radius := 0.
var inner := 0.
var center := Vector3.ZERO
var cut := Vector2.RIGHT
var fan := false
var sequence := 0
var alert := false
var called := false
var idle := 0.
# Guardians use these to select their own rules.
var underworld := false
var collector = null
var vesper = null

func _init(land,id: int,role: int,place: Vector3,seed_value: int):
	key = id
	kind = role
	post = place
	title = TITLES[kind]
	vital = LIFE[kind]
	harm = HARM[kind]
	idle = seed_value*1.7
	actor = land.figure(place,"3a3634","ff554d")
	var look
	match kind:
		HUSK:
			look = Look.attach(actor,"husk",[Color.WHITE,Color(.86,.8,.74),Color(.72,.76,.84)][seed_value%3])
			look.scale = Vector3.ONE*(1.02+.05*(seed_value%3))
			if seed_value%3==1:
				look.arm("Spade")
		MOURNER:
			look = Look.attach(actor,"rune",Color(.62,.6,.62),"d8e8ff")
			look.scale = Vector3.ONE*1.03
		DIGGER:
			look = Look.attach(actor,"grave")
			look.scale = Vector3.ONE*1.06
			actor.scale *= 1.32
		THIEF:
			look = Look.attach(actor,"husk",Color(.62,.5,.5))
			look.scale = Vector3.ONE*1.12
			preload("res://senzavolto.gd").wax(look,false).material_override.albedo_color = Color("d59a78")
	actor.look = look
	actor.rotation.y = fmod(seed_value*2.4,TAU)
	paint.shader = preload("res://omen.gdshader")
	warning.mesh = PlaneMesh.new()
	warning.material_override = paint
	warning.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	actor.add_child(warning)
	warning.top_level = true
	warning.basis = Basis.IDENTITY
	warning.hide()

func stagger():
	wind = 0.
	actor.look.casting = -1.
	warning.hide()
	wait = maxf(wait,.85)
	root = maxf(root,.45)

# The burnt ground has no tall grass to flatten.
func clear_ground(_active: bool):
	pass

func contains(point: Vector3) -> bool:
	var v := Vector2(point.x-center.x,point.z-center.z)
	if v.length()<inner or v.length()>radius:
		return false
	return not fan or v.length()<.001 or cut.dot(v.normalized())>=.38

func perfect_window(point: Vector3) -> bool:
	return root<=0. and wind>0. and wind<=.24 and contains(point)

func cue() -> String:
	if inner>0.:
		return "Terra smossa • Entra al centro o salta"
	if fan:
		return "Falciata • Passa alle spalle"
	return "Lamento • Esci dal cerchio" if kind==MOURNER else "Vangata • Esci dal cerchio"

func prepare(target: Vector3):
	center = actor.position
	inner = 0.
	fan = kind==HUSK
	radius = 2.55
	duration = .74
	match kind:
		MOURNER:
			center = target
			radius = 1.75
			duration = 1.3
		DIGGER:
			sequence = sequence%3+1
			fan = sequence==1
			radius = 4.2
			duration = 1.02
			if sequence==2:
				center = target
				radius = 2.3
				duration = .95
			elif sequence==3:
				inner = 2.2
				radius = 6.6
				duration = 1.4
		THIEF:
			# Three blows in a row, then a long breath.
			sequence = sequence%3+1
			fan = sequence==1
			radius = 3.3
			duration = .66
			if sequence==2:
				center = target
				radius = 2.
				duration = .62
			elif sequence==3:
				inner = 1.7
				radius = 5.2
				duration = 1.1
	cut = Vector2(target.x-actor.position.x,target.z-actor.position.z).normalized()
	if cut==Vector2.ZERO:
		cut = Vector2.RIGHT
	wind = duration
	paint.set_shader_parameter("pattern",5 if fan else (2 if inner>0. else (1 if kind==MOURNER else 0)))
	paint.set_shader_parameter("axis",cut)
	paint.set_shader_parameter("threshold",.38)
	paint.set_shader_parameter("hollow",inner/radius)
	paint.set_shader_parameter("progress",0.)
	paint.set_shader_parameter("perfect",false)
	paint.set_shader_parameter("frozen",false)
	warning.position = center+Vector3.UP*.075
	warning.scale = Vector3(radius,1.,radius)
	warning.show()

func face(point: Vector3,dt: float):
	var way := point-actor.position
	if way.length_squared()>.0001:
		actor.rotation.y = rotate_toward(actor.rotation.y,atan2(-way.x,-way.z),dt*9.)

# True on the frame a blow lands on the player.
func tick(g,dt: float) -> bool:
	var gap: float = actor.position.distance_to(g.hero.position)
	actor.visible = gap<46.
	actor.threatened = alert
	break_wait = maxf(0.,break_wait-dt)
	if root>0.:
		var paused := minf(root,dt)
		root -= paused
		dt -= paused
		paint.set_shader_parameter("frozen",root>0.)
		if dt<=0.:
			actor.look.follow(actor,paused,0.,0.,0.,0.,0.)
			actor.recoil = maxf(0.,actor.recoil-paused)
			return false
	wait -= dt
	if wind>0.:
		wind = maxf(0.,wind-dt)
		var progress := 1.-wind/duration
		actor.look.sweeping = fan
		actor.look.casting = progress if wind>0. else -1.
		paint.set_shader_parameter("progress",progress)
		paint.set_shader_parameter("perfect",wind>0. and wind<=.24)
		actor.pose(dt,0.,0.,0.,0.)
		if wind>0.:
			return false
		warning.hide()
		wait = (1.2 if kind!=DIGGER else (.55 if called else .95))+.5*absf(sin(idle+actor.position.x))
		if kind==THIEF:
			wait = .18 if sequence<3 else 1.9
		if kind==DIGGER and not fan:
			g.impact.sparks(g.land,center,Color("cfe4ff"))
		return contains(g.hero.position)
	if not alert:
		alert = gap<NOTICE and actor.position.distance_to(post)<LEASH
	elif actor.position.distance_to(post)>LEASH or gap>NOTICE*2.:
		# Too far from the grave: walk back and forget the wounds.
		alert = false
		g.remaining[key] = vital
	var before := actor.position
	var goal := actor.position
	var speed: float = SPEED[kind]
	if alert:
		face(g.hero.position,dt)
		if gap<=REACH[kind]:
			if wait<=0.:
				prepare(g.hero.position)
			elif kind==MOURNER and gap<4.:
				goal = actor.position+g.hero.position.direction_to(actor.position)*3.
		else:
			goal = g.hero.position
	else:
		# Wander slowly around the grave.
		idle += dt
		goal = post+Vector3(sin(idle*.31),0,cos(idle*.23))*1.9
		speed = .8
		if actor.position.distance_to(post)>4.:
			speed = 3.4
	var step := (goal-actor.position).slide(Vector3.UP)
	if step.length()>(.12 if not alert else .05):
		actor.position = g.land.walkable(actor.position,actor.position+step.limit_length(speed*dt))
		if not alert:
			face(goal,dt*.5)
	# Bodies do not share the same spot.
	for foe in g.foes.values():
		if foe==self or not foe.actor.visible:
			continue
		var away: Vector3 = (actor.position-foe.actor.position).slide(Vector3.UP)
		if away.length()<1.15 and away.length()>.001:
			actor.position = g.land.walkable(actor.position,actor.position+away.normalized()*dt*1.6)
	if actor.visible:
		actor.pose(dt,before.distance_to(actor.position),0.,0.,0.)
	return false
