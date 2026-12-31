extends Node3D

# Ivo's cart: two tall wheels, a bench for the driver and one for whoever
# travels, straw and sacks behind. The origin is on the ground under the axle.
const Look = preload("res://champion.gd")
const Steed = preload("res://steed.gd")
const WHEEL := .72
# Where the horse stands in the shafts, and where the traveller sits.
const TEAM := 3.
const SEAT := Vector3(.32,1.47,.12)
static var paints := {}
var body := Node3D.new()
var wheels := []
var horse
var driver: Node3D
var creak := 0.
var roll := 0.
var clock := 0.

# Wood, straw and cloth share one material and differ by the colour of their
# corners. Only the iron shines on its own.
const TINTS := {"wood":"a08468","dark":"6e5646","iron":"4c4a50","straw":"d8b064","sack":"b09a78","bone":"d6cdb8","coral":"a4564e"}

static func paint(iron: bool) -> StandardMaterial3D:
	if not paints.has(iron):
		var m := StandardMaterial3D.new()
		m.albedo_texture = load("res://assets/characters/staff_color.webp")
		m.uv1_triplanar = true
		m.uv1_scale = Vector3.ONE*(.2 if iron else .9)
		m.vertex_color_use_as_albedo = true
		m.vertex_color_is_srgb = true
		m.roughness = .45 if iron else .85
		m.metallic = .5 if iron else 0.
		paints[iron] = m
	return paints[iron]

static func plain() -> StandardMaterial3D:
	if not paints.has("pale"):
		var m := StandardMaterial3D.new()
		m.vertex_color_use_as_albedo = true
		m.vertex_color_is_srgb = true
		m.albedo_color = Color(.54,.52,.5)
		m.roughness = 1.
		paints["pale"] = m
	return paints["pale"]

# Wood of floors, hulls and stalls: art/boards.py, laid along each board.
static func timber() -> StandardMaterial3D:
	if not paints.has("wood"):
		var m := StandardMaterial3D.new()
		m.albedo_texture = load("res://assets/materials/boards.webp")
		m.vertex_color_use_as_albedo = true
		m.vertex_color_is_srgb = true
		m.roughness = .85
		paints["wood"] = m
	return paints["wood"]

# Pieces of one material become one mesh, so the whole cart costs a few draws.
class Joiner:
	var sets := {}
	# Straw and cloth in their own pale colour instead of dark grain.
	var soft := false
	func add(tint: String,mesh: Mesh,at: Transform3D):
		if not sets.has(tint):
			var tool := SurfaceTool.new()
			tool.begin(Mesh.PRIMITIVE_TRIANGLES)
			sets[tint] = tool
		sets[tint].append_from(board(tint,mesh,at.origin) if soft and tint in ["wood","dark"] else mesh,0,at)
	# A piece of wood with the grain along its length. No two boards of a floor
	# or a hull are of the same age, nor cut from the same place.
	func board(tint: String,mesh: Mesh,o: Vector3) -> ArrayMesh:
		var pieces: Array = mesh.surface_get_arrays(0)
		var points: PackedVector3Array = pieces[Mesh.ARRAY_VERTEX]
		var ways: PackedVector3Array = pieces[Mesh.ARRAY_NORMAL]
		var by_chance := fposmod(sin(o.x*12.99+o.y*7.23+o.z*4.14)*437.5,1.)
		var size := mesh.get_aabb().size
		var l := size.max_axis_index()
		var a := (l+1)%3
		var b := (l+2)%3
		var places := PackedVector2Array()
		places.resize(points.size())
		for i in points.size():
			var p := points[i]
			places[i] = Vector2((p[b] if absf(ways[i][a])>absf(ways[i][b]) else p[a])*.8+by_chance*7.3,p[l]*.32+by_chance*3.1)
		var colours := PackedColorArray()
		colours.resize(points.size())
		colours.fill(Color(TINTS[tint])*(.8+.2*by_chance))
		pieces[Mesh.ARRAY_TEX_UV] = places
		pieces[Mesh.ARRAY_COLOR] = colours
		pieces[Mesh.ARRAY_TANGENT] = null
		var whole := ArrayMesh.new()
		whole.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,pieces)
		return whole
	func box(tint: String,at: Vector3,size: Vector3,turn:=Vector3.ZERO):
		var mesh := BoxMesh.new()
		mesh.size = size
		add(tint,mesh,Transform3D(Basis.from_euler(turn),at))
	# A round bar between two points.
	func bar(tint: String,a: Vector3,b: Vector3,r: float,s:=-1.,sides:=7):
		var mesh := CylinderMesh.new()
		mesh.bottom_radius = r
		mesh.top_radius = r if s<0. else s
		mesh.height = a.distance_to(b)
		mesh.radial_segments = sides
		mesh.rings = 0
		add(tint,mesh,Transform3D(Basis(Quaternion(Vector3.UP,(b-a).normalized())),(a+b)*.5))
	func blob(tint: String,at: Vector3,size: Vector3,turn:=0.):
		var mesh := SphereMesh.new()
		mesh.radial_segments = 10
		mesh.rings = 6
		add(tint,mesh,Transform3D(Basis(Vector3.UP,turn)*Basis.from_scale(size),at))
	func finish(parent: Node3D):
		var whole := {}
		for tint in sets:
			var pieces: Array = sets[tint].commit_to_arrays()
			var colours := PackedColorArray()
			colours.resize(pieces[Mesh.ARRAY_VERTEX].size())
			colours.fill(Color(TINTS[tint]))
			if not soft or not tint in ["wood","dark"]:
				pieces[Mesh.ARRAY_COLOR] = colours
			var part := ArrayMesh.new()
			part.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,pieces)
			var iron = tint=="iron"
			if soft and tint in ["straw","sack","bone","coral"]:
				iron = "pale"
			elif soft and not iron:
				iron = "wood"
			if not whole.has(iron):
				whole[iron] = SurfaceTool.new()
				whole[iron].begin(Mesh.PRIMITIVE_TRIANGLES)
			whole[iron].append_from(part,0,Transform3D.IDENTITY)
		for iron in whole:
			var node := MeshInstance3D.new()
			node.mesh = whole[iron].commit()
			node.material_override = load("res://cart.gd").plain() if str(iron)=="pale" else load("res://cart.gd").timber() if str(iron)=="wood" else load("res://cart.gd").paint(iron)
			node.visibility_range_end = 70.
			if iron is bool and iron:
				node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			parent.add_child(node)

func build(land):
	land.add_child(self)
	add_child(body)
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	var j := Joiner.new()
	# Bed of planks on two long beams and the axle.
	for i in 8:
		j.box("wood" if i%3 else "dark",Vector3(-.595+i*.17,.95+rng.randf()*.012,.0),Vector3(.16,.05,2.5+rng.randf_range(-.05,.05)))
	for s in [-1,1]:
		j.box("dark",Vector3(s*.42,.87,0),Vector3(.11,.13,2.6))
		# Leaning sides, three boards between the posts.
		for k in 3:
			j.box("wood" if k!=1 else "dark",Vector3(s*(.71+k*.045),1.07+k*.19,.05),Vector3(.045,.165,2.44+rng.randf_range(-.04,.04)),Vector3(0,0,-s*.23))
		for z in [-1.1,-.28,.5,1.2]:
			j.box("dark",Vector3(s*.79,1.24,z),Vector3(.075,.66,.085),Vector3(0,0,-s*.23))
			j.blob("iron",Vector3(s*.82,1.45,z),Vector3(.045,.045,.045))
		j.bar("dark",Vector3(s*.86,1.58,-1.2),Vector3(s*.86,1.58,1.3),.036)
		# Shafts, bending out around the horse.
		var way := [Vector3(s*.42,.9,-1.2),Vector3(s*.53,1.,-1.9),Vector3(s*.5,1.12,-2.9),Vector3(s*.42,1.17,-3.6)]
		for i in 3:
			j.bar("dark",way[i],way[i+1],.044-.006*i,.038-.006*i)
		j.bar("iron",way[3],way[3]+Vector3(0,.01,-.07),.034)
		j.box("wood",Vector3(s*.6,.62,-1.18),Vector3(.2,.04,.24))
		j.bar("iron",Vector3(s*.6,.62,-1.18),Vector3(s*.6,.93,-1.12),.014)
	j.bar("dark",Vector3(-.86,WHEEL,0),Vector3(.86,WHEEL,0),.062)
	j.bar("dark",Vector3(-.55,.96,-1.27),Vector3(.55,.96,-1.27),.05)
	# Foot board, tail board, the two benches with their backs.
	j.box("wood",Vector3(0,1.16,-1.3),Vector3(1.36,.42,.05),Vector3(.24,0,0))
	j.box("wood",Vector3(0,1.17,1.28),Vector3(1.4,.44,.05),Vector3(-.16,0,0))
	for z in [-.72,.14]:
		j.box("wood",Vector3(0,1.36,z),Vector3(1.5,.06,.36))
		j.box("dark",Vector3(0,1.72,z+.22),Vector3(1.46,.17,.04),Vector3(.16,0,0))
		for s in [-1,1]:
			j.box("dark",Vector3(s*.55,1.15,z),Vector3(.07,.38,.3))
			j.box("dark",Vector3(s*.62,1.56,z+.2),Vector3(.05,.42,.05),Vector3(.16,0,0))
	j.box("sack",Vector3(.33,1.41,.13),Vector3(.62,.06,.38))
	# The load.
	for i in 9:
		j.blob("straw",Vector3(rng.randf_range(-.5,.5),1.05+rng.randf()*.1,rng.randf_range(.55,1.12)),Vector3(.5,.26,.4),rng.randf()*3.)
	for i in 46:
		var at := Vector3(rng.randf_range(-.66,.66),1.17+rng.randf()*.1,rng.randf_range(.45,1.22))
		j.box("straw",at,Vector3(.014,.012,rng.randf_range(.18,.38)),Vector3(rng.randf_range(-.6,.5),rng.randf()*TAU,0))
	for spec in [[Vector3(-.38,1.3,.72),.2],[Vector3(.05,1.28,1.),1.3],[Vector3(-.3,1.27,1.08),2.4]]:
		j.blob("sack",spec[0],Vector3(.42,.36,.34),spec[1])
		j.bar("sack",spec[0]+Vector3(0,.13,0),spec[0]+Vector3(.02,.25,.02),.035,.07)
	j.bar("dark",Vector3(.46,.98,.86),Vector3(.46,1.46,.86),.17,.15,12)
	for y in [1.08,1.36]:
		j.bar("iron",Vector3(.46,y,.86),Vector3(.46,y+.04,.86),.178,.178,12)
	# Lantern on its pole, on the left of the driver.
	j.bar("dark",Vector3(-.78,1.2,-1.16),Vector3(-.84,2.5,-1.2),.026)
	j.bar("dark",Vector3(-.84,2.46,-1.2),Vector3(-.84,2.46,-1.62),.018)
	j.bar("iron",Vector3(-.84,2.17,-1.58),Vector3(-.84,2.21,-1.58),.075,.075,8)
	j.bar("iron",Vector3(-.84,2.38,-1.58),Vector3(-.84,2.46,-1.58),.085,.02,8)
	for i in 4:
		var side := Vector3(.06,0,0).rotated(Vector3.UP,i*PI/2.)
		j.bar("iron",Vector3(-.84,2.19,-1.58)+side,Vector3(-.84,2.4,-1.58)+side,.008,-1.,4)
	j.finish(body)
	preload("res://passage.gd").light(body,Vector3(-.84,2.28,-1.58),Vector2(.42,.5),Color("ffb45a"),false)
	var fire := OmniLight3D.new()
	body.add_child(fire)
	fire.position = Vector3(-.84,2.25,-1.7)
	fire.light_color = Color("ff9a48")
	fire.light_energy = 1.9
	fire.omni_range = 6.5
	for s in [-1,1]:
		var hub := Node3D.new()
		add_child(hub)
		hub.position = Vector3(s*.97,WHEEL,0)
		var w := Joiner.new()
		w.bar("dark",Vector3(-.13,0,0),Vector3(.13,0,0),.105,.09,10)
		w.bar("iron",Vector3(s*.12,0,0),Vector3(s*.16,0,0),.06,.05,8)
		for i in 12:
			var a := i*TAU/12.
			var out := Vector3(0,cos(a),sin(a))
			w.bar("wood",out*.08,out*(WHEEL-.07),.027,.021,5)
			w.box("dark",out.rotated(Vector3.RIGHT,TAU/24.)*(WHEEL-.055),Vector3(.075,.085,.37),Vector3(a+TAU/24.,0,0))
			w.box("iron",out.rotated(Vector3.RIGHT,TAU/24.)*(WHEEL-.007),Vector3(.082,.014,.385),Vector3(a+TAU/24.,0,0))
		w.finish(hub)
		wheels.append(hub)
	horse = Steed.new()
	add_child(horse)
	horse.build(true)
	horse.position = Vector3(0,0,-TEAM)
	driver = Node3D.new()
	body.add_child(driver)
	driver.position = Vector3(-.3,0,-.7)
	var look = Look.attach(driver,"ferry",Color(1.05,.9,.72),"",Color("5a4a3c"))
	look.set_meta("seat",{"kind":"drive","lift":1.46})
	driver.set_meta("look",look)
	return self

# moved is the way covered since the last frame, steer the turn per second.
func pose(dt: float,moved: float,steer: float):
	clock += dt
	horse.pose(dt,moved,steer)
	roll = fmod(roll-moved/WHEEL,TAU)
	for hub in wheels:
		hub.rotation.x = roll
	var speed := moved/maxf(dt,.001)
	var shake := clampf(speed/9.,0.,1.)
	body.position.y = shake*.014*sin(clock*17.)
	body.rotation = Vector3(shake*.009*sin(clock*7.3),0,shake*.012*sin(clock*5.1))
	driver.get_meta("look").sit(dt,driver.get_meta("look").get_meta("seat"))
	creak -= moved
	if creak<0. and moved>0. and is_inside_tree():
		creak = randf_range(5.,9.)
		preload("res://foley.gd").at(get_parent(),global_position,"open",-19.,randf_range(1.2,1.6))

# Where the traveller sits, in the world.
func bench() -> Vector3:
	return body.global_transform*Vector3(SEAT.x,0,SEAT.z)
