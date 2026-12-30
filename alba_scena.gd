extends "res://lande_scena.gd"

# What stands on the eastern shore: the town of Quasigiorno, the three places
# that hold the hour still, the great dial, birches and beehives. It borrows
# the houses, fires, chests and towers of the open lands. Points are given
# from the middle of the land; "steps" builds it a little at a time.
const Ground = preload("res://alba_terra.gd")
const C := Ground.C
const TITLE = preload("res://assets/fonts/cinzel-latin-700-normal.woff2")
const LETTERS = preload("res://assets/fonts/alegreya-latin-700-normal.woff2")
const TOWERS := [Vector2(-60,-144),Vector2(184,-136),Vector2(102,144),Vector2(-176,-104)]
const HOARDS := [Vector2(-104,-101),Vector2(20,-125),Vector2(146,-99),Vector2(41,109),Vector2(66,-142),Vector2(-158,-52),Vector2(185,-50),Vector2(-155,136),Vector2(24,-14),Vector2(155,140)]
const PROOFS := [Vector2(-152,-58),Vector2(62,-32),Vector2(-4,80)]
# Mirrors of the sundial, and the stone with a slit where the light comes in.
const MIRRORS := [Vector2(17,-103),Vector2(3,-101),Vector2(1,-119)]
const SLIT := Vector2(26,-106)
const GATES := [-9.,0.,9.]
const HANGING := 7.6
# Hives with honey, and where the child hides.
const COMBS := [Vector2(-117,-95),Vector2(-108,-97),Vector2(-114,-86)]
const NOOKS := [Vector2(-99.5,24.5),Vector2(-52,-14),Vector2(-122,-2),Vector2(-82,1.2)]
const RACE := [Vector2(-96,88),Vector2(-62,86),Vector2(-28,104),Vector2(-4,86),Vector2(-34,66),Vector2(-70,54),Vector2(-104,44),Vector2(-138,62)]
var soil := ShaderMaterial.new()
var water := ShaderMaterial.new()
var birch := ShaderMaterial.new()
var hands := []
var mirrors := []
var beams := []
var sand := []
var blades := []
var lever: Node3D
var arrows := []
var combs := []
var proofs := []
var lanterns := []
var drops: MultiMeshInstance3D
var cradle: Node3D
var grown := []

func spot(p: Vector2) -> Vector3:
	return terra.spot(p)

func wall(p: Vector2,radius: float):
	terra.block(Vector3(C.x+p.x,0,C.z+p.y),radius)

func fence(node: Node3D,a: Vector3,b: Vector3,radius: float):
	var n := maxi(1,ceili(a.distance_to(b)/(radius*1.2)))
	for i in n+1:
		wall_at(node,a.lerp(b,float(i)/n),radius)

func wall_at(node: Node3D,at: Vector3,radius: float):
	var p: Vector3 = node.transform*at
	wall(Vector2(p.x-C.x,p.z-C.z),radius)

# The work in small pieces, one for each frame of the crossing.
func steps(where,wilds,grain: Texture2D) -> Array:
	land = where
	terra = Ground.new()
	rng.seed = 559
	stage.name = "EasternShore"
	var list := [func(): terra.trace()]
	for j in range(0,Ground.ROWS,16):
		list.append(terra.rise.bind(j,j+16))
	list.append(func():
		land.add_child(stage)
		terra.survey(sward_of)
		paints(grain))
	for cz in range(0,Ground.ROWS-1,Ground.CHUNK):
		list.append(floor_of.bind(cz))
	list += [lake,func(): carpet(terra.chart),town_houses.bind(0,4),town_houses.bind(4,8),square,dial,hourglass,nave,face,hives,scaffold,midwife,stable,lost_places,signs,
		func():
			for i in TOWERS.size():
				beacon(TOWERS[i],i)
			for i in HOARDS.size():
				chest(HOARDS[i],i),
		birches.bind(wilds),stones.bind(grain),far_hills.bind(grain),mist.bind(wilds,grain)]
	return list

func paints(grain: Texture2D):
	soil.shader = preload("res://alba.gdshader")
	soil.set_shader_parameter("grain",grain)
	land.scenery.dress(soil)
	water.shader = preload("res://alba_water.gdshader")
	water.set_shader_parameter("grain",grain)
	water.set_shader_parameter("chart",terra.chart)
	birch = land.canopy.duplicate()
	birch.set_shader_parameter("pale",1.)

# ---------------------------------------------------------------- ground

func sward_of(x: float,z: float,h: float,walked: float) -> Vector2:
	if h<-.2:
		return Vector2.ZERO
	var clear := 1.-smoothstep(.2,.7,walked)
	clear *= 1.-smoothstep(.3,.6,Ground.dune(x,z))
	clear *= smoothstep(23.,33.,Vector2(x,z).distance_to(Ground.TOWN))*smoothstep(16.5,21.,Vector2(x,z).distance_to(Ground.FACE))*smoothstep(8.5,13.,Vector2(x,z).distance_to(Ground.DIAL))
	if absf(z-Ground.NAVE.y)<6. and absf(x-Ground.NAVE.x)<22.:
		clear = 0.
	var n: float = terra.detail.get_noise_2d(x*1.4+300.,z*1.4)
	var broad: float = terra.noise.get_noise_2d(x*1.6+500.,z*1.6)
	return Vector2(clampf(.72+.7*n,.2,1.)*clear,smoothstep(.05,.3,broad)*.8)

func floor_of(cz: int):
	for cx in range(0,Ground.COLUMNS-1,Ground.CHUNK):
		var node := MeshInstance3D.new()
		node.mesh = terra.patch(cx,cz)
		node.material_override = soil
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		stage.add_child(node)

func lake():
	var sheet := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(1000,900)
	sheet.mesh = plane
	sheet.material_override = water
	sheet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.add_child(sheet)
	sheet.position = C+Vector3(-60,-.36,0)
	land.mirror.add(sheet,water,func(x,z): return terra.at(x,z)<-.5)
	# The landing: planks on poles, and a lamp for whoever arrives.
	joined(Ground.PIER,0.,func(j):
		for i in 38:
			j.box("wood" if i%3 else "dark",Vector3(8.4-i*.66,.28-terra.at(C.x+Ground.PIER.x,C.z+Ground.PIER.y),0),Vector3(.6,.08,2.7+.12*sin(i*5.)),Vector3(0,.03*sin(i*4.),0))
		for i in 7:
			for s in [-1,1]:
				j.bar("dark",Vector3(6.-i*3.6,-3.,s*1.42),Vector3(6.-i*3.6,1.+.12*sin(i*3.),s*1.42),.1),150.)
	post_light(Vector2(-179,16.6))
	post_light(Vector2(-179,11.4))

# The carpets of grass know another chart and another colour here.
func carpet(chart: ImageTexture):
	super.carpet(chart)
	for node in grass:
		var m: ShaderMaterial = node.material_override
		m.set_shader_parameter("dawn",1.)
		m.set_shader_parameter("origin",Vector2(Ground.WIDE-C.x,Ground.LONG-C.z))
		m.set_shader_parameter("cells",Vector2(Ground.COLUMNS,Ground.ROWS))
		node.position = C

func post_light(p: Vector2):
	var r := root(p)
	put(r,Vector3(0,1.5,0),Vector3(.13,3.,.13),"392b30",1)
	put(r,Vector3(0,3.02,0),Vector3(.5,.08,.5),"392b30")
	put(r,Vector3(0,3.3,0),Vector3(.26,.42,.26),"ffcb78")
	put(r,Vector3(0,3.62,0),Vector3(.56,.26,.56),"393748",0)
	light(r,Vector3(0,3.2,0),Color("ffb468"),1.5,8.)
	wall(p,.3)
	seal(r,110.)

# -------------------------------------------------------------- the town

func town_houses(first: int,last: int):
	for i in range(first,last):
		var a: float = [30.,62.,118.,150.,208.,242.,298.,331.][i]*PI/180.
		var out := Vector2(sin(a),cos(a))
		cottage(Ground.TOWN+out*22.5,a+PI)

func square():
	var t := Ground.TOWN
	# The clock tower, stopped one minute before six.
	var r := root(t+Vector2(0,-8.5))
	for i in 9:
		put(r,Vector3(0,.8+i*1.55,0),Vector3(4.6-i*.11,1.56,4.6-i*.11),"676379" if i%2 else "8d8279")
	put(r,Vector3(0,14.7,0),Vector3(4.6,.5,4.6),"5a5868")
	put(r,Vector3(0,16.9,0),Vector3(4.2,4.4,4.2),"393748",0)
	put(r,Vector3(0,19.5,0),Vector3(.12,1.4,.12),"b28a54",1)
	put(r,Vector3(0,1.3,2.35),Vector3(1.4,2.5,.2),"633e32")
	put(r,Vector3(0,2.7,2.38),Vector3(1.8,.24,.3),"493137")
	for s in 4:
		var side := Basis(Vector3.UP,s*PI*.5)
		put(r,side*Vector3(0,11.6,1.95),Vector3(3.3,.24,3.3),"d8cbb0",1,Vector3(PI*.5,s*PI*.5,0))
		for k in 12:
			var turn := k*TAU/12.
			put(r,side*Vector3(sin(turn)*1.38,11.6+cos(turn)*1.38,2.1),Vector3(.1,.3 if k%3 else .42,.06),"2c2026","box",side.get_euler()+Vector3(0,0,-turn) if s%2==0 else Vector3(-turn if s==1 else turn,s*PI*.5,0))
	seal(r,260.)
	for s in 4:
		var axis := Node3D.new()
		r.add_child(axis)
		axis.position = Basis(Vector3.UP,s*PI*.5)*Vector3(0,11.6,2.17)
		axis.rotation.y = s*PI*.5
		var pair := []
		for k in 2:
			var hand := Node3D.new()
			axis.add_child(hand)
			put(hand,Vector3(0,[.42,.6][k],0),Vector3([.16,.1][k],[.95,1.4][k],.05),"2c2026")
			hand.get_child(0).set_meta("apart",true)
			hand.get_child(0).visibility_range_end = 200.
			pair.append(hand)
		hands.append(pair)
	wall(t+Vector2(0,-8.5),3.)
	land.buildings.append(AABB(r.position-Vector3(2.3,0,2.3),Vector3(4.6,16,4.6)))
	# A fountain whose drops have never come down.
	var f := root(t+Vector2(0,3.5))
	for i in 12:
		var a := i*TAU/12.
		put(f,Vector3(sin(a)*2.5,.4,cos(a)*2.5),Vector3(1.36,.8,.42),"8d8279" if i%2 else "676379","box",Vector3(0,a,0))
	put(f,Vector3(0,.5,0),Vector3(4.7,.1,4.7),"3c5866",1)
	put(f,Vector3(0,1.2,0),Vector3(.7,1.6,.7),"8d8279",.7)
	put(f,Vector3(0,2.,0),Vector3(1.9,.24,1.9),"8d8279",1.2)
	seal(f)
	wall(t+Vector2(0,3.5),2.9)
	drops = MultiMeshInstance3D.new()
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	var bead := SphereMesh.new()
	bead.radial_segments = 6
	bead.rings = 3
	bead.radius = .5
	bead.height = 1.
	many.mesh = bead
	many.instance_count = 150
	for i in many.instance_count:
		var a := i*2.4
		var run := fmod(i*.618,1.)
		var out := .25+1.75*run
		many.set_instance_transform(i,Transform3D(Basis().scaled(Vector3(.055,.09,.055)*(.7+.6*fmod(i*.37,1.))),Vector3(sin(a)*out,2.2+3.1*run-3.9*run*run+.2*sin(i*7.),cos(a)*out)))
	drops.multimesh = many
	var glassy := StandardMaterial3D.new()
	glassy.albedo_color = Color("ffe3cf")
	glassy.metallic = .3
	glassy.roughness = .08
	glassy.emission_enabled = true
	glassy.emission = Color("8a5a48")
	drops.material_override = glassy
	drops.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	drops.visibility_range_end = 60.
	f.add_child(drops)
	for p in [Vector2(-12,-2),Vector2(12,-1),Vector2(-9,13),Vector2(10,13)]:
		post_light(t+p)
	# The oven of Celeste, the table of Nazario, the sacks of Amalia.
	var o := root(t+Vector2(13.4,-9.4),-.9)
	put(o,Vector3(0,.8,0),Vector3(2.8,1.6,2.3),"6a4438")
	put(o,Vector3(0,1.7,0),Vector3(2.7,1.7,2.2),"5e3c33","stone")
	put(o,Vector3(0,1.1,1.15),Vector3(1.1,.8,.2),"140d0b")
	put(o,Vector3(.7,2.9,-.5),Vector3(.5,1.8,.5),"5e3c33")
	Hearth.coals(o,Vector3(0,.8,1.2),.3)
	light(o,Vector3(0,1.2,2.),Color("ff9a48"),1.7,7.)
	seal(o,90.)
	wall(t+Vector2(13.4,-9.4),1.8)
	joined(t+Vector2(-13.6,-8.),.8,func(j):
		j.box("wood",Vector3(0,.95,0),Vector3(2.4,.1,1.1))
		for s in [-1,1]:
			for z in [-.4,.4]:
				j.bar("dark",Vector3(s*1.05,0,z),Vector3(s*1.05,.95,z),.06)
		for i in 7:
			j.bar("iron",Vector3(-.95+i*.32,1.,.2*sin(i*2.)),Vector3(-.95+i*.32,1.05,.2*sin(i*2.)),.1,.1,9),60.)
	wall(t+Vector2(-13.6,-8.),1.3)
	joined(t+Vector2(-13.,11.),-.7,func(j):
		for i in 5:
			j.blob("sack",Vector3(-1.1+(i%3)*1.05,.4+.55*(i/3),.3*(i%2)),Vector3(1.,.85,.8),i*.9)
		j.box("wood",Vector3(.2,.5,-1.),Vector3(1.6,1.,.6)),60.)
	wall(t+Vector2(-13.,11.),1.5)

# --------------------------------------------------- the three that hold

func dial():
	var d := Ground.DIAL
	var r := root(d)
	put(r,Vector3(0,.02,0),Vector3(17.,.24,17.),"8d8279",1)
	put(r,Vector3(0,.1,0),Vector3(13.,.16,13.),"676379",1)
	for k in 12:
		var a := k*TAU/12.
		put(r,Vector3(sin(a)*7.6,.45,cos(a)*7.6),Vector3(.7,.9 if k%3 else 1.7,.5),"5a5868" if k%3 else "8d8279","box",Vector3(0,a,0))
	# The blade that ought to cast the shadow.
	for i in 6:
		put(r,Vector3(0,.8+i*1.05,-1.2+i*.62),Vector3(.5,1.3,3.6-i*.6),"646072" if i%2 else "74707e","box",Vector3(.5,0,0))
	put(r,Vector3(0,6.9,2.4),Vector3(.5,.5,.5),"ffcb78","sphere")
	seal(r,220.)
	wall(d,1.7)
	wall(d+Vector2(0,1.6),1.2)
	var s := root(SLIT,PI*.5)
	for q in [-1,1]:
		put(s,Vector3(q*.95,2.,0),Vector3(1.4,4.2,.9),"5a5868","stone",Vector3(0,0,-q*.06))
	put(s,Vector3(0,4.,0),Vector3(3.6,.8,1.),"646072","stone")
	seal(s,160.)
	wall(SLIT,1.6)
	for i in 3:
		var m := root(MIRRORS[i])
		put(m,Vector3(0,.5,0),Vector3(1.3,1.,1.3),"676379",.8)
		put(m,Vector3(0,1.2,0),Vector3(.2,.8,.2),"b28a54",1)
		seal(m,120.)
		wall(MIRRORS[i],.85)
		var plate := Node3D.new()
		m.add_child(plate)
		plate.position.y = 2.2
		put(plate,Vector3.ZERO,Vector3(1.7,.1,1.7),"b28a54",1,Vector3(PI*.5,0,0))
		put(plate,Vector3(0,0,.07),Vector3(1.45,.06,1.45),"cfd8e6",1,Vector3(PI*.5,0,0))
		for part in plate.get_children():
			part.visibility_range_end = 120.
			if part.scale.x<1.6:
				var shine := StandardMaterial3D.new()
				shine.albedo_color = Color("ffe2c4")
				shine.metallic = 1.
				shine.roughness = .12
				shine.emission_enabled = true
				shine.emission = Color("6a4a3c")
				part.material_override = shine
		mirrors.append(plate)
	for i in 5:
		beams.append(ray(Color("ffc27a")))

# A straight thread of light, laid between two points when it is needed.
func ray(color: Color) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = .09
	mesh.bottom_radius = .09
	mesh.height = 1.
	mesh.radial_segments = 6
	mesh.rings = 0
	node.mesh = mesh
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.albedo_color = color*.8
	m.disable_fog = true
	node.material_override = m
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.add_child(node)
	node.hide()
	return node

static func lay(node: MeshInstance3D,a: Vector3,b: Vector3):
	var way := b-a
	node.position = (a+b)*.5
	node.basis = Basis(Quaternion(Vector3.UP,way.normalized())).scaled_local(Vector3(1,way.length(),1))
	node.show()

func hourglass():
	var g := Ground.GLASS
	var r := root(g)
	for y in [.35,9.3]:
		put(r,Vector3(0,y,0),Vector3(6.4,.6,6.4),"664638",1)
		put(r,Vector3(0,y+(.4 if y<1. else -.4),0),Vector3(5.6,.3,5.6),"b28a54",1)
	for i in 6:
		var a := i*TAU/6.
		put(r,Vector3(sin(a)*2.7,4.8,cos(a)*2.7),Vector3(.3,8.6,.3),"493137",1)
	seal(r,240.)
	wall(g,3.5)
	var clear := StandardMaterial3D.new()
	clear.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	clear.albedo_color = Color(1.,.86,.72,.2)
	clear.roughness = .05
	clear.metallic = .4
	clear.rim_enabled = true
	clear.cull_mode = BaseMaterial3D.CULL_DISABLED
	var grit := StandardMaterial3D.new()
	grit.albedo_color = Color("d9a765")
	grit.roughness = .95
	grit.emission_enabled = true
	grit.emission = Color("4a2c14")
	for s in [1,-1]:
		var bulb := MeshInstance3D.new()
		var cone := CylinderMesh.new()
		cone.top_radius = 2.35 if s>0 else .16
		cone.bottom_radius = .16 if s>0 else 2.35
		cone.height = 3.9
		cone.radial_segments = 18
		bulb.mesh = cone
		bulb.material_override = clear
		bulb.position.y = 4.8+s*1.97
		bulb.visibility_range_end = 180.
		r.add_child(bulb)
		# Sand above and sand below: each is scaled from the point it rests on.
		var holder := Node3D.new()
		r.add_child(holder)
		holder.position.y = 4.86 if s>0 else .92
		var heap := MeshInstance3D.new()
		var pile := CylinderMesh.new()
		pile.top_radius = 2.2 if s>0 else .0
		pile.bottom_radius = .1 if s>0 else 2.2
		pile.height = 3.6 if s>0 else 2.6
		pile.radial_segments = 16
		heap.mesh = pile
		heap.material_override = grit
		heap.position.y = pile.height*.5
		heap.visibility_range_end = 180.
		holder.add_child(heap)
		sand.append(holder)
	var thread := MeshInstance3D.new()
	var fall := CylinderMesh.new()
	fall.top_radius = .05
	fall.bottom_radius = .05
	fall.height = 3.8
	thread.mesh = fall
	thread.material_override = grit
	thread.position.y = 2.9
	r.add_child(thread)
	thread.hide()
	sand.append(thread)
	for i in 8:
		var a := i*TAU/8.+.2
		var p := g+Vector2(sin(a),cos(a))*13.5
		var stone := root(p,a)
		put(stone,Vector3(0,.5,0),Vector3(.8,1.5,.6),"a08f84","stone",Vector3(.1*sin(i*3.),0,.12*cos(i*5.)))
		seal(stone,100.)
		wall(p,.5)

func nave():
	var n := Ground.NAVE
	var r := root(n)
	for i in 9:
		var x := -18.+i*4.5
		for s in [-1,1]:
			var tall: float = 8.6 if i not in [1,6] or s>0 else 3.1
			put(r,Vector3(x,tall*.5,s*5.2),Vector3(1.1,tall,1.1),"5a5868" if i%2 else "646072")
			put(r,Vector3(x,.4,s*5.2),Vector3(1.6,.8,1.6),"515164")
			if tall>8.:
				put(r,Vector3(x,8.9,s*4.3),Vector3(.9,1.,2.4),"646072","box",Vector3(s*.5,0,0))
		if i not in [1,6]:
			put(r,Vector3(x,9.9,0),Vector3(.9,.9,7.4),"5a5868")
		if i<8:
			for s in [-1,1]:
				put(r,Vector3(x+2.25,.7,s*5.2),Vector3(3.6,1.4,.7),"515164" if (i+s)%2 else "494453")
	for i in 14:
		put(r,Vector3(-18.6+i*2.8,.01,0),Vector3(2.66,.14,9.4),"676379" if i%2 else "74707e")
	seal(r,210.)
	for s in [-1,1]:
		fence(r,Vector3(-18.5,0,s*5.1),Vector3(18.5,0,s*5.1),.9)
	fence(r,Vector3(19.4,0,-5),Vector3(19.4,0,5),1.)
	put(r,Vector3(19.4,3.,0),Vector3(1.2,6.,10.),"515164").visibility_range_end = 210.
	for x in GATES:
		var arm := Node3D.new()
		r.add_child(arm)
		arm.position = Vector3(x,9.6,0)
		put(arm,Vector3(0,-HANGING*.5,0),Vector3(.14,HANGING,.14),"b28a54",1)
		put(arm,Vector3(0,-HANGING,0),Vector3(.34,2.2,2.2),"b28a54","sphere")
		put(arm,Vector3(0,-HANGING-.9,0),Vector3(.1,1.1,1.6),"cfd8e6","stone")
		for part in arm.get_children():
			part.visibility_range_end = 150.
		blades.append(arm)
		put(r,Vector3(x,.1,0),Vector3(.5,.04,9.),"3a2a22").visibility_range_end = 90.
	var foot := root(n+Vector2(16.4,0))
	put(foot,Vector3(0,.5,0),Vector3(1.,1.,1.4),"515164")
	seal(foot,90.)
	wall(n+Vector2(16.4,0),.9)
	lever = Node3D.new()
	foot.add_child(lever)
	lever.position.y = .9
	put(lever,Vector3(0,.7,0),Vector3(.12,1.5,.12),"b28a54",1)
	put(lever,Vector3(0,1.5,0),Vector3(.3,.3,.3),"ffcb78","sphere")
	lever.rotation.z = .6
	light(foot,Vector3(-.6,2.4,0),Color("ffb468"),1.6,8.)

# ----------------------------------------------------------- the great dial

func face():
	var p := Ground.FACE
	var r := root(p)
	put(r,Vector3(0,-.09,0),Vector3(35.,.26,35.),"8d8279",1)
	put(r,Vector3(0,-.07,0),Vector3(29.,.26,29.),"74707e",1)
	put(r,Vector3(0,-.05,0),Vector3(8.,.26,8.),"8d8279",1)
	for k in 60:
		var a := k*TAU/60.
		put(r,Vector3(sin(a)*16.2,.06,cos(a)*16.2),Vector3(.12 if k%5 else .3,.05,1. if k%5 else 1.8),"3a2a22","box",Vector3(0,a,0))
	for k in 12:
		var a := k*TAU/12.
		var stone := Vector3(sin(a)*18.6,0,-cos(a)*18.6)
		put(r,stone+Vector3.UP*1.1,Vector3(1.,2.4 if k%3 else 3.8,.8),"5a5868" if k%2 else "646072","stone",Vector3(0,-a,0))
		wall_at(r,stone,.8)
		var text := Label3D.new()
		text.text = ["XII","I","II","III","IV","V","VI","VII","VIII","IX","X","XI"][k]
		text.font = TITLE
		text.font_size = 120
		text.pixel_size = .017
		text.outline_size = 0
		text.modulate = Color("2c2026")
		text.shaded = false
		text.visibility_range_end = 70.
		r.add_child(text)
		text.position = Vector3(sin(a)*13.,.13,-cos(a)*13.)
		text.rotation = Vector3(-PI*.5,-a,0)
	seal(r,230.)
	for k in 2:
		var hand := Node3D.new()
		r.add_child(hand)
		var length: float = [9.,14.6][k]
		put(hand,Vector3(0,.3,-length*.5),Vector3([.62,.4][k],.34,length),"b28a54").visibility_range_end = 120.
		put(hand,Vector3(0,.3,-length),Vector3([1.5,1.1][k],.3,1.6),"b28a54","sphere").visibility_range_end = 120.
		put(hand,Vector3(0,.49,-length*.5),Vector3(.12,.05,length),"ffcb78").visibility_range_end = 120.
		arrows.append(hand)
	put(r,Vector3(0,.36,0),Vector3(1.5,.6,1.5),"b28a54",1).visibility_range_end = 120.
	for a in [.6,2.2,3.8,5.4]:
		post_light(p+Vector2(sin(a),cos(a))*20.6)

# ------------------------------------------------------- the other places

func hives():
	for i in 7:
		var p: Vector2 = COMBS[i] if i<3 else Ground.HIVES+Vector2(sin(i*1.7),cos(i*1.7))*(5.+i*.5)
		joined(p,i*1.1,func(j):
			j.box("wood",Vector3(0,.42,0),Vector3(1.1,.1,1.1))
			for s in [-1,1]:
				j.bar("dark",Vector3(s*.4,0,.3),Vector3(s*.4,.42,.3),.05)
				j.bar("dark",Vector3(s*.4,0,-.3),Vector3(s*.4,.42,-.3),.05)
			for k in 5:
				j.bar("straw",Vector3(0,.48+k*.2,0),Vector3(0,.68+k*.2,0),[.52,.55,.5,.38,.2][k],[.55,.52,.42,.26,.05][k],12)
			j.box("dark",Vector3(0,.58,.52),Vector3(.2,.1,.06)),80.)
		wall(p,.75)
		if i<3:
			var glow := root(p+Vector2(.0,1.))
			put(glow,Vector3(0,.45,0),Vector3(.34,.4,.12),"ffcb78").visibility_range_end = 60.
			light(glow,Vector3(0,.8,0),Color("ffb84a"),1.1,4.)
			combs.append(glow)
	joined(Ground.HIVES+Vector2(5.5,4.5),.5,func(j):
		j.box("wood",Vector3(0,.5,0),Vector3(2.2,.14,.6))
		for s in [-1,1]:
			j.box("dark",Vector3(s*.8,.25,0),Vector3(.14,.5,.5)),60.)

func scaffold():
	joined(Ground.BLOCK,.2,func(j):
		for i in 9:
			j.box("wood" if i%3 else "dark",Vector3(-2.4+i*.6,.62,0),Vector3(.56,.1,4.4+.1*sin(i*3.)))
		for s in [-1,1]:
			for z in [-1.9,0.,1.9]:
				j.bar("dark",Vector3(s*2.3,0,z),Vector3(s*2.3,.6,z),.12)
		for i in 3:
			j.box("wood",Vector3(0,.12+i*.18,3.2-i*.4),Vector3(1.8,.1,.4))
		j.bar("dark",Vector3(0,.66,-.6),Vector3(0,1.25,-.6),.42,.38,11)
		j.bar("dark",Vector3(-2.,.6,-1.9),Vector3(-2.,3.4,-1.9),.1)
		j.box("sack",Vector3(-1.4,2.7,-1.9),Vector3(1.1,1.2,.04)),130.)
	fence(root(Ground.BLOCK,.2),Vector3(-1.4,0,-.4),Vector3(1.4,0,-.4),2.)
	campfire(Ground.BLOCK+Vector2(5.2,2.),.45)

func midwife():
	cottage(Ground.HUT+Vector2(-2.,-3.),.5)
	campfire(Ground.HUT+Vector2(4.4,-2.6),.4)
	var f := Ground.FARM
	cottage(f+Vector2(2.5,-3.5),-.3)
	rick(f+Vector2(-6.5,-4.),.6)
	rick(f+Vector2(7.4,4.),1.8)
	campfire(f+Vector2(-1.6,4.),.4)
	cradle = Node3D.new()
	stage.add_child(cradle)
	cradle.position = spot(f+Vector2(-1.6,-.2))
	var j := Joiner.new()
	j.soft = true
	j.box("wood",Vector3(0,.42,0),Vector3(.62,.36,1.))
	j.blob("sack",Vector3(0,.6,0),Vector3(.52,.3,.86))
	for z in [-.36,.36]:
		j.box("dark",Vector3(0,.16,z),Vector3(.8,.1,.08))
	j.finish(cradle)
	cradle.hide()

func stable():
	var p := Ground.STABLE
	cottage(p+Vector2(-7.,-4.),1.2)
	rick(p+Vector2(6.8,-7.),.4)
	var r := root(p+Vector2(1.,3.4))
	for i in 11:
		for s in [-1,1]:
			put(r,Vector3(-5.+i,.6,s*3.4),Vector3(.13,1.25,.13),"493137")
	for s in [-1,1]:
		for y in [.55,1.05]:
			put(r,Vector3(0,y,s*3.4),Vector3(10.2,.1,.08),"795641")
			put(r,Vector3(-5.05,y,0),Vector3(.08,.1,6.8),"795641")
	seal(r,100.)
	for s in [-1,1]:
		fence(r,Vector3(-5,0,s*3.4),Vector3(5,0,s*3.4),.5)
	fence(r,Vector3(-5.05,0,-3.2),Vector3(-5.05,0,3.2),.5)
	for i in RACE.size():
		var node := root(RACE[i])
		put(node,Vector3(0,1.4,0),Vector3(.12,2.8,.12),"392b30",1)
		put(node,Vector3(0,2.75,0),Vector3(.5,.6,.5),"35262e",1)
		seal(node,140.)
		wall(RACE[i],.3)
		var fire := Node3D.new()
		node.add_child(fire)
		fire.position.y = 2.6
		var flame: MeshInstance3D = Hearth.flame(fire,Vector3.ZERO,Vector2(.7,1.))
		flame.visibility_range_end = 200.
		light(fire,Vector3(0,.4,0),Color("ffb060"),2.4,10.)
		fire.hide()
		lanterns.append(fire)

func lost_places():
	# A guard post, a mill that stopped with the hour, a wayside cross.
	cottage(PROOFS[0]+Vector2(-3.,-3.),.9,true)
	tent(PROOFS[0]+Vector2(5.5,-2.5),-.8)
	var m := root(PROOFS[1]+Vector2(3.,-5.),.2)
	for i in 6:
		put(m,Vector3(0,.8+i*1.4,0),Vector3(5.-i*.4,1.42,5.-i*.4),"8d8279" if i%2 else "676379",.93)
	put(m,Vector3(0,9.8,0),Vector3(3.7,2.4,3.7),"393748",0)
	put(m,Vector3(0,1.2,2.45),Vector3(1.2,2.2,.3),"633e32")
	for k in 4:
		var turn := Basis(Vector3.BACK,k*PI*.5+.4)
		put(m,turn*Vector3(0,3.,0)+Vector3(0,8.2,2.6),Vector3(.18,6.,.14),"392b30","box",Vector3(0,0,k*PI*.5+.4))
		put(m,turn*Vector3(.55,3.4,0)+Vector3(0,8.2,2.56),Vector3(1.,4.4,.05),"b8ab94","box",Vector3(0,0,k*PI*.5+.4))
	seal(m,230.)
	wall(PROOFS[1]+Vector2(3.,-5.),2.9)
	var c := root(PROOFS[2]+Vector2(0,-2.2))
	put(c,Vector3(0,.4,0),Vector3(1.8,.8,1.4),"676379")
	put(c,Vector3(0,2.3,0),Vector3(.36,3.4,.3),"8d8279")
	put(c,Vector3(0,3.,0),Vector3(1.7,.34,.3),"8d8279")
	seal(c,120.)
	wall(PROOFS[2]+Vector2(0,-2.2),1.)
	for p in PROOFS:
		var page := root(p)
		put(page,Vector3(0,.28,0),Vector3(.7,.5,.5),"5a3a2c")
		put(page,Vector3(0,.6,0),Vector3(.42,.05,.3),"f0e2c4","box",Vector3(0,.4,0))
		light(page,Vector3(0,1.,0),Color("ffd9a0"),1.,4.)
		for part in page.get_children():
			if part is GeometryInstance3D:
				part.visibility_range_end = 60.
		proofs.append(page)
	campfire(Vector2(72,-138),.5)
	tent(Vector2(78,-142),.4)
	campfire(Vector2(180,-46),.5)
	tent(Vector2(175,-52),.9)
	campfire(Vector2(-150,130),.5)
	tent(Vector2(-144,136),2.2)

func signs():
	for spec in [[Vector2(-50.5,3.2),["Meridiana","Quadrante"]],[Vector2(-65,81),["Clessidra","Scuderia"]],[Vector2(93,5),["Pendolo","Quadrante"]],[Vector2(-95,-24),["Alveari","Posto di guardia"]],[Vector2(11,110),["Clessidra","Levatrice"]],[Vector2(103,85),["Cascina","Vedetta"]],[Vector2(-176,9.6),["Quasigiorno"]]]:
		var r := root(spec[0])
		put(r,Vector3(0,1.3,0),Vector3(.17,2.8,.17),"493137")
		for i in spec[1].size():
			var at := Vector3(.5-i,2.35-i*.52,.02)
			put(r,at,Vector3(1.8,.4,.09),"795641","box",Vector3(0,0,.03*(1-2*i)))
			for side in 2:
				var text := Label3D.new()
				text.text = spec[1][i]
				text.font = LETTERS
				text.font_size = 40
				text.pixel_size = .0042
				text.outline_size = 0
				text.modulate = Color("1c120c")
				text.double_sided = false
				text.shaded = false
				text.visibility_range_end = 22.
				r.add_child(text)
				text.position = at+Vector3(0,0,.055 if side==0 else -.055)
				text.rotation.y = 0. if side==0 else PI
		wall(spec[0],.3)
		seal(r,60.)

# -------------------------------------------------------- trees and rocks

func roomy(p: Vector2,margin: float,path:=.02) -> bool:
	if p.x<Ground.shore(p.y)+12. or absf(p.x)>214. or absf(p.y)>174. or terra.track(C.x+p.x,C.z+p.y)>path or Ground.dune(p.x,p.y)>.1:
		return false
	if terra.at(C.x+p.x,C.z+p.y)<.0:
		return false
	for pad in Ground.PADS:
		if Vector2(pad.x,pad.y).distance_to(p)<pad.z+margin*3.:
			return false
	for q in RACE:
		if q.distance_to(p)<3.:
			return false
	return true

func birches(wilds):
	var chosen := {}
	var list := []
	for i in 5200:
		var p := Vector2(rng.randf_range(-190.,216.),rng.randf_range(-176.,176.))
		if not roomy(p,1.):
			continue
		var n: float = terra.noise.get_noise_2d(p.x*2.1+900.,p.y*2.1)
		if rng.randf()>(.62 if n>.12 else (.05 if absf(p.x)<185. and absf(p.y)<150. else .3)):
			continue
		var slot := Vector2i(floori(p.x/5.),floori(p.y/5.))
		var free := true
		for k in 9:
			for q in chosen.get(slot+Vector2i(k%3-1,k/3-1),[]):
				free = free and p.distance_squared_to(q)>13.
		if not free:
			continue
		if not chosen.has(slot):
			chosen[slot] = []
		chosen[slot].append(p)
		list.append(p)
	var plan := [tree(wilds,0),tree(wilds,1),tree(wilds,2)]
	var plots := {}
	for p in list:
		var size := rng.randf_range(.8,1.3)
		wall(p,.42*size)
		var slot := Vector2i(floori(p.x/24.),floori(p.y/24.))
		if not plots.has(slot):
			plots[slot] = []
		plots[slot].append(Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3(size,size*rng.randf_range(.9,1.15),size)),spot(p)-Vector3.UP*.12))
	for slot in plots:
		for spec in [[0,0.,26.],[1,26.,66.],[2,66.,230.]]:
			scatter(plan[spec[0]],plots[slot],spec[1],spec[2]).material_override = birch
		var shade := scatter(plan[1],plots[slot],0.,36.)
		shade.material_override = birch
		shade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY

# A birch: near, further away, and as a few cards.
func tree(wilds,far: int) -> ArrayMesh:
	var local := RandomNumberGenerator.new()
	local.seed = 31
	wilds.st.begin(Mesh.PRIMITIVE_TRIANGLES)
	wilds.limb([Vector3(0,-.1,0),Vector3(.1,2.2,.05),Vector3(-.05,5.,.1),Vector3(.12,7.8,0)],[.2,.16,.1,.02],[8,5,3][far])
	var gold := func() -> Color: return Color("c08a2e").lerp(Color("e0b04a"),local.randf()).lerp(Color("8f8a34"),local.randf()*.35)
	if far==2:
		# Hanging, or they would be thin lines from the side.
		for k in 13:
			wilds.bough(Vector3(0,3.6+k*.4,0),Vector3.FORWARD.rotated(Vector3.UP,k*2.4),1.75-.09*k,.95,1.05-.05*k,gold.call(),1)
		return wilds.st.commit()
	for i in 13 if far==0 else 8:
		var h := i/(12. if far==0 else 7.)
		var out := Vector3.FORWARD.rotated(Vector3.UP,i*2.4)
		var from := Vector3(0,2.5+4.9*h,0)
		var tip := from+out*lerpf(1.7,.5,h)+Vector3.UP*lerpf(1.1,.7,h)
		wilds.limb([from,tip],[.055,.012],3)
		for q in [.45,.75,1.]:
			for j in 4 if far==0 else 2:
				var way := Vector3(local.randf_range(-1,1),0,local.randf_range(-1,1)).normalized()
				wilds.bough(from.lerp(tip,q)+Vector3(0,local.randf_range(-.2,.3),0),way,local.randf_range(.45,.75)*(1. if far==0 else 1.5),local.randf_range(.2,.9),.34 if far==0 else .55,gold.call(),1)
	return wilds.st.commit()

func stones(grain: Texture2D):
	var crag := ShaderMaterial.new()
	crag.shader = preload("res://boulder.gdshader")
	crag.set_shader_parameter("grain",grain)
	crag.set_shader_parameter("cast",Vector3(1.18,1.04,.96))
	crag.set_shader_parameter("green",.6)
	var shapes := [rock(71),rock(72)]
	var plots := {}
	for i in 420:
		var p := Vector2(rng.randf_range(-185.,214.),rng.randf_range(-174.,174.))
		if not roomy(p,.6):
			continue
		var size := rng.randf_range(.7,1.6)*(1.8 if rng.randf()<.15 else 1.)
		wall(p,.46*size)
		var slot := Vector3i(floori(p.x/48.),floori(p.y/48.),i%2)
		if not plots.has(slot):
			plots[slot] = []
		plots[slot].append(Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3(size,size*rng.randf_range(.7,1.2),size)),spot(p)+Vector3.UP*.2*size))
	for slot in plots:
		scatter(shapes[slot.z],plots[slot],0.,105.).material_override = crag

func far_hills(grain: Texture2D):
	var st := SurfaceTool.new()
	var crag := SurfaceTool.new()
	crag.create_from(preload("res://wilds.gd").new().peak_mesh(53),0)
	crag.index()
	var stone := crag.commit()
	for i in 30:
		# Everywhere but over the water, where the sun would set.
		var a := -.42*PI+i/29.*1.84*PI
		var far := rng.randf_range(300.,360.)
		var high := rng.randf_range(38.,86.)
		if absf(angle_difference(a,-PI*.5))<.3:
			continue
		st.append_from(stone,0,Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled_local(Vector3(120,high,90)),C+Vector3(sin(a)*far,high*.3-6.,cos(a)*far*.95)))
	var node := MeshInstance3D.new()
	node.mesh = st.commit()
	var veil := ShaderMaterial.new()
	veil.shader = preload("res://keep.gdshader")
	veil.set_shader_parameter("grain",grain)
	veil.set_shader_parameter("foot",Vector2(26.,-2.))
	veil.set_shader_parameter("breath",Vector3(.44,.28,.26))
	veil.set_shader_parameter("thick",.62)
	node.material_override = veil
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.add_child(node)
	grown.append(veil)

func mist(wilds,grain: Texture2D):
	var haze := ShaderMaterial.new()
	haze.shader = preload("res://valley_mist.gdshader")
	haze.set_shader_parameter("grain",grain)
	var quad := QuadMesh.new()
	quad.size = Vector2(19.,3.)
	var spots := []
	for i in 34:
		var x := -180.+i*7.8
		var p := Vector2(x,Ground.brook(x)+4.*sin(i*2.)) if x<62. else Ground.POND+Vector2(sin(i*2.4),cos(i*2.4))*10.
		spots.append(Transform3D(Basis.IDENTITY,C+Vector3(p.x,.6,p.y)))
	for i in 16:
		var z := -150.+i*20.
		spots.append(Transform3D(Basis.IDENTITY,C+Vector3(Ground.shore(z)+2.,.5,z)))
	var node = wilds.batch(land,quad,spots,130.,false,0,haze)
	land.remove_child(node)
	stage.add_child(node)
	# "batch" measures from the origin: here the whole shore is far from it.
	node.visibility_range_end = 0.
