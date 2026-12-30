extends RefCounted

# What is left standing on both sides of the Passo del Sale: a dead salt works
# to the west, with boats, a village and those who looked back; clay hills to
# the east, with a caravan, a whale and a house of monks. Built with the tools
# of lande_scena.gd.
const Terra = preload("res://lande_terra.gd")
const Sale = preload("res://sale_terra.gd")
const Hearth = preload("res://hearth.gd")
const Coast = preload("res://mare_scena.gd")
const WARDEN := Vector2(-44,150)
const WORKS := Vector2(-76,171)
const PUMP := Vector2(-113,143)
const HEAPS := Vector2(-119,176)
const BOATS := Vector2(-196,150)
const HAMLET := Vector2(-232,170)
const GARDEN := Vector2(-289,149)
const CARAVAN := Vector2(62,137)
const CAMP := Vector2(46,170)
const WHALE := Vector2(106,173)
const GROTTO := Vector2(136,143)
const DIGGER := Vector2(196,171)
const OASIS := Vector2(247,176)
const ABBEY := Vector2(292,147)
# Three things to look for in each of three errands: sluices to raise, people
# of the caravan to free, bones to gather.
const POINTS := [
	[Vector2(-68,161),Vector2(-105,162.5),Vector2(-145,166)],
	[Vector2(78,145.5),Vector2(113,158.5),Vector2(141.5,151)],
	[Vector2(111,162.5),Vector2(181,163.5),Vector2(236,164)],
]
var s
var land
var terra
var crust: ShaderMaterial
var timber := ShaderMaterial.new()
# What shows that something is still to be done.
var signs := []
var wheel: Node3D
var figures := []
# Houses of the hamlet: place, turn, whether broken, and the house.
var houses := []

func build(scene,grain: Texture2D,wilds):
	s = scene
	land = s.land
	terra = s.terra
	crust = Coast.crust_of(grain)
	timber.shader = preload("res://hull.gdshader")
	land.scenery.dress(timber)
	for kind in 2:
		figures.append(Coast.figure(s.stage,kind))
	warden()
	works()
	pump()
	heaps()
	boats()
	hamlet()
	garden()
	caravan()
	camp()
	whale()
	grotto()
	digger()
	oasis(wilds)
	abbey()
	errands()
	litter(grain)
	s = null
	land = null

# A lump of salt on something, or a heap of it.
func salt(r: Node3D,at: Vector3,size: Vector3,kind="stone",far:=130.,turn:=Vector3.ZERO):
	var part: MeshInstance3D = land.shape(r,at,size,"b8ab94",kind)
	part.rotation = turn
	part.material_override = crust
	part.visibility_range_end = far

func warden():
	s.cottage(WARDEN+Vector2(-1.6,-2.6),.2)
	s.campfire(WARDEN+Vector2(5.2,-.4),.4)
	var r: Node3D = s.root(WARDEN+Vector2(-4.4,3.6),.3)
	# Rakes against a rail, baskets, the last good salt.
	s.put(r,Vector3(0,1.1,0),Vector3(3.6,.1,.12),"493137")
	for q in [-1,1]:
		s.put(r,Vector3(q*1.6,.55,0),Vector3(.13,1.2,.13),"493137")
	for i in 3:
		s.put(r,Vector3(-.9+i*.8,1.05,.35),Vector3(.07,2.5,.07),"8a7a5a",1,Vector3(-.28,0,.05*i))
		s.put(r,Vector3(-.9+i*.8+.05*i,2.2,.02),Vector3(.95,.1,.12),"8a7a5a")
	for i in 3:
		s.put(r,Vector3(3.+.9*i,.35,.2*sin(i*3.)),Vector3(.85,.7,.85),"7a6248",1.15)
		salt(r,Vector3(3.+.9*i,.76,.2*sin(i*3.)),Vector3(.8,.5,.8),"stone",60.)
	s.wall_at(r,Vector3.ZERO,1.)
	s.wall_at(r,Vector3(3.9,0,0),1.3)
	s.seal(r,110.)

# Long roofs without walls, where the salt was dried and weighed.
func works():
	var r: Node3D = s.root(WORKS,.1)
	for q in [-1,1]:
		var x: float = q*4.6
		for i in 4:
			for side in [-1.6,1.6]:
				s.put(r,Vector3(x+side,1.35,-5.4+i*3.),Vector3(.24,2.9,.24),"493137","box",Vector3(0,0,.03*sin(i*3.+side)))
			s.wall_at(r,Vector3(x-1.6,0,-5.4+i*3.),.4)
			s.wall_at(r,Vector3(x+1.6,0,-5.4+i*3.),.4)
			s.put(r,Vector3(x,2.75,-5.4+i*3.),Vector3(3.8,.2,.2),"493137")
		for side in [-1,1]:
			for i in 7:
				if (i*3+q+side)%5==0:
					continue
				s.put(r,Vector3(x+side*1.05,3.35,-5.6+i*1.5),Vector3(2.5,.09,1.42),"5a4a48" if i%2 else "4c3f42","box",Vector3(.02*sin(i*5.),0,-side*.52))
		for i in 3:
			salt(r,Vector3(x,.25,-4.4+i*3.),Vector3(2.,1.5+.3*sin(i*2.+q),2.2))
			s.wall_at(r,Vector3(x,0,-4.4+i*3.),1.1)
	# The scales, too big for honest weights.
	s.put(r,Vector3(0,1.9,-3.6),Vector3(.3,4.,.3),"342730")
	s.put(r,Vector3(0,3.7,-3.6),Vector3(3.4,.18,.18),"27232b","box",Vector3(0,0,.16))
	for q in [-1,1]:
		var y: float = 3.7+q*.27
		s.put(r,Vector3(q*1.6,y-.75,-3.6),Vector3(.05,1.5,.05),"27232b")
		s.put(r,Vector3(q*1.6,y-1.5,-3.6),Vector3(1.2,.12,1.2),"5a5058",1.2)
	salt(r,Vector3(-1.6,2.1,-3.6),Vector3(.9,.6,.9),"stone",80.)
	s.wall_at(r,Vector3(0,0,-3.6),.6)
	s.seal(r,150.)
	s.chest(WORKS+Vector2(.4,1.6),27)

# The pump that kept the sea moving. There is no sea, and it still turns.
func pump():
	var r: Node3D = s.root(PUMP,.5)
	for i in 4:
		var a := i*TAU/4.+PI*.25
		var foot := Vector3(sin(a)*2.5,0,cos(a)*2.5)
		var head := Vector3(sin(a)*.5,8.6,cos(a)*.5)
		var way := head-foot
		s.put(r,(foot+head)*.5,Vector3(.26,way.length(),.26),"4c3f42","box",Basis(Quaternion(Vector3.UP,way.normalized())).get_euler())
		var b := a+TAU/4.
		for k in 3:
			var h := .2+k*.27
			var p := foot.lerp(head,h)
			var q := Vector3(sin(b)*2.5,0,cos(b)*2.5).lerp(Vector3(sin(b)*.5,8.6,cos(b)*.5),h)
			s.put(r,(p+q)*.5,Vector3(.14,p.distance_to(q),.14),"5a4a48","box",Basis(Quaternion(Vector3.UP,(q-p).normalized())).get_euler())
		s.wall_at(r,foot,.5)
	s.put(r,Vector3(0,8.8,0),Vector3(1.5,.5,1.9),"493137")
	s.put(r,Vector3(0,9.3,-2.2),Vector3(.08,1.3,1.7),"5a4a48")
	s.put(r,Vector3(0,9.1,-.9),Vector3(.12,.12,2.2),"342730")
	s.put(r,Vector3(0,.5,0),Vector3(2.2,1.3,2.2),"676379",.95)
	salt(r,Vector3(.7,.3,1.1),Vector3(1.8,1.,1.2))
	s.wall_at(r,Vector3.ZERO,1.4)
	s.seal(r,190.)
	wheel = Node3D.new()
	r.add_child(wheel)
	wheel.position = Vector3(0,9.1,1.35)
	for k in 8:
		var turn := Basis(Vector3.BACK,k*TAU/8.)
		if k!=3:
			s.put(wheel,turn*Vector3(0,1.9,0),Vector3(.75,2.5,.06),"6a5a5a" if k%2 else "5a4a48","box",(turn*Basis(Vector3.UP,.5)).get_euler())
		s.put(wheel,turn*Vector3(0,.8,0),Vector3(.09,1.6,.09),"342730","box",turn.get_euler())
	s.seal(wheel,190.)

func heaps():
	var r: Node3D = s.root(HEAPS)
	for spec in [Vector3(-4.6,4.6,-3.4),Vector3(1.6,6.,-4.4),Vector3(6.,3.6,-1.4),Vector3(-5.4,2.8,2.4),Vector3(5.4,2.2,3.4)]:
		var cone := CylinderMesh.new()
		cone.top_radius = .16*spec.y
		cone.bottom_radius = .72*spec.y
		cone.height = spec.y
		cone.radial_segments = 11
		cone.rings = 1
		var heap := MeshInstance3D.new()
		heap.mesh = cone
		r.add_child(heap)
		heap.position = Vector3(spec.x,spec.y*.5-.5,spec.z)
		heap.material_override = crust
		heap.visibility_range_end = 190.
		salt(r,Vector3(spec.x,spec.y-.55,spec.z),Vector3(.52,.3,.52)*spec.y,"stone",190.)
		s.wall_at(r,Vector3(spec.x,0,spec.z),.66*spec.y)
	# A barrow left halfway up the plank.
	s.put(r,Vector3(-.9,.7,-.4),Vector3(.6,.08,5.),"5a4a48","box",Vector3(.3,0,0))
	s.put(r,Vector3(-.9,1.45,-1.6),Vector3(.8,.4,1.),"493137","box",Vector3(.3,0,.05))
	s.put(r,Vector3(-.9,1.4,-2.3),Vector3(.1,.5,.5),"27232b","box",Vector3(.8,0,0))
	s.wall_at(r,Vector3(-.9,0,-1.6),.8)
	s.seal(r,110.)
	s.chest(HEAPS+Vector2(2.4,.8),28)

func ship(mesh: Mesh,p: Vector2,sink: float,turn: Vector3,length: float,girth: float,size:=1.):
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = timber
	s.stage.add_child(node)
	node.position = s.spot(p)-Vector3.UP*sink
	node.rotation = turn
	node.scale = Vector3.ONE*size
	node.visibility_range_end = 210.
	for k in 5:
		var t := (k-2)/2.
		var q := Vector2(0,t*length*.38).rotated(-turn.y)
		s.wall(p+q,girth*(1.-.4*t*t))

func boats():
	var big: ArrayMesh = Coast.wreck(31,17.,3.,4.8,.28,true)
	var small: ArrayMesh = Coast.wreck(35,8.5,1.7,2.2,.2,false)
	ship(big,BOATS+Vector2(-2,-5.4),1.,Vector3(.04,1.35,.2),17.,2.8)
	ship(small,BOATS+Vector2(8.6,-1.2),.5,Vector3(-.04,.5,-.35),8.5,1.6)
	ship(small,BOATS+Vector2(-10.6,3.2),.5,Vector3(.05,2.4,.3),8.5,1.6,.9)
	s.net(BOATS+Vector2(4.4,4.6),.4)
	s.chest(BOATS+Vector2(1.,-1.),29)

# The wind brought the salt up to the windows, then over the roofs.
func hamlet():
	for spec in [[Vector2(-7.5,-5.6),.6,false],[Vector2(3.4,-8.2),-.2,true],[Vector2(9.6,4.2),-1.3,true],[Vector2(-9.4,5.4),1.9,true]]:
		var house: Node3D = s.cottage(HAMLET+spec[0],spec[1],spec[2])
		houses.append([HAMLET+spec[0],spec[1],spec[2],house])
		for i in 7:
			var q := -1. if i%2 else 1.
			salt(house,Vector3(q*(2.9+.3*sin(i*4.)),.4+.2*sin(i*2.),-2.6+i*.85),Vector3(2.,1.6+.8*sin(i*3.),1.7))
		for i in 4:
			salt(house,Vector3(-2.2+i*1.5,.3,-3.1),Vector3(1.9,1.8+.6*sin(i*2.),1.4))
		salt(house,Vector3(1.4,.3,3.1),Vector3(2.2,.9,1.2))
	var r: Node3D = s.root(HAMLET+Vector2(0,2.6))
	for i in 10:
		var a := i*TAU/10.
		s.put(r,Vector3(sin(a)*1.2,.35,cos(a)*1.2),Vector3(.8,.8,.4),"5a5868","box",Vector3(0,a,0))
	salt(r,Vector3(0,.55,0),Vector3(2.1,.7,2.1))
	s.wall_at(r,Vector3.ZERO,1.6)
	s.seal(r,90.)
	s.chest(HAMLET+Vector2(-3.2,-6.6),30)
	stand([[HAMLET+Vector2(2.6,7.4),2.2],[HAMLET+Vector2(4.,8.),2.4],[HAMLET+Vector2(-4.2,7.6),1.8]])

# Those who looked back, wherever they were.
func stand(list: Array):
	for kind in 2:
		var row := []
		for i in list.size():
			if i%2==kind:
				var size := .92+.05*(i%4)
				row.append(Transform3D(Basis(Vector3.UP,list[i][1]).scaled(Vector3.ONE*size),s.spot(list[i][0])))
				s.wall(list[i][0],.5)
		if row:
			s.scatter(figures[kind],row,0.,120.).material_override = crust

# A wedding, they say. The bride was the first to turn.
func garden():
	var r: Node3D = s.root(GARDEN)
	for k in 3:
		s.put(r,Vector3(0,.1+k*.28,-5.4),Vector3(6.4-k*1.3,.32,3.6-k*.8),"676379" if k%2 else "5a5868")
	for q in [-1,1]:
		s.put(r,Vector3(q*2.2,2.6,-5.9),Vector3(.36,4.2,.36),"8d8279",.85)
		s.wall_at(r,Vector3(q*2.2,0,-5.6),1.)
		salt(r,Vector3(q*2.2,.6,-5.5),Vector3(1.2,1.1,1.2))
	for i in 9:
		var a := -PI*.5+i*PI/8.
		s.put(r,Vector3(sin(a)*2.2,4.6+cos(a)*1.5,-5.9),Vector3(.95,.34,.4),"8d8279","box",Vector3(0,0,-a))
	s.wall_at(r,Vector3(0,0,-5.6),1.5)
	s.light(r,Vector3(0,2.4,-4.6),Color("a8c8ff"),1.3,9.)
	s.seal(r,150.)
	var guests := [[GARDEN+Vector2(-.75,-3.4),.2],[GARDEN+Vector2(.75,-3.4),-.1]]
	for i in 18:
		var side := -1. if i%2 else 1.
		guests.append([GARDEN+Vector2(side*(2.7+1.6*(i%3)+.3*sin(i*5.)),-1.4+1.35*(i/3)+.3*cos(i*3.)),.5*sin(i*7.)])
	stand(guests)
	s.chest(GARDEN+Vector2(5.2,-6.2),31)

func caravan():
	s.cenere.s = s
	s.cenere.wagon(CARAVAN+Vector2(-4.,-1.4),.9,false)
	s.cenere.wagon(CARAVAN+Vector2(1.6,-3.8),1.3,false)
	s.cenere.wagon(CARAVAN+Vector2(6.8,.2),2.1,true)
	s.cenere.s = null
	s.barrel_stack(CARAVAN+Vector2(-.6,2.6),1.1)
	var r: Node3D = s.root(CARAVAN)
	for i in 5:
		salt(r,Vector3(-4.6+i*2.7,.1,-1.6-1.4*absf(sin(i*2.))),Vector3(2.4,1.1+.4*sin(i*3.),1.8))
	s.chest(CARAVAN+Vector2(3.6,-6.4),32)

func camp():
	s.tent(CAMP+Vector2(-2.6,-3.2),.4)
	s.tent(CAMP+Vector2(3.2,-3.4),-.5)
	s.campfire(CAMP+Vector2(1.,1.6),.5)
	s.barrel_stack(CAMP+Vector2(5.6,1.2),.7)

func limb(r: Node3D,a: Vector3,b: Vector3,thick: float,tint: String):
	s.put(r,(a+b)*.5,Vector3(thick,a.distance_to(b)*1.06,thick*.8),tint,1,Basis(Quaternion(Vector3.UP,(b-a).normalized())).get_euler())

# It swam here once. One walks in at the mouth and out at the tail.
func whale():
	var r: Node3D = s.root(WHALE,-.5)
	var last := Vector3.ZERO
	for i in 15:
		var t := i/14.
		var p := Vector3(1.1*sin(t*2.6),4.9*pow(1.-t,.55)+.25,-8.+t*20.)
		if i:
			limb(r,last,p,.5*(1.-.6*t),"a3957f")
		s.put(r,p+Vector3(0,.3*(1.-t),0),Vector3(.5*(1.-.5*t),1.3*(1.-.6*t),.9*(1.-.5*t)),"b8ab94","stone")
		last = p
		if i<10:
			for q in [-1,1]:
				if i==6 and q>0:
					continue
				var wide := 2.9*sin(.55+t*2.6)
				var old := p
				for k in range(1,6):
					var a := k/5.*(2.6 if (i+q)%4 else 1.9)
					var next := Vector3(p.x+q*sin(a)*wide*1.15,p.y*(.5+.5*cos(a)),p.z+.12*k)
					limb(r,old,next,.3-.03*k,"b8ab94" if k%2 else "a3957f")
					old = next
				if old.y<1.4:
					s.wall_at(r,Vector3(old.x,0,old.z),.5)
	# The skull, long as a boat, jaws open on the sand.
	for q in [-1,1]:
		limb(r,Vector3(q*.7,3.6,-8.6),Vector3(q*1.9,1.6,-11.),.7,"a3957f")
		limb(r,Vector3(q*1.9,1.6,-11.),Vector3(q*1.2,.5,-15.),.55,"b8ab94")
		limb(r,Vector3(q*2.5,.7,-9.4),Vector3(q*3.1,.2,-12.6),.42,"8a8073")
		limb(r,Vector3(q*3.1,.2,-12.6),Vector3(q*1.8,.2,-16.),.36,"8a8073")
		s.wall_at(r,Vector3(q*2.1,0,-11.4),.8)
		s.wall_at(r,Vector3(q*1.7,0,-14.4),.8)
	s.put(r,Vector3(0,4.3,-9.6),Vector3(3.4,1.9,3.6),"b8ab94","sphere",Vector3(.5,0,0))
	s.put(r,Vector3(0,3.,-11.6),Vector3(1.7,.8,4.6),"a3957f","sphere",Vector3(.45,0,0))
	s.seal(r,220.)
	s.chest(WHALE+Vector2(-1.2,-2.2),33)

func grotto():
	var r: Node3D = s.root(GROTTO,-.2)
	for i in 9:
		var a := -1.35+i*.34
		var h: float = 3.6+1.4*cos(a)
		s.put(r,Vector3(sin(a)*5.4,h*.42,-2.-cos(a)*3.6),Vector3(3.4,h*1.5,3.2),"6e4c44" if i%2 else "5a3f3c","stone",Vector3(.1*sin(i*3.),i,.1*cos(i*2.)))
		s.wall_at(r,Vector3(sin(a)*5.4,0,-2.-cos(a)*3.6),1.6)
	s.put(r,Vector3(0,5.5,-3.4),Vector3(10.5,2.8,6.4),"6e4c44","stone",Vector3(.1,0,.05))
	var glow := StandardMaterial3D.new()
	glow.albedo_color = Color("9fd8e8")
	glow.roughness = .12
	glow.emission_enabled = true
	glow.emission = Color("3ab8d8")
	glow.emission_energy_multiplier = .55
	for i in 13:
		var a := -1.3+i*.21
		var part: MeshInstance3D = land.shape(r,Vector3(sin(a)*4.2,.5+.3*sin(i*3.),-2.-cos(a)*2.4),Vector3(.42,1.6+1.1*absf(sin(i*2.3)),.36),"9fd8e8",0)
		part.rotation = Vector3(.5*cos(a),i,-.55*sin(a))
		part.material_override = glow
		part.visibility_range_end = 90.
	s.light(r,Vector3(0,1.8,-2.6),Color("6fe0ff"),2.4,9.)
	s.seal(r,150.)

func digger():
	s.tent(DIGGER+Vector2(-2.8,-3.),.7)
	s.campfire(DIGGER+Vector2(1.4,-1.6),.4)
	var r: Node3D = s.root(DIGGER+Vector2(4.4,1.6),-.4)
	# Bones laid out by size, each with its label.
	s.put(r,Vector3(0,.75,0),Vector3(3.8,.12,1.5),"5a4a48")
	for q in [-1,1]:
		s.put(r,Vector3(q*1.6,.35,0),Vector3(.14,.8,1.2),"493137")
	for i in 7:
		s.put(r,Vector3(-1.5+i*.5,.88,0),Vector3(.13,.13,.35+.13*i),"b8ab94" if i%2 else "a3957f",1,Vector3(PI*.5,.1*sin(i*4.),0))
	limb(r,Vector3(-2.6,0,1.4),Vector3(-2.2,3.1,1.),.34,"b8ab94")
	limb(r,Vector3(-2.2,3.1,1.),Vector3(-.9,4.2,.7),.24,"a3957f")
	s.wall_at(r,Vector3(-.8,0,0),1.1)
	s.wall_at(r,Vector3(.8,0,0),1.1)
	s.seal(r,110.)

# Water nobody has explained, and a little green around it.
func oasis(wilds):
	var r: Node3D = s.root(OASIS+Vector2(0,-1.))
	var pool: MeshInstance3D = land.shape(r,Vector3(0,.1,0),Vector3(8.4,.06,6.2),"27465a",1)
	var water := StandardMaterial3D.new()
	water.albedo_color = Color("16323a")
	water.metallic = .4
	water.roughness = .08
	pool.material_override = water
	pool.visibility_range_end = 130.
	for i in 17:
		var a := i*TAU/17.
		s.put(r,Vector3(sin(a)*4.4,.1,cos(a)*3.3),Vector3(1.3,.6+.25*sin(i*3.),1.1),"62594f" if i%2 else "6f665c","stone",Vector3(0,i,0))
	for k in 5:
		s.wall_at(r,Vector3(-2.6+k*1.3,0,0),2.5-.3*absf(k-2.))
	s.light(r,Vector3(0,1.4,0),Color("8fe0c8"),1.1,8.)
	s.seal(r,100.)
	var tree: ArrayMesh = s.crown(wilds,"oak",false)
	var thin: ArrayMesh = s.crown(wilds,"oak",true)
	var where := []
	for i in 6:
		var a := .5+i*1.02
		var p := OASIS+Vector2(sin(a)*6.4,-1.+cos(a)*5.)
		if terra.track(p.x,p.y)>.02:
			continue
		where.append(Transform3D(Basis(Vector3.UP,i*2.).scaled(Vector3.ONE*(.62+.08*(i%3))),s.spot(p)-Vector3.UP*.15))
		s.wall(p,.5)
	s.scatter(tree,where,0.,46.).material_override = land.canopy
	s.scatter(thin,where,46.,190.).material_override = land.canopy

# They prayed for rain in shifts, day and night, until the last one slept.
func abbey():
	var r: Node3D = s.root(ABBEY,.1)
	s.put(r,Vector3(0,3.,-7.6),Vector3(11.,6.4,1.1),"8a6a5c")
	s.put(r,Vector3(0,6.9,-7.6),Vector3(4.6,2.,1.),"8a6a5c")
	s.put(r,Vector3(0,8.3,-7.6),Vector3(3.,1.2,.9),"77594f")
	s.put(r,Vector3(0,7.1,-7.03),Vector3(1.3,1.6,.1),"120b09")
	s.put(r,Vector3(0,7.,-6.95),Vector3(.75,.8,.5),"8c5422",.5)
	s.put(r,Vector3(0,1.5,-7.),Vector3(1.8,3.,.2),"120b09")
	for q in [-1,1]:
		s.put(r,Vector3(q*1.1,1.6,-6.95),Vector3(.3,3.3,.3),"a08f84")
	s.put(r,Vector3(0,3.3,-6.95),Vector3(2.6,.3,.35),"a08f84")
	s.fence(r,Vector3(-5.2,0,-7.6),Vector3(5.2,0,-7.6),1.)
	# The cloister: some arches still in their place.
	for q in [-1,1]:
		for i in 5:
			var z := -5.4+i*2.6
			var whole: bool = (i+q)%4!=0
			s.put(r,Vector3(q*5.4,1.3 if whole else .5,z),Vector3(.5,2.7 if whole else 1.1,.5),"a08f84",.9)
			s.wall_at(r,Vector3(q*5.4,0,z),.5)
			if whole:
				s.put(r,Vector3(q*5.4,2.75,z),Vector3(.8,.24,.8),"8a6a5c")
				if i<4 and (i+1+q)%4!=0:
					s.put(r,Vector3(q*5.4,3.1,z+1.3),Vector3(.7,.5,3.1),"8a6a5c")
		s.put(r,Vector3(q*7.4,1.1,-2.),Vector3(.7,2.6,9.),"77594f")
		s.fence(r,Vector3(q*7.4,0,-6.2),Vector3(q*7.4,0,2.2),.7)
	# Kneeling stones, in rows, worn hollow.
	for i in 12:
		s.put(r,Vector3(-2.7+1.8*(i%4),.12,-4.4+1.7*(i/4)),Vector3(.8,.24,.6),"77594f")
	for i in 5:
		salt(r,Vector3(6.4*(1. if i%2 else -1.),.2,-5.5+i*1.9),Vector3(1.6,1.2,1.8))
	s.light(r,Vector3(0,2.4,-5.8),Color("ffc070"),1.6,9.)
	s.seal(r,190.)

func errands():
	# Sluices: the posts stay, the board goes up.
	var boards := []
	for i in 3:
		var p: Vector2 = POINTS[0][i]
		var r: Node3D = s.root(p,.4*sin(i*3.))
		for q in [-1,1]:
			s.put(r,Vector3(q*.95,1.,0),Vector3(.24,2.4,.26),"493137")
			s.put(r,Vector3(q*1.9,.2,0),Vector3(1.7,.9,.7),"676379","stone")
		s.put(r,Vector3(0,2.15,0),Vector3(2.5,.22,.3),"493137")
		s.seal(r,110.)
		s.wall(p-Vector2(0,.1),.8)
		var board := Node3D.new()
		r.add_child(board)
		s.put(board,Vector3(0,.55,0),Vector3(1.7,1.2,.12),"5a4a48")
		s.put(board,Vector3(0,1.5,0),Vector3(.12,1.4,.14),"27232b")
		s.seal(board,110.)
		boards.append(board)
	signs.append(boards)
	var people := []
	for i in 3:
		var node := MeshInstance3D.new()
		node.mesh = figures[0]
		node.material_override = crust
		s.stage.add_child(node)
		node.position = s.spot(POINTS[1][i])
		node.rotation.y = 2.+i
		s.light(node,Vector3(0,1.3,-.5),Color("ffb878"),1.,4.)
		people.append(node)
	signs.append(people)
	var bones := []
	for i in 3:
		var r: Node3D = s.root(POINTS[2][i],i*2.)
		limb(r,Vector3(-.5,-.1,0),Vector3(-.3,1.1,.1),.24,"d8ccb0")
		limb(r,Vector3(-.3,1.1,.1),Vector3(.5,1.7,.1),.18,"b8ab94")
		s.put(r,Vector3(.4,.2,.3),Vector3(.7,.5,.5),"d8ccb0","sphere")
		s.light(r,Vector3(0,1.,.4),Color("ffe2a8"),1.2,4.5)
		s.seal(r,80.)
		bones.append(r)
	signs.append(bones)

# Room between the tracks and the places, on the level part.
func spare(p: Vector2,margin: float) -> bool:
	if absf(p.x)<Sale.CLIFF+3. or absf(p.x)>322. or p.y<Sale.NEAR+2. or p.y>Sale.FAR-2. or terra.track(p.x,p.y)>.05:
		return false
	for pad in Sale.PADS:
		if Vector2(pad.x,pad.y).distance_to(p)<pad.z+margin:
			return false
	for list in POINTS:
		for q in list:
			if q.distance_to(p)<3.+margin:
				return false
	return true

# Crystals and lone statues in the west, pillars of clay with a stone for a
# hat in the east.
func litter(grain: Texture2D):
	var rng := RandomNumberGenerator.new()
	rng.seed = 91
	var crag := ShaderMaterial.new()
	crag.shader = preload("res://boulder.gdshader")
	crag.set_shader_parameter("grain",grain)
	crag.set_shader_parameter("cast",Vector3(1.35,.86,.72))
	crag.set_shader_parameter("green",0.)
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 5:
		var spike := CylinderMesh.new()
		spike.top_radius = .02
		spike.bottom_radius = .17-.02*k
		spike.height = 1.3-.18*k
		spike.radial_segments = 5
		spike.rings = 0
		tool.append_from(spike,0,Transform3D(Basis.from_euler(Vector3(.5*sin(k*2.4)*minf(1.,k),0,.5*cos(k*2.4)*minf(1.,k))),Vector3(.3*cos(k*2.4)*minf(1.,k),.42-.05*k,.3*sin(k*2.4)*minf(1.,k))))
	var crystal := tool.commit()
	var pillar := SurfaceTool.new()
	pillar.begin(Mesh.PRIMITIVE_TRIANGLES)
	pillar.set_smooth_group(-1)
	var rings := []
	for k in 7:
		var ring := []
		var r: float = [1.15,.84,.66,.7,.5,.4,.46][k]
		for i in 8:
			var a := i*TAU/8.+.12*k
			ring.append(Vector3(sin(a)*r*rng.randf_range(.82,1.14)+.09*sin(k*1.3),-.4+k*.72,cos(a)*r*rng.randf_range(.82,1.14)+.08*cos(k*1.7)))
		rings.append(ring)
	for k in 6:
		for i in 8:
			var j := (i+1)%8
			for p in [rings[k][i],rings[k+1][i],rings[k][j],rings[k+1][i],rings[k+1][j],rings[k][j]]:
				pillar.add_vertex(p)
	pillar.generate_normals()
	pillar.append_from(s.rock(93),0,Transform3D(Basis.from_scale(Vector3(2.2,.8,1.9)),Vector3(.15,4.2,0)))
	var shapes := [crystal,pillar.commit(),s.rock(91),s.rock(92),figures[0]]
	var plots := {}
	for i in 1500:
		var p := Vector2(rng.randf_range(-322.,322.),rng.randf_range(Sale.NEAR,Sale.FAR))
		if not spare(p,1.2):
			continue
		var west := p.x<0.
		var kind := 0
		var dice := rng.randf()
		if west:
			if dice>.62:
				continue
			kind = 0 if dice<.44 else (3 if dice<.58 else 4)
		else:
			if dice>.7:
				continue
			kind = 1 if dice<.2 else 2+i%2
		var size: float = [rng.randf_range(.7,1.7),rng.randf_range(.7,1.5),rng.randf_range(.7,2.1),rng.randf_range(.5,1.3),rng.randf_range(.92,1.05)][kind]
		s.wall(p,[.4,.9,.46,.46,.5][kind]*size)
		var slot := Vector3i(floori(p.x/36.),floori(p.y/36.),kind)
		if not plots.has(slot):
			plots[slot] = []
		var lean := Basis.from_euler(Vector3(rng.randf_range(-.08,.08),rng.randf()*TAU if kind<4 else rng.randf_range(-.3,.3)-PI*.5,rng.randf_range(-.08,.08)))
		plots[slot].append(Transform3D(lean.scaled_local(Vector3.ONE*size),s.spot(p)))
	for slot in plots:
		s.scatter(shapes[slot.z],plots[slot],0.,130. if slot.z==1 else 95.).material_override = crust if slot.z in [0,4] else crag
