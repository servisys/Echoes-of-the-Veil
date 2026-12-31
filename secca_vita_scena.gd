extends "res://contrada_scena.gd"

# Sottovento and what is round it: huts on stilts with a rowing boat under
# each, because one never knows; the counters and the horns of the company
# that insures against the sea; the bow of Saverna's ship; the lowest point of
# the harbour, with a pump that worked for twenty-six years. Points from the
# middle of the town.
const Isle = preload("res://isola_scena.gd")
const Sea = preload("res://mare_scena.gd")
const HOUSES := [[Vector2(31,3),1.13],[Vector2(41,-3),.46],[Vector2(57,-6),-.487],[Vector2(67,2),-1.128],[Vector2(66,18),-1.942],[Vector2(55,26),-2.705],[Vector2(40,29),2.723]]
const CLOTH := ["d8d0c0","8fb0b8","b86a58","c8b070","7a8a9a","e0dcd0"]
var boat: ArrayMesh
var planks: StandardMaterial3D

func herb(p: Vector2) -> Node3D:
	return bloom(p,"6a8a5a","c86a5a")

func parts(life) -> Array:
	return [bed,func(): stores_of(life),houses,village,mutual,bow,pit,signs,func(): hold_(life),func():
		when("@agenti",func(): props["carretto"] = cart("c8b890"))]

func boat_at(p: Vector2,up: float,turn: Vector3,size:=1.,far:=110.) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = boat
	m.material_override = planks
	s.stage.add_child(m)
	m.position = at(p,up)
	m.rotation = turn
	m.scale = Vector3.ONE*size
	m.visibility_range_end = far
	return m

# How far from what was here before: the two hulls with their street, the
# ship of Saverna.
static func older(p: Vector2) -> float:
	var street := Vector2(maxf(0.,absf(p.x)-18.),maxf(0.,absf(p.y)-27.)).length()
	return minf(street,p.distance_to(Geometry2D.get_closest_point_to_segment(p,Vector2(-24,-54),Vector2(31,-36)))-9.)

# The flat bed stays; low dunes of salt close it where one cannot walk.
func bed():
	planks = Isle.timber()
	boat = Isle.hull()
	var noise := FastNoiseLite.new()
	noise.seed = 29
	noise.frequency = .05
	var lay := func(p: Vector2) -> float:
		var out: float = minf(terra.coast(p),older(p))
		if out<=0.:
			return INF
		return smoothstep(0.,13.,out)*(1.4+2.4*(noise.get_noise_2d(p.x,p.y)+.5))+.02*out-.02
	var dunes := MeshInstance3D.new()
	dunes.mesh = terra.mesh(94.,94.,2.,lay)
	dunes.material_override = land.sea.scene.pan.material_override
	dunes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	s.stage.add_child(dunes)
	dunes.position = terra.C
	var rng := RandomNumberGenerator.new()
	rng.seed = 92
	var weed := []
	var plates := []
	for i in 2600:
		var p := Vector2(rng.randf_range(-79.,79.),rng.randf_range(-50.,58.))
		var out: float = terra.coast(p)
		if out>2. or not roomy_(p,2.):
			continue
		var stand := Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3.ONE*rng.randf_range(.7,1.3)),Vector3(p.x,-.03,p.y))
		if i%4==0 and weed.size()<260:
			weed.append(stand)
		elif i%7==1 and plates.size()<90:
			plates.append(Transform3D(Basis.from_euler(Vector3(rng.randf_range(-.5,.5),rng.randf()*TAU,rng.randf_range(-.4,.4))).scaled(Vector3(rng.randf_range(.4,.8),.12,rng.randf_range(.3,.6))),Vector3(p.x,.04,p.y)))
	s.strew(land.scenery.near_grass,weed,land.isle.scene.lent.straw,46.)
	var crust := StandardMaterial3D.new()
	crust.albedo_color = Color("a9b2b8")
	crust.roughness = .8
	s.strew(BoxMesh.new(),plates,crust,60.,true)

func roomy_(p: Vector2,room: float) -> bool:
	if p.distance_to(Vector2(48,12))<13.+room or p.distance_to(Vector2(-49,11))<13.+room:
		return false
	return not HOUSES.any(func(h): return p.distance_to(h[0])<5.)

# A hut on ten legs, a ladder of ten rungs, a boat already tied underneath.
func house(p: Vector2,turn: float,lit: bool,n: int):
	var r: Node3D = s.root(p,turn)
	for x in [-2.3,0.,2.3]:
		for z in [-1.6,1.6]:
			s.put(r,Vector3(x,1.35,z),Vector3(.2,2.7,.2),"5a4438")
			s.put(r,Vector3(x,.35,z),Vector3(.24,.7,.24),"c8ccd0")
	for q in [-1,1]:
		s.put(r,Vector3(0,1.5,q*1.6),Vector3(5.3,.1,.1),"4a382e","box",Vector3(0,0,q*.42))
	s.put(r,Vector3(0,2.75,.35),Vector3(5.6,.16,4.7),"7a5c44")
	s.put(r,Vector3(0,3.85,-.2),Vector3(4.6,2.1,3.2),["6a5a50","5a6468","70604a"][n%3])
	for x in [-2.3,-.8,.8,2.3]:
		s.put(r,Vector3(x,3.85,1.42),Vector3(.16,2.1,.12),"453532")
	s.put(r,Vector3(0,3.7,1.44),Vector3(.95,1.75,.1),["8a4a3a","3f6a70","6a6a3f"][n%3])
	for x in [-1.55,1.55]:
		s.put(r,Vector3(x,3.95,1.42),Vector3(.75,.65,.08),"ffd890" if lit else "3a4450")
		s.put(r,Vector3(x,3.95,1.47),Vector3(.06,.65,.05),"453532")
	# A roof of oars, a stove pipe.
	for q in [-1,1]:
		for i in 6:
			s.put(r,Vector3(-2.3+i*.92,5.5,-.2+q*1.),Vector3(.86,.09,2.5),["6a5648","5c4c42"][(i+n)%2],"box",Vector3(q*.55,0,0))
	s.put(r,Vector3(-1.4,6.1,-.9),Vector3(.26,1.3,.26),"4a4c56",1)
	# The rail, and the ladder by which one never quite comes down.
	for x in [-2.7,2.7]:
		s.put(r,Vector3(x,3.3,2.6),Vector3(.09,1.,.09),"5a4438")
	s.put(r,Vector3(-1.75,3.7,2.6),Vector3(1.9,.08,.08),"5a4438")
	s.put(r,Vector3(1.75,3.7,2.6),Vector3(1.9,.08,.08),"5a4438")
	for x in [-.38,.38]:
		s.put(r,Vector3(x,1.4,3.05),Vector3(.09,2.95,.09),"8a6a4a","box",Vector3(-.26,0,0))
	for i in 9:
		s.put(r,Vector3(0,.25+i*.3,3.38-i*.08),Vector3(.76,.07,.09),"9a7a54")
	for i in 3:
		s.put(r,Vector3(-2.2+i*.5,3.45,2.66),Vector3(.42,.6,.03),CLOTH[(n+i)%6])
	dusk(r,Vector3(0,2.4,2.4),1.6,6.5)
	s.fence(r,Vector3(-1.7,0,-.4),Vector3(1.7,0,-.4),1.9)
	s.seal(r,150.)
	boat_at(p+Vector2(.0,-.3).rotated(-turn),.35,Vector3(0,turn+PI*.5,0),.95)

func houses():
	for i in HOUSES.size():
		house(HOUSES[i][0],HOUSES[i][1],i%4!=3,i)

func village():
	for p in [Vector2(26.4,21.6),Vector2(37.4,14.4),Vector2(45.6,-5.),Vector2(63.,13.2),Vector2(47.,24.6),Vector2(8.,29.4)]:
		lantern(p,"ffc070")
	var f: Node3D = s.root(Vector2(48,11))
	Hearth.bed(land,f,Vector3(0,.04,0),.6,1.5)
	s.light(f,Vector3(0,1.4,0),Color("ff9a58"),2.,9.)
	s.wall(Vector2(48,11),.8)
	for i in 5:
		var a := i*TAU/5.+.5
		s.put(f,Vector3(sin(a)*3.6,.22,cos(a)*3.6),Vector3(.6,.44,.6),"6a5444",1)
	s.seal(f,90.)
	# The high water mark, a post with every year on it.
	var m: Node3D = s.root(Vector2(52.6,8.8),.4)
	s.put(m,Vector3(0,2.4,0),Vector3(.34,4.8,.34),"5a4438")
	for i in 9:
		s.put(m,Vector3(0,.5+i*.45,0),Vector3(.38,.07,.38),"d8dcd8" if i%2 else "a84a3a")
	s.put(m,Vector3(0,4.5,.24),Vector3(2.3,.6,.08),"4f6a7a")
	words(m,Vector3(0,4.5,.24),"FIN QUI, FORSE",46,"f0e0c0")
	s.wall(Vector2(52.6,8.8),.4)
	s.seal(m,120.)
	# The inn: a counter, two tables, a pot as large as a bath.
	var l: Node3D = s.root(Vector2(62.4,8.),-1.2)
	s.put(l,Vector3(0,.55,0),Vector3(3.,1.1,.7),"7a5c44")
	s.put(l,Vector3(.8,1.4,0),Vector3(.8,.6,.8),"4a4c56",.8)
	for q in [-1,1]:
		s.put(l,Vector3(q*1.6,1.4,-.5),Vector3(.12,2.8,.12),"5a4438")
	s.put(l,Vector3(0,2.7,-.2),Vector3(3.8,.07,1.9),"b8a070","box",Vector3(.2,0,0))
	s.put(l,Vector3(0,2.25,.62),Vector3(2.9,.5,.07),"4f6a7a")
	words(l,Vector3(0,2.25,.62),"SOTTO IL LIVELLO",42,"f0e0c0")
	s.fence(l,Vector3(-1.,0,0),Vector3(1.,0,0),.8)
	s.seal(l,90.)
	# Complaints against the sea.
	var o: Node3D = s.root(Vector2(43.4,22.4),PI)
	s.put(o,Vector3(0,.5,0),Vector3(2.2,1.,.8),"6a5244")
	for i in 4:
		s.put(o,Vector3(-.75+i*.45,1.06+.06*(i%2),0),Vector3(.36,.12+.1*(i%3),.5),"efe6d0")
	for q in [-1,1]:
		s.put(o,Vector3(q*1.1,1.4,-.4),Vector3(.1,2.8,.1),"5a4438")
	s.put(o,Vector3(0,2.6,-.4),Vector3(2.7,.75,.08),"7a4a40")
	words(o,Vector3(0,2.6,-.4),"RECLAMI\nCONTRO IL MARE",38,"f0e0c0")
	s.fence(o,Vector3(-.7,0,0),Vector3(.7,0,0),.7)
	s.seal(o,90.)
	# Umbrellas nobody has ever used.
	var k: Node3D = s.root(Vector2(34.8,17.8),1.9)
	s.put(k,Vector3(0,.8,0),Vector3(2.2,.1,.9),"8a6a4a")
	for q in [-1,1]:
		s.put(k,Vector3(q*.9,.4,0),Vector3(.1,.8,.8),"5a4038")
	for i in 4:
		s.put(k,Vector3(-.8+i*.5,1.02,-.1),Vector3(.13,.32,.13),["a0c8d0","c8d8d0","7aa8b8","d0c8a0"][i],.6)
	for i in 3:
		var x := -1.7+i*1.7
		s.put(k,Vector3(x,1.35,-.8),Vector3(.05,2.7,.05),"392b30")
		s.put(k,Vector3(x,2.7,-.8),Vector3(1.6,.5,1.6),["b04a4a","4a7a8a","c0a04a"][i],.05)
	s.wall(Vector2(34.8,17.8),1.1)
	s.seal(k,80.)
	# Two lines of washing that look at each other, eight metres apart.
	for spec in [[Vector2(30.6,11.4),1.2],[Vector2(61.,20.8),-1.9]]:
		var w: Node3D = s.root(spec[0],spec[1])
		for q in [-1,1]:
			s.put(w,Vector3(q*2.,1.1,0),Vector3(.1,2.2,.1),"5a4438")
		s.put(w,Vector3(0,2.1,0),Vector3(4.,.03,.03),"c8b890")
		for i in 5:
			s.put(w,Vector3(-1.5+i*.74,1.7,0),Vector3(.55,.75+.12*(i%3),.03),CLOTH[(i*2+(1 if spec[1]<0. else 0))%6])
		s.fence(w,Vector3(-1.9,0,0),Vector3(1.9,0,0),.3)
		s.seal(w,70.)
	# The bench of the diver, and the hose that leaves from it.
	var b: Node3D = s.root(Vector2(37.4,8.2),1.)
	s.put(b,Vector3(0,.42,0),Vector3(1.9,.1,.55),"7a5c44")
	for q in [-1,1]:
		s.put(b,Vector3(q*.7,.2,0),Vector3(.12,.4,.5),"4a382e")
	s.wall(Vector2(37.4,8.2),.6)
	s.seal(b,60.)
	hose([Vector2(36.6,8.8),Vector2(35.6,11.4),Vector2(31.6,20.6),Vector2(20.4,27.4),Vector2(7.,32.4),Vector2(1.2,41.),Vector2(-6.2,47.6)])
	when("-senza_elmo",func(): helm(Vector2(38.4,7.4),false))
	# A puddle to wait beside.
	var q_: Node3D = s.root(Vector2(54.6,18.2))
	s.put(q_,Vector3(0,.02,0),Vector3(1.5,.02,1.2),"5f8a98",1)
	s.seal(q_,40.)
	# The street has come out of its hulls: a banner over the way.
	var g_: Node3D = s.root(Vector2(0.,29.))
	for x in [-5.2,5.2]:
		s.put(g_,Vector3(x,2.3,0),Vector3(.24,4.6,.24),"5a4438")
		s.wall(Vector2(x,29.),.35)
	s.put(g_,Vector3(0,4.5,0),Vector3(10.8,.16,.16),"5a4438")
	s.put(g_,Vector3(0,4.05,0),Vector3(4.6,.7,.08),"4f6a7a")
	words(g_,Vector3(0,4.05,0),"SI SCENDE",64,"f0e0c0")
	s.seal(g_,120.)

func helm(p: Vector2,high: bool):
	var r: Node3D = s.root(p,1.)
	var up := .34 if not high else 1.
	s.put(r,Vector3(0,up,0),Vector3(.62,.62,.62),"b87a3a","sphere")
	s.put(r,Vector3(0,up,.27),Vector3(.3,.3,.14),"22303a",1,Vector3(PI*.5,0,0))
	s.put(r,Vector3(0,up-.3,0),Vector3(.74,.12,.74),"9a6430",1)
	s.seal(r,40.)

func hose(path: Array):
	var r: Node3D = s.root(Vector2.ZERO)
	for i in path.size()-1:
		var a: Vector2 = path[i]
		var b: Vector2 = path[i+1]
		var n := ceili(a.distance_to(b)/1.6)
		for j in n:
			var p := a.lerp(b,(j+.5)/n)
			s.put(r,Vector3(p.x,.05,p.y),Vector3(.09,.09,a.distance_to(b)/n+.12),"2e2a2c","box",Vector3(0,atan2(b.x-a.x,b.y-a.y)+.12*sin(j*1.7),0))
	s.seal(r,70.)

# A horn on a cart, with its handle; and the same lying on its side.
func siren(p: Vector2,whole: bool) -> Node3D:
	var r: Node3D = s.root(p,atan2(-49.-p.x,11.-p.y))
	if whole:
		s.put(r,Vector3(0,.7,0),Vector3(1.3,1.4,1.1),"8a3a34")
		s.put(r,Vector3(0,2.1,0),Vector3(.3,1.5,.3),"b8924a",.9)
		s.put(r,Vector3(0,2.95,.35),Vector3(1.5,1.5,1.5),"c8a050",.25,Vector3(PI*.5,0,0))
		s.put(r,Vector3(.85,.9,0),Vector3(.5,.08,.08),"4a4c56")
		s.put(r,Vector3(1.05,.75,0),Vector3(.08,.36,.08),"4a4c56")
		words(r,Vector3(0,.75,.58),"E SE TORNA?",30,"f8e8c0")
		s.light(r,Vector3(0,3.,1.2),Color("ff7a5a"),1.2,5.)
	else:
		s.put(r,Vector3(.3,.5,0),Vector3(1.3,1.4,1.1),"5a2a26","box",Vector3(0,0,1.35))
		s.put(r,Vector3(-1.,.5,.4),Vector3(1.5,1.5,1.5),"8a7038",.25,Vector3(.3,0,1.2))
		for i in 7:
			s.put(r,Vector3(sin(i*2.4)*(.9+i*.12),.03,.8+cos(i*2.4)*.7),Vector3(.3,.02,.42),"efe6d0","box",Vector3(0,i*1.3,0))
	s.seal(r,120.)
	return r

func stores_of(life):
	for p in life.FORT.stores:
		s.wall(p,1.)
		store(siren(p,true),siren(p,false))

# The company: a row of counters, a safe as large as a chapel, a question.
func mutual():
	var r: Node3D = s.root(Vector2(-52.,-3.6),.1)
	s.put(r,Vector3(0,2.6,-1.6),Vector3(9.4,5.2,3.),"5a5e66","stone")
	s.put(r,Vector3(0,5.4,-1.6),Vector3(10.,.5,3.5),"3f434c","stone")
	s.put(r,Vector3(0,2.4,-.02),Vector3(3.4,3.4,.3),"7a7e86",1,Vector3(PI*.5,0,0))
	s.put(r,Vector3(0,2.4,.2),Vector3(1.1,1.1,.3),"c8a050",1,Vector3(PI*.5,0,0))
	for i in 4:
		s.put(r,Vector3(0,2.4,.36),Vector3(2.,.12,.1),"c8a050","box",Vector3(0,0,i*PI*.25))
	s.put(r,Vector3(0,6.5,-.4),Vector3(8.2,1.5,.14),"8a3a34")
	words(r,Vector3(0,6.5,-.4),"E SE TORNA?",110,"f8e8c0")
	s.fence(r,Vector3(-4.,0,-1.4),Vector3(4.,0,-1.4),1.9)
	s.seal(r,190.)
	for i in 3:
		var p := Vector2(-61.+i*5.2,24.4-absf(i-1.)*.6)
		var c: Node3D = s.root(p,PI)
		s.put(c,Vector3(0,.55,0),Vector3(2.6,1.1,.8),"6a5244")
		s.put(c,Vector3(0,1.75,-.3),Vector3(2.6,.1,.1),"c8a050")
		for j in 7:
			s.put(c,Vector3(-1.2+j*.4,1.4,-.3),Vector3(.04,.7,.04),"c8a050")
		s.put(c,Vector3(0,2.25,-.3),Vector3(2.4,.6,.08),"8a3a34")
		words(c,Vector3(0,2.25,-.3),["POLIZZE","SINISTRI","RIMPIANTI"][i],40,"f8e8c0")
		s.fence(c,Vector3(-.9,0,0),Vector3(.9,0,0),.7)
		s.seal(c,110.)
	var gate: Node3D = s.root(Vector2(-31.,24.4),PI*.5+.35)
	for q in [-1,1]:
		s.put(gate,Vector3(q*3.,1.9,0),Vector3(.32,3.9,.32),"5a4438")
		s.wall(flat_(gate.transform*Vector3(q*3.,0,0)),.35)
	s.put(gate,Vector3(0,4.3,0),Vector3(6.6,1.,.12),"8a3a34")
	words(gate,Vector3(0,4.3,0),"MUTUA DEL NAUFRAGIO",56,"f8e8c0")
	s.seal(gate,150.)
	for p in [Vector2(-40.,24.),Vector2(-58.4,3.6),Vector2(-66.,12.),Vector2(-42.4,.6)]:
		lantern(p,"ffd890")
	when("held",func():
		# Whatever has been put away so that it does not get wet.
		var h: Node3D = s.root(Vector2(-46.,2.4),.2)
		for i in 6:
			s.put(h,Vector3(-1.6+i*.62,.24+.3*(i%2),.2*sin(i*2.)),Vector3(.55,.42,.4),["7a4a34","4f5a6a","6a5a3a"][i%3])
			s.put(h,Vector3(-1.6+i*.62,.24+.3*(i%2),.24+.2*sin(i*2.)),Vector3(.24,.16,.03),"efe6d0")
		s.seal(h,60.))
	when("free",func():
		# The boxes opened, and a floor to dance on, crooked.
		var h: Node3D = s.root(Vector2(-47.,5.))
		for i in 7:
			s.put(h,Vector3(sin(i*2.4)*2.6,.12,cos(i*2.4)*1.6),Vector3(.55,.24,.4),"7a5a44","box",Vector3(0,i*1.1,0))
		s.seal(h,60.))
	when("built",func():
		var h: Node3D = s.root(Vector2(-46.,8.),.2)
		for i in 9:
			s.put(h,Vector3(-3.2+i*.8,.05,0),Vector3(.76,.06,5.6),["9a7a54","8a6c4a"][i%2],"box",Vector3(0,0,.012))
		for x in [-3.6,3.6]:
			s.put(h,Vector3(x,1.5,-2.9),Vector3(.12,3.,.12),"5a4438")
		for i in 8:
			s.put(h,Vector3(-3.2+i*.92,2.85-.28*sin(i*PI/7.),-2.9),Vector3(.22,.28,.03),CLOTH[i%6])
		dusk(h,Vector3(0,2.4,-2.4),2.,8.)
		s.seal(h,90.))

# Under the bow of Saverna's ship, where it still drips.
func bow():
	var r: Node3D = s.root(Vector2(56.,-26.4),.4)
	s.put(r,Vector3(0,.32,0),Vector3(.9,.64,.9),"5a4438",.9)
	s.put(r,Vector3(0,.6,0),Vector3(.78,.04,.78),"5fa8b8",1)
	for i in 3:
		s.put(r,Vector3(0,1.4+i*.7,0),Vector3(.06,.16,.06),"a8d8e0","sphere")
	# A piece of the ship's side standing above it.
	s.put(r,Vector3(-.2,3.6,-.8),Vector3(3.4,.3,.24),"6a5040","box",Vector3(0,.2,.2))
	s.put(r,Vector3(-1.7,1.7,-.8),Vector3(.26,3.6,.26),"5a4438","box",Vector3(0,0,.06))
	s.put(r,Vector3(1.4,1.95,-.8),Vector3(.26,4.,.26),"5a4438","box",Vector3(0,0,-.05))
	s.light(r,Vector3(0,1.6,.3),Color("8ae0d8"),1.2,5.)
	s.wall(Vector2(56.,-26.4),.55)
	s.seal(r,80.)
	# Three buoys with a bell.
	for spec in [[Vector2(56.4,-38.4),"100","b04a4a"],[Vector2(45.4,-31.4),"98","4a7a8a"],[Vector2(54.4,-30.6),"99","c0a04a"]]:
		var b: Node3D = s.root(spec[0],.2)
		s.put(b,Vector3(0,.5,0),Vector3(1.1,1.,1.1),spec[2],.7)
		for i in 3:
			var a := i*TAU/3.
			s.put(b,Vector3(sin(a)*.25,1.5,cos(a)*.25),Vector3(.07,1.3,.07),"4a4c56","box",Vector3(cos(a)*-.18,0,sin(a)*.18))
		s.put(b,Vector3(0,1.55,0),Vector3(.36,.4,.36),"c8a050",.4)
		words(b,Vector3(0,.55,.58),spec[1],52,"f8e8c0")
		s.wall(spec[0],.6)
		s.seal(b,80.)
	# Two hiding places.
	var c: Node3D = s.root(Vector2(60.4,-29.2),.6)
	for q in [-1,1]:
		s.put(c,Vector3(q*.8,.5,0),Vector3(.12,1.,.12),"5a4438")
	s.put(c,Vector3(0,1.,.2),Vector3(1.8,.05,1.4),"8a5a5a","box",Vector3(.35,0,0))
	s.wall(Vector2(60.4,-29.2),.6)
	s.seal(c,50.)
	for p in [Vector2(47.6,-17.8),Vector2(57.6,-40.6)]:
		var d: Node3D = s.root(p,.3)
		s.put(d,Vector3(0,.55,0),Vector3(.8,1.1,.8),"6a5040",.9)
		for y in [.25,.85]:
			s.put(d,Vector3(0,y,0),Vector3(.86,.07,.86),"4a4c56",.9)
		s.wall(p,.5)
		s.seal(d,60.)
	when("!+da_capo",func(): shoes(Vector2(45.6,-36.)))
	when("+da_capo",func():
		# Whoever plays at night leaves a lamp for the others.
		var n: Node3D = s.root(Vector2(47.4,-19.4))
		s.put(n,Vector3(0,.16,0),Vector3(.22,.32,.22),"ffcb78")
		dusk(n,Vector3(0,.7,0),1.6,6.)
		s.seal(n,50.))
	lantern(Vector2(52.6,-21.4),"9ad8d0")
	lantern(Vector2(45.6,-26.6),"9ad8d0")

func shoes(p: Vector2):
	var r: Node3D = s.root(p,.3)
	for i in 4:
		s.put(r,Vector3(-.3+i*.17+(.12 if i>1 else 0.),.06,0),Vector3(.11,.12,.26),"6a3a2a" if i<2 else "3f4a5a")
	s.seal(r,30.)

# The lowest point, a boat lying on the bottom and a pump at work.
func pit():
	boat_at(Vector2(-7.4,52.6),-.08,Vector3(0,1.9,.12),1.5)
	s.wall(Vector2(-7.4,52.6),1.6)
	var r: Node3D = s.root(Vector2(-6.6,47.),.5)
	s.put(r,Vector3(0,.45,0),Vector3(1.1,.9,.8),"6a4a3a")
	s.put(r,Vector3(0,1.1,0),Vector3(.3,.7,.3),"b8924a",.9)
	s.put(r,Vector3(0,1.5,0),Vector3(1.9,.1,.12),"5a4438","box",Vector3(0,0,.22))
	for q in [-1,1]:
		s.put(r,Vector3(q*.9,1.5+q*.2,0),Vector3(.09,.09,.5),"d8c8a0")
	s.wall(Vector2(-6.6,47.),.7)
	s.seal(r,70.)
	lantern(Vector2(2.4,44.6),"ffe0a0")
	when("+senza_elmo",func(): helm(Vector2(-5.4,46.),false))

func signs():
	# Between the ships, once somebody has married there.
	when("+otto_metri",func():
		var r: Node3D = s.root(Vector2(0.,36.8))
		for x in [-4.,4.]:
			s.put(r,Vector3(x,1.3,0),Vector3(.14,2.6,.14),"5a4438")
		for i in 11:
			s.put(r,Vector3(-3.6+i*.72,2.4-.4*sin(i*PI/10.),0),Vector3(.76,.04,.04),"d8c8a0")
			if i%2:
				s.put(r,Vector3(-3.6+i*.72,2.1-.4*sin(i*PI/10.),0),Vector3(.2,.3,.02),CLOTH[i%6])
		s.seal(r,90.))
	when("+vicini",func():
		var r: Node3D = s.root(Vector2(4.4,34.6),-.6)
		s.put(r,Vector3(0,.45,0),Vector3(1.2,.1,.5),"7a5c44")
		s.put(r,Vector3(0,.85,-.24),Vector3(1.2,.5,.07),"7a5c44")
		for q in [-1,1]:
			s.put(r,Vector3(q*.5,.22,0),Vector3(.1,.44,.45),"4a382e")
		s.wall(Vector2(4.4,34.6),.6)
		s.seal(r,60.))
	var j: Node3D = s.root(Vector2(8.6,54.2),.4)
	s.put(j,Vector3(0,.35,0),Vector3(.7,.7,.7),"6a5444",1)
	s.put(j,Vector3(0,.78,0),Vector3(.3,.16,.24),"f0dcd8")
	s.seal(j,40.)
	var c: Node3D = s.root(Vector2(71.2,14.2),-1.6)
	s.put(c,Vector3(0,.8,0),Vector3(.12,1.6,.12),"5a4438")
	s.put(c,Vector3(0,1.4,.12),Vector3(.5,.5,.3),"8a4a3a")
	s.seal(c,40.)
	var b: Node3D = s.root(Vector2(23.,28.),.3)
	for q in [0,1]:
		s.put(b,Vector3(q*1.3,.25,q*.8),Vector3(.24,.5,.26),"4a382e")
		s.put(b,Vector3(q*1.3,.08,q*.8+.12),Vector3(.24,.16,.5),"4a382e")
	s.seal(b,40.)
	bloom(Vector2(23.,28.),"5a8a4a","e8c860")
	var t: Node3D = s.root(Vector2(-67.,4.4),1.2)
	s.put(t,Vector3(0,.9,0),Vector3(.14,1.8,.14),"5a4438")
	s.put(t,Vector3(0,1.4,.1),Vector3(.42,.56,.02),"efe6d0","box",Vector3(0,0,.1))
	s.seal(t,40.)
	for p in [Vector2(-58.,-34.2),Vector2(-46.4,-28.),Vector2(-52.4,-31.4)]:
		var e: Node3D = s.root(p)
		s.put(e,Vector3(0,.02,0),Vector3(1.7,.02,1.5),"4f7f90",1)
		s.seal(e,60.)

# The hold of Saverna's ship, against its sides: one walks in the middle.
func hold_(life):
	var up: Vector2 = life.ABOARD
	var ship = land.sea.ship.scene
	var block := func(p: Vector2,radius: float):
		ship.solid.append(Vector3(p.x,radius,p.y))
	# The galley: a stove, a pot one could sleep in.
	var k: Node3D = s.root(up+Vector2(4.9,31.4),-PI*.5)
	s.put(k,Vector3(0,.5,0),Vector3(2.4,1.,1.),"4a4c56")
	s.put(k,Vector3(-.3,1.35,0),Vector3(1.,.8,1.),"5a5e68",.85)
	s.put(k,Vector3(-.3,1.7,0),Vector3(.86,.04,.86),"b07a4a",1)
	s.put(k,Vector3(-.1,1.9,.1),Vector3(.06,.9,.06),"9a7a54","box",Vector3(.3,0,.3))
	s.put(k,Vector3(-.5,.42,.51),Vector3(.7,.36,.04),"ff9a50")
	for i in 5:
		s.put(k,Vector3(.75+.1*(i%2),1.08+.02*i,-.3+.15*i),Vector3(.18,.17,.18),"c89a5a","sphere")
	s.light(k,Vector3(-.3,1.3,1.1),Color("ff9a58"),1.8,7.)
	s.seal(k,60.)
	for z in [30.6,32.2]:
		block.call(Vector2(5.1,z),.75)
	# Bunks on both sides, two high.
	for spec in [[-5.,19.2],[-5.,12.4],[-5.,-4.4],[5.,17.6],[5.,11.2],[5.,-8.2],[5.,-11.4]]:
		var b: Node3D = s.root(up+Vector2(spec[0],spec[1]))
		for y in [.45,1.55]:
			s.put(b,Vector3(0,y,0),Vector3(1.05,.09,2.3),"6a5444")
			s.put(b,Vector3(0,y+.13,.1),Vector3(.95,.16,2.),["5a6a78","7a5a50","6a6e54"][int(absf(spec[1]))%3])
			s.put(b,Vector3(0,y+.25,-.85),Vector3(.7,.14,.4),"d8d4c8")
		for z in [-1.1,1.1]:
			for x in [-.5,.5]:
				s.put(b,Vector3(x,1.,z),Vector3(.09,2.,.09),"4a382e")
		s.seal(b,60.)
		for z in [-.7,.7]:
			block.call(Vector2(spec[0]*1.04,spec[1]+z),.75)
	# The one too many, made up.
	var e: Node3D = s.root(up+Vector2(5.2,35.2))
	s.put(e,Vector3(0,.45,0),Vector3(1.05,.09,2.3),"8a6a4a")
	s.put(e,Vector3(0,.6,.1),Vector3(.95,.18,2.),"a86a58")
	s.put(e,Vector3(0,.74,-.85),Vector3(.7,.14,.4),"f0ece0")
	s.seal(e,50.)
	block.call(Vector2(5.3,34.8),.7)
	block.call(Vector2(5.3,35.8),.7)
	# The long table and its thirty-one plates.
	var t: Node3D = s.root(up+Vector2(-4.5,37.8))
	s.put(t,Vector3(0,.76,0),Vector3(1.3,.09,7.4),"8a6a4a")
	for z in [-3.2,0.,3.2]:
		s.put(t,Vector3(0,.38,z),Vector3(.9,.72,.12),"5a4438")
	s.put(t,Vector3(1.,.42,0),Vector3(.36,.08,7.),"7a5c44")
	for i in 16:
		s.put(t,Vector3(-.36+.72*(i%2),.83,-3.4+.46*i),Vector3(.32,.05,.32),"d8d4c8",.8)
	s.light(t,Vector3(.6,2.4,0),Color("ffcf8a"),1.1,6.)
	s.seal(t,60.)
	for i in 6:
		block.call(Vector2(-4.7,34.6+i*1.3),1.1)
	var steam := func():
		var p: Node3D = s.root(up+Vector2(-4.5,37.8))
		for i in 16:
			s.put(p,Vector3(-.36+.72*(i%2),.88,-3.4+.46*i),Vector3(.24,.04,.24),"b07a4a",.8)
		s.seal(p,40.)
	when("-arrivati",steam)
	# The book on its stand, by the wheel.
	var j: Node3D = s.root(up+Vector2(2.2,-28.2),-.5)
	s.put(j,Vector3(0,.55,0),Vector3(.3,1.1,.3),"5a4438")
	s.put(j,Vector3(0,1.14,0),Vector3(.8,.07,.6),"6a3a2a","box",Vector3(.3,0,0))
	s.put(j,Vector3(0,1.2,0),Vector3(.72,.04,.52),"efe6d0","box",Vector3(.3,0,0))
	s.light(j,Vector3(0,1.7,.4),Color("ffe0a0"),.9,4.)
	s.seal(j,50.)
	block.call(Vector2(2.2,-28.2),.35)
	when("+arrivati",func():
		var b: Node3D = s.root(up+Vector2(-3.9,15.6))
		for i in 6:
			s.put(b,Vector3(-.1,.06,-1.6+i*.5+(.1 if i%2 else 0.)),Vector3(.26,.12,.12),"4a382e")
		s.seal(b,40.))

func flat_(p: Vector3) -> Vector2:
	return Vector2(p.x-C.x,p.z-C.y)
