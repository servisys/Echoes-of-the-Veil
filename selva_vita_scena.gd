extends "res://contrada_scena.gd"

# What life adds to the Selva Alta: the houses of Ceppovivo around a stump as
# large as a table, the row of the name trees, three mounds of earth that
# smoke, and the saplings that take their place.
const HOUSES := [[Vector2(-195.6,-26),1.66],[Vector2(-190,-37),.54],[Vector2(-178.4,-37.4),-.49],[Vector2(-172.4,-30.6),-1.27],[Vector2(-174.6,-15.8),-2.44]]
const ROW := [Vector2(-205.4,-26.),Vector2(-208.6,-28.),Vector2(-206.8,-31.2),Vector2(-210.6,-31.6),Vector2(-207.8,-24.),Vector2(-211.4,-26.4)]
const NEW := Vector2(-208.6,-34.4)

func herb(p: Vector2) -> Node3D:
	return bloom(p,"5f7a58","cfd8dc")

func make(life):
	for p in life.FORT.stores:
		s.wall(p,2.3)
		store(mound(p,true),mound(p,false))
	kiln()
	village()
	row()
	signs()
	when("@carro",func():
		props["carro"] = cart("5a4030"))

# Logs under earth, burning slowly from below. Choked, it is only a heap.
func mound(p: Vector2,alive: bool) -> Node3D:
	var r: Node3D = s.root(p,p.x)
	if alive:
		for i in 4:
			s.put(r,Vector3(0,.4+i*.6,0),Vector3(4.6-i*1.15,1.4,4.6-i*1.15),["2f2a2c","362d2c","2c2729","342b2a"][i],"stone",Vector3(0,i*.9,0))
		Hearth.coals(r,Vector3(0,2.85,0),.4)
		for i in 5:
			var a := i*TAU/5.+.3
			s.put(r,Vector3(sin(a)*2.25,.25,cos(a)*2.25),Vector3(.4,.4,.4),"d0602a","sphere")
		plume(r,Vector3(0,3.,0),"8fa2b84a",1.1)
	else:
		for i in 9:
			s.put(r,Vector3(sin(i*2.1)*1.3,.3+.12*(i%3),cos(i*2.1)*1.3),Vector3(.3,.3,2.3),"1d1a1c",1,Vector3(PI*.5+.2*sin(i),i*1.3,0))
		s.put(r,Vector3(0,.2,0),Vector3(4.6,.7,4.4),"3a3230","stone")
		s.put(r,Vector3(1.2,.5,1.),Vector3(2.,.8,1.7),"463a34","stone",Vector3(0,.8,0))
	s.seal(r,170.)
	return r

func plaque(r: Node3D,p: Vector3,turn:=0.):
	s.put(r,p,Vector3(.34,.2,.04),"c0a070","box",Vector3(0,turn,.06))
	s.put(r,p+Vector3(0,.03,.025).rotated(Vector3.UP,turn),Vector3(.2,.03,.01),"3a2a20","box",Vector3(0,turn,.06))

# A tree as tall as whoever it was planted for is old.
func tree(p: Vector2,size: float,crown:="4f7a44",name_:=true) -> Node3D:
	var r: Node3D = s.root(p,p.x)
	s.put(r,Vector3(0,size*.8,0),Vector3(.2,1.7,.2)*size,"6a5444",.7)
	for i in 5:
		var a := i*2.4
		s.put(r,Vector3(sin(a)*.42,1.75+.24*i,cos(a)*.42)*size,Vector3(1.1,.8,1.1)*size*(1.1-.09*i),crown,"sphere")
	if name_:
		plaque(r,Vector3(0,size*.95,.14*size+.03))
	s.seal(r,150.)
	return r

func stump(r: Node3D,wide: float,high: float):
	s.put(r,Vector3(0,high*.5,0),Vector3(wide,high,wide),"5a4434",1)
	s.put(r,Vector3(0,high+.02,0),Vector3(wide*.92,.05,wide*.92),"b8935f",1)
	for i in 3:
		s.put(r,Vector3(0,high+.04+.004*i,0),Vector3(wide*(.7-.2*i),.02,wide*(.7-.2*i)),["9a7448","b08a58","8a6640"][i],1)

func village():
	for one in HOUSES:
		s.cottage(one[0],one[1])
	for p in [Vector2(-187.8,-18.4),Vector2(-179.6,-26.6),Vector2(-189.4,-29.2),Vector2(-197.4,-29.8)]:
		lantern(p,"ffc27a")
	# The stump the village is named after: still putting out leaves.
	var c: Node3D = s.root(Vector2(-183.6,-27.8))
	stump(c,2.5,.75)
	for i in 5:
		var a := i*TAU/5.
		s.put(c,Vector3(sin(a)*1.3,.7,cos(a)*1.3),Vector3(.05,.8,.05),"6a8a4a","box",Vector3(.3*cos(a),0,-.3*sin(a)))
		s.put(c,Vector3(sin(a)*1.42,1.1,cos(a)*1.42),Vector3(.3,.22,.3),"7aa850","sphere")
	s.wall(Vector2(-183.6,-27.8),1.35)
	s.seal(c,90.)
	# The pot of bark soup, always on.
	var f: Node3D = s.root(Vector2(-184.6,-23.4))
	Hearth.bed(land,f,Vector3(0,.04,0),.5,1.2)
	for i in 3:
		var a := i*TAU/3.
		s.put(f,Vector3(sin(a)*.45,1.05,cos(a)*.45),Vector3(.07,2.3,.07),"3a2f2a","box",Vector3(-.4*cos(a),0,.4*sin(a)))
	s.put(f,Vector3(0,.95,0),Vector3(.75,.6,.75),"26222a","sphere")
	s.put(f,Vector3(0,1.16,0),Vector3(.6,.05,.6),"8a6a3a",1)
	s.light(f,Vector3(0,1.4,0),Color("ff9a58"),1.6,8.)
	s.wall(Vector2(-184.6,-23.4),.8)
	s.seal(f,90.)
	for spec in [[Vector2(-179.8,-25.4),-1.9],[Vector2(-180.8,-22.),-2.6]]:
		var b: Node3D = s.root(spec[0],spec[1])
		s.put(b,Vector3(0,.42,-.5),Vector3(2.,.14,.44),"8a6a4a")
		for q in [-1,1]:
			s.put(b,Vector3(q*.75,.2,-.5),Vector3(.3,.4,.4),"5a4434",1)
		s.seal(b,60.)
	# Where cradles and coffins are made, side by side.
	var w: Node3D = s.root(Vector2(-175.8,-34.6),2.5)
	for z in [-.7,.7]:
		for q in [-1,1]:
			s.put(w,Vector3(q*.25,.5,z),Vector3(.1,1.2,.1),"5a4434","box",Vector3(0,0,q*.5))
	s.put(w,Vector3(0,1.02,0),Vector3(.45,.09,2.4),"c8a070")
	s.put(w,Vector3(1.5,.3,.2),Vector3(.8,.55,1.9),"a07a50")
	s.put(w,Vector3(1.5,.6,.2),Vector3(.7,.06,1.8),"8a6640")
	s.put(w,Vector3(-1.3,.36,.4),Vector3(.7,.4,1.1),"b88a58")
	for q in [-.45,.45]:
		s.put(w,Vector3(-1.3,.13,.4+q),Vector3(.9,.14,.08),"8a6640")
	s.wall(Vector2(-175.8,-34.6),1.4)
	s.seal(w,70.)
	# Mushrooms on steps of wood.
	var m: Node3D = s.root(Vector2(-193.2,-31.2),1.2)
	for i in 3:
		s.put(m,Vector3(0,.35+i*.4,-.2-i*.35),Vector3(2.1,.08,.4),"6a5040")
		for k in 5:
			var at_ := Vector3(-.8+k*.4,.46+i*.4,-.2-i*.35)
			s.put(m,at_,Vector3(.07,.16,.07),"e0d4c0",1)
			s.put(m,at_+Vector3(0,.1,0),Vector3(.2,.12,.2),["b8483a","8a6a4a","7a5a9a"][(i+k)%3],"sphere")
	for q in [-1,1]:
		s.put(m,Vector3(q*1.,.6,-.55),Vector3(.08,1.2,.9),"5a4434")
	s.wall(Vector2(-193.2,-31.2),1.)
	s.seal(m,60.)
	# A swing between two trunks.
	var a_: Node3D = s.root(Vector2(-196.6,-35.6),1.4)
	for q in [-1,1]:
		s.put(a_,Vector3(q*1.1,1.5,0),Vector3(.24,3.1,.24),"5a4434",.8)
		s.put(a_,Vector3(q*.32,1.7,.1),Vector3(.03,2.3,.03),"b8a47a")
	s.put(a_,Vector3(0,2.95,0),Vector3(2.9,.18,.18),"5a4434")
	s.put(a_,Vector3(0,.55,.1),Vector3(.8,.07,.3),"a07a50")
	s.wall(Vector2(-196.6,-35.6),.9)
	s.seal(a_,70.)
	# Fallen wood, split and stacked.
	var l: Node3D = s.root(Vector2(-181.6,-14.6),-.5)
	for y in 3:
		for i in 6-y:
			s.put(l,Vector3(-1.2+i*.46+y*.23,.24+y*.4,0),Vector3(.42,1.5,.42),["7a5a40","6a4e3a","84644a"][(i+y)%3],1,Vector3(PI*.5,0,0))
	s.wall(Vector2(-181.6,-14.6),1.3)
	s.seal(l,70.)

func row():
	for i in ROW.size():
		tree(ROW[i],[1.5,1.15,1.7,.95,1.35,1.05][i],["4f7a44","5f8a4a","476a3e","7a9a50","56803f","6a8a44"][i])
		s.wall(ROW[i],.35)
	# The one of Nando: cut low, in a hurry.
	var r: Node3D = s.root(Vector2(-212.4,-29.2))
	stump(r,.6,.3)
	s.seal(r,50.)
	# The one nobody planted.
	when("unodipiu<4 -nome_dato -culla_vuota",func():
		var n := tree(NEW,.75,"8ad0a0",false)
		s.light(n,Vector3(0,1.2,0),Color("9affc0"),.9,5.))
	when("+nome_dato",func():
		var n := tree(NEW,1.05,"6ab870")
		s.put(n,Vector3(.5,.12,.4),Vector3(.16,.14,.3),"a04a3a"))
	when("+culla_vuota",func():
		var n: Node3D = s.root(NEW)
		stump(n,.5,.35)
		s.seal(n,50.)
		var c: Node3D = s.root(Vector2(-191.6,-22.6),1.7)
		s.put(c,Vector3(0,.42,0),Vector3(.7,.42,1.1),"8ad0a0")
		s.put(c,Vector3(0,.6,0),Vector3(.56,.1,.95),"e8e0d0")
		for q in [-.45,.45]:
			s.put(c,Vector3(0,.14,q),Vector3(.95,.14,.08),"6aa880")
		s.seal(c,50.))
	when("+innesto",func():
		var n := tree(Vector2(-203.4,-24.4),1.25,"5f8a4a")
		s.put(n,Vector3(.42,1.5,0),Vector3(.12,1.1,.12),"a08a6a",.7,Vector3(0,0,-.6))
		s.put(n,Vector3(.95,2.05,0),Vector3(1.,.8,1.),"b8b860","sphere")
		s.put(n,Vector3(.18,1.15,0),Vector3(.3,.22,.3),"d8c8a0",1))

func kiln():
	for word in ["held","again"]:
		when(word,func():
			# The post with the names of all that burned here.
			var p: Node3D = s.root(Vector2(-286.4,-21.),.4)
			s.put(p,Vector3(0,1.4,0),Vector3(.3,2.9,.3),"3a2c26",.9)
			for i in 11:
				plaque(p,Vector3(.24*sin(i*2.2),.55+i*.2,.2*cos(i*2.2)),i*2.2)
			s.seal(p,80.)
			for spec in [Vector2(-277.6,-20.4),Vector2(-289.,-35.6)]:
				var l: Node3D = s.root(spec,spec.x)
				for y in 2:
					for i in 4-y:
						s.put(l,Vector3(-1.+i*.62+y*.31,.3+y*.52,0),Vector3(.56,3.2,.56),["5a4434","6a5444"][(i+y)%2],1,Vector3(PI*.5,0,0))
						plaque(l,Vector3(-1.+i*.62+y*.31,.3+y*.52,1.63))
				s.seal(l,90.)
			var r: Node3D = s.root(Vector2(-280.4,-21.2))
			Hearth.bed(land,r,Vector3(0,.04,0),.6,1.6)
			s.light(r,Vector3(0,1.4,0),Color("ff8a48"),2.,9.)
			s.seal(r,80.))
	when("free",func():
		for p in [Vector2(-290.,-30.),Vector2(-281.,-35.),Vector2(-273.4,-30.)]:
			var r: Node3D = s.root(p,p.x)
			s.put(r,Vector3(0,.1,0),Vector3(4.6,.5,4.4),"3a3230","stone")
			s.seal(r,90.))
	when("built",func():
		var spots := [Vector2(-290.,-30.),Vector2(-281.,-35.),Vector2(-273.4,-30.),Vector2(-286.6,-33.4),Vector2(-276.6,-34.),Vector2(-292.,-25.6),Vector2(-272.4,-25.),Vector2(-285.6,-28.6)]
		for i in spots.size():
			tree(spots[i],.55+.09*(i%3),"8ac060")
		var h: Node3D = s.root(Vector2(-278.6,-28.4),2.6)
		s.put(h,Vector3(0,.42,0),Vector3(2.2,.14,.5),"8a6a4a")
		for q in [-1,1]:
			s.put(h,Vector3(q*.8,.2,0),Vector3(.3,.4,.4),"5a4434",1)
		s.seal(h,60.)
		var r: Node3D = s.root(Vector2(-280.4,-21.2))
		Hearth.bed(land,r,Vector3(0,.04,0),.45,1.4)
		s.light(r,Vector3(0,1.4,0),Color("ffb070"),1.8,9.)
		s.seal(r,80.))

func signs():
	# The red maple that somebody has kept hidden behind the shrine.
	var r: Node3D = s.root(Vector2(-159.,-23.4),.4)
	s.put(r,Vector3(0,1.9,0),Vector3(.5,4.,.5),"5a4038",.7)
	for i in 8:
		var a := i*2.4
		s.put(r,Vector3(sin(a)*1.2,3.7+.28*i,cos(a)*1.2),Vector3(2.4,1.5,2.4)*(1.1-.06*i),["a83a2a","c0502e","8f2f28"][i%3],"sphere")
	plaque(r,Vector3(-.1,1.6,.3))
	s.wall(Vector2(-159.,-23.4),.6)
	s.seal(r,150.)
	# Three old trunks along the way to the den: young, middle, old.
	for spec in [[Vector2(-221.8,-10.2),.5,2.2],[Vector2(-234.2,-16.2),.9,2.6],[Vector2(-228.8,-3.6),1.5,2.]]:
		var t: Node3D = s.root(spec[0],spec[1])
		s.put(t,Vector3(0,spec[2]*.5-.2,0),Vector3(spec[1],spec[2]+.4,spec[1]),"4a3a30",.85)
		s.put(t,Vector3(0,spec[2]+.02,0),Vector3(spec[1]*.8,.05,spec[1]*.8),"1a1416",1)
		s.wall(spec[0],spec[1]*.5+.1)
		s.seal(t,80.)
