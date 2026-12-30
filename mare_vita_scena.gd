extends "res://contrada_scena.gd"

# Bonaccia and what is round it, on the bed of the sea: houses made of hulls
# turned upside down, a mast that waits for the wind, a ship on the stocks
# whose paint is always wet, boats that no longer go anywhere. Points from the
# middle of the shore.
const Isle = preload("res://isola_scena.gd")
const Sea = preload("res://mare_scena.gd")
const HOUSES := [[Vector2(-65,0),1.23],[Vector2(-57,-9),.54],[Vector2(-35,-5),-.87],[Vector2(-66,12),1.89],[Vector2(-55,21),2.7],[Vector2(-41,22),-2.7]]
const SHIP := Vector2(53,-31)
var sea
var roof: ArrayMesh
var bulk: ArrayMesh
var boat: ArrayMesh
var planks: StandardMaterial3D

func herb(p: Vector2) -> Node3D:
	return bloom(p,"6a8a5a","c86a5a")

func parts(life) -> Array:
	return [func(): start_(),bed,func(): stores_of(life),houses,village,yard,boats,signs,func():
		when("@imbarco",func(): props["carretto"] = cart("4f6a8a"))]

func start_():
	sea = land.sea.scene
	planks = Isle.timber()
	roof = Sea.wreck(31,8.4,2.75,2.5,0.,false)
	bulk = Sea.wreck(33,25.,4.2,6.4,0.,true)
	boat = Isle.hull()

func ship(mesh: Mesh,p: Vector2,up: float,turn: Vector3,paint: Material,far:=0.) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = paint
	s.stage.add_child(m)
	m.position = at(p,up)
	m.rotation = turn
	m.extra_cull_margin = 1.
	m.visibility_range_end = far
	return m

func bed():
	var rng := RandomNumberGenerator.new()
	rng.seed = 91
	var weed := []
	var plates := []
	for i in 2600:
		var p := Vector2(rng.randf_range(-79.,79.),rng.randf_range(-52.,42.))
		var out: float = terra.coast(p)
		if absf(p.x)<17. or out>3. or not roomy_(p,2.4):
			continue
		var stand := Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3.ONE*rng.randf_range(.7,1.3)),Vector3(p.x,-.03,p.y))
		if i%4==0 and weed.size()<260:
			weed.append(stand)
		elif i%7==1 and plates.size()<90:
			plates.append(Transform3D(Basis.from_euler(Vector3(rng.randf_range(-.5,.5),rng.randf()*TAU,rng.randf_range(-.4,.4))).scaled(Vector3(rng.randf_range(.4,.8),.12,rng.randf_range(.3,.6))),Vector3(p.x,.04,p.y)))
	s.strew(land.scenery.near_grass,weed,land.isle.scene.lent.straw,46.)
	var box := BoxMesh.new()
	var crust := StandardMaterial3D.new()
	crust.albedo_color = Color("a9b2b8")
	crust.roughness = .8
	s.strew(box,plates,crust,60.,true)
	# Those who turned round, out here as well: they look at the arch.
	var turned := []
	for p in [Vector2(-24.,3.6),Vector2(-38.,-24.),Vector2(-55.,-27.6),Vector2(-60.,-41.),Vector2(-36.,-38.6),Vector2(22.,-25.),Vector2(24.,26.6),Vector2(53.,8.),Vector2(40.,12.4),Vector2(61.,17.)]:
		turned.append(Transform3D(Basis(Vector3.UP,PI+atan2(-p.x,55.-p.y)).scaled(Vector3.ONE*rng.randf_range(.9,1.06)),Vector3(p.x,0,p.y)))
		s.wall(p,.45)
	if sea.turned_mesh:
		s.strew(sea.turned_mesh,turned,Sea.crust_of(),90.,true)

func roomy_(p: Vector2,room: float) -> bool:
	if p.distance_to(Vector2(-48,4))<17.+room or p.distance_to(Vector2(50,-15))<12.+room or p.distance_to(SHIP)<14.:
		return false
	return not HOUSES.any(func(h): return p.distance_to(h[0])<5.)

# A house is a hull turned upside down on four walls of planks.
func house(p: Vector2,turn: float,lit: bool,n: int):
	var r: Node3D = s.root(p,turn)
	s.put(r,Vector3(0,.12,0),Vector3(7.2,.24,4.8),"6b6878","stone")
	s.put(r,Vector3(0,1.15,0),Vector3(6.6,2.1,4.),["6a5248","5e5450","70584a"][n%3])
	for x in [-3.3,-1.1,1.1,3.3]:
		for z in [-2.03,2.03]:
			s.put(r,Vector3(x,1.15,z),Vector3(.18,2.1,.16),"453532")
	s.put(r,Vector3(0,1.05,2.06),Vector3(1.1,1.9,.12),"3a2c2a")
	s.put(r,Vector3(.36,1.05,2.14),Vector3(.09,.09,.09),"c8a050")
	for x in [-2.2,2.2]:
		s.put(r,Vector3(x,1.35,2.04),Vector3(.8,.7,.08),"ffd890" if lit else "3a4450","box")
		s.put(r,Vector3(x,1.35,2.09),Vector3(.06,.7,.05),"453532")
		s.put(r,Vector3(x,1.35,2.09),Vector3(.8,.06,.05),"453532")
	# A stove pipe through the keel.
	s.put(r,Vector3(-1.9,4.6,-.3),Vector3(.3,1.8,.3),"4a4c56",1)
	s.put(r,Vector3(-1.9,5.5,-.3),Vector3(.46,.14,.46),"4a4c56",1)
	dusk(r,Vector3(0,1.7,3.1),1.5,6.)
	s.fence(r,Vector3(-2.6,0,0),Vector3(2.6,0,0),2.1)
	s.seal(r,150.)
	# The hull lies across, its rail just over the walls.
	var m := ship(roof,p,4.45,Vector3.ZERO,sea.timber,150.)
	m.basis = Basis(Vector3.UP,turn)*Basis(Vector3.UP,PI*.5)*Basis(Vector3.BACK,PI)
	m.scale = Vector3(1.,.92,1.)

func houses():
	for i in HOUSES.size():
		house(HOUSES[i][0],HOUSES[i][1],i%4!=3,i)

func village():
	for p in [Vector2(-28.4,11.2),Vector2(-40.2,-1.8),Vector2(-60.6,-4.4),Vector2(-60.8,8.),Vector2(-48.,21.)]:
		lantern(p,"ffc070")
	var f: Node3D = s.root(Vector2(-49.,5.6))
	Hearth.bed(land,f,Vector3(0,.04,0),.6,1.5)
	s.light(f,Vector3(0,1.4,0),Color("ff9a58"),2.,9.)
	s.wall(Vector2(-49.,5.6),.8)
	for i in 5:
		var a := i*TAU/5.+.8
		s.put(f,Vector3(sin(a)*3.3,.22,cos(a)*3.3),Vector3(.6,.44,.6),"6a5444",1)
	s.seal(f,90.)
	# The mast that waits for the wind, with a sail as straight as a sheet.
	var m: Node3D = s.root(Vector2(-54.6,.0),.5)
	s.put(m,Vector3(0,5.5,0),Vector3(.34,11.,.34),"5a4438",.7)
	s.put(m,Vector3(0,8.2,0),Vector3(6.4,.18,.18),"5a4438")
	s.put(m,Vector3(0,6.,.12),Vector3(5.6,4.2,.05),"cfc8b8")
	for i in 3:
		s.put(m,Vector3(-1.4+i*1.5,6.8-i*.7,.16),Vector3(.7,.8,.04),["b86a58","8fa8b0","c8b070"][i],"box",Vector3(0,0,.1*i))
	s.put(m,Vector3(.35,10.7,0),Vector3(.7,.4,.03),"b04a3a","box",Vector3(0,0,-1.3))
	for q in [-1,1]:
		s.put(m,Vector3(q*1.6,4.1,-.4),Vector3(.05,8.6,.05),"c8b890","box",Vector3(0,0,q*.37))
	s.wall(Vector2(-54.6,0.),.5)
	s.seal(m,190.)
	# The register of who does not arrive, on a counter, with its clock.
	var a_: Node3D = s.root(Vector2(-32.6,12.8),-1.6)
	s.put(a_,Vector3(0,.55,0),Vector3(2.,1.1,.7),"6a5244")
	s.put(a_,Vector3(-.3,1.16,0),Vector3(.8,.1,.55),"efe6d0")
	s.put(a_,Vector3(.7,1.3,0),Vector3(.16,.36,.16),"b8924a",.8)
	s.put(a_,Vector3(0,2.7,.2),Vector3(2.6,.7,.08),"7a5c44")
	for q in [-1,1]:
		s.put(a_,Vector3(q*1.2,1.4,.2),Vector3(.1,2.8,.1),"5a4438")
	words(a_,Vector3(0,2.7,.2),"CAPITANERIA\nArrivi: nessuno",44,"f0e0c0")
	s.wall(Vector2(-32.6,12.8),1.)
	s.seal(a_,90.)
	# The inn: two tables and the high water mark, a palm from the ground.
	var l: Node3D = s.root(Vector2(-51.6,-6.4),.5)
	for q in [-1,1]:
		s.put(l,Vector3(q*1.1,.7,.4),Vector3(1.3,.08,.8),"7a5c44")
		s.put(l,Vector3(q*1.1,.35,.4),Vector3(.16,.7,.16),"4a382e")
		s.put(l,Vector3(q*1.1+.3,.8,.4),Vector3(.2,.14,.2),"c8b890",.7)
		s.put(l,Vector3(q*1.1,.22,1.3),Vector3(.5,.44,.5),"6a5444",1)
	s.wall(Vector2(-51.6,-6.),1.5)
	s.put(l,Vector3(0,2.2,-.6),Vector3(2.8,.6,.08),"4f6a7a")
	for q in [-1,1]:
		s.put(l,Vector3(q*1.3,1.2,-.6),Vector3(.1,2.4,.1),"5a4438")
	words(l,Vector3(0,2.2,-.6),"ALTA MAREA",52,"f0e0c0")
	s.seal(l,90.)
	# Sea air, in bottles.
	var k: Node3D = s.root(Vector2(-39.6,.2),-.9)
	s.put(k,Vector3(0,.85,0),Vector3(2.2,.1,.9),"8a6a4a")
	for q in [-1,1]:
		s.put(k,Vector3(q*1.,1.2,-.4),Vector3(.1,2.4,.1),"5a4038")
		s.put(k,Vector3(q*.85,.42,0),Vector3(.1,.84,.7),"5a4038")
	s.put(k,Vector3(0,2.35,-.1),Vector3(2.5,.07,1.4),"b8a070","box",Vector3(.2,0,0))
	for i in 7:
		s.put(k,Vector3(-.85+i*.28,1.05,-.1+.2*(i%2)),Vector3(.13,.3,.13),["a0c8d0","c8d8d0","7aa8b8"][i%3],.6)
	s.wall(Vector2(-39.6,.2),1.)
	s.seal(k,70.)
	# Nets to catch the wind.
	var n: Node3D = s.root(Vector2(-62.8,15.2),1.9)
	for q in [-1,1]:
		s.put(n,Vector3(q*1.9,1.3,0),Vector3(.12,2.6,.12),"5a4438")
	for i in 9:
		s.put(n,Vector3(-1.8+i*.45,1.5,0),Vector3(.03,2.,.03),"c8bc98")
		if i<7:
			s.put(n,Vector3(0,.6+i*.3,0),Vector3(3.7,.03,.03),"c8bc98")
	s.wall(Vector2(-62.8,15.2),.9)
	s.seal(n,70.)
	# Guido's suitcase, and the pergola once he has begun it.
	var g_: Node3D = s.root(Vector2(-34.8,4.4),.2)
	s.put(g_,Vector3(0,.3,0),Vector3(1.,.6,.5),"7a4a34")
	for q in [-1,1]:
		s.put(g_,Vector3(q*.3,.3,0),Vector3(.08,.62,.52),"c8a050")
	s.wall(Vector2(-34.8,4.4),.5)
	s.seal(g_,50.)
	when("free",func():
		var r: Node3D = s.root(Vector2(-36.6,16.4),-.5)
		for x in [-1.3,1.3]:
			for z in [-.9,.9]:
				s.put(r,Vector3(x,1.2,z),Vector3(.13,2.4,.13),"8a6a4a")
				s.wall(flat_(r.transform*Vector3(x,0,z)),.15)
		for i in 5:
			s.put(r,Vector3(-1.4+i*.7,2.45,0),Vector3(.09,.09,2.4),"8a6a4a")
		for i in 6:
			s.put(r,Vector3(-1.2+i*.5,2.25-.1*(i%2),-.6+.24*i),Vector3(.2,.44,.2),"9a86c8","sphere")
		s.seal(r,80.))
	# Romilda's bench, with a real boat, small, half done.
	var b: Node3D = s.root(Vector2(-50.8,18.8),.3)
	for q in [-1,1]:
		s.put(b,Vector3(q*.9,.4,0),Vector3(.12,.8,.7),"5a4438")
	s.put(b,Vector3(0,.84,0),Vector3(2.4,.1,.6),"9a7a54")
	for i in 6:
		s.put(b,Vector3(-1.+i*.4,.03,.7+.1*(i%3)),Vector3(.22,.04,.1),"d8b888","box",Vector3(0,i,0))
	s.wall(Vector2(-50.8,18.8),1.)
	s.seal(b,60.)
	# Ida's bucket.
	var i_: Node3D = s.root(Vector2(-41.8,4.4))
	s.put(i_,Vector3(0,.24,0),Vector3(.46,.48,.46),"6a7a8a",.9)
	s.put(i_,Vector3(0,.44,0),Vector3(.38,.03,.38),"5fa8b8",1)
	s.seal(i_,40.)
	when("+altra_riva",func():
		var r: Node3D = s.root(Vector2(-70.6,9.6),1.7)
		s.put(r,Vector3(0,1.4,0),Vector3(.1,2.8,.1),"5a4438")
		s.put(r,Vector3(0,2.3,0),Vector3(2.,.5,.07),"7a5c44")
		words(r,Vector3(0,2.3,0),"ALTRA RIVA  →",44,"f0e0c0")
		s.seal(r,70.))

func flat_(p: Vector3) -> Vector2:
	return Vector2(p.x-C.x,p.z-C.y)

func ticket(p: Vector2,whole: bool) -> Node3D:
	var r: Node3D = s.root(p,atan2(50.-p.x,-15.-p.y))
	if whole:
		s.put(r,Vector3(0,1.1,-.2),Vector3(1.7,2.2,1.3),"9a4438")
		s.put(r,Vector3(0,1.5,.47),Vector3(1.1,.8,.06),"2a2430")
		s.put(r,Vector3(0,1.02,.62),Vector3(1.5,.08,.5),"c8a050")
		for i in 6:
			s.put(r,Vector3(-.85+i*.34,2.32,.5),Vector3(.34,.1,.9),"d8c8a8" if i%2 else "b85040","box",Vector3(.3,0,0))
		s.put(r,Vector3(0,2.75,.1),Vector3(1.8,.5,.1),"e0c890")
		words(r,Vector3(0,2.75,.12),"DOMANI",64,"5a2018")
		s.light(r,Vector3(0,1.9,.9),Color("ffd08a"),1.2,5.)
	else:
		s.put(r,Vector3(.2,.55,-.2),Vector3(1.7,2.2,1.3),"6a342c","box",Vector3(1.45,0,.12))
		for i in 12:
			s.put(r,Vector3(sin(i*2.4)*(.8+i*.13),.04,.7+cos(i*2.4)*(.6+i*.1)),Vector3(.24,.02,.12),"efe0c0","box",Vector3(0,i*1.3,0))
	s.seal(r,110.)
	return r

func stores_of(life):
	for p in life.FORT.stores:
		s.wall(p,1.)
		store(ticket(p,true),ticket(p,false))

func yard():
	# On the stocks, until somebody takes the wedge away.
	when("-varata",func():
		ship(bulk,SHIP,.9,Vector3(0,-PI*.5,0),sea.timber,220.)
		var r: Node3D = s.root(SHIP)
		for i in 6:
			for q in [-1,1]:
				s.put(r,Vector3(-9.+i*3.6,1.5,q*3.5),Vector3(.2,3.4,.2),"6a5040","box",Vector3(q*-.35,0,0))
		s.put(r,Vector3(-12.6,.45,0),Vector3(1.6,.9,1.3),"b89058","box",Vector3(0,0,-.3))
		words(r,Vector3(-6.,3.4,4.5),"CERTEZZA",90,"f0e0c0")
		s.seal(r,170.))
	when("+varata",func():
		# Forty steps further on, a little crooked.
		var m := ship(bulk,SHIP+Vector2(33.,1.),.6,Vector3(.12,-PI*.5-.12,.05),sea.timber,220.)
		s.light(m,Vector3(0,6.5,0),Color("ffc070"),2.,12.)
		var r: Node3D = s.root(SHIP)
		for q in [-1,1]:
			s.put(r,Vector3(12.,.03,q*.7),Vector3(24.,.08,.3),"5a4a42")
		s.seal(r,120.))
	for i in 8:
		s.wall(SHIP+Vector2(-11.+i*3.,0.),3.4)
	# The stocks, and a scaffold that nobody climbs.
	var b: Node3D = s.root(SHIP)
	for i in 7:
		s.put(b,Vector3(-11.+i*3.6,.16,0),Vector3(.6,.36,5.4),"4a3a34")
	s.seal(b,130.)
	var g_: Node3D = s.root(Vector2(33.6,-17.8),-PI*.5)
	for q in [-1,1]:
		s.put(g_,Vector3(q*2.8,1.9,0),Vector3(.32,3.9,.32),"5a4438")
		s.wall(flat_(g_.transform*Vector3(q*2.8,0,0)),.35)
	s.put(g_,Vector3(0,3.8,0),Vector3(6.4,.3,.35),"5a4438")
	s.put(g_,Vector3(0,4.5,0),Vector3(5.4,1.1,.12),"9a4438")
	words(g_,Vector3(0,4.55,0),"SI PARTE DOMANI",72,"f8e8c0")
	s.seal(g_,140.)
	for p in [Vector2(43.4,-4.6),Vector2(59.6,-24.4),Vector2(64.8,-14.6),Vector2(51.,.6)]:
		lantern(p,"ffd890")
	# Two rows of benches where one waits.
	for p in [Vector2(52.4,-2.),Vector2(57.6,-1.2)]:
		var r: Node3D = s.root(p,PI)
		s.put(r,Vector3(0,.45,0),Vector3(2.6,.1,.5),"7a5c44")
		s.put(r,Vector3(0,.8,-.24),Vector3(2.6,.5,.07),"7a5c44")
		for q in [-1,1]:
			s.put(r,Vector3(q*1.1,.22,0),Vector3(.1,.44,.45),"4a382e")
		s.wall(p,1.)
		s.seal(r,70.)
	when("held",func():
		var r: Node3D = s.root(Vector2(47.6,-7.6))
		for i in 5:
			s.put(r,Vector3(i*.95,.26,sin(i)*.3),Vector3(.7,.52,.36),["7a4a34","4f5a6a","6a5a3a"][i%3])
		s.seal(r,60.))
	when("built",func():
		var m := ship(boat,Vector2(56.6,-9.),.55,Vector3(0,.5,0),planks,90.)
		m.scale = Vector3.ONE*1.1
		var r: Node3D = s.root(Vector2(56.6,-9.),.5)
		for z in [-1.4,1.4]:
			s.put(r,Vector3(0,.3,z),Vector3(1.6,.6,.14),"5a4438")
		s.wall(Vector2(56.6,-9.),1.2)
		words(r,Vector3(.95,1.05,0),"GIOVEDÌ",40,"f0e0c0",PI*.5)
		s.seal(r,70.))

func boats():
	var rng := RandomNumberGenerator.new()
	rng.seed = 47
	for spec in [[Vector2(31.,28.6),.4,.3],[Vector2(39.6,21.),1.9,-.4],[Vector2(45.,33.4),2.6,.35],[Vector2(55.6,27.6),.9,-.3],[Vector2(58.6,16.2),2.2,.4],[Vector2(33.4,12.6),1.2,-.35],[Vector2(63.,20.),.2,.3],[Vector2(28.,25.4),2.9,-.3]]:
		ship(boat,spec[0],-.12,Vector3(0,spec[1],spec[2]),planks,110.).scale = Vector3.ONE*rng.randf_range(1.,1.35)
		s.wall(spec[0],1.4)
	# A larger one with nothing left but ribs, and one far to the north-west.
	var bones := Sea.wreck(41,14.,2.9,3.6,1.,false)
	ship(bones,Vector2(49.,38.),-.6,Vector3(0,1.4,.1),sea.timber,150.)
	ship(bones,Vector2(-62.,-26.),-.6,Vector3(.05,.5,-.2),sea.timber,150.)
	s.wall(Vector2(49.,38.),2.6)
	# The one with a different name every night, and three flags.
	ship(boat,Vector2(54.4,19.2),.0,Vector3(0,.8,0),planks,110.).scale = Vector3.ONE*1.25
	s.wall(Vector2(54.4,19.2),1.3)
	var r: Node3D = s.root(Vector2(54.4,19.2),.8)
	s.put(r,Vector3(-1.02,.72,0),Vector3(.05,.34,1.5),"efe8dc")
	s.put(r,Vector3(-1.5,.18,1.),Vector3(.3,.36,.3),"4f6a8a",.9)
	s.seal(r,70.)
	when("+barca_nome",func():
		var w: Node3D = s.root(Vector2(54.4,19.2),.8)
		words(w,Vector3(-1.06,.74,0),"QUELLI CHE MANCANO",26,"2a2430",-PI*.5)
		s.light(w,Vector3(0,1.8,0),Color("a0b0ff"),1.2,6.)
		s.seal(w,60.))
	for spec in [[Vector2(43.,16.2),"d8b848"],[Vector2(46.,14.6),"e8e4dc"],[Vector2(49.,16.2),"4f78a8"]]:
		var f: Node3D = s.root(spec[0],.2)
		s.put(f,Vector3(0,1.5,0),Vector3(.09,3.,.09),"5a4438")
		s.put(f,Vector3(.5,2.6,0),Vector3(.95,.65,.03),spec[1],"box",Vector3(0,0,-.08))
		s.wall(spec[0],.2)
		s.seal(f,90.)

func signs():
	# Waves of sand turned to stone.
	var w: Node3D = s.root(Vector2(-40.,-22.2),.5)
	for i in 6:
		s.put(w,Vector3(0,.03,-1.6+i*.6),Vector3(3.6-.2*i,.16,.2),"8a847c","box",Vector3(0,.05*sin(i*2.),0))
	s.seal(w,50.)
	# The sounding line, all of it lying down.
	var l: Node3D = s.root(Vector2(-60.8,-32.),.6)
	for i in 14:
		s.put(l,Vector3(-1.4+i*.22,.05,.3*sin(i*.9)),Vector3(.26,.05,.05),"c8b890","box",Vector3(0,-.8*cos(i*.9),0))
	s.put(l,Vector3(1.9,.14,0),Vector3(.2,.4,.2),"5a5e68",.6,Vector3(0,0,1.4))
	s.seal(l,40.)
	var c: Node3D = s.root(Vector2(-40.4,-39.8),.4)
	s.put(c,Vector3(0,.16,0),Vector3(1.1,.5,.7),"6a4a34","box",Vector3(.2,0,.15))
	s.seal(c,50.)
