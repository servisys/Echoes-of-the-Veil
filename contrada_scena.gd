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
		C = life.C]+parts(life)+[traces.bind(life),func():
		for p in life.HERBS:
			herbs.append(herb(p))
		# The scenery holds this one: keeping it back would never let either go.
		s = null]

func parts(life) -> Array:
	return [make.bind(life)]

func make(_life):
	pass

# What the great stories leave behind (TRACES of <land>_grandi.gd): small
# things to walk through, seen from the day they end.
func traces(life):
	var more = preload("res://contrada_storie.gd").great(life.id)
	if not more:
		return
	for one in more.TRACES:
		when(one[0],trace.bind(one[1],one[2],one[3],one[4]))

func trace(kind: String,p: Vector2,tint: String,text: String):
	var r: Node3D = s.root(p,.3)
	match kind:
		"panche":
			s.put(r,Vector3(0,.75,0),Vector3(3.2,.1,.9),"5a4634")
			for x in [-1.4,1.4]:
				s.put(r,Vector3(x,.37,0),Vector3(.1,.74,.7),"3d2f26")
			for z in [-.95,.95]:
				s.put(r,Vector3(0,.42,z),Vector3(3.,.08,.34),"6a5440")
			for i in 5:
				s.put(r,Vector3(-1.2+i*.6,.83,.1*sin(i*3.)),Vector3(.26,.05,.26),"d8d0c0","sphere")
			for x in [-1.9,1.9]:
				s.put(r,Vector3(x,1.3,-1.3),Vector3(.09,2.6,.09),"392b30")
			s.put(r,Vector3(0,2.35,-1.3),Vector3(3.8,.5,.04),tint)
			words(r,Vector3(0,2.35,-1.3),text,52)
			dusk(r,Vector3(0,1.6,0),2.2,8.)
		"cartello":
			s.put(r,Vector3(0,.8,0),Vector3(.12,1.6,.12),"4a3a2e")
			s.put(r,Vector3(0,1.55,.04),Vector3(1.8,.5,.08),tint)
			words(r,Vector3(0,1.55,.04),text,34)
		"riga":
			# The line where the ground ends, at the height of the eyes.
			var ray := MeshInstance3D.new()
			var thin := BoxMesh.new()
			thin.size = Vector3(34.,.05,.05)
			var white := StandardMaterial3D.new()
			white.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			white.albedo_color = Color(tint).lightened(.5)
			thin.material = white
			ray.mesh = thin
			ray.position.y = 3.2
			ray.visibility_range_end = 160.
			r.add_child(ray)
			dusk(r,Vector3(0,1.8,.6),1.6,9.,tint)
		"scatola":
			s.put(r,Vector3(0,.3,0),Vector3(1.1,.34,.3),"5a4634")
			s.put(r,Vector3(0,.49,0),Vector3(1.16,.05,.34),tint)
			dusk(r,Vector3(0,.8,.3),1.2,3.,tint)
		"statua":
			s.put(r,Vector3(0,.25,0),Vector3(.9,.5,.9),"6a6460","stone")
			s.put(r,Vector3(0,1.15,0),Vector3(.56,1.4,.46),tint,"stone")
			s.put(r,Vector3(0,2.05,.04),Vector3(.36,.46,.38),tint,"sphere")
			s.put(r,Vector3(0,2.12,-.12),Vector3(.46,.5,.3),"6a4a34","sphere")
			if text:
				words(r,Vector3(0,.27,.46),text,24,"f0e8d8")
		"tenda":
			for x in [-3.2,3.2]:
				for z in [-2.4,2.4]:
					s.put(r,Vector3(x,1.6,z),Vector3(.12,3.2,.12),"4a3a2e")
			for i in 4:
				s.put(r,Vector3(-2.4+i*1.6,3.12-.16*(1 if i in [1,2] else 0),0),Vector3(1.7,.05,5.2),tint,"box",Vector3(0,0,[.1,.03,-.03,-.1][i]*-1.))
			dusk(r,Vector3(0,2.4,0),1.8,8.)
		"candele":
			for i in 10:
				var a := i*TAU/10.
				s.put(r,Vector3(sin(a)*.8,.16,cos(a)*.8),Vector3(.1,.3+.08*(i%3),.1),"e8e0cc")
				s.put(r,Vector3(sin(a)*.8,.4+.04*(i%3),cos(a)*.8),Vector3(.06,.12,.06),"ffcb78","sphere")
			dusk(r,Vector3(0,.9,0),1.8,6.,tint)
		"fucili":
			for i in 7:
				s.put(r,Vector3(-1.5+i*.5,.12,.2*sin(i*2.1)),Vector3(.07,.07,1.3),"4a3a2e","box",Vector3(0,.4*sin(i*1.7),0))
			for i in 3:
				bloom(p+Vector2(-1.2+i*1.2,.9),"6a7a5a","e8ecff")
		"fuoco":
			for i in 5:
				var a := i*TAU/5.
				s.put(r,Vector3(sin(a)*.3,.2,cos(a)*.3),Vector3(.12,.12,.9),"3a2a20","box",Vector3(.5,a,0))
			for i in 8:
				var a := i*TAU/8.
				s.put(r,Vector3(sin(a)*1.9,.2,cos(a)*1.9),Vector3(.7,.4,.36),"6a5440","box",Vector3(0,a,0))
			Hearth.bed(land,r,Vector3(0,.04,0),.55,1.4)
			dusk(r,Vector3(0,.8,0),2.8,10.,tint)
	s.seal(r,60.)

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
