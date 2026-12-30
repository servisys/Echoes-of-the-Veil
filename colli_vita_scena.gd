extends "res://contrada_scena.gd"

# What life adds to the hills of the cypresses: Buonriposo with its chapel
# where the night shift sleeps, a parlour under the open sky with a coffin at
# the end of it, and the ballroom that follows.
const HOUSES := [[Vector2(272.4,86.8),0.14],[Vector2(262.4,88.6),0.89],[Vector2(263.6,106.0),2.23],[Vector2(275.0,109.2),-3.05]]

func herb(p: Vector2) -> Node3D:
	return bloom(p,"5a6a4a","e8d8f0")

func make(life):
	for p in life.FORT.stores:
		s.wall(p,.9)
		store(jar(p,false),jar(p,true))
	village()
	parlour()
	signs()
	when("@carro",func():
		props["carro"] = cart("2a2430"))

# A tear jar as large as a barrel.
func jar(p: Vector2,broken: bool) -> Node3D:
	var r: Node3D = s.root(p,p.x)
	s.put(r,Vector3(0,.15,0),Vector3(1.5,.3,1.5),"4a4454",1)
	if broken:
		s.put(r,Vector3(0,.5,0),Vector3(1.2,.6,1.2),"8ab0c8",.8)
		for i in 7:
			s.put(r,Vector3(sin(i*2.1)*(1.1+.1*i),.16,cos(i*2.1)*(1.1+.1*i)),Vector3(.45,.05,.3),"9ac0d8","box",Vector3(.2,i,.3))
		s.put(r,Vector3(.3,.05,.4),Vector3(4.,.05,3.4),"3a4a5c",1)
	else:
		s.put(r,Vector3(0,1.1,0),Vector3(1.3,1.7,1.3),"8ab0c8","sphere")
		s.put(r,Vector3(0,2.05,0),Vector3(.45,.7,.45),"9ac0d8",.8)
		s.put(r,Vector3(0,2.45,0),Vector3(.7,.1,.7),"b8924a",1)
		s.put(r,Vector3(0,1.1,0),Vector3(1.36,.1,1.36),"b8924a",1)
		for q in [-1,1]:
			s.put(r,Vector3(q*.72,1.7,0),Vector3(.1,.7,.1),"b8924a","box",Vector3(0,0,q*.5))
		s.light(r,Vector3(0,1.5,0),Color("8ac8ff"),.7,4.)
	s.seal(r,130.)
	return r

func chair(r: Node3D,p: Vector3,turn: float,tint:="6a2a3a"):
	var b := Basis(Vector3.UP,turn)
	for one in [[Vector3(0,.42,0),Vector3(.75,.3,.7)],[Vector3(0,.95,-.32),Vector3(.75,1.,.16)]]:
		s.put(r,p+b*one[0],one[1],tint,"box",Vector3(0,turn,0))
	for q in [-1,1]:
		s.put(r,p+b*Vector3(q*.38,.6,0),Vector3(.12,.34,.7),"3a2430","box",Vector3(0,turn,0))

func stone(p: Vector2,turn: float,lean:=0.,tint:="77707f",high:=1.):
	var r: Node3D = s.root(p,turn)
	s.put(r,Vector3(0,.5*high,0),Vector3(.75,1.1*high,.16),tint,"box",Vector3(0,0,lean))
	s.put(r,Vector3(-sin(lean)*1.05*high,1.05*high,0),Vector3(.75,.5,.16),tint,"sphere",Vector3(0,0,lean))
	s.put(r,Vector3(0,.06,.2),Vector3(1.,.14,.6),"5a5868")
	s.seal(r,70.)
	return r

func village():
	for one in HOUSES:
		s.cottage(one[0],one[1])
	for p in [Vector2(264.2,94.8),Vector2(278.4,89.8),Vector2(271.0,103.0),Vector2(284.4,100.4)]:
		lantern(p,"ffc27a")
	# The chapel where the night shift sleeps by day.
	var c: Node3D = s.root(Vector2(285.6,104.4),-2.08)
	s.put(c,Vector3(0,.3,0),Vector3(5.4,.8,6.4),"5a5868")
	s.put(c,Vector3(0,1.9,-2.8),Vector3(5.,2.8,.3),"8a8494")
	for q in [-1,1]:
		s.put(c,Vector3(q*2.4,1.9,0),Vector3(.3,2.8,5.8),"8a8494")
		s.put(c,Vector3(q*1.6,1.9,2.8),Vector3(1.8,2.8,.3),"8a8494")
		s.put(c,Vector3(q*1.45,3.9,0),Vector3(3.6,.18,6.6),"3a4054","box",Vector3(0,0,-q*.72))
		s.put(c,Vector3(q*1.6,2.,2.97),Vector3(.5,1.1,.04),"8ab0ff")
	s.put(c,Vector3(0,3.6,2.8),Vector3(2.2,1.1,.28),"8a8494")
	s.put(c,Vector3(0,1.6,2.75),Vector3(1.3,2.2,.12),"2a2430")
	s.put(c,Vector3(0,5.6,2.4),Vector3(.12,1.2,.12),"b8924a")
	s.put(c,Vector3(0,5.75,2.4),Vector3(.6,.12,.12),"b8924a")
	s.wall(Vector2(285.6,104.4),3.)
	s.seal(c,150.)
	dusk(c,Vector3(0,2.2,4.),1.6,7.,"9ac0ff")
	# The oven that two bakers share, and the table with the flour.
	var o: Node3D = s.root(Vector2(269.4,90.6),.9)
	s.put(o,Vector3(0,.5,0),Vector3(1.8,1.,1.8),"8a7468",1)
	s.put(o,Vector3(0,1.2,0),Vector3(1.8,1.4,1.8),"9a8070","sphere")
	s.put(o,Vector3(0,1.12,.82),Vector3(.66,.5,.2),"1a1214")
	s.put(o,Vector3(0,1.,.86),Vector3(.46,.12,.14),"ff8a3a","sphere")
	s.light(o,Vector3(0,1.2,1.4),Color("ff9a50"),1.2,6.)
	s.wall(Vector2(269.4,90.6),1.2)
	s.seal(o,80.)
	var f: Node3D = s.root(Vector2(273.0,90.4),0.)
	s.put(f,Vector3(0,.82,0),Vector3(2.,.1,1.),"8a6a4a")
	for q in [-1,1]:
		s.put(f,Vector3(q*.85,.4,0),Vector3(.1,.8,.8),"5a4038")
	s.put(f,Vector3(0,.885,0),Vector3(1.6,.02,.8),"efe8dc")
	for i in 7:
		s.put(f,Vector3(-.6+i*.2,.9,.04*sin(i*2.)),Vector3(.12,.012,.03),"8a7a68","box",Vector3(0,i*.9,0))
	s.wall(Vector2(273.0,90.4),.9)
	s.seal(f,60.)
	# A table with two lamps, one lit by day and one by night.
	var t: Node3D = s.root(Vector2(275.0,98.6),.6)
	s.put(t,Vector3(0,.78,0),Vector3(2.4,.1,1.),"6a5044")
	for q in [-1,1]:
		s.put(t,Vector3(q*1.,.4,0),Vector3(.12,.8,.8),"4a3a34")
		s.put(t,Vector3(q*.7,.95,0),Vector3(.16,.26,.16),"9ac0ff" if q<0 else "ffc670",1)
	s.wall(Vector2(275.0,98.6),1.)
	s.seal(t,70.)
	# The register of the two shifts.
	var d: Node3D = s.root(Vector2(281.2,94.4),-1.4)
	s.put(d,Vector3(0,.8,0),Vector3(1.5,.08,.8),"5a4a4c")
	for q in [-1,1]:
		s.put(d,Vector3(q*.6,.4,0),Vector3(.09,.8,.6),"3a3034")
		s.put(d,Vector3(q*.24,.9,0),Vector3(.46,.06,.6),"e4d8bc" if q<0 else "b8c4d8","box",Vector3(.06,0,q*.06))
	s.wall(Vector2(281.2,94.4),.8)
	s.seal(d,60.)
	# Flowers for every occasion.
	var i_: Node3D = s.root(Vector2(267.6,106.8),2.6)
	for y in 2:
		s.put(i_,Vector3(0,.4+y*.45,-.2-y*.4),Vector3(2.,.08,.45),"6a5a44")
		for i in 6:
			var tint: String = ["e8e0f0","c8506a","e0b850"][(i+y)%3]
			s.put(i_,Vector3(-.8+i*.32,.56+y*.45,-.2-y*.4),Vector3(.18,.24,.18),"8a5a44",.8)
			s.put(i_,Vector3(-.8+i*.32,.8+y*.45,-.2-y*.4),Vector3(.26,.24,.26),tint,"sphere")
	s.wall(Vector2(267.6,106.8),1.)
	s.seal(i_,60.)
	# The mason at night, his own stone the crooked one.
	for spec in [[Vector2(278.6,107.8),0.,"77707f"],[Vector2(280.2,108.4),.0,"8a8494"],[Vector2(281.8,108.6),.24,"6a6674"]]:
		stone(spec[0],.3,spec[1],spec[2])
		s.wall(spec[0],.45)
	# The spring in the middle, where both shifts drink.
	var w: Node3D = s.root(Vector2(273.4,95.8))
	s.put(w,Vector3(0,.35,0),Vector3(1.9,.7,1.9),"6a6674",1)
	s.put(w,Vector3(0,.68,0),Vector3(1.55,.06,1.55),"4f8aa0",1)
	s.put(w,Vector3(0,1.,0),Vector3(.3,1.2,.3),"77707f",.7)
	s.put(w,Vector3(0,1.7,0),Vector3(.4,.4,.4),"8a8494","sphere")
	s.wall(Vector2(273.4,95.8),1.1)
	s.seal(w,80.)
	when("+zoe_notte",func():
		stone(Vector2(283.4,108.2),.3,0.,"a8a4b8",.7))

func parlour():
	for word in ["held","again"]:
		when(word,func():
			# Carpets on the grass, velvet chairs, and at the end the coffin.
			var r: Node3D = s.root(Vector2(309.,60.))
			s.put(r,Vector3(0,.07,1.),Vector3(5.,.06,8.),"5a2030")
			s.put(r,Vector3(0,.09,1.),Vector3(4.2,.05,7.2),"7a3044")
			for z in 3:
				for q in [-1,1]:
					chair(r,Vector3(q*3.3,0,-.4+z*2.),-q*PI*.5)
			s.put(r,Vector3(0,.4,-2.6),Vector3(1.2,.7,2.2),"2a1c20","box",Vector3(0,PI*.5,0))
			s.put(r,Vector3(0,.95,-2.6),Vector3(1.05,.5,2.4),"4a2c28","box",Vector3(0,PI*.5,0))
			for i in 9:
				s.put(r,Vector3(-1.+i*.25,1.27,-2.6+.2*sin(i*2.)),Vector3(.24,.2,.24),["e8e0f0","c8506a","e8d8c0"][i%3],"sphere")
			for q in [-1,1]:
				s.put(r,Vector3(q*1.9,1.,-2.6),Vector3(.1,2.,.1),"b8924a",1)
				for i in 3:
					s.put(r,Vector3(q*1.9+(i-1)*.3,2.05,-2.6),Vector3(.08,.3,.08),"efe2c4",1)
				s.light(r,Vector3(q*1.9,2.4,-2.6),Color("ffb870"),1.2,6.)
			s.seal(r,110.))
	when("built",func():
		# Boards to dance on, lamps on a string.
		var r: Node3D = s.root(Vector2(309.,61.))
		for i in 12:
			s.put(r,Vector3(-3.3+i*.6,.1,0),Vector3(.56,.1,6.6),["8a6a4a","9a7a54"][i%2])
		for q in [-1,1]:
			for z in [-3.4,3.4]:
				s.put(r,Vector3(q*3.9,1.6,z),Vector3(.12,3.2,.12),"5a4438")
			for i in 7:
				s.put(r,Vector3(q*3.9,2.9-.09*(9-(i-3)*(i-3)),-3.+i),Vector3(.18,.22,.18),["ffcb78","9ac0ff"][i%2],"sphere")
		dusk(r,Vector3(0,2.8,0),2.2,11.)
		s.seal(r,120.)
		for i in 5:
			var c: Node3D = s.root(Vector2(302.,57.4)+Vector2(0,i*1.9))
			chair(c,Vector3.ZERO,PI*.5,["6a2a3a","3a4a6a"][i%2])
			s.seal(c,60.))

func signs():
	# The three small lights that keep the way open.
	when("tuttiedue<3",func():
		for spec in [[Vector2(234.6,78.6),"9a6ac0"],[Vector2(222.6,66.6),"e890a0"],[Vector2(230.6,72.6),"f0f0e8"]]:
			var r: Node3D = s.root(spec[0])
			s.put(r,Vector3(0,.2,0),Vector3(.4,.4,.4),"5a5868",1)
			s.put(r,Vector3(0,.5,0),Vector3(.2,.28,.2),spec[1],1)
			s.light(r,Vector3(0,.7,0),Color(spec[1]),.7,3.5)
			s.seal(r,70.))
	# A bed, made, in the middle of the grass.
	var b: Node3D = s.root(Vector2(226.6,62.6),.5)
	s.put(b,Vector3(0,.5,0),Vector3(1.,.2,2.),"d8dce4")
	s.put(b,Vector3(0,.66,-.7),Vector3(.7,.16,.4),"f0f0f4")
	for q in [-1,1]:
		for z in [-.95,.95]:
			s.put(b,Vector3(q*.48,.45,z),Vector3(.06,.9 if z>0. else 1.2,.06),"8a94a0")
	s.wall(Vector2(226.6,62.6),.8)
	s.seal(b,80.)
