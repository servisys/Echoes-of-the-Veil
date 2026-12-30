extends RefCounted

# What stands on Monte Corvo: the refuge, the mine, the shrine in the rock, the
# fall, the frozen camp and the top. Built with the tools of lande_scena.gd.
const Terra = preload("res://lande_terra.gd")
const Monte = preload("res://monte_terra.gd")
const Hearth = preload("res://hearth.gd")
const Life = preload("res://monte_vita_scena.gd")
const REFUGE := Vector2(-350,-17)
const LEDGE := Vector2(-512,-32)
const MINE := Vector2(-575,28)
const SHRINE := Vector2(-519,91)
const VIEWPOINT := Vector2(-384,42)
const FROZEN := Vector2(-452,-8)
const NEST := Vector2(-527,42)
const TOP := Vector2(-469,33)
# Heaps of stones that show the way.
const CAIRNS := [Vector2(-488,-32),Vector2(-405,69),Vector2(-516,24)]
var s
var land
var terra
var cairns := []
var clouds: MeshInstance3D
var ranges: MeshInstance3D
var flakes: CPUParticles3D
var boulders := []

func build(scene,grain: Texture2D,wilds):
	s = scene
	land = s.land
	terra = s.terra
	refuge()
	mine()
	shrine()
	water(grain)
	frozen()
	nest()
	top()
	for i in CAIRNS.size():
		cairn(CAIRNS[i],i)
	woods(wilds)
	rocks(grain)
	weather(grain)
	s = null
	land = null

# Where somebody lives nothing grows.
func lived(p: Vector2) -> bool:
	return Life.CLEARED.any(func(q): return p.distance_to(Vector2(q.x,q.y))<q.z)

func out(p: Vector2) -> float:
	# The turn that looks away from the middle of the mountain.
	var way := p-Monte.MIDDLE
	return atan2(way.x,way.y)

func refuge():
	s.cottage(REFUGE+Vector2(-1.4,-2.6),.35)
	s.campfire(REFUGE+Vector2(4.6,2.6),.45)
	s.barrel_stack(REFUGE+Vector2(-6.2,1.),.2)
	s.joined(REFUGE+Vector2(4.8,-4.2),-.3,func(j):
		# Ropes, poles and a sledge against the wall.
		for i in 4:
			j.bar("wood",Vector3(-.8+i*.4,0,0),Vector3(-.6+i*.4,2.3,-.5),.045)
		for k in [-.42,.42]:
			j.bar("dark",Vector3(k,.12,.7),Vector3(k,.12,2.4),.06)
		for i in 5:
			j.box("wood",Vector3(0,.26,.8+i*.36),Vector3(1.,.05,.24)))

func mine():
	var r: Node3D = s.root(MINE,out(MINE))
	# The mouth of the gallery, inward, under a frame of beams.
	for q in [-1,1]:
		s.put(r,Vector3(q*1.5,1.5,-8.6),Vector3(.45,3.2,.45),"493137")
		s.put(r,Vector3(q*2.7,1.6,-9.4),Vector3(2.6,4.4,2.6),"464652","stone",Vector3(0,q*.6,0))
		for i in 9:
			s.put(r,Vector3(q*.55,.08,-8.+i*1.05),Vector3(.09,.1,1.1),"4c4a50")
	s.put(r,Vector3(0,3.2,-8.6),Vector3(4.,.45,.55),"392b30")
	s.put(r,Vector3(0,4.4,-9.6),Vector3(6.4,2.6,3.),"464652","stone")
	s.put(r,Vector3(0,1.5,-8.95),Vector3(2.8,3.1,.3),"0b0908")
	for i in 9:
		s.put(r,Vector3(0,.04,-8.+i*1.05),Vector3(1.7,.08,.2),"493137")
	# A cart that never left.
	s.put(r,Vector3(0,.75,-2.6),Vector3(1.25,.8,1.7),"4c4a50")
	s.put(r,Vector3(0,1.12,-2.6),Vector3(1.05,.5,1.5),"5a5868","stone")
	for i in 5:
		s.put(r,Vector3(-3.6+.5*(i%3),.3,-4.+i*.6),Vector3(1.,.7,.9),"5a5868","stone",Vector3(0,i,0))
	s.light(r,Vector3(0,2.6,-7.6),Color("ffa050"),1.8,8.)
	s.seal(r,130.)
	for i in 3:
		s.wall_at(r,Vector3(-1.4+i*1.4,0,-9.),1.2)
	s.wall_at(r,Vector3(0,0,-2.6),1.1)
	var side := Vector2(cos(out(MINE)),-sin(out(MINE)))
	s.tent(MINE+side*5.2,1.1)
	s.campfire(MINE+side*1.2+(MINE-Monte.MIDDLE).normalized()*3.,.45)
	s.chest(MINE-side*3.8-(MINE-Monte.MIDDLE).normalized()*4.,16)

func shrine():
	var r: Node3D = s.root(SHRINE,PI)
	# Figures of saints cut in the living rock, in three arches.
	for i in 3:
		var x := -3.6+i*3.6
		s.put(r,Vector3(x,2.2,-7.2),Vector3(2.7,4.4,1.2),"515164")
		s.put(r,Vector3(x,2.,-6.55),Vector3(1.7,3.4,.12),"1c181f")
		s.put(r,Vector3(x,4.1,-6.62),Vector3(1.7,1.,.3),"515164",1,Vector3(PI*.5,0,0))
		s.put(r,Vector3(x,1.5,-6.3),Vector3(.75,2.3,.5),"8d8279",.7)
		s.put(r,Vector3(x,2.95,-6.3),Vector3(.44,.5,.44),"8d8279","sphere")
		for k in 3:
			s.put(r,Vector3(x-.5+k*.5,.5,-5.75),Vector3(.12,.22+.1*(k%2),.12),"d8ccb0",1)
			s.put(r,Vector3(x-.5+k*.5,.72,-5.75),Vector3(.06,.12,.06),"ffcb78",1)
		s.put(r,Vector3(x,.22,-5.8),Vector3(2.,.4,.8),"676379")
	s.put(r,Vector3(0,4.8,-7.),Vector3(11.4,.5,1.8),"646072")
	s.light(r,Vector3(0,1.6,-4.9),Color("ffb060"),2.,9.)
	s.seal(r,150.)
	for i in 6:
		s.wall_at(r,Vector3(-5.+i*2.,0,-6.6),1.1)
	s.chest(SHRINE+Vector2(-7.4,1.6),17)

func cairn(p: Vector2,i: int):
	# Fallen, and as it should be.
	var both := []
	for whole in 2:
		var r: Node3D = s.root(p,i*1.3)
		for k in 7:
			var at := Vector3(.08*sin(k*2.),.16+k*.27,.08*cos(k*3.)) if whole else Vector3(sin(k*2.3)*(.5+.16*k),.12,cos(k*2.3)*(.5+.14*k))
			s.put(r,at,Vector3(1.15-k*.12,.34,1.-k*.1),["6b6878","74707e","5a5868"][k%3],"stone",Vector3(0,k*1.7,0))
		s.seal(r,110.)
		both.append(r)
	s.wall(p,.7)
	cairns.append(both)

func water(grain: Texture2D):
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# From a crack in the wall across the ledge, over the lip, into the pool.
	var line := [Vector4(-413,0,1.6,0.),Vector4(-407,0,1.9,0.),Vector4(-400,0,2.2,0.),Vector4(-392,0,2.4,0.),Vector4(-384,0,3.4,0.),Vector4(-377,0,5.4,.2)]
	var points := []
	for q in line:
		points.append([Vector3(q.x,terra.at(q.x,Monte.FALL)+.16,Monte.FALL),q.z,q.w])
	var lip: float = points[-1][0].y
	points.append([Vector3(-374.2,lip-1.2,Monte.FALL),5.8,.8])
	for i in 8:
		var f := (i+1)/8.
		points.append([Vector3(-373.2+2.2*sqrt(f),lerpf(lip-1.2,-.7,f*f*.45+f*.55),Monte.FALL),6.+1.8*f,1.])
	var far := 0.
	for i in points.size():
		if i:
			far += points[i][0].distance_to(points[i-1][0])
		for q in [-1,1]:
			st.set_color(Color(points[i][2],0,0))
			st.set_uv(Vector2(.5+.5*q,far))
			st.set_normal(Vector3(.5,.8,0).normalized())
			st.add_vertex(points[i][0]+Vector3(0,0,q*points[i][1]*.62))
	for i in points.size()-1:
		for k in [0,1,2,1,3,2]:
			st.add_index(i*2+k)
	var node := MeshInstance3D.new()
	node.mesh = st.commit()
	var m := ShaderMaterial.new()
	m.shader = preload("res://fall.gdshader")
	m.set_shader_parameter("grain",grain)
	node.material_override = m
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.visibility_range_end = 260.
	s.stage.add_child(node)
	var cards := MultiMesh.new()
	cards.transform_format = MultiMesh.TRANSFORM_3D
	cards.mesh = QuadMesh.new()
	cards.instance_count = 44
	for i in 44:
		cards.set_instance_transform(i,Transform3D(Basis(),Vector3(-370.5,-.35,Monte.FALL+lerpf(-4.4,4.4,fmod(i*.618,1.)))))
	var spray := MultiMeshInstance3D.new()
	spray.multimesh = cards
	var drops := ShaderMaterial.new()
	drops.shader = preload("res://spray.gdshader")
	drops.set_shader_parameter("grain",grain)
	spray.material_override = drops
	spray.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	spray.custom_aabb = AABB(Vector3(-376,-2,Monte.FALL-9.),Vector3(16,9,18))
	spray.visibility_range_end = 90.
	# Over the pool, which is glass too.
	spray.sorting_offset = 12.
	s.stage.add_child(spray)
	s.fume(Vector2(-369.5,Monte.FALL),.6)
	s.fume(Vector2(-367.,Monte.FALL+3.4),.2)
	# Stones to step on, and a parapet where one stops to look.
	var r: Node3D = s.root(Vector2(-397,Monte.FALL))
	for i in 6:
		s.put(r,Vector3(.5*sin(i*2.),.12,-2.6+i*1.05),Vector3(1.05,.5,.86),"646072","stone",Vector3(0,i,0))
	s.seal(r,70.)
	var v: Node3D = s.root(VIEWPOINT,out(VIEWPOINT))
	for i in 7:
		s.put(v,Vector3(-3.6+i*1.2,.45,3.4-.12*absf(i-3)),Vector3(1.24,1.,.55),"5a5868" if i%2 else "646072","box",Vector3(0,.05*(i-3),0))
		s.wall_at(v,Vector3(-3.6+i*1.2,0,3.4),.7)
	s.put(v,Vector3(0,.48,1.),Vector3(2.4,.14,.6),"64504a")
	for q in [-1,1]:
		s.put(v,Vector3(q*.9,.22,1.),Vector3(.3,.44,.5),"5a5868")
	s.seal(v,110.)

func frozen():
	# Whoever stopped here for the night is still here.
	s.tent(FROZEN+Vector2(-5.,-1.4),.6)
	s.tent(FROZEN+Vector2(4.6,-2.),-.7)
	var r: Node3D = s.root(FROZEN)
	for spec in [Vector3(-5.,0,-1.4),Vector3(4.6,0,-2.),Vector3(1.,0,3.)]:
		s.put(r,spec+Vector3(1.1,.15,.6),Vector3(3.4,1.,2.6),"c4ccdc","stone")
	for i in 5:
		s.put(r,Vector3(sin(i*1.3)*.6,.16,cos(i*1.3)*.6),Vector3(.16,.16,1.2),"27232b",1,Vector3(PI*.5-.2,i*1.3,0))
	for i in 3:
		s.put(r,Vector3(-2.+i*2.,1.,-3.8),Vector3(.09,2.2,.09),"493137")
		s.put(r,Vector3(-2.+i*2.+.3,1.75,-3.8),Vector3(.7,.5,.04),"4a5a78")
	s.seal(r,110.)
	s.chest(FROZEN+Vector2(1.6,-4.),18)

func nest():
	var r: Node3D = s.root(NEST,out(NEST))
	for i in 22:
		var a := i*2.4
		s.put(r,Vector3(sin(a)*1.6,.2+.02*i,cos(a)*1.6),Vector3(.09,.09,1.8),"3b302c",1,Vector3(PI*.5-.1,a+1.3,0))
	for i in 12:
		s.put(r,Vector3(sin(i*2.1)*(2.2+.2*i),.06,cos(i*2.1)*(2.+.2*i)),Vector3(.08,.08,.6),"b0a48e",1,Vector3(PI*.5,i,0))
	s.seal(r,80.)

func top():
	var r: Node3D = s.root(TOP)
	# Teeth of rock around the last ledge.
	for i in 9:
		var a := i*TAU/9.+.4
		if i in [2,3,6]:
			continue
		s.put(r,Vector3(sin(a)*8.4,.6+.5*sin(i*3.),cos(a)*7.),Vector3(2.4,3.6+1.4*sin(i*5.),2.),"5a5c6c","stone",Vector3(.2*sin(i),a,.15))
		s.wall_at(r,Vector3(sin(a)*8.4,0,cos(a)*7.),1.2)
	s.seal(r,260.)


# Pines as far as the snow, fewer the higher one goes.
func woods(wilds):
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var plots := {}
	var taken := {}
	for i in 2600:
		var p := Vector2(rng.randf_range(-604,-336),rng.randf_range(-36,112))
		var h: float = terra.at(p.x,p.y)
		if h>66. or rng.randf()<h/70. or h<-.2 or terra.track(p.x,p.y)>.01 or terra.sheer(p.x,p.y):
			continue
		if terra.sheer(p.x+3.,p.y) and terra.sheer(p.x-3.,p.y) or absf(p.y-Monte.FALL)<9. and p.x> -418.:
			continue
		if Terra.PADS.any(func(q): return p.distance_to(Vector2(q.x,q.y))<q.z+2.):
			continue
		var cell := Vector2i(floori(p.x/4.),floori(p.y/4.))
		if taken.has(cell):
			continue
		taken[cell] = true
		var size := rng.randf_range(.7,1.25)*lerpf(1.,.6,clampf(h/66.,0.,1.))
		if lived(p):
			continue
		s.wall(p,.6*size)
		var slot := Vector2i(floori(p.x/24.),floori(p.y/24.))
		if not plots.has(slot):
			plots[slot] = []
		plots[slot].append(Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3.ONE*size),Vector3(p.x,h-.2,p.y)))
	var near_: ArrayMesh = wilds.pine()
	var mid: ArrayMesh = wilds.pine(true)
	var far: ArrayMesh = s.sketch(wilds,"pine")
	for slot in plots:
		for spec in [[near_,0.,25.],[mid,25.,60.],[far,60.,230.]]:
			s.scatter(spec[0],plots[slot],spec[1],spec[2]).material_override = land.canopy
		var shade: MultiMeshInstance3D = s.scatter(mid,plots[slot],0.,34.)
		shade.material_override = land.canopy
		shade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY

func rocks(grain: Texture2D):
	var crag := ShaderMaterial.new()
	crag.shader = preload("res://boulder.gdshader")
	crag.set_shader_parameter("grain",grain)
	var rng := RandomNumberGenerator.new()
	rng.seed = 78
	var shapes := [s.rock(71),s.rock(72)]
	var plots := {}
	for i in 900:
		var p := Vector2(rng.randf_range(-604,-336),rng.randf_range(-36,112))
		if terra.track(p.x,p.y)>0. or terra.at(p.x,p.y)<.2 or absf(p.y-Monte.FALL)<8. and p.x> -418. or Terra.PADS.any(func(q): return p.distance_to(Vector2(q.x,q.y))<q.z+1.):
			continue
		var size := rng.randf_range(.7,2.)*(2.1 if terra.sheer(p.x,p.y) else 1.)
		if lived(p):
			continue
		if not terra.sheer(p.x,p.y):
			s.wall(p,.46*size)
		var slot := Vector3i(floori(p.x/40.),floori(p.y/40.),i%2)
		if not plots.has(slot):
			plots[slot] = []
		plots[slot].append(Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3(size,size*rng.randf_range(.8,1.5),size)),s.spot(p)+Vector3.UP*.15*size))
	for slot in plots:
		s.scatter(shapes[slot.z],plots[slot],0.,150.).material_override = crag
	# Two that wait to roll.
	for i in 2:
		var node := MeshInstance3D.new()
		node.mesh = s.rock(73+i)
		node.material_override = crag
		node.scale = Vector3.ONE*2.3
		s.stage.add_child(node)
		node.hide()
		boulders.append(node)

func weather(grain: Texture2D):
	# Seen from above, the world beyond the lands is a sea of mist.
	clouds = MeshInstance3D.new()
	var sheet := PlaneMesh.new()
	sheet.size = Vector2(1500,1100)
	sheet.subdivide_width = 24
	sheet.subdivide_depth = 20
	clouds.mesh = sheet
	var m := ShaderMaterial.new()
	m.shader = preload("res://cloudsea.gdshader")
	# The whole valley stays in sight.
	m.set_shader_parameter("rim",430.)
	m.set_shader_parameter("grain",grain)
	clouds.material_override = m
	clouds.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	s.stage.add_child(clouds)
	clouds.position = Vector3(Monte.MIDDLE.x,-6,Monte.MIDDLE.y)
	clouds.hide()
	# Other mountains, too far for anybody, stand out of the mist.
	var st := SurfaceTool.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 31
	var crag := SurfaceTool.new()
	crag.create_from(preload("res://wilds.gd").new().peak_mesh(44),0)
	crag.index()
	var stone := crag.commit()
	for i in 22:
		var a := TAU*i/22.+rng.randf_range(-.12,.12)
		var far := rng.randf_range(255.,340.)
		if sin(a)>.2 and absf(cos(a)*far)<235.:
			# That way lies the valley, with peaks of its own.
			continue
		var high := rng.randf_range(38.,96.)
		st.append_from(stone,0,Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled_local(Vector3(rng.randf_range(80,150),high,90)),Vector3(sin(a)*far,-6.+high*.2,cos(a)*far)))
	ranges = MeshInstance3D.new()
	ranges.mesh = st.commit()
	var haze := ShaderMaterial.new()
	haze.shader = preload("res://ranges.gdshader")
	ranges.material_override = haze
	ranges.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	s.stage.add_child(ranges)
	ranges.position = Vector3(Monte.MIDDLE.x,0,Monte.MIDDLE.y)
	ranges.hide()
	flakes = CPUParticles3D.new()
	flakes.amount = 90
	flakes.lifetime = 5.
	flakes.preprocess = 5.
	flakes.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	flakes.emission_box_extents = Vector3(9,1,9)
	flakes.direction = Vector3(.6,-1,.2)
	flakes.spread = 20.
	flakes.gravity = Vector3(.3,-.25,.1)
	flakes.initial_velocity_min = .9
	flakes.initial_velocity_max = 1.8
	var quad := QuadMesh.new()
	quad.size = Vector2(.05,.05)
	var white := StandardMaterial3D.new()
	white.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	white.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	white.albedo_color = Color(.8,.84,.92)
	quad.material = white
	flakes.mesh = quad
	flakes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	s.stage.add_child(flakes)
	flakes.emitting = false
	flakes.hide()

# Every moment: the sky seen from the hero's height, the snow around them.
func breathe(g):
	var at: Vector3 = g.hero.position
	var here: bool = Monte.within(at) and not g.spirit
	clouds.visible = here and at.y>14.
	ranges.visible = clouds.visible
	# The citadel stands six hundred metres away: seen whole or not at all.
	g.camera.far = 700. if clouds.visible else 420.
	if clouds.visible:
		clouds.position.y = lerpf(-30.,-6.,smoothstep(14.,34.,at.y))
	# In a blizzard it snows on the whole mountain, and sideways.
	var storm: bool = here and not g.party and g.vite.called("monte").event=="bufera"
	var snow: bool = here and (at.y>Monte.SNOW-8. or storm)
	flakes.speed_scale = 2.6 if storm else 1.
	flakes.gravity.x = 5. if storm else .3
	if snow!=flakes.visible:
		flakes.visible = snow
		flakes.emitting = snow
	if snow:
		flakes.position = at+Vector3.UP*6.
