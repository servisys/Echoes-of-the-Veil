extends RefCounted

const Foley = preload("res://foley.gd")
# Weight of a blow: camera kick, a short freeze of both fighters, a flash on
# the body, directed sparks. Nothing here changes timers, reach or damage.
var trauma := 0.
var push := Vector2.ZERO
var clock := 0.
static var glare := {}

# strength 0..1, direction on the ground plane.
func kick(camera: Camera3D,strength: float,direction: Vector3):
	trauma = minf(1.,trauma+strength)
	var side := direction.dot(camera.global_basis.x)
	push += Vector2(side,-.45)*strength*.16

func tick(dt: float):
	clock += dt
	trauma = maxf(0.,trauma-dt*2.7)
	push *= exp(-dt*13.)

# Lens offsets leave the camera node where the game placed it.
func frame(camera: Camera3D):
	var power := trauma*trauma
	camera.h_offset = push.x+power*.12*sin(clock*61.)
	camera.v_offset = push.y+power*.1*sin(clock*73.+1.7)
	if power>.0001:
		camera.rotate_object_local(Vector3.BACK,power*.022*sin(clock*47.+.6))

static func freeze(actor: Node3D,time: float):
	var look = actor.get("look")
	if look:
		look.pause = maxf(look.pause,time)

static func shove(actor: Node3D,direction: Vector3,distance: float):
	var look = actor.get("look")
	if look:
		look.shove = direction.rotated(Vector3.UP,-actor.rotation.y)*distance/maxf(.1,actor.scale.x)

static func flash(actor: Node3D,tint: Color,time:=.16):
	if not actor.is_inside_tree():
		return
	var coat := StandardMaterial3D.new()
	coat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	coat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	coat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	coat.albedo_color = tint
	var look = actor.get("look")
	var source: Node = look if look else actor
	var meshes := []
	var bled: ShaderMaterial = look.get_meta("blood") if look and look.has_meta("blood") else null
	for mesh: MeshInstance3D in source.find_children("*","MeshInstance3D",true,false):
		if mesh.layers and mesh.is_visible_in_tree() and mesh.material_overlay==null and not mesh.top_level:
			mesh.material_overlay = coat
			meshes.append(mesh)
	# The body can outlive its actor, so the fade belongs to what is drawn.
	var tween := source.create_tween()
	if bled:
		# A wounded body already wears an overlay, which carries the flash too.
		tween.set_parallel()
		tween.tween_method(func(a: float): bled.set_shader_parameter("flare",Color(tint,a)),tint.a,0.,time)
	tween.tween_property(coat,"albedo_color",Color(tint,0.),time).set_ease(Tween.EASE_IN)
	tween.chain().tween_callback(func():
		for mesh in meshes:
			if is_instance_valid(mesh):
				mesh.material_overlay = null)

static func shard(tint: Color,size: Vector3) -> BoxMesh:
	var key := str(tint)+str(size)
	if not glare.has(key):
		var mesh := BoxMesh.new()
		mesh.size = size
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = tint
		mesh.material = m
		glare[key] = mesh
	return glare[key]

static func spray(land: Node3D,point: Vector3,direction: Vector3,tint: Color,strong: bool):
	var fx := CPUParticles3D.new()
	fx.amount = 34 if strong else 18
	fx.lifetime = .62 if strong else .42
	fx.one_shot = true
	fx.explosiveness = 1.
	fx.direction = direction+Vector3.UP*.5
	fx.spread = 42.
	fx.initial_velocity_min = 3.
	fx.initial_velocity_max = 10. if strong else 7.
	fx.damping_min = 3.
	fx.damping_max = 6.
	fx.gravity = Vector3.DOWN*11.
	fx.particle_flag_align_y = true
	var fade := Curve.new()
	fade.add_point(Vector2(0,1))
	fade.add_point(Vector2(1,0))
	fx.scale_amount_curve = fade
	fx.scale_amount_min = .5
	fx.mesh = shard(tint.lerp(Color.WHITE,.35),Vector3(.018,.26,.018))
	fx.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fx.position = point
	fx.finished.connect(fx.queue_free)
	land.add_child(fx)

# A star of light at the point of contact.
static func star(land: Node3D,point: Vector3,tint: Color,size: float):
	var fx := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE*size
	fx.mesh = quad
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://impact_star.gdshader")
	mat.set_shader_parameter("tint",tint)
	mat.set_shader_parameter("turn",randf()*TAU)
	fx.material_override = mat
	fx.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fx.position = point
	land.add_child(fx)
	var tween := fx.create_tween()
	tween.tween_method(func(t: float): mat.set_shader_parameter("age",t),0.,1.,.2)
	tween.tween_callback(fx.queue_free)

# What is left of an enemy rises and leaves the field.
static func release(land: Node3D,point: Vector3,tint: Color,size: float):
	var fx := CPUParticles3D.new()
	fx.amount = 46
	fx.lifetime = 1.5
	fx.one_shot = true
	fx.explosiveness = .72
	fx.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	fx.emission_sphere_radius = .55*size
	fx.direction = Vector3.UP
	fx.spread = 28.
	fx.initial_velocity_min = .7
	fx.initial_velocity_max = 2.6
	fx.gravity = Vector3.UP*.8
	var fade := Curve.new()
	fade.add_point(Vector2(0,1))
	fade.add_point(Vector2(1,0))
	fx.scale_amount_curve = fade
	fx.color = tint
	fx.scale_amount_min = .06
	fx.scale_amount_max = .13
	fx.mesh = preload("res://hearth.gd").mote()
	fx.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fx.position = point+Vector3.UP*size
	fx.finished.connect(fx.queue_free)
	land.add_child(fx)

func contact(g,actor: Node3D,strong: bool,echo: bool,tint: Color,slain: bool):
	if g.duel.tactical and g.duel.strict(g) and not strong and not slain:
		# The weapon that falls by itself is the background, not the fight: no
		# shake, no stop, no blood. What one chooses to do stays loud.
		flash(actor,Color(1.,.76,.55,.24),.16)
		Foley.play(g.land,"flesh" if g.gore.bleeds(actor) else Foley.hide(actor),-6.)
		return
	var away: Vector3 = (actor.position-g.hero.position).slide(Vector3.UP)
	away = away.normalized() if away.length()>.01 else g.facing
	var chest := actor.position+Vector3.UP*1.2*actor.scale.y-away*.35*actor.scale.x
	kick(g.camera,.85 if slain else (.62 if strong else (.3 if echo else .24)),away)
	var pause := .15 if slain else (.12 if strong else .08)
	if not echo:
		freeze(g.hero,pause)
	freeze(actor,pause)
	shove(actor,away,.42 if strong else .2)
	g.land.air.burst(chest-away*.4,tint if echo else Color("ffb060"),3.4 if strong or slain else 1.7,4.6,.30)
	if g.gore.bleeds(actor):
		if echo:
			flash(actor,Color(tint,.6),.3)
			spray(g.land,chest,away,tint,strong)
		g.gore.hit(g,actor,away,strong,echo,slain)
		if not slain:
			Foley.voice(actor,Foley.PAIN,0. if strong else -3.,.9 if strong else .45)
		return
	Foley.play(g.land,Foley.hide(actor),0. if strong else -3.,.92 if strong else 1.)
	if not slain:
		Foley.voice(actor,Foley.PAIN,-2.,.8 if strong else .35)
	flash(actor,Color(tint,.6) if echo else (Color(1.,.8,.55,.42) if strong else Color(1.,.76,.55,.24)),.3 if echo else .16)
	spray(g.land,chest,away,tint,strong)
	star(g.land,chest-away*.25,tint,2.5 if strong else 1.6)
	if slain:
		release(g.land,actor.position,tint,actor.scale.y)

func wound(g,from: Vector3):
	var away: Vector3 = (g.hero.position-from).slide(Vector3.UP)
	kick(g.camera,.6,away.normalized() if away.length()>.01 else Vector3.RIGHT)
	flash(g.hero,Color(1.,.12,.08,.5),.24)
	freeze(g.hero,.06)
	g.gore.hurt(g,from)
	if not g.forms.beast():
		Foley.voice(g.hero,Foley.PAIN,-3.,.7)
