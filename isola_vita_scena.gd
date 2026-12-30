extends "res://contrada_scena.gd"

# What came up with the lake bed: houses that still drip, washing lines where
# people hang themselves to dry, a mangle, a tub to learn swimming in, and
# across the island a school in the open with a blackboard as large as a
# house. Points from the middle of the island.
const Isle = preload("res://isola_scena.gd")
const HOUSES := [[Vector2(-61,-9),1.07],[Vector2(-52,-16),.15],[Vector2(-40,-13),-.785],[Vector2(-62,5),2.16],[Vector2(-50,11),3.14]]
const CLOTH := ["d8d0c0","8fb0b8","b86a58","c8b070","7a8a9a","e0dcd0"]

func herb(p: Vector2) -> Node3D:
	return bloom(p,"5a7a5a","c8e0d0")

func parts(life) -> Array:
	return [shore,func(): stores_of(life),village,school,signs,func():
		when("@gita",func(): props["cartella"] = cart("7a8a9a"))]

func shore():
	var isle = land.isle.scene
	var lay := func(p: Vector2) -> float:
		var old: float = p.length()/Isle.shore(atan2(p.x,p.y))
		var out: float = terra.coast(p)
		if old<.86 or out>5.:
			return INF
		var h := .05*sin(p.x*.5)*sin(p.y*.43) if out<-3. else 0.
		if old<1.:
			h = minf(h,-.07*(1.-old)/.14)
		return h-maxf(0.,out)*.36-.02*smoothstep(-2.,0.,out)
	var earth := MeshInstance3D.new()
	earth.mesh = terra.mesh(80.,50.,1.,lay)
	earth.material_override = isle.lent.soil
	earth.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	s.stage.add_child(earth)
	earth.position = terra.C
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var reeds := []
	var grass := []
	var snags := [[],[]]
	var stones: Node3D = s.root(Vector2.ZERO)
	for i in 5200:
		var p := Vector2(rng.randf_range(-79.,79.),rng.randf_range(-49.,30.))
		var out: float = terra.coast(p)
		var old: float = p.length()/Isle.shore(atan2(p.x,p.y))
		if out>1.4 or old<1.04:
			continue
		var size := rng.randf_range(.7,1.4)
		var stand := Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3(size*.8,size,size*.8)),Vector3(p.x,-.04,p.y))
		if out>-1.1:
			if i%3 and reeds.size()<460:
				reeds.append(stand.scaled_local(Vector3(1.7,2.,1.7)).translated(Vector3(0,-.15,0)))
			elif i%11==0 and out>-.2 and stones.get_child_count()<46:
				s.put(stones,Vector3(p.x,-.2,p.y),Vector3(1.3,.9,1.)*size,"50525b","stone",Vector3(0,rng.randf()*TAU,0))
		elif out<-1.6 and _wild(p,3.) and grass.size()<700 and i%2:
			grass.append(stand)
		elif i%9==0 and out<-2. and _wild(p,7.) and snags[0].size()+snags[1].size()<26 and not (snags[0]+snags[1]).any(func(t): return t.origin.distance_to(stand.origin)<4.):
			var tall := rng.randf_range(.7,1.15)
			snags[i%2].append(Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3.ONE*tall),Vector3(p.x,-.1,p.y)))
			s.wall(p,.45*tall)
	s.seal(stones,150.)
	s.strew(land.scenery.near_grass,reeds,isle.lent.straw,60.)
	s.strew(land.scenery.near_grass,grass,isle.lent.straw,46.)
	for k in 2:
		s.strew(isle.lent.snags[k],snags[k],isle.lent.ash,110.,true)
	# Boards over the mud, from the circle to both sides.
	for way in [[Vector2(-9.,-2.6),Vector2(-20.,-2.6),Vector2(-31.,-3.),Vector2(-42.,-3.6)],[Vector2(9.,-4.),Vector2(20.,-6.),Vector2(31.,-6.),Vector2(38.,-6.)]]:
		var r: Node3D = s.root(Vector2.ZERO)
		for k in way.size()-1:
			var many := int(way[k].distance_to(way[k+1])/.62)
			for i in many:
				var p: Vector2 = way[k].lerp(way[k+1],float(i)/many)
				var turn: float = atan2(way[k+1].x-way[k].x,way[k+1].y-way[k].y)
				s.put(r,Vector3(p.x,.03+.02*(i%2),p.y),Vector3(1.9+.2*sin(i*2.),.07,.5),["64504a","594031","6a564c"][i%3],"box",Vector3(0,turn+.05*sin(i*3.),0))
		s.seal(r,110.)

# Away from whoever lives, works or fights here.
func _wild(p: Vector2,room: float) -> bool:
	if p.distance_to(Vector2(-50,-3))<14.+room or p.distance_to(Vector2(50,-10))<14.+room:
		return false
	for way in [[Vector2(-9.,-2.6),Vector2(-42.,-3.6)],[Vector2(9.,-4.),Vector2(38.,-6.)],[Vector2(-45,-18),Vector2(-31,-36)],[Vector2(-31,-37),Vector2(31,-38)],[Vector2(31,-37),Vector2(45,-20)],[Vector2(0,-24),Vector2(0,-37)]]:
		if p.distance_to(Geometry2D.get_closest_point_to_segment(p,way[0],way[1]))<room*.6:
			return false
	return true

func stores_of(life):
	for p in life.FORT.stores:
		s.wall(p,.9)
		store(lectern(p,true),lectern(p,false))

# A desk with the great book of those who were promoted.
func lectern(p: Vector2,whole: bool) -> Node3D:
	var r: Node3D = s.root(p,atan2(50.-p.x,-6.-p.y))
	s.put(r,Vector3(0,.55,0),Vector3(.5,1.1,.5),"5a4438")
	s.put(r,Vector3(0,.08,0),Vector3(1.1,.16,1.),"4a382e")
	s.put(r,Vector3(0,1.16,.05),Vector3(1.3,.08,.95),"6a5040","box",Vector3(.3,0,0))
	if whole:
		for q in [-1,1]:
			s.put(r,Vector3(q*.3,1.25,.05),Vector3(.58,.1,.78),"efe6d0","box",Vector3(.3,0,-q*.08))
			for i in 5:
				s.put(r,Vector3(q*.3,1.4-i*.04,-.2+i*.12),Vector3(.4,.012,.02),"6a5a50","box",Vector3(.3,0,-q*.08))
		for q in [-1,1]:
			s.put(r,Vector3(q*.75,.9,0),Vector3(.08,1.8,.08),"392b30")
			s.put(r,Vector3(q*.75,1.9,0),Vector3(.12,.24,.12),"ffcb78")
		s.light(r,Vector3(0,1.9,.4),Color("ffd08a"),1.3,6.)
	else:
		for i in 9:
			s.put(r,Vector3(sin(i*2.4)*(.6+i*.14),.05,cos(i*2.4)*(.6+i*.12)),Vector3(.34,.02,.44),"e6dcc4","box",Vector3(0,i*1.3,0))
	s.seal(r,110.)
	return r

func cloth(r: Node3D,p: Vector3,wide: float,drop: float,tint: String,turn:=0.):
	s.put(r,p+Vector3(0,-drop*.5,0),Vector3(wide,drop,.03),tint,"box",Vector3(.06,turn,0))
	for q in [-1,1]:
		s.put(r,p+Vector3(q*wide*.38,.03,0).rotated(Vector3.UP,turn),Vector3(.04,.12,.05),"c8a878")

# A line between two posts, with what is drying on it.
func line(a: Vector2,b: Vector2,seed_: int,sleeves:=false):
	var r: Node3D = s.root(a,atan2(-(b.y-a.y),b.x-a.x))
	var long := a.distance_to(b)
	for x in [0.,long]:
		s.put(r,Vector3(x,1.2,0),Vector3(.13,2.5,.13),"5a4a3e")
		s.put(r,Vector3(x,2.4,0),Vector3(.1,.08,.8),"5a4a3e")
	s.put(r,Vector3(long*.5,2.3,0),Vector3(long,.025,.025),"d8d0b8")
	var n := int(long/1.05)
	for i in n:
		var drop := .8+.5*absf(sin(i*2.+seed_))
		cloth(r,Vector3(.7+i*1.02,2.28,0),.74,drop,CLOTH[(i+seed_)%6])
		if sleeves and i%2==0:
			for q in [-1,1]:
				s.put(r,Vector3(.7+i*1.02+q*.46,1.98,0),Vector3(.2,.62,.03),CLOTH[(i+seed_)%6],"box",Vector3(0,0,q*.35))
	s.wall(a,.25)
	s.wall(b,.25)
	s.seal(r,80.)

func village():
	for one in HOUSES:
		s.cottage(one[0],one[1])
		# The mark of the water, still at the height of the windows.
		var w: Node3D = s.root(one[0],one[1])
		for q in [-1,1]:
			s.put(w,Vector3(q*2.95,1.35,0),Vector3(.05,.16,4.7),"3f6a62")
			for i in 4:
				s.put(w,Vector3(q*2.97,1.1-.12*(i%2),-1.7+i*1.1),Vector3(.05,.5+.2*(i%2),.12),"4a7a6a")
		s.seal(w,60.)
	for p in [Vector2(-31.6,-6.6),Vector2(-43.4,-7.4),Vector2(-57.6,-12.6),Vector2(-56.4,3.8),Vector2(-44.2,9.2)]:
		lantern(p,"9fe0d0")
	line(Vector2(-41.6,-6.4),Vector2(-36.4,-7.6),1,true)
	line(Vector2(-65.8,-1.8),Vector2(-62.,-3.6),3)
	line(Vector2(-55.,13.6),Vector2(-60.4,13.4),5,true)
	# The fire where one dries oneself.
	var f: Node3D = s.root(Vector2(-50.8,-4.4))
	Hearth.bed(land,f,Vector3(0,.04,0),.6,1.5)
	s.light(f,Vector3(0,1.4,0),Color("ff9a58"),2.,9.)
	s.wall(Vector2(-50.8,-4.4),.8)
	for i in 5:
		var a := i*TAU/5.+.4
		s.put(f,Vector3(sin(a)*3.2,.2,cos(a)*3.2),Vector3(.55,.4,.55),"6a5444",1)
	s.seal(f,90.)
	# Cesira's mangle: two rollers taller than a man.
	var m: Node3D = s.root(Vector2(-45.2,4.),.0)
	for q in [-1,1]:
		s.put(m,Vector3(q*1.1,1.1,0),Vector3(.2,2.2,.5),"5a4438")
	for y in [.85,1.5]:
		s.put(m,Vector3(0,y,0),Vector3(.52,2.,.52),"b09a7c",1,Vector3(0,0,PI*.5))
	s.put(m,Vector3(1.35,1.5,0),Vector3(.1,.1,.1),"392b30")
	s.put(m,Vector3(1.45,1.75,.12),Vector3(.08,.7,.08),"392b30","box",Vector3(.4,0,0))
	s.put(m,Vector3(0,.12,.5),Vector3(1.8,.24,.8),"4a3a34")
	s.put(m,Vector3(0,.26,.5),Vector3(1.6,.02,.6),"6fa0b0")
	s.wall(Vector2(-45.2,4.),1.2)
	s.seal(m,80.)
	# Fiorenza's sea.
	var t: Node3D = s.root(Vector2(-60.6,-3.0),.3)
	s.put(t,Vector3(0,.42,0),Vector3(2.4,.84,2.4),"7a5a44",.95)
	for y in [.2,.66]:
		s.put(t,Vector3(0,y,0),Vector3(2.46,.09,2.46),"4a4448",.96)
	s.put(t,Vector3(0,.8,0),Vector3(2.1,.04,2.1),"6fa0b0",1)
	s.put(t,Vector3(.5,.92,.3),Vector3(.5,.2,.5),"d8a040",1)
	s.wall(Vector2(-60.6,-3.),1.3)
	s.seal(t,80.)
	# The barrel Santo looks into, with a mark for each record.
	var b: Node3D = s.root(Vector2(-54.2,-8.2))
	s.put(b,Vector3(0,.5,0),Vector3(.86,1.,.86),"6a4c38",.9)
	s.put(b,Vector3(0,.99,0),Vector3(.74,.03,.74),"6fa0b0",1)
	for i in 9:
		s.put(b,Vector3(sin(i*.24-1.)*.44,.35+.04*i,cos(i*.24-1.)*.44),Vector3(.02,.1,.03),"e8dcc4")
	s.wall(Vector2(-54.2,-8.2),.5)
	s.seal(b,60.)
	# Elide's bells, from the smallest.
	var e: Node3D = s.root(Vector2(-57.4,8.2),.9)
	for q in [-1,1]:
		s.put(e,Vector3(q*1.6,1.1,0),Vector3(.12,2.2,.12),"5a4438")
	s.put(e,Vector3(0,2.2,0),Vector3(3.5,.12,.16),"5a4438")
	for i in 6:
		var size := .2+.05*i
		s.put(e,Vector3(-1.3+i*.52,2.-size*.6,0),Vector3(size,size*1.2,size),"8aa088",.5)
	s.wall(Vector2(-57.4,8.2),1.2)
	s.seal(e,80.)
	when("+settimo_posto",func():
		var q_: Node3D = s.root(Vector2(-3.6,-30.),.2)
		s.put(q_,Vector3(0,.7,0),Vector3(.9,1.5,.5),"6c7078","stone")
		s.light(q_,Vector3(0,1.2,.6),Color("a0b0ff"),.9,5.)
		s.seal(q_,80.))
	# Six chairs in front of nobody.
	var c: Node3D = s.root(Vector2(-47.4,-12.),0.)
	for i in 6:
		chair(c,Vector3(-.9+(i%3)*.8,0,(i/3)*.9-.3),PI)
	s.wall(Vector2(-47.4,-12.),1.)
	s.seal(c,70.)
	# The stall of fresh water.
	var k: Node3D = s.root(Vector2(-38.4,3.6),1.4)
	s.put(k,Vector3(0,.85,0),Vector3(2.2,.1,.95),"8a6a4a")
	for q in [-1,1]:
		s.put(k,Vector3(q*1.,1.2,-.4),Vector3(.1,2.4,.1),"5a4038")
		s.put(k,Vector3(q*.85,.42,0),Vector3(.1,.84,.75),"5a4038")
	s.put(k,Vector3(0,2.35,-.1),Vector3(2.5,.07,1.4),"4f8a8a","box",Vector3(.2,0,0))
	for i in 6:
		s.put(k,Vector3(-.8+i*.32,1.02,-.1+.2*(i%2)),Vector3(.14,.24,.14),["6fb0c0","9ad0c8","5a8aa0"][i%3],.7)
	s.wall(Vector2(-38.4,3.6),1.)
	s.seal(k,70.)
	# Narciso's boat, pulled ashore, and his line that goes to friends.
	var n: Node3D = s.root(Vector2(-69.6,5.2),.5)
	for q in [-1,1]:
		s.put(n,Vector3(q*.6,.45,0),Vector3(.1,.6,3.6),"6a5a54","box",Vector3(0,0,q*.35))
	s.put(n,Vector3(0,.2,0),Vector3(1.,.12,3.4),"594a44")
	for z in [-1.2,.3,1.2]:
		s.put(n,Vector3(0,.55,z),Vector3(1.3,.07,.3),"7a6450")
	s.put(n,Vector3(-.6,1.4,-1.4),Vector3(.05,2.6,.05),"b89a6a","box",Vector3(.5,0,.5))
	s.wall(Vector2(-69.6,5.2),1.4)
	s.seal(n,80.)

func chair(r: Node3D,p: Vector3,turn: float):
	var b := Basis(Vector3.UP,turn)
	s.put(r,p+Vector3(0,.42,0),Vector3(.42,.06,.42),"7a5a44","box",Vector3(0,turn,0))
	s.put(r,p+Vector3(0,.2,0),Vector3(.34,.4,.34),"5a4438","box",Vector3(0,turn,0))
	s.put(r,p+b*Vector3(0,.72,-.2),Vector3(.42,.6,.05),"7a5a44","box",Vector3(0,turn,0))

func desk(p: Vector2,turn: float,tumbled:=false):
	var r: Node3D = s.root(p,turn)
	var lean := Vector3(0,0,1.4) if tumbled else Vector3.ZERO
	s.put(r,Vector3(0,.72 if not tumbled else .5,0),Vector3(1.4,.08,.7),"7a5c44","box",lean)
	for q in [-1,1]:
		s.put(r,Vector3(q*.6,.36,0),Vector3(.08,.72,.6),"4a382e","box",lean)
	s.put(r,Vector3(0,.42,.75),Vector3(1.3,.07,.34),"6a5040","box",lean)
	s.wall(p,.7)
	s.seal(r,80.)

func school():
	# The blackboard with every trade of the world, one over the other.
	var b: Node3D = s.root(Vector2(50.,-16.4),0.)
	for q in [-1,1]:
		s.put(b,Vector3(q*4.,2.3,0),Vector3(.3,4.8,.3),"5a4438")
		s.put(b,Vector3(q*4.,1.2,-1.),Vector3(.2,3.,.2),"5a4438","box",Vector3(.55,0,0))
	s.put(b,Vector3(0,2.8,0),Vector3(8.4,3.4,.2),"5a4438")
	s.put(b,Vector3(0,2.8,.08),Vector3(8.,3.,.12),"20302c")
	s.put(b,Vector3(0,1.02,.3),Vector3(7.,.1,.35),"6a5040")
	s.fence(b,Vector3(-3.6,0,0),Vector3(3.6,0,0),.8)
	s.seal(b,150.)
	when("held",func():
		var w: Node3D = s.root(Vector2(50.,-16.4))
		for i in 42:
			s.put(w,Vector3(-3.6+fmod(i*1.37,7.2),1.7+fmod(i*.61,2.3),.16),Vector3(.5+.5*absf(sin(i)),.05,.02),"d8dcd4","box",Vector3(0,0,.3*sin(i*2.7)))
		words(w,Vector3(0,3.4,.18),"TUTTO, IN UNA MATTINA",120,"f0f0e4")
		s.seal(w,110.))
	when("again",func():
		var w: Node3D = s.root(Vector2(50.,-16.4))
		words(w,Vector3(0,3.,.18),"RIAPERTE LE ISCRIZIONI",120,"f0f0e4")
		s.seal(w,110.))
	when("free",func():
		var w: Node3D = s.root(Vector2(50.,-16.4))
		words(w,Vector3(0,3.2,.18),"Io torno\nTu torni",150,"f0f0e4")
		s.seal(w,110.))
	for i in 3:
		desk(Vector2(43.6+i*6.4,1.6),PI)
		desk(Vector2(46.8+i*5.4,5.4),PI)
	# The gate with its bell, and the teacher's desk one calls the names from.
	var g: Node3D = s.root(Vector2(34.4,-6.),-PI*.5)
	for q in [-1,1]:
		s.put(g,Vector3(q*2.6,1.7,0),Vector3(.3,3.5,.3),"5a4438")
	s.put(g,Vector3(0,3.4,0),Vector3(6.,.3,.35),"5a4438")
	s.put(g,Vector3(0,3.95,0),Vector3(4.6,.8,.12),"7a5c44")
	words(g,Vector3(0,3.95,0),"SCUOLA DELL’OTTAVO",62,"f0e0c0")
	s.put(g,Vector3(1.6,2.9,0),Vector3(.4,.46,.4),"b8924a",.45)
	for q in [-1,1]:
		var p: Vector3 = g.transform*Vector3(q*2.6,0,0)
		s.wall(flat_(p),.3)
	s.seal(g,130.)
	desk(Vector2(38.4,-3.),-.9)
	for p in [Vector2(42.4,-15.6),Vector2(58.4,-15.6),Vector2(61.6,-4.),Vector2(41.6,-1.6)]:
		lantern(p,"ffd890")
	when("calm",func():
		for spec in [[Vector2(56.6,-1.6),.5]]:
			var r: Node3D = s.root(spec[0],spec[1])
			for i in 7:
				s.put(r,Vector3(sin(i*2.)*1.2,.04,cos(i*2.)*1.),Vector3(.4,.02,.3),"efe6d0","box",Vector3(0,i,0))
			s.seal(r,50.))
	when("built",func():
		# Things made badly and proudly: a chair, a basket, a horseshoe.
		var r: Node3D = s.root(Vector2(56.6,-12.4),-.4)
		s.put(r,Vector3(0,.7,0),Vector3(2.8,.1,.9),"8a6a4a")
		for q in [-1,1]:
			s.put(r,Vector3(q*1.2,.35,0),Vector3(.1,.7,.7),"5a4438")
		s.put(r,Vector3(-.8,.95,0),Vector3(.6,.4,.6),"c8a060",.8)
		s.put(r,Vector3(.1,.9,0),Vector3(.3,.3,.3),"8a8f98","stone")
		s.put(r,Vector3(.9,.98,0),Vector3(.5,.46,.3),"7a5a44","box",Vector3(0,.3,.12))
		s.wall(Vector2(56.6,-12.4),1.2)
		s.seal(r,70.))

func flat_(p: Vector3) -> Vector2:
	return Vector2(p.x-C.x,p.z-C.y)

func signs():
	# Three stones that ring, before the circle of the six.
	for spec in [[Vector2(-3.,-14.),.7],[Vector2(0.,-15.),1.],[Vector2(3.,-14.),.55]]:
		var r: Node3D = s.root(spec[0]+Vector2(0,-1.4),spec[0].x)
		s.put(r,Vector3(0,.35,0),Vector3(.8,.9,.6)*spec[1],"8a94a0","stone")
		s.put(r,Vector3(0,.5*spec[1],.28),Vector3(.2,.2,.04),"c0d8e8")
		s.seal(r,60.)
	# The bench of the masters: six hollows and room for one more.
	var b: Node3D = s.root(Vector2(-7.,-38.6))
	s.put(b,Vector3(0,.45,0),Vector3(5.4,.18,.7),"6c7078")
	for q in [-1,0,1]:
		s.put(b,Vector3(q*2.2,.2,0),Vector3(.5,.5,.6),"5a5e68","stone")
	for i in 6:
		s.put(b,Vector3((-2.35 if i<3 else .95)+(i%3)*.7,.55,0),Vector3(.5,.03,.5),"4a4e58",1)
	s.fence(b,Vector3(-2.2,0,0),Vector3(2.2,0,0),.5)
	s.seal(b,80.)
	when("-pagella held",func():
		var r: Node3D = s.root(Vector2(-11.2,-36.2),.5)
		s.put(r,Vector3(0,.3,0),Vector3(.7,.6,.6),"6c7078","stone")
		s.put(r,Vector3(0,.63,0),Vector3(.3,.02,.4),"efe6d0","box",Vector3(0,.3,0))
		s.seal(r,50.))
	# A handkerchief on a branch.
	var h: Node3D = s.root(Vector2(-37.,-26.2))
	s.put(h,Vector3(0,.8,0),Vector3(.12,1.7,.12),"4a3a34","box",Vector3(0,0,.2))
	s.put(h,Vector3(-.3,1.3,0),Vector3(.6,.07,.07),"4a3a34","box",Vector3(0,0,-.4))
	s.put(h,Vector3(-.45,1.2,0),Vector3(.2,.34,.03),"e8e0e8","box",Vector3(0,.3,.1))
	s.seal(h,60.)
	when("+madre_salita",func():
		var r: Node3D = s.root(Vector2(-66.6,-8.6))
		s.put(r,Vector3(0,.4,0),Vector3(1.4,.1,.5),"7a5a44")
		s.put(r,Vector3(-.4,.5,0),Vector3(.24,.04,.08),"c8b890")
		for q in [-1,1]:
			s.put(r,Vector3(q*.55,.2,0),Vector3(.1,.4,.4),"5a4438")
		s.seal(r,50.))
	# The stone of whoever counted waves.
	var c: Node3D = s.root(Vector2(27.4,-43.2),.3)
	s.put(c,Vector3(0,.7,0),Vector3(1.8,1.7,1.),"5a5e68","stone")
	for i in 18:
		s.put(c,Vector3(-.6+(i%6)*.2,1.1-(i/6)*.24,.52),Vector3(.03 if i<17 else .06,.18,.03),"c8ccd0")
	s.wall(Vector2(27.4,-43.2),.9)
	s.seal(c,70.)
