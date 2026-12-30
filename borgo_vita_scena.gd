extends "res://contrada_scena.gd"

# What life adds to the Borgo di Mira: Rivastorta, five houses on the slope
# above the river with their lamps, a jetty, a pole to measure the water; to
# the north a doorstep without a house; beyond the ford the bank where
# memories sit in jars.
const HOUSES := [[Vector2(24.5,19.6),PI],[Vector2(33,20.4),PI],[Vector2(41.5,20),PI],[Vector2(23.6,7.6),.25],[Vector2(39.6,6.2),-.1]]
const GLASS := ["9ad0c8","e0b070","c88aa0","a0a8e0","d8d890"]

func herb(p: Vector2) -> Node3D:
	return bloom(p,"5a7a52","e8b8d0")

func make(life):
	for p in life.FORT.stores:
		s.wall(p,1.3)
		store(trunk(p,true),trunk(p,false))
	village(life)
	bank()
	north()
	signs()
	when("@esattori",func(): props["carretto"] = cart("9ad0c8"))

func jar(r: Node3D,p: Vector3,i: int,size:=.24):
	s.put(r,p,Vector3(size,size*1.4,size),GLASS[i%5],1)
	s.put(r,p+Vector3(0,size*.78,0),Vector3(size*.8,size*.22,size*.8),"6a4a34",1)

# A trunk as large as a bed, where memories mutter.
func trunk(p: Vector2,whole: bool) -> Node3D:
	var r: Node3D = s.root(p,atan2(-28.-p.x,50.-p.y))
	s.put(r,Vector3(0,.5,0),Vector3(2.1,1.,1.2),"5a3a2c")
	for q in [-.8,0.,.8]:
		s.put(r,Vector3(q,.5,0),Vector3(.12,1.04,1.26),"b8924a")
	if whole:
		s.put(r,Vector3(0,1.08,0),Vector3(1.2,2.1,1.2),"6a4634",1,Vector3(0,0,PI*.5))
		s.put(r,Vector3(0,.95,.66),Vector3(.3,.36,.1),"d7ac62")
		s.light(r,Vector3(0,1.5,.8),Color("a0e0d0"),.9,4.5)
	else:
		s.put(r,Vector3(0,1.5,-.62),Vector3(2.1,1.1,.14),"6a4634","box",Vector3(-.3,0,0))
		for i in 7:
			jar(r,Vector3(sin(i*2.2)*1.3,.16,1.1+.3*cos(i*1.7)),i,.2)
	s.seal(r,110.)
	return r

func village(life):
	for one in HOUSES:
		s.cottage(one[0],one[1])
	for p in life.LAMPS:
		lantern(p,"ffc27a")
	# The fire of the lane, with soup.
	var f: Node3D = s.root(Vector2(35.4,12.6))
	Hearth.bed(land,f,Vector3(0,.04,0),.55,1.3)
	s.light(f,Vector3(0,1.4,0),Color("ff9a58"),1.8,8.)
	for i in 3:
		var a := i*TAU/3.
		s.put(f,Vector3(sin(a)*.45,1.05,cos(a)*.45),Vector3(.07,2.3,.07),"3a2f2a","box",Vector3(-.4*cos(a),0,.4*sin(a)))
	s.put(f,Vector3(0,.95,0),Vector3(.74,.56,.74),"26222a","sphere")
	s.wall(Vector2(35.4,12.6),.8)
	s.seal(f,90.)
	# Dorina's stall: half bottles, half notes.
	var b: Node3D = s.root(Vector2(28.6,9.2),0.)
	s.put(b,Vector3(0,.85,0),Vector3(2.2,.1,.9),"8a6a4a")
	for q in [-1,1]:
		s.put(b,Vector3(q*1.,1.2,-.4),Vector3(.1,2.4,.1),"5a4038")
		s.put(b,Vector3(q*.85,.42,0),Vector3(.1,.84,.7),"5a4038")
	s.put(b,Vector3(0,2.35,-.1),Vector3(2.5,.07,1.4),"7a4a3a","box",Vector3(.2,0,0))
	for i in 6:
		jar(b,Vector3(-.8+i*.32,1.05,-.1+.2*(i%2)),i,.15)
	for i in 5:
		s.put(b,Vector3(-.8+i*.4,.62,.47),Vector3(.26,.2,.02),"efe6d0","box",Vector3(0,0,.12*sin(i*2.)))
	s.wall(Vector2(28.6,9.2),1.)
	s.seal(b,70.)
	# The letters: a box with more slots than houses.
	var m: Node3D = s.root(Vector2(19.6,11.6),.9)
	s.put(m,Vector3(0,1.2,0),Vector3(1.4,1.1,.4),"7a5c44")
	for q in [-1,1]:
		s.put(m,Vector3(q*.6,.4,0),Vector3(.1,.8,.1),"5a4438")
	for i in 6:
		s.put(m,Vector3(-.42+(i%3)*.42,1.42-(i/3)*.44,.21),Vector3(.3,.07,.03),"2a2220")
		if i!=4:
			s.put(m,Vector3(-.42+(i%3)*.42,1.45-(i/3)*.44,.25),Vector3(.22,.12,.06),"efe6d0","box",Vector3(.4,0,0))
	s.put(m,Vector3(0,1.85,0),Vector3(1.7,.1,.7),"5a3a34")
	s.wall(Vector2(19.6,11.6),.7)
	s.seal(m,70.)
	# The jetty of Fabrizio, a stool, a rod with nothing on it.
	var j: Node3D = s.root(Vector2(28.8,24.6))
	for i in 7:
		s.put(j,Vector3(0,.06,-1.6+i*.5),Vector3(1.5,.08,.44),"664638" if i%2 else "795641")
	for q in [-1,1]:
		s.put(j,Vector3(q*.7,-.3,1.4),Vector3(.14,1.4,.14),"4a3830")
	s.put(j,Vector3(.5,1.1,.7),Vector3(.04,.04,2.8),"b89a6a","box",Vector3(-.5,0,0))
	s.seal(j,80.)
	# The pole of Wanda: a notch for each day.
	var w: Node3D = s.root(Vector2(37.3,24.4))
	s.put(w,Vector3(0,1.,0),Vector3(.18,3.4,.18),"8a6a4a")
	for i in 14:
		s.put(w,Vector3(0,.1+i*.17,.1),Vector3(.2 if i%7 else .34,.025,.03),"efe6d0")
	s.wall(Vector2(37.3,24.4),.3)
	s.seal(w,80.)
	# A chair and a scarf without end.
	var g: Node3D = s.root(Vector2(46.8,17.6),-2.4)
	s.put(g,Vector3(0,.45,0),Vector3(.6,.08,.55),"7a5a44")
	s.put(g,Vector3(0,.85,-.27),Vector3(.6,.8,.06),"7a5a44")
	for q in [-1,1]:
		s.put(g,Vector3(q*.26,.22,0),Vector3(.07,.44,.5),"5a4438")
	for i in 7:
		s.put(g,Vector3(.5+.26*i,.07+.02*(i%2),.35*sin(i*.8)),Vector3(.3,.09,.44),["8a5a8a","a87aa0"][i%2],"box",Vector3(0,.3*cos(i*.8),0))
	s.wall(Vector2(46.8,17.6),.5)
	s.seal(g,60.)
	# Firewood that somebody stacks again since he came back.
	when("calm",func():
		var l: Node3D = s.root(Vector2(44.6,7.6),1.5)
		for y in 3:
			for i in 5-y:
				s.put(l,Vector3(-1.+i*.46+y*.23,.24+y*.4,0),Vector3(.42,1.3,.42),["7a5a40","6a4e3a","84644a"][(i+y)%3],1,Vector3(PI*.5,0,0))
		s.wall(Vector2(44.6,7.6),1.)
		s.seal(l,70.))
	for word in ["+festa_oggi","+festa_vera"]:
		when(word,func():
			# Forty-two lights and a cake that leans to the left.
			var c: Node3D = s.root(Vector2(29.8,13.6),.3)
			s.put(c,Vector3(0,.75,0),Vector3(1.5,.08,.9),"8a6a4a")
			for q in [-1,1]:
				s.put(c,Vector3(q*.6,.37,0),Vector3(.09,.74,.7),"5a4438")
			for y in 3:
				s.put(c,Vector3(-.05*y,.9+y*.2,0),Vector3(.62-.14*y,.2,.62-.14*y),"f0dcc0" if y%2==0 else "c87a6a",1,Vector3(0,0,.06))
			for i in 21:
				s.put(c,Vector3(-3.+i*.3,2.7-.5*sin(i*PI/20.),1.4),Vector3(.1,.13,.1),"ffd890","sphere")
			for q in [-1,1]:
				s.put(c,Vector3(q*3.,1.35,1.4),Vector3(.09,2.7,.09),"5a4438")
			s.light(c,Vector3(0,2.,1.),Color("ffd08a"),1.5,7.)
			s.wall(Vector2(29.8,13.6),.7)
			s.seal(c,80.))

func bank():
	# The gate with its little bell, on the side of the bridge.
	var g: Node3D = s.root(Vector2(-19.4,50.4),PI*.5)
	for q in [-1,1]:
		s.put(g,Vector3(q*1.9,1.6,0),Vector3(.26,3.3,.26),"5a4438")
		s.wall(Vector2(-19.4,50.4-q*1.9),.3)
	s.put(g,Vector3(0,3.2,0),Vector3(4.6,.26,.3),"5a4438")
	s.put(g,Vector3(0,3.75,0),Vector3(4.,.8,.12),"3a4a44")
	words(g,Vector3(0,3.78,0),"BANCO DEI PEGNI",62,"f0dca8")
	s.put(g,Vector3(1.3,2.8,.1),Vector3(.24,.28,.24),"d7ac62",.5)
	s.seal(g,130.)
	# The counter, the scales, the first receipt in its frame.
	var c: Node3D = s.root(Vector2(-28.,55.),PI)
	s.put(c,Vector3(0,.6,0),Vector3(4.6,1.2,.9),"5a3a2c")
	s.put(c,Vector3(0,1.24,0),Vector3(4.9,.1,1.1),"7a5a40")
	for q in [-1,1]:
		s.put(c,Vector3(q*2.2,1.5,-.9),Vector3(.14,3.,.14),"4a3830")
	s.put(c,Vector3(0,3.,-.5),Vector3(5.2,.08,2.4),"3a5a50","box",Vector3(.14,0,0))
	s.put(c,Vector3(-1.2,1.75,0),Vector3(.07,.95,.07),"d7ac62")
	s.put(c,Vector3(-1.2,2.2,0),Vector3(1.1,.05,.05),"d7ac62","box",Vector3(0,0,.16))
	for q in [-1,1]:
		s.put(c,Vector3(-1.2+q*.52,1.85+q*.09,0),Vector3(.36,.05,.36),"d7ac62",1)
	s.put(c,Vector3(1.,1.36,.1),Vector3(.9,.12,.6),"efe6d0")
	s.fence(c,Vector3(-1.9,0,0),Vector3(1.9,0,0),.7)
	s.seal(c,110.)
	when("-uno",func():
		var r: Node3D = s.root(Vector2(-28.,55.),PI)
		s.put(r,Vector3(0,2.35,-.85),Vector3(.7,.5,.05),"d7ac62")
		s.put(r,Vector3(0,2.35,-.82),Vector3(.56,.36,.05),"efe6d0")
		words(r,Vector3(0,2.35,-.8),"N. 1",30)
		s.seal(r,60.))
	# Shelves of jars: a laugh, a door, a dog that knows somebody.
	for spec in [[Vector2(-38.6,53.4),1.2],[Vector2(-24.6,59.),PI],[Vector2(-39.,46.6),1.9]]:
		var r: Node3D = s.root(spec[0],spec[1])
		for q in [-1,1]:
			s.put(r,Vector3(q*1.3,1.1,0),Vector3(.1,2.2,.5),"4a3830")
		for y in 3:
			s.put(r,Vector3(0,.4+y*.72,0),Vector3(2.7,.08,.5),"5a4438")
			for i in 7:
				if (i*3+y*5)%8:
					jar(r,Vector3(-1.08+i*.36,.6+y*.72,.04*sin(i*3.)),i+y,.22)
		dusk(r,Vector3(0,1.6,.8),1.1,5.,"a0e0d0")
		s.wall(spec[0],1.1)
		s.seal(r,80.)
	for p in [Vector2(-22.6,45.),Vector2(-37.6,48.6),Vector2(-22.4,53.4)]:
		lantern(p,"a8e8d0")
	when("built",func():
		var r: Node3D = s.root(Vector2(-24.4,51.6),1.2)
		s.put(r,Vector3(0,1.3,0),Vector3(2.4,.8,.08),"7a5c44")
		s.put(r,Vector3(0,.6,0),Vector3(.14,1.2,.14),"5a4438")
		words(r,Vector3(0,1.3,0),"SI RESTITUISCE\nE BASTA",46,"f0e0c0")
		s.wall(Vector2(-24.4,51.6),.6)
		s.seal(r,80.))

func north():
	# The chimney of the house where Ser Cauto was born.
	var h: Node3D = s.root(Vector2(22.6,-18.8),PI)
	s.put(h,Vector3(0,1.6,0),Vector3(1.6,3.2,1.),"676379")
	s.put(h,Vector3(0,3.8,0),Vector3(1.,1.6,.8),"544850")
	s.put(h,Vector3(0,.6,.46),Vector3(.9,.9,.16),"1c1614")
	for q in [-1,1]:
		s.put(h,Vector3(q*1.6,.3,.1),Vector3(1.6,.6,.5),"6b6878","stone")
	s.fence(h,Vector3(-1.4,0,0),Vector3(1.4,0,0),.6)
	s.seal(h,110.)
	# A doorstep, worn in the middle, and a mat.
	var d: Node3D = s.root(Vector2(22.6,-25.4))
	s.put(d,Vector3(0,.08,0),Vector3(2.4,.2,.9),"8d8279")
	s.put(d,Vector3(0,.2,.1),Vector3(1.2,.04,.6),"8a6a4a")
	s.seal(d,90.)
	when("+casa_ricordata",func():
		var r: Node3D = s.root(Vector2(22.6,-25.7))
		for q in [-1,1]:
			s.put(r,Vector3(q*.75,1.25,0),Vector3(.2,2.5,.24),"4a3830")
			s.wall(Vector2(22.6+q*.75,-25.7),.2)
		s.put(r,Vector3(0,2.55,0),Vector3(1.9,.24,.3),"4a3830")
		s.put(r,Vector3(0,1.2,0),Vector3(1.3,2.3,.12),"6a8a7a")
		s.put(r,Vector3(.45,1.2,.1),Vector3(.1,.1,.1),"d7ac62")
		s.put(r,Vector3(1.2,1.9,.1),Vector3(.24,.34,.24),"ffcb78")
		s.light(r,Vector3(1.2,1.9,.5),Color("ffb060"),1.8,8.)
		s.seal(r,130.))
	# A washing line that holds only the wind.
	var l: Node3D = s.root(Vector2(17.6,-30.),.1)
	for q in [-1,1]:
		s.put(l,Vector3(q*1.6,.95,0),Vector3(.1,1.9,.1),"5a4438")
	s.put(l,Vector3(0,1.8,0),Vector3(3.2,.02,.02),"d8d0b8")
	s.put(l,Vector3(.3,1.78,0),Vector3(.05,.16,.06),"c8a878")
	s.seal(l,60.)
	# The heights of who grew up here.
	var w: Node3D = s.root(Vector2(27.2,-30.),-.8)
	s.put(w,Vector3(0,.8,0),Vector3(2.4,1.6,.45),"6b6878","stone")
	for i in 7:
		s.put(w,Vector3(-.8+i*.26,.5+i*.13,.25),Vector3(.18,.025,.03),"efe6d0")
	s.wall(Vector2(27.2,-30.),1.)
	s.seal(w,70.)

func signs():
	# The mulberry of a birth.
	var m: Node3D = s.root(Vector2(56.8,-4.4),.4)
	s.put(m,Vector3(0,1.4,0),Vector3(.4,2.8,.4),"5a4638",.7)
	for i in 5:
		s.put(m,Vector3(sin(i*1.3)*1.,3.1+.25*(i%3),cos(i*1.3)*1.),Vector3(1.9,1.4,1.9),["4f7a4a","5f8a50"][i%2],"sphere")
	s.put(m,Vector3(0,1.5,.3),Vector3(.4,.26,.04),"e4d8bc")
	s.wall(Vector2(56.8,-4.4),.5)
	s.seal(m,130.)
	var c: Node3D = s.root(Vector2(53.,-27.4),.3)
	for q in [-1,1]:
		s.put(c,Vector3(q*.5,.7,0),Vector3(.1,1.5,.1),"5a4438")
	s.put(c,Vector3(0,1.4,0),Vector3(1.3,.1,.1),"5a4438")
	s.put(c,Vector3(0,1.05,0),Vector3(.4,.5,.4),"b8924a",.55)
	s.wall(Vector2(53.,-27.4),.5)
	s.seal(c,60.)
	var b: Node3D = s.root(Vector2(58.8,-8.6),-.9)
	s.put(b,Vector3(0,.75,0),Vector3(1.,1.7,.45),"6c7078","stone")
	words(b,Vector3(0,.95,.24),"DI QUA: BORGO\nDI LÀ: SI VEDRÀ",22,"e8e4dc")
	s.wall(Vector2(58.8,-8.6),.6)
	s.seal(b,60.)
