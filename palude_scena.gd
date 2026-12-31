extends "res://reame_scena.gd"

# What stands in the Bassa dei Lumi: Fondolume on its stilts, the lights that
# lead and mislead, the braziers, the ring of mushrooms, the stage. The common
# part is reame_scena.gd.
const Land = preload("res://palude_terra.gd")
const GLOWS := ["37e0b8","a56bff","4fb4ff","ffc26a"]
var water := ShaderMaterial.new()
var lume := ShaderMaterial.new()
var fires_ := []
var caps := []
var cap_paint := []
var cap_light := []
var wisps := []
var lamps_ := []
var flies: CPUParticles3D
var embers := []

func make_ground():
	return Land.new()

func paints():
	soil.shader = preload("res://palude.gdshader")
	water.shader = preload("res://alba_water.gdshader")
	water.set_shader_parameter("grain",grain)
	water.set_shader_parameter("chart",terra.chart)
	water.set_shader_parameter("seat",Vector2(C.x,C.z))
	water.set_shader_parameter("flow",.35)
	water.set_shader_parameter("deep",Color("0b1a1f"))
	water.set_shader_parameter("bed",Vector3(.05,.06,.05))
	water.set_shader_parameter("foam",Vector3(.05,.16,.15))
	lume.shader = preload("res://lume.gdshader")

func tone() -> Vector3:
	return Vector3(1.05,1.6,1.35)

func hill_spots() -> Array:
	return range(24).map(func(i): return -.36*PI+i/23.*1.72*PI)

func sward_of(x: float,z: float,h: float,walked: float) -> Vector2:
	var p := Vector2(x,z)
	if h<-.5 or p.distance_to(Land.TOWN)<30. or p.distance_to(Land.STAGE)<17. or p.distance_to(Land.RING)<9.:
		return Vector2.ZERO
	var n: float = terra.detail.get_noise_2d(x*1.4+300.,z*1.4)
	return Vector2(clampf(.62+.8*n,.1,1.)*(1.-smoothstep(.15,.55,walked)),smoothstep(.12,-.2,h))

func roomy(p: Vector2,margin: float,path:=.02) -> bool:
	return p.x>-154. and terra.at(C.x+p.x,C.z+p.y)>-.3 and super.roomy(p,margin,path)

func pieces() -> Array:
	return [sheet,floor_boards,houses.bind(0,3),houses.bind(3,6),square,fuochi,braziers,ring,podium,wreck,camps_of,caps_of,snags,
		func(): boulders(260,Vector3(.6,.72,.7),1.),far_hills.bind(30.,64.),errands,swarm,
		func(): mist(range(44).map(func(i): return Vector2(-140.+fmod(i*61.8,340.),-150.+fmod(i*38.2,300.))),Vector2(21,3.2))]

func sheet():
	var node := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(1000,900)
	node.mesh = plane
	node.material_override = water
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.add_child(node)
	node.position = C+Vector3(0,-.36,0)
	land.mirror.add(node,water,func(x,z): return terra.at(x,z)<-.5)

# -------------------------------------------------------------- the village

func floor_boards():
	var p := Land.PIER
	joined(p,0.,func(j):
		var low: float = terra.spot(p).y
		for i in 32:
			j.box("wood" if i%3 else "dark",Vector3(12.8-i*.62,.28-low,0),Vector3(.57,.08,2.8+.12*sin(i*5.)),Vector3(0,.03*sin(i*4.),0))
		for i in 6:
			for s in [-1,1]:
				j.bar("dark",Vector3(11.-i*3.6,-3.,s*1.46),Vector3(11.-i*3.6,1.+.12*sin(i*3.),s*1.46),.1),150.)
	post_light(p+Vector2(9.,2.1),"7ff0d0")
	post_light(p+Vector2(-1.,-2.1),"7ff0d0")
	var t := Land.TOWN
	joined(t,0.,func(j):
		for i in 80:
			var x := -25.+i*.633
			var half := sqrt(maxf(1.,25.4*25.4-x*x))
			j.box("wood" if (i*7)%5 else "dark",Vector3(x,-.05,.4*sin(i*3.)),Vector3(.622,.09,half*2.))
		for i in 26:
			var a := i*TAU/26.
			j.bar("dark",Vector3(sin(a)*24.6,-3.,cos(a)*24.6),Vector3(sin(a)*24.6,.95+.2*sin(i*3.),cos(a)*24.6),.13)
		# Ways down to the ground, where the paths come in.
		for out in [Vector2(-28,16),Vector2(32,-14),Vector2(-4,-32),Vector2(2,68)]:
			var way: Vector2 = out.normalized()
			for k in 9:
				var d := 25.+k*.5
				j.box("wood" if k%2 else "dark",Vector3(way.x*d,-.02-.055*k,way.y*d),Vector3(3.4,.08,.46),Vector3(0,atan2(way.x,way.y),0)),220.)

func houses(first: int,last: int):
	for i in range(first,last):
		var a: float = [48.,88.,146.,208.,256.,318.][i]*PI/180.
		var out := Vector2(sin(a),cos(a))
		cottage(Land.TOWN+out*20.2,a+PI)

func square():
	var t := Land.TOWN
	# A mushroom older than the village grows through the boards.
	var r := root(t+Vector2(0,-1.5))
	var node := solid(r,toadstool(0,5.4,3.6),Vector3(0,-1.,0),lume,240.)
	node.scale = Vector3.ONE
	light(r,Vector3(0,4.2,0),Color(GLOWS[0]),2.6,15.)
	wall(t+Vector2(0,-1.5),1.1)
	for i in 5:
		var a := i*TAU/5.+.4
		post_light(t+Vector2(sin(a),cos(a))*11.5,["ffb468","7ff0d0"][i%2])
	joined(t+Vector2(4.6,7.4),.3,func(j):
		j.box("wood",Vector3(0,.95,0),Vector3(2.6,.1,1.2))
		for s in [-1,1]:
			for z in [-.45,.45]:
				j.bar("dark",Vector3(s*1.15,0,z),Vector3(s*1.15,.95,z),.06)
		j.box("sack",Vector3(0,1.05,0),Vector3(.8,.1,.6)),60.)
	wall(t+Vector2(4.6,7.4),1.3)
	# Nets hung to dry.
	joined(t+Vector2(12.4,-10.6),.8,func(j):
		for s in [-1,1]:
			j.bar("dark",Vector3(s*1.7,0,0),Vector3(s*1.7,2.3,0),.07)
		j.bar("dark",Vector3(-1.7,2.2,0),Vector3(1.7,2.2,0),.04)
		for k in 13:
			j.bar("straw",Vector3(-1.6+k*.265,2.2,0),Vector3(-1.6+k*.265,.5+.1*sin(k*2.),.1),.012)
		for k in 6:
			j.bar("straw",Vector3(-1.6,.6+k*.28,.05),Vector3(1.6,.6+k*.28,.05),.012),70.)
	wall(t+Vector2(12.4,-10.6),1.)

# ---------------------------------------------------------- the three lights

func orb(tint: String,size:=.24,force:=2.6) -> Node3D:
	var r := Node3D.new()
	stage.add_child(r)
	var bead := SphereMesh.new()
	bead.radius = size
	bead.height = size*2.
	bead.radial_segments = 10
	bead.rings = 5
	solid(r,bead,Vector3.ZERO,plain_paint(tint,tint,force),120.)
	light(r,Vector3.ZERO,Color(tint),2.,8.)
	return r

func fuochi():
	for i in 3:
		var o := orb("4fc8ff",.24,1.5)
		o.hide()
		wisps.append(o)

func brazier(p: Vector2,size:=1.) -> Node3D:
	var r := root(p)
	for k in 3:
		var a := k*TAU/3.
		put(r,Vector3(sin(a)*.42,.55,cos(a)*.42)*size,Vector3(.09,1.2*size,.09),"27232b","box",Vector3(.25*cos(a),0,-.25*sin(a)))
	put(r,Vector3(0,1.15*size,0),Vector3(1.2,.36,1.2)*size,"3a3238",.7)
	seal(r,150.)
	wall(p,.75*size)
	var fire := Node3D.new()
	r.add_child(fire)
	fire.position.y = 1.3*size
	var flame: MeshInstance3D = Hearth.flame(fire,Vector3.ZERO,Vector2(1.,1.5)*size)
	flame.visibility_range_end = 180.
	light(fire,Vector3(0,.6,0),Color("ffb060"),2.6,12.)
	fire.hide()
	return fire

func braziers():
	for i in Land.FLAMES.size():
		fires_.append(brazier(Land.FLAMES[i],1.5 if i==Land.FLAMES.size()-1 else 1.))

func cap_at(i: int) -> Vector2:
	var a := i*TAU/5.
	return Land.RING+Vector2(sin(a),-cos(a))*5.6

func ring():
	var r := root(Land.RING)
	put(r,Vector3(0,.02,0),Vector3(3.,.16,3.),"5d6a68",1)
	seal(r,90.)
	for i in 5:
		var node := root(cap_at(i),i*1.3)
		var paint: ShaderMaterial = lume.duplicate()
		solid(node,toadstool(i%3,2.5,1.35),Vector3(0,-.1,0),paint,150.)
		cap_paint.append(paint)
		cap_light.append(light(node,Vector3(0,1.7,0),Color(GLOWS[i%3]),2.2,7.))
		wall(cap_at(i),.55)

func podium():
	var p := Land.STAGE
	joined(p,0.,func(j):
		for i in 54:
			var x := -16.+i*.604
			var half := sqrt(maxf(1.,16.4*16.4-x*x))
			j.box("dark" if (i*7)%5 else "wood",Vector3(x,.02,.3*sin(i*3.)),Vector3(.56,.09,half*2.)),190.)
	for i in 4:
		lamps_.append(brazier(lamp_at(i),1.15))
	for i in 9:
		var a := -1.1+i*.275
		var r := root(p+Vector2(cos(a),sin(a))*18.6,-a)
		put(r,Vector3(0,3.,0),Vector3(.14,6.,3.4),"2c2438","box",Vector3(0,0,.03*sin(i*3.)))
		put(r,Vector3(0,6.1,0),Vector3(.24,.2,3.9),"392b30")
		seal(r,190.)

static func lamp_at(i: int) -> Vector2:
	var a := i*PI*.5+PI*.25
	return Land.STAGE+Vector2(cos(a),sin(a))*10.

func wreck():
	# The boat that did not find the pier, turned over in the river.
	joined(Vector2(-150,66),.9,func(j):
		for k in 15:
			var x := -4.2+k*.6
			var w: float = 1.7*sin((k+.8)*PI/15.6)
			for s in [-1,1]:
				j.bar("dark",Vector3(x,1.5,0),Vector3(x,.9,s*w*.75),.08)
				j.bar("dark",Vector3(x,.9,s*w*.75),Vector3(x,-.5,s*w),.08)
		for s in [-1,1]:
			for q in 4:
				for k in 14:
					var a: float = 1.7*sin((k+.8)*PI/15.6)*(.35+.2*q)
					var b: float = 1.7*sin((k+1.8)*PI/15.6)*(.35+.2*q)
					if (k*5+q*3+s)%7:
						j.bar("wood",Vector3(-4.2+k*.6,1.25-q*.42,s*a),Vector3(-3.6+k*.6,1.25-q*.42,s*b),.13)
		j.bar("dark",Vector3(-4.4,1.5,0),Vector3(4.6,1.5,0),.12),150.)
	wall(Vector2(-150,66),2.6)

func camps_of():
	for spec in [[Vector2(154,-130),.4],[Vector2(168,126),1.3],[Vector2(-66,-122),2.4]]:
		tent(spec[0],spec[1])

# ---------------------------------------------------------- what grows here

# A mushroom: stem, cap, gills that give light. The corners carry the glow.
func toadstool(kind: int,tall: float,wide: float,sides:=14) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var glow := Color(GLOWS[kind])
	var skin := Color(["2f5a50","4a3566","2c4a66","6a4a30"][kind])
	var lines := []
	# Radius, height, colour: up the stem, out under the cap, over it.
	for s in [[.16*wide,0.,Color("5a6258"),.0],[.10*wide,tall*.35,Color("7a8478"),.08],[.085*wide,tall*.8,glow.lerp(Color("8a9488"),.5),.35],
		[.5*wide,tall*.80,glow,.95],[.97*wide,tall*.76,glow,.8],[wide,tall*.785,glow.lerp(skin,.5),.35],[.88*wide,tall*.89,skin,.10],[.5*wide,tall*.985,skin*1.25,.06],[.0,tall*1.02,skin*1.35,.06]]:
		lines.append(s)
	for i in lines.size()-1:
		for k in sides:
			var pts := []
			for c in [[i,k],[i+1,k],[i+1,k+1],[i,k+1]]:
				var l: Array = lines[c[0]]
				var a: float = c[1]*TAU/sides
				var bend: float = .12*wide*sin(l[1]/tall*2.2)
				pts.append([Vector3(sin(a)*l[0]+bend,l[1],cos(a)*l[0]),Color(l[2].r,l[2].g,l[2].b,l[3])])
			for q in [0,1,2,0,2,3]:
				st.set_color(pts[q][1])
				st.add_vertex(pts[q][0])
	st.generate_normals()
	return st.commit()

func caps_of():
	var list := sow(4200,6.4,1.,func(p,n):
		return .55 if n>.08 else (.06 if absf(p.x)<185. and absf(p.y)<150. else .3))
	var parts := [[],[],[]]
	for i in list.size():
		parts[(i*7)%3 if i%4 else 0].append(list[i])
	for kind in 3:
		var tall: float = [7.2,5.4,8.6][kind]
		var wide: float = [2.7,2.2,2.4][kind]
		grove(parts[kind],[toadstool(kind,tall,wide),toadstool(kind,tall,wide,9),toadstool(kind,tall,wide,6)],lume,.34,Vector2(.5,1.15))
	# Small ones in the grass.
	var little := toadstool(0,.42,.2,6)
	var violet := toadstool(1,.34,.17,6)
	var plots := {}
	for i in 1500:
		var p := Vector2(rng.randf_range(-150.,205.),rng.randf_range(-165.,165.))
		if terra.at(C.x+p.x,C.z+p.y)<-.1 or terra.track(C.x+p.x,C.z+p.y)>.6 or p.distance_to(Land.TOWN)<30. or p.distance_to(Land.STAGE)<18.:
			continue
		var slot := Vector3i(floori(p.x/40.),floori(p.y/40.),i%2)
		if not plots.has(slot):
			plots[slot] = []
		plots[slot].append(Transform3D(Basis(Vector3.UP,i).scaled(Vector3.ONE*rng.randf_range(.6,1.5)),spot(p)-Vector3.UP*.03))
	for slot in plots:
		scatter([little,violet][slot.z],plots[slot],0.,58.).material_override = lume

func snags():
	var list := sow(1500,7.,1.,func(_p,n): return .3 if n<-.05 else .05)
	grove(list,[crown(wilds,"snag",false),crown(wilds,"snag",true),sketch(wilds,"snag")],land.canopy,.4,Vector2(.6,1.05))

# ------------------------------------------------------------ small things

func errands():
	for p in T.ERRANDS[0].points:
		thing(0,p,"ffcf8a",func(r):
			put(r,Vector3(0,.3,0),Vector3(.3,.42,.3),"ffd890")
			put(r,Vector3(0,.55,0),Vector3(.42,.1,.42),"3a3238")
			put(r,Vector3(0,.06,0),Vector3(.42,.1,.42),"3a3238"),1.6)
	for i in 4:
		thing(1,T.ERRANDS[1].points[i],"9fe06a",func(r):
			put(r,Vector3(0,.16,0),Vector3(.44,.32,.4),"5a6b2f","sphere")
			for s in [-1,1]:
				put(r,Vector3(s*.12,.33,.13),Vector3(.11,.11,.11),"d8c85a","sphere")
				put(r,Vector3(s*.24,.08,-.04),Vector3(.2,.14,.3),"4d5c2a","sphere")
			if i==3:
				put(r,Vector3(0,.0,0),Vector3(1.3,.06,.9),"9a6a6a")
				put(r,Vector3(0,-.02,0),Vector3(1.9,.06,.5),"795641"),.8)
	for p in T.ERRANDS[2].points:
		var post := root(p)
		put(post,Vector3(0,1.5,0),Vector3(.2,3.6,.2),"493a34",1)
		put(post,Vector3(0,3.05,0),Vector3(.44,.5,.44),"35262e",1)
		seal(post,140.)
		wall(p,.35)
		thing(2,p,"7ff0d0",func(r):
			var flame: MeshInstance3D = Hearth.flame(r,Vector3(0,3.,0),Vector2(.7,1.))
			flame.visibility_range_end = 200.,2.)
	for p in T.ERRANDS[3].points:
		thing(3,p,GLOWS[1],func(r):
			for k in 3:
				solid(r,toadstool(1,.95-.2*k,.42-.07*k,9),Vector3(.32*(k-1),0,.2*(k%2)),lume),1.6)
	thing(5,T.ERRANDS[5].points[0],"ff9a48",func(r): Hearth.bed(land,r,Vector3(0,.3,0),.9,2.9),2.6)
	joined(T.ERRANDS[5].points[0],.2,func(j):
		for i in 10:
			var a := i*TAU/10.
			j.bar("dark",Vector3(sin(a)*.95,0,cos(a)*.95),Vector3(sin(a+.4)*.25,1.5,cos(a+.4)*.25),.09,.06,6))
	wall(T.ERRANDS[5].points[0],.9)

func swarm():
	flies = CPUParticles3D.new()
	flies.amount = 90
	flies.lifetime = 6.
	flies.preprocess = 6.
	flies.local_coords = false
	flies.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	flies.emission_box_extents = Vector3(15,1.6,15)
	flies.direction = Vector3(1,.2,0)
	flies.spread = 180.
	flies.gravity = Vector3.ZERO
	flies.initial_velocity_min = .15
	flies.initial_velocity_max = .5
	var fade := Curve.new()
	for p in [Vector2(0,0),Vector2(.2,1),Vector2(.45,.15),Vector2(.7,1),Vector2(1,0)]:
		fade.add_point(p)
	flies.scale_amount_curve = fade
	var quad := QuadMesh.new()
	quad.size = Vector2(.075,.075)
	var paint := StandardMaterial3D.new()
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	paint.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	paint.albedo_color = Color(1.,.92,.45)
	paint.albedo_texture = dot()
	paint.disable_fog = true
	quad.material = paint
	flies.mesh = quad
	flies.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.add_child(flies)
	for i in 12:
		embers.append(cord())

# A rope between two of the drowned, laid again at every frame.
func cord() -> MeshInstance3D:
	var node := solid(stage,cone(.03,.03,1.,5),Vector3.ZERO,plain_paint("9a8458"),60.)
	node.hide()
	return node

static func lay(node: MeshInstance3D,a: Vector3,b: Vector3):
	var way := b-a
	if way.length()<.1:
		return
	node.position = (a+b)*.5
	node.basis = Basis(Quaternion(Vector3.UP,way.normalized())).scaled_local(Vector3(1,way.length(),1))
	node.show()
