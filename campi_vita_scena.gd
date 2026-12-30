extends "res://contrada_scena.gd"

# What life adds to the fields: one table long enough for a village, the bell
# of noon, a boundary stone that leaves a trail, three ovens as large as huts,
# and the canteen that takes their place.
const HOUSES := [[Vector2(136.6,-27.8),0.60],[Vector2(150,-27.6),-0.52],[Vector2(156,-13.6),-1.85],[Vector2(149.2,-5.6),-2.71],[Vector2(132,-11.4),2.01]]

func herb(p: Vector2) -> Node3D:
	return bloom(p,"7a8a4a","f4ecd0")

func make(life):
	for p in life.FORT.stores:
		s.wall(p,1.9)
		store(oven(p,true),oven(p,false))
	village()
	bakery()
	signs()
	when("@carro",func():
		props["carro"] = cart("e0b060"))

func loaf(r: Node3D,p: Vector3,size:=1.,tint:="d89a48"):
	s.put(r,p,Vector3(.42,.24,.3)*size,tint,"sphere")
	s.put(r,p+Vector3(0,.1,0)*size,Vector3(.3,.04,.05)*size,"f0cc88","box",Vector3(0,.5,0))

func oven(p: Vector2,lit: bool) -> Node3D:
	var r: Node3D = s.root(p,atan2(72.-p.x,-19.-p.y))
	s.put(r,Vector3(0,.35,0),Vector3(3.5,.8,3.3),"7a6a64")
	s.put(r,Vector3(0,1.1,0),Vector3(3.2,2.8,3.),"b08468" if lit else "7a6864","sphere")
	s.put(r,Vector3(0,2.7,-.5),Vector3(.6,1.4,.6),"6a5a58",.8)
	s.put(r,Vector3(0,1.15,1.36),Vector3(1.3,.95,.4),"2a1c1a","sphere")
	for i in 7:
		var a := -PI*.5+i*PI/6.
		s.put(r,Vector3(sin(a)*.76,1.05+cos(a)*.62,1.5),Vector3(.26,.24,.3),["8a5a48","9a6a54"][i%2],"box",Vector3(0,0,-a))
	if lit:
		s.put(r,Vector3(0,1.02,1.48),Vector3(1.,.5,.2),"ff9a40","sphere")
		s.light(r,Vector3(0,1.3,2.2),Color("ff9a50"),1.8,7.)
		plume(r,Vector3(0,3.4,-.5),"e8dcc44a",.9)
	else:
		s.put(r,Vector3(0,.95,1.5),Vector3(1.1,.4,.3),"3a3434","sphere")
	s.put(r,Vector3(1.9,.5,1.2),Vector3(.9,.7,.6),"e8dcc4","sphere")
	s.seal(r,140.)
	return r

func chair(r: Node3D,p: Vector3,turn: float):
	var b := Basis(Vector3.UP,turn)
	s.put(r,p+Vector3(0,.42,0),Vector3(.42,.06,.42),"7a5a44","box",Vector3(0,turn,0))
	s.put(r,p+Vector3(0,.2,0),Vector3(.34,.4,.34),"5a4438","box",Vector3(0,turn,0))
	s.put(r,p+b*Vector3(0,.72,-.2),Vector3(.42,.6,.05),"7a5a44","box",Vector3(0,turn,0))

func village():
	for one in HOUSES:
		s.cottage(one[0],one[1])
	for p in [Vector2(138.6,-9.6),Vector2(134.6,-20.4),Vector2(144.,-26.2),Vector2(153.6,-19.8)]:
		lantern(p,"ffc27a")
	# The long table, laid for whoever comes.
	var t: Node3D = s.root(Vector2(146.,-17.4),.35)
	for k in 3:
		s.put(t,Vector3(-2.2+k*2.2,.8,.05*sin(k*3.)),Vector3(2.16,.1,1.05),["8a6a4a","7a5a40","94724e"][k])
		for z in [-.4,.4]:
			s.put(t,Vector3(-2.2+k*2.2,.4,z),Vector3(.14,.8,.12),"5a4438")
	s.put(t,Vector3(0,.86,0),Vector3(6.2,.03,.5),"e8dcc4")
	for i in 11:
		s.put(t,Vector3(-3.+i*.6,.89,.36*(1 if i%2 else -1)),Vector3(.28,.05,.28),"f0e8dc",1)
	for i in 3:
		loaf(t,Vector3(-2.+i*1.9,.98,0),1.1)
	s.put(t,Vector3(1.,1.05,.05),Vector3(.18,.4,.18),"4a6a4a",.7)
	for i in 6:
		chair(t,Vector3(-2.7+i*1.08,0,.98*(1 if i%2 else -1)),PI if i%2 else 0.)
	for q in [-2.2,0.,2.2]:
		s.wall(Vector2(146.,-17.4)+Vector2(q*cos(.35),-q*sin(.35)),.95)
	s.seal(t,90.)
	# The kitchen in the open.
	var f: Node3D = s.root(Vector2(139.6,-18.6))
	Hearth.bed(land,f,Vector3(0,.04,0),.5,1.2)
	for i in 3:
		var a := i*TAU/3.
		s.put(f,Vector3(sin(a)*.45,1.05,cos(a)*.45),Vector3(.07,2.3,.07),"3a2f2a","box",Vector3(-.4*cos(a),0,.4*sin(a)))
	s.put(f,Vector3(0,.95,0),Vector3(.85,.65,.85),"26222a","sphere")
	s.light(f,Vector3(0,1.4,0),Color("ff9a58"),1.6,8.)
	s.wall(Vector2(139.6,-18.6),.8)
	s.seal(f,90.)
	# The bell of noon, without its clapper until the oven is dealt with.
	var b: Node3D = s.root(Vector2(143.8,-9.),.2)
	for q in [-1,1]:
		s.put(b,Vector3(q*.75,1.5,0),Vector3(.16,3.1,.16),"5a4438")
	s.put(b,Vector3(0,3.,0),Vector3(1.9,.18,.2),"5a4438")
	s.put(b,Vector3(0,2.45,0),Vector3(.7,.75,.7),"b8924a",.45)
	s.put(b,Vector3(0,2.1,0),Vector3(.84,.14,.84),"a07c3c",1)
	s.put(b,Vector3(0,3.2,0),Vector3(2.3,.08,.9),"6a4a40","box",Vector3(.1,0,0))
	s.wall(Vector2(143.8,-9.),.7)
	s.seal(b,90.)
	when("calm",func():
		var c: Node3D = s.root(Vector2(143.8,-9.),.2)
		s.put(c,Vector3(0,1.95,0),Vector3(.14,.5,.14),"3a3438",.8)
		s.seal(c,50.))
	# The dough trough.
	var m: Node3D = s.root(Vector2(141.4,-26.),.2)
	s.put(m,Vector3(0,.7,0),Vector3(1.7,.4,.8),"8a6a4a")
	s.put(m,Vector3(0,.92,0),Vector3(1.5,.16,.62),"f0e6d2","sphere")
	for q in [-1,1]:
		s.put(m,Vector3(q*.7,.28,0),Vector3(.12,.56,.7),"5a4438")
	s.wall(Vector2(141.4,-26.),.9)
	s.seal(m,60.)
	# Seeds, tonics, gossip.
	var k_: Node3D = s.root(Vector2(136.4,-16.),1.1)
	s.put(k_,Vector3(0,.85,0),Vector3(2.2,.1,.95),"8a6a4a")
	for q in [-1,1]:
		s.put(k_,Vector3(q*1.,1.2,-.4),Vector3(.1,2.4,.1),"5a4038")
		s.put(k_,Vector3(q*.85,.42,0),Vector3(.1,.84,.75),"5a4038")
	s.put(k_,Vector3(0,2.35,-.1),Vector3(2.5,.07,1.4),"a8483a","box",Vector3(.2,0,0))
	for i in 5:
		s.put(k_,Vector3(-.8+i*.4,1.,0),Vector3(.3,.22,.4),["c0a05a","9a7a4a","7a8a4a"][i%3],"sphere")
	s.wall(Vector2(136.4,-16.),1.)
	s.seal(k_,70.)
	# The post where somebody has been counting for sixty-two years.
	var p_: Node3D = s.root(Vector2(152.4,-23.6),.4)
	s.put(p_,Vector3(0,1.1,0),Vector3(.26,2.3,.26),"6a5444",.9)
	for i in 14:
		s.put(p_,Vector3(.14*sin(i*.9),.4+i*.12,.14*cos(i*.9)),Vector3(.1,.025,.03),"d8ccb4","box",Vector3(0,i*.9,0))
	s.wall(Vector2(152.4,-23.6),.3)
	s.seal(p_,60.)
	when("+dina_nascosta",func():
		var q_: Node3D = s.root(Vector2(151.6,-24.2),.4)
		for q in [-1,1]:
			s.put(q_,Vector3(q*.13,.07,0),Vector3(.14,.14,.32),"5a3a34")
		s.seal(q_,40.))
	# The boundary stone and the furrow it left coming here.
	when("-un_campo -cippo_panca",func():
		var r: Node3D = s.root(Vector2(132.2,-24.4),.3)
		stone_(r,Vector3(0,.7,0),Vector3(0,0,.13))
		for i in 7:
			s.put(r,Vector3(-.6-i*.55,.05,.12*sin(i)),Vector3(.62,.12,.5),"4a382c","stone")
		s.seal(r,70.))
	when("+cippo_panca",func():
		var r: Node3D = s.root(Vector2(132.2,-24.4),.3)
		stone_(r,Vector3(0,.26,0),Vector3(0,0,PI*.5))
		s.seal(r,70.))
	when("+un_campo",func():
		var r: Node3D = s.root(Vector2(132.2,-24.4),.3)
		s.put(r,Vector3(0,.3,0),Vector3(.1,.06,1.),"b08a5a")
		s.put(r,Vector3(0,.32,.55),Vector3(.26,.1,.34),"b08a5a","sphere")
		s.put(r,Vector3(0,.12,0),Vector3(.7,.24,.7),"5a4634",.8)
		s.seal(r,60.))
	s.wall(Vector2(132.2,-24.4),.6)

func stone_(r: Node3D,p: Vector3,turn: Vector3):
	s.put(r,p,Vector3(.6,1.5,.5),"8a8890","stone",turn)
	s.put(r,p+Vector3(0,0,.24),Vector3(.3,.3,.04),"5a5868","box",turn)

func bakery():
	# Flour that keeps no footprints.
	when("held",func():
		var g: Node3D = s.root(Vector2(72.,-20.))
		for i in 5:
			s.put(g,Vector3(sin(i*2.4)*2.6,.03,cos(i*2.4)*2.2),Vector3(3.2,.03,2.6),"eae2d2",1)
		s.seal(g,110.))
	for word in ["held","again"]:
		when(word,func():
			# Shelves of bread that floats a finger above the wood.
			for spec in [[Vector2(66.4,-13.4),.4],[Vector2(79.6,-13.6),-.5]]:
				var r: Node3D = s.root(spec[0],spec[1])
				for y in 3:
					s.put(r,Vector3(0,.4+y*.6,0),Vector3(2.4,.07,.6),"8a6a4a")
					for i in 5:
						loaf(r,Vector3(-.95+i*.47,.68+y*.6+.05*sin(i*2.+y),0),.95,"e8b050")
				for q in [-1,1]:
					s.put(r,Vector3(q*1.18,1.,0),Vector3(.09,2.1,.6),"5a4438")
				s.wall(spec[0],1.1)
				s.seal(r,80.))
	when("calm",func():
		var r: Node3D = s.root(Vector2(66.4,-13.4),.4)
		loaf(r,Vector3(.4,.14,.2),1.,"b88a58")
		s.seal(r,40.))
	when("built",func():
		for spec in [[Vector2(70.,-17.4),.2],[Vector2(75.6,-20.4),1.2]]:
			var t: Node3D = s.root(spec[0],spec[1])
			s.put(t,Vector3(0,.78,0),Vector3(3.2,.1,1.),"94724e")
			for q in [-1,1]:
				s.put(t,Vector3(q*1.3,.4,0),Vector3(.12,.8,.8),"5a4438")
				s.put(t,Vector3(0,.42,q*.95),Vector3(3.,.08,.32),"7a5a44")
				s.put(t,Vector3(0,.2,q*.95),Vector3(2.4,.4,.1),"5a4438")
			for i in 4:
				s.put(t,Vector3(-1.1+i*.7,.86,.2*(1 if i%2 else -1)),Vector3(.28,.06,.28),"f0e8dc",1)
			loaf(t,Vector3(.2,.94,0),1.2,"a8703a")
			s.wall(spec[0],1.4)
			s.seal(t,90.)
		var w: Node3D = s.root(Vector2(78.4,-12.4),-.5)
		s.put(w,Vector3(0,1.4,0),Vector3(2.8,.8,.08),"8a6a4a")
		for q in [-1,1]:
			s.put(w,Vector3(q*1.2,.85,0),Vector3(.12,1.9,.12),"5a4438")
		words(w,Vector3(0,1.4,0),"MENSA\nCHI HA FAME ENTRI",44)
		s.wall(Vector2(78.4,-12.4),1.)
		s.seal(w,80.))

func signs():
	# The old wheel of iron that rings like a bell.
	var r: Node3D = s.root(Vector2(85.2,-14.2),.6)
	for i in 10:
		var a := i*TAU/10.
		s.put(r,Vector3(sin(a)*.62,.75+cos(a)*.62,0),Vector3(.42,.09,.12),"4a4448","box",Vector3(0,0,-a))
	for i in 3:
		s.put(r,Vector3(0,.75,0),Vector3(.06,1.2,.06),"4a4448","box",Vector3(0,0,i*PI/3.))
	s.put(r,Vector3(0,.3,-.3),Vector3(1.9,.6,.4),"7a7480","stone")
	s.wall(Vector2(85.2,-14.4),.7)
	s.seal(r,80.)
	# Where the stone stood when a father put it there.
	var h: Node3D = s.root(Vector2(107.6,-26.8))
	s.put(h,Vector3(0,.05,0),Vector3(.8,.05,.7),"1c1614",1)
	for i in 6:
		s.put(h,Vector3(sin(i*1.05)*.6,.1,cos(i*1.05)*.6),Vector3(.4,.24,.34),"4a382c","stone",Vector3(0,i,0))
	s.seal(h,60.)
	# A hollow in tall wheat, the size of a boy.
	var g: Node3D = s.root(Vector2(114.6,-31.4))
	for i in 26:
		var a := i*TAU/26.
		var far := 1.5+.5*(i%3)
		s.put(g,Vector3(sin(a)*far,.75,cos(a)*far),Vector3(.05,1.6,.05),"c8a448","box",Vector3(.12*cos(a),0,-.12*sin(a)))
		s.put(g,Vector3(sin(a)*(far+.12),1.6,cos(a)*(far+.12)),Vector3(.1,.32,.1),"e0bc58","sphere")
	s.seal(g,90.)
	when("+dina_nascosta night",func():
		var n: Node3D = s.root(Vector2(114.6,-31.4))
		s.light(n,Vector3(0,1.,0),Color("c8b0ff"),1.1,6.)
		for q in [-.3,.3]:
			s.put(n,Vector3(q,.08,0),Vector3(.3,.05,.3),"f0e8dc",1)
		s.seal(n,60.))
	# One straight furrow and the plough at its end.
	var p: Node3D = s.root(Vector2(156.6,15.6),1.2)
	for i in 12:
		s.put(p,Vector3(0,.05,-1.-i*.7),Vector3(.5,.14,.8),"4a382c","stone")
	s.put(p,Vector3(0,.7,.3),Vector3(.12,.12,2.2),"6a5040","box",Vector3(.35,0,0))
	s.put(p,Vector3(0,.25,-.5),Vector3(.1,.4,.6),"8a8f98","box",Vector3(.5,0,0))
	s.seal(p,80.)
