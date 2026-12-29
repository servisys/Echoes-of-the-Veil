extends RefCounted

# What stands in living Valbruma: the quarters beside the street, the wood of
# the newborn, the custom house of the toll men, the ruin of the upturned bell
# and the red glade. Things that change with the story hang from a node of
# their own, shown or hidden by valbruma_viva.gd (dress).
const T = preload("res://valbruma_terra.gd")
const Hearth = preload("res://hearth.gd")
const NAMES := ["Agnese\nnata con la neve","Bruno\nnato al raccolto","Elio\nnato col disgelo"]
# Night lamps, windows and what glows only in the dark.
var evening := []
# Things of the custom house by what became of it.
var toll: Node3D
var works: Node3D
var threat: Node3D
var stores := []
var burnt := []
var ledger: Node3D
# The bell, the three stones and the light in the ruin.
var bell: Node3D
var stones := []
var shine: Node3D
var herbs := []
var rift: Node3D
var cart: Node3D
var mist: CPUParticles3D
var flies: CPUParticles3D
var garland: Node3D
var gibbet: Node3D
var hollow: Node3D
var hatch: Node3D
var grave: Node3D
var oath: Node3D
var s
var land
var terra
var rng := RandomNumberGenerator.new()
# Where the herbs grow.
const HERBS := [Vector2(-34,98),Vector2(-47,97),Vector2(-57,109),Vector2(-70,100),Vector2(-86,97),Vector2(-99,109),Vector2(-104,91),Vector2(-26,92)]

func build(scene):
	s = scene
	land = scene.land
	terra = scene.terra
	rng.seed = 77
	village()
	wood()
	ruin()
	customs()
	glade()
	grove()
	# The scenery holds this one: keeping it back would never let either go.
	s = null

func at(p: Vector2,up:=0.) -> Vector3:
	return terra.on(p.x,p.y)+Vector3.UP*up

func words(parent: Node3D,place: Vector3,text: String,size:=40,tint:="1c120c",turn:=0.,both:=true):
	for face in 2 if both else 1:
		var l := Label3D.new()
		l.text = text
		l.font = preload("res://assets/fonts/alegreya-latin-700-normal.woff2")
		l.font_size = size
		l.pixel_size = .0044
		l.outline_size = 0
		l.modulate = Color(tint)
		l.double_sided = false
		l.visibility_range_end = 20.
		parent.add_child(l)
		l.rotation.y = turn+face*PI
		l.position = place+Vector3(0,0,.06 if face==0 else -.06).rotated(Vector3.UP,turn)

# A light that burns only after sunset.
func dusk(parent: Node3D,place: Vector3,force:=1.8,reach:=6.,tint:="ffae5e"):
	var l: OmniLight3D = s.light(parent,place,Color(tint),force,reach)
	l.set_meta("force",force)
	evening.append(l)
	return l

# ------------------------------------------------------------ the village

func village():
	# The inn: a longer house, a sign, benches and a fire outside.
	var inn: Node3D = s.cottage(T.INN,-PI*.5)
	inn.scale = Vector3(1.12,1.12,1.12)
	var front: Node3D = s.root(T.INN+Vector2(-3.7,0),0.)
	s.put(front,Vector3(0,1.6,-3.),Vector3(.16,3.2,.16),"493137")
	s.put(front,Vector3(-.75,3.05,-3.),Vector3(1.6,.12,.12),"493137")
	s.put(front,Vector3(-.95,2.45,-3.),Vector3(1.5,.85,.08),"795641")
	s.put(front,Vector3(-.95,1.92,-3.),Vector3(.3,.2,.3),"b28a54",.55)
	for z in [-1.6,2.4]:
		s.put(front,Vector3(-1.2,.45,z),Vector3(.5,.1,1.7),"795641")
		for d in [-.65,.65]:
			s.put(front,Vector3(-1.2,.2,z+d),Vector3(.42,.4,.1),"493137")
	words(front,Vector3(-.95,2.47,-3.),"Al Quarto\nRintocco",34)
	dusk(front,Vector3(-.6,2.3,.2),2.2,7.)
	s.seal(front,80.)
	s.fume(T.INN+Vector2(1.6,2.2),6.4)
	# The smithy: a roof on four posts, forge and anvil.
	var f: Node3D = s.root(T.SMITHY,0.)
	for x in [-2.1,2.1]:
		for z in [-1.7,1.7]:
			s.put(f,Vector3(x,1.35,z),Vector3(.22,2.7,.22),"422f30")
	for k in [-1,1]:
		for i in 5:
			s.put(f,Vector3(0,3.2-.24*i,k*(.28+i*.46)),Vector3(5.2,.1,.56),"393748" if i%2 else "3f394a","box",Vector3(k*.5,0,0))
	s.put(f,Vector3(1.2,.5,-1.),Vector3(1.6,1.,1.2),"515164")
	s.put(f,Vector3(1.2,2.2,-1.2),Vector3(.8,2.6,.7),"494453")
	Hearth.coals(f,Vector3(1.2,1.03,-.95),.42)
	s.put(f,Vector3(-.6,.3,.2),Vector3(.5,.6,.4),"493137")
	s.put(f,Vector3(-.6,.7,.2),Vector3(.9,.24,.34),"4c4a50")
	for i in 5:
		s.put(f,Vector3(-1.8+i*.24,1.2,-1.72),Vector3(.06,1.3+.2*sin(i*2.),.1),"77707f")
	s.light(f,Vector3(1.2,1.5,-.6),Color("ff8a3a"),1.7,5.5)
	s.seal(f,90.)
	s.fence(f,Vector3(.6,0,-1.1),Vector3(1.9,0,-1.1),.7)
	s.wall(T.SMITHY+Vector2(-.6,.2),.5)
	s.fume(T.SMITHY+Vector2(1.2,-1.2),3.7)
	# The market: two stalls under patched cloth.
	for i in 2:
		s.joined(T.MARKET+Vector2(2.2,-1.8+i*3.8),-PI*.5,func(j):
			for x in [-1.1,1.1]:
				j.bar("dark",Vector3(x,0,-.6),Vector3(x,2.1,-.6),.05)
				j.bar("dark",Vector3(x,0,.6),Vector3(x,1.8,.6),.05)
			j.box("sack" if i else "straw",Vector3(0,1.98,0),Vector3(2.5,.05,1.6),Vector3(.22,0,0))
			j.box("wood",Vector3(0,.85,.35),Vector3(2.2,.08,.8))
			j.box("dark",Vector3(0,.42,.35),Vector3(2.,.8,.6))
			for k in 6:
				j.blob("straw" if k%2 else "sack",Vector3(-.9+k*.36,1.,.3+.12*sin(k*2.)),Vector3(.26,.24,.26)))
		s.wall(T.MARKET+Vector2(2.2,-1.8+i*3.8),1.)
	# The store, a low shed with its door on the path.
	var d: Node3D = s.root(T.STORE,-PI*.5)
	s.put(d,Vector3(0,.95,0),Vector3(3.4,1.9,2.6),"64504a")
	for k in [-1,1]:
		s.put(d,Vector3(0,2.15,k*.72),Vector3(3.8,.12,1.7),"34313d","box",Vector3(k*.5,0,0))
	s.put(d,Vector3(0,.85,1.33),Vector3(1.,1.6,.1),"493137")
	s.put(d,Vector3(.36,.85,1.41),Vector3(.1,.16,.06),"b28a54","stone")
	s.seal(d,80.)
	s.wall(T.STORE,1.75)
	s.barrel_stack(T.STORE+Vector2(-.6,-2.6),.4)
	# The guards' post: a fire, a rack of spears, a palisade on the vine side.
	s.campfire(T.POST+Vector2(2.4,-.2),.42)
	s.joined(T.POST+Vector2(.4,2.),.2,func(j):
		j.bar("dark",Vector3(-.9,0,0),Vector3(-.9,1.1,0),.05)
		j.bar("dark",Vector3(.9,0,0),Vector3(.9,1.1,0),.05)
		j.bar("dark",Vector3(-1.,1.,0),Vector3(1.,1.,0),.04)
		for i in 5:
			j.bar("wood",Vector3(-.7+i*.35,0,.3),Vector3(-.7+i*.35,2.1,-.12),.028)
			j.bar("iron",Vector3(-.7+i*.35,2.1,-.12),Vector3(-.7+i*.35,2.4,-.18),.05,.005))
	# Homes on the west side, a lime tree with a bench where people meet.
	s.cottage(T.HOME_A,PI*.5)
	s.cottage(T.HOME_B,PI*.5)
	for p in [T.HOME_A,T.HOME_B]:
		var w: Node3D = s.root(p+Vector2(3.4,0))
		dusk(w,Vector3(0,1.7,0),1.5,5.)
		s.fume(p+Vector2(-1.2,-1.9),6.)
	var b: Node3D = s.root(T.LIME+Vector2(-1.9,0),PI*.5)
	s.put(b,Vector3(0,.46,1.2),Vector3(2.2,.1,.5),"795641")
	for x in [-.9,.9]:
		s.put(b,Vector3(x,.22,1.2),Vector3(.12,.44,.44),"493137")
	s.seal(b,60.)
	# A garland across the way of the quarter, once the custom house is taken.
	garland = s.root(Vector2(17.6,91))
	for i in 13:
		var k := i/12.
		s.put(garland,Vector3(-3.6+7.2*k,3.6-1.1*sin(k*PI),0),Vector3(.26,.34,.04),["b5803f","8a3a3e","6f8f7a"][i%3],"box",Vector3(0,0,.5*cos(k*PI)))
	for x in [-3.7,3.7]:
		s.put(garland,Vector3(x,1.9,0),Vector3(.12,3.8,.12),"493137")
	s.seal(garland,70.)
	# An empty pillory by the guards' post: it speaks of one of the choices.
	gibbet = s.root(T.POST+Vector2(-1.4,-2.2),.4)
	s.put(gibbet,Vector3(0,.9,0),Vector3(.2,1.8,.2),"422f30")
	s.put(gibbet,Vector3(0,1.6,0),Vector3(1.5,.4,.16),"64504a")
	for x in [-.45,0.,.45]:
		s.put(gibbet,Vector3(x,1.6,.09),Vector3(.18,.18,.02),"110d0c")
	s.seal(gibbet,60.)
	# The hut by the vines, where nobody should be living.
	s.joined(T.HUT,-2.3,func(j):
		for x in [-1.3,1.3]:
			j.box("dark",Vector3(x,.8,0),Vector3(.1,1.6,2.2))
		j.box("dark",Vector3(0,.8,-1.1),Vector3(2.6,1.6,.1))
		for k in [-1,1]:
			j.box("straw",Vector3(k*.75,1.95,0),Vector3(1.9,.14,2.7),Vector3(0,0,-k*.6))
		j.box("straw",Vector3(.3,.12,-.3),Vector3(1.5,.2,.9))
		j.blob("sack",Vector3(-.7,.25,.2),Vector3(.5,.45,.4)))
	s.wall(T.HUT+Vector2(.4,-.4),1.1)
	# A stone with an old oath, half in the ground beside the well.
	oath = s.root(Vector2(5.6,112.6),-.5)
	s.put(oath,Vector3(0,.7,0),Vector3(1.1,1.7,.34),"74676a","box",Vector3(.06,0,.08))
	s.put(oath,Vector3(0,1.5,.02),Vector3(.8,.5,.36),"817988","stone")
	words(oath,Vector3(.02,.9,.19),"CHI RESTA\nTIENE LA PORTA",26,"2a2024",0.,false)
	s.seal(oath,50.)
	s.wall(Vector2(5.6,112.6),.6)

# ---------------------------------------------------------------- the wood

func oak(p: Vector2,size: float):
	var plan: Array = s.kinds.oak
	var t := Transform3D(Basis(Vector3.UP,p.x).scaled(Vector3.ONE*size),at(p,-.12*size))
	s.scatter(plan[0],[t],0.,40.*size).material_override = plan[3]
	s.scatter(plan[2],[t],40.*size,200.).material_override = plan[3]
	s.wall(p,.6*size)

func wood():
	oak(T.OAK,2.7)
	# Ribbons and tags on the great oak, a ring of low stones around it.
	var r: Node3D = s.root(T.OAK)
	for i in 14:
		var a := i*TAU/14.
		s.put(r,Vector3(sin(a)*5.2,.16,cos(a)*5.2),Vector3(.7,.45,.5),"646072","stone",Vector3(0,a,0))
	for i in 18:
		var a := i*2.4
		var out := 2.2+.14*i
		s.put(r,Vector3(sin(a)*out,3.1+.5*sin(i*1.7),cos(a)*out),Vector3(.1,.9+.3*sin(i*2.),.02),["b5803f","8a3a3e","c8c4c0","4f86b4"][i%4],"box",Vector3(0,a,.1))
	s.seal(r,70.)
	for i in 3:
		oak(T.NAMED[i],1.25)
		var tag: Node3D = s.root(T.NAMED[i]+Vector2(0,1.),0.)
		s.put(tag,Vector3(0,1.35,0),Vector3(.95,.62,.06),"795641","box",Vector3(-.08,0,.04))
		s.put(tag,Vector3(0,.12,.5),Vector3(.5,.24,.4),"646072","stone")
		words(tag,Vector3(0,1.36,.02),NAMES[i],26,"1c120c",0.,false)
		s.seal(tag,45.)
	# The hill from which one sees the whole wood.
	var h: Node3D = s.root(T.HILL)
	for i in 5:
		s.put(h,Vector3(0,.2+i*.3,0),Vector3(1.1-i*.17,.34,.9-i*.13),"646072" if i%2 else "74676a","stone",Vector3(0,i,0))
	s.seal(h,90.)
	s.wall(T.HILL,.6)
	# Felled trunks where Lapo works.
	s.joined(T.LOGS,.5,func(j):
		for i in 6:
			var y := .24 if i<3 else (.66 if i<5 else 1.08)
			var x: float = ((i%3)-1. if i<3 else (i-3.5 if i<5 else 0.))*.5
			j.bar("wood",Vector3(x,y,-1.7),Vector3(x,y,1.7),.23,.23,8)
		j.bar("dark",Vector3(1.5,.25,.4),Vector3(1.5,.75,.4),.34,.32,9)
		j.bar("wood",Vector3(1.5,.75,.4),Vector3(1.9,1.35,.5),.03)
		j.box("iron",Vector3(1.5,.82,.4),Vector3(.3,.16,.05),Vector3(0,.2,0)))
	s.wall(T.LOGS,1.)
	s.wall(T.LOGS+Vector2(.4,1.2),.8)
	# A dead trunk with something inside.
	hollow = s.root(T.HOLLOW,.8)
	s.put(hollow,Vector3(0,1.2,0),Vector3(1.5,2.6,1.5),"3a2c24",.7)
	s.put(hollow,Vector3(0,.55,.56),Vector3(.7,.9,.3),"110d0c","stone")
	for i in 4:
		s.put(hollow,Vector3(sin(i*1.7)*.9,.14,cos(i*1.7)*.9),Vector3(.3,.3,1.3),"3a2c24","box",Vector3(.15,i*1.7,0))
	s.seal(hollow,60.)
	s.wall(T.HOLLOW,.85)
	# A hatch in the ground, iron and moss.
	hatch = s.root(T.HATCH,.3)
	s.put(hatch,Vector3(0,.1,0),Vector3(2.4,.24,2.),"515164")
	for x in [-.5,.5]:
		s.put(hatch,Vector3(x,.24,0),Vector3(.94,.1,1.6),"4a3332")
		s.put(hatch,Vector3(x*.4,.31,.1),Vector3(.12,.05,.3),"77707f")
	for i in 5:
		s.put(hatch,Vector3(cos(i*1.3)*1.5,.1,sin(i*1.3)*1.3),Vector3(.7,.4,.6),"3f5a3c","stone")
	s.seal(hatch,55.)
	for p in HERBS:
		var h2: Node3D = s.root(p)
		for i in 9:
			var a := i*2.4
			s.put(h2,Vector3(sin(a)*.09*i*.6,.2,cos(a)*.09*i*.6),Vector3(.05,.42,.05),"4f7a4a","box",Vector3(.3*cos(a),0,-.3*sin(a)))
			if i%2:
				s.put(h2,Vector3(sin(a)*.1*i*.7,.42,cos(a)*.1*i*.7),Vector3(.11,.07,.11),"d8d0e8","stone")
		s.seal(h2,38.)
		herbs.append(h2)
	# Fireflies follow the hero under the trees after dark.
	flies = CPUParticles3D.new()
	flies.amount = 26
	flies.lifetime = 5.
	flies.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	flies.emission_box_extents = Vector3(11,1.4,11)
	flies.gravity = Vector3(0,.03,0)
	flies.initial_velocity_min = .15
	flies.initial_velocity_max = .5
	flies.spread = 180.
	flies.mesh = Hearth.mote()
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glow.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	glow.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	glow.albedo_color = Color("c8e87a")
	flies.material_override = glow
	flies.scale_amount_min = .8
	flies.scale_amount_max = 1.6
	flies.emitting = false
	flies.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	s.stage.add_child(flies)

# Pines and oaks that make it a wood. Their own dice, after everybody else's.
func grove():
	var places := {"pine":[],"oak":[]}
	var all := []
	for i in 2600:
		var p := Vector2(rng.randf_range(-148,-27),rng.randf_range(82.5,116))
		if T.clear(p) or terra.track(p.x,p.y)>.02 or terra.at(p.x,p.y)<-.5 or terra.blocked(Vector3(p.x,0,p.y)):
			continue
		# Glades, and thinner towards the village.
		var n: float = terra.noise.get_noise_2d(p.x*2.6-400.,p.y*2.6)
		if n<-.16 or rng.randf()>smoothstep(-24.,-50.,p.x)*.8+.2:
			continue
		if p.distance_to(Vector2(-60,95))<9. or p.distance_to(Vector2(-150,100))<9. or all.any(func(q): return p.distance_squared_to(q)<11.5):
			continue
		all.append(p)
		places["oak" if n>.24 and rng.randf()<.5 else "pine"].append(p)
	for kind in places:
		var plan: Array = s.kinds[kind]
		var plots := {}
		for p in places[kind]:
			var size := rng.randf_range(.85,1.4)
			s.wall(p,.6*size)
			var slot := Vector2i(floori(p.x/20.),floori(p.y/20.))
			if not plots.has(slot):
				plots[slot] = []
			plots[slot].append(Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3(size,size*rng.randf_range(.9,1.15),size)),at(p,-.12)))
		for slot in plots:
			s.scatter(plan[0],plots[slot],0.,24.).material_override = plan[3]
			s.scatter(plan[1],plots[slot],24.,58.).material_override = plan[3]
			s.scatter(plan[2],plots[slot],58.,170.).material_override = plan[3]
	planted = all.size()
var planted := 0

# ------------------------------------------------- the ruin of the bell

func ruin():
	var r: Node3D = s.root(T.RUIN)
	# Broken walls of a chapel without a roof.
	for spec in [[-5.4,-4.,2.6,.2],[-5.6,-1.6,1.7,-.1],[-5.2,3.4,3.4,.1],[-2.6,-5.6,3.8,1.57],[.4,-5.8,2.2,1.6],[3.4,-5.4,4.6,1.5],[5.4,-3.2,3.,.05],[5.6,2.6,1.6,-.12],[3.2,5.4,2.4,1.6]]:
		for i in int(spec[2]/.6):
			s.put(r,Vector3(spec[0],.3+i*.6,spec[1]),Vector3(.7,.62,2.3-.13*i),"515164" if i%2 else "5a5868","box",Vector3(0,spec[3]+.03*sin(i*2.),0))
		s.wall(T.RUIN+Vector2(spec[0],spec[1]),1.05)
	for i in 9:
		s.put(r,Vector3(-3+i*.8,.06,-1.6+2.3*sin(i*1.9)),Vector3(.9,.16,.8),"646072","box",Vector3(0,i*.7,0))
	s.seal(r,130.)
	# The bell fell mouth up and nobody could turn it again: rain fills it.
	bell = s.root(T.RUIN+Vector2(0,-1.2))
	for i in 7:
		var k := i/6.
		s.put(bell,Vector3(0,.2+i*.3,0),Vector3(.9+1.5*k*k+.5*k,.32,.9+1.5*k*k+.5*k),"6a5436" if i%2 else "7a6040",1,Vector3(.09,0,.07))
	s.put(bell,Vector3(0,2.16,0),Vector3(2.5,.06,2.5),"14333c",1)
	s.seal(bell,90.)
	s.wall(T.RUIN+Vector2(0,-1.2),1.4)
	shine = Node3D.new()
	bell.add_child(shine)
	Hearth.flame(shine,Vector3(0,2.1,0),Vector2(1.5,2.4),"cold")
	s.light(shine,Vector3(0,2.8,0),Color("7fb4ff"),2.2,9.)
	for i in 3:
		var p: Vector2 = stone(i)
		var one: Node3D = s.root(p,i*.8)
		s.put(one,Vector3(0,.55,0),Vector3(.7,1.3,.5),"74676a","box",Vector3(.05,0,.06*(i-1)))
		s.put(one,Vector3(0,1.2,0),Vector3(.5,.36,.4),"817988","stone")
		s.seal(one,60.)
		words(one,Vector3(0,.8,.24),["*","§","~"][i],60,"cfe0ff",0.,false)
		s.wall(p,.5)
		var lamp := Node3D.new()
		one.add_child(lamp)
		Hearth.flame(lamp,Vector3(0,1.36,0),Vector2(.34,.6),"cold",true)
		stones.append(lamp)

# Snow, wheat and thaw: one stone each around the bell.
static func stone(i: int) -> Vector2:
	return T.RUIN+[Vector2(-3.4,1.6),Vector2(.2,3.2),Vector2(3.5,1.2)][i]

# ---------------------------------------------------- the custom house

func customs():
	# The stockade: stakes in a ring, with a gate and a gap few know about.
	var r: Node3D = s.root(T.CAMP)
	var n := 84
	for i in n:
		var a := i*TAU/n
		var p: Vector2 = T.CAMP+Vector2(sin(a),cos(a))*13.4
		if p.distance_to(T.GATE)<2.6 or p.distance_to(T.BREACH)<1.5:
			continue
		var low: Vector3 = at(p)-r.position
		s.put(r,low+Vector3.UP*(1.2+.12*sin(i*3.)),Vector3(.42,2.9,.42),"493137" if i%3 else "422f30",.6,Vector3(.05*sin(i*2.),0,.05*cos(i*2.)))
		s.wall(p,.62)
	for k in [-1,1]:
		var g: Vector2 = T.GATE+Vector2(0,k*2.5)
		var low: Vector3 = at(g)-r.position
		s.put(r,low+Vector3.UP*2.,Vector3(.5,4.4,.5),"392b30")
		s.put(r,low+Vector3.UP*4.3,Vector3(.7,.3,.7),"282939",0)
	s.put(r,at(T.GATE)-r.position+Vector3.UP*4.1,Vector3(.3,.3,5.6),"392b30")
	# The watch platform, reached only by the eye.
	for x in [-1.,1.]:
		for z in [-1.,1.]:
			s.put(r,Vector3(-6.5+x,1.9,-8.+z),Vector3(.22,3.8,.22),"422f30")
	s.put(r,Vector3(-6.5,3.8,-8.),Vector3(2.7,.16,2.7),"664638")
	s.put(r,Vector3(-6.5,4.3,-9.2),Vector3(2.7,.9,.1),"664638")
	s.seal(r,150.)
	for x in [-7.5,-5.5]:
		s.wall(T.CAMP+Vector2(x,-8.),.7)
	s.campfire(T.CAMP+Vector2(-1.,1.),.62)
	# While the toll men hold it.
	toll = Node3D.new()
	s.stage.add_child(toll)
	var kept: Node3D = s.stage
	s.stage = toll
	s.tent(T.TENT,-PI*.5)
	s.tent(T.CAMP+Vector2(3.5,8.5),2.4)
	s.tent(T.CAMP+Vector2(-2.5,-8.8),.4)
	var flag: Node3D = s.root(T.TENT+Vector2(-2.6,2.6))
	s.put(flag,Vector3(0,2.4,0),Vector3(.12,4.8,.12),"392b30")
	s.put(flag,Vector3(.75,3.9,0),Vector3(1.4,1.5,.05),"5a1f22")
	s.put(flag,Vector3(.75,3.9,.04),Vector3(.5,.5,.03),"b28a54",1,Vector3(PI*.5,0,0))
	s.put(flag,Vector3(-1.4,.42,.4),Vector3(1.4,.84,.9),"64504a")
	s.seal(flag,110.)
	ledger = s.root(T.BREACH+Vector2(-2.8,-2.6),.5)
	s.put(ledger,Vector3(0,.9,0),Vector3(.62,.14,.46),"5a1f22")
	s.put(ledger,Vector3(0,.98,0),Vector3(.56,.05,.4),"e8dcc0")
	s.put(ledger,Vector3(0,.42,0),Vector3(.9,.84,.7),"493137")
	s.seal(ledger,40.)
	s.stage = kept
	for i in 3:
		var one: Node3D = s.root(T.STORES[i],i*1.4)
		for k in 5:
			s.put(one,Vector3([-.7,.2,.9,-.2,.5][k],.4 if k<3 else 1.15,[.1,-.4,.2,0.,.1][k]),Vector3(.8,.78,.8),["795641","64504a"][k%2],1 if k%2 else "box",Vector3(0,k*.6,0))
		s.seal(one,80.)
		s.wall(T.STORES[i],1.15)
		stores.append(one)
		var ash: Node3D = s.root(T.STORES[i])
		Hearth.bed(land,ash,Vector3(0,.05,0),.55,1.1)
		for k in 6:
			s.put(ash,Vector3(sin(k*1.1)*1.1,.12,cos(k*1.1)*.9),Vector3(.2,.2,1.),"151110","box",Vector3(.2,k,0))
		s.seal(ash,80.)
		burnt.append(ash)
	# What the village builds in its place.
	works = Node3D.new()
	s.stage.add_child(works)
	s.stage = works
	var h: Node3D = s.root(T.TENT+Vector2(-1.4,.4),-PI*.5)
	s.put(h,Vector3(0,.25,0),Vector3(5.4,.5,4.4),"676379")
	for x in [-2.5,0.,2.5]:
		for z in [-2.,2.]:
			s.put(h,Vector3(x,1.7,z),Vector3(.24,2.9,.24),"795641")
	for z in [-2.,2.]:
		s.put(h,Vector3(0,3.1,z),Vector3(5.6,.22,.24),"795641")
	for x in [-2.5,-1.,.5]:
		for k in [-1,1]:
			s.put(h,Vector3(x,3.9,k*1.1),Vector3(.16,.16,2.7),"795641","box",Vector3(k*.65,0,0))
	s.put(h,Vector3(0,1.1,-2.),Vector3(5.,1.6,.12),"9e8170")
	s.seal(h,110.)
	s.joined(T.CAMP+Vector2(-3.,6.5),.4,func(j):
		for i in 7:
			j.box("wood",Vector3(0,.12+i*.13,0),Vector3(.9,.1,3.),Vector3(0,.03*sin(i*3.),0))
		j.bar("dark",Vector3(1.4,0,-.7),Vector3(1.4,.8,-.7),.06)
		j.bar("dark",Vector3(1.4,0,.7),Vector3(1.4,.8,.7),.06)
		j.box("wood",Vector3(1.4,.85,0),Vector3(.5,.08,1.9)))
	var banner: Node3D = s.root(T.GATE+Vector2(1.2,0))
	s.put(banner,Vector3(0,3.2,0),Vector3(.05,1.5,1.3),"3f6f8a")
	s.put(banner,Vector3(-.04,3.2,0),Vector3(.04,.6,.6),"d8c8a0",.55,Vector3(0,0,0))
	s.seal(banner,110.)
	s.stage = kept
	# And what falls on it when they come back.
	threat = Node3D.new()
	s.stage.add_child(threat)
	s.stage = threat
	for p in [T.CAMP+Vector2(5,-4),T.GATE+Vector2(3,3)]:
		var f: Node3D = s.root(p)
		Hearth.bed(land,f,Vector3(0,.04,0),.9,2.4)
		s.light(f,Vector3(0,1.4,0),Color("ff6a28"),2.6,9.)
		s.seal(f,90.)
	s.stage = kept
	# The overlook: a fallen trunk to lie behind.
	s.joined(T.SPY+Vector2(1.5,-1.),.7,func(j):
		j.bar("dark",Vector3(-1.6,.28,0),Vector3(1.6,.34,0),.32,.28,8)
		j.blob("straw",Vector3(-.4,.1,-.8),Vector3(1.8,.16,.9)))
	# A ditch by the gap in the stockade.
	grave = s.root(T.DITCH,.6)
	s.put(grave,Vector3(0,.12,0),Vector3(1.1,.34,2.),"4a3a30","stone")
	s.put(grave,Vector3(0,.7,-1.),Vector3(.12,1.2,.12),"64504a")
	s.put(grave,Vector3(0,.95,-1.),Vector3(.7,.12,.1),"64504a")
	s.seal(grave,60.)

# -------------------------------------------------------- the red glade

func glade():
	var r: Node3D = s.root(T.RED)
	# Whoever went in left something at the edge: skulls on stakes.
	for i in 9:
		var a := i*TAU/9.+.2
		var p := Vector3(sin(a)*9.2,0,cos(a)*9.2)
		p.y = terra.at(T.RED.x+p.x,T.RED.y+p.z)-r.position.y
		s.put(r,p+Vector3.UP*.9,Vector3(.09,1.9,.09),"342730","box",Vector3(.12*sin(i*2.),0,.14*cos(i*3.)))
		s.put(r,p+Vector3.UP*1.9,Vector3(.26,.3,.3),"c8bca0","stone")
	for i in 16:
		var a := i*2.4
		var gap := 1.5+.4*i
		s.put(r,Vector3(sin(a)*gap,.08,cos(a)*gap),Vector3(.12,.12,.8),"b0a48e",1,Vector3(PI*.5,a*1.7,0))
	for i in 7:
		var a := i*.9+.4
		s.put(r,Vector3(sin(a)*6.,.02,cos(a)*6.),Vector3(1.6,.08,1.3),"5a1518","stone")
	s.light(r,Vector3(0,2.2,0),Color("d0282c"),1.9,12.)
	s.seal(r,90.)
	mist = CPUParticles3D.new()
	mist.amount = 22
	mist.lifetime = 8.
	mist.preprocess = 8.
	mist.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	mist.emission_box_extents = Vector3(9,.4,9)
	mist.gravity = Vector3.ZERO
	mist.direction = Vector3(1,.1,0)
	mist.spread = 60.
	mist.initial_velocity_min = .2
	mist.initial_velocity_max = .5
	mist.scale_amount_min = 3.
	mist.scale_amount_max = 6.
	mist.mesh = s.smoke[0].mesh
	var fade := Gradient.new()
	fade.set_color(0,Color(.5,.05,.06,0.))
	fade.add_point(.4,Color(.46,.06,.07,.3))
	fade.set_color(fade.get_point_count()-1,Color(.4,.04,.05,0.))
	mist.color_ramp = fade
	mist.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mist.visibility_range_end = 75.
	s.stage.add_child(mist)
	mist.position = at(T.RED,.9)
	# A tear in the air, and a cart: both go where something happens.
	rift = Node3D.new()
	s.stage.add_child(rift)
	Hearth.flame(rift,Vector3(0,.1,0),Vector2(1.1,3.6),"cold")
	Hearth.flame(rift,Vector3(.35,.1,.2),Vector2(.5,2.2),"cold")
	s.light(rift,Vector3(0,1.6,0),Color("8f7bff"),2.8,10.)
	rift.hide()
	cart = s.joined(Vector2(62,82),0.,func(j):
		j.box("wood",Vector3(0,.85,0),Vector3(1.6,.12,2.6),Vector3(0,0,.12))
		for k in [-1,1]:
			j.box("dark",Vector3(k*.8,1.1,0),Vector3(.08,.5,2.6),Vector3(0,0,.12))
			j.bar("dark",Vector3(k*.92,.62,.3),Vector3(k*1.02,.62,.3),.6,.6,12)
			j.bar("wood",Vector3(k*.5,.75,-1.3),Vector3(k*.4,.3,-3.),.05)
		for i in 4:
			j.blob("sack",Vector3(-.4+.5*(i%2),1.2,-.6+i*.4),Vector3(.6,.5,.6)))
	cart.hide()
