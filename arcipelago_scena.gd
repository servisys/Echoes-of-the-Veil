extends "res://reame_scena.gd"

# What stands in Le Affiorate: Riparo, round huts of white stone around the
# pole that measures the tide; the pines, the true light, the ring of faces,
# the creature whose back is an island. The common part is reame_scena.gd;
# what its life adds is in arcipelago_vita_scena.gd.
const Land = preload("res://arcipelago_terra.gd")
# Where the houses stand around the pole, in degrees.
const HOUSES := [200.,240.,320.,55.,88.,165.]
var water := ShaderMaterial.new()
var needles := StandardMaterial3D.new()
# The sea itself: it rises with the tide, see arcipelago_vita.gd.
var sea: MeshInstance3D

func make_ground():
	return Land.new()

func paints():
	soil.shader = preload("res://arcipelago.gdshader")
	water.shader = preload("res://alba_water.gdshader")
	water.set_shader_parameter("grain",grain)
	water.set_shader_parameter("chart",terra.chart)
	water.set_shader_parameter("seat",Vector2(C.x,C.z))
	water.set_shader_parameter("flow",1.6)
	water.set_shader_parameter("low",Color("e0bd8c"))
	water.set_shader_parameter("deep",Color("0c3a40"))
	water.set_shader_parameter("bed",Vector3(.30,.40,.34))
	water.set_shader_parameter("foam",Vector3(.62,.62,.52))
	water.set_shader_parameter("glow",Vector3(.9,.66,.36))
	needles.vertex_color_use_as_albedo = true
	needles.vertex_color_is_srgb = true
	needles.roughness = .95
	needles.cull_mode = BaseMaterial3D.CULL_DISABLED

func tone() -> Vector3:
	return Vector3(1.05,1.12,.8)

func sward_of(x: float,z: float,h: float,walked: float) -> Vector2:
	var p := Vector2(x,z)
	if p.distance_to(Land.TOWN)<25. or p.distance_to(Land.FALSE_LIGHT)<16.:
		return Vector2.ZERO
	var n: float = terra.noise.get_noise_2d(x*1.4+800.,z*1.4)
	return Vector2(clampf(.45+1.4*n,0.,.85)*smoothstep(.8,1.6,h)*(1.-smoothstep(.15,.55,walked)),.35)

# Nothing stands where one wades: a stone there would close the way.
func roomy(p: Vector2,margin: float,path:=.02) -> bool:
	var h: float = terra.spot(p).y
	return (h>.35 or h<-1.4) and super.roomy(p,margin,path)

func pieces() -> Array:
	return [ocean,dock,village,houses.bind(0,3),houses.bind(3,6),beacon_true,faces,carrier,pines,
		func(): boulders(150,Vector3(.86,.86,.8),.45),poles,errands,
		func(): mist(range(30).map(func(i): return Vector2(-190.+fmod(i*67.,380.),-150.+fmod(i*43.,300.))),Vector2(30,4.4))]

func ocean():
	sea = MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(1300,1200)
	sea.mesh = plane
	sea.material_override = water
	sea.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.add_child(sea)
	sea.position = C+Vector3(0,Land.SEA,0)
	land.mirror.add(sea,water,func(x,z): return terra.at(x,z)<Land.SEA-.2)

func dock():
	var p := Land.PIER
	joined(p,0.,func(j):
		var low: float = terra.spot(p).y
		for i in 32:
			j.box("wood" if i%3 else "dark",Vector3(12.8-i*.62,.28-low,0),Vector3(.57,.08,2.8+.12*sin(i*5.)),Vector3(0,.03*sin(i*4.),0))
		for i in 6:
			for s in [-1,1]:
				j.bar("dark",Vector3(11.-i*3.6,-3.,s*1.46),Vector3(11.-i*3.6,1.+.12*sin(i*3.),s*1.46),.1),150.)
	post_light(p+Vector2(12.,2.3))
	post_light(p+Vector2(12.,-2.3))

# -------------------------------------------------------------- the village

func houses(from: int,to: int):
	for i in range(from,to):
		var a: float = HOUSES[i]*PI/180.
		var p := Land.TOWN+Vector2(sin(a),cos(a))*19.4
		var tall: float = [4.6,5.2,4.4,5.,4.7,5.6][i]
		var r := joined(p,a+PI,func(j):
			j.bar("bone",Vector3(0,-.6,0),Vector3(0,2.2,0),2.95,2.75,14)
			for k in 3:
				j.bar("straw" if k%2==0 else "sack",Vector3(0,2.+k*(tall-2.)/3.,0),Vector3(0,2.05+(k+1)*(tall-2.)/3.,0),3.5-k*1.1,2.45-k*1.1+.06,14)
			j.bar("dark",Vector3(0,tall-.4,0),Vector3(0,tall+.9,0),.07,.03)
			for k in 7:
				var b := k*TAU/7.+.4
				j.bar("dark",Vector3(sin(b)*3.35,2.05,cos(b)*3.35),Vector3(sin(b)*1.3,tall-1.1,cos(b)*1.3),.035)
			for s in [-1,1]:
				j.box("dark",Vector3(s*.72,1.,2.75),Vector3(.18,2.1,.34))
			j.box("dark",Vector3(0,2.08,2.8),Vector3(1.8,.2,.5))
			j.box("bone",Vector3(0,.06,3.3),Vector3(1.9,.16,.9))
			j.box("wood",Vector3(2.2,.32,2.7),Vector3(1.4,.1,.5),Vector3(0,.7,0)),190.)
		put(r,Vector3(0,1.,2.76),Vector3(1.3,2.,.12),"241f22")
		put(r,Vector3(0,.98,2.84),Vector3(1.1,1.8,.06),["3f7f86","b5653f","4f6f9a","8a5a7a","6a8a4a","b08a40"][i])
		for s in [-1,1]:
			var b: float = s*.85
			put(r,Vector3(sin(b)*2.86,1.35,cos(b)*2.86),Vector3(.5,.5,.12),"ffcf86","box",Vector3(0,b,0))
		seal(r,120.)
		light(r,Vector3(0,1.9,4.),Color("ffb468"),1.3,6.)
		wall(p,3.05)

func village():
	var t := Land.TOWN
	# The pole that measures the tide: rings of paint, and the highest one of all.
	joined(t,.4,func(j):
		j.bar("dark",Vector3(0,-.5,0),Vector3(0,9.,0),.32,.24,10)
		for i in 9:
			j.bar("bone" if i%2 else "coral",Vector3(0,.9+i*.8,0),Vector3(0,1.2+i*.8,0),.36,.35,10)
		j.box("wood",Vector3(0,8.9,0),Vector3(2.2,.12,.5))
		for s in [-1,1]:
			j.bar("straw",Vector3(s*.9,8.8,0),Vector3(s*.9,7.4,0),.03)
			j.bar("iron",Vector3(s*.9,7.4,0),Vector3(s*.9,7.,0),.14,.26,9)
		for i in 5:
			var a := i*TAU/5.
			j.blob("bone",Vector3(sin(a)*.8,.1,cos(a)*.8),Vector3(.8,.5,.7),a),200.)
	wall(t,.9)
	# A boat pulled up on the sand, that children sail every afternoon.
	joined(t+Vector2(1.,8.6),PI+.1,func(j):
		for s in [-1,1]:
			for q in 3:
				for i in 6:
					var x := -1.5+i*.6
					var wide := .75*sin((i+.8)*PI/6.6)+.12
					j.box("wood" if (i+q)%3 else "dark",Vector3(x,.2+q*.2,s*(wide*(.6+.2*q))),Vector3(.62,.21,.06),Vector3(s*.35,0,0))
		j.box("dark",Vector3(0,.12,0),Vector3(3.4,.12,.2))
		j.box("wood",Vector3(.2,.5,0),Vector3(.3,.06,1.2)),80.)
	wall(t+Vector2(1.,9.3),.7)
	for spec in [[Vector2(-8.6,6.),"ffb468"],[Vector2(8.8,-5.6),"ffb468"],[Vector2(-6.8,-8.4),"b8f0dc"],[Vector2(8.,7.4),"b8f0dc"]]:
		post_light(t+spec[0],spec[1])

# The lighthouse nobody has lit since: white stone, a cage for the lamp.
func beacon_true():
	var p := Land.TRUE_LIGHT+Vector2(5.,2.)
	joined(p,.3,func(j):
		j.bar("bone",Vector3(0,-1.5,0),Vector3(0,3.4,0),2.5,2.1,14)
		j.bar("coral",Vector3(0,3.4,0),Vector3(0,5.6,0),2.1,1.86,14)
		j.bar("bone",Vector3(0,5.6,0),Vector3(0,9.4,0),1.86,1.45,14)
		j.bar("dark",Vector3(0,9.4,0),Vector3(0,9.65,0),2.1,2.1,14)
		for i in 8:
			var a := i*TAU/8.
			j.bar("dark",Vector3(sin(a)*1.2,9.6,cos(a)*1.2),Vector3(sin(a)*1.2,11.4,cos(a)*1.2),.05)
			j.bar("dark",Vector3(sin(a)*2.,9.6,cos(a)*2.),Vector3(sin(a)*2.,10.4,cos(a)*2.),.04)
		j.bar("dark",Vector3(0,11.4,0),Vector3(0,12.6,0),1.5,.1,12)
		j.box("dark",Vector3(-1.2,1.1,-1.9),Vector3(1.1,2.1,.3),Vector3(0,.56,0)),300.)
	wall(p,2.6)

# Eleven faces of stone around nothing. They look at the water.
func faces():
	for i in 11:
		var a := i*TAU/11.+.2
		var p := Land.RING+Vector2(sin(a),cos(a))*11.5
		# Room for the two ways in.
		if absf(angle_difference(a,atan2(-22.,52.)))<.3 or absf(angle_difference(a,atan2(42.,-8.)))<.3:
			continue
		var tall: float = [3.4,2.6,4.2,3.,3.8,2.2,3.6,4.4,2.8,3.2,4.][i]
		var r := root(p,a)
		put(r,Vector3(0,tall*.45,0),Vector3(1.5,tall,1.1),"8d8f86","box",Vector3(-.06,0,.05*sin(i*3.)))
		put(r,Vector3(0,tall*.9,-.02),Vector3(1.55,.5,1.2),"7c7f76","box",Vector3(-.06,0,.05*sin(i*3.)))
		put(r,Vector3(0,tall*.62,.6),Vector3(.3,tall*.34,.4),"9a9c92","box",Vector3(-.2,0,0))
		for s in [-1,1]:
			put(r,Vector3(s*.42,tall*.72,.54),Vector3(.36,.16,.1),"23282a")
		put(r,Vector3(0,tall*.36,.55),Vector3(.7,.1,.1),"3b3f3c")
		wall(p,.95)
		seal(r,170.)
	# The bell of the sagrestano, between two posts.
	var b: Vector2 = T.ERRANDS[3].points[0]
	joined(b,.1,func(j):
		for s in [-1,1]:
			j.bar("dark",Vector3(s*1.1,0,0),Vector3(s*.9,3.2,0),.12)
		j.bar("dark",Vector3(-1.3,3.2,0),Vector3(1.3,3.2,0),.11)
		j.bar("iron",Vector3(0,2.9,0),Vector3(0,2.2,0),.16,.46,12)
		j.bar("straw",Vector3(.1,2.3,0),Vector3(.16,1.,.1),.02),120.)
	wall(b,.9)

# The one who carries: a head as big as a house, asleep on the sand.
func carrier():
	var p := Land.HEAD+Vector2(-3.,-1.)
	var r := root(p,PI*.5-.75)
	var skin := plain_paint("22361c")
	var pale := plain_paint("3c4a24")
	var ball := SphereMesh.new()
	ball.radial_segments = 16
	ball.rings = 9
	for spec in [[Vector3(0,1.7,-.4),Vector3(4.4,3.9,6.6),skin],[Vector3(0,1.,-3.2),Vector3(3.3,2.3,3.8),pale],[Vector3(0,1.3,-4.5),Vector3(1.7,1.9,1.8),skin],[Vector3(0,1.1,3.2),Vector3(3.8,3.2,6.),skin],[Vector3(0,.7,6.2),Vector3(5.2,3.2,6.4),skin]]:
		var part := solid(r,ball,spec[0],spec[2],220.)
		part.scale = spec[1]
	for i in 5:
		put(r,Vector3(0,2.5-.1*i,2.2+i*1.15),Vector3(1.7+.25*i,.3,.4),"5b6242","box",Vector3(0,0,.04*sin(i*3.)))
	for s in [-1,1]:
		var lid := solid(r,ball,Vector3(s*1.75,2.65,-1.7),pale,200.)
		lid.scale = Vector3(1.,1.2,1.7)
		put(r,Vector3(s*2.12,2.6,-1.75),Vector3(.45,.75,1.05),"e8bc52","sphere")
		put(r,Vector3(s*2.31,2.6,-1.78),Vector3(.12,.6,.22),"14100c","sphere")
		put(r,Vector3(s*.45,1.75,-5.15),Vector3(.2,.16,.2),"14100c","sphere")
		put(r,Vector3(s*1.35,.75,-3.9),Vector3(.12,.1,2.4),"1d221c","box",Vector3(0,-s*.35,0))
	for i in 4:
		put(r,Vector3(1.1*sin(i*2.3),3.42-.1*i*i,-.6+i*.7),Vector3(1.1,.4,.9),"6f7a55","stone",Vector3(0,i*1.3,0))
	seal(r,220.)
	for z in [-3.6,-1.4,1.2,3.6,6.4]:
		wall_at(r,Vector3(0,0,z),2.4)
	# The barnacles of a very long time, on the back.
	for i in 9:
		var a := i*2.4
		var q := Land.SHELL+Vector2(sin(a),cos(a))*(12.+i*2.1)
		if not roomy(q,2.2):
			continue
		var c := root(q,a)
		put(c,Vector3(0,.7,0),Vector3(2.2,1.8,2.2),"8f9180",.45)
		put(c,Vector3(0,1.56,0),Vector3(.8,.14,.8),"1f2a26",1)
		wall(q,1.1)
		seal(c,130.)

# ---------------------------------------------------------- what grows here

# A pine shaped by one wind: a bent trunk, a few arms, flat crowns.
static func pine(seed_value: int,sides: int,crowns: int) -> ArrayMesh:
	var chance := RandomNumberGenerator.new()
	chance.seed = seed_value
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Facets, as cut with a knife.
	st.set_smooth_group(-1)
	var tube := func(a: Vector3,b: Vector3,ra: float,rb: float):
		var way := (b-a).normalized()
		var x := way.cross(Vector3(.3,.1,.95)).normalized()
		var z := way.cross(x)
		for k in sides:
			var u := x*cos(k*TAU/sides)+z*sin(k*TAU/sides)
			var v := x*cos((k+1)*TAU/sides)+z*sin((k+1)*TAU/sides)
			for c in [a+u*ra,b+u*rb,b+v*rb,a+u*ra,b+v*rb,a+v*ra]:
				st.set_color(Color("5a4238").lerp(Color("8a6a52"),clampf(c.y/8.,0.,1.)))
				st.add_vertex(c)
	var last := Vector3(0,-.4,0)
	var lean := Vector3(chance.randf_range(.1,.34),1.,chance.randf_range(-.1,.16))
	for q in 4:
		var next := last+lean*1.55+Vector3(chance.randf_range(-.2,.2),0,chance.randf_range(-.2,.2))
		tube.call(last,next,.34-.055*q,.29-.055*q)
		last = next
	var round_ := sides+2
	for c in crowns:
		var a := c*TAU/maxf(1.,crowns-1.)+chance.randf()
		var far := 0. if c==0 else chance.randf_range(1.5,2.3)
		var mid := last+Vector3(sin(a)*far,.75+(.55 if c==0 else chance.randf_range(-.5,.2)),cos(a)*far)
		tube.call(last-Vector3.UP*.3,mid,.12,.05)
		var wide := chance.randf_range(1.5,2.1)
		var tall := wide*.36
		# A cushion: a flat belly and three rings above it.
		var rings_ := [[.55,-.35],[1.,0.],[.72,.62],[0.,1.]]
		for k in 3:
			for i in round_:
				var corner := func(ring_: Array,n: int) -> Vector3:
					var w: float = wide*ring_[0]*(1.+.16*sin(n%round_*2.7+c))
					return mid+Vector3(sin(n*TAU/round_)*w,tall*ring_[1],cos(n*TAU/round_)*w)
				var quad := [corner.call(rings_[k],i),corner.call(rings_[k+1],i),corner.call(rings_[k+1],i+1),corner.call(rings_[k],i+1)]
				for n in [0,1,2,0,2,3]:
					var v: Vector3 = quad[n]
					st.set_color(Color("1c3024").lerp(Color("5c7440"),clampf((v.y-mid.y)/tall*.7+.25,0.,1.)))
					st.add_vertex(v)
	st.generate_normals()
	return st.commit()

func pines():
	var list := sow(5600,6.2,1.,func(p,n):
		var h: float = terra.spot(p).y
		if h<1.1 or p.distance_to(Land.SHELL)<34.:
			return 0.
		var wood := smoothstep(52.,24.,p.distance_to(Vector2(28,16)))
		return clampf(wood*(.7+n)+.12*smoothstep(-.1,.3,n),0.,.8))
	var parts := [[],[]]
	for i in list.size():
		parts[i%2].append(list[i])
	for kind in 2:
		grove(parts[kind],[pine(kind*7+3,7,6),pine(kind*7+3,5,5),pine(kind*7+3,3,3)],needles,.42,Vector2(.8,1.35),230.)

# Stakes that say where the sand is, on every tongue between two islands.
func poles():
	var spots := []
	for path in terra.paths:
		var walked := 0.
		for k in path.size()-1:
			var a: Vector2 = path[k]
			var b: Vector2 = path[k+1]
			var long := a.distance_to(b)
			var d := 0.
			while d<long:
				var p := a.lerp(b,d/long)
				if terra.raw(p.x,p.y)<-.45:
					var side := (b-a).normalized().orthogonal()*(2.9 if int(walked/7.)%2 else -2.9)
					spots.append(p+side)
				d += 7.
				walked += 7.
	var stake := BoxMesh.new()
	stake.size = Vector3(.13,2.6,.13)
	var rag := BoxMesh.new()
	rag.size = Vector3(.05,.3,.6)
	var plots := {}
	for i in spots.size():
		var p: Vector2 = spots[i]
		var slot := Vector2i(floori(p.x/60.),floori(p.y/60.))
		if not plots.has(slot):
			plots[slot] = [[],[]]
		var at := Vector3(C.x+p.x,.85,C.z+p.y)
		plots[slot][0].append(Transform3D(Basis(Vector3(1,0,.3).normalized(),.12*sin(i*2.)),at))
		plots[slot][1].append(Transform3D(Basis(Vector3.UP,.5+.3*sin(i)),at+Vector3(0,1.05,.3)))
	for slot in plots:
		scatter(stake,plots[slot][0],0.,150.).material_override = plain_paint("5a463c")
		scatter(rag,plots[slot][1],0.,110.).material_override = plain_paint("c8553f")

# ------------------------------------------------------------ small things

func errands():
	for i in T.ERRANDS[1].points.size():
		var p: Vector2 = T.ERRANDS[1].points[i]+Vector2(1.7,0)
		var post := root(p)
		put(post,Vector3(0,1.1,0),Vector3(.2,2.4,.2),"6a5446",1)
		put(post,Vector3(0,2.1,0),Vector3(.26,.3,.26),"e8c46a",1)
		wall(p,.25)
		seal(post,120.)
		thing(1,p,"ffd890",func(r):
			put(r,Vector3(.4,2.2,0),Vector3(.75,.45,.05),"d0803f"),.8)
	for p in T.ERRANDS[2].points:
		var post := root(p,.4)
		put(post,Vector3(0,.8,-.12),Vector3(.18,1.9,.18),"5a463c")
		seal(post,70.)
		thing(2,p,"9fe0d0",func(r):
			put(r,Vector3(0,1.3,0),Vector3(1.3,.36,.07),"b98f62","box",Vector3(0,0,.12))
			put(r,Vector3(0,1.3,.045),Vector3(1.05,.09,.02),"2a2026","box",Vector3(0,0,.12)),1.1)
	var q: Vector2 = T.ERRANDS[3].points[0]
	thing(3,q,"fff0c0",func(r):
		light(r,Vector3(0,2.5,0),Color("ffe8b0"),3.,16.)
		put(r,Vector3(0,2.05,0),Vector3(.16,.2,.16),"ffe0a0","sphere"),1.5)
