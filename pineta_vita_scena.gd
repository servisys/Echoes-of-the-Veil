extends "res://contrada_scena.gd"

# What life adds to the old pinewood: Goccialenta where the tracks meet, vats
# of resin over the embers, drops of amber hung to catch the light, three saws
# as tall as doors, and the nursery that takes their place.
const HOUSES := [[Vector2(-91,13),1.57],[Vector2(-87.6,22.6),2.41],[Vector2(-77.6,24.2),-3.02],[Vector2(-68.4,20.6),-2.19],[Vector2(-67,12),-1.49]]

func herb(p: Vector2) -> Node3D:
	return bloom(p,"5a7a4a","f0c860")

func make(life):
	for p in life.FORT.stores:
		s.wall(p,1.7)
		store(saw(p,false),saw(p,true))
	village()
	mill()
	signs()
	when("@carro",func():
		props["carro"] = cart("b08a58"))

# A frame, a blade that goes up and down, a trunk half eaten. Its rings show.
func saw(p: Vector2,broken: bool) -> Node3D:
	var r: Node3D = s.root(p,p.x*.4)
	for q in [-1,1]:
		s.put(r,Vector3(q*1.,1.7,0),Vector3(.24,3.6,.3),"4a3a30")
	s.put(r,Vector3(0,3.4,0),Vector3(2.5,.26,.34),"4a3a30")
	s.put(r,Vector3(0,.5,0),Vector3(1.7,.2,3.4),"5a4838")
	if broken:
		s.put(r,Vector3(.1,2.75,0),Vector3(.12,1.,.5),"8a8f98","box",Vector3(0,0,.12))
		s.put(r,Vector3(.7,.7,.9),Vector3(.12,.5,1.6),"8a8f98","box",Vector3(.2,.5,1.1))
		s.put(r,Vector3(0,.85,-.4),Vector3(1.,1.9,1.),"6a4c38",1,Vector3(PI*.5,0,0))
	else:
		s.put(r,Vector3(0,2.,0),Vector3(.07,2.6,.5),"c8ced6")
		for i in 9:
			s.put(r,Vector3(0,.95+i*.26,.29),Vector3(.06,.13,.13),"e4e8ee","box",Vector3(PI*.25,0,0))
		s.put(r,Vector3(0,1.05,-.2),Vector3(1.05,3.3,1.05),"6a4c38",1,Vector3(PI*.5,0,0))
	for i in 4:
		s.put(r,Vector3(0,(.85 if broken else 1.05),(.56 if broken else 1.46)+i*.012),Vector3(.96-i*.22,.03,.96-i*.22),["d8b070","a87c48"][i%2],1,Vector3(PI*.5,0,0))
	s.put(r,Vector3(1.3,.2,.6),Vector3(1.6,.5,1.6),"d8b878","stone")
	s.put(r,Vector3(-1.2,.14,-.7),Vector3(1.2,.36,1.4),"c8a868","stone")
	s.seal(r,130.)
	return r

func drop(r: Node3D,p: Vector3,size:=.12):
	s.put(r,p,Vector3(size,size*1.35,size),"f0a838","sphere")

func young(p: Vector2,size: float,tint:="4f7a4a") -> Node3D:
	var r: Node3D = s.root(p,p.x)
	s.put(r,Vector3(0,size*.5,0),Vector3(.12,1.,.12)*size,"6a5040",.8)
	for i in 4:
		s.put(r,Vector3(0,(.55+i*.34)*size,0),Vector3(1.1-i*.24,.5,1.1-i*.24)*size,tint,.05)
	s.seal(r,110.)
	return r

func village():
	for one in HOUSES:
		s.cottage(one[0],one[1])
	for p in [Vector2(-83.4,5.4),Vector2(-71.8,5.6),Vector2(-88.6,16.8),Vector2(-73.8,20.8)]:
		lantern(p,"ffc27a")
	# The pot of pine nuts, always on.
	var f: Node3D = s.root(Vector2(-78.4,15.4))
	Hearth.bed(land,f,Vector3(0,.04,0),.5,1.2)
	for i in 3:
		var a := i*TAU/3.
		s.put(f,Vector3(sin(a)*.45,1.05,cos(a)*.45),Vector3(.07,2.3,.07),"3a2f2a","box",Vector3(-.4*cos(a),0,.4*sin(a)))
	s.put(f,Vector3(0,.95,0),Vector3(.78,.6,.78),"26222a","sphere")
	s.light(f,Vector3(0,1.4,0),Color("ff9a58"),1.6,8.)
	s.wall(Vector2(-78.4,15.4),.8)
	s.seal(f,90.)
	var t: Node3D = s.root(Vector2(-74.4,15.),.9)
	s.put(t,Vector3(0,.78,0),Vector3(2.6,.1,1.),"8a6a4a")
	for q in [-1,1]:
		s.put(t,Vector3(q*1.05,.4,0),Vector3(.12,.8,.8),"5a4438")
	for i in 5:
		s.put(t,Vector3(-1.+i*.5,.87,.25*(1 if i%2 else -1)),Vector3(.26,.07,.26),"d8c8b0",1)
	s.wall(Vector2(-74.4,15.),1.1)
	s.seal(t,70.)
	# Three vats of resin on their embers.
	for i in 3:
		var p := Vector2(-86.6+i*1.5,8.4-.35*(i%2))
		var v: Node3D = s.root(p)
		s.put(v,Vector3(0,.62,0),Vector3(1.1,.8,1.1),"4a3a34",.85)
		s.put(v,Vector3(0,1.02,0),Vector3(.98,.16,.98),"f0a030","sphere")
		for k in 3:
			s.put(v,Vector3(sin(k*2.1)*.35,.12,cos(k*2.1)*.35),Vector3(.24,.26,.24),"6a6478")
		s.put(v,Vector3(0,.1,0),Vector3(.5,.1,.5),"e0602a","sphere")
		s.put(v,Vector3(.5,1.3,0),Vector3(.05,1.1,.05),"8a6a4a","box",Vector3(0,0,-.35))
		s.wall(p,.7)
		s.seal(v,70.)
	# The drops, on threads: each keeps something, mostly flies.
	var g: Node3D = s.root(Vector2(-81.2,22.4),.1)
	for q in [-1,1]:
		s.put(g,Vector3(q*1.2,1.2,0),Vector3(.1,2.4,.1),"5a4438")
	s.put(g,Vector3(0,2.35,0),Vector3(2.7,.1,.1),"5a4438")
	for i in 11:
		var low := .45+.35*absf(sin(i*1.7))
		s.put(g,Vector3(-1.05+i*.21,2.3-low*.5,0),Vector3(.012,low,.012),"c8b890")
		drop(g,Vector3(-1.05+i*.21,2.22-low,0),.11+.05*(i%3))
	dusk(g,Vector3(0,1.5,.4),1.3,5.,"ffb040")
	s.wall(Vector2(-81.2,22.4),1.)
	s.seal(g,80.)
	# The post of the woodpecker, all holes; the tally hangs beside it.
	var w: Node3D = s.root(Vector2(-89.8,6.2),.8)
	s.put(w,Vector3(0,1.7,0),Vector3(.46,3.5,.46),"7a6450",.85)
	for i in 9:
		s.put(w,Vector3(sin(i*1.9)*.2,.8+i*.3,cos(i*1.9)*.2),Vector3(.1,.13,.1),"2a2220","sphere")
	s.put(w,Vector3(.16,3.05,.2),Vector3(.14,.3,.14),"26262c","sphere",Vector3(-.3,0,0))
	s.put(w,Vector3(.16,3.24,.24),Vector3(.13,.13,.15),"c03a30","sphere")
	s.put(w,Vector3(.16,3.24,.08),Vector3(.03,.03,.16),"d8d0c0")
	s.wall(Vector2(-89.8,6.2),.45)
	s.seal(w,80.)
	# Tonics, nuts, advice.
	var b: Node3D = s.root(Vector2(-73.2,6.4),-.4)
	s.put(b,Vector3(0,.85,0),Vector3(2.2,.1,.95),"8a6a4a")
	for q in [-1,1]:
		s.put(b,Vector3(q*1.,1.2,-.4),Vector3(.1,2.4,.1),"5a4038")
		s.put(b,Vector3(q*.85,.42,0),Vector3(.1,.84,.75),"5a4038")
	s.put(b,Vector3(0,2.35,-.1),Vector3(2.5,.07,1.4),"6a7a3a","box",Vector3(.2,0,0))
	for i in 6:
		s.put(b,Vector3(-.8+i*.32,1.02,-.1+.2*(i%2)),Vector3(.14,.24,.14),["d89a38","7a9a4a","8a5a34"][i%3],.7)
	s.wall(Vector2(-73.2,6.4),1.)
	s.seal(b,70.)
	# Firewood, and the stool nobody should sit on.
	var l: Node3D = s.root(Vector2(-68.4,8.4),1.5)
	for y in 3:
		for i in 5-y:
			s.put(l,Vector3(-1.+i*.46+y*.23,.24+y*.4,0),Vector3(.42,1.3,.42),["7a5a40","6a4e3a","84644a"][(i+y)%3],1,Vector3(PI*.5,0,0))
	s.put(l,Vector3(.6,.34,1.5),Vector3(.5,.08,.5),"d8b070",1)
	for k in 3:
		s.put(l,Vector3(.6+sin(k*2.1)*.16,.16,1.5+cos(k*2.1)*.16),Vector3(.06,.34,.06),"c8a060")
	s.wall(Vector2(-68.4,8.4),1.)
	s.seal(l,70.)
	when("+abele_sa",func():
		# He eats here, standing, his feet in the ground.
		var a: Node3D = s.root(Vector2(-83.6,12.6))
		s.put(a,Vector3(0,.05,0),Vector3(1.1,.14,1.1),"4a3426","stone")
		for i in 5:
			s.put(a,Vector3(sin(i*1.3)*.5,.2,cos(i*1.3)*.5),Vector3(.05,.3,.05),"6a9a4a")
		s.seal(a,50.))
	when("+minuto_vissuto",func():
		# It rained here for a minute: the puddle never dried.
		var a: Node3D = s.root(Vector2(-79.8,18.6))
		s.put(a,Vector3(0,.03,0),Vector3(1.6,.02,1.2),"6a90a8",1)
		s.seal(a,50.))

func mill():
	for word in ["held","again"]:
		when(word,func():
			var f: Node3D = s.root(Vector2(-41.4,-11.6))
			Hearth.bed(land,f,Vector3(0,.04,0),.55,1.5)
			s.light(f,Vector3(0,1.4,0),Color("ff9a58"),1.9,9.)
			s.seal(f,80.)
			# Furniture for sale, each with its years on a tag.
			var r: Node3D = s.root(Vector2(-50.4,-9.8),.5)
			s.put(r,Vector3(0,.5,0),Vector3(1.3,.12,2.2),"d8b070")
			s.put(r,Vector3(0,.95,-1.05),Vector3(1.3,1.,.1),"c8a060")
			for q in [-1,1]:
				for z in [-.95,.95]:
					s.put(r,Vector3(q*.55,.25,z),Vector3(.12,.5,.12),"c8a060")
			s.put(r,Vector3(1.7,.6,.3),Vector3(.6,.08,.6),"d8b070")
			s.put(r,Vector3(1.7,1.,.03),Vector3(.6,.8,.07),"d8b070")
			for q in [-1,1]:
				s.put(r,Vector3(1.7+q*.24,.3,.3),Vector3(.07,.6,.5),"c8a060")
			words(r,Vector3(0,1.1,-.95),"10 ANNI",40)
			words(r,Vector3(1.7,1.1,.1),"50 ANNI",24)
			s.wall(Vector2(-50.4,-9.8),1.2)
			s.seal(r,80.))
	when("+pino_cresciuto",func():
		# Three hundred years in one minute.
		var r: Node3D = s.root(Vector2(-55.4,-14.6))
		s.put(r,Vector3(0,5.,0),Vector3(1.3,10.,1.3),"6a4c38",.6)
		for i in 7:
			s.put(r,Vector3(0,5.+i*1.35,0),Vector3(7.4-i*.95,2.3,7.4-i*.95),["3f6a44","4a7a4a"][i%2],.05)
		for i in 6:
			s.put(r,Vector3(sin(i)*1.,.3,cos(i)*1.),Vector3(.5,.5,1.7),"5a4030","sphere",Vector3(.2,i,0))
		s.wall(Vector2(-55.4,-14.6),1.1)
		s.seal(r,190.))
	when("built",func():
		for i in 11:
			var p := Vector2(-49.6+(i%4)*3.6,-20.6+(i/4)*3.5)
			var r := young(p,.55+.13*(i*5%4),["4f7a4a","5f8a50","476a44"][i%3])
			s.put(r,Vector3(.35,.25,.3),Vector3(.24,.18,.03),"e4d8bc")
		var w: Node3D = s.root(Vector2(-52.2,-8.6),.4)
		s.put(w,Vector3(0,1.4,0),Vector3(2.8,.8,.08),"8a6a4a")
		for q in [-1,1]:
			s.put(w,Vector3(q*1.2,.85,0),Vector3(.12,1.9,.12),"5a4438")
		words(w,Vector3(0,1.4,0),"VIVAIO\nUN PINO A TESTA",44)
		s.wall(Vector2(-52.2,-8.6),1.)
		s.seal(w,80.))

func signs():
	# Hollow trunks: short, middling, tall.
	for spec in [[Vector2(-98.8,19.),3.2],[Vector2(-104.8,11.6),2.1],[Vector2(-112.8,15.),1.1]]:
		var r: Node3D = s.root(spec[0],spec[0].x)
		s.put(r,Vector3(0,spec[1]*.5,0),Vector3(1.,spec[1],1.),"5a4638",.9)
		s.put(r,Vector3(0,spec[1]+.01,0),Vector3(.7,.04,.7),"1e1816",1)
		s.put(r,Vector3(0,spec[1]*.55,.46),Vector3(.3,.4,.12),"1e1816","sphere")
		s.wall(spec[0],.6)
		s.seal(r,90.)
	# A hole where a pine stood until last winter.
	var h: Node3D = s.root(Vector2(-84.6,-10.2))
	s.put(h,Vector3(0,.06,0),Vector3(2.,.05,2.),"1c1614",1)
	for i in 9:
		var a := i*TAU/9.
		s.put(h,Vector3(sin(a)*1.15,.14,cos(a)*1.15),Vector3(.6,.34,.5),"4a382c","stone",Vector3(0,i,0))
	s.seal(h,70.)
	# A coat on a branch, for whoever is cold.
	var c: Node3D = s.root(Vector2(-67.2,-15.2),.5)
	s.put(c,Vector3(0,1.2,0),Vector3(.2,2.4,.2),"5a4638",.8)
	s.put(c,Vector3(.3,2.,0),Vector3(.7,.08,.08),"5a4638")
	when("-abele_sa -abele_tace",func():
		var k: Node3D = s.root(Vector2(-67.2,-15.2),.5)
		s.put(k,Vector3(.45,1.45,0),Vector3(.6,.95,.14),"5a6a80")
		s.seal(k,60.))
	s.wall(Vector2(-67.2,-15.2),.3)
	s.seal(c,70.)
	# The swing.
	var w: Node3D = s.root(Vector2(-70.4,-13.2),.3)
	for q in [-1,1]:
		s.put(w,Vector3(q*1.1,1.5,0),Vector3(.22,3.1,.22),"5a4434",.8)
		s.put(w,Vector3(q*.32,1.7,.1),Vector3(.03,2.3,.03),"b8a47a")
	s.put(w,Vector3(0,2.95,0),Vector3(2.8,.18,.18),"5a4434")
	s.put(w,Vector3(0,.55,.1),Vector3(.8,.07,.3),"a07a50")
	s.wall(Vector2(-70.4,-13.4),.6)
	s.seal(w,70.)
