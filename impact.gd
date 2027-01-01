extends RefCounted

const Foley = preload("res://foley.gd")
const COLORS = ["64e6ff","ae88ff","ff7096","63ffac","ffe37f","91ffce"]
var sigils := preload("res://echo_sigil.gd").new()
var ribbons := {}
var waves := []
const CRACKS = preload("res://assets/materials/cracks.png")
var field: ArrayMesh
var lit := false
const CONTACT := .13
const EXPANSION := .48
const LIFT := .09

# The weapon through the air, a blow taken, the Echo let go. Only recordings:
# what a weapon does to a body is heard from heft.gd and gore.gd.
func play(parent,kind,pitch:=1.):
	if kind==0:
		Foley.play(parent,"swing",-3.,pitch)
	elif kind==1:
		Foley.play(parent,"blow_body",-2.,pitch)
	else:
		# Each class has its own depth.
		Foley.play(parent,"surge",-2.,[1.,.92,1.08,.86,1.14,.8][(kind-2)%6]*pitch,.03)

func ribbon(echo: bool,side: int) -> ArrayMesh:
	var key := 0 if echo else side
	if ribbons.has(key):
		return ribbons[key]
	var mesh := SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	var steps := 96 if echo else 64
	for i in steps:
		for corner in [Vector2.ZERO,Vector2.RIGHT,Vector2.DOWN,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN]:
			var t: float = (i+corner.x)/steps
			var angle := t*TAU if echo else (1.22-2.44*t)*side
			var width: float = corner.y-.5
			var p := Vector3(sin(angle),0,-cos(angle))
			if echo:
				p.y = width*.82
			else:
				p *= 1.+width*.23
				p.y = .36-.69*t+width*.29
			mesh.set_uv(Vector2(t,corner.y))
			mesh.add_vertex(p)
	ribbons[key] = mesh.commit()
	if echo:
		# The shader raises the curtain, so its box is set by hand.
		ribbons[key].custom_aabb = AABB(Vector3(-1,-.1,-1),Vector3(2,2.,2))
	return ribbons[key]

func extent(age: float,radius: float) -> float:
	var t := clampf((age-LIFT)/EXPANSION,0.,1.)
	return lerpf(.3,radius,t*(2.-t))

# The ground of an Echo: one square with 56 motes, drawn in a single call.
func plain() -> ArrayMesh:
	if field:
		return field
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 57:
		for corner in [Vector2(-1,-1),Vector2(1,-1),Vector2(1,1),Vector2(-1,1)]:
			tool.set_color(Color(fmod(i*.6180339,1.),fmod(i*.7548776+.3,1.),fmod(i*.5698402+.1,1.),0. if i==0 else 1.))
			tool.set_uv(corner*.5+Vector2(.5,.5))
			tool.add_vertex(Vector3(corner.x,0,corner.y))
		for k in [0,1,2,0,2,3]:
			tool.add_index(i*4+k)
	field = tool.commit()
	field.custom_aabb = AABB(Vector3(-1.2,-.1,-1.2),Vector3(2.4,2.4,2.4))
	return field

func ground(land,at: Vector3,radius: float,tint: Color,second: Color) -> MeshInstance3D:
	var floor_ := MeshInstance3D.new()
	floor_.mesh = plain()
	floor_.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://echo_field.gdshader")
	mat.set_shader_parameter("cracks",CRACKS)
	mat.set_shader_parameter("tint",tint)
	mat.set_shader_parameter("second",second)
	mat.set_shader_parameter("reach",radius)
	floor_.material_override = mat
	land.add_child(floor_)
	floor_.position = at+Vector3.UP*.045
	floor_.scale = Vector3(radius,1,radius)
	return floor_

# Stones, trunks and paving take the colour of the front that passes them.
func shine(wave,strength: float):
	RenderingServer.global_shader_parameter_set("echo_at",Vector4(wave.origin.x,wave.origin.y,wave.origin.z,extent(wave.age,wave.radius)))
	RenderingServer.global_shader_parameter_set("echo_glow",Vector4(wave.hue.r,wave.hue.g,wave.hue.b,strength))
	lit = strength>0.

func dim():
	if lit:
		lit = false
		RenderingServer.global_shader_parameter_set("echo_glow",Vector4.ZERO)

func cast(land,actor,job: int,echo: bool,radius: float,charged:=false,hybrid:=false):
	var fx := MeshInstance3D.new()
	fx.mesh = ribbon(echo,actor.hand)
	fx.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://resonance.gdshader")
	mat.set_shader_parameter("cracks",CRACKS)
	mat.set_shader_parameter("echo",echo)
	mat.set_shader_parameter("overhead",not echo and actor.overhead)
	mat.set_shader_parameter("tint",Color(COLORS[maxi(0,job)] if echo else "cfd8e2"))
	fx.material_override = mat
	land.add_child(fx)
	fx.position = actor.position+Vector3.UP*(.03 if echo else 1.15)
	fx.rotation.y = actor.rotation.y
	fx.scale = Vector3(.3,1,.3) if echo else Vector3(radius*.6,1,radius*.6)
	var wave := {"fx":fx,"age":0.,"origin":actor.position,"radius":radius,"echo":echo,
		"targets":{},"charged":false,"payload":{}}
	waves.append(wave)
	if echo:
		wave.hue = Color(COLORS[job])
		wave.ground = ground(land,actor.position,radius,wave.hue,Color("ff9a2e") if charged else (Color("9a55ff") if hybrid else wave.hue.lerp(Color.WHITE,.35)))
		wave.sigil = sigils.attach(fx,job,Color(COLORS[job]),charged)
		wave.spin = -1.35 if hybrid else .76
		mat.set_shader_parameter("hybrid",hybrid)
		mat.set_shader_parameter("charged",charged)
	if echo:
		# The whole place takes the colour of the spell for an instant.
		land.air.burst(actor.position+Vector3.UP*1.5,Color(COLORS[maxi(0,job)]),5.2 if charged else 4.,radius+5.,.85)
	play(land,2+job if echo else 0)
	return wave

func interrupt() -> bool:
	for i in range(waves.size()-1,-1,-1):
		var wave = waves[i]
		if not wave.echo and wave.age<CONTACT:
			wave.fx.queue_free()
			waves.remove_at(i)
			return true
	return false

func clear():
	dim()
	for wave in waves:
		wave.fx.queue_free()
		if wave.echo:
			wave.ground.queue_free()
	waves.clear()

func advance(game,dt: float):
	# A single simulation clock drives the ring, the hit and the target reaction.
	for i in range(waves.size()-1,-1,-1):
		var wave = waves[i]
		var fx: MeshInstance3D = wave.fx
		wave.age += dt
		var age: float = wave.age
		var duration := .71 if wave.echo else .32
		fx.material_override.set_shader_parameter("age",minf(1.,age/duration))
		var r: float
		if wave.echo:
			wave.sigil.material_override.set_shader_parameter("age",minf(1.,age/duration))
			wave.sigil.rotation.y = age*wave.spin
			r = extent(age,wave.radius)
			wave.ground.material_override.set_shader_parameter("clock",age)
			shine(wave,1.9*smoothstep(0.,LIFT,age)*(1.-smoothstep(.4,duration,age)))
		else:
			r = wave.radius*lerpf(.6,1.,minf(age/CONTACT,1.))
		fx.scale = Vector3(r,1,r)
		if not wave.targets.is_empty() and age>=(LIFT if wave.echo else CONTACT):
			for key in wave.targets.keys():
				var foe = game.foes.get(key)
				if foe==null or foe.actor.get_instance_id()!=wave.targets[key]:
					wave.targets.erase(key)
					if not wave.echo:
						game.combo = 0
					continue
				var distance: float = wave.origin.distance_to(foe.actor.position)
				if distance<=r+.0001:
					game.resolve_contact(wave,key,distance)
					wave.targets.erase(key)
				elif not wave.echo or age>=LIFT+EXPANSION:
					wave.targets.erase(key)
					if not wave.echo:
						game.combo = 0
		if age>=duration:
			if wave.echo:
				dim()
				cool(wave.ground,duration)
			fx.queue_free()
			waves.remove_at(i)

# The veins go on glowing for a moment after the front is gone.
func cool(floor_: MeshInstance3D,from: float):
	if not floor_.is_inside_tree():
		floor_.queue_free()
		return
	var tween := floor_.create_tween()
	tween.tween_method(func(t: float): floor_.material_override.set_shader_parameter("clock",t),from,1.5,1.5-from)
	tween.tween_callback(floor_.queue_free)

func number(land,actor,damage: int,strong: bool,critical:=false,apart:=false,tint:=Color.TRANSPARENT):
	var label := Label3D.new()
	label.text = str(damage)+("!" if critical else "")
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.font_size = 57 if strong else 46
	label.outline_size = 12
	label.modulate = Color("ff8a3c" if critical else ("ffce68" if strong else "fff4dd"))
	if tint.a>0.: label.modulate = tint
	label.pixel_size = .008
	label.no_depth_test = true
	label.position = actor.position+Vector3(.58,2.1*actor.scale.y,0)
	# On the ordered screen numbers born together take turns at the sides.
	if apart:
		var near := 0
		for n in land.get_tree().get_nodes_in_group(&"hit_number"):
			if n.get_meta(&"of",0)==actor.get_instance_id(): near += 1
		var side: Vector3 = land.get_viewport().get_camera_3d().global_basis.x if land.get_viewport().get_camera_3d() else Vector3.RIGHT
		label.position = actor.position+Vector3.UP*(2.1*actor.scale.y+.38*(near/2%3))+side*(.62 if near%2==0 else -.62)
		label.set_meta(&"of",actor.get_instance_id())
		label.add_to_group(&"hit_number")
	land.add_child(label)
	var tween := label.create_tween().set_parallel()
	tween.tween_property(label,"position:y",label.position.y+.95,.68).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(label,"modulate:a",0.,.32).set_delay(.36)
	tween.tween_property(label,"outline_modulate:a",0.,.32).set_delay(.36)
	# Strong hits land big and settle.
	label.scale = Vector3.ONE*(1.9 if strong else 1.35)
	tween.tween_property(label,"scale",Vector3.ONE,.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.chain().tween_callback(label.queue_free)

# One shape and one material for every spark in the game.
static var shard: QuadMesh

func sparks(land,point: Vector3,tint: Color):
	var spray := CPUParticles3D.new()
	spray.amount = 18
	spray.lifetime = .38
	spray.one_shot = true
	spray.explosiveness = 1.
	spray.direction = Vector3.UP
	spray.spread = 85.
	spray.initial_velocity_min = 1.8
	spray.initial_velocity_max = 4.8
	spray.gravity = Vector3.DOWN*13
	spray.particle_flag_align_y = true
	spray.color = tint
	spray.scale_amount_min = .7
	spray.scale_amount_max = 1.5
	if not shard:
		shard = QuadMesh.new()
		shard.size = Vector2(.05,.24)
		var glow := ShaderMaterial.new()
		glow.shader = preload("res://spark.gdshader")
		shard.material = glow
	spray.mesh = shard
	spray.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	spray.position = point+Vector3.UP*1.22
	spray.finished.connect(spray.queue_free)
	land.add_child(spray)

func defeat(actor):
	# Remove the combat telegraph immediately, then let the apparition sink away.
	actor.get_node("Contact").hide()
	if actor.is_inside_tree():
		Foley.after(actor.get_parent(),.42,actor.global_position,"fall",2.,.95)
		# Whoever has lost the head, or the half with the lungs, falls in silence.
		var body = actor.get("look")
		if not body or not (body.lost.has("Head") or body.lost.has("spine_01")):
			Foley.voice(actor,Foley.DEATH)
	if actor.get("look"):
		actor.look.fall(actor.get_parent())
		actor.look = null
		actor.queue_free()
		return
	var tween = actor.create_tween().set_parallel()
	tween.tween_property(actor,"rotation:x",-.78,.46).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(actor,"position:y",actor.position.y-2.7*actor.scale.y,.73).set_delay(.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.chain().tween_callback(actor.queue_free)
