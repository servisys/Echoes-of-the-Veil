extends "res://contrada_scena.gd"

# The rooms below Fondocorvo: walls and floors as in the rest of the city
# (chamber() of fondocorvo_scena.gd), then the quarter with its low doors, the
# dig with its pit and three winches, the garden of the mushrooms on the black
# lake, the vein with its crystals. Points from the middle of the great hall.
const Walls = preload("res://fondocorvo_scena.gd")
# Place, which way the front looks, colour of the door.
const FRONTS := [[Vector2(-27.5,22.),0.,"7a3a30"],[Vector2(-34.6,22.),0.,"2a2628"],[Vector2(-42.,22.),0.,"3f4f6a"],[Vector2(-60.,31.),PI*.5,"6a5a30"],[Vector2(-60.,39.),PI*.5,"55555e"],[Vector2(-54.,58.),PI,"3f5f6a"],[Vector2(-46.,58.),PI,"8a6a34"],[Vector2(-38.,58.),PI,"4f6a44"],[Vector2(-30.,58.),PI,"5a5866"],[Vector2(-23.,50.),-PI*.5,"7a3a30"]]
const CAPS := ["3f8f86","6a9a70","4a7a9a","8a7aa8"]
const GEMS := ["79fff1","7fd8e8","b8a0e8"]
var rng := RandomNumberGenerator.new()
var walls

func herb(p: Vector2) -> Node3D:
	return bloom(p,"3f7a6a","a8ffe0")

func parts(life) -> Array:
	return [rooms,func(): stores_of(life),fronts,square,crafts,func(): dig(life),pit_edge,func(): garden(life),toadstools,vein,func():
		when("@turno",func(): props["carrello"] = cart("74707e"))]

# ------------------------------------------------------------- the rooms

func rooms():
	walls = Walls.new()
	walls.land = land
	walls.Deep = load("res://fondocorvo.gd")
	rng.seed = 471
	var all: Array = walls.Deep.ROOMS+walls.Deep.LOWER
	for i in range(walls.Deep.ROOMS.size(),all.size()):
		var node := Node3D.new()
		s.stage.add_child(node)
		node.position = Vector3(0,0,walls.Deep.MIDDLE)
		walls.stage = node
		walls.chamber(rng,all,i,all[i][1]<5.)
		land.scenery.settle(node)

# A lamp that burns at every hour: there is no other light down here.
func lamp(p: Vector2,up: float,tint: String,force: float,reach: float):
	var one: OmniLight3D = s.light(s.stage,at(p,up),Color(tint),force*1.5,reach*1.15)
	one.omni_attenuation = .8
	one.distance_fade_begin = 38.
	one.distance_fade_length = 10.

# On a wall: an iron cup with a small flame.
func torch(p: Vector2,up:=2.7):
	var r: Node3D = s.root(p)
	s.put(r,Vector3(0,up-.1,0),Vector3(.34,.12,.34),"9a7554")
	Hearth.flame(r,Vector3(0,up,0),Vector2(.34,.6),"warm",true)
	s.seal(r,60.)

# ------------------------------------------------------------ Bassavolta

# The front of a house cut in the wall: a door for whoever is not tall.
func front(p: Vector2,turn: float,tint: String,n: int):
	var r: Node3D = s.root(p,turn)
	s.put(r,Vector3(0,1.9,.05),Vector3(4.6,3.8,.5),["676379","5a5868","625c68"][n%3])
	for q in [-1,1]:
		s.put(r,Vector3(q*2.2,2.,.2),Vector3(.5,4.,.7),"74707e")
		s.put(r,Vector3(q*2.2,.3,.25),Vector3(.7,.6,.9),"514655")
	s.put(r,Vector3(0,4.05,.25),Vector3(5.2,.5,.9),"74707e")
	s.put(r,Vector3(0,4.42,.2),Vector3(3.6,.3,.7),"9a7554")
	# The door, the cushion on its lintel.
	s.put(r,Vector3(-.7,.85,.34),Vector3(1.5,1.7,.16),"2a2226")
	s.put(r,Vector3(-.7,.82,.4),Vector3(1.24,1.56,.14),tint)
	for h in [.4,1.2]:
		s.put(r,Vector3(-.7,h,.48),Vector3(1.2,.1,.05),"9a7554")
	s.put(r,Vector3(-.3,.8,.5),Vector3(.12,.12,.1),"d8a858","sphere")
	s.put(r,Vector3(-.7,1.8,.5),Vector3(1.3,.26,.3),["b86a58","8fb0b8","c8b070"][n%3],"sphere")
	# A round window, always lit.
	s.put(r,Vector3(1.1,1.7,.32),Vector3(1.24,.14,1.24),"9a7554",1,Vector3(PI*.5,0,0))
	s.put(r,Vector3(1.1,1.7,.38),Vector3(1.,.12,1.),"ffcb78",1,Vector3(PI*.5,0,0))
	s.put(r,Vector3(1.1,1.7,.46),Vector3(.07,1.,.05),"4a3332")
	s.put(r,Vector3(1.1,1.7,.46),Vector3(1.,.07,.05),"4a3332")
	s.put(r,Vector3(0,.06,.9),Vector3(3.4,.14,.8),"6b6878")
	s.seal(r,75.)
	s.fence(r,Vector3(-2.2,0,.3),Vector3(2.2,0,.3),.5)

func fronts():
	for i in FRONTS.size():
		front(FRONTS[i][0],FRONTS[i][1],FRONTS[i][2],i)
	for p in [Vector2(-59.6,26.),Vector2(-59.6,46.),Vector2(-59.6,54.),Vector2(-50.,57.6),Vector2(-34.,57.6),Vector2(-23.4,31.),Vector2(-23.4,43.4),Vector2(-53.6,22.4),Vector2(-45.8,22.4),Vector2(-38.4,22.4),Vector2(-17.,35.5),Vector2(17.,37.7),Vector2(-51.7,18.),Vector2(-51.7,-15.),Vector2(-14.,-41.7),Vector2(27.,-37.9),Vector2(44.7,-16.),Vector2(48.7,17.)]:
		torch(p)
	for spec in [[Vector2(-34.,34.),5.,"ffa860",7.,20.],[Vector2(-52.,34.),5.,"ffb070",5.5,17.],[Vector2(-50.,50.),5.,"ffa860",5.5,17.],[Vector2(-32.,51.),5.,"ffb070",5.5,16.],[Vector2(-17.,37.3),3.,"ffb070",4.,11.],[Vector2(18.,35.8),3.,"ffb070",4.,11.],[Vector2(-49.6,18.),3.,"ffb070",4.,11.],[Vector2(-49.6,-15.),3.,"ffb070",4.,11.],[Vector2(-14.,-39.8),3.2,"ffb070",5.,16.],[Vector2(27.,-39.8),3.2,"ffb070",4.,12.],[Vector2(42.7,-15.5),3.,"c0b0d0",4.,12.],[Vector2(50.7,17.5),3.,"b0d0c0",4.,11.]]:
		lamp(spec[0],spec[1],spec[2],spec[3],spec[4])

func square():
	# The great pillar holds the vault, and a ring of lamps.
	var c: Node3D = s.root(Vector2(-41.6,40.))
	s.put(c,Vector3(0,.4,0),Vector3(4.2,.8,4.2),"5a5868",1)
	s.put(c,Vector3(0,5.,0),Vector3(3.,9.4,3.),"625c68",1)
	for h in [1.6,5.,8.6]:
		s.put(c,Vector3(0,h,0),Vector3(3.3,.34,3.3),"9a7554",1)
	s.put(c,Vector3(0,9.4,0),Vector3(5.4,1.2,5.4),"5a5868",1)
	for i in 8:
		var a := i*TAU/8.
		var p := Vector3(sin(a)*2.1,3.6,cos(a)*2.1)
		s.put(c,p*Vector3(.86,1,.86),Vector3(.1,.1,.9),"392b30","box",Vector3(0,a,0))
		s.burner(c,p-Vector3.UP*.4,true)
	# Seven notches in the stone: how far the quarter has come down.
	for i in 7:
		s.put(c,Vector3(0,1.1-i*.09,1.94),Vector3(.5+.1*(i%2),.03,.05),"efe6d0")
	s.seal(c,90.)
	# The fire of everybody, with low stools round it.
	var f: Node3D = s.root(Vector2(-36.,36.))
	Hearth.bed(land,f,Vector3(0,.04,0),.6,1.5)
	s.wall(Vector2(-36.,36.),.8)
	for i in 6:
		var a := i*TAU/6.+.3
		s.put(f,Vector3(sin(a)*3.4,.2,cos(a)*3.4),Vector3(.6,.4,.6),"6a4a34",1)
		s.put(f,Vector3(sin(a)*3.4,.42,cos(a)*3.4),Vector3(.66,.1,.66),["7a3a30","4f6a7a","6a6a40"][i%3],1)
	s.seal(f,70.)
	# A rug that has seen many boots, and strings of small lamps under the vault.
	var g: Node3D = s.root(Vector2(-36.,36.))
	for i in 3:
		s.put(g,Vector3(0,.012+i*.006,0),Vector3(10.4-i*1.5,.02,10.4-i*1.5),["5a2a28","8a6a3a","4a3040"][i],1)
	s.seal(g,80.)
	var k: Node3D = s.root(Vector2(-41.6,40.))
	for end in [Vector2(-18.,-9.),Vector2(-18.,10.),Vector2(18.,-10.),Vector2(18.,9.),Vector2(-2.,-17.6),Vector2(2.,17.6)]:
		for i in 9:
			var t := (i+.7)/9.5
			var up := 7.6-2.2*sin(t*PI)
			var q := Vector3(end.x*t,up,end.y*t)
			s.put(k,q,Vector3(.16,.22,.16),"ffcb78",1)
			s.put(k,q+Vector3.UP*.17,Vector3(.2,.1,.2),"2b2a35",0)
			s.put(k,q+Vector3.UP*.24,Vector3(.03,.03,Vector2(end).length()/9.2),"2b2a35","box",Vector3(cos(t*PI)*.32,atan2(end.x,end.y),0))
	s.seal(k,90.)
	# Crates, a handcart, sacks: what a quarter leaves in its corners.
	for spec in [[Vector2(-57.8,50.6),.3],[Vector2(-25.4,46.8),-.4],[Vector2(-24.8,33.),.8],[Vector2(-58.,34.8),1.4]]:
		var x: Node3D = s.root(spec[0],spec[1])
		s.put(x,Vector3(0,.45,0),Vector3(1.,.9,1.),"7a5c44")
		s.put(x,Vector3(.9,.3,.3),Vector3(.7,.6,.7),"6a4a34","box",Vector3(0,.4,0))
		s.put(x,Vector3(.1,1.15,0),Vector3(.6,.5,.6),"8a7a5a","box",Vector3(0,.6,0))
		s.put(x,Vector3(-.8,.28,.4),Vector3(.7,.56,.6),"a08a64","sphere")
		s.wall(spec[0],.9)
		s.seal(x,60.)
	# A bed of the right size.
	var b: Node3D = s.root(Vector2(-24.4,56.4),0.)
	s.put(b,Vector3(0,.3,0),Vector3(1.9,.3,1.),"4a3332")
	s.put(b,Vector3(.1,.5,0),Vector3(1.6,.2,.9),"6e3a30")
	s.put(b,Vector3(-.7,.62,0),Vector3(.4,.18,.7),"efe6d0","sphere")
	s.seal(b,50.)

func crafts():
	# The inn: a counter as high as a knee, a pot, the sign everybody meets.
	var l: Node3D = s.root(Vector2(-31.4,29.6),.35)
	s.put(l,Vector3(0,.42,0),Vector3(3.2,.84,.7),"7a5c44")
	s.put(l,Vector3(0,.88,0),Vector3(3.4,.1,.9),"9a7a54")
	s.put(l,Vector3(1.,1.2,0),Vector3(.7,.5,.7),"4a4c56",.8)
	for q in [-1,1]:
		s.put(l,Vector3(q*1.8,1.05,-.4),Vector3(.12,2.1,.12),"4a3332")
	s.put(l,Vector3(0,1.95,-.1),Vector3(3.7,.46,.08),"6a3a2a")
	words(l,Vector3(0,1.95,-.1),"ATTENTO ALLA TESTA",32,"f8e8c0")
	s.put(l,Vector3(-.6,2.3,-.4),Vector3(4.,.07,1.3),"7a3a30","box",Vector3(.18,0,0))
	# The ham, or what is left of it.
	s.put(l,Vector3(-1.2,1.5,.1),Vector3(.3,.5,.26),"9a5a4a","sphere")
	s.fence(l,Vector3(-1.2,0,0),Vector3(1.2,0,0),.6)
	plume(l,Vector3(1.,1.5,0),"c8c0b8",.3)
	s.seal(l,70.)
	# Beer of mushrooms: three barrels and a tap that thinks about it.
	var b: Node3D = s.root(Vector2(-56.4,27.4),.7)
	for i in 3:
		var p := Vector3(-1.+i*1.,.62,0) if i<2 else Vector3(-.5,1.55,0)
		s.put(b,p,Vector3(.95,1.1,.95),"6a4a34",1,Vector3(PI*.5,0,0))
		for z in [-.36,.36]:
			s.put(b,p+Vector3(0,0,z),Vector3(1.,.1,1.),"74707e",1,Vector3(PI*.5,0,0))
		s.put(b,p+Vector3(0,-.2,.62),Vector3(.1,.1,.2),"d8a858")
	s.fence(b,Vector3(-1.,0,0),Vector3(.4,0,0),.65)
	s.seal(b,60.)
	# The bench of the names, with the R just done.
	var n: Node3D = s.root(Vector2(-56.6,36.),PI*.5)
	s.put(n,Vector3(0,.4,0),Vector3(2.4,.8,.8),"6a5244")
	for i in 3:
		s.put(n,Vector3(-.8+i*.8,1.12,-.1),Vector3(.62,.62,.14),["a08f84","d8d2c4","a3957f"][i],"box",Vector3(-.2,0,0))
	words(n,Vector3(0,1.14,-.02),"R",64)
	s.fence(n,Vector3(-.8,0,0),Vector3(.8,0,0),.55)
	s.seal(n,50.)
	# A bellows that found its voice.
	var m: Node3D = s.root(Vector2(-43.2,53.4),PI)
	for i in 7:
		s.put(m,Vector3(0,.5+i*.17,0),Vector3(1.5-.1*(i%2),.12,1.1-.1*(i%2)),"7a3a30" if i%2 else "4a3332")
	s.put(m,Vector3(0,.36,0),Vector3(1.8,.14,1.3),"8a6a34")
	s.put(m,Vector3(0,1.76,0),Vector3(1.8,.14,1.3),"8a6a34")
	for i in 6:
		s.put(m,Vector3(-.75+i*.3,2.2+.12*i,-.3),Vector3(.18,.9+.24*i,.18),"d8a858",1)
	s.wall(Vector2(-43.2,53.4),1.)
	s.seal(m,60.)
	# Iron knitted with iron.
	var w: Node3D = s.root(Vector2(-31.6,53.2),PI)
	for q in [-1,1]:
		s.put(w,Vector3(q*.9,.8,0),Vector3(.1,1.6,.1),"4a3332")
	s.put(w,Vector3(0,1.56,0),Vector3(2.,.1,.1),"4a3332")
	for i in 5:
		for k in 4:
			s.put(w,Vector3(-.7+i*.35,1.36-k*.26,0),Vector3(.3,.05,.3),"8a8c98",1,Vector3(PI*.5,0,0))
	s.put(w,Vector3(1.3,.3,.4),Vector3(.6,.56,.6),"74707e","sphere")
	s.fence(w,Vector3(-.8,0,0),Vector3(.8,0,0),.4)
	s.seal(w,50.)
	# Coal, in a heap that was tidy once.
	var k_: Node3D = s.root(Vector2(-42.4,26.8))
	rng.seed = 12
	for i in 16:
		var a := rng.randf()*TAU
		var d := rng.randf()*1.1
		s.put(k_,Vector3(sin(a)*d,.5-.38*d,cos(a)*d),Vector3.ONE*rng.randf_range(.3,.6),"242026","stone",Vector3(a,d,0))
	s.wall(Vector2(-42.4,26.8),1.1)
	s.seal(k_,60.)
	# The doorpost with the notches, at her door or at that of the city.
	when("+stipite_casa",func(): jamb(Vector2(-28.4,47.6),-.9))
	when("+stipite_porta",func(): jamb(Vector2(15.2,-45.6),0.))
	when("+aiuola",func():
		var r: Node3D = s.root(Vector2(29.4,33.6))
		for i in 8:
			s.put(r,Vector3(sin(i*TAU/8.)*1.,.12,cos(i*TAU/8.)*1.),Vector3(.5,.3,.4),"74707e","stone",Vector3(0,i,0))
		s.seal(r,50.)
		toadstool(Vector2(29.4,33.6),1.5,"c8a070",false))
	when("+zuppa",func():
		var r: Node3D = s.root(Vector2(-46.4,31.6))
		s.put(r,Vector3(0,.6,0),Vector3(1.6,1.,1.6),"4a4c56",.86)
		s.put(r,Vector3(0,1.08,0),Vector3(1.4,.06,1.4),"b08a50",1)
		s.seal(r,50.)
		plume(r,Vector3(0,1.3,0),"d8d0c8",.35))
	when("+canone",func():
		var r: Node3D = s.root(Vector2(-41.6,40.))
		for i in 12:
			var a := i*TAU/12.
			s.put(r,Vector3(sin(a)*3.4,4.6-.3*(i%2),cos(a)*3.4),Vector3(.4,.5,.04),["b86a58","c8b070","8fb0b8"][i%3],"box",Vector3(0,a,0))
		s.seal(r,60.))

func jamb(p: Vector2,turn: float):
	var r: Node3D = s.root(p,turn)
	s.put(r,Vector3(0,1.1,0),Vector3(.26,2.2,.2),"8a6a4a")
	for i in 7:
		s.put(r,Vector3(0,.55+i*.11,.11),Vector3(.2,.025,.02),"efe6d0")
	s.put(r,Vector3(0,1.95,.11),Vector3(.24,.04,.02),"d8a858")
	s.seal(r,40.)

# --------------------------------------------------------------- the dig

func stores_of(life):
	for p in life.FORT.stores:
		s.wall(p,1.)
		store(winch(p,true),winch(p,false))

func winch(p: Vector2,whole: bool) -> Node3D:
	var r: Node3D = s.root(p,atan2(-52.-p.x,-42.-p.y))
	for q in [-1,1]:
		s.put(r,Vector3(q*.9,1.1,0),Vector3(.2,2.6,.2),"4a3332","box",Vector3(.16,0,0))
		s.put(r,Vector3(q*.9,1.1,.5),Vector3(.2,2.6,.2),"4a3332","box",Vector3(-.16,0,0))
	if whole:
		s.put(r,Vector3(0,2.3,.25),Vector3(1.1,2.2,1.1),"8a6a4a",1,Vector3(0,0,PI*.5))
		for i in 5:
			s.put(r,Vector3(-.7+i*.35,2.3,.25),Vector3(1.2,.12,1.2),"c8b890",1,Vector3(0,0,PI*.5))
		s.put(r,Vector3(0,1.3,1.),Vector3(.06,2.,.06),"c8b890","box",Vector3(-.5,0,0))
		s.put(r,Vector3(1.4,2.3,.25),Vector3(.1,.1,1.3),"74707e")
		s.light(r,Vector3(0,3.4,.6),Color("ffb060"),2.,7.)
	else:
		s.put(r,Vector3(.4,.5,.9),Vector3(1.,2.,1.),"6a5040",1,Vector3(.3,.6,PI*.5))
		for i in 8:
			s.put(r,Vector3(sin(i*2.4)*.9,.06,1.+cos(i*2.4)*.8),Vector3(.5,.06,.1),"c8b890","box",Vector3(0,i*1.3,0))
	s.seal(r,90.)
	return r

func dig(life):
	var p: Vector2 = life.PIT[0]
	var wide: float = life.PIT[1]
	var r: Node3D = s.root(p)
	# The hole: one black disc over the floor, a crumbling rim over its edge.
	s.put(r,Vector3(0,.03,0),Vector3(wide*2.-.8,.05,wide*2.-.8),"08070a",1)
	rng.seed = 90
	for i in 34:
		var a := i*TAU/34.
		var size := rng.randf_range(.8,1.5)
		s.put(r,Vector3(sin(a)*(wide-.35),.16,cos(a)*(wide-.35)),Vector3(size,size*.62,size),["514655","5a5868","4a4656"][i%3],"stone",Vector3(rng.randf(),a,0))
	# Two beams across it and the rope with its knots.
	for q in [-1,1]:
		s.put(r,Vector3(q*1.2,.7,0),Vector3(.4,.4,wide*2.1),"4a3332")
	s.put(r,Vector3(0,.9,0),Vector3(3.,.3,.5),"633e32")
	for i in 9:
		s.put(r,Vector3(0,.8-i*.09,.3),Vector3(.1,.05,.1),"c8b890","sphere")
	s.seal(r,110.)
	# What came up, in heaps, and the planks to walk on.
	for spec in [[Vector2(-38.,-53.),2.2],[Vector2(-31.4,-46.),1.7],[Vector2(-63.6,-23.4),1.9],[Vector2(-31.,-31.),1.5],[Vector2(-55.,-23.),1.3]]:
		var h: Node3D = s.root(spec[0])
		for i in 15:
			var a := rng.randf()*TAU
			var d: float = rng.randf()*spec[1]
			s.put(h,Vector3(sin(a)*d,(spec[1]-d)*.42,cos(a)*d),Vector3.ONE*rng.randf_range(.5,1.2),["514655","5a5868","3f3a44"][i%3],"stone",Vector3(a,d,0))
		s.wall(spec[0],spec[1])
		s.seal(h,90.)
	var t: Node3D = s.root(Vector2(-43.,-41.))
	for i in 9:
		s.put(t,Vector3(-7.+i*1.7,.02,sin(i*1.9)*.5),Vector3(1.6,.06,.5),"633e32","box",Vector3(0,.1*sin(i*3.),0))
	# Picks left upright, helmets, one pillow.
	for i in 6:
		var q := Vector3(7.+1.6*sin(i*2.),0,-4.+i*2.6)
		s.put(t,q+Vector3.UP*.6,Vector3(.09,1.3,.09),"6a4a34","box",Vector3(.2*sin(i),0,.2))
		s.put(t,q+Vector3(-.14,1.2,0),Vector3(.9,.12,.12),"8a8c98","box",Vector3(0,i,.2))
	s.put(t,Vector3(2.,.2,5.),Vector3(.8,.24,.5),"efe6d0","sphere")
	s.seal(t,80.)
	# Props that hold the vault up, more or less.
	for q in [Vector2(-29.4,-37.),Vector2(-47.4,-54.6),Vector2(-64.6,-38.),Vector2(-40.,-21.4)]:
		var b: Node3D = s.root(q)
		for k in [-1,1]:
			s.put(b,Vector3(k*.7,5.6,0),Vector3(.5,11.2,.5),"4a3332","box",Vector3(0,0,k*.05))
		s.put(b,Vector3(0,3.4,0),Vector3(2.,.3,.4),"633e32","box",Vector3(0,0,.2))
		s.put(b,Vector3(0,7.4,0),Vector3(2.,.3,.4),"633e32","box",Vector3(0,0,-.2))
		s.fence(b,Vector3(-.7,0,0),Vector3(.7,0,0),.45)
		s.seal(b,100.)
	for spec in [[Vector2(-44.,-34.),6.,"ff9a50",7.,20.],[Vector2(-38.,-49.),6.,"ffa860",6.,17.],[Vector2(-59.,-32.),6.,"ffa860",6.,17.],[Vector2(-57.4,-47.6),1.6,"6a90c8",4.,11.]]:
		lamp(spec[0],spec[1],spec[2],spec[3],spec[4])
	for q in [Vector2(-28.4,-28.),Vector2(-28.4,-50.),Vector2(-65.6,-30.),Vector2(-50.,-55.6),Vector2(-38.,-55.6),Vector2(-44.,-20.4),Vector2(-58.,-20.4)]:
		torch(q,3.2)
	# A sleeper at work: a cap, two hands on a handle, gone once it is free.
	when("free",func():
		var z: Node3D = s.root(Vector2(-36.,-38.))
		for i in 4:
			s.put(z,Vector3(0,.18,-3.+i*2.),Vector3(1.7,.2,.7),"6a4a34")
			s.put(z,Vector3(-.6,.34,-3.+i*2.),Vector3(.4,.16,.6),"efe6d0","sphere")
			s.put(z,Vector3(.2,.32,-3.+i*2.),Vector3(1.2,.12,.66),["7a3a30","4f6a7a","6a6a40","5a4a6a"][i])
		s.seal(z,60.))

# What the edge of the pit becomes.
func pit_edge():
	when("+arrivato",func():
		var r: Node3D = s.root(Vector2(-51.,-45.),1.2)
		s.put(r,Vector3(0,.7,-.2),Vector3(.16,1.4,.16),"4a3332")
		s.put(r,Vector3(0,1.4,-.1),Vector3(1.5,.7,.08),"7a9a80")
		words(r,Vector3(0,1.4,-.1),"QUI È IL FONDO",26,"1c2a20")
		s.seal(r,60.))
	when("built",func():
		var r: Node3D = s.root(Vector2(-57.4,-47.6))
		for i in 9:
			var a := .1+i*.26
			var q := Vector3(sin(a)*7.1,0,cos(a)*7.1)
			s.put(r,q+Vector3.UP*.5,Vector3(.14,1.,.14),"9a7554")
			s.put(r,q+Vector3.UP*.95,Vector3(1.9,.1,.1),"9a7554","box",Vector3(0,a,0))
		for a in [.6,1.5]:
			var q := Vector3(sin(a)*9.4,0,cos(a)*9.4)
			s.put(r,q+Vector3.UP*.36,Vector3(2.2,.12,.6),"8a6a4a","box",Vector3(0,a,0))
			for k in [-.8,.8]:
				s.put(r,q+Vector3(k,.17,0).rotated(Vector3.UP,a),Vector3(.14,.34,.5),"4a3332","box",Vector3(0,a,0))
		s.seal(r,70.)
		dusk(r,Vector3(6.,2.6,6.),2.4,10.))

# ------------------------------------------------- mushrooms and still water

func toadstool(p: Vector2,tall: float,tint: String,solid:=true):
	var r: Node3D = s.root(p,p.x)
	s.put(r,Vector3(0,tall*.45,0),Vector3(tall*.26,tall*.9,tall*.26),"cfc8b8",.7)
	s.put(r,Vector3(0,tall*.9,0),Vector3(tall*1.1,tall*.46,tall*1.1),tint,"sphere")
	s.put(r,Vector3(0,tall*.84,0),Vector3(tall*.92,tall*.1,tall*.92),"d8ffe8",1)
	for i in 5:
		var a := i*TAU/5.+p.y
		s.put(r,Vector3(sin(a)*tall*.34,tall*1.04,cos(a)*tall*.34),Vector3(tall*.16,tall*.08,tall*.16),"efffe8","sphere")
	if solid:
		s.wall(p,tall*.18+.1)
	s.seal(r,80.)

func toadstools():
	rng.seed = 33
	for spec in [[Vector2(28.4,29.4),2.6,0],[Vector2(38.4,24.4),3.4,1],[Vector2(33.,44.6),1.8,2],[Vector2(28.4,47.6),3.,1],[Vector2(41.,55.),2.4,0],[Vector2(61.8,27.6),3.2,2],[Vector2(46.6,24.2),2.,3],[Vector2(62.6,54.4),3.4,0],[Vector2(35.4,32.4),1.5,3],[Vector2(33.6,54.6),2.2,3],[Vector2(41.6,38.6),1.3,0]]:
		toadstool(spec[0],spec[1],CAPS[spec[2]])
	# The one of Tilde: larger, of another colour, with a low chair beside it.
	toadstool(Vector2(38.,45.),2.3,"d8a070")
	var c: Node3D = s.root(Vector2(39.6,46.2),-.8)
	s.put(c,Vector3(0,.3,0),Vector3(.6,.08,.6),"6a4a34")
	s.put(c,Vector3(0,.6,-.28),Vector3(.6,.6,.06),"6a4a34")
	s.put(c,Vector3(.7,.22,.1),Vector3(.44,.44,.44),"74707e",.8)
	s.put(c,Vector3(0,.37,0),Vector3(.34,.06,.2),"c8b890")
	s.seal(c,40.)
	# Small ones by the hundred, in one draw.
	var spots := []
	for i in 260:
		var p := Vector2(rng.randf_range(26.6,63.4),rng.randf_range(22.6,55.4))
		if p.distance_to(Vector2(54.4,46.))<8.4 or absf(p.y-36.)<1.6 and p.x<42.:
			continue
		var size := rng.randf_range(.12,.42)
		spots.append(Transform3D(Basis.from_scale(Vector3(size,size*.7,size)),Vector3(p.x,size*.18,p.y)))
	var ball := SphereMesh.new()
	ball.radial_segments = 7
	ball.rings = 3
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color("6fb8a0")
	paint.emission_enabled = true
	paint.emission = Color("2f9a84")
	paint.emission_energy_multiplier = .55
	s.strew(ball,spots,paint,46.)

func garden(life):
	var p: Vector2 = life.LAKE[0]
	var wide: float = life.LAKE[1]
	var r: Node3D = s.root(p)
	var pool := MeshInstance3D.new()
	var disc := CylinderMesh.new()
	disc.top_radius = wide-.3
	disc.bottom_radius = wide-.3
	disc.height = .02
	disc.radial_segments = 40
	disc.rings = 0
	var black := StandardMaterial3D.new()
	black.albedo_color = Color("0a1a20")
	black.metallic = .6
	black.roughness = .08
	pool.mesh = disc
	pool.material_override = black
	pool.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pool.visibility_range_end = 90.
	r.add_child(pool)
	pool.position.y = .04
	rng.seed = 51
	for i in 40:
		var a := i*TAU/40.
		var size := rng.randf_range(.5,1.1)
		s.put(r,Vector3(sin(a)*(wide-.3),.08,cos(a)*(wide-.3)),Vector3(size,size*.5,size),["3f4a50","4a5a5e","514655"][i%3],"stone",Vector3(rng.randf(),a,0))
	# Candles on the water, on small boards.
	for i in 6:
		var q := Vector3(sin(i*2.2)*(2.+i*.6),.08,cos(i*2.2)*(2.+i*.6))
		s.put(r,q,Vector3(.4,.05,.4),"6a4a34")
		s.put(r,q+Vector3.UP*.12,Vector3(.1,.2,.1),"efe6d0",1)
		s.put(r,q+Vector3.UP*.27,Vector3(.06,.12,.06),"ffcb78","sphere")
	s.seal(r,80.)
	# The three stones that sound, on the bank.
	for spec in [[Vector2(46.4,37.6),1.5,.9],[Vector2(49.6,35.4),1.7,.34],[Vector2(44.8,47.2),1.,1.1]]:
		var one: Node3D = s.root(spec[0],spec[0].x)
		s.put(one,Vector3(0,spec[1]*.5,0),Vector3(spec[2],spec[1],spec[2]),"8a94a0","stone")
		s.put(one,Vector3(0,.05,0),Vector3(spec[2]+.5,.14,spec[2]+.5),"514655",1)
		s.wall(spec[0],spec[2]*.5)
		s.seal(one,60.)
	# A bench to look at nothing.
	var b: Node3D = s.root(Vector2(45.,52.),2.2)
	s.put(b,Vector3(0,.34,0),Vector3(1.8,.1,.5),"7a5c44")
	for q in [-.7,.7]:
		s.put(b,Vector3(q,.16,0),Vector3(.12,.32,.46),"4a3332")
	s.seal(b,40.)
	for spec in [[Vector2(35.,40.),4.4,"8affd8",5.,17.],[Vector2(38.,28.),4.4,"9ad8ff",4.5,15.],[Vector2(54.4,46.),3.6,"60c8d8",5.,16.],[Vector2(34.,51.),4.,"c8ff9a",4.,13.],[Vector2(57.,30.),4.,"8affd8",4.5,14.],[Vector2(28.4,36.),3.6,"ffb070",4.,10.]]:
		lamp(spec[0],spec[1],spec[2],spec[3],spec[4])
	# The window towards whoever knocks, in the stone behind the sound stones.
	when("+finestrella",func():
		var w: Node3D = s.root(Vector2(63.7,41.),-PI*.5)
		s.put(w,Vector3(0,1.5,.1),Vector3(1.8,1.8,.4),"74707e",1,Vector3(PI*.5,0,0))
		s.put(w,Vector3(0,1.5,.36),Vector3(1.3,.1,1.3),"ffcb78",1,Vector3(PI*.5,0,0))
		s.put(w,Vector3(0,1.9,.42),Vector3(.5,.5,.1),"d8a888","sphere")
		s.put(w,Vector3(0,2.02,.48),Vector3(.5,.12,.08),"8a8a86")
		s.light(w,Vector3(0,1.6,1.4),Color("ffc070"),2.4,8.)
		s.seal(w,60.))
	when("+buonanotte",func():
		var w: Node3D = s.root(Vector2(50.4,38.4))
		for i in 3:
			s.put(w,Vector3(-.4+i*.4,.12,0),Vector3(.12,.24,.12),"efe6d0",1)
			s.put(w,Vector3(-.4+i*.4,.3,0),Vector3(.07,.14,.07),"ffcb78","sphere")
		s.seal(w,40.))

# --------------------------------------------------------------- the vein

func gem(node: Node3D,p: Vector3,tall: float,tint: String,lean: float,turn: float):
	s.put(node,p+Vector3.UP*tall*.42,Vector3(tall*.26,tall,tall*.26),tint,.5,Vector3(lean*cos(turn),turn,lean*sin(turn)))

func vein():
	rng.seed = 64
	for spec in [[Vector2(58.,-26.),7],[Vector2(35.4,-25.4),6],[Vector2(34.4,-48.4),7],[Vector2(58.6,-49.),5],[Vector2(45.,-49.2),4]]:
		var r: Node3D = s.root(spec[0])
		for i in spec[1]:
			var a: float = i*TAU/spec[1]
			gem(r,Vector3(sin(a)*.8,0,cos(a)*.8),rng.randf_range(1.2,3.),["5a90a8","7a6aa8","4f7f9a"][i%3],.4,a)
		s.put(r,Vector3(0,.3,0),Vector3(2.4,1.,2.4),"3f3a44","stone")
		s.wall(spec[0],1.3)
		s.seal(r,90.)
	# The three that keep a song: a light one, a dark one, a broken one.
	for spec in [[Vector2(35.,-36.),"c8f4ff",3.,"9ae8ff"],[Vector2(54.4,-33.),"3a3068",3.6,"7a60d8"],[Vector2(49.,-49.),"b090e0",2.4,"c0a0ff"]]:
		var r: Node3D = s.root(spec[0],.4)
		gem(r,Vector3.ZERO,spec[2],spec[1],.06,0.)
		if spec[0].x==49.:
			gem(r,Vector3(.9,0,.3),1.,spec[1],1.2,.8)
		s.put(r,Vector3(0,.16,0),Vector3(1.8,.3,1.8),"5a5868",1)
		s.wall(spec[0],.8)
		s.light(r,Vector3(0,2.,.9),Color(spec[3]),2.,7.)
		s.seal(r,90.)
	# Where the founder stopped: his candle, his stool, the wall he left.
	var f: Node3D = s.root(Vector2(56.6,-41.6),-PI*.5)
	s.put(f,Vector3(0,.24,0),Vector3(.6,.48,.6),"6a4a34",1)
	s.put(f,Vector3(.9,.12,.1),Vector3(.12,.24,.12),"efe6d0",1)
	for i in 5:
		s.put(f,Vector3(-1.4+i*.6,.14,-1.),Vector3(.7,.4,.6),"514655","stone",Vector3(0,i,0))
	s.wall(Vector2(56.8,-41.6),.5)
	s.seal(f,50.)
	for spec in [[Vector2(46.6,-36.),5.,"b0a8e8",6.,20.],[Vector2(38.,-44.),4.6,"90c8e8",5.,15.],[Vector2(55.,-45.),4.6,"b0a0f0",5.,15.]]:
		lamp(spec[0],spec[1],spec[2],spec[3],spec[4])
	for q in [Vector2(33.4,-30.),Vector2(59.6,-36.),Vector2(40.,-49.6)]:
		torch(q,3.)
