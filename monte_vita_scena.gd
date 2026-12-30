extends "res://contrada_scena.gd"

# What life adds to Monte Corvo: cottages and lights around the refuge, the
# great cages of the aviary, a rest for whoever climbs once it is free, crows.
# Where the woods leave room, see monte_scena.gd: middle and radius.
const CLEARED := [Vector3(-349,-12,13.5),Vector3(-428,81,15.),Vector3(-364.6,-.6,5.5)]
const HOUSES := [[Vector2(-340.6,-5.6),-.5],[Vector2(-356.4,-26.),.5],[Vector2(-364.6,-.6),1.9]]

func herb(p: Vector2) -> Node3D:
	return bloom(p,"5a6a60","6a70d8")

func cage(p: Vector2,open: bool) -> Node3D:
	var r: Node3D = s.root(p,p.x)
	s.put(r,Vector3(0,.2,0),Vector3(3.,.3,3.),"493137")
	for i in 12:
		var a := i*TAU/12.
		if open and i in [0,1,11]:
			continue
		s.put(r,Vector3(sin(a)*1.4,1.9,cos(a)*1.4),Vector3(.08,3.4,.08),"3a3438",.7)
		s.put(r,Vector3(sin(a)*.75,4.,cos(a)*.75),Vector3(.07,1.7,.07),"3a3438","box",Vector3(-.95*cos(a),0,.95*sin(a)))
	for y in [1.2,2.4,3.6]:
		for i in 12:
			var a := (i+.5)*TAU/12.
			if open and i in [0,11]:
				continue
			s.put(r,Vector3(sin(a)*1.38,y,cos(a)*1.38),Vector3(.76,.07,.07),"4c464c","box",Vector3(0,a,0))
	if open:
		# The door on the ground.
		s.put(r,Vector3(.4,.16,2.8),Vector3(1.3,.1,2.6),"3a3438","box",Vector3(.06,.5,0))
	else:
		for i in 9:
			crow(r,Vector3(sin(i*2.4)*.8,.7+.32*(i%7),cos(i*2.4)*.8),i*1.7)
	s.seal(r,120.)
	return r

func crow(r: Node3D,p: Vector3,turn: float,wide:=false):
	s.put(r,p,Vector3(.26,.26,.52),"17151c","sphere",Vector3(.3,turn,0))
	s.put(r,p+Vector3(0,.16,.24).rotated(Vector3.UP,turn),Vector3(.18,.18,.2),"1d1a24","sphere")
	s.put(r,p+Vector3(0,.14,.4).rotated(Vector3.UP,turn),Vector3(.05,.05,.16),"4a4038","box",Vector3(0,turn,0))
	if wide:
		for q in [-1,1]:
			s.put(r,p+Vector3(q*.42,.1,0).rotated(Vector3.UP,turn),Vector3(.7,.04,.3),"17151c","box",Vector3(0,turn,q*.3))

func make(life):
	for p in life.FORT.stores:
		s.wall(p,1.6)
		store(cage(p,false),cage(p,true))
	yard()
	village()
	signs()
	when("@carro",func():
		props["carro"] = cart("3a3438"))

func yard():
	for word in ["held","again"]:
		when(word,func():
			for spec in [[Vector2(-433.,78.6),.4],[Vector2(-411.6,80.),-.5]]:
				# Nets hung between poles.
				s.net(spec[0],spec[1])
			var f: Node3D = s.root(Vector2(-422.6,83.6),.3)
			s.put(f,Vector3(0,2.3,0),Vector3(.12,4.6,.12),"342730")
			s.put(f,Vector3(.7,3.6,0),Vector3(1.3,1.5,.05),"2a3040")
			s.put(f,Vector3(.7,3.5,.05),Vector3(.09,.8,.05),"c8c0b0")
			s.put(f,Vector3(.86,3.12,.05),Vector3(.36,.09,.05),"c8c0b0")
			s.seal(f,110.)
			var r: Node3D = s.root(Vector2(-425.,79.))
			Hearth.bed(land,r,Vector3(0,.04,0),.6,1.6)
			s.light(r,Vector3(0,1.4,0),Color("ff9a58"),2.,9.)
			s.seal(r,80.))
	when("built",func():
		var h: Node3D = s.root(Vector2(-422.6,84.),.2)
		for q in [-1,1]:
			for z in [-1.2,1.2]:
				s.put(h,Vector3(q*1.9,1.2,z),Vector3(.18,2.4,.18),"795641")
		s.put(h,Vector3(0,2.6,0),Vector3(4.6,.12,3.4),"5a4a48","box",Vector3(.14,0,0))
		for z in [-.8,.9]:
			s.put(h,Vector3(0,.45,z),Vector3(3.,.1,.5),"9e8170")
			for q in [-1,1]:
				s.put(h,Vector3(q*1.2,.2,z),Vector3(.12,.4,.4),"795641")
		crow(h,Vector3(.9,2.92,.4),.6)
		crow(h,Vector3(-.4,2.95,.1),2.2)
		s.seal(h,100.)
		dusk(h,Vector3(0,1.9,.9))
		var r: Node3D = s.root(Vector2(-425.,79.))
		Hearth.bed(land,r,Vector3(0,.04,0),.5,1.4)
		s.light(r,Vector3(0,1.4,0),Color("ffb070"),2.,9.)
		s.seal(r,80.))

func village():
	for one in HOUSES:
		s.cottage(one[0],one[1])
	for p in [Vector2(-338.8,-9.8),Vector2(-357.4,-20.8),Vector2(-352.6,-10.6),Vector2(-346.2,-5.8)]:
		lantern(p,"ffc27a")
	var stall: Node3D = s.root(Vector2(-336.8,-13.),-1.5)
	s.put(stall,Vector3(0,.85,0),Vector3(2.3,.1,1.),"8a6a4a")
	for q in [-1,1]:
		s.put(stall,Vector3(q*1.05,1.2,-.4),Vector3(.1,2.4,.1),"5a4038")
		s.put(stall,Vector3(q*.9,.42,0),Vector3(.1,.84,.8),"5a4038")
	s.put(stall,Vector3(0,2.35,-.1),Vector3(2.6,.07,1.5),"5a6c8a","box",Vector3(.2,0,0))
	# Coils of rope.
	for i in 4:
		s.put(stall,Vector3(-.8+i*.52,1.,.05*sin(i)),Vector3(.4,.22,.4),"b8a47a",.9)
	s.wall(Vector2(-336.8,-13.),1.)
	s.seal(stall,70.)
	# A small altar under a roof, with a candle for who has not come back.
	var a: Node3D = s.root(Vector2(-361.4,-16.),1.6)
	s.put(a,Vector3(0,.45,0),Vector3(1.3,.9,.7),"5a5868")
	for q in [-1,1]:
		s.put(a,Vector3(q*.75,1.1,-.2),Vector3(.12,2.2,.12),"5a4038")
	s.put(a,Vector3(0,2.2,0),Vector3(2.,.09,1.4),"5a4a48","box",Vector3(.16,0,0))
	s.put(a,Vector3(0,1.5,-.2),Vector3(.1,1.,.1),"8d8279")
	s.put(a,Vector3(0,1.7,-.2),Vector3(.5,.1,.1),"8d8279")
	for i in 3:
		s.put(a,Vector3(-.4+i*.4,1.02,.1),Vector3(.09,.24,.09),"e8dcc0",1)
	s.wall(Vector2(-361.4,-16.),.8)
	s.seal(a,70.)
	dusk(a,Vector3(0,1.3,.4))

func signs():
	# The lantern of Vito, where it belongs.
	when("+faro",func():
		var r: Node3D = s.root(Vector2(-378.,-13.4),.4)
		s.put(r,Vector3(0,1.4,0),Vector3(.14,2.8,.14),"5a4038")
		s.put(r,Vector3(.3,2.6,0),Vector3(.7,.09,.09),"5a4038")
		s.put(r,Vector3(.55,2.3,0),Vector3(.28,.4,.28),"ffc670",1)
		s.light(r,Vector3(.55,2.3,0),Color("ffb860"),2.4,12.)
		s.seal(r,160.))
	# Three crosses along the climb.
	for p in [Vector2(-393.4,54.6),Vector2(-411.,18.6),Vector2(-432.6,4.8)]:
		var c: Node3D = s.root(p,p.x)
		s.put(c,Vector3(0,.7,0),Vector3(.12,1.5,.12),"6a5a50")
		s.put(c,Vector3(0,1.05,0),Vector3(.7,.11,.11),"6a5a50")
		s.put(c,Vector3(0,.12,0),Vector3(.8,.3,.7),"5a5868","stone")
		s.seal(c,60.)
	# The old pine on the brink, with its wound.
	var t: Node3D = s.root(Vector2(-479.4,-28.6),.3)
	s.put(t,Vector3(0,3.,0),Vector3(1.6,6.4,1.6),"3a2c28",.8,Vector3(.06,0,.05))
	s.put(t,Vector3(.5,7.6,.2),Vector3(.9,4.6,.9),"3a2c28",.7,Vector3(.12,0,-.16))
	for i in 9:
		var a := i*2.4
		s.put(t,Vector3(sin(a)*1.7,4.4+i*.62,cos(a)*1.7),Vector3(.18,.18,3.2),"33302a",.8,Vector3(-.12,a,0))
		s.put(t,Vector3(sin(a)*2.5,4.5+i*.62,cos(a)*2.5),Vector3(2.1,.7,2.1)*(1.15-.05*i),"27382f","sphere")
	for i in 5:
		s.put(t,Vector3(sin(i*1.3)*1.2,.15,cos(i*1.3)*1.2),Vector3(.34,.3,1.9),"3a2c28",.8,Vector3(0,i*1.3,0))
	s.wall(Vector2(-479.4,-28.6),1.1)
	s.seal(t,200.)
	# Crows over the top, for as long as the sky is open.
	when("calm",func():
		for i in 6:
			var r: Node3D = s.root(Vector2(-469.+sin(i*1.1)*9.,33.+cos(i*1.1)*7.))
			crow(r,Vector3(0,5.+i*.8,0),i*1.1+1.6,true)
			s.seal(r,260.)
		for p in [Vector2(-344.6,-9.6),Vector2(-352.,-12.)]:
			var r: Node3D = s.root(p)
			crow(r,Vector3(0,.2,0),p.x)
			s.seal(r,60.))
