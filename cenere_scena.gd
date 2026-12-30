extends RefCounted

# What is left standing in the ash on both sides of the grave road: dunes,
# bones and a foundry to the west, broken ground, a village and black glass to
# the east. Built with the tools of lande_scena.gd.
const Terra = preload("res://lande_terra.gd")
const Cenere = preload("res://cenere_terra.gd")
const Hearth = preload("res://hearth.gd")
const OSSUARY := Vector2(-60,-70)
const CARVER := Vector2(-44,-112)
const FOUNDRY := Vector2(-112,-92)
const EMBERWOOD := Vector2(-186,-73)
const TRENCH := Vector2(-234,-116)
const FORT := Vector2(-290,-85)
const WAGONS := Vector2(56,-72)
const CARRIER := Vector2(44,-118)
const CHURCH := Vector2(106,-120)
const RIFT := Vector2(158,-77)
const VILLAGE := Vector2(212,-103)
const QUARRY := Vector2(266,-71)
const COLOSSUS := Vector2(298,-119)
# Three things to look for in each of three errands: stones to read, fires to
# put out, black glass to gather.
const POINTS := [
	[Vector2(-64.5,-76.5),Vector2(-116.5,-100),Vector2(-182,-79.5)],
	[Vector2(61,-78),Vector2(100,-112),Vector2(152,-83)],
	[Vector2(259,-75),Vector2(273,-71.5),Vector2(292.5,-124.5)],
]
const LINES := ["Anselma\nfornaia","Duccio\nche rideva","I due gemelli\nPiero e Pia"]
var s
var land
var terra
# What shows that something is still to be done: fires and splinters.
var signs := []
# Houses of the village: place, turn, whether burnt, and the house.
var houses := []

func build(scene,grain: Texture2D,wilds):
	s = scene
	land = s.land
	terra = s.terra
	ossuary()
	carver()
	foundry()
	trench()
	fort()
	wagons()
	carrier()
	church()
	rift()
	village()
	quarry()
	colossus()
	errands()
	burnt_wood(wilds)
	litter(grain)
	s = null
	land = null

# A hole full of dark and the bones that would not fit.
func ossuary():
	var r: Node3D = s.root(OSSUARY)
	var ground := "6f665c"
	s.put(r,Vector3(0,1.5,-5.2),Vector3(7.2,3.4,1.1),ground)
	for q in [-1,1]:
		s.put(r,Vector3(q*3.7,1.3,-3.4),Vector3(1.,3.,4.4),"62594f")
		s.fence(r,Vector3(q*3.7,0,-5.2),Vector3(q*3.7,0,-1.6),.8)
	s.put(r,Vector3(0,3.4,-4.),Vector3(8.6,.5,3.8),"4c4540","box",Vector3(.06,0,.03))
	s.fence(r,Vector3(-3,0,-5.),Vector3(3,0,-5.),.9)
	# Rows of skulls, one on the other.
	for y in 4:
		for i in 11:
			var x := -3.+i*.6+.3*(y%2)
			s.put(r,Vector3(x,.35+y*.52,-4.45+.05*sin(i*7.+y)),Vector3(.5,.52,.5),"b8ab94" if (i+y)%3 else "a3957f","sphere")
			if y<3 and i%2:
				s.put(r,Vector3(x,.36+y*.52,-4.2),Vector3(.3,.09,.08),"14100f")
	for i in 16:
		var a := i*2.4
		var gap := 1.4+.24*i
		s.put(r,Vector3(sin(a)*gap,.12,1.2+cos(a)*gap*.8),Vector3(.1,.1,.75),"b8ab94",1,Vector3(PI*.5,a*3.,0))
	for q in [-1,1]:
		s.put(r,Vector3(q*2.9,.9,-1.2),Vector3(.26,.5,.26),"d8ccb0",1)
		s.put(r,Vector3(q*2.9,1.22,-1.2),Vector3(.08,.16,.08),"ffcb78",1)
		s.put(r,Vector3(q*2.9,.35,-1.2),Vector3(.7,.7,.7),"4c4540")
	s.light(r,Vector3(0,1.7,-1.6),Color("ffa860"),1.7,8.)
	s.seal(r,140.)
	s.chest(OSSUARY+Vector2(4.6,1.8),19)

func slab(r: Node3D,p: Vector3,tall: float,tint: String,lean:=0.,turn:=0.):
	s.put(r,p+Vector3(0,tall*.5-.1,0),Vector3(.95,tall,.24),tint,"box",Vector3(lean,turn,lean*.6))
	s.put(r,p+Vector3(0,tall-.1,0),Vector3(.95,.3,.24),tint,1,Vector3(PI*.5+lean,turn,lean*.6))

func carver():
	s.cottage(CARVER+Vector2(-2,-2.4),.25)
	s.campfire(CARVER+Vector2(5.4,.8),.4)
	# Stones waiting for a name, in rows, all blank.
	var r: Node3D = s.root(CARVER+Vector2(-3.4,5.2))
	for i in 5:
		slab(r,Vector3(-2.8+i*1.35,0,.3*sin(i*2.)),1.1+.2*(i%3),"8d8279" if i%2 else "74707e",-.12)
		s.wall_at(r,Vector3(-2.8+i*1.35,0,0),.5)
	s.put(r,Vector3(4.2,.4,-.4),Vector3(2.2,.8,.9),"493137")
	s.put(r,Vector3(4.2,.95,-.4),Vector3(1.6,.26,.8),"8d8279")
	s.wall_at(r,Vector3(4.2,0,-.4),1.)
	s.seal(r,110.)

# Here they melted the bells of three valleys.
func foundry():
	var r: Node3D = s.root(FOUNDRY,.15)
	for i in 5:
		s.put(r,Vector3(-3.6,.6+i*1.5,-4.6),Vector3(4.6-i*.75,1.55,4.6-i*.75),"4a3230" if i%2 else "5e3c33",.9)
	s.put(r,Vector3(-3.6,8.9,-4.6),Vector3(1.5,2.6,1.5),"3a2a28",.94)
	s.put(r,Vector3(-3.6,.9,-2.3),Vector3(1.7,1.7,.7),"120b09")
	Hearth.coals(r,Vector3(-3.6,.4,-1.9),.55)
	s.light(r,Vector3(-3.6,1.2,-.8),Color("ff7a30"),2.4,10.)
	s.wall_at(r,Vector3(-3.6,0,-4.6),2.8)
	# The mould in its pit, and the bell that cracked in it.
	for i in 14:
		var a := i*TAU/14.
		s.put(r,Vector3(3.4+sin(a)*2.5,.12,-3.4+cos(a)*2.5),Vector3(1.2,.5,.6),"5a5058","box",Vector3(0,a,0))
	s.put(r,Vector3(3.4,.06,-3.4),Vector3(4.4,.12,4.4),"0d0a0a",1)
	for k in 4:
		s.put(r,Vector3(3.4,.5+k*.62,-3.4),Vector3([2.9,2.4,2.1,1.7][k],.66,[2.9,2.4,2.1,1.7][k]),"8c5422",[.84,.88,.82,.5][k])
	s.put(r,Vector3(3.4,2.9,-3.4),Vector3(.5,.4,.5),"8c5422")
	s.put(r,Vector3(4.45,1.,-2.45),Vector3(.12,1.7,.5),"160d08","box",Vector3(.2,-.8,.15))
	for q in [-1,1]:
		s.put(r,Vector3(3.4+q*2.9,2.4,-3.4),Vector3(.34,5.2,.34),"342730","box",Vector3(0,0,q*.12))
	s.put(r,Vector3(3.4,4.9,-3.4),Vector3(6.2,.36,.36),"342730")
	s.wall_at(r,Vector3(3.4,0,-3.4),2.7)
	# Broken bells in a heap, mouths open.
	for i in 5:
		s.put(r,Vector3(-7.+i*.9,.5+.3*(i%2),3.6+.8*sin(i*2.)),Vector3(1.2,1.2,1.2),"7a4a20" if i%2 else "8c5422",.45,Vector3(1.2+i,i*1.3,.4))
	s.wall_at(r,Vector3(-5.4,0,3.6),1.9)
	s.seal(r,190.)
	s.fume(FOUNDRY+Vector2(-4.2,-4.1),10.)
	s.chest(FOUNDRY+Vector2(6.8,3.),20)

func trench():
	var r: Node3D = s.root(TRENCH,-.2)
	# Two long pits; who dug them went away before the end.
	for q in [-1,1]:
		s.put(r,Vector3(q*3.8,.05,-1.),Vector3(3.,.1,11.),"0f0d0e")
		for i in 9:
			s.put(r,Vector3(q*5.8,.3,-6.+i*1.3),Vector3(1.6,1.1,1.6),"322c2c","stone",Vector3(0,i,0))
			if i<7:
				s.put(r,Vector3(q*3.8+.2*sin(i*3.),.2,-5.6+i*1.45),Vector3(.62,.4,1.9),"8a8073" if i%2 else "776e64","sphere",Vector3(0,PI*.5+.2*sin(i*5.),0))
		s.fence(r,Vector3(q*4.6,0,-6.),Vector3(q*4.6,0,4.4),1.6)
	for i in 6:
		var p := Vector3(-6.+i*2.4,0,-8.)
		s.put(r,p+Vector3(0,.9,0),Vector3(.16,2.1,.16),"342730","box",Vector3(0,0,.1*sin(i*3.)))
		s.put(r,p+Vector3(0,1.35,0),Vector3(.95,.15,.15),"342730","box",Vector3(0,.2*sin(i),.1*sin(i*3.)))
		s.wall_at(r,p,.3)
	s.seal(r,130.)
	s.chest(TRENCH+Vector2(1.,-6.),21)

# Walls broken outward: whoever sat inside had fire enough.
func fort():
	var r: Node3D = s.root(FORT)
	for spec in [[Vector3(-9,2.,-4),Vector3(1.3,4.6,9.)],[Vector3(-9,1.2,6.),Vector3(1.3,2.8,4.)],[Vector3(-3.5,2.3,-9),Vector3(11.,5.2,1.3)],[Vector3(6.5,1.4,-9),Vector3(5.,3.2,1.3)],[Vector3(9,1.7,-5.5),Vector3(1.3,4.,6.)]]:
		var half: Vector3 = spec[1]*.5
		s.put(r,spec[0],spec[1],"4a4650")
		s.put(r,spec[0]+Vector3(0,half.y+.12,0),Vector3(spec[1].x+.25,.3,spec[1].z+.25),"393540")
		var long_ := Vector3(maxf(0.,half.x-.6),0,maxf(0.,half.z-.6))
		s.fence(r,(spec[0]-long_)*Vector3(1,0,1),(spec[0]+long_)*Vector3(1,0,1),1.1)
	for i in 5:
		s.put(r,Vector3(-7.6+i*2.3,5.2,-9),Vector3(1.1,.9,1.4),"4a4650")
	for q in [Vector3(-9,0,-9),Vector3(9,0,-9)]:
		for i in 5:
			s.put(r,q+Vector3(0,.7+i*1.4,0),Vector3(4.4-i*.1,1.42,4.4-i*.1),"515164" if i%2 else "45434f",.97)
		s.put(r,q+Vector3(0,8.,0),Vector3(4.6,2.4,4.6),"2a262e",0) if q.x<0. else null
		s.wall_at(r,q,2.4)
	# The great crucible, on its three legs, never cold.
	for i in 3:
		var a := i*TAU/3.
		s.put(r,Vector3(sin(a)*1.5,.9,-4.+cos(a)*1.5),Vector3(.24,2.4,.24),"27232b","box",Vector3(.3*cos(a),0,-.3*sin(a)))
	s.put(r,Vector3(0,1.9,-4),Vector3(3.4,1.5,3.4),"3a3036","sphere")
	s.put(r,Vector3(0,2.4,-4),Vector3(3.3,.3,3.3),"27232b",1)
	Hearth.coals(r,Vector3(0,2.6,-4),1.35)
	Hearth.coals(r,Vector3(0,.1,-4),.9)
	s.light(r,Vector3(0,3.6,-3.4),Color("ff6a24"),3.2,13.)
	s.wall_at(r,Vector3(0,0,-4),1.8)
	for i in 3:
		s.put(r,Vector3(4.6+i*.8,.6,-6.4),Vector3(1.2,1.2,1.2),"8c5422",.45,Vector3(PI,i*1.1,.2))
	s.wall_at(r,Vector3(5.2,0,-6.4),1.5)
	s.seal(r,200.)
	land.buildings.append(AABB(r.position+Vector3(-9.7,-1,-9.7),Vector3(19.4,6,1.4)))
	s.fume(FORT+Vector2(0,-4),3.4)
	s.chest(FORT+Vector2(-5.6,-5.4),22)

func wagon(p: Vector2,turn: float,tipped: bool):
	var r: Node3D = s.root(p,turn)
	var lean := Vector3(0,0,1.1 if tipped else .12)
	for i in 5:
		s.put(r,Vector3(-.8+i*.4,.95+(i*.36 if tipped else 0.),0),Vector3(.34,.1,3.4-.5*(i%2)),"231c20","box",lean)
	for q in [-1,1]:
		for z in [-1.2,1.2]:
			if q>0 and z>0.:
				continue
			for k in 8:
				var a := k*TAU/8.
				s.put(r,Vector3(q*1.1,.62+sin(a)*.55,z+cos(a)*.55),Vector3(.12,.12,.5),"2c2226","box",Vector3(PI*.5-a,0,0))
			s.put(r,Vector3(q*1.1,.62,z),Vector3(.1,1.05,.08),"2c2226")
			s.put(r,Vector3(q*1.1,.62,z),Vector3(.1,.08,1.05),"2c2226")
	for i in 3:
		s.put(r,Vector3(0,1.3+.4*(i%2),-1.2+i*1.2),Vector3(2.1,.09,.09),"231c20",1,Vector3(0,0,.4*i))
	s.wall_at(r,Vector3(0,0,-.8),1.3)
	s.wall_at(r,Vector3(0,0,.8),1.3)
	s.seal(r,100.)

func wagons():
	wagon(WAGONS+Vector2(-3.4,-1.6),.5,false)
	wagon(WAGONS+Vector2(2.8,-3.6),-1.1,true)
	wagon(WAGONS+Vector2(4.6,3.4),2.2,false)
	s.barrel_stack(WAGONS+Vector2(-1.,3.8),.4)
	s.chest(WAGONS+Vector2(.2,-5.4),23)

func carrier():
	s.cottage(CARRIER+Vector2(2,-2.6),-.3)
	s.campfire(CARRIER+Vector2(-5.,-1.),.4)
	s.barrel_stack(CARRIER+Vector2(6.2,2.),1.2)
	# A cistern with the last clear water of the road.
	var r: Node3D = s.root(CARRIER+Vector2(1.6,5.6))
	for i in 10:
		var a := i*TAU/10.
		s.put(r,Vector3(sin(a)*1.3,.4,cos(a)*1.3),Vector3(.9,.9,.4),"676379" if i%2 else "5a5868","box",Vector3(0,a,0))
	s.put(r,Vector3(0,.62,0),Vector3(2.3,.06,2.3),"27465a",1)
	s.wall_at(r,Vector3.ZERO,1.7)
	s.seal(r,90.)

func church():
	var r: Node3D = s.root(CHURCH,-.12)
	# One side still holds; the other lies in the nave.
	for i in 5:
		var z := -6.+i*3.
		s.put(r,Vector3(-4.6,2.7,z),Vector3(1.,5.8,1.1),"646072")
		s.wall_at(r,Vector3(-4.6,0,z),.8)
		if i<4:
			s.put(r,Vector3(-4.6,1.,z+1.5),Vector3(.7,2.2,2.),"515164")
			s.put(r,Vector3(-4.6,5.2,z+1.5),Vector3(.7,.7,2.2),"515164")
			s.wall_at(r,Vector3(-4.6,0,z+1.5),1.)
		var stump: float = [4.6,1.4,2.6,.9,3.4][i]
		s.put(r,Vector3(4.6,stump*.5,z),Vector3(1.,stump,1.1),"5a5868")
		s.wall_at(r,Vector3(4.6,0,z),.8)
	s.put(r,Vector3(0,3.,-7.6),Vector3(9.8,6.6,.9),"5a5868")
	s.fence(r,Vector3(-4.2,0,-7.6),Vector3(4.2,0,-7.6),1.)
	# The round window keeps a red eye open on the sky.
	for i in 14:
		var a := i*TAU/14.
		s.put(r,Vector3(sin(a)*1.65,4.3+cos(a)*1.65,-7.1),Vector3(.8,.36,.3),"8d8279","box",Vector3(0,0,-a))
	s.put(r,Vector3(0,4.3,-7.12),Vector3(2.9,.06,2.9),"6a1f14",1,Vector3(PI*.5,0,0))
	for i in 4:
		s.put(r,Vector3(0,4.3,-7.02),Vector3(.12,2.9,.1),"3a3540","box",Vector3(0,0,i*PI*.25))
	# Fallen columns and the altar.
	for i in 4:
		s.put(r,Vector3(2.2,.5+.1*i,-3.4+i*1.5),Vector3(.9,1.35,.9),"74707e",1,Vector3(PI*.5,.3+.12*i,0))
	s.fence(r,Vector3(2.2,0,-3.6),Vector3(2.4,0,1.2),.7)
	s.put(r,Vector3(-.6,.55,-5.4),Vector3(2.4,1.1,1.1),"8d8279")
	s.put(r,Vector3(-.6,1.16,-5.4),Vector3(2.7,.16,1.4),"9a8f84")
	s.wall_at(r,Vector3(-.6,0,-5.4),1.2)
	s.light(r,Vector3(-.4,2.6,-5.6),Color("ff5a3a"),1.6,8.)
	s.seal(r,190.)
	s.chest(CHURCH+Vector2(-2.6,-2.6),24)

# The ground opened here before the war, and never closed.
func rift():
	var r: Node3D = s.root(RIFT)
	var line := [Vector2(-7.5,1.4),Vector2(-5.2,.1),Vector2(-2.8,.7),Vector2(-.4,-.6),Vector2(2.2,.2),Vector2(4.6,-.9),Vector2(7.2,-.2)]
	for i in line.size():
		var q: Vector2 = line[i]
		var y: float = terra.at(RIFT.x+q.x,RIFT.y+q.y)-r.position.y
		Hearth.coals(r,Vector3(q.x,y+.1,q.y),.75-.05*absf(i-3.))
		if i%2:
			s.light(r,Vector3(q.x,y+1.1,q.y),Color("ff5a1e"),2.2,8.)
		for k in [-1,1]:
			s.put(r,Vector3(q.x+.4*sin(i*3.),y+.15,q.y+k*(1.25+.2*sin(i*5.))),Vector3(2.1,.9+.5*absf(sin(i*2.+k)),1.),"201c20","stone",Vector3(k*.35,i*.7,0))
		s.wall_at(r,Vector3(q.x,0,q.y),1.35)
	for i in 6:
		var a := i*1.05+.3
		s.put(r,Vector3(sin(a)*7.6,1.1,-3.4+cos(a)*2.6),Vector3(1.3,3.8+sin(i*4.),1.2),"17151a","stone",Vector3(.25*cos(a),i,.3*sin(a)))
		s.wall_at(r,Vector3(sin(a)*7.6,0,-3.4+cos(a)*2.6),.8)
	s.seal(r,170.)
	s.fume(RIFT+Vector2(.5,0),.8)
	s.chest(RIFT+Vector2(-1.4,-4.8),25)

func village():
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color("15121f")
	glass.metallic = .3
	glass.roughness = .06
	glass.emission_enabled = true
	glass.emission = Color("3a2a90")
	glass.emission_energy_multiplier = .1
	for spec in [[Vector2(-8,-4.6),.5,false],[Vector2(2.6,-7.6),-.2,true],[Vector2(9.6,-2.6),-1.4,true],[Vector2(-3.4,10.2),PI-.2,true]]:
		var house: Node3D = s.cottage(VILLAGE+spec[0],spec[1],spec[2])
		houses.append([VILLAGE+spec[0],spec[1],spec[2],house])
		for q in [-1,1]:
			# What was a window, down to the ground.
			for k in 4:
				var tall: float = [1.5,1.9,1.2,.8][k]
				var run: MeshInstance3D = land.shape(house,Vector3(q*2.-.3+k*.2,2.1-tall*.5,2.56+.03*(k%2)),Vector3(.24,tall,.1),"1b1a22")
				run.material_override = glass
				run.visibility_range_end = 60.
			var pool: MeshInstance3D = land.shape(house,Vector3(q*2.,.12,2.95),Vector3(1.5,.14,.9),"1b1a22",1)
			pool.material_override = glass
			pool.visibility_range_end = 60.
	s.campfire(VILLAGE+Vector2(-2.6,-1.),.5)
	# Glass that ran down the panes and set again on the sills.
	var r: Node3D = s.root(VILLAGE+Vector2(2.6,2.2))
	for i in 10:
		var a := i*TAU/10.
		s.put(r,Vector3(sin(a)*1.2,.35,cos(a)*1.2),Vector3(.8,.8,.4),"5a5868","box",Vector3(0,a,0))
	s.put(r,Vector3(0,.4,0),Vector3(2.,.1,2.),"0a0c10",1)
	s.wall_at(r,Vector3.ZERO,1.6)
	s.seal(r,90.)

func quarry():
	var r: Node3D = s.root(QUARRY,PI)
	for i in 3:
		s.wall_at(r,Vector3(-7.4+i*5.6,0,-5.6),1.8)
		s.wall_at(r,Vector3(-4.6+i*5.6,0,-5.6),1.8)
	# The cut face, step over step, with flakes as sharp as the day they split.
	for i in 22:
		var x := -8.6+i*.8
		var back := .5*sin(i*2.3)
		s.put(r,Vector3(x,1.+.5*sin(i*1.7),-6.6+back),Vector3(1.05,4.4+1.4*sin(i*1.7),1.6),["1b1a22","24222c","201c20"][i%3],"box",Vector3(.05*sin(i*3.),.3*sin(i*5.),.08*sin(i*4.)))
		s.put(r,Vector3(x,.3+.25*sin(i*2.9),-5.1+back),Vector3(1.1,1.6+.7*sin(i*2.9),1.3),["24222c","17151a","1b1a22"][i%3],"box",Vector3(.1,.4*sin(i*3.),.1*sin(i*6.)))
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color("0c0b12")
	glass.metallic = .35
	glass.roughness = .12
	var shard: Mesh = land.shape(r,Vector3.ZERO,Vector3.ONE,"1b1a22",0).mesh
	r.get_child(r.get_child_count()-1).free()
	var many := []
	for i in 26:
		var a := i*2.4
		var gap := 5.4+.34*i
		var p := QUARRY+Vector2(sin(a)*gap*1.15,cos(a)*gap*.7)
		if terra.track(p.x,p.y)>.1 or p.y>Cenere.NEAR+2.:
			continue
		var high := 1.2+1.8*absf(sin(i*3.7))
		many.append(Transform3D(Basis.from_euler(Vector3(.35*sin(i*5.),i,.35*cos(i*3.))).scaled_local(Vector3(.7,high,.55)),s.spot(p)+Vector3.UP*high*.36))
		s.wall(p,.45)
	s.scatter(shard,many,0.,130.).material_override = glass
	s.put(r,Vector3(5.6,.7,3.6),Vector3(2.4,.12,1.6),"493137","box",Vector3(0,.4,0))
	for q in [-1,1]:
		s.put(r,Vector3(5.6+q,.3,3.6),Vector3(.14,.8,1.3),"392b30","box",Vector3(0,.4,0))
	s.wall_at(r,Vector3(5.6,0,3.6),1.2)
	s.seal(r,170.)
	s.tent(QUARRY+Vector2(-7.4,-1.4),2.2)
	s.campfire(QUARRY+Vector2(-2.2,-2.2),.45)
	s.chest(QUARRY+Vector2(1.4,2.2),26)

# A king nobody remembers, longer lying than he ever stood.
func colossus():
	var r: Node3D = s.root(COLOSSUS,.3)
	var stone := "6b6672"
	for q in [-1,1]:
		s.put(r,Vector3(q*1.3,2.2,8.4),Vector3(1.9,4.6,2.1),stone,.86,Vector3(0,0,q*.04))
		s.put(r,Vector3(q*1.3,.35,9.),Vector3(2.1,.9,3.4),"5a5664")
		s.wall_at(r,Vector3(q*1.3,0,8.6),1.5)
	s.put(r,Vector3(0,-.1,8.6),Vector3(6.4,.7,5.6),"4c4955")
	# The body broke in three where it fell.
	s.put(r,Vector3(-.4,1.2,2.4),Vector3(4.,4.4,2.9),stone,.82,Vector3(PI*.5+.1,.1,.08))
	s.put(r,Vector3(.4,1.4,-2.6),Vector3(4.6,4.4,3.4),"625d6a",.74,Vector3(-PI*.5-.08,-.14,-.06))
	for i in 9:
		# Folds of the cloak, then the belt.
		var a := -1.25+i*.31
		s.put(r,Vector3(-.4+sin(a)*1.95,1.2+cos(a)*1.4,2.4),Vector3(.34,.34,4.5),"74707e" if i%2 else "5a5664","box",Vector3(.1,.1,-a))
		s.put(r,Vector3(.4+sin(a)*2.05,1.4+cos(a)*1.55,-2.2),Vector3(.3,.3,3.8),"5a5664" if i%2 else "74707e","box",Vector3(-.08,-.14,-a))
	s.put(r,Vector3(0,1.3,.05),Vector3(4.5,.7,3.3),"8d8279",1,Vector3(PI*.5,0,0))
	for q in [-1,1]:
		s.put(r,Vector3(.4+q*2.4,1.5,-4.3),Vector3(2.5,2.4,2.5),"74707e","sphere",Vector3(0,q*.4,0))
	s.put(r,Vector3(4.8,.8,-1.6),Vector3(1.6,6.6,1.6),stone,.8,Vector3(PI*.5,.5,0))
	s.put(r,Vector3(6.9,.7,2.),Vector3(1.9,1.1,2.1),"74707e","box",Vector3(0,.6,.1))
	for i in 4:
		s.put(r,Vector3(6.2+i*.5,.55,3.5+.15*sin(i*2.)),Vector3(.42,.5,1.6),"74707e","box",Vector3(.2,.6-.1*i,0))
	for p in [Vector3(-.4,0,2.),Vector3(.4,0,-3.)]:
		s.wall_at(r,p,2.9)
	s.wall_at(r,Vector3(4.8,0,-1.6),1.6)
	s.wall_at(r,Vector3(5.6,0,.6),1.5)
	s.wall_at(r,Vector3(6.9,0,2.6),1.6)
	# The head looks at the sky, crown and all, and has no face.
	s.put(r,Vector3(-1.4,1.7,-8.),Vector3(3.4,4.,3.8),"74707e","sphere",Vector3(.4,.3,.2))
	s.put(r,Vector3(-1.5,2.4,-7.),Vector3(2.2,2.6,2.2),"5a5664","sphere",Vector3(.4,.3,.2))
	for i in 8:
		var a := i*TAU/8.
		s.put(r,Vector3(-1.6+sin(a)*1.75,2.1+cos(a)*1.6,-9.4),Vector3(.5,.5,1.5),"8d8279",0,Vector3(-PI*.5,0,0))
	s.wall_at(r,Vector3(-1.4,0,-8.2),2.3)
	s.seal(r,230.)

func errands():
	for i in 3:
		var p: Vector2 = POINTS[0][i]
		var r: Node3D = s.root(p,.3*sin(i*4.))
		slab(r,Vector3.ZERO,1.6,"8d8279",-.06)
		s.put(r,Vector3(0,.1,.75),Vector3(1.1,.24,1.5),"3a3230")
		var text := Label3D.new()
		text.text = LINES[i]
		text.font = preload("res://assets/fonts/alegreya-latin-700-normal.woff2")
		text.font_size = 40
		text.pixel_size = .0052
		text.outline_size = 0
		text.modulate = Color("1c120c")
		text.double_sided = false
		text.shaded = false
		text.visibility_range_end = 18.
		r.add_child(text)
		text.position = Vector3(0,.95,.17)
		text.rotation.x = -.06
		s.seal(r,110.)
		s.wall(p-Vector2(0,.1),.5)
	for list in [POINTS[1],POINTS[2]]:
		var row := []
		for p in list:
			var node := Node3D.new()
			s.stage.add_child(node)
			node.position = s.spot(p)
			if list==POINTS[1]:
				Hearth.coals(node,Vector3(0,.08,0),.8)
				var flame: MeshInstance3D = Hearth.flame(node,Vector3(0,.05,0),Vector2(1.7,2.3))
				flame.visibility_range_end = 130.
				s.light(node,Vector3(0,1.2,0),Color("ff7a30"),2.4,9.)
			else:
				var glow := StandardMaterial3D.new()
				glow.albedo_color = Color("120f1c")
				glow.roughness = .08
				glow.emission_enabled = true
				glow.emission = Color("5a3cff")
				glow.emission_energy_multiplier = .5
				for k in 3:
					var part: MeshInstance3D = land.shape(node,Vector3(.3*sin(k*2.1),.5,.3*cos(k*2.1)),Vector3(.3,1.2-.25*k,.24),"1b1a22",0)
					part.rotation = Vector3(.3*cos(k*2.1),k,-.3*sin(k*2.1))
					part.material_override = glow
				s.light(node,Vector3(0,1.,0),Color("8a70ff"),1.4,5.)
			row.append(node)
		signs.append(row)

# Room between the tracks and the places, on the level part.
func spare(p: Vector2,margin: float) -> bool:
	if absf(p.x)<18. or absf(p.x)>322. or p.y<Cenere.FAR+3. or p.y>Cenere.NEAR-2. or terra.track(p.x,p.y)>.05:
		return false
	for pad in Cenere.PADS:
		if Vector2(pad.x,pad.y).distance_to(p)<pad.z+margin:
			return false
	return true

func burnt_wood(wilds):
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var whole: ArrayMesh = land.road.snag(wilds,1)
	var far := bare(wilds)
	var bark: ShaderMaterial = land.road.ash
	var plots := {}
	var taken := []
	for i in 2600:
		var p := Vector2(rng.randf_range(-320.,320.),rng.randf_range(Cenere.FAR,Cenere.NEAR))
		var deep := p.distance_to(EMBERWOOD+Vector2(0,-4))<44.
		if not spare(p,1.6 if deep else 2.5):
			continue
		var n: float = terra.noise.get_noise_2d(p.x*2.1+500.,p.y*2.1)
		if rng.randf()>(.62 if deep else (.34 if n>.12 and p.x<0. else (.2 if n>.2 else .035))):
			continue
		if taken.any(func(q): return p.distance_squared_to(q)<14.):
			continue
		taken.append(p)
		var size := rng.randf_range(.75,1.3)
		s.wall(p,.45*size)
		var slot := Vector2i(floori(p.x/24.),floori(p.y/24.))
		if not plots.has(slot):
			plots[slot] = []
		plots[slot].append(Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3.ONE*size),s.spot(p)-Vector3.UP*.25))
	for slot in plots:
		s.scatter(whole,plots[slot],0.,38.).material_override = bark
		s.scatter(far,plots[slot],38.,150.).material_override = bark

# The same dead tree with a handful of triangles.
func bare(wilds) -> ArrayMesh:
	wilds.st.begin(Mesh.PRIMITIVE_TRIANGLES)
	wilds.limb([Vector3(0,-.1,0),Vector3(.1,2.6,0),Vector3(-.1,6.7,-.2)],[.42,.27,.02],4)
	for i in 6:
		var way := Vector3.FORWARD.rotated(Vector3.UP,i*2.4)
		var from := Vector3(.05,1.9+i*.62,0)
		wilds.limb([from,from+way*(1.7-.18*i)+Vector3.UP*(1.-.08*i)],[.1,.01],3)
	return wilds.st.commit()

func litter(grain: Texture2D):
	var rng := RandomNumberGenerator.new()
	rng.seed = 78
	var crag := ShaderMaterial.new()
	crag.shader = preload("res://boulder.gdshader")
	crag.set_shader_parameter("grain",grain)
	# Headstones: a slab with a rounded top, and a cross.
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var box := BoxMesh.new()
	box.size = Vector3(.72,1.1,.18)
	tool.append_from(box,0,Transform3D(Basis.IDENTITY,Vector3(0,.4,0)))
	var cap := CylinderMesh.new()
	cap.top_radius = .36
	cap.bottom_radius = .36
	cap.height = .18
	cap.radial_segments = 10
	cap.rings = 0
	tool.append_from(cap,0,Transform3D(Basis(Vector3.RIGHT,PI*.5),Vector3(0,.95,0)))
	var cross := SurfaceTool.new()
	cross.begin(Mesh.PRIMITIVE_TRIANGLES)
	box = BoxMesh.new()
	box.size = Vector3(.18,1.7,.16)
	cross.append_from(box,0,Transform3D(Basis.IDENTITY,Vector3(0,.6,0)))
	box = BoxMesh.new()
	box.size = Vector3(.82,.18,.15)
	cross.append_from(box,0,Transform3D(Basis.IDENTITY,Vector3(0,1.05,0)))
	var shapes := [tool.commit(),cross.commit(),s.rock(71),s.rock(72)]
	var plots := {}
	var put_ := func(p: Vector2,kind: int,size: float,block: float):
		s.wall(p,block)
		var slot := Vector3i(floori(p.x/36.),floori(p.y/36.),kind)
		if not plots.has(slot):
			plots[slot] = []
		var lean := Basis.from_euler(Vector3(rng.randf_range(-.16,.16),rng.randf()*TAU if kind>1 else rng.randf_range(-.4,.4),rng.randf_range(-.14,.14)))
		plots[slot].append(Transform3D(lean.scaled_local(Vector3(1,rng.randf_range(.8,1.3),1)*size),s.spot(p)))
	# Graves in small companies: the road was never long enough for all.
	for i in 90:
		var p := Vector2(rng.randf_range(-318.,318.),rng.randf_range(Cenere.FAR,Cenere.NEAR))
		for k in rng.randi_range(3,8):
			var q := p+Vector2(1.9*(k%4),2.4*(k/4))+Vector2(rng.randf_range(-.4,.4),rng.randf_range(-.3,.3))
			if spare(q,1.):
				put_.call(q,0 if rng.randf()<.7 else 1,rng.randf_range(.85,1.15),.42)
	for i in 620:
		var p := Vector2(rng.randf_range(-324.,324.),rng.randf_range(Cenere.FAR,Cenere.NEAR+1.))
		if spare(p,1.) and rng.randf()<(.75 if p.x>0. else .22):
			var size := rng.randf_range(.8,2.3)
			put_.call(p,2+i%2,size,.46*size)
	for slot in plots:
		s.scatter(shapes[slot.z],plots[slot],0.,95.).material_override = crag
