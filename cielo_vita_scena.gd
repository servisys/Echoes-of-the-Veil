extends "res://contrada_scena.gd"

# Soprabruma and the terraces round the tower of the king: floors of stone on
# corbels that melt into the clouds, houses made of the bells that no longer
# ring, a queue of chairs across two bridges, a carpet and a great door with
# no wall around it. Points from the middle of the tower.
const HOUSES := [[Vector2(32.6,-10.4),"casa iolanda"],[Vector2(42.6,-14.8),"casa guardie"],[Vector2(66.4,-13.),"casa filomena"],[Vector2(69.6,-1.8),"casa fulvio"],[Vector2(63.8,9.4),"casa zenobia"],[Vector2(31.4,9.),"casa adelmo"]]
const CLOTH := ["d8d0c0","8fb0b8","b86a58","c8b070","7a8a9a","e0dcd0"]
const BRONZE := ["8a6238","7a5a40","5f7a6c"]
const SQUARE := Vector2(48,-2)
var rng := RandomNumberGenerator.new()

func herb(p: Vector2) -> Node3D:
	return bloom(p,"7a8a90","f0f0ff")

func parts(life) -> Array:
	return [floors,paving,rims,func(): spires(life),func(): posts(life),func(): stores_of(life),houses,village,queue_,hall,lookout,kites,func(): hold_(life),func():
		when("@valletti",func(): props["sedie"] = chairs_cart())]

# ------------------------------------------------------------- the ground

func stone(tint: String) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(tint)
	m.roughness = .95
	return m

# Many of one shape in the stone of the rest of the world: [transform, tint].
func lay(mesh: Mesh,pieces: Array,far: float,shadow:=false):
	var many := MultiMeshInstance3D.new()
	var m := MultiMesh.new()
	m.transform_format = MultiMesh.TRANSFORM_3D
	m.use_colors = true
	m.use_custom_data = true
	m.mesh = mesh
	m.instance_count = pieces.size()
	for i in pieces.size():
		m.set_instance_transform(i,pieces[i][0])
		m.set_instance_color(i,Color(pieces[i][1]))
		m.set_instance_custom_data(i,Color(.06,0,0))
	many.multimesh = m
	many.material_override = land.scenery.lit
	many.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	many.visibility_range_end = far
	s.stage.add_child(many)
	many.position = terra.C

# The outline of a capsule, wider than where one walks.
static func outline(plot: Array,more: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	var a: Vector2 = plot[0]
	var b: Vector2 = plot[1]
	var r: float = plot[2]+more
	var axis := (b-a).normalized() if a.distance_to(b)>.01 else Vector2.RIGHT
	var n := clampi(int(r*1.6),8,22)
	for i in n+1:
		out.append(b+axis.rotated(-PI*.5+PI*i/n)*r)
	for i in n+1:
		out.append(a+axis.rotated(PI*.5+PI*i/n)*r)
	return out

# Every plot is a floor, a course of stone under it, and a foot that narrows
# down into the clouds. Where two meet, one floor hides the wall of the other.
func floors():
	var top := SurfaceTool.new()
	var side := SurfaceTool.new()
	top.begin(Mesh.PRIMITIVE_TRIANGLES)
	side.begin(Mesh.PRIMITIVE_TRIANGLES)
	var k := 0
	for plot in terra.plots:
		var ring := outline(plot,.9)
		var y := -.03-.004*k
		k += 1
		var middle: Vector2 = (plot[0]+plot[1])*.5
		# The bridges to the tower are thin; the rest stands on something.
		var deep := 1.4 if plot[2]<4. else 14.
		for i in ring.size():
			var a := ring[i]
			var b := ring[(i+1)%ring.size()]
			top.set_normal(Vector3.UP)
			for q in [middle,a,b]:
				top.add_vertex(Vector3(q.x,y,q.y))
			var last := [a,b,y]
			for step in [[.25,-.9],[-.5,-.95],[-.9,-2.6],[-.5*minf(plot[2],9.),-deep]]:
				var na: Vector2 = a+(a-axis_of(plot,a))/(plot[2]+.9)*step[0]
				var nb: Vector2 = b+(b-axis_of(plot,b))/(plot[2]+.9)*step[0]
				var quad := [Vector3(last[0].x,last[2],last[0].y),Vector3(last[1].x,last[2],last[1].y),Vector3(nb.x,step[1],nb.y),Vector3(na.x,step[1],na.y)]
				var out: Vector3 = (quad[2]-quad[0]).cross(quad[1]-quad[0]).normalized()
				side.set_normal(out)
				for v in [0,3,2,0,2,1]:
					side.add_vertex(quad[v])
				last = [na,nb,step[1]]
	for spec in [[top,stone("35333c")],[side,stone("44424f")]]:
		var one := MeshInstance3D.new()
		one.mesh = spec[0].commit()
		one.material_override = spec[1]
		spec[1].cull_mode = BaseMaterial3D.CULL_DISABLED
		one.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		s.stage.add_child(one)
		one.position = terra.C

static func axis_of(plot: Array,p: Vector2) -> Vector2:
	return Geometry2D.get_closest_point_to_segment(p,plot[0],plot[1])

# How far from the king's own terrace, which has its floor already.
func paving():
	rng.seed = 311
	var slabs := []
	var x := -78.
	while x<76.:
		var z := -56.
		while z<57.:
			var p := Vector2(x+rng.randf_range(-.16,.16),z+rng.randf_range(-.16,.16))
			if p.length()>13.6 and terra.far(p)<.3 and rng.randf()<.86:
				var turn := Basis.from_euler(Vector3(rng.randf_range(-.012,.012),rng.randf_range(-.09,.09)+(PI*.5 if rng.randf()<.5 else 0.),0)).scaled_local(Vector3(rng.randf_range(1.22,1.4),1.,rng.randf_range(1.22,1.4)))
				slabs.append([Transform3D(turn,Vector3(p.x,-.012+rng.randf()*.012,p.y)),["6b6878","5a5868","625c68","5a5868"][rng.randi()%4]])
			z += 1.42
		x += 1.42
	var slab := PlaneMesh.new()
	slab.size = Vector2.ONE
	lay(slab,slabs,0.)

# A low parapet wherever no other floor goes on.
func rims():
	var blocks := []
	var caps := []
	for plot in terra.plots:
		var ring := outline(plot,.55)
		for i in ring.size():
			var a := ring[i]
			var b := ring[(i+1)%ring.size()]
			var n := maxi(1,roundi(a.distance_to(b)/1.5))
			for j in n:
				var p := a.lerp(b,(j+.5)/n)
				if p.length()<13.4 or terra.plots.any(func(o): return o!=plot and p.distance_to(axis_of(o,p))<o[2]+.35):
					continue
				var tall := .5+.16*sin(p.x*1.7+p.y*2.3)
				var turn := Basis(Vector3.UP,atan2(b.x-a.x,b.y-a.y))
				blocks.append([Transform3D(turn.scaled_local(Vector3(.5,tall,a.distance_to(b)/n+.06)),Vector3(p.x,tall*.5-.04,p.y)),"5a5868"])
				if (blocks.size()+i)%6==0:
					caps.append([Transform3D(turn.scaled_local(Vector3(.62,1.1,.62)),Vector3(p.x,.5,p.y)),"625c68"])
	lay(BoxMesh.new(),blocks+caps,140.,true)

# The seven lesser towers, near enough now to see their stones.
func spires(life):
	for i in life.SPIRES.size():
		var tall: float = 15.+6.*(i%3)
		var p: Vector2 = life.SPIRES[i]
		var r: Node3D = s.root(p,i*.7)
		s.put(r,Vector3(0,tall*.5-13.,0),Vector3(5.9,tall,5.9),"5a5868",1)
		for up in [-.4,tall-13.5]:
			s.put(r,Vector3(0,up,0),Vector3(6.6,1.,6.6),"625c68",1)
		s.put(r,Vector3(0,tall-9.6,0),Vector3(7.4,6.8,7.4),"49576c",0)
		# Openings where a bell used to hang, dark now.
		for k in 4:
			var out := Vector3(sin(k*PI*.5),0,cos(k*PI*.5))
			s.put(r,out*2.95+Vector3.UP*(tall-15.4),Vector3(1.1,1.9,.3),"232032","box",Vector3(0,k*PI*.5,0))
		s.seal(r,0.)

# A post with a coil of rope and a small flag, that says which wind it is.
func posts(life):
	var r: Node3D = s.root(Vector2.ZERO)
	for i in life.POSTS.size():
		var p: Vector2 = life.POSTS[i]
		s.put(r,Vector3(p.x,.9,p.y),Vector3(.2,1.8,.2),"5a4438",1)
		s.put(r,Vector3(p.x,1.05,p.y),Vector3(.34,.26,.34),"c8b890",1)
		s.put(r,Vector3(p.x+.28,1.7,p.y),Vector3(.5,.22,.03),CLOTH[i%6],"box",Vector3(0,.5*sin(i*2.),0))
		s.wall(p,.2)
	s.seal(r,110.)

# ------------------------------------------------------------- the town

# A bell set down on the ground, with a door, windows and a chimney.
func house(p: Vector2,n: int):
	var turn := atan2(SQUARE.x-p.x,SQUARE.y-p.y)
	var r: Node3D = s.root(p,turn)
	var skin: String = BRONZE[n%3]
	var dark := Color(skin).darkened(.3).to_html(false)
	s.put(r,Vector3(0,.16,0),Vector3(5.5,.32,5.5),dark,1)
	s.put(r,Vector3(0,.85,0),Vector3(5.2,1.1,5.2),skin,.8)
	s.put(r,Vector3(0,1.5,0),Vector3(4.34,.2,4.34),dark,1)
	s.put(r,Vector3(0,2.75,0),Vector3(4.2,2.4,4.2),skin,.84)
	s.put(r,Vector3(0,4.,0),Vector3(3.66,.18,3.66),dark,1)
	s.put(r,Vector3(0,4.1,0),Vector3(3.5,1.7,3.5),skin,"sphere")
	s.put(r,Vector3(0,5.15,0),Vector3(.5,.7,.5),dark,1)
	s.put(r,Vector3(0,5.6,0),Vector3(1.,.22,.3),dark)
	# Door, two windows, a step.
	s.put(r,Vector3(0,1.15,2.24),Vector3(1.3,2.2,.5),dark)
	s.put(r,Vector3(0,1.08,2.46),Vector3(1.,1.9,.14),["7a3a30","3f5f6a","6a5a30"][(n+1)%3])
	s.put(r,Vector3(.34,1.05,2.56),Vector3(.1,.1,.08),"c8a050","sphere")
	s.put(r,Vector3(0,.1,3.),Vector3(1.7,.2,.9),"6b6878")
	for q in [-1,1]:
		var side := Vector3(sin(q*.85),0,cos(q*.85))
		s.put(r,side*2.02+Vector3.UP*2.75,Vector3(.72,.86,.2),"ffd890","box",Vector3(0,q*.85,0))
		s.put(r,side*2.1+Vector3.UP*2.75,Vector3(.08,.86,.2),dark,"box",Vector3(0,q*.85,0))
		s.put(r,side*2.2+Vector3.UP*2.22,Vector3(.95,.14,.4),"5a4438","box",Vector3(0,q*.85,0))
		for i in 3:
			s.put(r,side.rotated(Vector3.UP,(i-1)*.1)*2.24+Vector3.UP*2.4,Vector3(.2,.22,.2),["b86a58","d8c070","8fb0b8"][(i+n)%3],"sphere")
	s.put(r,Vector3(-1.1,5.,-.6),Vector3(.32,1.2,.32),"4a4c56",1)
	s.put(r,Vector3(-1.1,5.7,-.6),Vector3(.5,.12,.5),"4a4c56",1)
	# The old letters along the rim, and what is left of the rope.
	for i in 9:
		var a := .9+i*(TAU-1.8)/8.
		s.put(r,Vector3(sin(a)*2.38,1.02,cos(a)*2.38),Vector3(.3,.28,.12),"c8a868","box",Vector3(0,a,0))
	dusk(r,Vector3(0,2.6,3.2),1.7,7.)
	s.wall(p,2.65)
	s.seal(r,170.)

func houses():
	for i in HOUSES.size():
		house(HOUSES[i][0],i)
	plume(s.stage,at(HOUSES[2][0],6.),"d8dce4",.7)

func stool(r: Node3D,x: float,z: float,turn: float,tint:="7a3038"):
	s.put(r,Vector3(x,.46,z),Vector3(.5,.08,.5),tint,"box",Vector3(0,turn,0))
	for q in [-1,1]:
		var off := Vector3(q*.2,0,0).rotated(Vector3.UP,turn)
		s.put(r,Vector3(x,.22,z)+off,Vector3(.07,.44,.44),"6a4a34","box",Vector3(0,turn,0))
	var back := Vector3(0,0,-.23).rotated(Vector3.UP,turn)
	s.put(r,Vector3(x,.8,z)+back,Vector3(.5,.62,.06),"6a4a34","box",Vector3(0,turn,0))

func village():
	for p in [Vector2(30.6,-3.),Vector2(40.,-10.),Vector2(56.4,-14.2),Vector2(61.6,-3.4),Vector2(56.,6.4),Vector2(38.6,2.2),Vector2(45.6,18.6)]:
		lantern(p,"ffd090")
	var f: Node3D = s.root(SQUARE)
	Hearth.bed(land,f,Vector3(0,.04,0),.6,1.5)
	s.light(f,Vector3(0,1.4,0),Color("ff9a58"),2.,9.)
	s.wall(SQUARE,.8)
	for i in 5:
		var a := i*TAU/5.+.9
		stool(f,sin(a)*3.7,cos(a)*3.7,a+PI,"8a6a4a")
	s.seal(f,90.)
	# The inn: a counter, a pot that steams, a sign.
	var l: Node3D = s.root(Vector2(60.4,-10.8),-1.2)
	s.put(l,Vector3(0,.55,0),Vector3(3.,1.1,.7),"7a5c44")
	s.put(l,Vector3(.8,1.4,0),Vector3(.8,.6,.8),"4a4c56",.8)
	for q in [-1,1]:
		s.put(l,Vector3(q*1.6,1.4,-.5),Vector3(.12,2.8,.12),"5a4438")
	s.put(l,Vector3(0,2.7,-.2),Vector3(3.8,.07,1.9),"a8b4c8","box",Vector3(.2,0,0))
	s.put(l,Vector3(0,2.25,.62),Vector3(3.3,.5,.07),"4f5a7a")
	words(l,Vector3(0,2.25,.62),"ALLA NUVOLA BASSA",40,"f0ece0")
	plume(l,Vector3(.8,1.8,0),"f0f2f8",.45)
	s.fence(l,Vector3(-1.,0,0),Vector3(1.,0,0),.8)
	s.seal(l,90.)
	# The oven: loaves tied down with string.
	var o: Node3D = s.root(Vector2(37.2,6.2),2.2)
	s.put(o,Vector3(0,.5,0),Vector3(2.6,1.,1.),"6b6878")
	s.put(o,Vector3(-.5,1.3,-.1),Vector3(1.5,1.2,1.3),"8a6a5a","sphere")
	s.put(o,Vector3(-.5,1.2,.5),Vector3(.6,.5,.2),"ffcb78")
	for i in 4:
		var h := 1.5+.35*(i%3)
		s.put(o,Vector3(.5+i*.32,h,.1*(i%2)),Vector3(.42,.28,.34),"f4efe4","sphere")
		s.put(o,Vector3(.5+i*.32,(h+1.)*.5,.1*(i%2)),Vector3(.02,h-1.,.02),"c8b890")
	s.fence(o,Vector3(-.9,0,0),Vector3(.9,0,0),.75)
	s.seal(o,80.)
	# Wool of cloud: a frame, balls that would rather leave.
	var w: Node3D = s.root(Vector2(63.,4.2),-2.1)
	for q in [-1,1]:
		s.put(w,Vector3(q*1.,.9,0),Vector3(.1,1.8,.1),"5a4438")
	s.put(w,Vector3(0,1.75,0),Vector3(2.2,.1,.1),"5a4438")
	s.put(w,Vector3(0,1.2,0),Vector3(1.7,1.,.05),"e8ecf4")
	for i in 5:
		s.put(w,Vector3(-1.4+i*.7,.3+.12*(i%2),.7),Vector3(.55,.5,.55),"eef0f6","sphere")
	s.fence(w,Vector3(-1.,0,.2),Vector3(1.,0,.2),.6)
	s.seal(w,70.)
	# The bench.
	var b: Node3D = s.root(Vector2(51.8,-4.2),.95)
	s.put(b,Vector3(0,.42,0),Vector3(1.9,.1,.55),"7a5c44")
	for q in [-1,1]:
		s.put(b,Vector3(q*.7,.2,0),Vector3(.12,.4,.5),"4a382e")
	s.seal(b,60.)
	# A tree, in a pot.
	var t: Node3D = s.root(Vector2(52.6,5.2))
	s.put(t,Vector3(0,.35,0),Vector3(.9,.7,.9),"8a5a40",.9)
	s.put(t,Vector3(0,1.,0),Vector3(.08,.8,.08),"5a4030",1)
	s.put(t,Vector3(0,1.5,0),Vector3(.7,.6,.7),"6a8a5a","sphere")
	s.put(t,Vector3(0,.4,.46),Vector3(.7,.3,.04),"efe6d0")
	words(t,Vector3(0,.4,.46),"PREGO, CRESCA",18)
	s.wall(Vector2(52.6,5.2),.5)
	s.seal(t,60.)
	# Where Petronilla works, with a bell as large as a cup.
	var c: Node3D = s.root(Vector2(25.4,-6.2),.6)
	s.seal(c,60.)
	c = s.root(Vector2(30.,-7.),1.2)
	s.put(c,Vector3(0,.45,0),Vector3(1.6,.9,.8),"6a5244")
	s.put(c,Vector3(-.4,1.05,0),Vector3(.34,.32,.34),"c89a50",.7)
	s.put(c,Vector3(.4,.98,0),Vector3(.5,.16,.4),"4a4c56")
	s.fence(c,Vector3(-.5,0,0),Vector3(.5,0,0),.55)
	s.seal(c,60.)
	when("+cena",func():
		var h: Node3D = s.root(Vector2(45.2,-3.8))
		s.put(h,Vector3(0,1.3,0),Vector3(.12,2.6,.12),"5a4438")
		s.put(h,Vector3(.4,2.5,0),Vector3(.9,.08,.08),"5a4438")
		s.put(h,Vector3(.7,2.2,0),Vector3(.4,.42,.4),"d8a858",.7)
		s.seal(h,80.))
	when("+nebbia",func():
		var h: Node3D = s.root(Vector2(73.2,-6.))
		s.put(h,Vector3(0,1.4,0),Vector3(.12,2.8,.12),"5a4438")
		s.put(h,Vector3(.4,2.7,0),Vector3(.9,.08,.08),"5a4438")
		s.put(h,Vector3(.7,2.4,0),Vector3(.4,.42,.4),"d8a858",.7)
		s.seal(h,80.)
		# Sheep, a few of the forty.
		var q: Node3D = s.root(Vector2(56.,9.4))
		for i in 5:
			var p := Vector3(sin(i*2.4)*1.8,.55,cos(i*2.4)*1.6)
			s.put(q,p,Vector3(.8,.62,1.05),"e8e4da","sphere",Vector3(0,i*1.3,0))
			s.put(q,p+Vector3(0,.12,.55).rotated(Vector3.UP,i*1.3),Vector3(.26,.3,.36),"3a3430","sphere",Vector3(0,i*1.3,0))
			for k in 4:
				s.put(q,p+Vector3(-.2+.4*(k%2),-.38,-.25+.5*(k/2)).rotated(Vector3.UP,i*1.3),Vector3(.08,.4,.08),"3a3430")
		s.seal(q,60.))
	# Washing between two bells.
	var y: Node3D = s.root(Vector2(37.4,-13.4),.42)
	for q in [-1,1]:
		s.put(y,Vector3(q*2.2,1.2,0),Vector3(.1,2.4,.1),"5a4438")
	s.put(y,Vector3(0,2.3,0),Vector3(4.4,.03,.03),"c8b890")
	for i in 5:
		# The wind up here comes from one side only.
		s.put(y,Vector3(-1.6+i*.8,1.98,.22),Vector3(.55,.7,.03),CLOTH[(i*2)%6],"box",Vector3(-.75,0,0))
	s.seal(y,70.)

# The queue: chairs along both bridges, each with its number.
func queue_():
	var r: Node3D = s.root(Vector2.ZERO)
	for i in 9:
		stool(r,14.6+i*1.75,-2.6,PI*.5+.1*sin(i*3.),["7a3038","4a5a6a","6a5a3a"][i%3])
		stool(r,-15.2-i*1.75,2.6,-PI*.5+.1*sin(i*2.),["7a3038","4a5a6a","6a5a3a"][i%3])
	# A sign where the tail begins.
	s.put(r,Vector3(31.6,1.3,2.8),Vector3(.12,2.6,.12),"5a4438")
	s.put(r,Vector3(31.6,2.3,2.8),Vector3(.1,.8,2.4),"7a3038")
	words(r,Vector3(31.6,2.3,2.8),"FINE DELLA FILA",40,"f8e8c0",PI*.5)
	s.wall(Vector2(31.6,2.8),.3)
	s.seal(r,90.)
	# Two chairs that matter more than the others.
	var t: Node3D = s.root(Vector2.ZERO)
	stool(t,32.6,-3.8,1.8,"5a4a7a")
	stool(t,33.,-1.6,1.6,"5a6a4a")
	s.seal(t,60.)

# -------------------------------------------------------- the antechamber

func stores_of(life):
	for p in life.FORT.stores:
		s.wall(p,.8)
		store(roll_(p,true),roll_(p,false))

# A stand that gives numbers, with its paper tongue.
func roll_(p: Vector2,whole: bool) -> Node3D:
	var r: Node3D = s.root(p,atan2(-53.-p.x,-9.-p.y))
	if whole:
		s.put(r,Vector3(0,.7,0),Vector3(.5,1.4,.5),"8a6a34",1)
		s.put(r,Vector3(0,1.75,0),Vector3(1.3,1.1,.8),"8a3040")
		s.put(r,Vector3(0,2.4,0),Vector3(1.5,.18,1.),"c8a050")
		s.put(r,Vector3(0,1.75,0),Vector3(1.,.9,1.),"efe6d0",1,Vector3(0,0,PI*.5))
		for i in 4:
			s.put(r,Vector3(0,1.42-i*.28,.52+i*.07),Vector3(.42,.28,.02),"efe6d0" if i%2 else "dcd2b8","box",Vector3(-.25,0,0))
		words(r,Vector3(0,2.05,.5),"PRENDA UN NUMERO",16,"f8e8c0")
		s.light(r,Vector3(0,2.8,.8),Color("ffc070"),1.2,5.)
	else:
		s.put(r,Vector3(.2,.3,0),Vector3(.5,1.4,.5),"6a5230",1,Vector3(0,0,1.4))
		s.put(r,Vector3(-.7,.45,.3),Vector3(1.3,1.,.8),"5a2430","box",Vector3(.2,.3,.5))
		for i in 14:
			s.put(r,Vector3(sin(i*2.4)*(.5+i*.13),.03,.5+cos(i*2.4)*(.4+i*.1)),Vector3(.36,.015,.24),"efe6d0","box",Vector3(0,i*1.3,0))
	s.seal(r,120.)
	return r

func hall():
	# The carpet, worn in the middle.
	var r: Node3D = s.root(Vector2(-51.,-10.))
	s.put(r,Vector3(0,.02,0),Vector3(38.,.03,4.4),"6e2430")
	for q in [-1,1]:
		s.put(r,Vector3(0,.025,q*1.9),Vector3(38.,.03,.24),"b08a40")
	s.put(r,Vector3(0,.03,0),Vector3(36.,.03,1.2),"8a4a4c")
	s.seal(r,150.)
	# Rows of chairs, with what was left to keep the place.
	rng.seed = 88
	for side in [-1,1]:
		for row in 2:
			var c: Node3D = s.root(Vector2(-47.,-10.+side*(6.2+row*2.6)))
			for i in 6:
				var x := -9.+i*2.1
				if side>0 and row==1 and i<3:
					continue
				stool(c,x,0,PI if side>0 else 0.,"7a3038")
				match (i+row*2+side)%4:
					0: s.put(c,Vector3(x,.62,0),Vector3(.44,.26,.44),["3a3440","6a4a34"][i%2],1)
					1: s.put(c,Vector3(x,.53,0),Vector3(.24,.03,.34),"efe6d0","box",Vector3(0,.4,0))
					2: s.put(c,Vector3(x,.54,0),Vector3(.16,.08,.3),"c8b890","box",Vector3(0,-.5,0))
			s.seal(c,80.)
	# The door of the audience: no wall, and behind it the sky.
	var d: Node3D = s.root(Vector2(-72.6,-10.),PI*.5)
	for q in [-1,1]:
		s.put(d,Vector3(q*2.7,3.6,0),Vector3(1.1,7.2,1.1),"5a5866")
		s.put(d,Vector3(q*2.7,.5,0),Vector3(1.5,1.,1.5),"4a4856")
		s.put(d,Vector3(q*2.7,7.4,0),Vector3(1.5,.5,1.5),"8a6a34")
	s.put(d,Vector3(0,8.1,0),Vector3(7.4,1.2,1.2),"5a5866")
	s.put(d,Vector3(0,9.1,0),Vector3(3.4,1.4,.8),"8a6a34",0)
	s.put(d,Vector3(0,8.1,.64),Vector3(4.4,.8,.08),"8a3040")
	words(d,Vector3(0,8.1,.64),"UDIENZE",96,"f8e8c0")
	s.fence(d,Vector3(-3.2,0,0),Vector3(3.2,0,0),.9)
	s.seal(d,190.)
	when("held",func():
		var h: Node3D = s.root(Vector2(-72.6,-10.),PI*.5)
		leaf(h,Vector3(-1.08,3.6,0),0.)
		leaf(h,Vector3(1.08,3.6,0),0.)
		s.seal(h,190.))
	when("again",func():
		var h: Node3D = s.root(Vector2(-72.6,-10.),PI*.5)
		leaf(h,Vector3(-1.08,3.6,0),0.)
		leaf(h,Vector3(1.08,3.6,0),0.)
		s.seal(h,190.))
	when("free",func():
		var h: Node3D = s.root(Vector2(-72.6,-10.),PI*.5)
		leaf(h,Vector3(-2.1,3.6,1.),-1.35)
		leaf(h,Vector3(2.1,3.6,1.),1.35)
		s.seal(h,190.))
	when("built",func():
		var h: Node3D = s.root(Vector2(-66.6,-9.))
		for z in [-3.4,3.4]:
			s.put(h,Vector3(0,.42,z),Vector3(.6,.1,2.4),"8a6a4a")
			for q in [-1,1]:
				s.put(h,Vector3(0,.2,z+q*.9),Vector3(.5,.4,.12),"4a382e")
		for i in 7:
			s.put(h,Vector3(-3.4,2.7-.3*sin(i*PI/6.),-4.5+i*1.5),Vector3(.03,.3,.24),CLOTH[i%6])
		dusk(h,Vector3(-2.,2.4,0),2.,8.)
		s.seal(h,90.))
	# The desk where audiences were read out.
	var k: Node3D = s.root(Vector2(-44.6,9.),2.4)
	s.put(k,Vector3(0,.7,0),Vector3(.24,1.4,.24),"6a4a34",1)
	s.put(k,Vector3(0,1.45,0),Vector3(1.1,.1,.8),"6a4a34","box",Vector3(.4,0,0))
	s.put(k,Vector3(0,1.54,0),Vector3(.8,.06,.6),"efe6d0","box",Vector3(.4,0,0))
	s.wall(Vector2(-44.6,9.),.5)
	s.seal(k,80.)
	for p in [Vector2(-33.,-5.),Vector2(-52.,-20.),Vector2(-66.,-17.),Vector2(-44.,4.4),Vector2(-68.4,-3.)]:
		lantern(p,"ffb860")

func leaf(h: Node3D,p: Vector3,turn: float):
	s.put(h,p,Vector3(2.1,7.2,.24),"5a3426","box",Vector3(0,turn,0))
	for i in 3:
		s.put(h,p+Vector3(0,-2.3+i*2.3,.14).rotated(Vector3.UP,turn),Vector3(1.5,1.7,.06),"6e4430","box",Vector3(0,turn,0))
	s.put(h,p+Vector3(-.7*signf(p.x),-.6,.24).rotated(Vector3.UP,turn),Vector3(.2,.2,.2),"c8a050","sphere")

# ------------------------------------------------- lamps, kites, the queue

func lookout():
	for spec in [[Vector2(44.6,-50.),"pane"],[Vector2(59.4,-48.6),"corona"],[Vector2(52.,-53.8),"vela"]]:
		var r: Node3D = s.root(spec[0],atan2(52.-spec[0].x,-45.-spec[0].y))
		s.put(r,Vector3(0,.2,0),Vector3(1.,.4,1.),"5a5866",1)
		s.put(r,Vector3(0,1.4,0),Vector3(.18,2.2,.18),"8a6a34",1)
		s.put(r,Vector3(0,2.9,0),Vector3(.8,.9,.8),"ffcb78","sphere")
		s.put(r,Vector3(0,3.45,0),Vector3(.7,.4,.7),"8a6a34",0)
		match spec[1]:
			"pane": s.put(r,Vector3(0,1.6,.2),Vector3(.7,.42,.2),"d8a868","sphere")
			"vela": s.put(r,Vector3(.1,1.65,.16),Vector3(.7,.8,.06),"efe6d0",0)
			"corona":
				for i in 3:
					s.put(r,Vector3(-.2+i*.2,1.7,.16),Vector3(.18,.4,.06),"e0b850",0)
				s.put(r,Vector3(0,1.5,.16),Vector3(.6,.14,.08),"e0b850")
		s.wall(spec[0],.55)
		dusk(r,Vector3(0,2.9,.6),1.6,8.,"ffdca0")
		s.seal(r,130.)
	# The ledger of the stars, and a ladder that goes on for a while.
	var b: Node3D = s.root(Vector2(56.4,-42.4),-2.4)
	s.put(b,Vector3(0,.6,0),Vector3(1.4,1.2,.7),"5a4a5a")
	s.put(b,Vector3(0,1.24,0),Vector3(1.,.1,.6),"efe6d0")
	s.wall(Vector2(56.4,-42.4),.8)
	s.seal(b,70.)
	var l: Node3D = s.root(Vector2(47.4,-52.),.7)
	for q in [-1,1]:
		s.put(l,Vector3(q*.35,3.4,0),Vector3(.09,6.8,.09),"8a6a4a","box",Vector3(.12,0,0))
	for i in 14:
		s.put(l,Vector3(0,.4+i*.46,-.36+i*.055),Vector3(.72,.07,.08),"9a7a54")
	s.wall(Vector2(47.4,-52.),.5)
	s.seal(l,110.)

# Nine kites with their letters, tied to a rail.
func kites():
	var r: Node3D = s.root(Vector2(14.,53.))
	s.put(r,Vector3(0,.9,0),Vector3(5.,.1,.1),"6a4a34")
	for q in [-1,1]:
		s.put(r,Vector3(q*2.3,.45,0),Vector3(.12,.9,.12),"6a4a34")
	for i in 9:
		var up := Vector3(-7.+i*1.9+sin(i*2.)*1.4,7.5+3.*((i*4)%5)*.8,6.+3.*(i%3))
		var from := Vector3(-2.2+i*.55,.95,0)
		var way := up-from
		s.put(r,(up+from)*.5,Vector3(.02,way.length(),.02),"d8ccb0","box",Basis(Quaternion(Vector3.UP,way.normalized())).get_euler())
		s.put(r,up,Vector3(1.3,1.3,.05),["c8503f","e0b050","4f8a9a","efe6d0","8a5a9a"][i%5],"box",Vector3(.5,.1*i,PI*.25))
		s.put(r,up+Vector3(0,0,-.04),Vector3(.05,1.8,.05),"5a4030","box",Vector3(.5,.1*i,0))
		for k in 4:
			s.put(r,up+Vector3(.12*sin(k*2.),-1.1-k*.42,.1),Vector3(.26,.1,.05),CLOTH[(i+k)%6],"box",Vector3(0,0,.5*sin(k*3.)))
	s.fence(r,Vector3(-2.3,0,0),Vector3(2.3,0,0),.3)
	s.seal(r,180.)
	var b: Node3D = s.root(Vector2(8.4,45.6),1.2)
	s.put(b,Vector3(0,.5,0),Vector3(1.2,1.,.8),"b04a3a")
	s.put(b,Vector3(0,.8,.42),Vector3(.7,.1,.05),"2a2020")
	words(b,Vector3(0,.5,.42),"POSTA",30,"f8e8c0")
	s.wall(Vector2(8.4,45.6),.75)
	s.seal(b,60.)
	for p in [Vector2(20.8,45.4),Vector2(-15.,42.),Vector2(-32.,27.),Vector2(54.,-28.),Vector2(47.,-39.6),Vector2(12.,-45.6),Vector2(-24.,-43.)]:
		lantern(p,"cfe0ff")

func hold_(_life):
	pass

func chairs_cart() -> Node3D:
	var r: Node3D = cart("7a3038")
	for i in 3:
		stool(r,-.4+.4*i,-.6+.5*i,i*1.1)
		r.position.y = 0.
	return r
