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
var materials := {}
var blockers: Array[Vector3] = []
var buildings: Array[AABB] = []
var rng := RandomNumberGenerator.new()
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
	match kind:
		"box":
			node.mesh = BoxMesh.new()
		"sphere":
			var ball := SphereMesh.new()
			ball.radial_segments = 10
			ball.rings = 5
			node.mesh = ball
		_:
			var column := CylinderMesh.new()
			column.radial_segments = 8
			column.top_radius = float(kind)*0.5
			column.height = 1
			node.mesh = column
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

func figure(pos, cloth, eyes) -> Node3D:
	var actor := Node3D.new()
	add_child(actor)
	actor.position = pos
	for side in [-1,1]:
		shape(actor,Vector3(side*0.15,0.36,0),Vector3(0.21,0.72,0.24),"231e2b").name = "Leg"+str(side)
		shape(actor,Vector3(side*0.36,1.02,0),Vector3(0.2,0.65,0.23),"373042").rotation.z = side*0.18
		shape(actor,Vector3(side*0.34,1.3,0),Vector3(0.37,0.2,0.43),"bd9256",0.6)
	shape(actor,Vector3(0,1.02,0),Vector3(0.55,0.72,0.4),"39465a",1.3)
	shape(actor,Vector3(0,0.83,0),Vector3(0.62,0.11,0.54),"b68b53",1)
	shape(actor,Vector3(0,0.81,0.25),Vector3(1,1.33,0.42),cloth,0.54).rotation.x = -0.22
	shape(actor,Vector3(0,1.63,0),Vector3(0.63,0.69,0.64),cloth,0.52)
	shape(actor,Vector3(0,1.58,-0.23),Vector3(0.4,0.39,0.22),"131622","sphere")
	shape(actor,Vector3(0,1.62,-0.345),Vector3(0.23,0.04,0.03),eyes)
	shape(actor,Vector3(0,1,0.51),Vector3(0.17,0.17,0.04),"ffcb78").rotation.z = PI/4
	return actor

func lamp(pos):
	lamps.append(pos)
	shape(self,pos+Vector3.UP*0.85,Vector3(0.16,1.7,0.16),"423133")
	shape(self,pos+Vector3.UP*1.8,Vector3(0.38,0.52,0.38),"ffcb78",1)
	shape(self,pos+Vector3.UP*2.15,Vector3(0.65,0.35,0.65),"252537",0)
	var light := OmniLight3D.new()
	add_child(light)
	light.position = pos+Vector3.UP*1.8
	light.light_color = Color("ffa051")
	light.light_energy = 3
	light.omni_range = 6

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
			shape(self,pos+Vector3(k,1.5,side*2.59),Vector3(2.18,0.14,0.16),"493137").rotation.z = signf(k)*0.88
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
	return result

func walkable(previous: Vector3, target: Vector3) -> Vector3:
	if previous.z< -70:
		return CRYPT+(target-CRYPT).clamp(Vector3(-7,0,-7),Vector3(7,0,7))
	target.x = clampf(target.x,-13,13)
	target.z = clampf(target.z,-39,118)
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
	return target

func batch():
	var groups := {}
	for node in get_children():
		if node is MeshInstance3D:
			var radius = node.mesh.top_radius if node.mesh is CylinderMesh else -1
			var key = [node.mesh.get_class(),radius,node.material_override,floori(node.position.z/20)]
			if not groups.has(key):
				groups[key] = []
			groups[key].append(node)
	for group in groups.values():
		if group.size()<3:
			continue
		var draw := MultiMeshInstance3D.new()
		var instances := MultiMesh.new()
		instances.transform_format = MultiMesh.TRANSFORM_3D
		instances.mesh = group[0].mesh
		instances.instance_count = group.size()
		draw.multimesh = instances
		draw.material_override = group[0].material_override
		add_child(draw)
		for i in group.size():
			instances.set_instance_transform(i,group[i].transform)
			group[i].free()

func _ready():
	rng.seed = 378
	var sky := WorldEnvironment.new()
	sky.environment = atmosphere
	atmosphere.background_mode = Environment.BG_COLOR
	atmosphere.background_color = Color("617586")
	atmosphere.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	atmosphere.ambient_light_color = Color("b4c6df")
	atmosphere.ambient_light_energy = 0.43
	atmosphere.fog_enabled = true
	atmosphere.fog_light_color = atmosphere.background_color
	atmosphere.fog_density = 0.016
	add_child(sky)
	var moon := DirectionalLight3D.new()
	moon.rotation_degrees = Vector3(-47,-38,0)
	moon.light_color = Color("b7ceff")
	moon.light_energy = 0.55
	moon.shadow_enabled = true
	moon.directional_shadow_max_distance = 36
	add_child(moon)
	shape(self,Vector3(0,-0.61,-25),Vector3(130,1.2,100),"324347")
	shape(self,Vector3(0,-0.61,86),Vector3(130,1.2,96),"384347")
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
		ALBEDO=mix(vec3(.09,.26,.33),vec3(.55,.86,.84),edge+.18*smoothstep(1.5,2.,wave));
	}"""
	river.material_override = water
	for i in 28:
		shape(self,Vector3(0,-0.08,24.75+i*0.5),Vector3(4.8,0.18,0.48),"664638" if i%2 else "795641")
	for z in range(-39,24):
		for x in range(-2,3):
			shape(self,Vector3(x+sin(z*0.2),0,z),Vector3(0.96,0.05,0.97),["655e5b","665d59","554f51"].pick_random()).rotation.y = rng.randf_range(-0.06,0.06)
	for side in [-1,1]:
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
			shape(self,Vector3(side*26,3,j*7-46),Vector3(24,rng.randf_range(19,46),20),"323947",0)
		for j in 100:
			var p := Vector3(side*rng.randf_range(4,21),0,rng.randf_range(-49,67))
			if p.z>19 and p.z<62 or p.z< -21 and absf(p.x)<12 or p.z>0 and absf(p.x)<11:
				continue
			blockers.append(Vector3(p.x,0.67,p.z))
			shape(self,p+Vector3.UP*2,Vector3(0.55,4,0.55),"342730",0.6)
			for k in 3:
				shape(self,p+Vector3.UP*(3+1.4*k),Vector3(3.9-k,4,3.9-k),"173338",0)
		for i in 80:
			var bank := Vector3(side*rng.randf_range(3,19),0,[25,38][i%2]+rng.randf_range(-0.5,0.5))
			shape(self,bank,Vector3.ONE*rng.randf_range(0.3,1.4),"50525b","sphere")
	shape(self,Vector3(0,7,-36),Vector3(0.35,9,0.35),"52403a")
	shape(self,Vector3(0,6,-36),Vector3(4,4,4),"b78040",0.45)
	shape(self,Vector3(0,4,-36),Vector3(4.4,0.24,4.4),"ffcb78",1)
	for p in BEACONS:
		shape(self,p+Vector3.UP*0.5,Vector3(1.2,1,1.2),"494453",0.7)
		shape(self,p+Vector3.UP,Vector3(1,0.34,1),"aa7649",1.5)
	hamlet()
	batch()
	mira = figure(MIRA,"32696c","ffcb78")
	mira.rotation.y = PI
	ivo = figure(PORT,"836444","ffcb78")
	guide = figure(GUIDE,"36747a","79fff1")
	add_child(lights)
	for i in 14:
		shape(lights,ABBEY.lerp(GUIDE,i/14.0)+Vector3.UP*0.3,Vector3.ONE*0.13,"79fff1","sphere")
	for actor in [mira,ivo,guide]:
		shape(actor,Vector3.UP*2.45,Vector3(0.24,0.24,0.24),"ffcb78").rotation.z = PI/4
	for p in BEACONS:
		fires.append(shape(self,p+Vector3.UP*1.6,Vector3(0.76,1,0.76),"79fff1",0))
	for p in CHESTS:
		var chest := shape(self,p+Vector3.UP*0.4,Vector3(1.15,0.8,0.85),"966142")
		shape(chest,Vector3.UP*0.4,Vector3(1.04,0.1,1.04),"ffcb78")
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
			shape(self,pos,Vector3(0.93,0.05,0.94),"52505a").rotation.y = rng.randf_range(-0.15,0.15)
	for side in [-1,1]:
		for z in [67,74,85,96,107,114]:
			lamp(Vector3(side*3,0,z))
		for z in range(68,133,4):
			shape(self,Vector3(side*23,4,z),Vector3(18,rng.randf_range(24,44),18),"303146",0)
		for i in 44:
			var pos := Vector3(side*rng.randf_range(14.5,20),0,rng.randf_range(62,122))
			shape(self,pos+Vector3.UP*3,Vector3(0.6,6,0.6),"342834",0.4)
			for k in 3:
				shape(self,pos+Vector3.UP*(4+k*1.7),Vector3(4-k,5,4-k),"1c3339",0)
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
	for i in range(-4,5):
		shape(self,Vector3(i*5,4,129),Vector3(15,28,17),"303146",0)
