extends "res://contrada_scena.gd"

# What life adds to Le Affiorate: the kitchen, the stall and the instruments
# of Riparo; the false lighthouse with its three fires; the true one when it
# burns again; the kingdom of one rock.
const Land = preload("res://arcipelago_terra.gd")

func herb(p: Vector2) -> Node3D:
	return bloom(p,"5f8a5a","e8e07a")

func parts(life) -> Array:
	return [village,func():
		for p in life.FORT.stores:
			s.wall(p,1.2)
			store(basket(p,false),basket(p,true)),false_light,afterwards,signs]

# A basket of fire on a trestle, turned to the open sea.
func basket(p: Vector2,out: bool) -> Node3D:
	var r: Node3D = s.root(p,p.x)
	for i in 3:
		var a := i*TAU/3.
		s.put(r,Vector3(sin(a)*.55,1.2,cos(a)*.55),Vector3(.12,2.5,.12),"4a3830","box",Vector3(.24*cos(a),0,-.24*sin(a)))
	if out:
		s.put(r,Vector3(1.3,.35,.4),Vector3(1.1,.7,1.1),"35313a",1,Vector3(0,0,1.3))
		for i in 5:
			s.put(r,Vector3(1.8+.4*sin(i*2.),.08,.4+.6*cos(i*3.)),Vector3(.4,.12,.16),"241c1c","box",Vector3(0,i,0))
	else:
		s.put(r,Vector3(0,2.6,0),Vector3(1.2,.7,1.2),"35313a",1)
		s.put(r,Vector3(0,3.2,0),Vector3(.9,1.1,.9),"ffb04a",.2)
		s.put(r,Vector3(.1,3.5,.1),Vector3(.5,1.3,.5),"ffe0a0",.1)
		s.light(r,Vector3(0,3.4,0),Color("ff9a48"),2.6,14.)
		plume(r,Vector3(0,4.2,0),"3a343440",1.2)
	s.seal(r,150.)
	return r

func village():
	var t := Land.TOWN
	# The kitchen: a pot of soup under a sail.
	var k: Node3D = s.root(t+Vector2(-5.8,-1.4),.3+PI)
	s.put(k,Vector3(0,.55,0),Vector3(1.1,.8,1.1),"35313a","sphere")
	for i in 3:
		var a := i*TAU/3.
		s.put(k,Vector3(sin(a)*.6,.5,cos(a)*.6),Vector3(.08,1.1,.08),"27232b","box",Vector3(.2*cos(a),0,-.2*sin(a)))
	s.light(k,Vector3(0,.5,.6),Color("ff9a48"),1.7,7.)
	s.wall(t+Vector2(-5.8,-1.4),.8)
	s.seal(k,80.)
	plume(k,Vector3(0,1.4,0),"e8e4da40",.8)
	# A long table of white stone.
	var b: Node3D = s.root(t+Vector2(-6.8,4.6),.2+PI)
	s.put(b,Vector3(0,.76,0),Vector3(2.6,.16,1.4),"c8c0ac")
	for q in [-1,1]:
		s.put(b,Vector3(q*.9,.36,0),Vector3(.4,.72,1.),"a8a08e")
	for i in 4:
		s.put(b,Vector3(-.9+i*.6,.88,.3*sin(i*3.)),Vector3(.3,.08,.3),["b5653f","d8d0bc","3f7f86","d8d0bc"][i],1)
	s.wall(t+Vector2(-6.8,4.6),1.3)
	s.seal(b,70.)
	# Quinto's stall: everything has floated.
	var m: Node3D = s.root(t+Vector2(10.6,-5.2),2.+PI)
	s.put(m,Vector3(0,.8,0),Vector3(2.4,.1,1.),"8a6a4a")
	for q in [-1,1]:
		s.put(m,Vector3(q*1.05,1.2,-.4),Vector3(.1,2.4,.1),"5a4038")
		s.put(m,Vector3(q*.9,.4,0),Vector3(.1,.8,.8),"5a4038")
	s.put(m,Vector3(0,2.35,-.1),Vector3(2.7,.07,1.6),"b5653f","box",Vector3(.2,0,0))
	for i in 7:
		s.put(m,Vector3(-1.+i*.33,.95,.08*sin(i*3.)),Vector3(.2,.2+.1*(i%3),.2),["e0d8c0","6f9aa0","b28a54","5f8a7a","c8a040","a4564e","8a7a9a"][i],["sphere",1,"box"][i%3])
	s.wall(t+Vector2(10.6,-5.2),1.1)
	s.seal(m,70.)
	# A wedding dress on a stand: the fifth attempt.
	var g: Node3D = s.root(t+Vector2(6.4,-8.),-.5+PI)
	s.put(g,Vector3(0,.55,0),Vector3(1.3,1.1,1.3),"ece6d6",.35)
	s.put(g,Vector3(0,1.3,0),Vector3(.5,.6,.34),"ece6d6")
	s.put(g,Vector3(0,1.85,0),Vector3(.5,.2,.5),"b8ccb4",1)
	s.put(g,Vector3(0,.08,-.8),Vector3(1.,.05,1.4),"ece6d6")
	s.wall(t+Vector2(6.4,-8.),.9)
	s.seal(g,60.)
	# Sirio's instrument: a quadrant as tall as he is, aimed at one star.
	var o: Node3D = s.root(t+Vector2(-4.2,20.4),.5)
	s.put(o,Vector3(0,.7,0),Vector3(.3,1.4,.3),"5a4038",1)
	for i in 9:
		var a := i*PI*.5/8.
		s.put(o,Vector3(0,1.5+sin(a)*1.1,-cos(a)*1.1+.3),Vector3(.1,.24,.24),"b28a54","box",Vector3(-a,0,0))
	s.put(o,Vector3(0,1.95,-.1),Vector3(.07,.07,1.9),"d8b46a","box",Vector3(.7,0,0))
	s.wall(t+Vector2(-4.2,20.4),1.1)
	s.seal(o,80.)
	# Amintore's bench, and the great lens wrapped in a blanket.
	var u: Node3D = s.root(t+Vector2(11.4,4.6),1.4+PI)
	s.put(u,Vector3(0,.42,0),Vector3(2.,.12,.6),"8a6a4a")
	for q in [-1,1]:
		s.put(u,Vector3(q*.75,.2,0),Vector3(.12,.4,.5),"5a4038")
	s.wall(t+Vector2(11.4,4.6),.9)
	s.seal(u,60.)
	for p in [Vector2(-61.4,42.),Vector2(-110.,60.4),Vector2(-76.2,86.4)]:
		lantern(p,"ffc27a")
	# The throne of Re Rodrigo: a chair, a flag, and all of the kingdom.
	var w: Node3D = s.root(Land.ROCK+Vector2(1.6,1.4),-2.5)
	s.put(w,Vector3(0,.45,0),Vector3(.8,.12,.8),"b28a54")
	s.put(w,Vector3(0,1.05,-.36),Vector3(.8,1.2,.1),"b28a54")
	for i in 3:
		s.put(w,Vector3(-.28+i*.28,1.78,-.36),Vector3(.12,.3,.1),"d8b040",.2)
	for x in [-1,1]:
		for z in [-1,1]:
			s.put(w,Vector3(x*.34,.2,z*.34),Vector3(.1,.44,.1),"8a6a4a")
	s.put(w,Vector3(1.2,1.7,-.4),Vector3(.08,3.4,.08),"5a4038")
	s.put(w,Vector3(1.75,2.95,-.4),Vector3(1.1,.75,.04),"8a5fa0")
	s.put(w,Vector3(1.75,2.95,-.36),Vector3(.3,.3,.04),"e8c46a","sphere")
	s.wall(Land.ROCK+Vector2(1.6,1.4),.7)
	s.seal(w,120.)

func false_light():
	var q := Land.FALSE_LIGHT+Vector2(0,-9.)
	s.joined(q,.2,func(j):
		# A lighthouse made of what the sea gave back, crooked on purpose.
		for i in 4:
			var a := i*TAU/4.+.4
			j.bar("dark",Vector3(sin(a)*2.,0,cos(a)*2.),Vector3(sin(a)*1.+.3,8.4,cos(a)*1.),.17,.11)
		for y in 9:
			var w := 2.05-.12*y
			for i in 4:
				if (y*3+i)%5:
					var a := i*TAU/4.+.4+PI*.25
					j.box("wood" if (y+i)%2 else "dark",Vector3(sin(a)*w*.72+.035*y,.5+y*.9,cos(a)*w*.72),Vector3(w*1.5,.5,.09),Vector3(.02*i,a,.08*sin(y*2.+i)))
		j.box("dark",Vector3(.3,8.5,0),Vector3(3.,.16,3.))
		for i in 4:
			var a := i*TAU/4.+PI*.25
			j.bar("dark",Vector3(.3+sin(a)*1.7,8.5,cos(a)*1.7),Vector3(.3+sin(a)*1.7,9.5,cos(a)*1.7),.06),230.)
	s.wall(q,2.2)
	for word in ["held","again"]:
		when(word,func():
			var f: Node3D = s.root(q)
			s.put(f,Vector3(.3,9.6,0),Vector3(1.5,2.,1.5),"ffa040",.2)
			s.put(f,Vector3(.3,10.,0),Vector3(.8,2.2,.8),"ffe8b0",.1)
			s.light(f,Vector3(.3,9.6,0),Color("ff9040"),4.,34.)
			for i in 9:
				s.put(f,Vector3(-9.+i*1.1,.4+.5*(i%2),5.+.8*sin(i*2.)),Vector3(.9,.8,.9),["8a6a4a","6a5040","a08050"][i%3],"box",Vector3(0,i,0))
			s.seal(f,260.)
			s.tent(Land.FALSE_LIGHT+Vector2(11.,6.),1.2)
			s.campfire(Land.FALSE_LIGHT+Vector2(3.,4.),.5))

func afterwards():
	var q := Land.FALSE_LIGHT
	when("built",func():
		var f: Node3D = s.root(q)
		# A long bench for whoever waits, and nets left to dry on the tower.
		for i in 3:
			s.put(f,Vector3(-5.+i*4.,.45,3.),Vector3(3.4,.12,.6),"b98f62")
			for k in [-1,1]:
				s.put(f,Vector3(-5.+i*4.+k*1.3,.2,3.),Vector3(.14,.4,.5),"795641")
		for i in 8:
			s.put(f,Vector3(-3.+i*.9,1.5,-5.6),Vector3(.03,2.4,.03),"c8bca4")
		for i in 5:
			s.put(f,Vector3(.2,.6+i*.48,-5.6),Vector3(6.6,.03,.03),"c8bca4")
		s.seal(f,140.)
		s.light(f,Vector3(0,2.4,2.),Color("ffcf90"),1.8,10.))

func lamp():
	var r: Node3D = s.root(Land.TRUE_LIGHT+Vector2(5.,2.))
	s.put(r,Vector3(0,10.4,0),Vector3(1.5,1.3,1.5),"fff4d0","sphere")
	s.light(r,Vector3(0,10.4,0),Color("fff0c8"),5.,46.)
	s.seal(r,320.)

func signs():
	when("+faro_acceso",lamp)
	when("free -faro_acceso",lamp)
	when("@naufragio",func():
		props["naufragio"] = cart("b98f62"))
	# The lens of the true light, among the faces, until somebody takes it back.
	when("-lente_vera",func():
		var r: Node3D = s.root(Vector2(-18.4,-111.6),.4)
		s.put(r,Vector3(0,.35,0),Vector3(1.3,.7,1.3),"8d8f86","stone")
		s.put(r,Vector3(0,1.15,0),Vector3(.9,1.,.9),"bfe8e0","sphere")
		s.put(r,Vector3(0,1.15,0),Vector3(1.05,.1,1.05),"b28a54",1)
		s.wall(Vector2(-18.4,-111.6),.8)
		s.light(r,Vector3(0,1.6,0),Color("bfe8e0"),1.2,6.)
		s.seal(r,80.))
	# Three plates of the shell that answer when somebody knocks.
	for spec in [[Vector2(-114.,-76.),1.5],[Vector2(-130.,-76.),1.1],[Vector2(-121.,-90.),.75]]:
		var r: Node3D = s.root(spec[0],spec[0].x)
		s.put(r,Vector3(0,.2,0),Vector3(2.4*spec[1],.5,2.2*spec[1]),"7f8468",1,Vector3(.06,0,.05))
		s.put(r,Vector3(0,.44,0),Vector3(1.5*spec[1],.12,1.4*spec[1]),"a3a67e",1,Vector3(.06,0,.05))
		s.wall(spec[0],.9*spec[1])
		s.seal(r,90.)
	# The old harpoon, beside the head.
	when("-libera_portatrice",func():
		var r: Node3D = s.root(Vector2(-158.4,-83.4),.6)
		s.put(r,Vector3(0,1.3,0),Vector3(.12,3.4,.12),"4c4a50","box",Vector3(.5,0,.2))
		for i in 6:
			s.put(r,Vector3(.3*i,.1,.5+.2*sin(i*2.)),Vector3(.36,.1,.1),"b09a78","box",Vector3(0,i*.7,0))
		s.wall(Vector2(-158.4,-83.4),.5)
		s.seal(r,90.))
	# Ropes from island to island, or a boat with ribbons, for the wedding.
	when("+isole_legate",func():
		for spec in [[Vector2(-62.,33.),Vector2(-28.,24.)],[Vector2(-28.,24.),Vector2(-10.,20.)]]:
			var r: Node3D = s.root(spec[0],atan2(spec[1].x-spec[0].x,spec[1].y-spec[0].y))
			var long: float = spec[0].distance_to(spec[1])
			for i in 14:
				var t := (i+.5)/14.
				s.put(r,Vector3(0,1.5-3.*t*(1.-t),t*long),Vector3(.14,.14,long/13.),"d8b064")
				if i%2:
					s.put(r,Vector3(0,1.2-3.*t*(1.-t),t*long),Vector3(.03,.5,.3),["c8553f","ece6d6","3f7f86"][i%3])
			s.seal(r,170.))
	when("+isole_libere",func():
		var r: Node3D = s.root(Vector2(-108.,75.),.9)
		s.put(r,Vector3(0,.35,0),Vector3(1.3,.5,3.2),"b98f62")
		s.put(r,Vector3(0,1.9,-.2),Vector3(.09,3.2,.09),"5a4038")
		s.put(r,Vector3(0,2.1,.6),Vector3(.05,2.,1.4),"ece6d6")
		for i in 5:
			s.put(r,Vector3(.7,.7,-1.2+i*.6),Vector3(.04,.4,.14),["c8553f","ece6d6","3f7f86"][i%3])
		s.wall(Vector2(-108.,75.),1.3)
		s.seal(r,100.))
	when("+regno_unito",func():
		var r: Node3D = s.root(Land.TOWN+Vector2(-2.4,-10.6),.4)
		s.put(r,Vector3(0,1.4,0),Vector3(.08,2.8,.08),"5a4038")
		s.put(r,Vector3(.5,2.4,0),Vector3(1.,.6,.04),"8a5fa0")
		s.put(r,Vector3(.5,2.4,.03),Vector3(.26,.26,.04),"e8c46a","sphere")
		s.wall(Land.TOWN+Vector2(-2.4,-10.6),.25)
		s.seal(r,70.))
