extends RefCounted

# A single mesh rides the contact front. Local X runs along the circumference,
# Y is height, Z is distance from the caster in units of the current radius.
var cache := {}
var surface: SurfaceTool
var angle := 0.

func point(x: float,y: float,r:=1.) -> Vector3:
	return Vector3(x,y,-r).rotated(Vector3.UP,angle)

func facet(a: Vector3,b: Vector3,c: Vector3,light:=1.):
	for v in [a,b,c]:
		surface.set_color(Color(light,light,light,1.))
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
	var count: int = [16,12,9,18,10,14][job]
	for i in count:
		angle = TAU*i/count
		match job:
			0: # Fractured ice
				crystal(0.,-.12,.94,.037,.39 if i%2 else .65,.05)
				crystal(-.064,-.19,.88,.021,.34,-.03)
			1: # Open lozenges
				for sign_x in [-1,1]:
					for sign_y in [-1,1]:
						facet(point(0.,.55*sign_y),point(.09*sign_x,0.),point(.058*sign_x,0.))
				crystal(0.,0.,1.,.017,.19)
			2: # Swept crescents
				for j in 8:
					var t := j/8.
					var end := (j+1)/8.
					var a := point(-.28+.47*t,.52*t*t,.84+.15*t)
					var b := point(-.28+.47*end,.52*end*end,.84+.15*end)
					facet(a,b,point(.14,.02,.94),.35+.65*t)
			3: # Paired leaves
				crystal(0.,-.08,.97,.028,.36,.078)
				crystal(-.04,-.15,.94,.022,.27,-.052)
			4: # Sunbursts
				crystal(0.,.0,.97,.022,.63)
				crystal(0.,.0,.97,.105,.1)
				crystal(.16,.09,.96,.01,.14)
			5: # Rising wisps
				for j in 7:
					var t := j/7.
					var end := (j+1)/7.
					var a := point(.06*sin(t*5.),t-.32,.91+.08*t)
					var b := point(.06*sin(end*5.),end-.32,.91+.08*end)
					var right := point(.035,0.,0.)
					facet(a,b,a+right*(1.-t),1.-t*.6)
					facet(b,b+right*(1.-end),a+right*(1.-t),1.-t*.6)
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
