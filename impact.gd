extends RefCounted

const COLORS = ["64e6ff","ae88ff","ff7096","63ffac","ffe37f","91ffce"]
var sounds := {}

func sound(kind: int) -> AudioStreamWAV:
	if sounds.has(kind):
		return sounds[kind]
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 22050
	var bytes := PackedByteArray()
	var length := 22050 if kind==2 else 7938
	bytes.resize(length*2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 701
	var air := 0.
	for i in length:
		var t := i/22050.
		air = lerpf(air,rng.randf_range(-1.,1.),.24)
		var sample := air*sin(PI*minf(1,t/.23))*.37
		if kind==2:
			sample += (sin(TAU*(95.*t+7.*(1.-exp(-18.*t))))*.32+sin(TAU*329.63*t)*.14+sin(TAU*493.88*t)*.08)*exp(-4.4*t)
		elif kind==1 and t>.085:
			var u := t-.085
			sample += (.54*sin(TAU*(68.*u+1.6*(1.-exp(-32.*u))))+air*.7)*exp(-23.*u)
			sample += .13*sin(TAU*1032.*u)*exp(-34.*u)
		bytes.encode_s16(i*2,clampi(int(sample*25000*minf(t*180.,1.)),-32767,32767))
	stream.data = bytes
	sounds[kind] = stream
	return stream

func play(parent,kind):
	var player := AudioStreamPlayer.new()
	player.stream = sound(kind)
	parent.add_child(player)
	player.finished.connect(player.queue_free)
	player.play()

func ribbon(echo: bool,side: int) -> ArrayMesh:
	var mesh := SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 64:
		for corner in [Vector2.ZERO,Vector2.RIGHT,Vector2.DOWN,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN]:
			var t: float = (i+corner.x)/64.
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
	return mesh.commit()

func fade(material: ShaderMaterial,progress: float):
	material.set_shader_parameter("age",progress)

func cast(land,actor,job: int,echo: bool,radius: float,hit: bool):
	var fx := MeshInstance3D.new()
	fx.mesh = ribbon(echo,actor.hand)
	fx.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://resonance.gdshader")
	mat.set_shader_parameter("echo",echo)
	mat.set_shader_parameter("tint",Color(COLORS[maxi(0,job)] if echo else "ffce8d"))
	fx.material_override = mat
	land.add_child(fx)
	fx.position = actor.position+Vector3.UP*1.15
	fx.rotation.y = actor.rotation.y
	var duration := .62 if echo else .32
	var tween := fx.create_tween().set_parallel()
	tween.tween_method(func(t): fade(mat,t),0.,1.,duration)
	if echo:
		fx.scale = Vector3(.3,1,.3)
		tween.tween_property(fx,"scale",Vector3(radius,1,radius),.48).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.tween_property(fx,"position:y",actor.position.y+.32,.42)
	else:
		fx.scale = Vector3(radius*.6,1,radius*.6)
		tween.tween_property(fx,"scale",Vector3(radius,1,radius),.17)
	tween.chain().tween_callback(fx.queue_free)
	play(land,2 if echo else (1 if hit else 0))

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
	var shard := BoxMesh.new()
	shard.size = Vector3(.034,.12,.034)
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.albedo_color = tint
	shard.material = glow
	spray.mesh = shard
	spray.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	spray.position = point+Vector3.UP*1.22
	spray.finished.connect(spray.queue_free)
	land.add_child(spray)

func defeat(actor):
	# Remove the combat telegraph immediately, then let the apparition sink away.
	actor.get_node("Contact").hide()
	var tween = actor.create_tween().set_parallel()
	tween.tween_property(actor,"rotation:x",-.78,.46).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(actor,"position:y",actor.position.y-2.7*actor.scale.y,.73).set_delay(.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.chain().tween_callback(actor.queue_free)
