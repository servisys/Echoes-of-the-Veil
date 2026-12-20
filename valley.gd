extends Node3D

const START = Vector3(0,0,10)
const ABBEY = Vector3(0,0,-35)
const MIRA = Vector3(1.7,0,7)
const PORT = Vector3(0,0,42)
const BEACONS = [Vector3(-10,0,45),Vector3(10,0,45),Vector3(0,0,57)]
const GUIDE = Vector3(-7,0,-29)
const CHESTS = [Vector3(9,0,-28),Vector3(-8,0,22),Vector3(11,0,55)]
const CRYPT = Vector3(0,0,-90)
const PAIRS = [[Vector3(-4,0,3),Vector3(4,0,3)],[Vector3(-4,0,-4),Vector3(4,0,-4)],[Vector3(0,0,-5),Vector3(0,0,4)]]
const Ridge = preload("res://observatory.gd")
var ridge := Ridge.new()
var south_limit := 118
var pines := []
var wind := ShaderMaterial.new()
var materials := {}
var primitives := {}
var scenery := preload("res://scenery.gd").new()
var blockers: Array[Vector3] = []
var buildings: Array[AABB] = []
var sightline := preload("res://sightline.gd").new()
var rng := RandomNumberGenerator.new()
const MIST := Color("373743")
const FILL := Color("95a4be")
const HAZE := .026
var atmosphere := Environment.new()
var fires := []
var garlands := []
var lamps := []
var plates := []
var chests := []
var mira: Node3D
var guide: Node3D
var ivo: Node3D
var lights := Node3D.new()

func shape(parent, pos, size, tint, kind = "box") -> MeshInstance3D:
	var node := MeshInstance3D.new()
	if not primitives.has(kind):
		match kind:
			"box":
				primitives[kind] = BoxMesh.new()
			"sphere","stone":
				var ball := SphereMesh.new()
				ball.radial_segments = 9 if kind=="stone" else 14
				ball.rings = 3 if kind=="stone" else 7
				primitives[kind] = ball
			_:
				var column := CylinderMesh.new()
				column.radial_segments = 14 if kind==1 else 9
				column.rings = 0
				column.top_radius = float(kind)*0.5
				column.height = 1
				primitives[kind] = column
	node.mesh = primitives[kind]
	if not materials.has(tint):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(tint)
		if tint in ["ffcb78","79fff1","ff554d"]:
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		materials[tint] = mat
	node.material_override = materials[tint]
	parent.add_child(node)
	node.position = pos
	node.scale = size
	return node

func resident(pos,id):
	var actor = preload("res://resident.gd").new().dress(self,pos,id)
	sightline.register(actor)
	return actor

func figure(pos, cloth, eyes) -> Node3D:
	return preload("res://wanderer.gd").new().build(self,pos,cloth,eyes)

func lamp(pos):
	lamps.append(pos)
	shape(self,pos+Vector3.UP*0.85,Vector3(0.16,1.7,0.16),"423133")
	shape(self,pos+Vector3.UP*1.8,Vector3(0.38,0.52,0.38),"ffcb78",1)
	shape(self,pos+Vector3.UP*2.15,Vector3(0.65,0.35,0.65),"252537",0)
	for y in [.21,1.44,1.56,2.04]:
		shape(self,pos+Vector3.UP*y,Vector3(.46,.076,.46),"594031",1)
	for i in 4:
		var offset := Vector3(.149,1.8,.149).rotated(Vector3.UP,i*PI/2)
		shape(self,pos+offset,Vector3(.045,.5,.045),"392b30")
	shape(self,pos+Vector3.UP*2.38,Vector3(.13,.21,.13),"ce9245",0)
	var light := OmniLight3D.new()
	add_child(light)
	light.position = pos+Vector3.UP*1.8
	light.light_color = Color("ff913f")
	light.light_energy = 2.45
	light.omni_range = 5.7
	light.distance_fade_enabled = true
	light.distance_fade_begin = 14
	light.distance_fade_length = 6

func house(pos: Vector3):
	blockers.append(Vector3(pos.x,4.1,pos.z))
	buildings.append(AABB(pos-Vector3(2.85,0,2.85),Vector3(5.7,4.4,5.7)))
	shape(self,pos+Vector3.UP*1.6,Vector3(5,3.2,5),"856f62")
	for i in 12:
		shape(self,pos+Vector3.UP*(3.25+i*0.23),Vector3(5.1-i*0.42,0.24,5),"6d554b")
	for height in [0.36,2.55,3.12]:
		shape(self,pos+Vector3.UP*height,Vector3(5.26,0.19,5.27),"372b32")
	for side in [-1,1]:
		var slope: float = -side*0.83
		var roof := pos+Vector3(side*1.4,4.35,0)
		shape(self,roof,Vector3(4.3,0.28,6),"282939").rotation.z = slope
		for i in 12:
			var point := roof+Vector3((i-5.5)*0.35,0.14,0).rotated(Vector3.BACK,slope)
			shape(self,point,Vector3(0.32,0.065,6.03),"393748" if i%2 else "3f394a").rotation.z = slope
		for k in [-2.44,-0.82,0.82,2.44]:
			shape(self,pos+Vector3(side*2.52,1.6,k),Vector3(0.21,3.2,0.15),"392b30")
			shape(self,pos+Vector3(k,1.6,side*2.52),Vector3(0.15,3.2,0.21),"392b30")
		for k in [-1.62,1.62]:
			var frame := pos+Vector3(side*2.54,1.62,k)
			shape(self,frame,Vector3(0.14,1.42,0.92),"35262e")
			shape(self,frame+Vector3.RIGHT*side*0.08,Vector3(0.04,1.2,0.73),"ffcb78")
			shape(self,frame+Vector3.RIGHT*side*0.13,Vector3(0.07,1.2,0.07),"433135")
			shape(self,frame+Vector3.RIGHT*side*0.13,Vector3(0.07,0.08,0.83),"433135")
			shape(self,pos+Vector3(k,1.5,side*2.59),Vector3(2.18,0.14,0.16),"493137").rotation.z = signf(k)*0.68
		shape(self,pos+Vector3(0,4.4,side*2.54),Vector3(0.19,2.55,0.19),"382937")
		shape(self,pos+Vector3(0,1.56,side*2.62),Vector3(0.7,1.15,0.05),"ffcb78")
		shape(self,pos+Vector3(0,1.56,side*2.67),Vector3(0.09,1.2,0.08),"453036")
	var face := -signf(pos.x)
	for i in 6:
		shape(self,pos+Vector3(face*2.65,1.1,(i-2.5)*0.19),Vector3(0.08,2.2,0.17),"633e32")
	for i in 3:
		shape(self,pos+Vector3(face*(2.84+i*0.32),0.25-i*0.1,0),Vector3(0.36,0.2,1.66),"74676a")
	shape(self,pos+Vector3(1,4.8,1),Vector3(0.65,3,0.7),"544850")

func clear_view(focus: Vector3, desired: Vector3) -> Vector3:
	var result := desired
	for building in buildings:
		var hit = building.intersects_segment(focus,result)
		if hit!=null and hit.distance_to(focus)>0.25:
			result = hit.move_toward(focus,0.18)
	if result.x>13 and result.z>=38 and result.z<=62:
		result.y = maxf(result.y,Ridge.elevation(result.x)+.9)
	return result

func walkable(previous: Vector3, target: Vector3) -> Vector3:
	var vault := preload("res://descent.gd").CENTER
	if previous.distance_squared_to(vault)<144.:
		return vault+(target-vault).limit_length(8.)
	if previous.z< -70:
		return CRYPT+(target-CRYPT).clamp(Vector3(-7,0,-7),Vector3(7,0,7))
	if previous.x>13:
		target.z = clampf(target.z,40,60)
	var on_trail := target.z>=40 and target.z<=60
	target.x = clampf(target.x,-13,54 if on_trail else 13)
	target.y = 0
	target.z = clampf(target.z,-39,south_limit)
	if target.z>25 and target.z<38 and absf(target.x)>2:
		if previous.z<=25:
			target.z = 25
		elif previous.z>=38:
			target.z = 38
		else:
			target.x = clampf(target.x,-2,2)
	for obstacle in blockers:
		var center := Vector3(obstacle.x,0,obstacle.z)
		if target.distance_to(center)<obstacle.y:
			target = center+center.direction_to(target)*obstacle.y
	target.y = Ridge.elevation(target.x)
	return target

func _ready():
	rng.seed = 378
	var sky := WorldEnvironment.new()
	sky.environment = atmosphere
	atmosphere.background_mode = Environment.BG_COLOR
	atmosphere.background_color = MIST
	atmosphere.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	atmosphere.ambient_light_color = FILL
	atmosphere.ambient_light_energy = 0.26
	atmosphere.fog_enabled = true
	atmosphere.fog_light_color = atmosphere.background_color
	atmosphere.fog_density = HAZE
	add_child(sky)
	var moon := DirectionalLight3D.new()
	moon.rotation_degrees = Vector3(-32,142,0)
	moon.light_color = Color("c1d0e7")
	moon.light_energy = 0.61
	moon.shadow_enabled = true
	moon.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	moon.directional_shadow_max_distance = 24
	add_child(moon)
	var north := shape(self,Vector3(0,-0.61,-25),Vector3(130,1.2,100),"324347")
	var south := shape(self,Vector3(0,-0.61,118),Vector3(130,1.2,160),"384347")
	var river := shape(self,Vector3(0,-0.66,31.5),Vector3(130,0.12,15),"265766")
	var water := ShaderMaterial.new()
	water.shader = Shader.new()
	water.shader.code = """shader_type spatial;
	render_mode unshaded;
	varying vec3 p;
	void vertex(){p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
	void fragment(){
		float wave=sin(p.x*3.+TIME*2.+sin(5.*p.z))+sin(p.z*15.+TIME+p.x);
		float edge=smoothstep(5.9,6.6,abs(p.z-31.5)+wave*.24);
		ALBEDO=mix(vec3(.042,.083,.095),vec3(.38,.47,.45),edge+.18*smoothstep(1.5,2.,wave));
	}"""
	river.material_override = water
	for i in 28:
		shape(self,Vector3(0,-0.08,24.75+i*0.5),Vector3(4.8,0.18,0.48),"664638" if i%2 else "795641")
	for z in range(-39,24):
		for x in range(-2,3):
			shape(self,Vector3(x+sin(z*0.2)+cos(z*24+x)*.44,-.009,z+.4*sin(z*31+x*13)),Vector3(.12+.13*absf(sin(z*14+x)),.035,.16),["897867","938478","786647"][(z*7+x*5+x*x)%3],"stone").rotation.y = rng.randf_range(-0.06,0.06)
	for side in [-1,1]:
		for z in [4,-8,-21,44,59]:
			var post := Vector3(side*4.08,0,z)
			shape(self,post+Vector3.UP*2.,Vector3(.108,4.,.108),"392b30",1)
			shape(self,post+Vector3.UP*4.18,Vector3(.19,.57,.19),"977048",0)
			shape(self,Vector3(side*3.48,3.76,z),Vector3(1.45,.085,.085),"977048")
			shape(self,Vector3(side*3.74,3.46,z),Vector3(.065,.92,.065),"594031").rotation.z = side*.84
		for z in [4,14]:
			house(Vector3(side*7,0,z))
		for z in [10,1,-12,-23,-34]:
			lamp(Vector3(side*3,0,z))
		for z in [25,38]:
			lamp(Vector3(side*2.35,0,z))
		for z in range(26,38,2):
			shape(self,Vector3(side*2.35,0.5,z),Vector3(0.2,1,0.2),"392826")
		shape(self,Vector3(side*2.35,0.9,31.5),Vector3(0.15,0.15,13),"795641")
		for z in [-24,-30,-36,51,59]:
			var x = side*(5 if z<0 else 9)
			blockers.append(Vector3(x,0.98,z))
			for j in (14 if z==-36 else rng.randi_range(3,9)):
				shape(self,Vector3(x,0.3+j*0.6,z),Vector3(1.32,0.58,1.32),"676379",1)
		for j in 10:
			shape(self,Vector3(side*(4.8-0.48*j),8.4+j*0.43,-36),Vector3(0.68,1.15,1.55),"817988").rotation.z = side*0.73
		for j in 17:
			shape(self,Vector3(74 if side>0 and j>=11 else side*26,3,j*7-46),Vector3(24,rng.randf_range(13,36),20),"495867","stone").rotation.z=side*.28
		for j in 100:
			var p := Vector3(side*rng.randf_range(4,21),0,rng.randf_range(-49,67))
			if p.z>19 and p.z<62 or p.z< -21 and absf(p.x)<12 or p.z>0 and absf(p.x)<11:
				continue
			blockers.append(Vector3(p.x,0.67,p.z))
			if absf(p.x)<11 and j%4==0:
				preload("res://thorn.gd").grow(self,p,721+j+side*100)
			else:
				shape(self,p+Vector3.UP*2,Vector3(0.55,4,0.55),"342730",0.6)
				pines.append(p)
		for i in 80:
			var bank := Vector3(side*rng.randf_range(3,19),0,[25,38][i%2]+rng.randf_range(-0.5,0.5))
			shape(self,bank,Vector3.ONE*rng.randf_range(0.3,1.4),"50525b","stone")
	shape(self,Vector3(0,7,-36),Vector3(0.35,9,0.35),"52403a")
	shape(self,Vector3(0,6,-36),Vector3(4,4,4),"68503e",0.45)
	shape(self,Vector3(0,4,-36),Vector3(4.4,0.24,4.4),"a37740",1)
	for p in BEACONS:
		shape(self,p+Vector3.UP*0.5,Vector3(1.2,1,1.2),"494453",0.7)
		shape(self,p+Vector3.UP,Vector3(1,0.34,1),"aa7649",1.5)
	hamlet()
	citadel()
	west_front()
	ridge.build(self)
	scenery.collect(self)
	ridge.mount(self)
	preload("res://wilds.gd").new().landscape(self,[north,south,ridge.floor_mesh(self)],pines)
	mira = resident(MIRA,0)
	mira.rotation.y = PI
	ivo = resident(PORT,1)
	guide = figure(GUIDE,"36747a","79fff1")
	add_child(lights)
	for i in 14:
		shape(lights,ABBEY.lerp(GUIDE,i/14.0)+Vector3.UP*0.3,Vector3.ONE*0.13,"79fff1","sphere")
	shape(guide,Vector3.UP*2.45,Vector3(0.24,0.24,0.24),"ffcb78").rotation.z = PI/4
	for p in BEACONS:
		fires.append(shape(self,p+Vector3.UP*1.6,Vector3(0.76,1,0.76),"79fff1",0))
	for p in CHESTS:
		var chest := Node3D.new()
		add_child(chest)
		chest.position = p
		chest.rotation.y = -signf(p.x)*PI*.5
		shape(chest,Vector3.UP*.38,Vector3(1.34,.66,.85),"492934")
		shape(chest,Vector3.UP*.7,Vector3(.86,.86,1.34),"754433",1).rotation.z = PI*.5
		for side in [-1,1]:
			var x: float = side*.49
			shape(chest,Vector3(x,.38,0),Vector3(.108,.69,.91),"b48749")
			shape(chest,Vector3(x,.7,0),Vector3(.93,.93,.108),"d7ac62",1).rotation.z = PI*.5
		for y in [.13,.68]:
			shape(chest,Vector3.UP*y,Vector3(1.4,.066,.93),"d7ac62")
		shape(chest,Vector3(0,.64,.49),Vector3(.32,.32,.07),"d7ac62").rotation.z = PI*.25
		shape(chest,Vector3(0,.64,.55),Vector3(.2,.2,.08),"79fff1" if p.x>0 else "ffcb78").rotation.z = PI*.25
		chests.append(chest)

func crypt_room():
	shape(self,CRYPT-Vector3.UP*0.26,Vector3(16,0.5,16),"363244")
	for side in [-1,1]:
		for i in range(-7,8,2):
			for point in [Vector3(i,0,side*7.8),Vector3(side*7.8,0,i)]:
				shape(self,CRYPT+point+Vector3.UP*0.55,Vector3(1.95,1.1,1.95),"484254")
				shape(self,CRYPT+point+Vector3.UP*1.14,Vector3(1.97,0.08,1.97),"9a7554")
		for z in [-6,6]:
			lamp(CRYPT+Vector3(side*6,0,z))
	for pair in PAIRS:
		for pos in pair:
			var disc := shape(self,CRYPT+pos+Vector3.UP*0.05,Vector3(2.7,0.04,2.7),"79fff1",1)
			shape(disc,Vector3.UP*0.6,Vector3(0.9,1,0.9),"23464f",1)
			plates.append(disc)

func hamlet():
	for z in range(62,119):
		for x in [-1,0,1]:
			var pos := Vector3(x+sin(z*0.3)*0.45,0,z)
			shape(self,pos,Vector3(.19,.035,.15),"827463","stone").rotation.y = rng.randf_range(-0.15,0.15)
	for side in [-1,1]:
		for z in [67,74,85,96,107,114]:
			lamp(Vector3(side*3,0,z))
		for z in range(68,133,4):
			shape(self,Vector3(side*23,4,z),Vector3(18,rng.randf_range(24,44),18),"303146",0)
		for i in 44:
			var pos := Vector3(side*rng.randf_range(14.5,20),0,rng.randf_range(62,122))
			shape(self,pos+Vector3.UP*3,Vector3(0.6,6,0.6),"342834",0.4)
			pines.append(pos)
		for z in [74,85,96,107]:
			var base := Vector3(side*9,0,z)
			blockers.append(Vector3(base.x,3.8,z))
			buildings.append(AABB(base-Vector3(2.6,0,2.6),Vector3(5.2,4.2,5.2)))
			for x in [-2,2]:
				for d in [-2,2]:
					shape(self,base+Vector3(x,1.7,d),Vector3(0.27,3.4,0.27),"422f30")
				for k in 7:
					shape(self,base+Vector3(x,k*0.32+0.16,0),Vector3(0.23,0.3,4),"64504a")
				shape(self,base+Vector3(x*0.55,3.55,0),Vector3(3.1,0.22,4.7),"34313d").rotation.z = -x*0.36
			for i in 6:
				shape(self,base+Vector3(rng.randf_range(-1.6,1.6),0.42,side*2),Vector3(0.65,0.84,0.65),"514e59","sphere")
			shape(self,base+Vector3(0,2.4,0),Vector3(4.4,0.27,4.4),"4a3332")
			shape(self,base+Vector3(1.25,3,1),Vector3(0.72,4.2,0.72),"514655")
	for i in 16:
		var angle := TAU*i/16
		var point := Vector3(sin(angle)*1.6,0,111+cos(angle)*1.6)
		for j in 3:
			shape(self,point+Vector3.UP*(0.15+j*0.3),Vector3(0.61,0.28,0.45),"847274").rotation.y = angle
	blockers.append(Vector3(0,2,111))
	shape(self,Vector3(0,0.33,111),Vector3(3,0.12,3),"14333c",1)
	salt_cliffs()

func salt_cliffs():
	var shades := ["753d38","aa5237","b96139","dd874d","eaaf77"]
	for side in [-1,1]:
		for z in range(123,191,6):
			var base := Vector3(side*rng.randf_range(18.9,22),0,z)
			var height := rng.randi_range(5,11)
			for i in height:
				var width := 12.0-i*.64+rng.randf_range(-.55,.55)
				shape(self,base+Vector3.UP*(.88+i*1.72),Vector3(width,1.82,width),shades[i%5],.92).rotation.y = sin(z)*.4
			for i in 8:
				var pos := Vector3(side*rng.randf_range(10,15),0,z+rng.randf_range(-3,3))
				shape(self,pos,Vector3(1.7,1.9,1.4)*rng.randf_range(.33,1.28),shades[i%5],"stone")
		for j in 29:
			var stem := Vector3(side*rng.randf_range(8.7,13),0,rng.randf_range(122,181))
			for k in 6:
				var tip := shape(self,stem+Vector3.UP*.26,Vector3(.17,rng.randf_range(.66,1.3),.15),"63764b" if k%2 else "8a9b50",0)
				tip.rotation = Vector3(.5+k*.14,TAU*k/6,0)
		for j in 9:
			var a := j*PI/16
			var block := Vector3(side*4*cos(a),4+4*sin(a),177)
			shape(self,block,Vector3(1.4,.74,2.1),"994835" if j%2 else "c67449").rotation.z = a*side
		for i in 6:
			shape(self,Vector3(side*4,i*.67+.33,177),Vector3(1.5,.65,2.2),"974e3a")
		for z in [129,149,175]:
			shape(self,Vector3(side*11,3.8,z),Vector3(1.7,7.6,1.7),"7a3634",.41)
			shape(self,Vector3(side*11,7.9,z),Vector3(.51,1.6,.51),"ffcb78","stone")
	for pos in preload("res://salt_pass.gd").STONES:
		for j in 3:
			shape(self,pos+Vector3.UP*(.21+j*.4),Vector3(2.4-j*.55,.42,2.4-j*.55),"b57253",.89)
	for i in range(-5,6):
		shape(self,Vector3(i*6,2,191),Vector3(14,24+cos(i*5)*11,15),"a95940","stone").rotation.z = .45*sin(i*7)

func citadel():
	# The ridge screens the separate crypt beyond the northern edge.
	for i in range(-9,10):
		var h := 7+absf(i)*2.1+sin(i*4.8)*4
		shape(self,Vector3(i*5,0,-59+cos(i*13)*4),Vector3(16,h*2,16),"354860","stone").rotation.z = .38*sin(i*8)
	for i in range(-3,4):
		var top: int = [13,17,11,14][absi(i)]
		var base := Vector3(i*6,0,-52+absf(i)*1.5)
		shape(self,base+Vector3.UP*top*.5,Vector3(4.6,top,4.6),"354458",.85)
		shape(self,base+Vector3.UP*(top-.6),Vector3(5,1.3,5),"4c6071",1.08)
		if i<3:
			shape(self,base+Vector3(3,4.5,0),Vector3(7,9,2),"394859")
		for j in 10:
			var dir := Vector3.FORWARD.rotated(Vector3.UP,j*TAU/10)
			shape(self,base+dir*2.15+Vector3.UP*(top+.39),Vector3(.77,.88,.84),"49576c").rotation.y = j*TAU/10
			shape(self,base+dir*2.06+Vector3.UP*(top-2.7),Vector3(.26,1.42,.26),"152337")
		if absi(i)%2:
			shape(self,base+Vector3.UP*(top+2.55),Vector3(4.25,5.9,4.25),"1d3746",0)
			shape(self,base+Vector3.UP*(top+5.25),Vector3(.16,2.4,.16),"d29b53")
			shape(self,base+Vector3(-.86,top+5.87,0),Vector3(1.74,.81,.1),"9f4641").rotation.z = .13
	for side in [-1,1]:
		var base := Vector3(side*5,0,-36)
		for y in [0.42,3.8,7.88,9.12]:
			shape(self,base+Vector3.UP*y,Vector3(2.42,.45,2.42),"454256",.93)
		shape(self,base+Vector3.UP*10.83,Vector3(2.38,3.34,2.38),"234650",0)
		shape(self,base+Vector3.UP*4.8,Vector3(1.78,9,1.78),"515164",.91)
		shape(self,base+Vector3(0,6,1),Vector3(.84,3.4,.08),"115449")
		shape(self,base+Vector3(0,4.4,1.05),Vector3(.88,.16,.09),"ecb952")
		for j in 8:
			shape(self,base+Vector3(side*.61,j*.69+.345,.38),Vector3(1.3-j*.07,.67,2.2-j*.11),"646072")
		for j in 10:
			shape(self,Vector3(side*(4.8-.48*j),9.2+j*.43,-36),Vector3(.7,1.2,2.1),"363847").rotation.z = side*.73
	for y in [4.38,4.65,6.98,7.63]:
		var radius: float = 4.12-(y-4)*.54
		shape(self,Vector3(0,y,-36),Vector3(radius,.16,radius),"8c5422",1)
	shape(self,Vector3(0,3.6,-36),Vector3(.72,.86,.72),"925423","sphere")
	shape(self,Vector3(0,10,-34.85),Vector3(1.36,1.36,.21),"79fff1").rotation.z = PI/4

func west_front():
	# Keep the entire facade beyond the playable north boundary.
	var foot := Vector3(0,0,-45)
	shape(self,foot+Vector3.UP*5.2,Vector3(14,10.4,2),"354458")
	shape(self,foot+Vector3(0,2.4,1.08),Vector3(5,4.8,.22),"232032")
	for side in [-1,1]:
		for i in 7:
			shape(self,foot+Vector3(side*(.21+.34*i),2.27,1.25),Vector3(.32,4.55,.16),"493137")
		for height in [.49,1.58,3.8]:
			shape(self,foot+Vector3(side*1.35,height,1.4),Vector3(2.15,.12,.1),"b88a52")
		shape(self,foot+Vector3(side*2.83,2.28,1.23),Vector3(.74,4.56,1),"515164")
		for i in 8:
			var a := (i+.5)*PI/16
			shape(self,foot+Vector3(side*2.82*cos(a),4.56+2.82*sin(a),1.23),Vector3(.73,.53,1),"646072").rotation.z=side*a
		shape(self,foot+Vector3(side*5,5.9,1.22),Vector3(1.48,6.1,.19),"872f41")
		shape(self,foot+Vector3(side*5,3.34,1.36),Vector3(1.52,.23,.12),"d8a44e")
		shape(self,foot+Vector3(side*5,6.7,1.39),Vector3(.83,.83,.08),"e4b85c").rotation.z=PI/4
		for i in 6:
			shape(self,foot+Vector3(side*6.66,.86+i*1.7,1.3),Vector3(1.28,1.68,2.6-i*.26),"515164")
	for i in 11:
		shape(self,foot+Vector3(i*1.24-6.2,10.75,0),Vector3(.76,.88,2),"49576c")
	var center := foot+Vector3(0,4.64,1.31)
	for ring in [[5.1,"232032"],[4.41,"b28650"],[4.18,"79fff1"],[2.62,"185064"],[1.16,"ffcb78"]]:
		shape(self,center,Vector3(ring[0],.09,ring[0]),ring[1],1).rotation.x=PI/2
		center.z+=.08
	for i in 8:
		var ray := Vector3.UP.rotated(Vector3.BACK,i*PI/4)
		shape(self,center+ray*1.38,Vector3(.15,1.84,.12),"35262e").rotation.z=i*PI/4
