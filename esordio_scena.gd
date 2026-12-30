extends RefCounted

# What stands only in the first chapters: the white stone and the three graves
# outside the wall, the leaves of the oak, its shoots, the fires in the pines
# and the white stag. Made only for whoever has walked that chapter.
const T = preload("res://esordio_testi.gd")
const Hearth = preload("res://hearth.gd")
const Steed = preload("res://steed.gd")
const LEAVES := 260
const FALL := 6.
const NET := Vector2(-152,5)
var land
var race := -1
var name_: Label3D
var ghosts := []
var candle: Node3D
var rings := []
var lamps := []
var rope: Node3D
var cart: Node3D
var snares := []
var shoots := []
var fires := []
var leaves: MultiMeshInstance3D
var rests := []
var falling := -1.
var stag: Node3D
var net: Node3D
var goal := Vector3.ZERO
var still := true

func root(p: Vector2,turn:=0.) -> Node3D:
	var node := Node3D.new()
	land.add_child(node)
	node.position = land.terra.on(p.x,p.y)
	node.rotation.y = turn
	return node

func put(node: Node3D,at: Vector3,size: Vector3,tint: String,kind="box",turn:=Vector3.ZERO) -> MeshInstance3D:
	var part: MeshInstance3D = land.shape(node,at,size,tint,kind)
	part.rotation = turn
	part.visibility_range_end = 90.
	return part

func plan(id: String) -> Dictionary:
	return T.RACES[race].steps.filter(func(s): return s.get("id","")==id)[0]

func build(g,who: int):
	land = g.land
	race = who
	if race==T.DEAD:
		graveyard()
	else:
		wood()

func graveyard():
	var at: Vector2 = T.RACES[race].stone
	var s := root(at)
	put(s,Vector3(0,.78,0),Vector3(1.05,1.6,.24),"a9a69e")
	put(s,Vector3(0,1.6,0),Vector3(1.05,.24,1.05),"a9a69e",1,Vector3(PI*.5,0,0))
	put(s,Vector3(0,.1,0),Vector3(1.4,.24,.6),"8d8279")
	put(s,Vector3(0,.07,-1.1),Vector3(1.05,.16,1.7),"3a3230")
	land.terra.block(Vector3(at.x,0,at.y),.5)
	name_ = Label3D.new()
	name_.text = "Il\ncampanaro"
	name_.font = preload("res://assets/fonts/alegreya-latin-700-normal.woff2")
	name_.font_size = 44
	name_.pixel_size = .0044
	name_.outline_size = 0
	name_.modulate = Color("3a2a20")
	name_.shaded = false
	name_.double_sided = false
	name_.visibility_range_end = 18.
	s.add_child(name_)
	# The front looks at the gate, to the north.
	name_.position = Vector3(0,1.15,-.13)
	name_.rotation.y = PI
	var marks: Array = plan("graves").marks
	for i in 3:
		var n := root(marks[i],[.3,-.5,2.2][i])
		put(n,Vector3(0,.5,-.8),Vector3(.72,1.15,.2),"74707e","box",Vector3(.12,0,[.1,-.14,.06][i]))
		put(n,Vector3(0,.05,.2),Vector3(.9,.12,1.6),"3a3230")
		ghosts.append(Hearth.flame(n,Vector3(0,.5,.1),Vector2(.6,1.),"cold"))
	candle = root(plan("watch").at)
	put(candle,Vector3(0,.2,0),Vector3(.16,.4,.16),"f2e6c8",1)
	Hearth.flame(candle,Vector3(0,.42,0),Vector2(.3,.55),"warm")
	land.open.light(candle,Vector3(0,1.,0),Color("ffc070"),1.8,10.)
	hoop(plan("watch"))
	rope = root(plan("rope").at,.6)
	for i in 3:
		var coil := MeshInstance3D.new()
		var turnings := TorusMesh.new()
		turnings.inner_radius = .32-.04*i
		turnings.outer_radius = .44-.04*i
		turnings.rings = 24
		turnings.ring_segments = 8
		coil.mesh = turnings
		coil.material_override = StandardMaterial3D.new()
		coil.material_override.albedo_color = Color("4a3826")
		coil.material_override.roughness = 1.
		rope.add_child(coil)
		coil.position.y = .07+.1*i
	put(rope,Vector3(.8,.1,.1),Vector3(.42,.2,.24),"a0603f")
	for p in plan("lamps").marks:
		var n := root(p,p.y)
		put(n,Vector3(0,.8,0),Vector3(.1,1.6,.1),"3a3230",1)
		put(n,Vector3(0,1.62,0),Vector3(.34,.06,.34),"2c2826")
		put(n,Vector3(0,2.1,0),Vector3(.4,.08,.4),"2c2826")
		for c in [[-1,-1],[1,-1],[-1,1],[1,1]]:
			put(n,Vector3(c[0]*.14,1.85,c[1]*.14),Vector3(.03,.46,.03),"2c2826")
		var lit := Node3D.new()
		n.add_child(lit)
		Hearth.flame(lit,Vector3(0,1.64,0),Vector2(.24,.4),"warm",true)
		land.open.light(lit,Vector3(0,1.9,0),Color("ffc070"),1.6,8.)
		lamps.append(lit)

# The edge of a watch: a thin line of light on the ground, which follows it.
func hoop(one: Dictionary):
	var n := root(one.at)
	var tool := ImmediateMesh.new()
	tool.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in 97:
		var a := i*TAU/96.
		for r in [one.ring-.09,one.ring+.09]:
			tool.surface_add_vertex(land.terra.on(one.at.x+sin(a)*r,one.at.y+cos(a)*r)-n.position+Vector3.UP*.09)
	tool.surface_end()
	var ring := MeshInstance3D.new()
	ring.mesh = tool
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.cull_mode = BaseMaterial3D.CULL_DISABLED
	glow.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glow.albedo_color = Color(1.,.76,.42,.6) if race==T.DEAD else Color(.66,1.,.55,.6)
	ring.material_override = glow
	n.add_child(ring)
	rings.append([ring,one.id])

func wood():
	var rng := RandomNumberGenerator.new()
	rng.seed = 41
	# A leaf is a kite folded along its rib.
	var blade := ImmediateMesh.new()
	blade.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for v in [Vector3(0,-.17,0),Vector3(-.08,.02,.03),Vector3(0,.15,0),Vector3(0,-.17,0),Vector3(0,.15,0),Vector3(.08,.02,.03)]:
		blade.surface_set_normal(Vector3.BACK)
		blade.surface_add_vertex(v)
	blade.surface_end()
	var paint := StandardMaterial3D.new()
	paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	paint.vertex_color_use_as_albedo = true
	paint.roughness = .8
	leaves = MultiMeshInstance3D.new()
	leaves.multimesh = MultiMesh.new()
	leaves.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	leaves.multimesh.use_colors = true
	leaves.multimesh.mesh = blade
	leaves.multimesh.instance_count = LEAVES
	leaves.material_override = paint
	leaves.custom_aabb = AABB(Vector3(-12,-4,-12),Vector3(24,20,24))
	land.add_child(leaves)
	var middle: Vector2 = T.RACES[race].stone
	leaves.position = land.terra.on(middle.x,middle.y)
	for i in LEAVES:
		var a := rng.randf()*TAU
		var out := rng.randf_range(1.6,7.)
		var high := Vector3(sin(a)*out,rng.randf_range(7.4,10.6),cos(a)*out)
		var b := a+rng.randf_range(-.4,.4)
		var wide := out+rng.randf_range(.6,3.)
		var low: Vector3 = land.terra.on(middle.x+sin(b)*wide,middle.y+cos(b)*wide)-leaves.position+Vector3.UP*.05
		rests.append([high,low,rng.randf()*TAU,rng.randf_range(0.,.4)])
		leaves.multimesh.set_instance_color(i,[Color("c8a24a"),Color("a8742c"),Color("8f9a4a"),Color("d8c070")][i%4])
	for p in plan("shoots").marks:
		var n := root(p,p.x)
		put(n,Vector3(0,.3,0),Vector3(.07,.7,.07),"4a3a2c",1,Vector3(.1,0,.08))
		var bud := Node3D.new()
		n.add_child(bud)
		bud.position.y = .62
		for i in 5:
			var turn := i*TAU/5.
			put(bud,Vector3(sin(turn)*.2,.1,cos(turn)*.2),Vector3(.16,.05,.4),"7fbf5a","stone",Vector3(-.5,turn,0))
		shoots.append([bud,land.open.light(n,Vector3(0,1.,0),Color("a8ff8a"),1.3,5.)])
	for p in plan("fires").marks:
		var n := root(p)
		for i in 5:
			var turn := i*TAU/5.
			put(n,Vector3(sin(turn)*.5,.12,cos(turn)*.5),Vector3(.16,.16,1.),"2a2220",1,Vector3(PI*.5,turn,0))
		var blaze := Node3D.new()
		n.add_child(blaze)
		Hearth.flame(blaze,Vector3(0,.2,0),Vector2(1.5,2.3),"warm")
		land.open.light(blaze,Vector3(0,1.4,0),Color("ff8a40"),2.,9.)
		fires.append(blaze)
	hoop(plan("watch"))
	hoop(plan("drink"))
	for p in plan("snares").marks:
		var n := root(p,p.x)
		put(n,Vector3(0,.35,0),Vector3(.09,.75,.09),"5a4630",1,Vector3(0,0,.25))
		var loop := MeshInstance3D.new()
		var wire := TorusMesh.new()
		wire.inner_radius = .36
		wire.outer_radius = .41
		wire.rings = 24
		wire.ring_segments = 6
		loop.mesh = wire
		loop.material_override = StandardMaterial3D.new()
		loop.material_override.albedo_color = Color("b8bcc4")
		loop.material_override.metallic = .7
		loop.material_override.roughness = .35
		n.add_child(loop)
		loop.position = Vector3(.45,.42,0)
		loop.rotation.x = PI*.5
		loop.material_override.emission_enabled = true
		loop.material_override.emission = Color("6f86a8")
		put(n,Vector3(-.1,.78,0),Vector3(.22,.16,.03),"a03028")
		snares.append(n)
	var spot: Vector2 = plan("cart").at
	cart = root(spot+Vector2(-1.2,1.6),.5)
	put(cart,Vector3(0,.85,0),Vector3(1.5,.12,2.5),"5a4630")
	for side in [-1.,1.]:
		put(cart,Vector3(side*.74,1.1,0),Vector3(.08,.45,2.5),"4a3a28")
		put(cart,Vector3(side*.95,.62,.2),Vector3(1.24,.1,1.24),"3a2d20",1,Vector3(0,0,PI*.5))
		put(cart,Vector3(side*.4,.72,-2.1),Vector3(.08,.08,1.9),"4a3a28","box",Vector3(-.2,0,0))
	put(cart,Vector3(-.2,1.15,.5),Vector3(.9,.45,.8),"7a6248","stone")
	put(cart,Vector3(.25,1.1,-.5),Vector3(.7,.4,.7),"8a7a60","stone")
	put(cart,Vector3(.74,1.62,1.2),Vector3(.06,.7,.06),"3a2d20")
	Hearth.flame(cart,Vector3(.74,1.95,1.2),Vector2(.22,.36),"warm",true)
	land.open.light(cart,Vector3(.74,2.2,1.),Color("ffc070"),1.8,8.)
	beast()

# The horse of the valley, paler and lighter, with antlers.
func beast():
	stag = Node3D.new()
	land.add_child(stag)
	var body = Steed.new()
	stag.add_child(body)
	body.build()
	body.name = "Stag"
	body.scale = Vector3.ONE*.8
	body.quiet = true
	body.parts.Saddle.hide()
	var pale: ShaderMaterial = Steed.coat(false).duplicate()
	pale.shader = preload("res://stag.gdshader")
	for id in body.parts:
		body.parts[id].material_override = pale
	var seat := BoneAttachment3D.new()
	body.skeleton.add_child(seat)
	seat.bone_name = "head"
	# Upright whatever the rest of the head is: the frame of the bone is undone.
	var crown := Node3D.new()
	seat.add_child(crown)
	var rest: Transform3D = body.skeleton.get_bone_global_rest(body.bones.head)
	crown.transform = Transform3D(rest.basis.orthonormalized().inverse(),Vector3.ZERO)
	for side in [-1.,1.]:
		var from := Vector3(side*.07,.2,.02)
		for spec in [[Vector3(side*.2,.34,.12)],[Vector3(side*.36,.34,.06)],[Vector3(side*.3,.3,-.06)]]:
			var to: Vector3 = from+spec[0]*.8
			horn(crown,from,to,.045)
			horn(crown,to,to+Vector3(side*.02,.24,-.2),.03)
			from = to
	leaf(crown)
	# A breath of light goes with it, so that it can be followed in the dark.
	var glow: OmniLight3D = land.open.light(stag,Vector3(0,2.6,0),Color("d6e6ff"),1.7,7.)
	glow.distance_fade_begin = 45.
	net = root(NET)
	for i in 9:
		var a := i*PI/9.
		var arc := Vector3(sin(a),0,cos(a))
		horn(net,arc*1.7+Vector3.UP*.05,Vector3(0,2.3,0),.03,"6a5a40")
		horn(net,-arc*1.7+Vector3.UP*.05,Vector3(0,2.3,0),.03,"6a5a40")
	for h in 3:
		for i in 9:
			var r: float = 1.7*(1.-(.25+h*.22))
			var a := i*TAU/9.
			var b := (i+1)*TAU/9.
			horn(net,Vector3(sin(a)*r,(.25+h*.22)*2.3,cos(a)*r),Vector3(sin(b)*r,(.25+h*.22)*2.3,cos(b)*r),.022,"6a5a40")

func horn(node: Node3D,a: Vector3,b: Vector3,thick: float,tint:="e8dfc8"):
	var part := put(node,(a+b)*.5,Vector3.ONE,tint,1)
	var up := (b-a).normalized()
	var side := up.cross(Vector3.FORWARD if absf(up.z)<.9 else Vector3.RIGHT).normalized()
	part.basis = Basis(side*thick,up*a.distance_to(b),side.cross(up)*thick)

var last_leaf: MeshInstance3D
func leaf(crown: Node3D):
	last_leaf = put(crown,Vector3(0,.62,.02),Vector3(.2,.04,.28),"ffcb78","stone",Vector3(.7,0,0))

# ------------------------------------------------------------ by the step

func dress(o):
	for r in rings:
		r[0].visible = o.step==o.turn(r[1])
	if race==T.DEAD:
		name_.visible = o.pick==1
		for i in 3:
			ghosts[i].visible = o.step==o.turn("graves") and not o.seen(i)
			lamps[i].visible = o.step>o.turn("lamps") or o.step==o.turn("lamps") and o.seen(i)
		candle.visible = o.step==o.turn("watch")
		candle.get_child(1).visible = o.burning>=0.
		candle.get_child(2).visible = o.burning>=0.
		rope.visible = o.step>=o.turn("rope")-1
		return
	if falling<0.:
		scatter(1. if o.told else 0.)
	var woken: int = o.turn("shoots")
	var hunt: int = o.turn("snares")
	var blaze: int = o.turn("fires")
	for i in 3:
		var up: bool = o.step>woken or o.step==woken and o.seen(i)
		shoots[i][0].scale = Vector3.ONE*(1.7 if up else .7)
		shoots[i][1].visible = up
		snares[i].visible = o.step<hunt or o.step==hunt and not o.seen(i)
		fires[i].visible = o.step in [blaze-1,blaze] and not (o.step==blaze and o.seen(i))
	last_leaf.visible = o.pick!=1
	net.visible = o.step in [o.turn("net")-1,o.turn("net")]
	cart.visible = o.step>=blaze
	# The stag is there from when the oak is sung to until the door of Mira.
	var p := NET
	if o.step>=blaze:
		p = plan("drink").at
	if leading(o):
		p = o.plan().marks[o.marks]
	goal = land.terra.on(p.x,p.y)
	if leading(o) and o.marks==0 or not leading(o) and not about(o) or stag.position==Vector3.ZERO:
		stag.position = goal
	elif o.step>=hunt and not leading(o):
		stag.position = goal

func leading(o) -> bool:
	return o.step<o.DONE and o.plan().kind=="lead"

# Is the stag somewhere to be seen?
func about(o) -> bool:
	return o.step<o.DONE and o.step>o.turn("watch")

func shed():
	if race==T.ELF and falling<0.:
		falling = 0.

func scatter(t: float):
	for i in LEAVES:
		var r: Array = rests[i]
		var k := clampf((t-r[3])/(1.-.4),0.,1.)
		var sway := sin(k*9.+r[2])*(1.-k)*k*2.4
		var at: Vector3 = r[0].lerp(r[1],k)+Vector3(sway,0,cos(k*7.+r[2])*(1.-k)*k*2.)
		var tilt := Basis(Vector3.UP,r[2]+k*5.)*Basis(Vector3.RIGHT,-PI*.5*k+(1.-k)*(.6*sin(r[2]*3.)+k*4.*sin(k*11.+r[2])))
		leaves.multimesh.set_instance_transform(i,Transform3D(tilt,at))

func tick(o,g,dt: float):
	if race!=T.ELF:
		return
	if falling>=0. and falling<FALL:
		falling = minf(FALL,falling+dt)
		scatter(falling/FALL)
	if not about(o):
		stag.hide()
		return
	if leading(o):
		var p: Vector2 = o.plan().marks[o.marks]
		goal = land.terra.on(p.x,p.y)
	var way: Vector3 = (goal-stag.position).slide(Vector3.UP)
	still = way.length()<.3
	stag.visible = not g.spirit and stag.position.distance_to(g.hero.position)<110.
	if not stag.visible and still:
		return
	var moved := 0.
	var steer := 0.
	if not still:
		moved = minf(way.length(),9.5*dt)
		var turn := angle_difference(stag.rotation.y,atan2(-way.x,-way.z))
		steer = clampf(turn,-3.*dt,3.*dt)*2.
		stag.rotation.y += steer
		var at := stag.position+way.normalized()*moved
		stag.position = land.terra.on(at.x,at.z)
	elif leading(o):
		# It waits, looking back at whoever follows.
		var back: Vector3 = g.hero.position-stag.position
		steer = clampf(angle_difference(stag.rotation.y,atan2(-back.x,-back.z)),-1.4*dt,1.4*dt)
		stag.rotation.y += steer
	stag.get_node("Stag").pose(dt,moved/.8,steer/maxf(dt,.001))
