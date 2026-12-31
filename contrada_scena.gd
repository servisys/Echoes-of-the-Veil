extends RefCounted

# What every living land needs to see: things that are there only under a
# condition (when), the three stores of the stronghold, herbs, lights that
# burn after sunset, things an event brings along. Built once with the tools
# of lande_scena.gd; contrada.gd shows and hides.
const Hearth = preload("res://hearth.gd")
# [node, condition]
var shown := []
# [whole, broken]
var stores := []
var herbs := []
var evening := []
var props := {}
var s
var land
var terra
var C := Vector2.ZERO

func build(scene,life):
	for piece in pieces(scene,life):
		piece.call()

# A far land is built a piece at a time while one travels.
func pieces(scene,life) -> Array:
	return [func():
		s = scene
		land = scene.land
		terra = scene.terra
		C = life.C]+parts(life)+[func():
		for p in life.HERBS:
			herbs.append(herb(p))
		# The scenery holds this one: keeping it back would never let either go.
		s = null]

func parts(life) -> Array:
	return [make.bind(life)]

func make(_life):
	pass

func herb(p: Vector2) -> Node3D:
	return bloom(p,"6a7a5a","d8d0ff")

func at(p: Vector2,up:=0.) -> Vector3:
	return terra.on(C.x+p.x,C.y+p.y)+Vector3.UP*up

# Everything made inside stands only while the condition is true.
func when(what: String,make_: Callable) -> Node3D:
	var node := Node3D.new()
	s.stage.add_child(node)
	var kept: Node3D = s.stage
	s.stage = node
	make_.call()
	s.stage = kept
	node.hide()
	shown.append([node,what])
	return node

func store(whole: Node3D,broken: Node3D):
	stores.append([whole,broken])

func bloom(p: Vector2,leaf: String,flower: String) -> Node3D:
	var r: Node3D = s.root(p)
	for i in 5:
		var a := i*TAU/5.+p.x
		s.put(r,Vector3(sin(a)*.16,.2,cos(a)*.16),Vector3(.05,.5,.05),leaf,"box",Vector3(.45*cos(a),0,-.45*sin(a)))
		s.put(r,Vector3(sin(a)*.27,.44,cos(a)*.27),Vector3(.13,.1,.13),flower,"sphere")
	s.seal(r,42.)
	return r

func dusk(parent: Node3D,place: Vector3,force:=1.8,reach:=6.,tint:="ffae5e") -> OmniLight3D:
	var l: OmniLight3D = s.light(parent,place,Color(tint),force,reach)
	l.set_meta("force",force)
	l.hide()
	evening.append(l)
	return l

func words(parent: Node3D,place: Vector3,text: String,size:=40,tint:="1c120c",turn:=0.):
	for face in 2:
		var l := Label3D.new()
		l.text = text
		l.font = preload("res://assets/fonts/alegreya-latin-700-normal.woff2")
		l.font_size = size
		l.pixel_size = .0044
		l.outline_size = 0
		l.modulate = Color(tint)
		l.double_sided = false
		l.visibility_range_end = maxf(20.,size*.35)
		parent.add_child(l)
		l.rotation.y = turn+face*PI
		l.position = place+Vector3(0,0,.06 if face==0 else -.06).rotated(Vector3.UP,turn)

# A post with a lamp, lit after sunset.
func lantern(p: Vector2,tint:="ffae5e"):
	var r: Node3D = s.root(p)
	s.put(r,Vector3(0,1.2,0),Vector3(.12,2.5,.12),"392b30")
	s.put(r,Vector3(.2,2.44,0),Vector3(.56,.07,.07),"392b30")
	s.put(r,Vector3(.13,2.27,0),Vector3(.05,.4,.05),"392b30","box",Vector3(0,0,-.7))
	s.burner(r,Vector3(.42,2.02,0),true)
	s.wall(p,.3)
	s.seal(r,70.)
	dusk(r,Vector3(.42,2.,0),1.9,8.,tint)

# Smoke that rises only while its parent is shown.
func plume(parent: Node3D,place: Vector3,tint: String,size:=1.) -> CPUParticles3D:
	var q := CPUParticles3D.new()
	parent.add_child(q)
	q.position = place
	q.amount = 14
	q.lifetime = 7.
	q.preprocess = 7.
	q.angle_max = 360.
	# Each puff comes and goes softly.
	var fade := Gradient.new()
	fade.set_color(0,Color(1,1,1,0))
	fade.add_point(.14,Color(1,1,1,.8))
	fade.set_color(fade.get_point_count()-1,Color(1,1,1,0))
	q.color_ramp = fade
	q.direction = Vector3(.2,1,0)
	q.spread = 9.
	q.gravity = Vector3(.18,.1,0)
	q.initial_velocity_min = 1.2
	q.initial_velocity_max = 1.9
	q.scale_amount_min = size
	q.scale_amount_max = size*2.2
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.albedo_color = Color(tint)
	m.vertex_color_use_as_albedo = true
	m.albedo_texture = puff()
	var quad := QuadMesh.new()
	quad.material = m
	q.mesh = quad
	q.visibility_range_end = 190.
	return q

var puff_: GradientTexture2D

func puff() -> GradientTexture2D:
	if not puff_:
		puff_ = GradientTexture2D.new()
		puff_.width = 48
		puff_.height = 48
		puff_.fill = GradientTexture2D.FILL_RADIAL
		puff_.fill_from = Vector2(.5,.5)
		puff_.fill_to = Vector2(1.,.5)
		var g := Gradient.new()
		g.set_color(0,Color(1,1,1,.5))
		g.set_color(1,Color(1,1,1,0))
		puff_.gradient = g
	return puff_

# A cart with its load, to be moved where an event wants it.
func cart(load_: String) -> Node3D:
	var r: Node3D = s.root(Vector2.ZERO)
	s.put(r,Vector3(0,.85,0),Vector3(1.7,.14,3.),"795641")
	for q in [-1,1]:
		s.put(r,Vector3(q*.82,1.15,0),Vector3(.1,.5,3.),"664638")
		for z in [-.9,.9]:
			s.put(r,Vector3(q*1.,.55,z),Vector3(1.05,.12,1.05),"392b30",1,Vector3(0,0,PI*.5))
	for i in 4:
		s.put(r,Vector3(-.35+.7*(i%2),1.2,-.8+.5*i),Vector3(.7,.7,.7),load_ if i%2 else "64504a","sphere" if i%2 else "box",Vector3(0,i,0))
	s.put(r,Vector3(0,.8,2.2),Vector3(.12,.12,1.6),"64504a","box",Vector3(-.2,0,0))
	s.seal(r,90.)
	return r
