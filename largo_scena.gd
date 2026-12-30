extends "res://reame_scena.gd"

# What stands in Il Largo: Chiglia, a village of hulls turned upside down, the
# ships that never fell over, the whale one walks through, the wood of dead
# coral, the trench with the last of the water. The common part is
# reame_scena.gd; what its life adds is in largo_vita_scena.gd.
const Land = preload("res://largo_terra.gd")
# Where the houses stand around the mast, in degrees.
const HOUSES := [20.,60.,140.,235.,268.,345.]
var water := ShaderMaterial.new()
var reef := StandardMaterial3D.new()
var dust: CPUParticles3D

func make_ground():
	return Land.new()

func paints():
	soil.shader = preload("res://largo.gdshader")
	water.shader = preload("res://alba_water.gdshader")
	water.set_shader_parameter("grain",grain)
	water.set_shader_parameter("chart",terra.chart)
	water.set_shader_parameter("seat",Vector2(C.x,C.z))
	water.set_shader_parameter("flow",.5)
	water.set_shader_parameter("low",Color("8ba6ac"))
	water.set_shader_parameter("deep",Color("0c2430"))
	water.set_shader_parameter("glow",Vector3(.35,.4,.42))
	reef.vertex_color_use_as_albedo = true
	reef.vertex_color_is_srgb = true
	reef.roughness = .92

func tone() -> Vector3:
	return Vector3(1.5,.95,.72)

func sward_of(x: float,z: float,_h: float,walked: float) -> Vector2:
	var p := Vector2(x,z)
	if p.distance_to(Land.TOWN)<25. or p.distance_to(Land.MARKET)<16. or Land.trench(x,z)>.3:
		return Vector2.ZERO
	var n: float = terra.noise.get_noise_2d(x*1.5+700.,z*1.5)
	return Vector2(clampf(1.7*n-.1,0.,.7)*(1.-smoothstep(.15,.55,walked)),.6)

func pieces() -> Array:
	return [pool,village,houses.bind(0,3),houses.bind(3,6),mooring,ships.bind(0,3),ships.bind(3,6),whale,corals,
		func(): boulders(230,Vector3(.92,.86,.78),.1),shells,errands,grains,
		func(): mist(range(26).map(func(i): return Vector2(-10.+fmod(i*41.,190.),-134.+fmod(i*17.,18.))),Vector2(26,4.))]

# The last of the sea, at the bottom of the trench.
func pool():
	var node := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(230,56)
	node.mesh = plane
	node.material_override = water
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.add_child(node)
	node.position = C+Vector3(90,-12.62,Land.DEEP)
	land.mirror.add(node,water,func(x,z): return terra.at(x,z)<-12.8)

# ------------------------------------------------------------------ hulls

# Half a rib: how high and how wide the side is at "t", from the keel (0) to
# the rail (1), and how the whole narrows toward the ends.
static func side(t: float,k: float,wide: float,tall: float) -> Vector2:
	var slim := pow(sin(clampf(k,.02,.98)*PI),.55)
	return Vector2(sin(t*PI*.5)*wide*slim,(1.-cos(t*PI*.5))*tall*lerpf(.55,1.,slim))

# Ribs and planks of a ship along x. "over" turns it upside down. "holes"
# leaves out one plank in so many, none if 0.
func hull(j,long: float,wide: float,tall: float,over: bool,holes:=0):
	var ribs := maxi(8,int(long/1.1))
	var strips := 6
	var place := func(t: float,k: float,s: int) -> Vector3:
		var p := side(t,k,wide,tall)
		# Turned over, the rail lies in the sand and the keel comes down at the ends.
		return Vector3((k-.5)*long,side(1.,k,wide,tall).y-p.y-.12 if over else p.y,s*p.x)
	for i in ribs+1:
		var k := float(i)/ribs
		for s in [-1,1]:
			if i%2==0 or holes:
				for q in 3:
					j.bar("dark",place.call(q/3.,k,s),place.call((q+1)/3.,k,s),.09)
			if i==ribs:
				continue
			for q in strips:
				if holes and (i*5+q*7+s*3+i/3)%holes==0:
					continue
				var t := (q+.5)/strips
				var a: Vector3 = place.call(t,k,s)
				var b: Vector3 = place.call(t,float(i+1)/ribs,s)
				var up: Vector3 = place.call(minf(1.,t+.5/strips),k,s)-place.call(t-.5/strips,k,s)
				var long_ := (b-a).length()
				var x := (b-a)/long_
				var y := up.normalized()
				var mesh := BoxMesh.new()
				mesh.size = Vector3(long_*1.04,up.length()*1.05,.09)
				j.add("wood" if (i+q*2)%3 else "dark",mesh,Transform3D(Basis(x,y,x.cross(y)).orthonormalized(),(a+b)*.5))
	for i in ribs if over else 0:
		j.bar("dark",place.call(0.,float(i)/ribs,1),place.call(0.,float(i+1)/ribs,1),.16)
	if not over:
		j.bar("dark",Vector3(-long*.52,0,0),Vector3(long*.52,0,0),.16)

func houses(from: int,to: int):
	for i in range(from,to):
		var a: float = HOUSES[i]*PI/180.
		var p := Land.TOWN+Vector2(sin(a),cos(a))*19.
		var r := joined(p,a+PI,func(j):
			hull(j,9.4,2.9,3.7,true)
			# The way in, cut in the side, with the rail as a lintel.
			for s in [-1,1]:
				j.box("dark",Vector3(s*.85,1.1,2.75),Vector3(.2,2.3,.3))
			j.box("dark",Vector3(0,2.3,2.6),Vector3(2.2,.22,.9))
			j.box("wood",Vector3(0,2.5,2.9),Vector3(2.6,.08,1.3),Vector3(.25,0,0))
			for k in 5:
				j.box("straw",Vector3(-3.4+k*.5,.18,3.),Vector3(.34,.3,.3)),190.)
		put(r,Vector3(0,1.05,2.74),Vector3(1.5,2.1,.1),"2a2026")
		put(r,Vector3(0,1.05,2.8),Vector3(1.24,1.9,.06),"6a4638")
		for s in [-1,1]:
			put(r,Vector3(s*2.5,1.35,2.42),Vector3(.5,.5,.24),"ffcf86",1,Vector3(PI*.5-.35,0,0))
			put(r,Vector3(s*2.5,1.35,2.4),Vector3(.7,.2,.7),"8a6a3c",1,Vector3(PI*.5-.35,0,0))
		seal(r,120.)
		light(r,Vector3(0,2.,4.),Color("ffb468"),1.3,6.)
		for x in range(-4,5):
			wall_at(r,Vector3(x,0,0),2.5 if absi(x)<3 else 1.8)

func village():
	var t := Land.TOWN
	# The mainmast of the greatest of them, planted in the middle.
	joined(t,.4,func(j):
		j.bar("dark",Vector3(0,-.5,0),Vector3(0,15.,0),.34,.17,9)
		for spec in [[5.4,3.8],[9.4,2.8],[12.6,1.7]]:
			j.bar("dark",Vector3(-spec[1],spec[0],0),Vector3(spec[1],spec[0],0),.09)
		for i in 8:
			var a := i*TAU/8.
			j.bar("straw",Vector3(sin(a)*3.4,0,cos(a)*3.4),Vector3(0,9.4,0),.025)
		# What is left of a sail makes some shade.
		for i in 7:
			j.box("sack",Vector3(-2.5+i*.84,4.1-.05*(i%2),.16*sin(i*1.3)),Vector3(.8,2.3-.5*absf(sin(i*2.1)),.05),Vector3(.1*sin(i),0,0))
		j.box("dark",Vector3(0,10.6,0),Vector3(1.8,.1,1.8))
		for k in 4:
			j.box("wood",Vector3([-.9,.9,0,0][k],11.,[0,0,-.9,.9][k]),Vector3([.08,.08,1.8,1.8][k],.8,[1.8,1.8,.08,.08][k])),230.)
	wall(t,.6)
	# The helm, on a step of planks: here somebody still gives orders.
	var h := t+Vector2(-1.,-8.6)
	joined(h,.1,func(j):
		for i in 7:
			j.box("wood" if i%2 else "dark",Vector3(-1.8+i*.6,.08,0),Vector3(.56,.12,3.))
		j.box("dark",Vector3(0,.75,-.7),Vector3(.3,1.4,.3))
		for i in 10:
			var a := i*TAU/10.
			var b := (i+1)*TAU/10.
			j.bar("wood",Vector3(sin(a)*.72,1.55+cos(a)*.72,-.5),Vector3(sin(b)*.72,1.55+cos(b)*.72,-.5),.055)
			if i%2:
				j.bar("wood",Vector3(0,1.55,-.5),Vector3(sin(a)*.98,1.55+cos(a)*.98,-.5),.035),90.)
	wall(h+Vector2(0,-.7),.7)
	for spec in [[Vector2(8.6,-6.),"ffb468"],[Vector2(-8.8,5.6),"ffb468"],[Vector2(6.8,8.4),"bfe6ea"],[Vector2(-8.,-7.4),"bfe6ea"]]:
		post_light(t+spec[0],spec[1])

# Where the sail on wheels rests: a buoy as big as a house, that marked the
# deep and now marks the place to get down.
func mooring():
	var p := Land.LANDING+Vector2(-2.6,-8.)
	var r := root(p,.4)
	put(r,Vector3(0,2.2,0),Vector3(4.8,4.4,4.8),"9a3f36","sphere",Vector3(0,0,.34))
	put(r,Vector3(-.7,4.4,0),Vector3(3.2,.3,3.2),"d6cdb8",1,Vector3(0,0,.34))
	put(r,Vector3(-1.4,6.2,0),Vector3(.24,3.6,.24),"4c4a50",1,Vector3(0,0,.34))
	put(r,Vector3(-2.1,8.1,0),Vector3(.8,.9,.8),"ffd890","sphere")
	light(r,Vector3(-2.1,8.1,0),Color("ffd890"),2.2,14.)
	for i in 7:
		put(r,Vector3(2.2+i*.62,.12,.9*sin(i*.8)),Vector3(.7,.2,.34),"4c4a50","box",Vector3(PI*.5*(i%2),.6*cos(i*.8),0))
	wall(p,2.6)
	seal(r,220.)
	post_light(Land.LANDING+Vector2(4.,4.6),"ffb468")

func ships(from: int,to: int):
	for i in range(from,to):
		var p: Vector2 = Land.FLEET[i]
		var long: float = [21.,15.,18.,13.,16.,12.][i]
		var tall: float = long*.23
		var turn: float = [.5,2.4,-.35,1.2,.1,-.9][i]
		var r := joined(p,turn,func(j):
			hull(j,long,long*.17,tall,false,[7,5,9,6,5,8][i])
			for k in 5:
				if (k+i)%4:
					j.box("wood",Vector3((k-2)*long*.15,tall*.78,0),Vector3(long*.13,.1,long*.26))
			for k in 2 if i%3 else 3:
				var x: float = (k-.5 if i%3 else k-1.)*long*.24
				var up := long*(.75 if (k+i)%3 else .38)
				j.bar("dark",Vector3(x,.3,0),Vector3(x+.3*sin(i*2.),up,.2),.19,.1)
				if (k+i)%3:
					for y in [.5,.8]:
						j.bar("dark",Vector3(x,up*y,-long*.16),Vector3(x,up*y+.3*sin(k+i),long*.16),.07)
					for q in 6:
						if (q+i)%5:
							j.box("sack",Vector3(x+.1,up*.8-.8-.35*absf(sin(q*1.7+i)),(q-2.5)*long*.05),Vector3(.05,1.6+.7*absf(sin(q*1.7+i)),long*.048),Vector3(0,0,.05*sin(q)))
			j.bar("dark",Vector3(long*.48,tall*.8,0),Vector3(long*.68,tall*1.25,0),.12,.05),240.)
		r.position.y -= tall*.22
		r.rotation.z = .05*sin(i*2.)
		r.rotation.x = [.1,-.16,.07,.2,-.09,.13][i]
		for k in int(long/1.5)+1:
			var x: float = -long*.5+k*1.5
			wall_at(r,Vector3(x,0,0),maxf(.9,side(1.,clampf(x/long+.5,0.,1.),long*.17,tall).x))

func whale():
	var turn := -.18
	var r := joined(Land.WHALE,turn,func(j):
		for i in 25:
			var x := -17.+i*1.3
			var y := 6.4-.013*(x-3.)*(x-3.)
			j.blob("bone",Vector3(x,y,0),Vector3(1.2,.8,1.))
			j.bar("bone",Vector3(x,y,0),Vector3(x-.4,y+1.1,0),.14,.05)
			if i<4 or i>18:
				continue
			var wide := 5.1*sin((i-1.)*PI/20.)+.5
			for s in [-1,1]:
				if i==9 and s==1:
					continue
				var last := Vector3(x,y,0)
				for q in 6:
					var a := (q+1)/6.*1.9
					var p := Vector3(x-.12*q,y*(1.-pow((q+1)/6.,1.5))-.2,s*wide*sin(a)/sin(1.35))
					if q==5:
						p.z = s*wide*.92
					j.bar("bone",last,p,.23-.02*q,.21-.02*q)
					last = p
		# The skull, half in the sand, and the two arches of the jaw.
		j.blob("bone",Vector3(17.4,3.4,0),Vector3(5.4,3.6,4.4))
		j.blob("bone",Vector3(21.,2.4,0),Vector3(6.4,1.7,2.6))
		for s in [-1,1]:
			var last := Vector3(16.4,2.4,s*2.2)
			for q in 6:
				var p := Vector3(17.6+q*1.5,.9-.12*q,s*(2.9-.075*q*q))
				j.bar("bone",last,p,.4-.03*q,.37-.03*q)
				last = p,240.)
	for i in range(4,19):
		for s in [-1,1]:
			if i!=9 or s!=1:
				wall_at(r,Vector3(-17.+i*1.3-.6,0,s*(5.1*sin((i-1.)*PI/20.)+.5)*.92),.5)
	for x in [16.5,18.5,20.5,22.5,24.5]:
		wall_at(r,Vector3(x,0,0),2.4)
	var glow := root(Land.WHALE)
	light(glow,Vector3(0,3.4,0),Color("bfe6ea"),1.6,12.)

# -------------------------------------------------------- what grew here

# A coral: branches that part and part again. The corners carry the colour.
static func coral(seed_value: int,sides: int,deep: int) -> ArrayMesh:
	var chance := RandomNumberGenerator.new()
	chance.seed = seed_value
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var low := Color(["7c4a46","8a7a6a","5c5a70"][seed_value%3])
	var high := Color(["d58d78","dccfb4","a8a0c0"][seed_value%3])
	var grow := func(own: Callable,a: Vector3,way: Vector3,long: float,thick: float,n: int):
		var b := a+way*long
		var x := way.cross(Vector3(.31,.2,.93)).normalized()
		var z := way.cross(x)
		var ca := low.lerp(high,clampf(a.y/5.,0.,1.))
		var cb := low.lerp(high,clampf(b.y/5.,0.,1.))
		for k in sides:
			var u: Vector3 = x*cos(k*TAU/sides)+z*sin(k*TAU/sides)
			var v: Vector3 = x*cos((k+1)*TAU/sides)+z*sin((k+1)*TAU/sides)
			var tip := .72 if n else .25
			for c in [[a+u*thick,ca],[b+u*thick*tip,cb],[b+v*thick*tip,cb],[a+u*thick,ca],[b+v*thick*tip,cb],[a+v*thick,ca]]:
				st.set_color(c[1])
				st.add_vertex(c[0])
		if n==0:
			return
		for k in 2+int(chance.randf()<.55):
			var next: Vector3 = (way+Vector3(chance.randf_range(-.9,.9),chance.randf_range(.05,.55),chance.randf_range(-.9,.9))).normalized()
			own.call(own,b,next,long*chance.randf_range(.62,.86),thick*.68,n-1)
	for k in 3:
		var a := k*TAU/3.+chance.randf()
		grow.call(grow,Vector3(sin(a)*.12,-.3,cos(a)*.12),Vector3(sin(a)*.42,1.,cos(a)*.42).normalized(),chance.randf_range(1.2,1.7),.24,deep)
	st.generate_normals()
	return st.commit()

func corals():
	var list := sow(3000,5.2,1.,func(p,n):
		if Land.trench(p.x,p.y)>.15:
			return 0.
		# A wood to the north west, single ones elsewhere.
		var wood := smoothstep(100.,55.,p.distance_to(Vector2(-116,-56)))
		return clampf(wood*(.55+1.3*n),0.,.8)+(.03 if n>.05 else .006))
	var parts := [[],[],[]]
	for i in list.size():
		parts[i%3].append(list[i])
	for kind in 3:
		grove(parts[kind],[coral(kind,6,4),coral(kind,4,3),coral(kind,3,2)],reef,.4,Vector2(.7,1.45),210.)

func shells():
	var little := SphereMesh.new()
	little.radius = .5
	little.height = .5
	little.radial_segments = 6
	little.rings = 3
	var paints_ := [plain_paint("d9cdb6"),plain_paint("b9847a")]
	var plots := {}
	for i in 1100:
		var p := Vector2(rng.randf_range(-200.,200.),rng.randf_range(-160.,160.))
		if p.distance_to(Land.TOWN)<24. or terra.track(C.x+p.x,C.z+p.y)>.7:
			continue
		var slot := Vector3i(floori(p.x/40.),floori(p.y/40.),i%2)
		if not plots.has(slot):
			plots[slot] = []
		plots[slot].append(Transform3D(Basis(Vector3.UP,i).scaled(Vector3(.3,.16,.22)*rng.randf_range(.6,1.5)),spot(p)+Vector3.UP*.02))
	for slot in plots:
		scatter(little,plots[slot],0.,42.).material_override = paints_[slot.z]

# ------------------------------------------------------------ small things

func errands():
	for i in T.ERRANDS[1].points.size():
		var p: Vector2 = T.ERRANDS[1].points[i]
		var post := root(p+Vector2(0,1.8))
		put(post,Vector3(0,.5,0),Vector3(1.1,1.,1.1),"b5803f","sphere",Vector3(.2,0,.1*sin(i*2.)))
		put(post,Vector3(0,1.7,0),Vector3(.09,2.2,.09),"64504a",1)
		wall(p+Vector2(0,1.8),.6)
		seal(post,150.)
		thing(1,p+Vector2(0,1.8),"ffd890",func(r):
			put(r,Vector3(.42,2.55,0),Vector3(.8,.5,.05),"d8583e"),.8)
	for p in T.ERRANDS[2].points:
		thing(2,p,"9fe0d0",func(r):
			var glass := plain_paint("5f9f8c","2f7f6a",.5,.75)
			solid(r,cone(.12,.14,.42,9),Vector3(0,.16,0),glass,70.).rotation = Vector3(1.2,.4,0)
			solid(r,cone(.045,.07,.2,7),Vector3(.1,.27,.28),glass,70.).rotation = Vector3(1.2,.4,0)
			put(r,Vector3(.13,.31,.38),Vector3(.09,.09,.09),"9e8170","sphere"),1.3)
	# The last lighthouse: a lens on a trestle.
	var q: Vector2 = T.ERRANDS[3].points[0]
	joined(q,.3,func(j):
		for i in 4:
			var a := i*TAU/4.+.4
			j.bar("dark",Vector3(sin(a)*1.2,0,cos(a)*1.2),Vector3(sin(a)*.5,3.1,cos(a)*.5),.1)
		j.box("wood",Vector3(0,3.15,0),Vector3(1.6,.14,1.6))
		j.box("dark",Vector3(0,4.75,0),Vector3(1.5,.12,1.5))
		for i in 4:
			var a := i*TAU/4.+.8
			j.bar("iron",Vector3(sin(a)*.8,3.2,cos(a)*.8),Vector3(sin(a)*.8,4.7,cos(a)*.8),.05),200.)
	wall(q,1.2)
	thing(3,q,"fff0c0",func(r):
		put(r,Vector3(0,3.95,0),Vector3(1.,1.3,1.),"fff0c0","sphere")
		light(r,Vector3(0,4.,0),Color("ffe8b0"),4.,26.),2.)

# Sand that travels low, always the same way.
func grains():
	dust = CPUParticles3D.new()
	dust.amount = 70
	dust.lifetime = 3.2
	dust.preprocess = 3.
	dust.local_coords = false
	dust.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	dust.emission_box_extents = Vector3(17,1.4,17)
	dust.direction = Vector3(-1,.06,.45)
	dust.spread = 9.
	dust.gravity = Vector3.ZERO
	dust.initial_velocity_min = 2.4
	dust.initial_velocity_max = 5.
	var fade := Curve.new()
	for p in [Vector2(0,0),Vector2(.25,1),Vector2(.7,.8),Vector2(1,0)]:
		fade.add_point(p)
	dust.scale_amount_curve = fade
	var quad := QuadMesh.new()
	quad.size = Vector2(.09,.045)
	var paint := StandardMaterial3D.new()
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	paint.albedo_color = Color(.92,.86,.74,.55)
	paint.albedo_texture = dot()
	quad.material = paint
	dust.mesh = quad
	dust.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.add_child(dust)

# The boat that sails on wheels. The origin is on the ground, the bow to -z.
static func sailcart() -> Node3D:
	var node := Node3D.new()
	var j := Joiner.new()
	j.soft = true
	for i in 9:
		j.box("wood" if i%3 else "dark",Vector3(-.72+i*.18,.46,.1),Vector3(.17,.07,3.4))
	for s in [-1,1]:
		j.box("wood",Vector3(s*.84,.66,.1),Vector3(.07,.42,3.5),Vector3(0,0,-s*.16))
		j.bar("wood",Vector3(s*.84,.66,-1.6),Vector3(0,.8,-2.7),.06)
		for z in [-1.,1.3]:
			for k in 10:
				var a := k*TAU/10.
				var b := (k+1)*TAU/10.
				j.bar("dark",Vector3(s*1.12,.5+sin(a)*.5,z+cos(a)*.5),Vector3(s*1.12,.5+sin(b)*.5,z+cos(b)*.5),.045)
				if k%2:
					j.bar("wood",Vector3(s*1.12,.5,z),Vector3(s*1.12,.5+sin(a)*.5,z+cos(a)*.5),.03)
	for z in [-1.,1.3]:
		j.bar("dark",Vector3(-1.2,.5,z),Vector3(1.2,.5,z),.05)
	j.bar("dark",Vector3(0,.4,-1.1),Vector3(0,5.2,-1.),.09,.05)
	j.bar("dark",Vector3(0,1.7,-1.),Vector3(.5,1.8,1.7),.05)
	# The sail, full of a wind from behind and to one side.
	for i in 9:
		var t := i/9.
		var long := 2.7*(1.-t)
		j.box("sack",Vector3(.22*(1.-t)+.18*sin(t*PI),1.95+t*3.1,-1.+long*.5),Vector3(.045,.37,long),Vector3(0,.17,0))
	j.box("wood",Vector3(0,.7,1.6),Vector3(1.4,.3,.1))
	j.finish(node)
	for part in node.get_children():
		part.visibility_range_end = 160.
	return node
