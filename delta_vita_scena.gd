extends "res://contrada_scena.gd"

# What life adds to the delta: Tornacqua, shelves full of what the river gave
# back, three nets across the water, and the ferry that takes their place.
const HOUSES := [[Vector2(-284.4,87.4),0.61],[Vector2(-271.0,87.6),-0.52],[Vector2(-266.4,106.0),-2.22],[Vector2(-278.0,109.4),3.05],[Vector2(-289.0,105.0),2.10]]

func herb(p: Vector2) -> Node3D:
	return bloom(p,"6a7f4a","d8c890")

func make(life):
	for p in life.FORT.stores:
		s.wall(p,1.7)
		store(trawl(p,false),trawl(p,true))
	village()
	weir()
	signs()
	when("@carro",func():
		props["carro"] = cart("4a6a70"))

# Two poles, a net between them, and in the net whatever came down.
func trawl(p: Vector2,cut: bool) -> Node3D:
	var r: Node3D = s.root(p,p.x*.6)
	for q in [-1,1]:
		s.put(r,Vector3(q*2.1,1.5,0),Vector3(.2,3.8,.2),"3a2f2a","box",Vector3(0,0,q*.05))
	s.put(r,Vector3(0,3.1,0),Vector3(4.6,.1,.1),"5a4a3a")
	if cut:
		for i in 5:
			s.put(r,Vector3(-1.9+(i%2)*.4+(3. if i>2 else 0.),2.2-.2*(i%3),.05*i),Vector3(.04,1.8,.04),"a89a78","box",Vector3(.1*i,0,.2*(i-2)))
	else:
		for i in 13:
			s.put(r,Vector3(-1.8+i*.3,1.7,.12*sin(i*1.4)),Vector3(.035,2.9,.035),"a89a78")
		for i in 8:
			s.put(r,Vector3(0,.4+i*.36,.06),Vector3(3.8,.035,.035),"a89a78")
		# A chair, a fiddle, somebody asleep. Each with its price.
		s.put(r,Vector3(-1.1,1.3,.25),Vector3(.5,.08,.5),"7a5a44","box",Vector3(.5,.3,.6))
		s.put(r,Vector3(-1.3,1.65,.15),Vector3(.5,.7,.07),"7a5a44","box",Vector3(.2,.3,.6))
		s.put(r,Vector3(.1,2.3,.2),Vector3(.32,.6,.14),"8a4a2a","sphere",Vector3(0,0,.7))
		s.put(r,Vector3(.4,2.65,.2),Vector3(.06,.6,.06),"3a2a20","box",Vector3(0,0,.7))
		s.put(r,Vector3(1.1,.95,.25),Vector3(.45,1.3,.36),"4a5a60","sphere",Vector3(0,0,.5))
		s.put(r,Vector3(.75,1.65,.25),Vector3(.3,.34,.3),"9ab0a8","sphere")
		for spec in [Vector3(-1.1,1.,.5),Vector3(.1,1.95,.38),Vector3(1.2,1.3,.5)]:
			s.put(r,spec,Vector3(.24,.16,.02),"efe4c8")
	s.seal(r,130.)
	return r

func pile(r: Node3D,i: int,p: Vector3):
	match i%5:
		0: s.put(r,p,Vector3(.4,.34,.3),"5a7a8a")
		1: s.put(r,p,Vector3(.16,.34,.16),"6a9a7a",.7)
		2:
			s.put(r,p,Vector3(.3,.24,.3),"b87a40","sphere")
			s.put(r,p+Vector3(.18,.04,0),Vector3(.2,.05,.05),"b87a40")
		3: s.put(r,p,Vector3(.13,.16,.3),"6a4438")
		4: s.put(r,p+Vector3(0,.04,0),Vector3(.07,.42,.07),"3a3a5a",.6)

func village():
	for one in HOUSES:
		s.cottage(one[0],one[1])
	for p in [Vector2(-266.4,94.6),Vector2(-287.6,94.6),Vector2(-279.8,87.4),Vector2(-270.4,101.6)]:
		lantern(p,"ffc27a")
	# The great pot, the long table.
	var f: Node3D = s.root(Vector2(-278.8,101.2))
	Hearth.bed(land,f,Vector3(0,.04,0),.5,1.2)
	for i in 3:
		var a := i*TAU/3.
		s.put(f,Vector3(sin(a)*.45,1.05,cos(a)*.45),Vector3(.07,2.3,.07),"3a2f2a","box",Vector3(-.4*cos(a),0,.4*sin(a)))
	s.put(f,Vector3(0,.95,0),Vector3(.8,.62,.8),"26222a","sphere")
	s.light(f,Vector3(0,1.4,0),Color("ff9a58"),1.6,8.)
	s.wall(Vector2(-278.8,101.2),.8)
	s.seal(f,90.)
	var t: Node3D = s.root(Vector2(-274.4,100.6),.7)
	s.put(t,Vector3(0,.78,0),Vector3(2.8,.1,1.),"7a6048")
	for q in [-1,1]:
		s.put(t,Vector3(q*1.15,.4,0),Vector3(.12,.8,.8),"5a4438")
	for i in 5:
		s.put(t,Vector3(-1.1+i*.55,.87,.25*(1 if i%2 else -1)),Vector3(.26,.07,.26),"d8c8b0",1)
	s.put(t,Vector3(.2,.92,0),Vector3(.3,.18,.3),"e8d040","sphere")
	s.wall(Vector2(-274.4,100.6),1.1)
	s.seal(t,70.)
	# What was lost, on shelves, each thing with a number.
	for spec in [[Vector2(-272.8,92.4),-1.],[Vector2(-268.2,92.2),-.7]]:
		var r: Node3D = s.root(spec[0],spec[1])
		for y in 4:
			s.put(r,Vector3(0,.3+y*.58,0),Vector3(2.4,.07,.5),"8a6a4a")
			for i in 5:
				pile(r,i+y*3,Vector3(-.95+i*.47,.5+y*.58,0))
		for q in [-1,1]:
			s.put(r,Vector3(q*1.18,1.1,0),Vector3(.09,2.3,.5),"5a4438")
		s.put(r,Vector3(0,2.42,0),Vector3(2.8,.08,.9),"5a6a70","box",Vector3(.14,0,0))
		s.wall(spec[0],1.1)
		s.seal(r,80.)
	# A boat made of a wardrobe and of a church.
	var b: Node3D = s.root(Vector2(-288.6,101.6),.5)
	for i in 7:
		s.put(b,Vector3(0,.55,-1.5+i*.5),Vector3(1.5-.12*absf(i-3)*absf(i-3)*.5,.12,.46),["7a5a40","8a6a4a","64748a"][i%3])
		for q in [-1,1]:
			s.put(b,Vector3(q*(.74-.05*absf(i-3)*absf(i-3)*.6),.85,-1.5+i*.5),Vector3(.1,.6,.46),["8a6a4a","64748a","7a5a40"][i%3],"box",Vector3(0,0,-q*.25))
	s.put(b,Vector3(0,1.5,-1.9),Vector3(.12,1.6,.12),"8a7a4a")
	s.put(b,Vector3(0,2.1,-1.9),Vector3(.5,.1,.1),"8a7a4a")
	for z in [-1.,1.]:
		s.put(b,Vector3(0,.22,z),Vector3(1.6,.3,.2),"5a4438")
	s.wall(Vector2(-288.6,101.6),1.6)
	s.seal(b,90.)
	# Wet goods.
	var m: Node3D = s.root(Vector2(-285.2,94.8),1.3)
	s.put(m,Vector3(0,.85,0),Vector3(2.2,.1,.95),"8a6a4a")
	for q in [-1,1]:
		s.put(m,Vector3(q*1.,1.2,-.4),Vector3(.1,2.4,.1),"5a4038")
		s.put(m,Vector3(q*.85,.42,0),Vector3(.1,.84,.75),"5a4038")
	s.put(m,Vector3(0,2.35,-.1),Vector3(2.5,.07,1.4),"3f7f8a","box",Vector3(.2,0,0))
	for i in 5:
		pile(m,i,Vector3(-.85+i*.42,1.08,0))
	s.wall(Vector2(-285.2,94.8),1.)
	s.seal(m,70.)
	# The landing: planks to the north, where the water comes to the village.
	var d: Node3D = s.root(Vector2(-273.8,87.2),0.)
	for i in 8:
		s.put(d,Vector3(0,.28,-1.4+i*.42),Vector3(1.9,.1,.36),["7a6450","6a5644"][i%2],"box",Vector3(0,.03*sin(i*2.),0))
	for q in [-1,1]:
		for z in [-1.4,1.5]:
			s.put(d,Vector3(q*.9,.4,z),Vector3(.16,1.2,.16),"4a3a30",.9)
	s.seal(d,80.)
	when("-sira_andata",func():
		var c: Node3D = s.root(Vector2(-273.4,89.4))
		s.put(c,Vector3(0,.4,0),Vector3(.5,.8,.5),"5a4438",1)
		s.put(c,Vector3(0,.9,0),Vector3(.12,.24,.12),"efe2c4",1)
		s.put(c,Vector3(0,1.07,0),Vector3(.07,.13,.07),"ffc670","sphere")
		s.light(c,Vector3(0,1.2,0),Color("ffb860"),.9,4.)
		s.seal(c,60.))
	when("+sira_andata",func():
		var c: Node3D = s.root(Vector2(-273.4,89.4))
		for i in 5:
			s.put(c,Vector3(sin(i*1.3)*.3,.14+.03*i,cos(i*1.3)*.3),Vector3(.09,.22+.06*i,.09),"efe2c4",1)
			s.put(c,Vector3(sin(i*1.3)*.3,.32+.06*i,cos(i*1.3)*.3),Vector3(.06,.1,.06),"ffc670","sphere")
		s.put(c,Vector3(.5,.12,.1),Vector3(.16,.12,.16),"b8384a","sphere")
		s.light(c,Vector3(0,1.,0),Color("ffb860"),1.2,5.)
		s.seal(c,60.))

func weir():
	for word in ["held","again"]:
		when(word,func():
			# A table of things with a price.
			var r: Node3D = s.root(Vector2(-226.6,104.4),.6)
			s.put(r,Vector3(0,.8,0),Vector3(3.,.1,1.1),"7a6048")
			for q in [-1,1]:
				s.put(r,Vector3(q*1.2,.4,0),Vector3(.12,.8,.9),"5a4438")
			for i in 6:
				pile(r,i,Vector3(-1.2+i*.48,1.02,.1*(i%2)))
				s.put(r,Vector3(-1.2+i*.48,.92,.42),Vector3(.2,.13,.02),"efe4c8")
			s.seal(r,80.)
			var f: Node3D = s.root(Vector2(-220.,101.4))
			Hearth.bed(land,f,Vector3(0,.04,0),.55,1.5)
			s.light(f,Vector3(0,1.4,0),Color("ff9a58"),1.9,9.)
			s.seal(f,80.))
	when("built",func():
		var r: Node3D = s.root(Vector2(-228.,93.),.9)
		for i in 9:
			s.put(r,Vector3(0,.35,-1.9+i*.48),Vector3(2.6,.14,.42),["8a6a4a","7a5a40"][i%2])
		for q in [-1,1]:
			s.put(r,Vector3(q*1.25,.9,0),Vector3(.08,.08,4.2),"5a4438")
			for z in [-1.9,0.,1.9]:
				s.put(r,Vector3(q*1.25,.65,z),Vector3(.1,.6,.1),"5a4438")
		s.put(r,Vector3(0,2.,-1.9),Vector3(.1,3.2,.1),"5a4438")
		s.put(r,Vector3(.35,2.9,-1.9),Vector3(.26,.36,.26),"ffcb78")
		dusk(r,Vector3(.35,2.8,-1.9),2.,9.)
		s.seal(r,120.)
		var w: Node3D = s.root(Vector2(-223.6,100.6),-1.)
		s.put(w,Vector3(0,1.3,0),Vector3(2.4,.8,.08),"8a6a4a")
		for q in [-1,1]:
			s.put(w,Vector3(q*1.,.8,0),Vector3(.12,1.8,.12),"5a4438")
		words(w,Vector3(0,1.3,0),"TRAGHETTO\nNON COSTA NIENTE",44)
		s.seal(w,80.))

func signs():
	# Three buoys with a bell on poles.
	for spec in [Vector2(-314.8,76.8),Vector2(-290.8,69.8),Vector2(-272.8,63.8)]:
		var r: Node3D = s.root(spec,spec.x)
		s.put(r,Vector3(0,1.1,0),Vector3(.12,2.6,.12),"4a3a30")
		s.put(r,Vector3(.25,2.2,0),Vector3(.6,.08,.08),"4a3a30")
		s.put(r,Vector3(.45,1.95,0),Vector3(.26,.34,.26),"b8924a",.6)
		s.put(r,Vector3(0,.5,0),Vector3(.6,.5,.6),"a8483a","sphere")
		s.wall(spec,.3)
		s.seal(r,90.)
	# The old sluice.
	var c: Node3D = s.root(Vector2(-189.2,55.6),.4)
	for q in [-1,1]:
		s.put(c,Vector3(q*1.2,1.1,0),Vector3(.4,2.6,.5),"5a5868")
	s.put(c,Vector3(0,2.3,0),Vector3(2.9,.3,.5),"5a5868")
	s.put(c,Vector3(0,.9,0),Vector3(2.,1.6,.14),"5a4438")
	s.put(c,Vector3(0,2.7,.1),Vector3(.7,.1,.7),"3a3438",1,Vector3(PI*.5,0,0))
	s.wall(Vector2(-189.2,55.6),1.3)
	s.seal(c,110.)
