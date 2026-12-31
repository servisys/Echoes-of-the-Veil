extends RefCounted

# What stands in the open lands: trees, rocks, houses, camps, the mill, the
# wrecks. Everything is laid out once; distance decides what is drawn.
const Terra = preload("res://lande_terra.gd")
const Hearth = preload("res://hearth.gd")
const Mare = preload("res://mare_scena.gd")
const Isle = preload("res://isola_scena.gd")
const Joiner = preload("res://cart.gd").Joiner
const VIEW := 150.
# Trees stand in squares of twenty metres.
const PLOT := 20.
const CHAPEL := Vector2(-62,-26)
const DEN := Vector2(-104,-18)
const HUT := Vector2(-46,7)
const MILL := Vector2(62,1)
const THIEVES := Vector2(112,-14)
const CIRCLE := Vector2(92,-31)
const STILTS := Vector2(-46,57)
const WRECKS := Vector2(-98,72)
const DROWNED := Vector2(-130,60)
const PRESS := Vector2(50,88)
const VINES := Vector2(102,94)
const FARM := Vector2(126,50)
const BEACONS := [Vector2(-140,14),Vector2(148,12),Vector2(-150,100),Vector2(150,76),Vector2(-312,-25),Vector2(314,-25),Vector2(-312,96),Vector2(312,98),Vector2(-469,33),Vector2(-146,-131),Vector2(-314,-134),Vector2(148,-132),Vector2(316,-68),Vector2(-152,180),Vector2(-315,180),Vector2(153,180),Vector2(316,180)]
# The far lands.
const LODGE := Vector2(-200,-9)
const LAIR := Vector2(-252,-22)
const OLD_OAK := Vector2(-300,4)
const POACHERS := Vector2(-232,17)
const SHRINE := Vector2(-168,-22)
const FOLD := Vector2(206,-6)
const TOLLHOUSE := Vector2(262,-17)
const HARVEST := Vector2(300,8)
const WELL := Vector2(184,-23)
const HERMIT := Vector2(-206,64)
const HULKS := Vector2(-250,76)
const MUD := Vector2(-181,46)
const LANTERNS := [Vector2(-187,99),Vector2(-248,102),Vector2(-290,54)]
const KEEPER := Vector2(206,72)
const GRAVES := Vector2(236,94)
const VILLA := Vector2(284,58)
const KILN := Vector2(184,99)
var terra
var rng := RandomNumberGenerator.new()
var stage := Node3D.new()
var sails: Node3D
var fires := []
var smoke := []
var grass := []
var chests := []
var lamps := []
var land
var monte := preload("res://monte_scena.gd").new()
var cenere := preload("res://cenere_scena.gd").new()
var sale := preload("res://sale_scena.gd").new()
var viva := preload("res://valbruma_scena.gd").new()
# What the other living lands add, by name (contrade.gd).
# Those beyond the roads: rules and scenery, built by their own land.
const AWAY := {"nevi":[preload("res://nevi_vita.gd"),preload("res://nevi_vita_scena.gd")],"palude":[preload("res://palude_vita.gd"),preload("res://palude_vita_scena.gd")],"alba":[preload("res://alba_vita.gd"),preload("res://alba_vita_scena.gd")],"largo":[preload("res://largo_vita.gd"),preload("res://largo_vita_scena.gd")],"arcipelago":[preload("res://arcipelago_vita.gd"),preload("res://arcipelago_vita_scena.gd")]}
var vite := {"pineta":preload("res://pineta_vita_scena.gd").new(),"campi":preload("res://campi_vita_scena.gd").new(),"selva":preload("res://selva_vita_scena.gd").new(),"piana":preload("res://piana_vita_scena.gd").new(),"delta":preload("res://delta_vita_scena.gd").new(),"colli":preload("res://colli_vita_scena.gd").new(),"cenere":preload("res://cenere_vita_scena.gd").new(),"sale":preload("res://sale_vita_scena.gd").new(),"monte":preload("res://monte_vita_scena.gd").new(),"borgo":preload("res://borgo_vita_scena.gd").new()}
const LIFE := {"borgo":preload("res://borgo_vita.gd"),"pineta":preload("res://pineta_vita.gd"),"campi":preload("res://campi_vita.gd"),"selva":preload("res://selva_vita.gd"),"piana":preload("res://piana_vita.gd"),"delta":preload("res://delta_vita.gd"),"colli":preload("res://colli_vita.gd"),"cenere":preload("res://cenere_vita.gd"),"sale":preload("res://sale_vita.gd"),"monte":preload("res://monte_vita.gd")}
# Shapes of the trees, near, middle and far, with their material.
var kinds := {}
var trees := {"pine":[],"oak":[],"cypress":[],"snag":[]}
var crows: MultiMeshInstance3D

# Before the shared materials are made: only plain shapes.
func build(where,ground):
	land = where
	terra = ground
	rng.seed = 1925
	land.add_child(stage)
	stage.name = "OpenLands"

func spot(p: Vector2) -> Vector3:
	return terra.on(p.x,p.y)

func root(p: Vector2,turn:=0.) -> Node3D:
	var node := Node3D.new()
	stage.add_child(node)
	node.position = spot(p)
	node.rotation.y = turn
	return node

func put(node: Node3D,at: Vector3,size: Vector3,tint,kind="box",turn:=Vector3.ZERO) -> MeshInstance3D:
	var part = land.shape(node,at,size,tint,kind)
	part.rotation = turn
	return part

# A lantern of iron and horn. The height of the glass tells its paint that a
# flame burns inside (leaded_glass.gdshader).
func burner(node: Node3D,at: Vector3,hung:=false):
	put(node,at,Vector3(.25,.342,.25),"ffcb78",1)
	for i in 4:
		put(node,at+Vector3(.115,0,.115).rotated(Vector3.UP,i*PI*.5),Vector3(.03,.36,.03),"2b2a35")
	put(node,at-Vector3.UP*.19,Vector3(.31,.05,.31),"3a3230",1)
	put(node,at+Vector3.UP*.25,Vector3(.40,.18,.40),"2b2a35",0)
	put(node,at+Vector3.UP*.17,Vector3(.31,.04,.31),"3a3230",1)
	if hung:
		put(node,at+Vector3.UP*.37,Vector3(.03,.12,.03),"2b2a35")

# One draw for each shape, wherever it is seen from.
func seal(node: Node3D,far:=VIEW):
	land.scenery.settle(node,false)
	for part in node.get_children():
		if part is GeometryInstance3D and part.visibility_range_end==0.:
			part.visibility_range_end = far

func wall(p: Vector2,radius: float):
	terra.block(Vector3(p.x,0,p.y),radius)

# Blocks a rectangle that may be turned, with a row of circles.
func fence(node: Node3D,a: Vector3,b: Vector3,radius: float):
	var n := maxi(1,ceili(a.distance_to(b)/(radius*1.2)))
	for i in n+1:
		var p: Vector3 = node.transform*a.lerp(b,float(i)/n)
		wall(Vector2(p.x,p.z),radius)

func plant(wilds,grain: Texture2D):
	var chart: ImageTexture = terra.survey(sward)
	land.get_node("CrossingWater").material_override.set_shader_parameter("chart",chart)
	for mesh in terra.meshes(tint):
		var node := MeshInstance3D.new()
		node.mesh = mesh
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		stage.add_child(node)
		node.material_override = land.soil
	carpet(chart)
	hunters()
	fields()
	marsh()
	vineyard()
	high_wood()
	plain()
	delta()
	hills()
	for i in BEACONS.size():
		beacon(BEACONS[i],i)
	posts()
	stones(grain)
	forest(wilds)
	monte.build(self,grain,wilds)
	cenere.build(self,grain,wilds)
	sale.build(self,grain,wilds)
	viva.build(self)
	for id in vite:
		vite[id].build(self,LIFE[id].new())
	birds()

# ---------------------------------------------------------------- ground

# Density and kind of the grass.
func sward(x: float,z: float) -> Vector2:
	var h: float = terra.at(x,z)
	var mid: float = Terra.river(x)
	if z<Terra.Cenere.MIDDLE and x>Terra.Monte.EDGE:
		# Straw in tufts, never where the fire still lives below.
		return Vector2(clampf(.1+1.5*terra.detail.get_noise_2d(x*1.1,z*1.1+700.),0.,.55)*(1.-smoothstep(.1,.5,terra.track(x,z))),0.)
	if z>Terra.Sale.MIDDLE-2. and x>Terra.Monte.EDGE:
		# Nothing grows in salt, but for the edge of the one spring.
		return Vector2(.9*smoothstep(13.,7.,Vector2(x-sale.OASIS.x,z-sale.OASIS.y).length())*(1.-smoothstep(.1,.5,terra.track(x,z))),0.)
	if x<Terra.Monte.EDGE:
		# Grass as far as the snow, never on bare rock.
		return Vector2(0. if h<-.3 or terra.sheer(x,z) else .7*(1.-smoothstep(.25,.8,terra.track(x,z)))*smoothstep(62.,40.,h),0.)
	if h<-.45 or Terra.TABLE.has_point(Vector2(x,z)):
		return Vector2.ZERO
	var thin: float = 1.-smoothstep(.25,.8,terra.track(x,z))
	var n: float = terra.detail.get_noise_2d(x*1.4+300.,z*1.4)
	if x<0. and z<mid:
		return Vector2(clampf(.55+.8*n,.12,.9)*thin,0.)
	if z<mid:
		return Vector2(thin,wheat(x,z))
	if x<0.:
		# Reeds at the edge of the pools.
		return Vector2(thin*.9,smoothstep(.45,-.2,h)*.75)
	return Vector2(clampf(.75+.6*n,.3,1.)*thin,0.)

# The wheat that stands today: none where people live since.
func wheat(x: float,z: float) -> float:
	var here := field(x,z)
	if here>0.:
		for one in Terra.Valle.CLEAR:
			here = minf(here,smoothstep(one[1]-2.,one[1]+1.,Vector2(x,z).distance_to(one[0])))
	return here

func field(x: float,z: float) -> float:
	for f in [Rect2(28,-32,40,20),Rect2(104,12,34,8),Rect2(122,-32,40,26),Rect2(212,-34,36,20),Rect2(274,13,48,9),Rect2(190,11,34,14),Rect2(276,-34,26,20)]:
		if f.grow(1.).has_point(Vector2(x,z)):
			var clear := 1.
			for p in Terra.PADS:
				clear = minf(clear,smoothstep(p.z-2.,p.z+1.,Vector2(x-p.x,z-p.y).length()))
			return clear
	return 0.

# Mud and dry field.
func tint(x: float,z: float) -> Vector2:
	if x<Terra.Monte.EDGE-6. or z<Terra.RIM or z>Terra.Sale.MIDDLE-2.:
		return Vector2.ZERO
	var mid: float = Terra.river(x)
	if x<0. and z>mid:
		return Vector2(smoothstep(1.6,-.1,terra.at(x,z)),0.)*smoothstep(14.,42.,absf(x))
	if x>0. and z<mid:
		return Vector2(0.,.45+.55*wheat(x,z))*smoothstep(14.,30.,absf(x))
	if x>0.:
		return Vector2(0.,.35)*smoothstep(14.,30.,absf(x))
	return Vector2.ZERO

func carpet(chart: ImageTexture):
	for layer in 2:
		var side := [24.,46.][layer] as float
		var many := MultiMesh.new()
		many.transform_format = MultiMesh.TRANSFORM_3D
		many.mesh = [land.scenery.near_grass,land.scenery.far_grass][layer]
		many.instance_count = [2500,6200][layer]
		for i in many.instance_count:
			many.set_instance_transform(i,Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3.ONE*rng.randf_range(.75,1.75)),Vector3(rng.randf()*side,0,rng.randf()*side)))
		var node := MultiMeshInstance3D.new()
		node.multimesh = many
		var m := ShaderMaterial.new()
		m.shader = preload("res://tuft.gdshader")
		m.set_shader_parameter("chart",chart)
		m.set_shader_parameter("side",side)
		m.set_shader_parameter("inner",12. if layer else 0.)
		m.set_shader_parameter("outer",23. if layer else 40.)
		node.material_override = m
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.custom_aabb = AABB(Vector3(-400,-40,-400),Vector3(800,80,800))
		stage.add_child(node)
		land.meadow.append(node)
		grass.append(node)

# ---------------------------------------------------------------- houses

func cottage(p: Vector2,turn: float,burnt:=false):
	var r := root(p,turn)
	var plaster := "9e8170" if not burnt else "5a5868"
	put(r,Vector3(0,.3,0),Vector3(6.2,.9,5.2),"676379")
	put(r,Vector3(0,1.75,-2.35),Vector3(5.8,2.3,.24),plaster)
	for s in [-1,1]:
		put(r,Vector3(s*2.8,1.75,0),Vector3(.24,2.3,4.8),plaster)
		put(r,Vector3(s*1.95,1.75,2.35),Vector3(1.9,2.3,.24),plaster)
		for z in [-2.4,2.4]:
			put(r,Vector3(s*2.85,1.75,z),Vector3(.3,2.6,.3),"493137")
		put(r,Vector3(s*.95,1.75,2.42),Vector3(.2,2.4,.24),"392b30")
		put(r,Vector3(s*1.75,1.75,2.5),Vector3(1.7,.16,.12),"493137",  "box",Vector3(0,0,s*.75))
	put(r,Vector3(0,2.95,2.42),Vector3(5.9,.24,.26),"392b30")
	put(r,Vector3(0,2.95,-2.42),Vector3(5.9,.24,.26),"392b30")
	if burnt:
		# Only ribs of the roof are left.
		for i in 6:
			for s in [-1,1]:
				if (i+s)%3:
					put(r,Vector3(-2.6+i*1.04,3.85,s*1.25),Vector3(.17,.17,3.1),"342730","box",Vector3(s*.72,0,.03*i))
		put(r,Vector3(0,4.85,0),Vector3(5.6,.2,.2),"342730","box",Vector3(0,0,.05))
		for i in 7:
			put(r,Vector3(rng.randf_range(-2,2),.85+.1*i,rng.randf_range(-1.6,1.6)),Vector3(.18,.18,rng.randf_range(1.4,3.)),"342730","box",Vector3(rng.randf_range(-.4,.4),rng.randf()*3.,0))
	else:
		for i in 7:
			put(r,Vector3(0,3.15+i*.25,0),Vector3(5.7,.26,4.7-i*.64),plaster)
		for s in [-1,1]:
			for i in 9:
				put(r,Vector3(0,3.02+i*.235,s*(3.05-i*.34)),Vector3(6.9,.1,.52),"393748" if i%2 else "3f394a","box",Vector3(s*.6,0,0))
		put(r,Vector3(0,5.12,0),Vector3(7.,.17,.3),"282939")
		put(r,Vector3(0,1.6,2.46),Vector3(1.5,2.1,.14),"633e32")
		for s in [-1,1]:
			put(r,Vector3(s*2.,1.8,2.52),Vector3(.8,.9,.08),"35262e")
			put(r,Vector3(s*2.,1.8,2.57),Vector3(.62,.72,.05),"ffcb78")
			put(r,Vector3(s*2.,1.8,2.61),Vector3(.06,.8,.05),"392b30")
		put(r,Vector3(1.9,4.7,-1.2),Vector3(.8,2.6,.8),"544850")
		put(r,Vector3(1.9,6.05,-1.2),Vector3(1.,.2,1.),"494453")
	put(r,Vector3(0,.28,3.1),Vector3(1.9,.36,1.1),"74676a")
	fence(r,Vector3(-2.2,0,-1.6),Vector3(2.2,0,-1.6),1.6)
	fence(r,Vector3(-2.2,0,1.4),Vector3(2.2,0,1.4),1.6)
	var box: AABB = r.transform*AABB(Vector3(-3.2,-.5,-2.8),Vector3(6.4,5.2,5.6))
	land.buildings.append(box)
	seal(r)
	return r

func campfire(p: Vector2,size:=.55) -> Node3D:
	var r := root(p)
	Hearth.bed(land,r,Vector3(0,.04,0),size,size*3.)
	light(r,Vector3(0,1.2,0),Color("ff9a48"),2.1,8.)
	seal(r,70.)
	wall(p,size*.9)
	return r

func light(parent: Node3D,at: Vector3,color: Color,force: float,reach: float) -> OmniLight3D:
	var lamp := OmniLight3D.new()
	parent.add_child(lamp)
	lamp.position = at
	lamp.light_color = color
	lamp.light_energy = force
	lamp.omni_range = reach
	lamp.distance_fade_enabled = true
	lamp.distance_fade_begin = 20.
	lamp.distance_fade_length = 8.
	return lamp

func joined(p: Vector2,turn: float,make: Callable,far:=110.) -> Node3D:
	var r := root(p,turn)
	var j := Joiner.new()
	j.soft = true
	make.call(j)
	j.finish(r)
	for part in r.get_children():
		if part is GeometryInstance3D:
			part.visibility_range_end = far
	return r

# A tent of patched cloth on crossed poles.
func tent(p: Vector2,turn: float):
	joined(p,turn,func(j):
		for s in [-1,1]:
			for i in 5:
				var a := Vector3(s*1.55,.05,-1.7+i*.7)
				j.box("sack",Vector3(s*.8,1.02,-1.7+i*.72+.3),Vector3(.05,2.48,.76),Vector3(0,.02*sin(i*3.),s*(.68+.02*sin(i*2.))))
				if i%2==0:
					j.bar("dark",a,Vector3(-s*.16,2.25,a.z),.045)
		j.bar("dark",Vector3(0,2.05,-1.95),Vector3(0,2.05,1.9),.05)
		j.box("straw",Vector3(0,.1,-.3),Vector3(1.6,.14,2.4))
		j.blob("sack",Vector3(.4,.3,-1.1),Vector3(.5,.36,.4)))
	wall(p,1.5)

func barrel_stack(p: Vector2,turn: float):
	joined(p,turn,func(j):
		for spec in [Vector3(0,.45,0),Vector3(1.05,.45,.1),Vector3(.5,1.25,.05)]:
			j.bar("wood",spec+Vector3(0,0,-.55),spec+Vector3(0,0,.55),.42,.42,12)
			for z in [-.36,.36]:
				j.bar("iron",spec+Vector3(0,0,z-.03),spec+Vector3(0,0,z+.03),.445,.445,12))
	wall(p,1.1)

# --------------------------------------------------- the old pine wood

func hunters():
	cottage(HUT+Vector2(-1.5,-1.5),.5)
	# The mound where charcoal is made, always smouldering.
	var m := root(HUT+Vector2(6.4,-3.))
	for i in 3:
		put(m,Vector3(0,.35+i*.55,0),Vector3(3.8-i*1.1,1.2,3.8-i*1.1),["2f2a2c","342730","2f2a2c"][i],"stone",Vector3(0,i,0))
	Hearth.coals(m,Vector3(0,2.12,0),.4)
	seal(m)
	wall(HUT+Vector2(6.4,-3.),2.)
	fume(HUT+Vector2(6.4,-3.),2.2)
	joined(HUT+Vector2(3.2,4.6),.9,func(j):
		for i in 9:
			var k := i if i<4 else (i-4 if i<7 else i-7)
			var y := .22 if i<4 else (.58 if i<7 else .94)
			var x := (k-(1.5 if i<4 else (1. if i<7 else .5)))*.42
			j.bar("wood",Vector3(x,y,-1.1),Vector3(x,y,1.1),.2,.2,8))
	wall(HUT+Vector2(3.2,4.6),1.1)
	# The den: slabs of rock leaning over a dark hole.
	var d := root(DEN,PI*.5)
	for spec in [[Vector3(-3.2,1.2,-5),Vector3(3.6,4.6,4.4),.3],[Vector3(3.2,1.2,-5),Vector3(3.8,4.2,4.2),-.35],[Vector3(0,3.6,-5.4),Vector3(8.4,2.2,5.),.05],[Vector3(-6.2,.4,-3.),Vector3(3.,2.4,2.6),.6],[Vector3(6.4,.3,-2.8),Vector3(2.6,2.,2.8),.2]]:
		put(d,spec[0],spec[1],"4a4a56","stone",Vector3(.1,spec[2],spec[2]*.4))
	put(d,Vector3(0,1.1,-4.6),Vector3(3.6,2.6,2.),"110d0c","stone")
	for i in 26:
		var a := rng.randf()*TAU
		var gap := rng.randf_range(1.,5.5)
		put(d,Vector3(sin(a)*gap,.06,cos(a)*gap),Vector3(.09,.09,rng.randf_range(.3,.75)),"b0a48e",1,Vector3(PI*.5,rng.randf()*3.,0))
	fence(d,Vector3(-5.5,0,-5),Vector3(5.5,0,-5),2.2)
	seal(d)
	# The chapel nobody serves any more.
	var c := root(CHAPEL)
	for s in [-1,1]:
		for i in 5:
			var tall: float = [4.4,3.1,4.6,1.7,3.8][(i+int(s>0))%5]
			put(c,Vector3(s*3.4,tall*.5,-4.5+i*1.9),Vector3(.7,tall,1.86),"515164")
			put(c,Vector3(s*3.85,tall*.3,-3.6+i*1.9),Vector3(.7,tall*.6,.6),"646072")
		put(c,Vector3(s*2.3,2.6,4.4),Vector3(2.2,5.2,.7),"515164")
		put(c,Vector3(s*.75,5.7,4.4),Vector3(1.9,.5,.7),"646072","box",Vector3(0,0,-s*.72))
		for i in 3:
			put(c,Vector3(s*1.8,.3,-1.6+i*1.7),Vector3(1.7,.1,.4),"64504a","box",Vector3(0,rng.randf_range(-.2,.2),0))
			put(c,Vector3(s*1.8,.14,-1.6+i*1.7),Vector3(1.4,.28,.12),"493137")
	put(c,Vector3(0,3.2,-5.4),Vector3(7.4,6.4,.7),"515164")
	put(c,Vector3(0,3.7,-5.02),Vector3(1.1,3.,.08),"79fff1")
	put(c,Vector3(0,3.7,-4.97),Vector3(.12,3.1,.08),"494453")
	put(c,Vector3(0,.06,-.4),Vector3(6.6,.14,10.4),"676379")
	put(c,Vector3(0,.5,-3.7),Vector3(1.9,.9,.9),"646072")
	fence(c,Vector3(-3.4,0,-5),Vector3(-3.4,0,4.4),.75)
	fence(c,Vector3(3.4,0,-5),Vector3(3.4,0,4.4),.75)
	fence(c,Vector3(-3.4,0,-5.3),Vector3(3.4,0,-5.3),.75)
	fence(c,Vector3(2.,0,4.4),Vector3(3.4,0,4.4),.65)
	fence(c,Vector3(-3.4,0,4.4),Vector3(-2.,0,4.4),.65)
	light(c,Vector3(0,2.4,-3.6),Color("7fe8e0"),1.6,8.)
	seal(c)
	chest(CHAPEL+Vector2(1.7,-2.4),0)
	chest(DEN+Vector2(-2.4,2.6),1)

# ------------------------------------------------------ the open fields

func fields():
	mill()
	cottage(MILL+Vector2(-7.,-3.5),.9)
	for spec in [[MILL+Vector2(5.5,4.5),.7],[Vector2(47,-22),2.],[Vector2(52,-13),.2],[Vector2(160,-27),1.2],[Vector2(118,17),2.2],[Vector2(162,-18),.4]]:
		rick(spec[0],spec[1])
	# The camp of the toll men, with what they took.
	tent(THIEVES+Vector2(-5.5,-4),.6)
	tent(THIEVES+Vector2(4.8,-5.5),-.5)
	tent(THIEVES+Vector2(6.6,2.5),-1.6)
	campfire(THIEVES)
	barrel_stack(THIEVES+Vector2(-6.2,2.8),.4)
	chest(THIEVES+Vector2(0,-5.6),2)
	tent(Vector2(41,-22),.2)
	campfire(Vector2(39,-18),.4)
	# Six stones older than the abbey.
	var ring := root(CIRCLE)
	for i in 7:
		var a := i*TAU/7.
		var node := MeshInstance3D.new()
		node.mesh = Isle.menhir(20+i)
		node.material_override = land.scenery.lit
		ring.add_child(node)
		node.position = Vector3(sin(a)*5.4,-.15,cos(a)*5.4)
		node.rotation = Vector3(.05*sin(i*3.),a,.06*cos(i*5.))
		node.scale = Vector3.ONE*(.95+.12*sin(i*2.))
		node.visibility_range_end = VIEW
		node.set_meta("apart",true)
		wall(CIRCLE+Vector2(sin(a),cos(a))*5.4,.75)
	put(ring,Vector3(0,.12,0),Vector3(2.2,.3,2.2),"515164",.9)
	put(ring,Vector3(0,.5,0),Vector3(.7,.9,.5),"646072","stone")
	seal(ring)
	chest(CIRCLE+Vector2(7.6,2.6),3)
	# Dry walls between one field and the next.
	for line in [[Vector2(26,-10),Vector2(26,-34)],[Vector2(70,-10),Vector2(70,-34)],[Vector2(103,20.5),Vector2(103,8.6)],[Vector2(120,-6),Vector2(120,-32)],[Vector2(28,-34.5),Vector2(66,-34.5)],[Vector2(139,20),Vector2(139,15)]]:
		drystone(line[0],line[1])

func mill():
	var r := root(MILL,.35)
	for i in 6:
		put(r,Vector3(0,.8+i*1.5,0),Vector3(5.6-i*.42,1.52,5.6-i*.42),"8d8279" if i>1 else "676379",.93)
	put(r,Vector3(0,9.4,0),Vector3(3.7,.3,3.7),"493137",1)
	put(r,Vector3(0,10.7,0),Vector3(4.1,2.6,4.1),"393748",0)
	put(r,Vector3(0,1.2,2.72),Vector3(1.3,2.3,.3),"633e32")
	put(r,Vector3(0,2.45,2.74),Vector3(1.7,.22,.4),"493137")
	for spec in [Vector3(0,4.6,2.36),Vector3(0,7.2,2.)]:
		put(r,spec,Vector3(.75,1.,.2),"35262e")
		put(r,spec+Vector3(0,0,.09),Vector3(.55,.8,.1),"ffcb78")
	put(r,Vector3(0,9.2,2.2),Vector3(.4,.4,1.8),"392b30",1,Vector3(PI*.5,0,0))
	seal(r,230.)
	sails = Node3D.new()
	r.add_child(sails)
	sails.position = Vector3(0,9.2,3.1)
	var j := Joiner.new()
	j.soft = true
	for k in 4:
		var turn := Basis(Vector3.BACK,k*PI*.5)
		j.bar("dark",Vector3.ZERO,turn*Vector3(0,7.2,0),.12,.06)
		for i in 8:
			var at := turn*Vector3(.62,1.7+i*.72,.05)
			j.box("dark",at,Vector3(1.3,.06,.06),Vector3(0,0,k*PI*.5))
		if k!=2:
			# One sail has lost its cloth.
			j.box("sack",turn*Vector3(.66,4.2,.02),Vector3(1.15,5.2,.03),Vector3(0,0,k*PI*.5))
		j.bar("dark",turn*Vector3(1.24,1.5,.05),turn*Vector3(1.24,6.9,.05),.04)
	j.finish(sails)
	for part in sails.get_children():
		part.visibility_range_end = 230.
	wall(MILL,3.4)
	land.buildings.append(AABB(r.position-Vector3(2.4,0,2.4),Vector3(4.8,10,4.8)))

func rick(p: Vector2,turn: float):
	joined(p,turn,func(j):
		for i in 5:
			j.blob("straw",Vector3(0,.55+i*.55,0),Vector3(3.2-i*.5,1.3,3.2-i*.5),i*.8)
		j.bar("dark",Vector3(0,2.6,0),Vector3(.05,3.9,0),.05)
		for i in 26:
			var a := rng.randf()*TAU
			j.box("straw",Vector3(sin(a)*1.6,.12,cos(a)*1.6),Vector3(.04,.03,.7),Vector3(0,rng.randf()*3.,0)))
	wall(p,1.6)

func drystone(a: Vector2,b: Vector2):
	var r := root(a)
	var length := a.distance_to(b)
	var way := (b-a)/length
	var n := int(length/.85)
	for i in n:
		var p := a+way*(i+.5)*length/n
		if terra.worn(p.x,p.y)>.12 or i%13==7:
			continue
		# The dice are thrown also for stones that a village took away, so that
		# nothing drawn after them moves.
		var gone: bool = terra.track(p.x,p.y)>.12 or Terra.Valle.clear(p)
		var y: float = terra.at(p.x,p.y)-r.position.y
		for k in 2:
			var size := Vector3(rng.randf_range(.85,1.15),.46,rng.randf_range(.5,.7))
			var shade: String = ["6b6878","5a5868","74707e"][rng.randi()%3]
			var turn := atan2(-way.y,way.x)+rng.randf_range(-.3,.3)
			if not gone:
				put(r,Vector3(p.x-a.x,y+.22+k*.36,p.y-a.y),size,shade,"stone",Vector3(0,turn,0))
		if i%2==0 and not gone:
			wall(p,.62)
	seal(r,110.)

# ------------------------------------------------------------ the marsh

func marsh():
	# A house on stilts and its landing.
	var c := STILTS+Vector2(-3.,-3.5)
	for i in 8:
		wall_post(c+Vector2(-2.6+(i%4)*1.75,-2.3 if i<4 else 2.3))
	cottage(c,.35)
	joined(STILTS+Vector2(3.4,-5.5),0.,func(j):
		for i in 11:
			j.box("wood" if i%3 else "dark",Vector3(0,.22,-i*.62),Vector3(1.9,.08,.55),Vector3(0,.03*sin(i*4.),0))
		for z in [0.,-3.1,-6.2]:
			for s in [-1,1]:
				j.bar("dark",Vector3(s*.95,-1.6,z),Vector3(s*.95,1.05,z),.09))
	net(STILTS+Vector2(5.4,2.4),.4)
	campfire(STILTS+Vector2(1.6,3.2),.42)
	for spec in [[Vector2(-41,46),1.1],[Vector2(-74,56),2.3],[Vector2(-116,70),.4],[Vector2(-104,62),1.9]]:
		var skiff := MeshInstance3D.new()
		skiff.mesh = Isle.hull()
		skiff.material_override = Isle.timber()
		skiff.visibility_range_end = 90.
		stage.add_child(skiff)
		skiff.position = spot(spec[0])+Vector3.UP*.02
		skiff.position.y = maxf(skiff.position.y,-.72)
		skiff.rotation = Vector3(.06,spec[1],.22)
		wall(spec[0],1.1)
	# River barges that never reached the lake.
	for spec in [[WRECKS+Vector2(-9.5,-2),14.,.35,3],[WRECKS+Vector2(9,7),11.,2.2,8]]:
		var ship := MeshInstance3D.new()
		ship.mesh = Mare.wreck(spec[3],spec[1],spec[1]*.27,spec[1]*.2,.3,true)
		ship.material_override = barge()
		ship.visibility_range_end = VIEW
		stage.add_child(ship)
		ship.position = spot(spec[0])-Vector3.UP*.3
		ship.rotation = Vector3(.04,spec[2],.17)
		var way := Vector2(sin(spec[2]),cos(spec[2]))
		for i in 7:
			wall(spec[0]+way*(i/6.-.5)*spec[1]*.86,spec[1]*.13)
	chest(WRECKS+Vector2(-2.6,6.4),4)
	# Only the bell tower of the flooded church is still dry.
	var t := root(DROWNED,.3)
	for i in 7:
		put(t,Vector3(.12*i,.6+i*1.5,0),Vector3(3.5-.1*i,1.52,3.5-.1*i),"515164" if i%2 else "494453","box",Vector3(0,0,-.08))
	for s in [-1,1]:
		for q in [-1,1]:
			put(t,Vector3(.95+s*1.2,11.6,q*1.2),Vector3(.5,2.6,.5),"646072","box",Vector3(0,0,-.08))
	put(t,Vector3(1.1,14.2,0),Vector3(3.9,3.,3.9),"393748",0,Vector3(0,0,-.08))
	put(t,Vector3(1.,11.7,0),Vector3(1.3,1.5,1.3),"8c5422",.55)
	for i in 6:
		put(t,Vector3(-3.4-i*1.7,.5+.35*sin(i*2.),2.2*(1 if i%2 else -1)),Vector3(1.6,1.2+.9*absf(sin(i*3.)),.7),"515164","box",Vector3(.1,.2,.12))
	wall(DROWNED,2.4)
	land.buildings.append(AABB(t.position-Vector3(1.9,0,1.9),Vector3(3.8,12,3.8)))
	seal(t,220.)
	chest(DROWNED+Vector2(-4.6,3.4),5)
	campfire(Vector2(-60,97),.4)

func wall_post(p: Vector2):
	var r := root(p)
	put(r,Vector3(0,-.4,0),Vector3(.3,2.4,.3),"392b30",1)
	seal(r,70.)

func net(p: Vector2,turn: float):
	joined(p,turn,func(j):
		for s in [-1,1]:
			j.bar("dark",Vector3(s*1.7,-.2,0),Vector3(s*1.7,2.1,0),.07)
		j.bar("dark",Vector3(-1.8,2.,0),Vector3(1.8,2.,0),.05)
		for i in 15:
			j.bar("sack",Vector3(-1.6+i*.228,1.98,0),Vector3(-1.6+i*.228+.1,.55+.12*sin(i*1.3),.05),.011,-1.,4)
		for i in 7:
			j.bar("sack",Vector3(-1.6,.75+i*.18,.02),Vector3(1.6,.72+i*.18+.05*sin(i*2.),.03),.01,-1.,4))

static func barge() -> StandardMaterial3D:
	var wood := StandardMaterial3D.new()
	wood.albedo_texture = preload("res://assets/characters/staff_color.webp")
	wood.uv1_triplanar = true
	wood.uv1_scale = Vector3(.5,.5,.5)
	wood.vertex_color_use_as_albedo = true
	wood.albedo_color = Color("8a7a70")
	wood.roughness = .8
	wood.cull_mode = BaseMaterial3D.CULL_DISABLED
	return wood

# -------------------------------------------------------- the vineyards

func vineyard():
	cottage(PRESS+Vector2(-5.,3.5),PI*.5)
	barrel_stack(PRESS+Vector2(3.6,4.6),.3)
	barrel_stack(PRESS+Vector2(5.6,2.6),1.4)
	# The screw press under its beam.
	var r := root(PRESS+Vector2(1.4,6.6))
	for s in [-1,1]:
		put(r,Vector3(s*1.2,1.4,0),Vector3(.32,2.8,.32),"493137")
	put(r,Vector3(0,2.75,0),Vector3(3.,.36,.42),"392b30")
	put(r,Vector3(0,.5,0),Vector3(1.9,.9,1.9),"64504a",1)
	put(r,Vector3(0,1.8,0),Vector3(.24,2.,.24),"6d554b",1)
	put(r,Vector3(0,1.15,0),Vector3(1.6,.2,1.6),"664638",1)
	wall(PRESS+Vector2(1.4,6.6),1.4)
	seal(r)
	cottage(FARM+Vector2(3.5,-3.),-.4,true)
	cottage(FARM+Vector2(-6.,3.),1.3,true)
	campfire(FARM+Vector2(-.5,1.6),.5)
	chest(FARM+Vector2(5.5,3.4),6)
	chest(VINES+Vector2(5.4,4.6),7)
	# Rows of old vines follow the steps of the hill.
	var plants := []
	for field in [Rect2(20,88,20,22),Rect2(63,88,28,14),Rect2(84,72,14,12),Rect2(112,80,28,28),Rect2(110,64,20,10),Rect2(70,67,14,11),Rect2(166,74,13,16),Rect2(246,66,22,30),Rect2(212,66,14,16),Rect2(262,90,34,18)]:
		var x: float = field.position.x
		while x<field.end.x:
			var z: float = field.position.y
			while z<field.end.y:
				var p := Vector2(x+rng.randf_range(-.12,.12),z)
				if roomy(p,1.2,.12):
					var one := Transform3D(Basis(Vector3.UP,rng.randf_range(-.2,.2)).scaled(Vector3(1.,rng.randf_range(.85,1.15),1.)),spot(p))
					if not Terra.cleared(p):
						plants.append(one)
						if int(z*10.)%3==0:
							wall(p,.42)
				z += 1.55
			x += 3.3
	var vine := vine_mesh()
	var plots := {}
	for t in plants:
		var slot := Vector2i(floori(t.origin.x/28.),floori(t.origin.z/28.))
		if not plots.has(slot):
			plots[slot] = []
		plots[slot].append(t)
	for slot in plots:
		var node := scatter(vine,plots[slot],0.,72.)
		node.material_override = land.wild_leaves

func vine_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tri := func(a: Vector3,b: Vector3,c: Vector3,tint_: Color):
		st.set_color(tint_)
		st.set_normal(Vector3(0,.8,.6))
		st.add_vertex(a)
		st.add_vertex(b)
		st.add_vertex(c)
	var bark := Color("3a2c24")
	for k in 3:
		var a := k*TAU/3.
		var s := Vector3(sin(a),0,cos(a))*.06
		tri.call(s,s.rotated(Vector3.UP,TAU/3.),Vector3(.1,1.05,0),bark)
	for z in [-.78,.78]:
		tri.call(Vector3(-.03,1.02,0),Vector3(.03,1.08,0),Vector3(0,1.12,z),bark)
	var local := RandomNumberGenerator.new()
	local.seed = 5
	for i in 34:
		var at := Vector3(local.randf_range(-.24,.24),local.randf_range(.62,1.5),local.randf_range(-.8,.8))
		var out := Vector3(local.randf_range(-1,1),local.randf_range(-.6,.5),local.randf_range(-1,1)).normalized()*local.randf_range(.13,.23)
		var over := out.cross(Vector3.UP).normalized()*.13
		var shade: Color = [Color("6d3a24"),Color("8a5a2a"),Color("5a5a2c"),Color("7a2f28")][local.randi()%4]
		tri.call(at-over,at+over,at+out,shade)
		tri.call(at-over,at+out,at-out*.5+Vector3.UP*.1,shade.darkened(.25))
	return st.commit()

# ------------------------------------------------------- the high wood

func high_wood():
	cottage(LODGE+Vector2(-2.,-2.),.7)
	# Skins drying, and wood for the winter.
	joined(LODGE+Vector2(5.4,-3.6),-.5,func(j):
		for s in [-1,1]:
			j.bar("dark",Vector3(s*1.5,-.1,0),Vector3(s*1.5,2.1,0),.07)
		j.bar("dark",Vector3(-1.7,2.,0),Vector3(1.7,2.,0),.05)
		for i in 3:
			j.box("sack" if i%2 else "wood",Vector3(-1.+i,1.25,.02),Vector3(.72,1.3,.03),Vector3(0,0,.05*sin(i*3.))))
	wall(LODGE+Vector2(5.4,-3.6),1.2)
	campfire(LODGE+Vector2(1.8,5.2),.42)
	# A second den, wider: here the pack was born.
	var d := root(LAIR,PI*.75)
	for spec in [[Vector3(-3.6,1.4,-5),Vector3(4.2,5.4,4.6),.3],[Vector3(3.4,1.1,-5.4),Vector3(4.4,4.4,4.8),-.4],[Vector3(0,4.1,-6),Vector3(9.4,2.4,5.6),-.06],[Vector3(-7.,.5,-3.4),Vector3(3.4,2.8,3.),.6],[Vector3(6.8,.4,-3.),Vector3(3.2,2.2,3.),.2]]:
		put(d,spec[0],spec[1],"464652","stone",Vector3(.1,spec[2],spec[2]*.4))
	put(d,Vector3(0,1.3,-5.),Vector3(3.6,3.,2.),"110d0c","stone")
	for i in 30:
		var a := rng.randf()*TAU
		var gap := rng.randf_range(1.,6.5)
		put(d,Vector3(sin(a)*gap,.06,cos(a)*gap),Vector3(.09,.09,rng.randf_range(.3,.8)),"b0a48e",1,Vector3(PI*.5,rng.randf()*3.,0))
	fence(d,Vector3(-6,0,-5.4),Vector3(6,0,-5.4),2.3)
	seal(d)
	chest(LAIR+Vector2(3.4,3.6),8)
	# The oak that was old before the valley had a name.
	var o := root(OLD_OAK,.4)
	put(o,Vector3(0,2.6,0),Vector3(3.6,5.8,3.4),"3b302c","stone")
	put(o,Vector3(.3,6.,0),Vector3(2.4,4.4,2.2),"3b302c","stone",Vector3(0,.7,.1))
	for i in 9:
		var turn := i*TAU/9.
		var out := Vector3(sin(turn),0,cos(turn))
		put(o,out*2.+Vector3(0,.25,0),Vector3(.8,.9,2.8),"342a28","stone",Vector3(.25,turn,0))
		put(o,out*(2.4+.5*sin(i*2.))+Vector3(0,7.2+.9*sin(i*5.),0),Vector3(.42,.42,5.6),"342a28",1,Vector3(PI*.5-.62-.2*sin(i*3.),turn,0))
		put(o,out*(4.9+.5*sin(i*2.))+Vector3(0,9.1+.9*sin(i*5.),0),Vector3(.2,.2,2.8),"342a28",1,Vector3(PI*.5-.2,turn+.4,0))
	# Antlers hang where the hunters left them.
	for i in 7:
		var turn := i*.9
		var at := Vector3(sin(turn)*1.75,1.7+.42*(i%4),cos(turn)*1.7)
		for s in [-1,1]:
			put(o,at+Vector3(s*.22,.25,0),Vector3(.05,.7,.05),"c4b69a",1,Vector3(.2,0,-s*.7))
			put(o,at+Vector3(s*.44,.44,.04),Vector3(.04,.4,.04),"c4b69a",1,Vector3(.4,0,s*.5))
	light(o,Vector3(0,2.2,3.4),Color("8fd8c8"),1.3,7.)
	seal(o,200.)
	wall(OLD_OAK,2.5)
	chest(OLD_OAK+Vector2(-4.6,3.6),9)
	tent(POACHERS+Vector2(-4.2,2.),1.3)
	tent(POACHERS+Vector2(4.4,1.6),-1.1)
	campfire(POACHERS)
	# A shrine for those who cut the wood and did not come back.
	var c := root(SHRINE,.2)
	put(c,Vector3(0,.2,0),Vector3(2.6,.5,2.2),"676379")
	put(c,Vector3(0,1.4,-.6),Vector3(1.5,2.2,.7),"515164")
	put(c,Vector3(0,2.7,-.6),Vector3(2.2,.3,1.3),"393748","box",Vector3(.1,0,0))
	put(c,Vector3(0,1.5,-.22),Vector3(.9,1.2,.06),"241d22")
	put(c,Vector3(0,.95,-.1),Vector3(.12,.3,.12),"ffcb78",1)
	for i in 5:
		put(c,Vector3(-3.4+i*1.7,.5,-2.6),Vector3(.12,1.3,.12),"493137")
		put(c,Vector3(-3.4+i*1.7,.8,-2.6),Vector3(.6,.12,.1),"493137")
	light(c,Vector3(0,1.4,.4),Color("ffb060"),1.4,6.)
	seal(c,100.)
	wall(SHRINE,1.4)

# --------------------------------------------------------- the plain

func plain():
	cottage(FOLD+Vector2(3.4,-3.4),-.5)
	# The fold, open on one side.
	var f := root(FOLD+Vector2(-4.6,-3.4))
	for i in 9:
		for s in [-1,1]:
			var a := Vector3(s*3.4,.55,-3.2+i*.8) if i<8 else Vector3(s*2.6,.55,-3.3)
			put(f,a,Vector3(.13,1.2,.13),"493137")
	for s in [-1,1]:
		for y in [.45,.9]:
			put(f,Vector3(s*3.4,y,-.4),Vector3(.09,.12,5.8),"795641")
	for y in [.45,.9]:
		put(f,Vector3(0,y,-3.3),Vector3(6.8,.12,.09),"795641")
	seal(f,90.)
	fence(f,Vector3(-3.4,0,-3.),Vector3(-3.4,0,2.4),.5)
	fence(f,Vector3(3.4,0,-3.),Vector3(3.4,0,2.4),.5)
	fence(f,Vector3(-3.4,0,-3.3),Vector3(3.4,0,-3.3),.5)
	for spec in [[Vector2(218,-24),.3],[Vector2(240,-28),1.6],[Vector2(282,17.5),.8],[Vector2(312,16),2.1],[Vector2(204,17),1.1],[Vector2(288,-26),.5]]:
		rick(spec[0],spec[1])
	# The tower of the toll: a square stump with the scales on its banners.
	var t := root(TOLLHOUSE+Vector2(0,-3.4),.12)
	for i in 6:
		put(t,Vector3(0,.8+i*1.5,0),Vector3(5.2-i*.16,1.54,5.2-i*.16),"5a5868" if i%2 else "646072")
	for s in [-1,1]:
		for i in 3:
			put(t,Vector3(s*2.1,9.9,-1.9+i*1.9),Vector3(.8,1.,1.),"515164")
			put(t,Vector3(-1.9+i*1.9,9.9,s*2.1),Vector3(1.,1.,.8),"515164")
		put(t,Vector3(s*1.7,5.4,2.52),Vector3(.95,3.6,.06),"6a2a24")
		put(t,Vector3(s*1.7,5.7,2.57),Vector3(.5,.5,.05),"c79a3a",1,Vector3(PI*.5,0,0))
	put(t,Vector3(0,1.4,2.62),Vector3(1.5,2.5,.2),"35262e")
	put(t,Vector3(0,7.4,2.42),Vector3(.7,1.,.1),"ffcb78")
	seal(t,230.)
	wall(TOLLHOUSE+Vector2(0,-3.4),3.3)
	land.buildings.append(AABB(t.position-Vector3(2.7,0,2.7),Vector3(5.4,10.4,5.4)))
	tent(TOLLHOUSE+Vector2(-6.4,.6),.9)
	tent(TOLLHOUSE+Vector2(6.6,1.2),-.9)
	campfire(TOLLHOUSE+Vector2(0,4.2))
	barrel_stack(TOLLHOUSE+Vector2(4.6,-3.),.8)
	chest(TOLLHOUSE+Vector2(-4.8,-4.4),10)
	# Scarecrows, more than anybody ordered.
	for i in 7:
		var a := i*TAU/7.+.3
		scarecrow(HARVEST+Vector2(sin(a),cos(a))*(5.6+(i%3)*1.1),a+PI)
	rick(HARVEST+Vector2(0,-1),0.)
	chest(HARVEST+Vector2(3.,-4.),11)
	var w := root(WELL)
	for i in 10:
		var a := i*TAU/10.
		for k in 2:
			put(w,Vector3(sin(a+k*.3)*1.15,.3+k*.42,cos(a+k*.3)*1.15),Vector3(.8,.44,.42),"676379" if (i+k)%2 else "5a5868","box",Vector3(0,a+k*.3,0))
	put(w,Vector3(0,.5,0),Vector3(1.8,.1,1.8),"0a0c10",1)
	for s in [-1,1]:
		put(w,Vector3(s*1.35,1.5,0),Vector3(.16,2.6,.16),"493137")
	put(w,Vector3(0,2.7,0),Vector3(3.1,.18,.18),"392b30")
	put(w,Vector3(0,2.45,0),Vector3(1.5,.32,.32),"64504a",1,Vector3(0,0,PI*.5))
	seal(w,90.)
	wall(WELL,1.6)
	for line in [[Vector2(196,-12),Vector2(196,-34)],[Vector2(252,-26),Vector2(252,-35)],[Vector2(272,-8),Vector2(272,-34)],[Vector2(226,8),Vector2(226,24)],[Vector2(200,-34.5),Vector2(248,-34.5)]]:
		drystone(line[0],line[1])

func scarecrow(p: Vector2,turn: float):
	joined(p,turn,func(j):
		j.bar("dark",Vector3(0,-.2,0),Vector3(.04,2.1,0),.06)
		j.bar("dark",Vector3(-.95,1.55,0),Vector3(.95,1.62,.04),.05)
		j.box("sack",Vector3(0,1.25,0),Vector3(.62,.95,.3))
		for s in [-1,1]:
			j.box("sack",Vector3(s*.6,1.5,.02),Vector3(.62,.34,.2),Vector3(0,0,s*-.12))
			j.box("straw",Vector3(s*.98,1.52,.03),Vector3(.2,.16,.16),Vector3(0,0,s*.4))
		j.blob("straw",Vector3(0,1.98,0),Vector3(.42,.46,.4))
		j.bar("dark",Vector3(0,2.12,0),Vector3(0,2.16,0),.4,.4,9)
		j.bar("dark",Vector3(0,2.14,0),Vector3(.03,2.48,0),.2,.13,9),80.)
	wall(p,.4)

# A sheep, as far as anybody remembers one.
func sheep() -> Node3D:
	var node := Node3D.new()
	stage.add_child(node)
	var j := Joiner.new()
	j.soft = true
	j.blob("sack",Vector3(0,.62,0),Vector3(.62,.62,1.05))
	j.blob("sack",Vector3(0,.72,-.3),Vector3(.55,.55,.6),.8)
	j.blob("dark",Vector3(0,.86,-.72),Vector3(.24,.28,.42),.2)
	for s in [-1,1]:
		j.box("dark",Vector3(s*.17,.93,-.6),Vector3(.2,.05,.1),Vector3(0,0,-s*.4))
		for z in [-.32,.32]:
			j.bar("dark",Vector3(s*.17,0,z),Vector3(s*.17,.45,z),.045)
	j.finish(node)
	for part in node.get_children():
		part.visibility_range_end = 70.
	return node

# --------------------------------------------------------- the delta

func delta():
	var c := HERMIT+Vector2(-2.6,-3.)
	for i in 8:
		wall_post(c+Vector2(-2.6+(i%4)*1.75,-2.3 if i<4 else 2.3))
	cottage(c,.25)
	net(HERMIT+Vector2(4.6,-2.6),.8)
	campfire(HERMIT+Vector2(4.6,3.4),.4)
	for i in LANTERNS.size():
		var r := root(LANTERNS[i])
		put(r,Vector3(0,.2,0),Vector3(1.6,.6,1.6),"515164",.9)
		put(r,Vector3(0,2.,0),Vector3(.24,3.6,.24),"392b30",1)
		put(r,Vector3(0,3.72,0),Vector3(.9,.12,.9),"392b30")
		put(r,Vector3(0,4.62,0),Vector3(1.,.5,1.),"393748",0)
		for s in [-1,1]:
			for q in [-1,1]:
				put(r,Vector3(s*.36,4.1,q*.36),Vector3(.08,.8,.08),"27232b")
		seal(r,150.)
		wall(LANTERNS[i],.9)
		var fire := Node3D.new()
		r.add_child(fire)
		fire.position.y = 3.7
		var flame: MeshInstance3D = Hearth.flame(fire,Vector3.ZERO,Vector2(.8,1.1))
		flame.visibility_range_end = 200.
		light(fire,Vector3(0,.5,0),Color("8fe8ff"),3.,12.)
		fire.hide()
		lamps.append(fire)
	for spec in [[HULKS+Vector2(-7.5,2.),13.,.8,3],[HULKS+Vector2(7.,-6.5),10.,2.6,8],[Vector2(-296,100),12.,1.9,3]]:
		var ship := MeshInstance3D.new()
		ship.mesh = Mare.wreck(spec[3],spec[1],spec[1]*.27,spec[1]*.2,.3,true)
		ship.material_override = barge()
		ship.visibility_range_end = VIEW
		stage.add_child(ship)
		ship.position = spot(spec[0])-Vector3.UP*.3
		ship.rotation = Vector3(-.05,spec[2],-.2)
		var way := Vector2(sin(spec[2]),cos(spec[2]))
		for i in 7:
			wall(spec[0]+way*(i/6.-.5)*spec[1]*.86,spec[1]*.13)
	for spec in [[Vector2(-178,54.5),.6],[Vector2(-216,84),2.],[Vector2(-272,78),1.2]]:
		var skiff := MeshInstance3D.new()
		skiff.mesh = Isle.hull()
		skiff.material_override = Isle.timber()
		skiff.visibility_range_end = 90.
		stage.add_child(skiff)
		skiff.position = spot(spec[0])+Vector3.UP*.02
		skiff.position.y = maxf(skiff.position.y,-.72)
		skiff.rotation = Vector3(.06,spec[1],-.18)
		wall(spec[0],1.1)
	chest(HULKS+Vector2(1.5,4.8),12)
	chest(MUD+Vector2(-3.6,-1.),13)

# --------------------------------------------------------- the hills

func hills():
	cottage(KEEPER+Vector2(3.,3.4),PI*.9)
	barrel_stack(KEEPER+Vector2(-4.6,3.4),.9)
	# The graveyard on the hill, with its low wall and an iron gate.
	var y := root(GRAVES)
	for i in 28:
		var a := i*TAU/28.
		if i in [13,14,15]:
			continue
		put(y,Vector3(sin(a)*8.6,.35,cos(a)*8.6),Vector3(2.05,1.1,.55),"5a5868" if i%2 else "646072","box",Vector3(0,a,0))
		wall(GRAVES+Vector2(sin(a),cos(a))*8.6,1.)
	for i in 14:
		var p := Vector3(-5.+(i%5)*2.5,.42,1.2+2.*(i/5))
		if Vector2(p.x,p.z).length()<7.3:
			put(y,p,Vector3(.66,1.05,.2),"74707e" if i%2 else "676379","box",Vector3(.1*sin(i*3.),.2*sin(i*2.),.1*cos(i*5.)))
			wall(GRAVES+Vector2(p.x,p.z),.4)
	# Four stones apart from the others.
	for i in 4:
		var at: Vector2 = tomb(i)-GRAVES
		put(y,Vector3(at.x,.75,at.y),Vector3(.95,1.6,.26),"8d8279")
		put(y,Vector3(at.x,1.58,at.y),Vector3(.95,.3,.26),"8d8279",1,Vector3(PI*.5,0,0))
		put(y,Vector3(at.x,.08,at.y+.9),Vector3(1.,.2,1.6),"3a3230")
		wall(tomb(i),.55)
		var text := Label3D.new()
		text.text = ["Lena\nmugnaia","Tito\nbecchino","Orso\nmugnaio","Don Celso\nparroco"][i]
		text.font = preload("res://assets/fonts/alegreya-latin-700-normal.woff2")
		text.font_size = 40
		text.pixel_size = .0052
		text.outline_size = 0
		text.modulate = Color("1c120c")
		text.double_sided = false
		text.shaded = false
		text.visibility_range_end = 18.
		y.add_child(text)
		text.position = Vector3(at.x,1.08,at.y+.14)
	light(y,Vector3(0,2.2,-3.),Color("cfd8ff"),1.2,8.)
	seal(y,140.)
	# A villa that had columns, a fountain and a name.
	var v := root(VILLA,-.35)
	put(v,Vector3(0,.12,-2.),Vector3(11.,.3,8.4),"676379")
	for i in 6:
		var tall: float = [4.4,4.4,2.1,4.4,1.2,3.4][i]
		put(v,Vector3(-4.8+i*1.92,.3+tall*.5,2.),Vector3(.56,tall,.56),"8d8279",1)
		put(v,Vector3(-4.8+i*1.92,.38,2.),Vector3(.86,.3,.86),"74707e")
		wall_at(v,Vector3(-4.8+i*1.92,0,2.),.5)
	put(v,Vector3(-3.84,4.85,2.),Vector3(2.7,.5,.8),"8d8279")
	for spec in [[Vector3(-5.2,1.7,-2.4),Vector3(.5,3.4,6.6)],[Vector3(5.2,1.1,-3.4),Vector3(.5,2.2,4.6)],[Vector3(-2.4,2.1,-6.),Vector3(6.,4.2,.5)],[Vector3(3.6,1.2,-6.),Vector3(3.4,2.4,.5)]]:
		put(v,spec[0],spec[1],"7d7068")
		var half: Vector3 = spec[1]*.5
		fence(v,spec[0]-Vector3(half.x if half.x>1. else 0.,0,half.z if half.z>1. else 0.),spec[0]+Vector3(half.x if half.x>1. else 0.,0,half.z if half.z>1. else 0.),.6)
	for i in 8:
		var a := i*TAU/8.
		put(v,Vector3(sin(a)*1.5,.55,5.6+cos(a)*1.5),Vector3(1.25,.6,.35),"74707e","box",Vector3(0,a,0))
	put(v,Vector3(0,1.,5.6),Vector3(.5,1.7,.5),"8d8279",1)
	put(v,Vector3(0,1.9,5.6),Vector3(1.4,.2,1.4),"8d8279",.6)
	wall_at(v,Vector3(0,0,5.6),1.9)
	seal(v,160.)
	chest(VILLA+Vector2(-2.6,-4.2),14)
	# Where the tiles of all these roofs were baked.
	var k := root(KILN+Vector2(0,-3))
	for i in 4:
		put(k,Vector3(0,.5+i*.85,0),Vector3(4.6-i*.75,.9,4.6-i*.75),["6a4438","5e3c33","6a4438","4a3230"][i],.92)
	put(k,Vector3(0,4.3,0),Vector3(1.2,2.2,1.2),"5e3c33",.9)
	put(k,Vector3(0,.7,2.1),Vector3(1.3,1.3,.5),"140d0b")
	Hearth.coals(k,Vector3(0,.25,2.3),.4)
	light(k,Vector3(0,.9,3.),Color("ff8a40"),1.7,7.)
	seal(k,140.)
	wall(KILN+Vector2(0,-3),2.7)
	fume(KILN+Vector2(0,-3),5.4)
	for i in 3:
		var r := root(KILN+Vector2(-4.+i*1.3,3.4),.2*i)
		for h in 4:
			put(r,Vector3(0,.14+h*.24,0),Vector3(1.,.2,.8),"8a4a38" if h%2 else "7a4034","box",Vector3(0,.06*sin(h*3.+i),0))
		seal(r,60.)
		wall(KILN+Vector2(-4.+i*1.3,3.4),.7)
	chest(KILN+Vector2(4.4,1.6),15)

static func tomb(i: int) -> Vector2:
	return GRAVES+[Vector2(-4.8,-2.4),Vector2(-1.7,-4.8),Vector2(1.7,-4.8),Vector2(4.8,-2.4)][i]

func wall_at(node: Node3D,at: Vector3,radius: float):
	var p: Vector3 = node.transform*at
	wall(Vector2(p.x,p.z),radius)

# ------------------------------------------------- fires, chests, signs

func beacon(p: Vector2,i: int):
	var r := root(p)
	for k in 5:
		put(r,Vector3(0,.35+k*.75,0),Vector3(3.8-k*.42,.78,3.8-k*.42),"5a5868" if k%2 else "676379",.94)
	put(r,Vector3(0,4.05,0),Vector3(2.5,.24,2.5),"494453",1)
	for k in 6:
		var a: float = k*TAU/6.
		put(r,Vector3(sin(a)*1.1,4.45,cos(a)*1.1),Vector3(.12,.9,.12),"27232b","box",Vector3(.28*cos(a),0,-.28*sin(a)))
	for k in 5:
		put(r,Vector3(sin(k*1.9)*.4,4.4,cos(k*1.9)*.4),Vector3(.2,1.2,.2),"342730",1,Vector3(.9,k*1.3,0))
	wall(p,2.2)
	seal(r,230.)
	var fire := Node3D.new()
	r.add_child(fire)
	fire.position.y = 4.4
	var flame: MeshInstance3D = Hearth.flame(fire,Vector3.ZERO,Vector2(2.6,3.4))
	flame.visibility_range_end = 220.
	light(fire,Vector3(0,1.4,0),Color("ffa04a"),3.4,14.)
	fire.hide()
	fires.append(fire)

func chest(p: Vector2,i: int):
	var box := Node3D.new()
	stage.add_child(box)
	box.position = spot(p)
	box.rotation.y = fmod(i*1.9,TAU)
	put(box,Vector3.UP*.33,Vector3(1.2,.62,.78),"5a3a2c")
	for x in [-.46,0.,.46]:
		put(box,Vector3(x,.34,0),Vector3(.1,.68,.84),"8a7a5a" if x else "b28a54")
	var lid := Node3D.new()
	box.add_child(lid)
	lid.position = Vector3(0,.64,-.39)
	put(lid,Vector3(0,.09,.39),Vector3(1.24,.2,.82),"633e32")
	put(lid,Vector3(0,.2,.39),Vector3(1.24,.14,.5),"633e32")
	for x in [-.46,.46]:
		put(lid,Vector3(x,.14,.39),Vector3(.1,.26,.86),"8a7a5a")
	put(lid,Vector3(0,.02,.82),Vector3(.2,.24,.06),"b28a54")
	land.scenery.settle(lid,false)
	seal(box,70.)
	for part in lid.get_children():
		part.visibility_range_end = 70.
	wall(p,.72)
	chests.append([box,lid,box.position])

# A post with boards where two tracks meet.
func posts():
	for spec in [[Vector2(-16,18.6),[["Pineta Vecchia",-1.]]],[Vector2(17,16.4),[["Mulino di Berta",1.]]],[Vector2(-17,46.6),[["Acquitrini",-1.]]],[Vector2(17,76.8),[["Vigne di Ottavia",1.]]],[Vector2(-17,76.6),[["Acquitrini",-1.]]],
		[Vector2(-80.5,1.5),[["Tana del branco",-1.],["Vedetta",-1.]]],[Vector2(86.5,7.),[["Campo dei Gabellieri",1.],["Pietre antiche",-1.]]],[Vector2(-72,61.5),[["Barche perdute",-1.]]],[Vector2(76.5,79.),[["Vigna dei morti",1.],["Ponte dei campi",-1.]]],
		[Vector2(-160,1.),[["Selva Alta",-1.]]],[Vector2(-255,5.5),[["Vecchia quercia",-1.],["Tana",1.]]],[Vector2(163,6.),[["Ovile di Livia",1.]]],[Vector2(258,3.6),[["Mietitori",1.],["Torre del dazio",-1.]]],
		[Vector2(-163,97.),[["Delta",-1.]]],[Vector2(-232,55.6),[["Guado grande",-1.]]],[Vector2(-316,15.),[["Monte Corvo",-1.]]],[Vector2(-312,93.),[["Via dei pellegrini",-1.]]],[Vector2(-364,-11.),[["Vetta",-1.],["Miniera",-1.]]],[Vector2(166,65.6),[["Colli dei cipressi",1.]]],[Vector2(222,54.),[["Camposanto",1.],["Villa",1.]]],
		[Vector2(-15.6,-63.8),[["Dune di cenere",-1.]]],[Vector2(15.6,-69.8),[["Terre spaccate",1.]]],[Vector2(-93,-83.6),[["Forte caduto",-1.],["Vedetta",-1.]]],[Vector2(99.4,-88.6),[["Villaggio di vetro",1.],["Chiesa",1.]]],[Vector2(226.5,-96.4),[["Cava nera",1.],["Colosso",1.]]],
		[Vector2(-31.5,142.6),[["Saline di ponente",-1.]]],[Vector2(31.5,142.4),[["Calanchi",1.]]],[Vector2(-160.6,164.6),[["Barche",-1.],["Borgo di sale",-1.]]],[Vector2(-100.5,162.4),[["Pompa",-1.],["Vedetta",-1.]]],[Vector2(91.5,150.6),[["Grotta",1.],["Balena",1.]]],[Vector2(203,154.6),[["Monastero",1.],["Sorgente",1.]]]]:
		var p: Vector2 = spec[0]
		var r := root(p)
		put(r,Vector3(0,1.3,0),Vector3(.17,2.8,.17),"493137")
		put(r,Vector3(0,2.78,0),Vector3(.26,.2,.26),"392b30",0)
		for i in spec[1].size():
			var board: Array = spec[1][i]
			var at := Vector3(board[1]*.62,2.35-i*.52,.02)
			put(r,at,Vector3(1.75,.4,.09),"795641","box",Vector3(0,0,.03*(1-2*i)))
			for face in 2:
				var text := Label3D.new()
				text.text = board[0]
				text.font = preload("res://assets/fonts/alegreya-latin-700-normal.woff2")
				text.font_size = 40
				text.pixel_size = .0044 if board[0].length()<15 else .0036
				text.outline_size = 0
				text.modulate = Color("1c120c")
				text.double_sided = false
				text.shaded = false
				text.visibility_range_end = 22.
				r.add_child(text)
				text.position = at+Vector3(0,0,.055 if face==0 else -.055)
				text.rotation.y = 0. if face==0 else PI
		wall(p,.3)
		seal(r,60.)
	for x in Terra.BRIDGES:
		arch(x)
	# Stones to cross the shallow fords.
	for x in Terra.FORDS:
		var f := root(Vector2(x,Terra.river(x)))
		f.position.y = -.74
		for i in 14:
			put(f,Vector3(.9*sin(i*2.1),.08,-6.6+i),Vector3(.95,.42,.8),"646072","stone",Vector3(0,i,0))
		seal(f,60.)

func arch(x: float):
	var b := root(Vector2(x,Terra.river(x)))
	b.position.y = 0.
	for i in 19:
		var z := -9.+i
		var y: float = Terra.deck(absf(z))
		put(b,Vector3(0,y-.2,z),Vector3(4.7,.4,1.06),"676379" if i%2 else "5a5868","box",Vector3(atan(2.5*z/90.25),0,0))
		for s in [-1,1]:
			if i not in [5,13]:
				put(b,Vector3(s*2.45,y+.36,z),Vector3(.42,.85+.12*sin(i*3.),1.04),"646072","box",Vector3(atan(2.5*z/90.25),0,0))
	for z in [-3.4,3.4]:
		put(b,Vector3(0,-.6,z),Vector3(4.4,2.6,1.5),"515164")
	seal(b,140.)

func fume(p: Vector2,height: float):
	var puff := CPUParticles3D.new()
	puff.amount = 14
	puff.lifetime = 7.
	puff.preprocess = 7.
	puff.direction = Vector3(.25,1,.1)
	puff.spread = 8.
	puff.gravity = Vector3(.08,.05,0)
	puff.initial_velocity_min = .7
	puff.initial_velocity_max = 1.1
	puff.scale_amount_min = 1.2
	puff.scale_amount_max = 2.6
	var quad := QuadMesh.new()
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.vertex_color_use_as_albedo = true
	var ball := GradientTexture2D.new()
	ball.width = 48
	ball.height = 48
	ball.fill = GradientTexture2D.FILL_RADIAL
	ball.fill_from = Vector2(.5,.5)
	ball.fill_to = Vector2(.98,.5)
	var soft := Gradient.new()
	soft.set_color(0,Color(1,1,1,.24 if preload("res://full.gd").on() else .55))
	soft.set_color(1,Color(1,1,1,0))
	ball.gradient = soft
	m.albedo_texture = ball
	quad.material = m
	puff.mesh = quad
	var fade := Gradient.new()
	fade.set_color(0,Color(.5,.48,.5,0.))
	fade.add_point(.15,Color(.42,.41,.44,.5))
	fade.set_color(fade.get_point_count()-1,Color(.36,.37,.42,0.))
	puff.color_ramp = fade
	puff.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.add_child(puff)
	puff.position = spot(p)+Vector3.UP*height
	puff.visibility_range_end = 120.
	smoke.append(puff)

# ------------------------------------------------------- trees and rocks

# Room for a trunk: off the tracks, the water, the camps and the ridge.
func roomy(p: Vector2,margin: float,path:=.02) -> bool:
	if absf(p.x)<16. or absf(p.x)>Terra.WIDE-2. or p.y<Terra.RIM+1. or p.y>Terra.SOUTH-1.:
		return false
	if Terra.TABLE.grow(3.).has_point(p) or absf(p.y-Terra.river(p.x))<8.6+margin or terra.worn(p.x,p.y)>path:
		return false
	for pad in Terra.PADS:
		if Vector2(pad.x,pad.y).distance_to(p)<pad.z+margin*3.:
			return false
	return true

func forest(wilds):
	var chosen := {}
	var near_ := func(p: Vector2,apart: float) -> bool:
		var slot := Vector2i(floori(p.x/5.),floori(p.y/5.))
		for j in 3:
			for i in 3:
				for q in chosen.get(slot+Vector2i(i-1,j-1),[]):
					if p.distance_squared_to(q)<apart*apart:
						return true
		if not chosen.has(slot):
			chosen[slot] = []
		chosen[slot].append(p)
		return false
	for i in 12400:
		var p := Vector2(rng.randf_range(2.-Terra.WIDE,Terra.WIDE-2.),rng.randf_range(Terra.RIM,Terra.SOUTH))
		if not roomy(p,1.):
			continue
		var n: float = terra.noise.get_noise_2d(p.x*1.7+900.,p.y*1.7)
		var south := p.y>Terra.river(p.x)
		var kind := ""
		var chance := rng.randf()
		if p.x<0. and not south:
			# Glades open in the wood.
			if n>-.3 and chance<.7:
				kind = "pine"
			elif chance<.04:
				kind = "snag"
		elif not south:
			if n>.24 and chance<.3 or chance<.012:
				kind = "oak"
		elif p.x<0.:
			if chance<.075 and terra.sample(p.x,p.y,terra.rude)>-.7:
				kind = "snag"
			elif (p.x<-118. and p.x>-176. or p.x<-292.) and p.y>78. and n>-.2 and chance<.4:
				kind = "pine"
		elif chance<.035 and field(p.x,p.y)==0.:
			kind = "oak" if chance<(.02 if p.x<170. else .008) else "cypress"
		if kind and not near_.call(p,3.1 if kind=="pine" else 4.4):
			trees[kind].append(p)
	# Cypresses in line along the tracks of the vineyards.
	for line in [Terra.TRACKS[9],Terra.TRACKS[10],Terra.TRACKS[23],Terra.TRACKS[24],Terra.TRACKS[26]]:
		for k in line.size()-1:
			var a: Vector2 = line[k]
			var b: Vector2 = line[k+1]
			var n := int(a.distance_to(b)/8.5)
			for i in n:
				for s in [-1,1]:
					var p: Vector2 = a.lerp(b,(i+.5)/n)+(b-a).normalized().orthogonal()*s*4.6
					if roomy(p,.2) and not near_.call(p,3.):
						trees.cypress.append(p)
	var plans := {"pine":[wilds.pine(),wilds.pine(true),sketch(wilds,"pine"),land.canopy],
		"cypress":[crown(wilds,"cypress",false),crown(wilds,"cypress",true),sketch(wilds,"cypress"),land.canopy],
		"oak":[crown(wilds,"oak",false),crown(wilds,"oak",true),sketch(wilds,"oak"),land.canopy]}
	kinds = plans
	terra.rude.clear()
	for kind in plans:
		var plots := {}
		for p in trees[kind]:
			var size := rng.randf_range(.85,1.45)
			if Terra.cleared(p):
				# The dice are thrown all the same, or every other tree would move.
				rng.randf()
				rng.randf()
				continue
			wall(p,(.5 if kind=="cypress" else .62)*size)
			var slot := Vector2i(floori(p.x/PLOT),floori(p.y/PLOT))
			if not plots.has(slot):
				plots[slot] = []
			plots[slot].append(Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3(size,size*rng.randf_range(.9,1.12),size)),spot(p)-Vector3.UP*.12))
		var plan: Array = plans[kind]
		for slot in plots:
			var list: Array = plots[slot]
			scatter(plan[0],list,0.,27.).material_override = plan[3]
			scatter(plan[1],list,27.,66.).material_override = plan[3]
			scatter(plan[2],list,66.,190. if slot.x*PLOT>-190. else 270.).material_override = plan[3]
			var shade := scatter(plan[1],list,0.,36.)
			shade.material_override = plan[3]
			shade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	var bones := {}
	for p in trees.snag:
		var slot := Vector2i(floori(p.x/40.),floori(p.y/40.))
		if not bones.has(slot):
			bones[slot] = []
		var size := rng.randf_range(.7,1.2)
		if Terra.cleared(p):
			rng.randf()
			continue
		wall(p,.5*size)
		bones[slot].append(Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3.ONE*size),spot(p)-Vector3.UP*.3))
	var dead: ArrayMesh = land.road.snag(wilds,2)
	var bark := barge()
	bark.vertex_color_use_as_albedo = false
	bark.albedo_color = Color("5d5560")
	for slot in bones:
		scatter(dead,bones[slot],0.,115.).material_override = bark

func scatter(mesh: Mesh,list: Array,near_: float,far: float) -> MultiMeshInstance3D:
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.mesh = mesh
	many.instance_count = list.size()
	# Measure distances from the middle of the group, not from the world's.
	var middle := Vector3.ZERO
	for t in list:
		middle += t.origin/list.size()
	for i in list.size():
		many.set_instance_transform(i,Transform3D(list[i].basis,list[i].origin-middle))
	var node := MultiMeshInstance3D.new()
	node.multimesh = many
	node.position = middle
	node.visibility_range_begin = near_
	node.visibility_range_end = far
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.add_child(node)
	return node

# Oaks with their last leaves, and the dark flames of the cypresses.
func crown(wilds,kind: String,simple: bool) -> ArrayMesh:
	var tree := RandomNumberGenerator.new()
	tree.seed = 90 if kind=="oak" else 91
	wilds.st.begin(Mesh.PRIMITIVE_TRIANGLES)
	if kind=="cypress":
		wilds.limb([Vector3(0,-.1,0),Vector3(0,1.,0),Vector3(0,7.6,0)],[.24,.18,.02],4 if simple else 7)
		for k in 9 if simple else 15:
			var h := float(k)/(8. if simple else 14.)
			for j in 4 if simple else 6:
				var out := Vector3.FORWARD.rotated(Vector3.UP,j*TAU/(4. if simple else 6.)+k*2.1)
				var length := (.95*sin(PI*minf(1.,h*.8+.22))+.12)*tree.randf_range(.85,1.12)
				var tint_ := Color("23382c").lerp(Color("3c4a30"),tree.randf()*.5)*lerpf(.7,1.1,h)
				wilds.bough(Vector3(0,.7+h*6.9,0),out,length,-1.05,length*.62,tint_,1 if simple else 2)
		return wilds.st.commit()
	var fork := Vector3(.1,2.3,0)
	wilds.limb([Vector3(0,-.1,0),Vector3(-.06,.9,.04),fork],[.62,.42,.34],5 if simple else 9)
	for i in 6:
		var out := Vector3.FORWARD.rotated(Vector3.UP,i*TAU/6.+tree.randf_range(-.3,.3))
		var knee := fork+out*1.3+Vector3.UP*tree.randf_range(.7,1.3)
		var tip := knee+out*tree.randf_range(1.,1.8)+Vector3.UP*tree.randf_range(.5,1.8)
		wilds.limb([fork,knee,tip],[.2,.13,.03],3 if simple else 5)
		# Leaves gather in tufts around the ends of the branches.
		for spot_ in [knee,knee.lerp(tip,.55)+Vector3.UP*.35,tip]:
			for j in 5 if simple else 9:
				var way := Vector3(tree.randf_range(-1,1),0,tree.randf_range(-1,1)).normalized()
				var from: Vector3 = spot_+Vector3(tree.randf_range(-.7,.7),tree.randf_range(-.4,.6),tree.randf_range(-.7,.7))
				var tint_ := Color("6a4a22").lerp(Color("8a3a1e"),tree.randf()).lerp(Color("4a4a24"),tree.randf()*.6)
				wilds.bough(from,way,tree.randf_range(.55,.9)*(1.35 if simple else 1.),tree.randf_range(-.6,.4),.55 if simple else .4,tint_,1)
	return wilds.st.commit()

# From far away a tree is a few leaning cards.
func sketch(wilds,kind: String) -> ArrayMesh:
	wilds.st.begin(Mesh.PRIMITIVE_TRIANGLES)
	match kind:
		"pine":
			for k in 4:
				for j in 4:
					wilds.bough(Vector3(0,3.4+k*1.85,0),Vector3.FORWARD.rotated(Vector3.UP,j*PI*.5+k*.8),2.9-k*.62,.62,1.9-k*.35,Color("324c3c")*(.8+.13*k),1)
		"cypress":
			for k in 4:
				for j in 3:
					wilds.bough(Vector3(0,.7+k*1.8,0),Vector3.FORWARD.rotated(Vector3.UP,j*TAU/3.+k),[.85,1.,.85,.5][k],-1.9,.75,Color("2c4030"),1)
		"oak":
			for k in 9:
				wilds.bough(Vector3(0,3.4+.45*(k%3),0),Vector3.FORWARD.rotated(Vector3.UP,k*2.4),2.9-.5*(k%3),-.35-.2*(k%3),1.7,Color("6e4a26").lerp(Color("5a4a26"),k/9.),1)
	wilds.limb([Vector3(0,-.1,0),Vector3(0,3.6,0)],[.4,.2],3)
	return wilds.st.commit()

# A lump with flat faces, half sunk in the ground.
static func rock(seed_value: int) -> ArrayMesh:
	var local := RandomNumberGenerator.new()
	local.seed = seed_value
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var rings := []
	for layer in [Vector2(-.5,.5),Vector2(-.05,.56),Vector2(.32,.4),Vector2(.5,0.)]:
		var ring := PackedVector3Array()
		for i in 7:
			var a: float = i*TAU/7.+layer.x
			var r: float = layer.y*local.randf_range(.74,1.12)
			ring.append(Vector3(cos(a)*r,layer.x+(local.randf_range(-.08,.08) if r>0. else 0.),sin(a)*r))
		rings.append(ring)
	for k in 3:
		for i in 7:
			var j := (i+1)%7
			for p in [rings[k][i],rings[k][j],rings[k+1][i]]+([rings[k+1][i],rings[k][j],rings[k+1][j]] if k<2 else []):
				st.add_vertex(p)
	st.generate_normals()
	return st.commit()

func stones(grain: Texture2D):
	var crag := ShaderMaterial.new()
	crag.shader = preload("res://boulder.gdshader")
	crag.set_shader_parameter("grain",grain)
	var shapes := [rock(61),rock(62),rock(63)]
	var plots := {}
	for i in 1200:
		var p := Vector2(rng.randf_range(6.-Terra.WIDE,Terra.WIDE-6.),rng.randf_range(Terra.RIM,Terra.SOUTH))
		if not roomy(p,.6):
			continue
		var south := p.y>Terra.river(p.x)
		if rng.randf()>(.62 if p.x<0. and not south else (.2 if not south else .26)):
			continue
		var size := rng.randf_range(.8,1.7)*(1.7 if rng.randf()<.14 else 1.)
		if Terra.cleared(p):
			for skip in 3:
				rng.randf()
			continue
		wall(p,.46*size)
		var slot := Vector3i(floori(p.x/40.),floori(p.y/40.),i%3)
		if not plots.has(slot):
			plots[slot] = []
		plots[slot].append(Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3(size,size*rng.randf_range(.7,1.2),size*rng.randf_range(.8,1.2))),spot(p)+Vector3.UP*.2*size))
	for slot in plots:
		var node := scatter(shapes[slot.z],plots[slot],0.,105.)
		node.material_override = crag

# ---------------------------------------------------------------- birds

# A flock of crows feeds on the ground and rises when somebody comes.
func birds():
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for tri in [[Vector3(0,.09,-.3),Vector3(-.07,.05,.16),Vector3(.07,.05,.16),0.],[Vector3(0,.09,-.3),Vector3(-.07,.05,.16),Vector3(0,.16,.05),0.],[Vector3(0,.09,-.3),Vector3(0,.16,.05),Vector3(.07,.05,.16),0.],[Vector3(0,.08,.1),Vector3(-.08,.07,.36),Vector3(.08,.07,.36),0.],
		[Vector3(.05,.12,-.12),Vector3(.05,.12,.12),Vector3(.52,.12,.1),1.],[Vector3(-.05,.12,.12),Vector3(-.05,.12,-.12),Vector3(-.52,.12,.1),1.]]:
		for k in 3:
			st.set_color(Color(tri[3],0,0))
			st.set_normal(Vector3.UP)
			st.add_vertex(tri[k])
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.use_custom_data = true
	many.mesh = st.commit()
	many.instance_count = 11
	crows = MultiMeshInstance3D.new()
	crows.multimesh = many
	var m := ShaderMaterial.new()
	m.shader = preload("res://crow.gdshader")
	crows.material_override = m
	crows.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	crows.custom_aabb = AABB(Vector3(-60,-10,-60),Vector3(120,60,120))
	stage.add_child(crows)
	crows.hide()

func settle_crows(at: Vector3):
	for i in 11:
		var a := i*2.4
		var p := Vector3(sin(a),0,cos(a))*(.8+.42*i)
		p.y = terra.at(at.x+p.x,at.z+p.z)-at.y
		crows.multimesh.set_instance_transform(i,Transform3D(Basis(Vector3.UP,i*1.7).scaled(Vector3.ONE*1.15),p))
		crows.multimesh.set_instance_custom_data(i,Color(fmod(i*.37,1.),fmod(i*.61,1.),0,0))
	crows.position = at
	crows.show()

func fly(time: float):
	crows.material_override.set_shader_parameter("since",time)
