extends "res://contrada_scena.gd"

# What life adds to the salt lands: mills and sacks at the white heaps, honest
# salt when they are free, fire, doors and nets in the hamlet, two fingers of
# sea for whoever asked for it.

func herb(p: Vector2) -> Node3D:
	return bloom(p,"8a9a90","f4f0ff")

func mill(p: Vector2,broken: bool) -> Node3D:
	var r: Node3D = s.root(p,p.x)
	s.put(r,Vector3(0,.35,0),Vector3(2.,.7,2.),"676379",.95)
	if broken:
		for q in [-1,1]:
			s.put(r,Vector3(q*.75,.85,q*.2),Vector3(1.5,.32,1.5),"8d8279",.92,Vector3(.2*q,q,.35*q))
		s.put(r,Vector3(.6,.5,1.2),Vector3(.14,.14,2.4),"5a4a48","box",Vector3(.2,.6,0))
	else:
		s.put(r,Vector3(0,.9,0),Vector3(1.7,.42,1.7),"8d8279",.96)
		s.put(r,Vector3(0,1.6,0),Vector3(.16,1.4,.16),"493137")
		s.put(r,Vector3(0,1.3,0),Vector3(4.2,.13,.13),"5a4a48")
	s.put(r,Vector3(.9,.2,.9),Vector3(1.5,.7,1.4),"e8e4dc","sphere")
	s.seal(r,90.)
	return r

func sacks(p: Vector2,turn: float,tint: String):
	s.joined(p,turn,func(j):
		for i in 6:
			j.blob("sack",Vector3(-.8+.8*(i%3),.3+.5*(i/3),.1*sin(i*3.)),Vector3(.7,.55,.9)))
	var r: Node3D = s.root(p,turn)
	s.put(r,Vector3(0,.95,0),Vector3(.9,.1,.6),tint,"sphere")
	s.seal(r,50.)

func make(life):
	for p in life.FORT.stores:
		s.wall(p,1.25)
		store(mill(p,false),mill(p,true))
	yard()
	hamlet()
	sea()

func yard():
	when("held",func():
		# Four of those who looked back, lying on a cart.
		var c: Node3D = cart("d8d4d0")
		c.position = s.spot(Vector2(-112.6,162.4))
		c.rotation.y = 1.9
		lying(c)
		var f: Node3D = s.root(Vector2(-121.4,173.4),.3)
		s.put(f,Vector3(0,2.3,0),Vector3(.12,4.6,.12),"342730")
		s.put(f,Vector3(.7,3.6,0),Vector3(1.3,1.5,.05),"6a2a2c")
		s.put(f,Vector3(.7,3.6,.05),Vector3(.7,.06,.04),"d8c8a0")
		for q in [-1,1]:
			s.put(f,Vector3(.7+q*.33,3.4,.05),Vector3(.22,.06,.04),"d8c8a0","sphere")
		s.seal(f,110.)
		sacks(Vector2(-114.6,164.6),.6,"f0ece4"))
	when("again",func():
		var f: Node3D = s.root(Vector2(-121.4,173.4),.3)
		s.put(f,Vector3(0,2.3,0),Vector3(.12,4.6,.12),"342730")
		s.put(f,Vector3(.7,3.6,0),Vector3(1.3,1.5,.05),"6a2a2c")
		s.seal(f,110.)
		sacks(Vector2(-114.6,164.6),.6,"f0ece4")
		var r: Node3D = s.root(Vector2(-116.4,166.))
		Hearth.bed(land,r,Vector3(0,.04,0),.7,1.8)
		s.light(r,Vector3(0,1.4,0),Color("ff8a48"),2.2,9.)
		s.seal(r,80.))
	when("built",func():
		# A roof for those who wake, a rake for whoever wants to work.
		var h: Node3D = s.root(Vector2(-121.6,173.2),.2)
		for q in [-1,1]:
			for z in [-1.2,1.2]:
				s.put(h,Vector3(q*1.7,1.2,z),Vector3(.18,2.4,.18),"795641")
		s.put(h,Vector3(0,2.5,0),Vector3(4.2,.1,3.2),"8a9ab0","box",Vector3(.12,0,0))
		for i in 3:
			s.put(h,Vector3(-1.1+i*1.1,.3,0),Vector3(.8,.25,1.9),"9e8170")
		s.seal(h,100.)
		dusk(h,Vector3(0,1.9,.9))
		sacks(Vector2(-114.6,164.6),.6,"c8d8e8")
		var r: Node3D = s.root(Vector2(-113.6,166.4),.4)
		s.put(r,Vector3(0,1.1,0),Vector3(2.4,.1,.12),"795641")
		for q in [-1,1]:
			s.put(r,Vector3(q*1.1,.55,0),Vector3(.12,1.2,.12),"795641")
			s.put(r,Vector3(q*.4,1.05,.3),Vector3(.06,2.3,.06),"b8a47a",1,Vector3(-.28,0,.05*q))
		s.seal(r,60.))
	when("@carro",func():
		props["carro"] = cart("d8d4d0")
		lying(props["carro"]))

func lying(c: Node3D):
	for i in 3:
		s.put(c,Vector3(-.5+i*.5,1.6,.1*i),Vector3(.42,.36,1.5),"e8e4dc","sphere",Vector3(0,.1*i,0))
		s.put(c,Vector3(-.5+i*.5,1.66,-.9+.1*i),Vector3(.3,.3,.32),"e8e4dc","sphere")
	s.seal(c,90.)

func hamlet():
	s.campfire(Vector2(-233.2,167.4),.5)
	for p in [Vector2(-225.4,167.),Vector2(-238.2,162.),Vector2(-229.,174.4),Vector2(-243.,168.6)]:
		lantern(p,"ffd090")
	# Nets on a rail, mended every day.
	s.net(Vector2(-238.4,171.),1.)
	var stall: Node3D = s.root(Vector2(-225.4,169.8),1.7)
	s.put(stall,Vector3(0,.85,0),Vector3(2.3,.1,1.),"8a7a6a")
	for q in [-1,1]:
		s.put(stall,Vector3(q*1.05,1.2,-.4),Vector3(.1,2.4,.1),"5a4a48")
		s.put(stall,Vector3(q*.9,.42,0),Vector3(.1,.84,.8),"5a4a48")
	s.put(stall,Vector3(0,2.35,-.1),Vector3(2.6,.07,1.5),"6f8fa0","box",Vector3(.2,0,0))
	# His own scales, small and honest.
	s.put(stall,Vector3(0,1.3,0),Vector3(.05,.8,.05),"b08a4a")
	s.put(stall,Vector3(0,1.68,0),Vector3(.8,.04,.04),"b08a4a")
	for q in [-1,1]:
		s.put(stall,Vector3(q*.38,1.4,0),Vector3(.26,.04,.26),"b08a4a",1)
	s.wall(Vector2(-225.4,169.8),1.)
	s.seal(stall,70.)
	var houses: Array = s.sale.houses
	for one in houses:
		if one[2]:
			shown.append([one[3],"!built"])
			when("built",func(): s.cottage(one[0],one[1]))
	when("+gino_voci",func():
		var r: Node3D = s.root(Vector2(-236.,163.6),.4)
		s.put(r,Vector3(0,.4,0),Vector3(1.2,.1,.7),"8a7a6a")
		for q in [-1,1]:
			s.put(r,Vector3(q*.5,.2,0),Vector3(.1,.4,.5),"5a4a48")
			s.put(r,Vector3(q*.28,.5,0),Vector3(.3,.14,.3),"d8c8a0",.7)
		s.seal(r,40.))

func sea():
	# Three basins by the boats, where the tide is called.
	for spec in [[Vector2(-203.8,156.8),.2],[Vector2(-196.4,158.2),.9],[Vector2(-189.4,155.2),.55]]:
		var r: Node3D = s.root(spec[0])
		s.put(r,Vector3(0,spec[1]*.5,0),Vector3(1.3,spec[1],1.3),"77707f",.9)
		s.put(r,Vector3(0,spec[1]+.02,0),Vector3(1.1,.1,1.1),"27465a",1)
		s.seal(r,60.)
	when("+mare_chiamato",func():
		var water := ShaderMaterial.new()
		water.shader = preload("res://water.gdshader")
		water.set_shader_parameter("grain",land.scenery.lit.get_shader_parameter("grain"))
		for spec in [[Vector2(-198.,160.6),9.],[Vector2(-181.,150.),7.],[Vector2(-212.,158.),6.],[Vector2(-150.,152.),8.],[Vector2(-100.,152.4),7.]]:
			var r: Node3D = s.root(spec[0])
			var pool: MeshInstance3D = land.shape(r,Vector3(0,.12,0),Vector3(spec[1],.05,spec[1]*.7),"27465a",1)
			pool.material_override = water
			pool.visibility_range_end = 140.)
	when("@viandante",func():
		var r: Node3D = s.root(Vector2(-55.,147.8))
		s.put(r,Vector3(0,.25,0),Vector3(.6,.5,.5),"64504a")
		s.seal(r,50.))
