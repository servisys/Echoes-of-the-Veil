extends "res://contrada_scena.gd"

# What life adds to the ash lands: bellows and masks at the foundry, bells
# again when it is free, roofs and lights in the village of glass.
const OLD := Vector2(-112,-92)

func herb(p: Vector2) -> Node3D:
	return bloom(p,"5a5450","ff9a5a")

func bellows(p: Vector2,turn: float,torn: bool) -> Node3D:
	var r: Node3D = s.root(p,turn)
	s.put(r,Vector3(0,.35,0),Vector3(1.5,.16,2.3),"664638")
	for i in 4:
		var k := i*(.09 if torn else .24)
		s.put(r,Vector3(0,.5+k,-.1),Vector3(1.3-.06*i,.14,2.-.1*i),"4a3230" if i%2 else "5a3a34","box",Vector3(.3 if torn else .1,0,.2*sin(i*2.) if torn else 0.))
	s.put(r,Vector3(0,.75 if torn else 1.5,-.1),Vector3(1.4,.12,2.1),"795641","box",Vector3(.3 if torn else .12,0,.12 if torn else 0.))
	s.put(r,Vector3(0,.5,1.5),Vector3(.3,.3,.9),"3a3036",.7,Vector3(PI*.5,0,0))
	s.seal(r,80.)
	return r

func bell(r: Node3D,p: Vector3,size: float,tint:="8c5422"):
	for k in 4:
		s.put(r,p+Vector3(0,k*.32*size,0),Vector3([1.3,1.05,.92,.7][k],.34,[1.3,1.05,.92,.7][k])*size,tint,[.84,.88,.82,.5][k])

func mask(r: Node3D,p: Vector3,turn: float):
	s.put(r,p,Vector3(.42,.56,.2),"a8763a","sphere",Vector3(0,turn,0))
	for q in [-1,1]:
		s.put(r,p+Vector3(q*.09,.06,.09).rotated(Vector3.UP,turn),Vector3(.1,.05,.05),"120b09","box",Vector3(0,turn,0))

func make(life):
	foundry(life)
	village()
	signs()
	when("@convoglio",func(): props["carro"] = cart("8c5422"))

func foundry(life):
	for i in 3:
		var p: Vector2 = life.FORT.stores[i]
		var turn := atan2(OLD.x-3.6-p.x,OLD.y-4.6-p.y)
		s.wall(p,1.1)
		store(bellows(p,turn,false),bellows(p,turn,true))
	when("held",func():
		# Masks on their racks, still warm.
		for spec in [[Vector2(-107.6,-79.6),.3],[Vector2(-119.8,-93.2),1.3]]:
			var r: Node3D = s.root(spec[0],spec[1])
			for q in [-1,1]:
				s.put(r,Vector3(q*1.3,.9,0),Vector3(.12,1.9,.12),"342730")
			for y in [.9,1.6]:
				s.put(r,Vector3(0,y,0),Vector3(2.8,.08,.1),"342730")
				for i in 4:
					mask(r,Vector3(-1.+i*.66,y-.22,.1),0.)
			s.seal(r,60.)
		var flag: Node3D = s.root(Vector2(-103.,-79.8))
		s.put(flag,Vector3(0,2.2,0),Vector3(.12,4.4,.12),"342730")
		s.put(flag,Vector3(.7,3.5,0),Vector3(1.3,1.4,.05),"2a2226")
		mask(flag,Vector3(.7,3.55,.08),0.)
		s.seal(flag,110.)
		s.light(flag,Vector3(0,1.4,.6),Color("ff7a30"),1.6,7.))
	when("again",func():
		var r: Node3D = s.root(Vector2(-108.4,-81.4))
		Hearth.bed(land,r,Vector3(0,.04,0),.9,2.2)
		s.light(r,Vector3(0,1.4,0),Color("ff5a24"),2.6,10.)
		s.seal(r,90.)
		plume(r,Vector3(0,1.4,0),"1c1614",1.6))
	when("built",func():
		# Bells again: three hang from a beam, the smallest is Lucetta's.
		var r: Node3D = s.root(Vector2(-108.,-79.8),.2)
		for q in [-1,1]:
			s.put(r,Vector3(q*2.3,1.5,0),Vector3(.22,3.1,.22),"795641","box",Vector3(0,0,q*.08))
		s.put(r,Vector3(0,3.,0),Vector3(5.2,.24,.24),"795641")
		for i in 3:
			bell(r,Vector3(-1.5+i*1.5,1.5+.12*i,0),1.-.2*i,"b07a34")
			s.put(r,Vector3(-1.5+i*1.5,2.8,0),Vector3(.06,.5,.06),"64504a")
		s.seal(r,110.)
		s.barrel_stack(Vector2(-119.6,-92.8),.6)
		var banner: Node3D = s.root(Vector2(-103.,-79.8))
		s.put(banner,Vector3(0,2.,0),Vector3(.1,4.,.1),"795641")
		s.put(banner,Vector3(.6,3.2,0),Vector3(1.1,1.2,.05),"c08030")
		s.seal(banner,100.)
		dusk(banner,Vector3(0,2.,.5)))
	# The last whole bell, waiting for its clapper.
	when("held",func():
		var r: Node3D = s.root(Vector2(-104.4,-91.2),.4)
		for q in [-1,1]:
			s.put(r,Vector3(q*1.,1.1,0),Vector3(.16,2.3,.16),"342730","box",Vector3(0,0,q*.1))
		s.put(r,Vector3(0,2.2,0),Vector3(2.4,.18,.18),"342730")
		bell(r,Vector3(0,.95,0),.8)
		s.seal(r,70.))

func village():
	for p in [Vector2(202.6,-96.8),Vector2(216.4,-95.8),Vector2(222.4,-101.8),Vector2(207.8,-106.6)]:
		lantern(p)
	# Amos's oven, and Orso's stall.
	var oven: Node3D = s.root(Vector2(219.6,-101.4),-1.2)
	s.put(oven,Vector3(0,.5,0),Vector3(1.7,1.,1.5),"676379")
	s.put(oven,Vector3(0,1.2,0),Vector3(1.6,1.2,1.5),"74676a","sphere")
	s.put(oven,Vector3(0,1.05,.68),Vector3(.6,.45,.2),"120b09")
	Hearth.coals(oven,Vector3(0,.95,.66),.24)
	s.wall(Vector2(219.6,-101.4),1.)
	s.seal(oven,80.)
	dusk(oven,Vector3(0,1.3,1.2),1.6,5.)
	var stall: Node3D = s.root(Vector2(220.2,-97.8),1.4)
	s.put(stall,Vector3(0,.85,0),Vector3(2.4,.1,1.),"795641")
	for q in [-1,1]:
		s.put(stall,Vector3(q*1.1,1.2,-.4),Vector3(.1,2.4,.1),"493137")
		s.put(stall,Vector3(q*1.,.42,0),Vector3(.1,.84,.8),"493137")
	s.put(stall,Vector3(0,2.35,-.1),Vector3(2.7,.07,1.5),"8a5a3a","box",Vector3(.2,0,0))
	for i in 5:
		s.put(stall,Vector3(-.9+i*.45,1.,.1*sin(i*2.)),Vector3(.26,.24,.26),["8c5422","5a5868","64504a"][i%3],"box" if i%2 else 1,Vector3(0,i,0))
	s.wall(Vector2(220.2,-97.8),1.)
	s.seal(stall,70.)
	# Roofs again, once there are hands for them; the black walls go.
	var ruins: Array = s.cenere.houses
	for i in ruins.size():
		if ruins[i][2]:
			shown.append([ruins[i][3],"!built"])
			when("built",func(): s.cottage(ruins[i][0],ruins[i][1]))
	# Names on the doors, or none.
	when("+nomi_scritti",func():
		for spec in [[Vector2(206.4,-103.9),"BASTIA",.5],[Vector2(214.,-106.9),"ROSA E PIN",-.2],[Vector2(209.2,-96.7),"NOVE",PI-.2]]:
			var r: Node3D = s.root(spec[0],spec[2])
			s.put(r,Vector3(0,1.3,0),Vector3(1.1,.5,.06),"9e8170")
			words(r,Vector3(0,1.3,0),spec[1])
			s.seal(r,40.))
	when("+campana_nuova",func():
		var r: Node3D = s.root(Vector2(213.8,-103.4))
		s.put(r,Vector3(-.8,1.4,0),Vector3(.16,2.8,.16),"795641")
		s.put(r,Vector3(0,2.7,0),Vector3(1.8,.14,.14),"795641")
		bell(r,Vector3(.3,1.8,0),.5,"c08a3a")
		s.seal(r,70.))
	when("+lucetta_salva",func():
		var r: Node3D = s.root(Vector2(210.6,-97.4))
		for i in 6:
			s.put(r,Vector3(sin(i*1.9)*.5*i*.3,.06,cos(i*1.9)*.5*i*.3),Vector3(.1,.08,.1),"d8c8a0","sphere")
		s.seal(r,30.))

func signs():
	# The face given back to the king, or the ash on it.
	when("+volto_dato",func():
		var r: Node3D = s.root(Vector2(295.,-126.4),.3)
		s.put(r,Vector3(0,3.4,1.9),Vector3(.5,.9,.5),"8d8279","sphere")
		for q in [-1,1]:
			s.put(r,Vector3(q*.6,3.8,1.6),Vector3(.5,.18,.4),"2a262e","sphere")
		s.put(r,Vector3(0,2.7,2.2),Vector3(.9,.16,.4),"3a3036","sphere")
		dusk(r,Vector3(0,3.8,3.),1.4,7.,"ffd8a0")
		s.seal(r,110.))
	when("+volto_sepolto",func():
		var r: Node3D = s.root(Vector2(296.4,-126.8))
		for i in 4:
			s.put(r,Vector3(sin(i*1.7)*1.2,1.7+.3*i,cos(i*1.7)),Vector3(4.2-.6*i,2.6,3.8-.5*i),"5a5450","sphere")
		s.seal(r,130.))
	# The hollow where Mother Soot keeps her young.
	var den: Node3D = s.root(Vector2(-266.,-106.),-.4)
	for spec in [[Vector3(-1.6,.7,-1.),Vector3(2.4,2.,2.2)],[Vector3(1.6,.6,-1.),Vector3(2.2,1.8,2.2)],[Vector3(0,1.6,-1.5),Vector3(4.,1.2,2.4)]]:
		s.put(den,spec[0],spec[1],"3a3536","stone",Vector3(.1,spec[0].x,.05))
	s.put(den,Vector3(0,.6,-.8),Vector3(1.4,1.1,.8),"0d0a0a","stone")
	s.wall(Vector2(-266.,-107.),1.8)
	s.seal(den,90.)
	when("@pellegrina",func():
		var r: Node3D = s.root(Vector2(39.6,-77.4))
		s.put(r,Vector3(0,.3,0),Vector3(.7,.6,.5),"64504a")
		s.light(r,Vector3(0,1.2,0),Color("ffcf90"),1.6,6.)
		s.seal(r,60.))
