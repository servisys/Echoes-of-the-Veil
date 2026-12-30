extends "res://contrada_scena.gd"

# What life adds to the plain: the houses of Nonaspiga around a well and a
# threshing floor, the great scales of the tower, and the granary it becomes.
const HOUSES := [[Vector2(207.4,-21.6),1.73],[Vector2(212.8,-31.4),.67],[Vector2(224.2,-31.4),-.58],[Vector2(230.6,-26.6),-1.31],[Vector2(229.4,-13.),-2.36]]
const FIELD := [Vector2(290.6,1.8),Vector2(294.4,5.2),Vector2(299.,12.6),Vector2(289.4,11.),Vector2(303.2,15.),Vector2(306.4,8.4),Vector2(297.4,1.6)]

func herb(p: Vector2) -> Node3D:
	return bloom(p,"7a7a5a","8a8490")

func make(life):
	for p in life.FORT.stores:
		s.wall(p,1.1)
		store(scales(p,false),scales(p,true))
	village()
	tower()
	signs()
	when("@carro",func():
		props["carro"] = cart("c8a050"))

# As tall as a man and more. What lies on the plates is never grain.
func scales(p: Vector2,fallen: bool) -> Node3D:
	var r: Node3D = s.root(p,p.x*.7)
	s.put(r,Vector3(0,.15,0),Vector3(1.6,.3,1.2),"5a5868")
	if fallen:
		s.put(r,Vector3(.5,.35,1.),Vector3(.16,3.,.16),"5a4438",.9,Vector3(1.45,.4,0))
		for spec in [Vector3(-.8,.1,1.2),Vector3(1.3,.35,.2)]:
			s.put(r,spec,Vector3(1.,.1,1.),"b8924a",1,Vector3(.5*spec.x,0,.4))
	else:
		s.put(r,Vector3(0,1.6,0),Vector3(.2,3.,.2),"5a4438",.9)
		s.put(r,Vector3(0,3.,0),Vector3(3.,.12,.12),"b8924a","box",Vector3(0,0,.13))
		for q in [-1,1]:
			var y: float = 1.35+q*.2
			for i in 3:
				var a := i*TAU/3.
				s.put(r,Vector3(q*1.4+sin(a)*.2,y+.8,cos(a)*.2),Vector3(.025,1.6,.025),"8a7a5a","box",Vector3(-.24*cos(a),0,.24*sin(a)))
			s.put(r,Vector3(q*1.4,y,0),Vector3(1.,.09,1.),"b8924a",1)
		# A clock on one plate, a braid and a small shoe on the other.
		s.put(r,Vector3(-1.4,1.4,0),Vector3(.3,.5,.2),"6a4a38")
		s.put(r,Vector3(-1.4,1.5,.11),Vector3(.2,.2,.02),"e8dcc0")
		s.put(r,Vector3(1.3,1.66,.1),Vector3(.1,.1,.6),"8a5a34","sphere",Vector3(0,.6,0))
		s.put(r,Vector3(1.55,1.66,-.1),Vector3(.13,.13,.28),"a04a3a")
	s.seal(r,130.)
	return r

func sheaf(r: Node3D,p: Vector3,size:=1.):
	s.put(r,p+Vector3(0,.55,0)*size,Vector3(.62,1.1,.62)*size,"d0a850",.55)
	s.put(r,p+Vector3(0,1.15,0)*size,Vector3(.75,.45,.75)*size,"e0bc68","sphere")
	s.put(r,p+Vector3(0,.72,0)*size,Vector3(.55,.09,.55)*size,"8a6a3a",1)

func loaf(r: Node3D,p: Vector3):
	s.put(r,p,Vector3(.3,.17,.22),"b87a40","sphere")

func village():
	for one in HOUSES:
		s.cottage(one[0],one[1])
	for p in [Vector2(215.2,-13.6),Vector2(224.6,-25.),Vector2(211.8,-19.),Vector2(219.8,-29.)]:
		lantern(p,"ffc27a")
	# The well, with nine notches on the beam.
	var w: Node3D = s.root(Vector2(220.2,-25.4),.3)
	s.put(w,Vector3(0,.4,0),Vector3(1.7,.9,1.7),"6a6674",1)
	s.put(w,Vector3(0,.83,0),Vector3(1.35,.06,1.35),"141822",1)
	for q in [-1,1]:
		s.put(w,Vector3(q*.95,1.2,0),Vector3(.12,2.4,.12),"5a4038")
	s.put(w,Vector3(0,2.3,0),Vector3(2.3,.14,.14),"5a4038")
	for i in 9:
		s.put(w,Vector3(-.7+i*.17,2.3,.08),Vector3(.03,.12,.02),"e8dcc0")
	s.put(w,Vector3(.15,1.75,0),Vector3(.03,1.1,.03),"b8a47a")
	s.put(w,Vector3(.15,1.15,0),Vector3(.3,.3,.3),"7a5a40",.9)
	s.wall(Vector2(220.2,-25.4),1.1)
	s.seal(w,80.)
	# The oven, and on the shelf nine loaves.
	var o: Node3D = s.root(Vector2(213.8,-18.),1.1)
	s.put(o,Vector3(0,.5,0),Vector3(1.9,1.,1.9),"8a7468",1)
	s.put(o,Vector3(0,1.2,0),Vector3(1.9,1.5,1.9),"9a8070","sphere")
	s.put(o,Vector3(0,1.15,.86),Vector3(.7,.55,.2),"1a1214")
	s.put(o,Vector3(0,1.02,.9),Vector3(.5,.12,.14),"ff8a3a","sphere")
	s.put(o,Vector3(-.3,2.1,-.3),Vector3(.32,1.,.32),"7a675c")
	plume(o,Vector3(-.3,2.7,-.3),"c8c4c040",.5)
	s.put(o,Vector3(1.9,.8,.2),Vector3(1.5,.08,.7),"8a6a4a")
	for q in [-1,1]:
		s.put(o,Vector3(1.9+q*.65,.4,.2),Vector3(.09,.8,.6),"5a4038")
	for i in 9:
		loaf(o,Vector3(1.42+(i%5)*.24,.94+.12*(i/5),.05+.3*(i%2)))
	s.light(o,Vector3(0,1.2,1.4),Color("ff9a50"),1.3,6.)
	s.wall(Vector2(213.8,-18.),1.4)
	s.seal(o,80.)
	when("calm",func():
		var t: Node3D = s.root(Vector2(213.8,-18.),1.1)
		loaf(t,Vector3(2.4,1.12,.2))
		s.seal(t,40.))
	# The register, on a desk in the open.
	var d: Node3D = s.root(Vector2(210.9,-26.6),1.2)
	s.put(d,Vector3(0,.8,0),Vector3(1.5,.08,.8),"7a5a44")
	for q in [-1,1]:
		s.put(d,Vector3(q*.6,.4,0),Vector3(.09,.8,.6),"5a4038")
	s.put(d,Vector3(0,.93,0),Vector3(.95,.14,.6),"e4d8bc","box",Vector3(.08,0,0))
	s.put(d,Vector3(0,.88,0),Vector3(1.02,.1,.66),"6a3a30","box",Vector3(.08,0,0))
	s.put(d,Vector3(.6,.96,-.2),Vector3(.1,.18,.1),"26222a",1)
	s.wall(Vector2(210.9,-26.6),.8)
	s.seal(d,60.)
	# Scythes and the stone that sharpens them.
	var m: Node3D = s.root(Vector2(228.2,-21.6),-1.6)
	s.put(m,Vector3(0,.75,0),Vector3(.9,.2,.9),"8a8890",1,Vector3(0,0,PI*.5))
	for q in [-1,1]:
		s.put(m,Vector3(q*.25,.4,0),Vector3(.1,.9,.5),"5a4038")
	for i in 3:
		s.put(m,Vector3(.9+i*.3,1.,-.6),Vector3(.05,2.1,.05),"7a5a44","box",Vector3(-.16,0,.05*i))
		s.put(m,Vector3(1.1+i*.3,2.02,-.76),Vector3(.75,.04,.13),"b8bcc4","box",Vector3(0,.2,-.3))
	s.wall(Vector2(228.2,-21.6),.9)
	s.seal(m,70.)
	# Eggs and little else.
	var b: Node3D = s.root(Vector2(212.6,-15.6),1.4)
	s.put(b,Vector3(0,.85,0),Vector3(2.2,.1,.95),"8a6a4a")
	for q in [-1,1]:
		s.put(b,Vector3(q*1.,1.2,-.4),Vector3(.1,2.4,.1),"5a4038")
		s.put(b,Vector3(q*.85,.42,0),Vector3(.1,.84,.75),"5a4038")
	s.put(b,Vector3(0,2.35,-.1),Vector3(2.5,.07,1.4),"b8583a","box",Vector3(.2,0,0))
	for i in 9:
		s.put(b,Vector3(-.75+(i%5)*.2,.98,-.1+.2*(i/5)),Vector3(.12,.16,.12),"efe4d2","sphere")
	s.put(b,Vector3(.65,1.,0),Vector3(.5,.24,.4),"b89a60",.9)
	s.wall(Vector2(212.6,-15.6),1.)
	s.seal(b,70.)
	# Sheaves in the yard. Between two of them the wind makes no noise.
	for spec in [Vector2(229.6,-18.6),Vector2(226.4,-15.4),Vector2(216.4,-29.6)]:
		var r: Node3D = s.root(spec,spec.x)
		for i in 3:
			sheaf(r,Vector3(sin(i*2.1)*.55,0,cos(i*2.1)*.55),1.05)
		s.wall(spec,.95)
		s.seal(r,80.)
	# One of Tecla's, half dressed.
	var t_: Node3D = s.root(Vector2(219.6,-32.2),.1)
	s.put(t_,Vector3(0,1.,0),Vector3(.09,2.,.09),"5a4038")
	s.put(t_,Vector3(0,1.5,0),Vector3(1.5,.09,.09),"5a4038")
	s.put(t_,Vector3(0,1.25,0),Vector3(.55,.7,.26),"6a7a9a")
	s.put(t_,Vector3(0,1.98,0),Vector3(.36,.4,.34),"d8c090","sphere")
	s.wall(Vector2(219.6,-32.2),.4)
	s.seal(t_,60.)

func tower():
	for word in ["held","again"]:
		when(word,func():
			# Ten flags, the last one always half way down.
			var r: Node3D = s.root(Vector2(258.8,-5.2),.1)
			for i in 5:
				s.put(r,Vector3(-2.4+i*1.2,1.5,0),Vector3(.07,3.,.07),"3a2f2a")
				s.put(r,Vector3(-2.1+i*1.2,2.6-(1.1 if i==4 else 0.),0),Vector3(.55,.5,.03),"8c3a30")
			s.seal(r,110.)
			var q: Node3D = s.root(Vector2(255.6,-20.8),.5)
			for i in 6:
				s.put(q,Vector3(-.9+(i%3)*.85,.35+.62*(i/3),.1*(i%2)),Vector3(.8,.65,.65),["b8a070","a88e60"][i%2],"sphere")
			s.seal(q,80.))
	when("built",func():
		# The tower is a granary: sheaves, open sacks, a table for whoever passes.
		for spec in [Vector2(269.6,-22.),Vector2(254.4,-12.),Vector2(270.,-10.6),Vector2(256.6,-22.)]:
			var r: Node3D = s.root(spec,spec.x)
			for i in 4:
				sheaf(r,Vector3(sin(i*1.6)*.7,0,cos(i*1.6)*.7),1.15)
			s.seal(r,110.)
		var t: Node3D = s.root(Vector2(264.4,-7.4),.2)
		s.put(t,Vector3(0,.8,0),Vector3(3.2,.1,1.1),"9e8170")
		for q in [-1,1]:
			s.put(t,Vector3(q*1.3,.4,0),Vector3(.12,.8,.9),"795641")
		for i in 10:
			loaf(t,Vector3(-1.3+(i%5)*.62,.94,-.25+.5*(i/5)))
		s.put(t,Vector3(0,1.7,-.7),Vector3(2.,.5,.07),"8a6a4a")
		words(t,Vector3(0,1.7,-.7),"PRENDINE QUANTO BASTA",44)
		for q in [-1,1]:
			s.put(t,Vector3(q*.9,.9,-.7),Vector3(.08,1.9,.08),"5a4038")
		s.seal(t,80.)
		dusk(t,Vector3(0,2.1,.3)))

func signs():
	# Those Tecla never sewed: small, in the clothes of children.
	when("-compleanno_diviso",func():
		for i in FIELD.size():
			var r: Node3D = s.root(FIELD[i],i*1.7)
			s.put(r,Vector3(0,.65,0),Vector3(.08,1.4,.08),"5a4038")
			s.put(r,Vector3(0,1.02,0),Vector3(1.05,.07,.07),"5a4038")
			s.put(r,Vector3(0,.82,0),Vector3(.42,.55,.22),["6a7a9a","a85a4a","7a9a6a","b89a4a","8a6a9a","5a8a8a","a87a5a"][i])
			s.put(r,Vector3(0,1.36,0),Vector3(.3,.34,.3),"d8c090","sphere")
			for q in [-1,1]:
				s.put(r,Vector3(q*.52,1.02,0),Vector3(.14,.1,.1),"d0a850")
			s.put(r,Vector3(.52,1.16,0),Vector3(.05,.2,.05),"e8dcc0",1)
			s.seal(r,80.))
	when("+compleanno_diviso",func():
		for i in FIELD.size():
			var r: Node3D = s.root(FIELD[i],i)
			for k in 7:
				var a := k*TAU/7.
				s.put(r,Vector3(sin(a)*.35,.2,cos(a)*.35),Vector3(.24,.34,.24),["5a9a5a","6aaa64"][k%2],"sphere")
			s.seal(r,60.))
	# The three candles, on the ground between them.
	for spec in [[Vector2(292.,4.),1.1],[Vector2(296.,14.),.4],[Vector2(304.,5.),.75]]:
		var r: Node3D = s.root(spec[0])
		s.put(r,Vector3(0,.1,0),Vector3(.7,.2,.7),"5a5868",1)
		s.put(r,Vector3(0,.2+spec[1]*.5,0),Vector3(.22,spec[1],.22),"efe2c4",1)
		s.seal(r,60.)
	when("+dieci_compiuti",func():
		var r: Node3D = s.root(Vector2(217.8,-20.2),.4)
		s.put(r,Vector3(0,.7,0),Vector3(1.3,.08,.9),"8a6a4a")
		for q in [-1,1]:
			s.put(r,Vector3(q*.5,.35,0),Vector3(.08,.7,.7),"5a4038")
		s.put(r,Vector3(0,.88,0),Vector3(.6,.26,.6),"d8a878",1)
		for i in 10:
			s.put(r,Vector3(sin(i*TAU/10.)*.22,1.08,cos(i*TAU/10.)*.22),Vector3(.03,.16,.03),"e8584a" if i==9 else "efe2c4")
		s.seal(r,50.))
	# What Berto cut into things.
	for p in [Vector2(238.4,-10.2)]:
		var r: Node3D = s.root(p,.6)
		s.put(r,Vector3(0,.5,0),Vector3(.9,1.3,.5),"6a6674","stone")
		s.wall(p,.5)
		s.seal(r,60.)
