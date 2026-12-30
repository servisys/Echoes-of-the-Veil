extends "res://contrada_scena.gd"

# What life adds to the Bassa dei Lumi: lines of string and labels in
# Fondolume, where things are tied so as not to be forgotten; the still-house
# with its vats; the lamp that walks; what is left of it all afterwards.
const Land = preload("res://palude_terra.gd")
var glass: StandardMaterial3D

func herb(p: Vector2) -> Node3D:
	return bloom(p,"3a6a5a","9fffe0")

func parts(life) -> Array:
	return [village,func():
		for p in life.FORT.stores:
			s.wall(p,1.3)
			store(vat(p,false),vat(p,true)),still,signs]

func jar(r: Node3D,p: Vector3,size:=.5,tint:="7fe0d0"):
	if not glass:
		glass = s.plain_paint("7fc8c0","2f8f8a",.8)
		glass.roughness = .15
	var ball := SphereMesh.new()
	ball.radius = size*.5
	ball.height = size
	ball.radial_segments = 14
	ball.rings = 8
	s.solid(r,ball,p+Vector3.UP*size*.45,glass,80.)
	s.put(r,p+Vector3.UP*size*1.02,Vector3(size*.26,size*.34,size*.26),"795641",1)

func vat(p: Vector2,open: bool) -> Node3D:
	var r: Node3D = s.root(p,p.x)
	for i in 12:
		var a := i*TAU/12.
		var out := Vector3(sin(a),0,cos(a))
		if open and i in [0,1]:
			s.put(r,out*2.1+Vector3.UP*.12,Vector3(.52,.1,1.7),"664638","box",Vector3(.04,a,0))
			continue
		s.put(r,out*1.12+Vector3.UP*.9,Vector3(.6,1.8,.14),"795641" if i%2 else "664638","box",Vector3(0,a,0))
	for y in [.4,1.4]:
		for i in 12:
			if open and i in [0,1]:
				continue
			var a := i*TAU/12.
			s.put(r,Vector3(sin(a)*1.2,y,cos(a)*1.2),Vector3(.64,.1,.06),"3a3438","box",Vector3(0,a,0))
	if not open:
		s.put(r,Vector3(0,1.6,0),Vector3(2.1,.08,2.1),"8fd8cc",1)
		s.light(r,Vector3(0,2.2,0),Color("7ff0d0"),1.2,5.)
	s.seal(r,110.)
	return r

func village():
	var t := Land.TOWN
	for p in [Vector2(-101.,69.),Vector2(-71.4,75.6),Vector2(-93.,84.)]:
		lantern(p,"ffc27a")
	# Fausto's stall: string of every colour, to tie to a finger.
	var stall: Node3D = s.root(t+Vector2(-13.4,3.2),1.7)
	s.put(stall,Vector3(0,.85,0),Vector3(2.4,.1,1.),"8a6a4a")
	for q in [-1,1]:
		s.put(stall,Vector3(q*1.05,1.2,-.4),Vector3(.1,2.4,.1),"5a4038")
		s.put(stall,Vector3(q*.9,.42,0),Vector3(.1,.84,.8),"5a4038")
	s.put(stall,Vector3(0,2.35,-.1),Vector3(2.7,.08,1.6),"3f6f68","box",Vector3(.2,0,0))
	for i in 6:
		s.put(stall,Vector3(-.95+i*.38,1.,.05*sin(i*3.)),Vector3(.28,.26,.28),["b05a4a","c8b48a","6a7a9a","8a5a7a","5a8a5a","d0a040"][i],1)
	s.wall(t+Vector2(-13.4,3.2),1.1)
	s.seal(stall,70.)
	# Labels hung everywhere, so that things keep their names.
	for spec in [[Vector2(-3.4,-6.6),"FUNGO"],[Vector2(7.4,10.4),"TAVOLO"],[Vector2(9.,-13.6),"RETI"],[Vector2(-7.2,12.4),"NOI"]]:
		var b: Node3D = s.root(t+spec[0],.5*spec[0].x)
		s.put(b,Vector3(0,.7,0),Vector3(.08,1.4,.08),"493137")
		s.put(b,Vector3(0,1.35,0),Vector3(1.05,.4,.06),"c8b48a")
		words(b,Vector3(0,1.28,0),spec[1],44)
		s.seal(b,40.)
	# Leeches in jars, by the bench of Amedeo.
	var w: Node3D = s.root(t+Vector2(12.4,6.),-1.5)
	s.put(w,Vector3(0,.8,0),Vector3(1.9,.1,.7),"8a6a4a")
	for q in [-1,1]:
		s.put(w,Vector3(q*.8,.4,0),Vector3(.1,.8,.6),"5a4038")
	for i in 4:
		jar(w,Vector3(-.7+i*.46,.86,0),.32)
	s.wall(t+Vector2(12.4,6.),.9)
	s.seal(w,60.)

func still():
	var q := Land.STILL
	# The great still: a copper belly, a neck, a coil. Cold once it is free.
	var r: Node3D = s.root(q+Vector2(4.,-13.),.2)
	s.put(r,Vector3(0,.5,0),Vector3(4.2,1.,3.2),"5a5868")
	s.put(r,Vector3(0,2.3,0),Vector3(3.2,3.,3.),"a8653a","sphere")
	s.put(r,Vector3(0,4.2,0),Vector3(.9,1.6,.9),"a8653a",.6)
	s.put(r,Vector3(1.5,4.7,0),Vector3(3.2,.34,.34),"a8653a","box",Vector3(0,0,-.2))
	for i in 6:
		s.put(r,Vector3(3.2,3.7-i*.5,0),Vector3(1.1,.18,1.1),"b87a48",.9)
	s.wall(q+Vector2(4.,-13.),2.4)
	s.wall(q+Vector2(7.2,-13.6),1.)
	s.seal(r,150.)
	for word in ["held","again"]:
		when(word,func():
			var f: Node3D = s.root(q+Vector2(4.,-13.),.2)
			s.light(f,Vector3(0,1.4,2.2),Color("ff9a48"),2.2,8.)
			plume(f,Vector3(0,5.2,0),"8fd8cc58",1.4)
			s.seal(f,120.)
			var b: Node3D = s.root(q+Vector2(-9.,8.),.9)
			s.put(b,Vector3(0,2.2,0),Vector3(.12,4.4,.12),"342730")
			s.put(b,Vector3(.7,3.5,0),Vector3(1.3,1.5,.05),"2f5a52")
			s.put(b,Vector3(.7,3.3,.05),Vector3(.46,.6,.05),"d8f0e8","sphere")
			s.put(b,Vector3(.7,3.75,.05),Vector3(.16,.4,.05),"d8f0e8")
			s.seal(b,120.)
			s.tent(q+Vector2(-11.,-3.),1.2)
			s.campfire(q+Vector2(1.,-2.),.5)
			var g: Node3D = s.root(q+Vector2(9.,5.),.5)
			for i in 7:
				jar(g,Vector3(-.9+(i%4)*.6,.0+.42*(i/4),.2*(i%2)),.5)
			s.seal(g,80.))
	when("built",func():
		# A well of plain water, a roof, a bench.
		var h: Node3D = s.root(q)
		for i in 10:
			var a := i*TAU/10.
			s.put(h,Vector3(sin(a)*1.3,.4,cos(a)*1.3),Vector3(.86,.8,.34),"5f7470" if i%2 else "4f625f","box",Vector3(0,a,0))
		s.put(h,Vector3(0,.6,0),Vector3(2.2,.08,2.2),"6fb8c8",1)
		for z in [-1,1]:
			s.put(h,Vector3(z*1.5,1.5,0),Vector3(.16,3.,.16),"795641")
		s.put(h,Vector3(0,3.05,0),Vector3(3.6,.12,2.4),"5a4a48")
		s.seal(h,110.)
		s.light(h,Vector3(0,2.4,0),Color("ffcf90"),1.8,9.)
		for z in [-1,1]:
			var b: Node3D = s.root(q+Vector2(z*4.2,3.4),z*.6)
			s.put(b,Vector3(0,.45,0),Vector3(2.4,.12,.6),"9e8170")
			for k in [-1,1]:
				s.put(b,Vector3(k*.9,.2,0),Vector3(.14,.4,.5),"795641")
			s.seal(b,70.))

func signs():
	when("@lume",func():
		var r: Node3D = s.root(Vector2(-54.,58.))
		var ball := SphereMesh.new()
		ball.radius = .16
		ball.height = .32
		s.solid(r,ball,Vector3.ZERO,s.plain_paint("fff0c0","ffd070",3.),160.)
		s.light(r,Vector3.ZERO,Color("ffd890"),2.4,9.)
		props["lume"] = r)
	when("@carro",func():
		props["carro"] = cart("8fd8cc"))
	# The bell in the fog, for boats that look for the pier.
	when("+campana_nebbia",func():
		var r: Node3D = s.root(Vector2(-139.,107.4),1.2)
		for q in [-1,1]:
			s.put(r,Vector3(q*.9,1.5,0),Vector3(.16,3.4,.16),"493137")
		s.put(r,Vector3(0,3.1,0),Vector3(2.2,.18,.2),"493137")
		s.put(r,Vector3(0,2.6,0),Vector3(.7,.8,.7),"a8804a",.6)
		s.light(r,Vector3(0,2.2,0),Color("ffc880"),2.,10.)
		s.seal(r,150.))
	# The twenty-fourth chair, no longer empty.
	when("+ventiquattro",func():
		var r: Node3D = s.root(Land.TOWN+Vector2(1.6,10.),2.8)
		s.put(r,Vector3(0,.45,0),Vector3(.6,.08,.6),"9e8170")
		s.put(r,Vector3(0,.95,-.28),Vector3(.6,.9,.08),"9e8170")
		for k in 4:
			s.put(r,Vector3(-.25+.5*(k%2),.22,-.25+.5*(k/2)),Vector3(.07,.44,.07),"795641")
		s.put(r,Vector3(0,.55,0),Vector3(.5,.12,.5),"a85a4a")
		s.seal(r,50.))
	# A dead tree that the lightning has woken.
	when("+fulmine_albero",func():
		var r: Node3D = s.root(Vector2(-29.,80.),.4)
		s.put(r,Vector3(0,1.9,0),Vector3(.62,4.8,.62),"4a3a34",.55)
		for i in 9:
			var a := i*2.4
			var up := 2.6+i*.3
			var out := Vector3(sin(a),0,cos(a))
			var long := 2.3-i*.14
			s.put(r,out*long*.5+Vector3.UP*(up+long*.22),Vector3(.13,.13,long),"4a3a34","box",Vector3(-.42,a,0))
			for k in 3:
				s.put(r,out*long*(.62+.2*k)+Vector3(.24*sin(k*2.+i),up+long*(.28+.09*k)+.1*(k%2),.24*cos(k*3.+i)),Vector3.ONE*(.46-.07*k),["e89ad0","b8a0f0","f4c8e8"][(i+k)%3],"sphere")
		s.light(r,Vector3(0,4.4,0),Color("e0a0ff"),2.2,11.)
		s.wall(Vector2(-29.,80.),.6)
		s.seal(r,140.))
