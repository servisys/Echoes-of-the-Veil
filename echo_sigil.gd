extends RefCounted

# A single mesh rides the contact front. Local X runs along the circumference,
# Y is height, Z is distance from the caster in units of the current radius.
var cache := {}
var bursts := {}
var surface: SurfaceTool
var angle := 0.

# Each piece has its own height, distance and moment.
var grow := 1.
var set_back := 0.
var pulse := 0.

func point(x: float,y: float,r:=1.) -> Vector3:
	return Vector3(x*(.75+.25*grow),(y+.5)*grow,-(r-set_back)).rotated(Vector3.UP,angle)

func facet(a: Vector3,b: Vector3,c: Vector3,light:=1.):
	var normal := (b-a).cross(c-a).normalized()
	for v in [a,b,c]:
		surface.set_color(Color(light,pulse,light,1.))
		surface.set_normal(normal)
		surface.add_vertex(v)

func crystal(x,y,r,width,height,lean:=0.):
	var bottom := point(x,y-height,r)
	var top := point(x+lean,y+height,r)
	var left := point(x-width,y,r)
	var right := point(x+width,y,r)
	var keel := point(x,y,r+.042)
	facet(left,bottom,keel,.42)
	facet(keel,bottom,right,.7)
	facet(left,keel,top,.8)
	facet(keel,right,top)

func mesh(job: int) -> ArrayMesh:
	if cache.has(job):
		return cache[job]
	surface = SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var count: int = [26,16,24,28,13,20][job]
	var rng := RandomNumberGenerator.new()
	rng.seed = 90+job
	for i in count:
		angle = TAU*(i+rng.randf_range(-.36,.36))/count
		pulse = rng.randf()
		# Two or three tall ones stand among many small ones.
		grow = lerpf(.6,1.65,pow(rng.randf(),1.8))
		set_back = rng.randf_range(0.,.17)
		match job:
			0: # Fractured ice
				crystal(0.,-.12,.94,.037,.39 if i%2 else .65,.05)
				crystal(-.064,-.19,.88,.021,.34,-.03)
			1: # Open lozenges
				for sign_x in [-1,1]:
					for sign_y in [-1,1]:
						facet(point(0.,.55*sign_y),point(.09*sign_x,0.),point(.058*sign_x,0.))
				crystal(0.,0.,1.,.017,.19)
			2: # Thrown blades
				crystal(0.,-.1,.97,.017,.52,.17)
				crystal(-.05,-.2,.92,.012,.36,.13)
			3: # Paired leaves
				crystal(0.,-.08,.97,.028,.36,.078)
				crystal(-.04,-.15,.94,.022,.27,-.052)
			4: # Sunbursts
				crystal(0.,.0,.97,.022,.63)
				crystal(0.,.0,.97,.105,.1)
				crystal(.16,.09,.96,.01,.14)
			5: # Ribs of the dead
				crystal(0.,-.08,.95,.015,.62,-.05)
				crystal(.05,-.2,.9,.012,.42,.06)
				crystal(-.046,-.24,.99,.011,.32,-.07)
	cache[job] = surface.commit()
	surface = null
	return cache[job]

func attach(front,job,tint,charged):
	var mark := MeshInstance3D.new()
	mark.mesh = mesh(job)
	mark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://echo_sigil.gdshader")
	mat.set_shader_parameter("tint",tint)
	mat.set_shader_parameter("charged",charged)
	mark.material_override = mat
	front.add_child(mark)
	return mark

# Where the front meets an enemy a cluster of the same matter bursts out.
func burst(land: Node3D,at: Vector3,job: int,tint: Color,size: float,charged: bool):
	if not bursts.has(job):
		surface = SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		var rng := RandomNumberGenerator.new()
		rng.seed = 40+job
		for i in 13:
			angle = TAU*(i+rng.randf_range(-.3,.3))/13.
			pulse = rng.randf()*.6
			grow = 1.
			set_back = 0.
			var out := rng.randf_range(.28,.75)
			var tall := rng.randf_range(.5,1.7)*(1.25-out)
			var wide := rng.randf_range(.05,.1)
			var foot := point(0.,-.5,out*.55)
			var tip := point(rng.randf_range(-.1,.1),tall-.5,out*1.35)
			var left := point(-wide,tall*.3-.5,out*.8)
			var right := point(wide,tall*.3-.5,out*.8)
			var keel := point(0.,tall*.34-.5,out*.8+wide)
			facet(left,foot,keel,.45)
			facet(keel,foot,right,.7)
			facet(left,keel,tip,.8)
			facet(keel,right,tip)
		bursts[job] = surface.commit()
		surface = null
	var fx := MeshInstance3D.new()
	fx.mesh = bursts[job]
	fx.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://echo_sigil.gdshader")
	mat.set_shader_parameter("tint",tint)
	mat.set_shader_parameter("charged",charged)
	fx.material_override = mat
	fx.position = at
	fx.rotation.y = randf()*TAU
	fx.scale = Vector3.ONE*size
	land.add_child(fx)
	var tween := fx.create_tween()
	tween.tween_method(func(t: float): mat.set_shader_parameter("age",t),.03,1.,.7)
	tween.tween_callback(fx.queue_free)
