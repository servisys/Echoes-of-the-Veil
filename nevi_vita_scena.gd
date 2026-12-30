extends "res://contrada_scena.gd"

# What life adds to the Nevi Mute: lamps, a stall, a tiny theatre and a school
# vault in Sottovoce; the quarry with its blocks of ice and words inside; what
# is left of it afterwards.
const Land = preload("res://nevi_terra.gd")
var glass: StandardMaterial3D

func herb(p: Vector2) -> Node3D:
	return bloom(p,"6a8a7a","f0f6ff")

func parts(life) -> Array:
	return [village,func():
		for p in life.FORT.stores:
			s.wall(p,1.2)
			store(crate(p,false),crate(p,true)),quarry,quarry_after,signs]

# A block of ice, with a light where the word is.
func block(r: Node3D,p: Vector3,size: Vector3,turn:=0.,word:=""):
	if not glass:
		glass = s.ice.duplicate()
		glass.albedo_color = Color("86b8d2")
		glass.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED
		glass.cull_mode = BaseMaterial3D.CULL_BACK
		glass.roughness = .2
	var mesh := BoxMesh.new()
	mesh.size = size
	var part: MeshInstance3D = s.solid(r,mesh,p,glass,110.)
	part.rotation.y = turn
	if word:
		words(r,p+Vector3(0,.05,0),word,46,"e8f6ff",turn)

func crate(p: Vector2,open: bool) -> Node3D:
	var r: Node3D = s.root(p,p.x)
	s.put(r,Vector3(0,.16,0),Vector3(2.1,.2,1.5),"664638")
	for q in [-1,1]:
		s.put(r,Vector3(q*1.,.6,0),Vector3(.1,.9,1.5),"795641")
		if not open or q<0:
			s.put(r,Vector3(0,.6,q*.72),Vector3(2.,.9,.1),"795641")
	if open:
		s.put(r,Vector3(.3,.08,1.7),Vector3(2.,.1,.9),"795641","box",Vector3(.05,.4,0))
		for i in 7:
			s.put(r,Vector3(sin(i*2.)*1.4,.1,1.3+cos(i*2.)*.8),Vector3(.24,.14,.18),"a9d4ea","box",Vector3(i,i,0))
	else:
		for i in 4:
			block(r,Vector3(-.5+(i%2)*1.,.62+(i/2)*.5,0),Vector3(.8,.46,1.),0.,["mamma","aspetta","no","torna"][i])
	s.seal(r,110.)
	return r

func village():
	var t := Land.TOWN
	for p in [Vector2(-92.6,38.6),Vector2(-73.6,57.6),Vector2(-111.4,73.6),Vector2(-99.4,79.6)]:
		lantern(p,"ffc27a")
	# Leandro's stall: felt, and a roof so that the snow does not listen.
	var stall: Node3D = s.root(t+Vector2(-8.6,6.),2.)
	s.put(stall,Vector3(0,.85,0),Vector3(2.4,.1,1.),"8a6a4a")
	for q in [-1,1]:
		s.put(stall,Vector3(q*1.05,1.2,-.4),Vector3(.1,2.4,.1),"5a4038")
		s.put(stall,Vector3(q*.9,.42,0),Vector3(.1,.84,.8),"5a4038")
	s.put(stall,Vector3(0,2.35,-.1),Vector3(2.7,.09,1.6),"7a4a58","box",Vector3(.2,0,0))
	s.put(stall,Vector3(0,2.45,-.1),Vector3(2.6,.1,1.5),"dfe8f2","box",Vector3(.2,0,0))
	for i in 5:
		s.put(stall,Vector3(-.9+i*.45,1.,.05*sin(i*3.)),Vector3(.36,.22+.05*(i%3),.5),["b05a4a","c8b48a","6a7a9a","8a5a7a","a8a098"][i])
	s.wall(t+Vector2(-8.6,6.),1.1)
	s.seal(stall,70.)
	# Onofrio's theatre, one step wide: strings, and somebody hanging from them.
	var h: Node3D = s.root(t+Vector2(3.6,17.4),PI)
	s.put(h,Vector3(0,.5,0),Vector3(2.8,1.,1.2),"6a4038")
	for q in [-1,1]:
		s.put(h,Vector3(q*1.3,1.9,0),Vector3(.18,1.9,.9),"8a3a3e")
	s.put(h,Vector3(0,2.95,0),Vector3(3.2,.3,1.3),"8a3a3e")
	s.put(h,Vector3(0,3.16,0),Vector3(3.3,.14,1.4),"dfe8f2")
	s.put(h,Vector3(0,1.9,-.4),Vector3(2.5,1.8,.06),"241c2a")
	for i in 3:
		var x := -.7+i*.7
		s.put(h,Vector3(x,1.45,.1),Vector3(.2,.42,.14),["c8b48a","6a7a9a","b05a4a"][i])
		s.put(h,Vector3(x,1.78,.1),Vector3(.18,.2,.18),"e0c8a8","sphere")
		s.put(h,Vector3(x,2.35,.1),Vector3(.02,1.,.02),"b8b0a0")
	s.wall(t+Vector2(3.6,17.4),1.5)
	s.seal(h,70.)
	dusk(h,Vector3(0,2.2,.9),1.6,6.,"ffcf90")
	# Socks and felt boots, hung to dry over the snow.
	s.joined(t+Vector2(15.4,12.),.8,func(j):
		for q in [-1,1]:
			j.bar("dark",Vector3(q*1.7,-.2,0),Vector3(q*1.7,2.1,0),.07)
		j.bar("dark",Vector3(-1.8,2.,0),Vector3(1.8,2.,0),.03)
		for i in 6:
			j.box("sack",Vector3(-1.4+i*.56,1.72,0),Vector3(.26,.5,.05)),60.)

func quarry():
	var q := Land.QUARRY
	# The cut face: steps of clear ice, whole for as long as somebody saws.
	var r: Node3D = s.root(q+Vector2(5.,-12.5),.2)
	for i in 9:
		block(r,Vector3(-7.+(i%5)*3.1,.9+(i/5)*1.8,-(i/5)*1.6),Vector3(3.,1.8,2.6),.03*i,["","buonanotte","","ti amo","","è tardi","","dove sei",""][i])
	s.fence(r,Vector3(-8.4,0,0),Vector3(7.,0,0),1.4)
	for word in ["held","again"]:
		when(word,func():
			var f: Node3D = s.root(q+Vector2(-3.,-3.),.3)
			# A crane with its block, and the flag: an ear cut in two.
			s.put(f,Vector3(0,2.6,0),Vector3(.26,5.2,.26),"4a3830")
			s.put(f,Vector3(1.5,4.9,0),Vector3(3.6,.22,.22),"4a3830")
			s.put(f,Vector3(2.9,3.7,0),Vector3(.05,2.4,.05),"b8a47a")
			block(f,Vector3(2.9,2.2,0),Vector3(1.1,.8,.9),.4,"scusa")
			s.seal(f,130.)
			var b: Node3D = s.root(q+Vector2(-12.,3.),.9)
			s.put(b,Vector3(0,2.2,0),Vector3(.12,4.4,.12),"342730")
			s.put(b,Vector3(.7,3.5,0),Vector3(1.3,1.5,.05),"3a4a68")
			s.put(b,Vector3(.7,3.5,.05),Vector3(.5,.8,.05),"d8e4ec","sphere")
			s.put(b,Vector3(.7,3.5,.09),Vector3(1.1,.09,.05),"8a2c30","box",Vector3(0,0,.7))
			s.seal(b,120.)
			s.tent(q+Vector2(-9.,10.),.6)
			s.campfire(q+Vector2(3.6,-.6),.5))

func quarry_after():
	var q := Land.QUARRY
	when("built",func():
		# A room of ice without a roof: benches, and blocks left whole.
		for i in 3:
			var a := 1.2+i*1.7
			var h: Node3D = s.root(q+Vector2(sin(a),cos(a))*6.4,a+PI)
			s.put(h,Vector3(0,.45,0),Vector3(2.6,.12,.6),"9e8170")
			for z in [-1,1]:
				s.put(h,Vector3(z*1.,.2,0),Vector3(.14,.4,.5),"795641")
			s.seal(h,80.)
		var r: Node3D = s.root(q)
		for i in 5:
			var a := i*TAU/5.
			block(r,Vector3(sin(a)*2.,.6,cos(a)*2.),Vector3(.9,1.2,.5),a,["ciao","eccomi","mangia","grazie","dormi"][i])
		s.light(r,Vector3(0,1.6,0),Color("a8d8ff"),1.8,9.)
		s.seal(r,110.))

func signs():
	when("@carro",func():
		var c: Node3D = cart("a9d4ea")
		props["carro"] = c
		s.light(c,Vector3(0,1.8,0),Color("a8d8ff"),1.4,6.))
	# The timbers over the village, where the snow hangs.
	when("+puntelli",func():
		for i in 5:
			var r: Node3D = s.root(Vector2(-72.+i*2.6,35.6-i*.5),.2)
			s.put(r,Vector3(0,1.6,0),Vector3(.3,4.4,.3),"795641",1,Vector3(-.5,0,0))
			s.put(r,Vector3(0,2.6,.9),Vector3(2.5,.24,.24),"664638")
			s.seal(r,120.))
	# The name on the way into the village.
	for spec in [["+nome_vecchio","CANTALANEVE"],["-nome_vecchio","SOTTOVOCE"]]:
		when(spec[0],func():
			var r: Node3D = s.root(Vector2(-117.4,79.2),-2.2)
			for q in [-1,1]:
				s.put(r,Vector3(q*1.5,1.2,0),Vector3(.14,2.6,.14),"493137")
			s.put(r,Vector3(0,2.1,0),Vector3(3.2,.62,.1),"9e8170")
			s.put(r,Vector3(0,2.46,0),Vector3(3.3,.1,.3),"dfe8f2")
			words(r,Vector3(0,2.02,0),spec[1],84)
			s.seal(r,90.))
	# The vault of Iginia, once it stands.
	for spec in [["+volta_rende","ffd9a0"],["+volta_tiene","a8c8ff"]]:
		when(spec[0],func():
			var r: Node3D = s.root(Vector2(-66.4,79.),.8)
			for i in 9:
				var a := PI*i/8.
				for z in [-1.4,0.,1.4]:
					s.put(r,Vector3(cos(a)*2.6,sin(a)*2.9,z),Vector3(.7,.95,1.2),"8a90a0" if i%2 else "c8d0dc","box",Vector3(0,0,a))
			s.light(r,Vector3(0,1.7,0),Color(spec[1]),1.8,7.)
			s.seal(r,120.))
