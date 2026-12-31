extends "res://contrada_scena.gd"

# Facciavista, whose houses have a face (two round windows, a door that is a
# mouth, one eyebrow higher than the other), its theatre and the yard of the
# mask maker; on the other side of Senzavolto the cloakroom of the king: a
# wood of coat racks in the open. Points from the middle of citta_vita.gd.
const HOUSES := [Vector2(56.2,-2.6),Vector2(75.,-6.2),Vector2(87.,11.),Vector2(80.,21.6),Vector2(69.,24.4),Vector2(48.4,8.4)]
const WALL := ["c8b49a","b08a78","98a08a","c0a860","a890a0","8fa0aa"]
const ROOF := ["6a3a34","4a4a5a","5a4a34"]
const COATS := ["3a3440","5a3a30","30404a","4a4a3a","6a2a34","55505c","2c2a30"]
const SKIN := ["e8d8c8","d8b89a","b88a6a","f0e4d8"]
const SQUARE := Vector2(66,9)
# Where, and how wide, tall and long.
const CRAGS := [[Vector2(28,9),Vector3(22,24,18)],[Vector2(30,-14),Vector3(24,30,22)],[Vector2(37,-38),Vector3(26,22,24)],[Vector2(28,46),Vector3(26,26,18)],[Vector2(56,47),Vector3(26,20,18)],[Vector2(82,46),Vector3(28,24,20)],[Vector2(108,22),Vector3(18,26,30)],[Vector2(110,-14),Vector3(20,30,30)],[Vector2(104,-52),Vector3(26,24,26)]]
const DESK := Vector2(-76,-5)
var rng := RandomNumberGenerator.new()
var eyes: StandardMaterial3D
var lamps := []

func herb(p: Vector2) -> Node3D:
	return bloom(p,"5a7a4a","f0a050")

func parts(life) -> Array:
	return [ground,paving,rims,func(): stores_of(life),houses,village,theatre,moulds,cloakroom,wax,func(): watchers(life),far_side,func():
		when("@esattori",func(): props["grucce"] = hanger_cart())]

# ------------------------------------------------------------- the ground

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

static func hill(p: Vector2,gap: float) -> float:
	return smoothstep(7.,30.,gap)*(13.+4.*sin(p.x*.17+p.y*.11)+3.*sin(p.y*.31))

# Level near the ways, then heaps of old walls and earth. The hamlet and the
# court have their own ground: a hole is left there.
func ground():
	var level: Mesh = terra.mesh(132.,72.,3.,func(p: Vector2):
		if absf(p.x)<12. and p.y> -46.:
			return INF
		var gap: float = terra.far(p)
		return -.002+hill(p,gap))
	lay(level,[[Transform3D.IDENTITY,"34302e"]],0.)
	# Rocks between the hamlet and the two quarters, and behind them.
	var crag: Material = land.peaks[0].material_override
	var shapes := []
	for i in 3:
		shapes.append(preload("res://wilds.gd").new().peak_mesh(4+i))
	for spec in CRAGS:
		for side in [-1,1]:
			var one := MeshInstance3D.new()
			one.mesh = shapes[int(spec[0].x+side)%3]
			one.material_override = crag
			var box: AABB = one.mesh.get_aabb()
			one.scale = Vector3(spec[1].x,spec[1].y,spec[1].z)/box.size
			one.position = terra.C+Vector3(side*spec[0].x,-4.-box.position.y*one.scale.y,spec[0].y)
			one.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			s.stage.add_child(one)

static func axis_of(plot: Array,p: Vector2) -> Vector2:
	return Geometry2D.get_closest_point_to_segment(p,plot[0],plot[1])

func paving():
	rng.seed = 411
	var slabs := []
	var x := -92.
	while x<92.:
		var z := -54.
		while z<36.:
			var p := Vector2(x+rng.randf_range(-.16,.16),z+rng.randf_range(-.16,.16))
			if absf(p.x)>10.4 and terra.far(p)<.2 and rng.randf()<.88:
				var turn := Basis(Vector3.UP,rng.randf_range(-.09,.09)+(PI*.5 if rng.randf()<.5 else 0.)).scaled_local(Vector3(rng.randf_range(1.22,1.4),1.,rng.randf_range(1.22,1.4)))
				# Warm stone where people live, cold where nobody does.
				slabs.append([Transform3D(turn,Vector3(p.x,.034+rng.randf()*.01,p.y)),(["8a7c6a","786c5e","94846c","6e6458"] if p.x>0. else ["6b6878","5a5868","625c68","565464"])[rng.randi()%4]])
			z += 1.42
		x += 1.42
	var slab := PlaneMesh.new()
	slab.size = Vector2.ONE
	lay(slab,slabs,0.)

# A low wall, broken here and there, where no other floor goes on.
func rims():
	var blocks := []
	for plot in terra.plots:
		var ring := preload("res://cielo_vita_scena.gd").outline(plot,.55)
		for i in ring.size():
			var a := ring[i]
			var b := ring[(i+1)%ring.size()]
			var n := maxi(1,roundi(a.distance_to(b)/1.5))
			for j in n:
				var p := a.lerp(b,(j+.5)/n)
				if absf(p.x)<13.4 or terra.plots.any(func(o): return o!=plot and p.distance_to(axis_of(o,p))<o[2]+.35):
					continue
				var tall := .55+.3*sin(p.x*1.3+p.y*1.9)
				if tall<.32:
					continue
				var turn := Basis(Vector3.UP,atan2(b.x-a.x,b.y-a.y))
				blocks.append([Transform3D(turn.scaled_local(Vector3(.55,tall,a.distance_to(b)/n+.06)),Vector3(p.x,tall*.5-.04,p.y)),"6a6258" if p.x>0. else "4e4c5a"])
	lay(BoxMesh.new(),blocks,140.,true)

# What stands beyond: broken walls and dead trees, only to be looked at.
func far_side():
	rng.seed = 77
	var bits := []
	for i in 260:
		var p := Vector2(rng.randf_range(-118.,118.),rng.randf_range(-66.,33.))
		var gap: float = terra.far(p)
		if gap<4. or gap>22. or absf(p.x)<17.:
			continue
		var up := hill(p,gap)-.8
		var tall := rng.randf_range(1.,5.)
		var turn := Basis(Vector3.UP,rng.randf()*TAU)*Basis(Vector3.RIGHT,rng.randf_range(-.12,.12))
		if i%3:
			bits.append([Transform3D(turn.scaled_local(Vector3(rng.randf_range(1.6,4.6),tall,rng.randf_range(.7,1.3))),Vector3(p.x,up+tall*.4,p.y)),["4e4c5a","5a5450","484552"][i%3]])
		else:
			bits.append([Transform3D(turn.scaled_local(Vector3(.3,tall*1.7,.3)),Vector3(p.x,up+tall*.7,p.y)),"3a302c"])
			for q in [-1,1]:
				bits.append([Transform3D((turn*Basis(Vector3.BACK,q*.8)).scaled_local(Vector3(.16,tall*.8,.16)),Vector3(p.x,up+tall*1.25,p.y)+turn*Vector3(-q*tall*.26,0,0)),"3a302c"])
	lay(BoxMesh.new(),bits,150.,false)

# ------------------------------------------------------------- the town

func house(p: Vector2,n: int):
	var turn := atan2(SQUARE.x-p.x,SQUARE.y-p.y)
	var r: Node3D = s.root(p,turn)
	var skin: String = WALL[n%6]
	var dark := Color(skin).darkened(.45).to_html(false)
	s.put(r,Vector3(0,.2,0),Vector3(5.,.4,4.4),"5a5450")
	s.put(r,Vector3(0,2.1,0),Vector3(4.6,3.6,4.),skin)
	for q in [-1,1]:
		s.put(r,Vector3(q*2.25,2.1,1.96),Vector3(.24,3.6,.16),"5a4438")
		# The roof is a hat, pulled down a little on one side.
		s.put(r,Vector3(q*1.28,4.55,0),Vector3(3.1,.22,5.),ROOF[n%3],"box",Vector3(0,0,-q*.62))
	s.put(r,Vector3(0,4.2,1.86),Vector3(2.6,.9,.2),skin)
	s.put(r,Vector3(0,4.8,1.86),Vector3(1.2,.5,.2),skin)
	s.put(r,Vector3(1.3,5.2,-.8),Vector3(.6,1.6,.6),"6a5a54")
	# Eyes: round windows, lit; a pupil that looks at the neighbours.
	for q in [-1,1]:
		var eye := Vector3(q*1.12,2.85,2.04)
		s.put(r,eye,Vector3(1.16,.12,1.16),dark,1,Vector3(PI*.5,0,0))
		s.put(r,eye+Vector3(0,0,.05),Vector3(.96,.1,.96),"ffe0a0",1,Vector3(PI*.5,0,0))
		s.put(r,eye+Vector3(.16*sin(n*2.3),-.04,.11),Vector3(.34,.08,.34),"3a2c28",1,Vector3(PI*.5,0,0))
		s.put(r,eye+Vector3(0,.78+.13*q*(1 if n%2 else -1),.12),Vector3(1.2,.2,.26),dark,"box",Vector3(0,0,-q*[.24,-.2,.05][n%3]))
	# A nose, and a mouth that opens.
	s.put(r,Vector3(0,2.3,2.2),Vector3(.36,.86,.5),Color(skin).darkened(.12).to_html(false),"sphere")
	s.put(r,Vector3(0,.95,2.02),Vector3(1.5,1.9,.16),dark,1 if n%2 else "box",Vector3.ZERO)
	s.put(r,Vector3(0,.95,2.1),Vector3(1.05,1.6,.12),["8a3a34","4a5a6a","6a5a30"][n%3])
	s.put(r,Vector3(.32,.95,2.2),Vector3(.1,.1,.1),"c8a050","sphere")
	s.put(r,Vector3(0,.1,2.7),Vector3(1.8,.2,.9),"8a7c6a")
	dusk(r,Vector3(0,2.6,3.2),1.8,7.)
	s.wall(p,2.6)
	s.seal(r,170.)

func houses():
	for i in HOUSES.size():
		house(HOUSES[i],i)
	plume(s.stage,at(HOUSES[0],5.8),"cfc8c0",.7)

func stall(p: Vector2,turn: float,cloth_: String,text: String) -> Node3D:
	var r: Node3D = s.root(p,turn)
	s.put(r,Vector3(0,.5,0),Vector3(2.8,1.,.8),"7a5c44")
	for q in [-1,1]:
		s.put(r,Vector3(q*1.5,1.3,-.4),Vector3(.12,2.6,.12),"5a4438")
	s.put(r,Vector3(0,2.6,-.1),Vector3(3.6,.07,1.8),cloth_,"box",Vector3(.2,0,0))
	s.put(r,Vector3(0,2.18,.66),Vector3(3.1,.46,.07),"4a3a40")
	words(r,Vector3(0,2.18,.66),text,38,"f4e8d0")
	s.fence(r,Vector3(-.95,0,0),Vector3(.95,0,0),.75)
	return r

func village():
	for p in [Vector2(59.4,2.),Vector2(71.4,1.8),Vector2(76.6,10.6),Vector2(66.,21.),Vector2(56.6,9.8),Vector2(56.8,22.6),Vector2(48.6,25.),Vector2(69.4,-13.),Vector2(61.6,-21.),Vector2(80.6,-19.)]:
		lantern(p,"ffc888")
	var f: Node3D = s.root(SQUARE)
	Hearth.bed(land,f,Vector3(0,.04,0),.6,1.5)
	s.light(f,Vector3(0,1.4,0),Color("ff9a58"),2.,9.)
	s.wall(SQUARE,.8)
	for i in 5:
		var a := i*TAU/5.+.5
		s.put(f,Vector3(sin(a)*2.9,.24,cos(a)*2.9),Vector3(.8,.48,.8),["7a5c44","6a5040"][i%2],1)
	s.seal(f,90.)
	var inn := stall(Vector2(62.6,22.4),PI-.27,"a84a3a","ALLA BUONA CERA")
	s.put(inn,Vector3(.8,1.3,0),Vector3(.7,.56,.7),"4a4c56",.8)
	for i in 4:
		s.put(inn,Vector3(-1.1+i*.34,1.12,.1),Vector3(.18,.26,.18),"d8c8a0",1)
	plume(inn,Vector3(.8,1.7,0),"f0ece4",.4)
	s.seal(inn,90.)
	var tonic := stall(Vector2(51.6,14.8),1.95,"5a7a5a","TONICI")
	for i in 6:
		s.put(tonic,Vector3(-1.1+i*.42,1.2,.1*(i%2)),Vector3(.2,.38,.2),["b04a3a","5a8a6a","c8a040"][i%3],.7)
	s.seal(tonic,80.)
	var wicks := stall(Vector2(52.4,2.4),1.1,"d8c8a0","CERA ONESTA")
	for i in 7:
		s.put(wicks,Vector3(-1.2+i*.4,1.2+.06*(i%3),.1),Vector3(.12,.42+.12*(i%3),.12),"f0e4c0",1)
		s.put(wicks,Vector3(-1.2+i*.4,1.5+.12*(i%3),.1),Vector3(.08,.15,.08),"ffcb78","sphere")
	s.seal(wicks,80.)
	# Mirrors: a row of frames, one of them turned to the wall.
	var m: Node3D = s.root(Vector2(82.2,14.6),-1.9)
	for i in 4:
		var x := -1.8+i*1.2
		s.put(m,Vector3(x,1.3,0),Vector3(.96,1.9-.2*(i%2),.1),["c8a050","7a5c44","a85a4a","5a6a5a"][i],"box",Vector3(-.1,.12*(i-1.5),0))
		if i!=2:
			s.put(m,Vector3(x,1.32,.07),Vector3(.74,1.6-.2*(i%2),.04),"b8d0dc","box",Vector3(-.1,.12*(i-1.5),0))
	s.put(m,Vector3(0,.12,.1),Vector3(4.8,.24,.8),"6a5040")
	s.fence(m,Vector3(-1.9,0,0),Vector3(1.9,0,0),.6)
	s.seal(m,80.)
	var blind: Node3D = s.root(Vector2(76.4,23.6),-2.6)
	s.put(blind,Vector3(0,1.1,0),Vector3(1.1,2.,.1),"7a5c44","box",Vector3(-.12,0,0))
	s.put(blind,Vector3(0,1.1,.07),Vector3(.86,1.7,.04),"121014","box",Vector3(-.12,0,0))
	s.wall(Vector2(76.4,23.6),.45)
	s.seal(blind,60.)
	# The barber: a chair with ambitions, a striped pole.
	var b: Node3D = s.root(Vector2(73.4,-1.8),-.6)
	s.put(b,Vector3(0,.3,0),Vector3(.3,.6,.3),"4a4c56",1)
	s.put(b,Vector3(0,.66,0),Vector3(.9,.16,.9),"8a3040")
	s.put(b,Vector3(0,1.2,-.4),Vector3(.9,1.,.14),"8a3040","box",Vector3(-.2,0,0))
	for i in 6:
		s.put(b,Vector3(1.5,.5+i*.36,-.3),Vector3(.24,.19,.24),"c84a3a" if i%2 else "f0ece4",1)
		s.put(b,Vector3(1.5,.68+i*.36,-.3),Vector3(.24,.18,.24),"f0ece4" if i%2 else "4a6a9a",1)
	s.wall(Vector2(73.4,-1.8),.7)
	s.wall(Vector2(74.7,-1.2),.3)
	s.seal(b,80.)
	# The painter: an easel, and the portrait in its three states.
	var e: Node3D = s.root(Vector2(74.8,18.8),-2.6)
	for q in [-1,1]:
		s.put(e,Vector3(q*.42,.95,0),Vector3(.07,1.9,.07),"8a6a4a","box",Vector3(-.12,0,-q*.12))
	s.put(e,Vector3(0,1.35,.12),Vector3(1.1,1.4,.06),"f0e8d8","box",Vector3(-.1,0,0))
	s.put(e,Vector3(0,1.1,.17),Vector3(.62,.72,.03),"4a4a5a","box",Vector3(-.1,0,0))
	s.put(e,Vector3(0,1.62,.14),Vector3(.34,.4,.05),"6a5444","sphere")
	s.wall(Vector2(74.8,18.8),.5)
	s.seal(e,60.)
	# The bench worn in two places.
	var k: Node3D = s.root(Vector2(69.2,16.),PI+.4)
	s.put(k,Vector3(0,.42,0),Vector3(2.2,.1,.6),"7a5c44")
	for q in [-1,1]:
		s.put(k,Vector3(q*.8,.2,0),Vector3(.12,.4,.5),"4a382e")
		s.put(k,Vector3(q*.42,.475,0),Vector3(.52 if q<0 else .4,.02,.42),"9a7c5c",1)
	s.wall(Vector2(69.2,16.),.7)
	s.seal(k,60.)
	when("+ritratto_vero",func():
		portrait(Vector2(71.2,20.4),true))
	when("+ritratto_bianco",func():
		portrait(Vector2(71.2,20.4),false))
	when("+cera_candele",func():
		var c: Node3D = s.root(Vector2.ZERO)
		for p in HOUSES:
			var way: Vector2 = (SQUARE-p).normalized()
			for q in [-1,1]:
				var o: Vector2 = p+way*2.9+way.orthogonal()*q*1.5
				s.put(c,Vector3(o.x,.2,o.y),Vector3(.12,.4,.12),"f0e4c0",1)
				s.put(c,Vector3(o.x,.48,o.y),Vector3(.09,.18,.09),"ffcb78","sphere")
		s.seal(c,80.))
	when("+cera_libera",func():
		var c: Node3D = s.root(Vector2(50.2,4.6),1.1)
		s.put(c,Vector3(0,1.4,0),Vector3(1.6,.8,.08),"efe6d0")
		words(c,Vector3(0,1.4,.02),"IL SIGNORE IN CANTINA NON È IN VENDITA",13)
		s.put(c,Vector3(0,.6,0),Vector3(.1,1.2,.1),"5a4438")
		s.wall(Vector2(50.2,4.6),.3)
		s.seal(c,60.))
	when("+stampi_rotti",func():
		var c: Node3D = s.root(Vector2(62.4,11.8))
		s.put(c,Vector3(0,.4,0),Vector3(1.,.8,.7),"6a4a34")
		for i in 9:
			s.put(c,Vector3(sin(i*2.4)*(.3+.1*i),.85 if i<3 else .05,cos(i*2.4)*(.2+.1*i)),Vector3(.22,.1,.16),"e8e0d0","box",Vector3(i,i*2.,0))
		s.seal(c,60.))
	# A sign at the end of the passage.
	var w: Node3D = s.root(Vector2(43.6,31.),-1.2)
	s.put(w,Vector3(0,1.2,0),Vector3(.12,2.4,.12),"5a4438")
	s.put(w,Vector3(0,2.,0),Vector3(2.4,.7,.1),"8a5a4a")
	words(w,Vector3(0,2.,0),"FACCIAVISTA",44,"f8e8c0")
	s.wall(Vector2(43.6,31.),.3)
	s.seal(w,90.)
	# Bunting from house to house: little faces cut in cloth.
	var y: Node3D = s.root(Vector2.ZERO)
	for pair in [[HOUSES[0],HOUSES[1]],[HOUSES[3],HOUSES[4]]]:
		for i in 13:
			var t := (i+1.)/14.
			var p: Vector2 = pair[0].lerp(pair[1],t)
			s.put(y,Vector3(p.x,4.7-1.1*sin(t*PI),p.y),Vector3(.5,.6,.04),["e8d8c8","c8503f","e0b050","8fb0b8"][i%4],"sphere",Vector3(0,.3*sin(i*2.),0))
	s.seal(y,90.)

func portrait(p: Vector2,face: bool):
	var r: Node3D = s.root(p,PI+.35)
	s.put(r,Vector3(0,1.5,0),Vector3(1.5,1.9,.08),"c8a050")
	s.put(r,Vector3(0,1.5,.06),Vector3(1.26,1.66,.04),"7a8a80")
	s.put(r,Vector3(0,1.05,.1),Vector3(.8,.74,.04),"3a3a4a")
	s.put(r,Vector3(0,1.72,.1),Vector3(.5,.62,.05),"d8a888" if face else "f4efe4","sphere")
	if face:
		for q in [-1,1]:
			s.put(r,Vector3(q*.3,1.74,.1),Vector3(.2,.3,.04),"d09a7a","sphere")
			s.put(r,Vector3(q*.1,1.8,.13),Vector3(.06,.06,.03),"3a2c20","sphere")
		s.put(r,Vector3(.02,1.7,.15),Vector3(.12,.18,.08),"c88a6a","sphere")
		s.put(r,Vector3(-.07,1.56,.13),Vector3(.2,.04,.02),"8a3a30","box",Vector3(0,0,-.3))
	for q in [-1,1]:
		s.put(r,Vector3(q*.5,.3,0),Vector3(.08,.6,.08),"5a4438")
	s.wall(p,.6)
	s.seal(r,70.)

# A stage of planks, a curtain, benches: the play is always on.
func theatre():
	var r: Node3D = s.root(Vector2(63.,-44.6))
	s.put(r,Vector3(0,.45,-.6),Vector3(9.,.9,3.4),"7a5c44")
	for i in 9:
		s.put(r,Vector3(-4.+i,.46,1.12),Vector3(.9,.86,.06),["6a4a34","7a5840"][i%2])
	for q in [-1,1]:
		s.put(r,Vector3(q*4.6,2.6,.6),Vector3(.5,5.2,.5),"5a4438")
		s.put(r,Vector3(q*4.6,5.4,.6),Vector3(.9,.9,.9),"c8a050","sphere")
		for i in 5:
			s.put(r,Vector3(q*(4.1-i*.4),2.9,.3+.12*(i%2)),Vector3(.44,4.2-.24*i,.24),"8a2a34" if i%2 else "a03a40")
	s.put(r,Vector3(0,5.1,.6),Vector3(9.4,.7,.3),"8a2a34")
	for i in 8:
		s.put(r,Vector3(-4.+i*1.14,4.6,.68),Vector3(1.1,.5,.16),"c8a050" if i%2 else "a03a40","sphere")
	s.put(r,Vector3(0,2.6,-2.1),Vector3(9.,4.6,.16),"3a4a6a")
	s.put(r,Vector3(-2.2,3.6,-1.98),Vector3(1.1,1.1,.08),"f0e4b0","sphere")
	for i in 5:
		s.put(r,Vector3(-3.6+i*1.8,1.3,-1.9),Vector3(2.2,1.6+.5*(i%2),.1),"4a6a4a","sphere")
	words(r,Vector3(0,5.1,.78),"TEATRO DELLE FACCE",54,"f8e0a0")
	s.fence(r,Vector3(-4.4,0,-.4),Vector3(4.4,0,-.4),1.7)
	dusk(r,Vector3(0,3.4,2.),2.2,10.,"ffd090")
	s.seal(r,150.)
	for row in 3:
		for q in [-1,1]:
			var p := Vector2(64.2+q*2.9,-37.2+row*2.3)
			var b: Node3D = s.root(p)
			s.put(b,Vector3(0,.4,0),Vector3(2.6,.1,.5),"8a6a4a")
			for k in [-1,1]:
				s.put(b,Vector3(k*1.,.2,0),Vector3(.12,.4,.42),"4a382e")
			if row or q>0:
				s.fence(b,Vector3(-.8,0,0),Vector3(.8,0,0),.4)
			s.seal(b,60.)
	# The costume trunk, and the seat of the critic.
	var t: Node3D = s.root(Vector2(58.8,-44.2),.5)
	s.put(t,Vector3(0,.4,0),Vector3(1.5,.8,.9),"5a3a4a")
	s.put(t,Vector3(0,.86,-.3),Vector3(1.5,.12,.9),"6a4a5a","box",Vector3(-.9,0,0))
	for i in 4:
		s.put(t,Vector3(-.5+i*.34,.84,.1),Vector3(.4,.3,.5),["c8503f","e0b050","55505c","8fb0b8"][i],"sphere")
	s.wall(Vector2(58.8,-44.2),.8)
	s.seal(t,70.)
	var c: Node3D = s.root(Vector2(56.4,-41.2),1.2)
	s.put(c,Vector3(0,.4,0),Vector3(1.,.3,.9),"8a2a34")
	s.put(c,Vector3(0,.95,-.4),Vector3(1.,1.1,.2),"8a2a34")
	for q in [-1,1]:
		s.put(c,Vector3(q*.5,.65,0),Vector3(.16,.3,.9),"c8a050")
	s.wall(Vector2(56.4,-41.2),.55)
	s.seal(c,60.)
	when("+stampi_teatro",func():
		var m: Node3D = s.root(Vector2(63.,-44.6))
		for i in 7:
			mask(m,Vector3(-3.6+i*1.2,3.9+.2*sin(i*2.),-1.9),.5,0.,.35*sin(i*3.))
		s.seal(m,90.))

func mask(r: Node3D,p: Vector3,size: float,turn: float,tilt:=0.,tint:="ece6da"):
	s.put(r,p,Vector3(.8,1.05,.3)*size*1.4,tint,"sphere",Vector3(0,turn,tilt))
	for q in [-1,1]:
		s.put(r,p+Vector3(q*.2*size,.12*size,.2*size).rotated(Vector3.BACK,tilt).rotated(Vector3.UP,turn),Vector3(.22,.1,.06)*size,"17141a","sphere",Vector3(0,turn,tilt))

# The yard of the mask maker: a bench, poles with the last masks, three moulds.
func moulds():
	var r: Node3D = s.root(Vector2(80.6,-31.),1.6)
	s.put(r,Vector3(0,.9,0),Vector3(2.6,.14,1.),"8a6a4a")
	for q in [-1,1]:
		s.put(r,Vector3(q*1.1,.42,0),Vector3(.16,.84,.8),"5a4438")
	s.put(r,Vector3(-.6,1.05,0),Vector3(.5,.16,.3),"d8c8a8","sphere")
	s.put(r,Vector3(.4,1.02,.1),Vector3(.08,.08,.5),"6a4a34","box",Vector3(0,.6,0))
	s.put(r,Vector3(.52,1.04,.3),Vector3(.3,.16,.16),"5a5c66","box",Vector3(0,.6,0))
	s.fence(r,Vector3(-.9,0,0),Vector3(.9,0,0),.6)
	s.seal(r,70.)
	var w: Node3D = s.root(Vector2(90.6,-31.),-PI*.5)
	for i in 5:
		s.put(w,Vector3(-3.6+i*1.8,1.5,0),Vector3(.12,3.,.12),"5a4438")
	for up in [1.3,2.5]:
		s.put(w,Vector3(0,up,0),Vector3(7.4,.08,.08),"5a4438")
	s.seal(w,90.)
	when("!+stampi_rotti",func():
		var m: Node3D = s.root(Vector2(90.6,-31.),-PI*.5)
		for i in 12:
			mask(m,Vector3(-3.3+(i%6)*1.32,1.3+1.2*(i/6),.14),.55,0.,.06*sin(i*5.))
		s.seal(m,80.))
	for spec in [[Vector2(78.8,-38.),"bocca"],[Vector2(89.4,-38.),"orecchio"],[Vector2(84.,-40.4),"occhio"]]:
		var p: Vector2 = spec[0]
		var q: Node3D = s.root(p,atan2(84.-p.x,-32.-p.y))
		s.put(q,Vector3(0,.9,0),Vector3(1.5,1.8,.7),"6a6460")
		s.put(q,Vector3(0,1.,.36),Vector3(1.1,1.4,.1),"8a847c","sphere")
		match spec[1]:
			"bocca": s.put(q,Vector3(0,.95,.44),Vector3(.7,.26,.1),"8a3a34","sphere")
			"occhio":
				s.put(q,Vector3(0,1.05,.44),Vector3(.7,.4,.1),"f0ece4","sphere")
				s.put(q,Vector3(0,1.05,.49),Vector3(.24,.24,.06),"3a4a6a","sphere")
			"orecchio":
				s.put(q,Vector3(0,1.05,.42),Vector3(.5,.8,.1),"d8b89a","sphere")
				s.put(q,Vector3(.04,1.05,.47),Vector3(.24,.46,.06),"a87a5a","sphere")
		s.wall(p,.95)
		s.seal(q,90.)

# --------------------------------------------------------- the cloakroom

# A coat on its hanger, with the face it belongs to at the right height.
func coat(r: Node3D,p: Vector3,turn: float,n: int,face:=true):
	var tint: String = COATS[n%7]
	var b := Basis(Vector3.UP,turn)
	s.put(r,p+Vector3(0,2.08,0),Vector3(.7,.05,.06),"8a6a4a","box",Vector3(0,turn,0))
	s.put(r,p+Vector3(0,1.42,0),Vector3(.62,1.25,.26),tint,.72,Vector3(0,turn,0))
	for q in [-1,1]:
		s.put(r,p+b*Vector3(q*.36,1.52,0),Vector3(.17,.95,.2),tint,"box",Vector3(0,turn,q*.12))
	if face:
		s.put(r,p+b*Vector3(0,2.3,.04),Vector3(.27,.36,.2),SKIN[(n*3)%4],"sphere",Vector3(0,turn,0))

func rack(p: Vector2,turn: float,many: int,n: int):
	var r: Node3D = s.root(p,turn)
	var long := many*.86
	for q in [-1,1]:
		s.put(r,Vector3(q*long*.5,1.2,0),Vector3(.1,2.4,.1),"4a3a34")
		s.put(r,Vector3(q*long*.5,.06,0),Vector3(.12,.12,1.),"4a3a34")
	s.put(r,Vector3(0,2.36,0),Vector3(long,.07,.07),"b89a5a")
	for i in many:
		coat(r,Vector3((i-(many-1)*.5)*.86,0,0),PI*.5+.5*sin(i*2.+n),i+n)
	s.fence(r,Vector3(-long*.5,0,0),Vector3(long*.5,0,0),.45)
	s.seal(r,100.)

func cloakroom():
	for spec in [[Vector2(-71.,10.6),0.,5],[Vector2(-65.,-17.6),.1,3],[Vector2(-77.6,-18.),-.2,4],[Vector2(-87.4,-1.),PI*.5,4],[Vector2(-52.6,-5.6),PI*.5,4]]:
		rack(spec[0],spec[1],spec[2],int(spec[0].x)*-1)
	# The desk, with its bell and its ledger.
	var d: Node3D = s.root(DESK,PI*.5)
	s.put(d,Vector3(0,.6,0),Vector3(4.6,1.2,.9),"5a2a30")
	s.put(d,Vector3(0,1.24,0),Vector3(5.,.12,1.2),"8a5a3a")
	for i in 4:
		s.put(d,Vector3(-1.7+i*1.13,.62,.47),Vector3(.9,.9,.05),"6e363a")
	s.put(d,Vector3(1.4,1.4,.1),Vector3(.3,.2,.3),"d8b050","sphere")
	s.put(d,Vector3(-.6,1.36,.05),Vector3(1.1,.12,.7),"efe6d0")
	s.fence(d,Vector3(-2.1,0,0),Vector3(2.1,0,0),.7)
	s.seal(d,120.)
	# The wardrobe behind it: doors taller than any coat.
	var w: Node3D = s.root(Vector2(-88.4,-8.),PI*.5+.12)
	s.put(w,Vector3(0,3.4,-.9),Vector3(6.4,6.8,.3),"3a2428")
	for q in [-1,1]:
		s.put(w,Vector3(q*3.3,3.4,0),Vector3(.5,6.8,1.9),"5a3438")
		s.put(w,Vector3(q*3.3,7.2,0),Vector3(.8,1.,.8),"c8a050","sphere")
	s.put(w,Vector3(0,6.9,0),Vector3(7.2,.7,2.2),"5a3438")
	s.put(w,Vector3(0,7.6,.1),Vector3(3.,1.1,.6),"c8a050","sphere")
	words(w,Vector3(0,6.9,1.12),"GUARDAROBA",92,"f4dca0")
	s.put(w,Vector3(0,5.6,0),Vector3(6.2,.1,.1),"b89a5a")
	s.fence(w,Vector3(-3.4,0,0),Vector3(3.4,0,0),1.)
	s.seal(w,180.)
	for what in ["held","again"]:
		when(what,func():
			var m: Node3D = s.root(Vector2(-88.4,-8.),PI*.5+.12)
			for i in 15:
				mask(m,Vector3(-2.4+(i%5)*1.2,1.5+1.35*(i/5),-.5),.62,0.,.05*sin(i*3.),SKIN[i%4])
			s.seal(m,120.))
	when("built",func():
		var m: Node3D = s.root(Vector2(-88.4,-8.),PI*.5+.12)
		s.put(m,Vector3(0,4.6,1.),Vector3(5.6,.9,.1),"f0e4c8")
		words(m,Vector3(0,4.6,1.02),"PRENDETE PURE",80)
		s.seal(m,140.)
		for p in [Vector2(-68.,-6.8),Vector2(-70.,3.6)]:
			var b: Node3D = s.root(p,.4)
			s.put(b,Vector3(0,.42,0),Vector3(2.2,.1,.6),"8a6a4a")
			for q in [-1,1]:
				s.put(b,Vector3(q*.8,.2,0),Vector3(.12,.4,.5),"4a382e")
			s.seal(b,70.)
		var f: Node3D = s.root(Vector2(-66.4,-2.))
		Hearth.bed(land,f,Vector3(0,.04,0),.55,1.3)
		s.light(f,Vector3(0,1.4,0),Color("ff9a58"),1.8,9.)
		s.seal(f,80.))
	# The hook of the staff.
	var h: Node3D = s.root(Vector2(-61.6,12.2),2.6)
	s.put(h,Vector3(0,1.1,0),Vector3(.12,2.2,.12),"5a4438")
	s.put(h,Vector3(0,2.1,.12),Vector3(.5,.08,.24),"b89a5a")
	s.put(h,Vector3(0,1.7,.08),Vector3(.8,.3,.05),"efe6d0")
	words(h,Vector3(0,1.7,.08),"PERSONALE",20)
	s.wall(Vector2(-61.6,12.2),.35)
	s.seal(h,80.)
	when("+reso",func():
		var c: Node3D = s.root(Vector2(-60.6,13.),2.6)
		s.put(c,Vector3(0,.5,0),Vector3(.7,1.,.5),"6a4a34")
		s.put(c,Vector3(0,1.03,0),Vector3(.5,.06,.3),"efe6d0")
		s.seal(c,60.))
	for p in [Vector2(-54.,16.),Vector2(-58.4,-8.6),Vector2(-80.4,-13.),Vector2(-82.4,2.8),Vector2(-47.6,26.),Vector2(-67.6,-25.),Vector2(-88.,-24.)]:
		lantern(p,"b8c8ff")

func stores_of(life):
	for p in life.FORT.stores:
		s.wall(p,.9)
		store(round_rack(p,true),round_rack(p,false))

# A rack that turns, bolted with a padlock as large as a loaf.
func round_rack(p: Vector2,whole: bool) -> Node3D:
	var r: Node3D = s.root(p,atan2(-69.-p.x,-3.-p.y))
	s.put(r,Vector3(0,.1,0),Vector3(1.6,.2,1.6),"4a3a34",1)
	s.put(r,Vector3(0,1.4,0),Vector3(.16,2.8,.16),"b89a5a",1)
	for i in 6:
		var a := i*TAU/6.
		s.put(r,Vector3(sin(a)*.5,2.5,cos(a)*.5),Vector3(.06,.06,1.),"b89a5a","box",Vector3(0,a,0))
		if whole:
			coat(r,Vector3(sin(a)*.95,0,cos(a)*.95),a,i*2+1)
		else:
			s.put(r,Vector3(sin(a)*.95,2.36,cos(a)*.95),Vector3(.5,.04,.05),"8a6a4a","box",Vector3(0,a,.2))
	if whole:
		s.put(r,Vector3(0,.9,1.2),Vector3(.5,.5,.2),"c8a050")
		s.light(r,Vector3(0,2.9,1.),Color("a8b8ff"),1.2,5.)
	else:
		s.put(r,Vector3(.8,.12,1.1),Vector3(.5,.2,.5),"c8a050","box",Vector3(0,.7,0))
	s.seal(r,120.)
	return r

# The old waxworks: vats, candles as tall as a man, a floor that remembers.
func wax():
	rng.seed = 19
	for spec in [[Vector2(-58.6,-46.6),1.5],[Vector2(-65.4,-49.),1.2],[Vector2(-70.6,-39.4),1.3]]:
		var p: Vector2 = spec[0]
		var r: Node3D = s.root(p)
		var k: float = spec[1]
		s.put(r,Vector3(0,.5*k,0),Vector3(1.9*k,1.*k,1.9*k),"4a4c56",1)
		s.put(r,Vector3(0,1.*k,0),Vector3(1.66*k,.08,1.66*k),"f0dcae",1)
		for i in 5:
			var a := i*1.3
			s.put(r,Vector3(sin(a)*.95*k,.6*k,cos(a)*.95*k),Vector3(.2,.7*k,.12),"f0dcae","sphere",Vector3(0,a,0))
		s.wall(p,1.05*k)
		s.seal(r,90.)
	var c: Node3D = s.root(Vector2(-63.,-42.))
	for i in 26:
		var a := rng.randf()*TAU
		var far := rng.randf_range(4.4,8.6)
		var tall := rng.randf_range(.5,2.2)
		var q := Vector2(sin(a)*far,cos(a)*far)
		if Vector2(-63,-42).distance_to(Vector2(-63,-42)+q)<4. or absf(q.x+1.)<3.2 and q.y>3. or q.x< -4. and absf(q.y-2.)<3.:
			continue
		s.put(c,Vector3(q.x,tall*.5,q.y),Vector3(.34,tall,.34),"eadcb4",1)
		if i%2:
			s.put(c,Vector3(q.x,tall+.12,q.y),Vector3(.13,.3,.13),"ffcb78","sphere")
		if tall>1.2:
			s.wall(Vector2(-63,-42)+q,.25)
	for i in 9:
		s.put(c,Vector3(rng.randf_range(-6.,6.),.012,rng.randf_range(-6.,6.)),Vector3(rng.randf_range(1.,2.6),.02,rng.randf_range(.8,2.)),"d8c8a0",1)
	s.light(c,Vector3(3.,2.,-3.),Color("ffc070"),1.6,10.)
	s.light(c,Vector3(-5.,2.,2.),Color("ffc070"),1.4,9.)
	s.seal(c,110.)

# ------------------------------------------------------ those who look

func watchers(life):
	eyes = StandardMaterial3D.new()
	eyes.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	eyes.albedo_color = Color("2a2632")
	for i in life.WATCHERS.size():
		var p: Vector2 = life.WATCHERS[i]
		var to := Vector2(66,2) if i!=7 else Vector2(44,29)
		var r: Node3D = s.root(p,atan2(to.x-p.x,to.y-p.y))
		s.put(r,Vector3(0,.4,0),Vector3(1.2,.8,1.2),"5a5868")
		s.put(r,Vector3(0,1.9,0),Vector3(.95,2.2,.8),"74707e",.6)
		s.put(r,Vector3(0,2.9,0),Vector3(1.05,.5,.66),"74707e","sphere")
		s.put(r,Vector3(0,3.5,.02),Vector3(.56,.76,.6),"807c8a","sphere")
		for k in 5:
			s.put(r,Vector3(-.2+k*.1,3.98-.03*absi(k-2),0),Vector3(.08,.3,.1),"9a7554",0)
		s.wall(p,.75)
		s.seal(r,120.)
		for q in [-1,1]:
			var ball := MeshInstance3D.new()
			var drop := SphereMesh.new()
			drop.radius = .075
			drop.height = .1
			drop.radial_segments = 8
			drop.rings = 4
			ball.mesh = drop
			ball.material_override = eyes
			ball.position = Vector3(q*.13,3.56,.29)
			ball.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			ball.visibility_range_end = 90.
			r.add_child(ball)
		var l := OmniLight3D.new()
		l.position = Vector3(0,3.4,1.1)
		l.light_color = Color("8ab8ff")
		l.omni_range = 9.
		l.hide()
		r.add_child(l)
		lamps.append(l)

# 0 asleep, up to 1 waking, more: awake; 3 they have seen somebody.
func gaze(force: float):
	var tint := Color("ff5a48") if force>2.5 else Color("a8ccff")
	eyes.albedo_color = Color("2a2632").lerp(tint,clampf(force,0.,1.))
	for l in lamps:
		if is_instance_valid(l):
			l.visible = force>.02
			l.light_color = tint
			l.light_energy = 1.6*minf(force,2.)

func hanger_cart() -> Node3D:
	var r: Node3D = cart("5a3438")
	for i in 3:
		coat(r,Vector3(0,.6,-1.+i),PI*.5,i*2)
	return r
