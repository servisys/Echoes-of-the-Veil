extends "res://contrada_scena.gd"

# What life adds to Il Largo: the kitchen, the stall and the brass ear of
# Chiglia; the auction with its rows of people made of salt; the wave.
const Land = preload("res://largo_terra.gd")
const Mare = preload("res://mare_scena.gd")

func herb(p: Vector2) -> Node3D:
	return bloom(p,"7a4a34","e8b088")

func parts(life) -> Array:
	return [village,func():
		for p in life.FORT.stores:
			s.wall(p,1.3)
			store(capstan(p,false),capstan(p,true)),auction,afterwards,signs]

# Somebody made of salt: a cloak, a head, a gesture.
func figure(r: Node3D,p: Vector3,turn:=0.,pose:=0,tint:="d8d6ce"):
	var b := Basis(Vector3.UP,turn)
	s.put(r,p+Vector3(0,.62,0),Vector3(.62,1.24,.5),tint,.62,Vector3(0,turn,0))
	s.put(r,p+Vector3(0,1.32,0),Vector3(.6,.5,.36),tint,"sphere",Vector3(0,turn,0))
	s.put(r,p+Vector3(0,1.72,0),Vector3(.27,.34,.29),tint,"sphere")
	for q in [-1,1]:
		var up: bool = pose==1 and q==1
		var low := b*Vector3(q*.3,1.42,0)
		s.put(r,p+low+b*(Vector3(.1,.3,.1) if up else Vector3(q*.05,-.28,.08)),Vector3(.13,.64,.13),tint,"box",Vector3(0 if up else -.2,turn,(-.35 if up else q*.12)))

func capstan(p: Vector2,cut: bool) -> Node3D:
	var r: Node3D = s.root(p,p.x)
	s.put(r,Vector3(0,.12,0),Vector3(2.2,.24,2.2),"493137",1)
	s.put(r,Vector3(0,.85,0),Vector3(.8,1.3,.8),"664638",.8)
	s.put(r,Vector3(0,1.55,0),Vector3(1.1,.24,1.1),"5a4038",1)
	for i in 4:
		s.put(r,Vector3(0,1.55,0),Vector3(3.,.1,.1),"8a6a4a","box",Vector3(0,i*PI/4.,0))
	for y in [.5,.68,.86] if not cut else [.5]:
		s.put(r,Vector3(0,y,0),Vector3(.92,.14,.92),"b09a78",1)
	# The arm of the crane, and what hangs from it.
	s.put(r,Vector3(0,2.4,-1.5),Vector3(.2,4.8,.2),"493137")
	s.put(r,Vector3(0,4.5,-.7),Vector3(.18,.18,2.6),"493137","box",Vector3(-.2,0,0))
	if cut:
		s.put(r,Vector3(.5,.06,.9),Vector3(.08,.08,1.6),"b09a78","box",Vector3(0,.7,0))
		s.put(r,Vector3(0,4.2,.5),Vector3(.06,1.,.06),"b09a78")
	else:
		s.put(r,Vector3(0,3.75,.5),Vector3(.06,1.7,.06),"b09a78")
		figure(r,Vector3(0,1.15,.5),1.2)
	s.seal(r,120.)
	return r

func village():
	var t := Land.TOWN
	# The kitchen: a cauldron under a scrap of deck.
	var k: Node3D = s.root(t+Vector2(5.8,1.4),.3)
	s.put(k,Vector3(0,.55,0),Vector3(1.1,.8,1.1),"35313a","sphere")
	for i in 3:
		var a := i*TAU/3.
		s.put(k,Vector3(sin(a)*.6,.5,cos(a)*.6),Vector3(.08,1.1,.08),"27232b","box",Vector3(.2*cos(a),0,-.2*sin(a)))
	s.light(k,Vector3(0,.5,.6),Color("ff9a48"),1.7,7.)
	s.wall(t+Vector2(5.8,1.4),.8)
	s.seal(k,80.)
	plume(k,Vector3(0,1.4,0),"e8e4da40",.8)
	# A hatch for a table, with barrels to sit on.
	var b: Node3D = s.root(t+Vector2(6.8,-4.6),.2)
	s.put(b,Vector3(0,.78,0),Vector3(2.6,.1,1.5),"8a6a4a")
	for i in 5:
		s.put(b,Vector3(-1.05+i*.52,.84,0),Vector3(.05,.04,1.5),"5a4038")
	for q in [-1,1]:
		s.put(b,Vector3(q*1.,.38,0),Vector3(.5,.76,.6),"664638",1)
	s.wall(t+Vector2(6.8,-4.6),1.3)
	s.seal(b,70.)
	# Miro's stall: what fell into the sea.
	var m: Node3D = s.root(t+Vector2(-10.6,5.2),2.)
	s.put(m,Vector3(0,.8,0),Vector3(2.4,.1,1.),"8a6a4a")
	for q in [-1,1]:
		s.put(m,Vector3(q*1.05,1.2,-.4),Vector3(.1,2.4,.1),"5a4038")
		s.put(m,Vector3(q*.9,.4,0),Vector3(.1,.8,.8),"5a4038")
	s.put(m,Vector3(0,2.35,-.1),Vector3(2.7,.07,1.6),"4f7f92","box",Vector3(.2,0,0))
	for i in 7:
		s.put(m,Vector3(-1.+i*.33,.95,.08*sin(i*3.)),Vector3(.2,.2+.1*(i%3),.2),["b28a54","6f9aa0","d6cdb8","a4564e","8a7a9a","c8a040","5f8a7a"][i],["sphere",1,"box"][i%3])
	s.wall(t+Vector2(-10.6,5.2),1.1)
	s.seal(m,70.)
	# A figurehead on two trestles, not finished yet.
	var g: Node3D = s.root(t+Vector2(-6.4,8.),-.5)
	for q in [-1,1]:
		s.put(g,Vector3(q*.9,.4,0),Vector3(.12,.8,.8),"5a4038")
	s.put(g,Vector3(-.1,.98,0),Vector3(2.,.44,.5),"b98f62","sphere")
	s.put(g,Vector3(1.05,1.08,0),Vector3(.42,.4,.38),"b98f62","sphere")
	s.put(g,Vector3(-1.1,.95,0),Vector3(.9,.24,.6),"b98f62",.3,Vector3(0,0,PI*.5))
	s.wall(t+Vector2(-6.4,8.),1.1)
	s.seal(g,60.)
	# The brass ear of Pompeo, aimed at the ground.
	var o: Node3D = s.root(t+Vector2(4.2,-20.4),.5)
	for i in 7:
		s.put(o,Vector3(0,.35+i*.23,-1.+i*.2),Vector3(1.3-.17*i,.3,1.3-.17*i),"b28a54",.82,Vector3(PI+.72,0,0))
	for q in [-1,1]:
		s.put(o,Vector3(q*.5,.7,.1),Vector3(.09,1.5,.09),"5a4038","box",Vector3(0,0,q*.3))
	s.wall(t+Vector2(4.2,-20.4),1.1)
	s.seal(o,80.)
	# Santina's bench, and the pump that never stops.
	var u: Node3D = s.root(t+Vector2(-11.4,-4.6),1.4)
	s.put(u,Vector3(0,.42,0),Vector3(2.,.12,.6),"8a6a4a")
	for q in [-1,1]:
		s.put(u,Vector3(q*.75,.2,0),Vector3(.12,.4,.5),"5a4038")
	s.put(u,Vector3(1.6,.5,0),Vector3(.6,1.,.6),"a8653a",1)
	s.put(u,Vector3(1.6,1.15,0),Vector3(1.3,.08,.08),"4c4a50")
	s.wall(t+Vector2(-11.4,-4.6),.9)
	s.wall(t+Vector2(-11.2,-6.2),.6)
	s.seal(u,60.)
	for p in [Vector2(-114.6,84.),Vector2(-66.,65.6),Vector2(-99.8,39.6)]:
		lantern(p,"ffc27a")

func auction():
	var q := Land.MARKET
	# A deck for a stage, and the stand of the hammer.
	s.joined(q+Vector2(0,-6.),0.,func(j):
		for i in 15:
			j.box("wood" if i%4 else "dark",Vector3(-4.2+i*.6,.3,0),Vector3(.57,.1,5.))
		for x in [-4.2,0.,4.2]:
			j.box("dark",Vector3(x,.12,0),Vector3(.3,.26,4.8))
		for x in [-4.4,4.4]:
			j.bar("dark",Vector3(x,0,-2.4),Vector3(x,5.4,-2.4),.13)
		j.bar("dark",Vector3(-4.6,5.2,-2.4),Vector3(4.6,5.2,-2.4),.1)
		for i in 12:
			j.box("sack",Vector3(-4.1+i*.75,3.7-.12*absf(sin(i*1.9)),-2.4),Vector3(.72,2.9,.05),Vector3(.06*sin(i*2.),.12*sin(i),0)),170.)
	for x in [-4.4,4.4]:
		s.wall(q+Vector2(x,-8.4),.35)
	# The first pedestal has always been empty.
	var r: Node3D = s.root(q+Vector2(-13.,-8.),.5)
	s.put(r,Vector3(0,.3,0),Vector3(1.,.6,1.),"8a857a")
	words(r,Vector3(0,.3,.52),"1",60)
	s.wall(q+Vector2(-13.,-8.),.8)
	s.seal(r,70.)
	for word in ["held","again"]:
		when(word,func():
			var f: Node3D = s.root(q)
			for i in 9:
				var x := -9.+i*2.2
				s.put(f,Vector3(x,.18,-11.4),Vector3(.9,.36,.9),"8a857a")
				figure(f,Vector3(x,.36,-11.4),.2*sin(i*2.),int(i%4==1))
				s.put(f,Vector3(x+.32,1.,-11.1),Vector3(.2,.26,.03),"c8a040")
			for x in [-1,1]:
				s.put(f,Vector3(x*9.5,2.2,3.),Vector3(.12,4.4,.12),"342730")
				s.put(f,Vector3(x*9.5+.7,3.5,3.),Vector3(1.3,1.5,.05),"8c3a34")
				s.put(f,Vector3(x*9.5+.7,3.5,3.05),Vector3(.24,.9,.05),"d6cdb8","box",Vector3(0,0,.6))
			s.seal(f,140.)
			s.tent(q+Vector2(11.,6.),1.2)
			s.campfire(q+Vector2(3.,4.),.5))
	when("weak",func():
		var f: Node3D = s.root(q)
		for i in 4:
			s.put(f,Vector3(-5.+i*3.,.18,-11.4),Vector3(.9,.36,.9),"8a857a")
			figure(f,Vector3(-5.+i*3.,.36,-11.4),.2*sin(i*2.),int(i==1))
		s.seal(f,140.))

func afterwards():
	var q := Land.MARKET
	# Back on their feet, in the shade, looking at the open sea.
	when("built",func():
		var f: Node3D = s.root(q)
		for i in 8:
			figure(f,Vector3(-8.+i*2.1,0,-10.6-1.2*sin(i*.45)),PI+.15*sin(i*3.),int(i==5))
		for x in [-9.4,-3.,3.4,9.6]:
			s.put(f,Vector3(x,1.6,-9.2),Vector3(.14,3.2,.14),"795641")
			s.put(f,Vector3(x,1.6,-13.2),Vector3(.14,3.2,.14),"795641")
		for i in 6:
			s.put(f,Vector3(-7.8+i*3.15,3.2-.1*(i%2),-11.2),Vector3(3.1,.06,4.6),"c8bca4" if i%2 else "a8b4b0","box",Vector3(.04*sin(i*2.),0,.03))
		s.seal(f,150.)
		s.light(f,Vector3(0,2.4,-8.),Color("ffcf90"),1.8,10.)
		for z in [-1,1]:
			var b: Node3D = s.root(q+Vector2(z*5.,1.),z*.4)
			s.put(b,Vector3(0,.45,0),Vector3(2.4,.12,.6),"9e8170")
			for k in [-1,1]:
				s.put(b,Vector3(k*.9,.2,0),Vector3(.14,.4,.5),"795641")
			s.seal(b,70.))

# A crest that is almost not there: foam, and the air bent above it.
func wave() -> Node3D:
	var r := Node3D.new()
	s.stage.add_child(r)
	var clear: StandardMaterial3D = s.plain_paint("a8dce4","6fb8c8",.5,.34)
	var foam: StandardMaterial3D = s.plain_paint("e8f6f4","bfe6ea",.8,.7)
	for i in 21:
		var z := -40.+i*4.
		var tall := 1.35+.3*sin(i*1.7)
		var body: MeshInstance3D = s.solid(r,s.cone(.25,1.5,1.,8),Vector3(.2*sin(i*2.3),tall*.4,z),clear,120.)
		body.scale = Vector3(.8,tall,2.2)
		var top: MeshInstance3D = s.solid(r,s.cone(.16,.3,1.,7),Vector3(-.3+.2*sin(i*2.3),tall*.86,z),foam,120.)
		top.rotation.x = PI*.5
		top.scale = Vector3(1.,4.1,.8)
	return r

func signs():
	when("@onda",func():
		props["onda"] = wave())
	when("@carro",func():
		props["carro"] = cart("d8d6ce"))
	# The first lot, laughing among the corals: he stays until his brother comes.
	when("-evandro_via",func():
		var r: Node3D = s.root(Vector2(-129.4,-65.4),.8)
		s.put(r,Vector3(0,.25,0),Vector3(1.2,.5,.9),"6b6878","stone")
		figure(r,Vector3(0,.1,.1),0.,1)
		s.wall(Vector2(-129.4,-65.4),.7)
		s.seal(r,70.))
	# Three shells as big as doors, at the bottom of the trench.
	for spec in [[Vector2(43.,-117.8),1.],[Vector2(52.,-133.4),.75],[Vector2(61.6,-118.8),1.35]]:
		var r: Node3D = s.root(spec[0],spec[0].x)
		for i in 9:
			var a := -1.+i*.25
			s.put(r,Vector3(sin(a)*.95,cos(a)*.95+.2,0)*spec[1],Vector3(.34,1.7,.5)*spec[1],"d8b8a8" if i%2 else "c89a8c","box",Vector3(.18,0,-a))
		s.wall(spec[0],.9*spec[1])
		s.light(r,Vector3(0,1.2,.6),Color("bfe6ea"),1.2,6.)
		s.seal(r,90.)
	# Once the sea has learnt to breathe again: a light that comes and goes.
	when("+respiro_lento",func():
		var r: Node3D = s.root(Vector2(74.,-126.))
		s.put(r,Vector3(0,.03,0),Vector3(7.,.05,5.),"8fd0dc",1)
		s.light(r,Vector3(0,1.4,0),Color("9fe8f4"),2.6,16.)
		s.seal(r,120.))
	# The door that somebody painted, all of it.
	when("+mare_bello",func():
		var r: Node3D = s.root(Vector2(-79.2,73.4)+Vector2(.7,.4),60.*PI/180.+PI)
		s.put(r,Vector3(0,1.05,.1),Vector3(1.3,2.,.08),"3f7fb8")
		s.seal(r,60.))
	when("+mare_vero",func():
		var r: Node3D = s.root(Land.TOWN+Vector2(2.4,-10.6),.4)
		for i in 5:
			s.put(r,Vector3(-1.2+i*.6,.35+.2*sin(i*1.4),0),Vector3(.62,.7+.4*sin(i*1.4),.2),"3f6f98","stone")
		s.seal(r,50.))
