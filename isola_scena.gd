extends RefCounted

# What the island of the Six is made of. Stone and timber go through the
# land's own sectors; the rest hangs from one node shown only on the island.
const Look = preload("res://champion.gd")
const Emblem = preload("res://emblem.gd")
const C := Vector3(0,0,-1250)
const RING := Vector3(0,0,-3)
const REACH := 6.6
const PIER := Vector3(0,0,30.5)
const NIVES := Vector3(-3.6,0,21.6)
const HUT := Vector3(-8.6,0,19.5)
const GRAVE := Vector3(0,0,-22.4)
const BELLS := [Vector3(-14.5,0,5.),Vector3(14.6,0,3.),Vector3(-11.5,0,-16.5)]
# Signs of the six, cut into their stones.
const SIGNS := ["skull","fencing","knife","tree","cross-celtic","water"]
const TINTS := ["8f7bff","6fc8ff","b06bff","8fe06a","ffd98a","ff4a5e"]
# A weapon of each master, planted by the stone.
const ARMS := ["Axe","Scimitar","Thorn","Astral","Mace","Hammer"]
# The paint of the far shore, see open_up in approdo.gd.
var shore_paint := ShaderMaterial.new()
var stage: Node3D
var stones := []
var marks := []
var rays := []
var bells := []
var ferry: Node3D
var flames := []
# Boulders where new ground comes up later (isola_vita.gd), and what it
# borrows from here.
var rim: Node3D
var rocks := []
var lent := {}

static func shore(a: float) -> float:
	var s := Vector2(sin(a)/21.5,cos(a)/27.5)
	return (1./s.length())*(1.+.055*sin(a*3.+1.)+.04*sin(a*5.+.4)+.02*sin(a*11.))

static func seat(i: int) -> Vector3:
	var a := PI/6.+TAU*i/6.
	return RING+Vector3(sin(a),0,cos(a))*REACH

func build(land):
	var rng := RandomNumberGenerator.new()
	rng.seed = 606
	# The pier.
	for i in 13:
		land.shape(land,C+Vector3(rng.randf_range(-.05,.05),-.06+rng.randf()*.03,25.2+i*.62),Vector3(2.7+rng.randf_range(-.2,.2),.1,.56),"64504a" if i%3 else "493137").rotation.y = rng.randf_range(-.04,.04)
	for i in 5:
		for side in [-1,1]:
			var post = land.shape(land,C+Vector3(side*1.42,-.1+.1*rng.randf(),25.4+i*1.85),Vector3(.2,1.5+.5*rng.randf(),.2),"392b30",.86)
			post.rotation.z = rng.randf_range(-.06,.06)
	for at in [Vector3(-1.9,0,24.6),Vector3(1.75,0,14.),Vector3(-2.4,0,6.6),Vector3(2.6,0,-12.4)]:
		land.lamp(C+at)
	hut(land,C+HUT)
	# The gallows frames of the three bells that came up with the island.
	for i in 3:
		var at: Vector3 = C+BELLS[i]
		land.blockers.append(Vector3(at.x,.75,at.z))
		for side in [-1,1]:
			land.shape(land,at+Vector3(side*1.05,1.35,0),Vector3(.24,2.9,.24),"392b30").rotation.z = side*.07
			land.shape(land,at+Vector3(side*.72,2.35,0),Vector3(.14,1.,.14),"422f30").rotation.z = side*.8
			land.shape(land,at+Vector3(side*1.12,.12,0),Vector3(.7,.3,1.3),"515164").rotation.y = rng.randf_range(-.2,.2)
		land.shape(land,at+Vector3.UP*2.78,Vector3(2.7,.26,.3),"422f30").rotation.z = .03*(i-1)
	# Slabs around the circle and the kerb of the seventh grave.
	for i in 30:
		var a := TAU*i/30.
		if rng.randf()<.2:
			continue
		var slab = land.shape(land,C+RING+Vector3(sin(a),0,cos(a))*(REACH+1.7+rng.randf_range(-.15,.15))+Vector3.UP*.02,Vector3(1.35,.2,.62),["515164","454256","5a5868"][i%3])
		slab.rotation = Vector3(rng.randf_range(-.06,.06),a,0)
	land.shape(land,C+RING+Vector3.UP*.015,Vector3(3.1,.07,3.1),"5a5868",1)
	land.shape(land,C+RING+Vector3.UP*.035,Vector3(2.5,.07,2.5),"454256",1)
	for side in [-1,1]:
		land.shape(land,C+GRAVE+Vector3(side*.74,.1,0),Vector3(.3,.34,2.7),"515164")
		land.shape(land,C+GRAVE+Vector3(0,.1,side*1.3),Vector3(1.75,.34,.3),"515164")
		var heap = land.shape(land,C+GRAVE+Vector3(side*1.75,.0,.2),Vector3(1.5,.85,2.6),"2f2a2c","sphere")
		heap.rotation.y = side*.2
	land.shape(land,C+GRAVE+Vector3(0,.03,0),Vector3(1.2,.03,2.4),"14333c")
	# Boulders where the ground meets the water.
	for i in 54:
		var a := TAU*i/54.+rng.randf_range(-.05,.05)
		if absf(angle_difference(a,0.))<.16:
			continue
		var r := shore(a)+rng.randf_range(.1,1.8)
		var size := rng.randf_range(.5,1.9)
		var at := Vector3(sin(a)*r,-.25,cos(a)*r)
		var turn := rng.randf()*TAU
		if absf(at.x)>12. and absf(at.z+4.)<10. or absf(at.x)<8. and at.z<0.:
			rocks.append([at,Vector3(size*1.3,size*.9,size),turn])
		else:
			land.shape(land,C+at,Vector3(size*1.3,size*.9,size),"50525b","stone").rotation.y = turn

func hut(land,at: Vector3):
	land.blockers.append(Vector3(at.x,2.5,at.z))
	for x in [-1.5,1.5]:
		for z in [-1.6,1.6]:
			land.shape(land,at+Vector3(x,1.1,z),Vector3(.2,2.2,.2),"392b30")
	for i in 7:
		for side in [-1,1]:
			land.shape(land,at+Vector3(0,.16+i*.3,side*1.6),Vector3(3.,.26,.12),"64504a" if i%2 else "493137").rotation.z = .02*sin(i*3.)
		land.shape(land,at+Vector3(-1.5,.16+i*.3,0),Vector3(.12,.26,3.1),"493137" if i%2 else "64504a")
	for z in [-1.05,1.05]:
		land.shape(land,at+Vector3(1.5,1.1,z),Vector3(.12,2.1,1.),"64504a")
	land.shape(land,at+Vector3(1.42,1.,0),Vector3(.06,1.9,1.05),"ffcb78")
	for side in [-1,1]:
		land.shape(land,at+Vector3(side*.92,2.7,0),Vector3(2.25,.16,3.9),"282939").rotation.z = -side*.66
		for i in 6:
			land.shape(land,at+Vector3(side*(.25+i*.29),3.26-i*.225,0),Vector3(.34,.07,3.96),"393748" if i%2 else "3f394a").rotation.z = -side*.66
	land.shape(land,at+Vector3(0,2.6,1.55),Vector3(1.5,.9,.1),"493137")
	land.shape(land,at+Vector3(-.7,3.3,-.8),Vector3(.5,1.4,.5),"544850")

func ground() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sides := 96
	var rows := [0.,.2,.4,.6,.8,.93,1.,1.05,1.1,1.17,1.26]
	var drop := [0.,0.,0.,0.,0.,0.,-.03,-.14,-.34,-.8,-1.7]
	for j in rows.size():
		for i in sides+1:
			var a := TAU*i/sides
			var r: float = shore(a)*rows[j]
			var steep: float = 0. if j<6 else [.12,.28,.36,.42,.45][mini(4,j-6)]
			st.set_normal((Vector3.UP+Vector3(sin(a),0,cos(a))*steep).normalized())
			st.add_vertex(Vector3(sin(a)*r,drop[j],cos(a)*r))
	for j in rows.size()-1:
		for i in sides:
			var q := j*(sides+1)+i
			for k in [q,q+1,q+sides+1,q+1,q+sides+2,q+sides+1]:
				st.add_index(k)
	return st.commit()

# A menhir: rough sides, broken top, a flat face towards the circle.
static func menhir(seed_value: int) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = 900+seed_value
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var rings := []
	var tall := rng.randf_range(3.3,4.2)
	for j in 8:
		var t := j/7.
		var wide := lerpf(.98,.66,t*t)*(1. if j<7 else .8)
		var deep := lerpf(.46,.30,t)
		var ring := []
		for i in 10:
			var a := TAU*i/10.
			# A squared oval, flat in front.
			var x := signf(sin(a))*pow(absf(sin(a)),.6)*wide
			var z := signf(cos(a))*pow(absf(cos(a)),.6)*deep
			if z<-.0:
				z *= .86
			else:
				z += rng.randf_range(-.08,.10)
			ring.append(Vector3(x+rng.randf_range(-.06,.06),t*tall-.35+(rng.randf_range(-.3,.25) if j==7 else rng.randf_range(-.07,.07)),z))
		rings.append(ring)
	for j in 7:
		for i in 10:
			var k := (i+1)%10
			for p in [rings[j][i],rings[j+1][i],rings[j][k],rings[j][k],rings[j+1][i],rings[j+1][k]]:
				st.add_vertex(p)
	var top := Vector3.ZERO
	for p in rings[7]:
		top += p*.1
	for i in 10:
		for p in [rings[7][i],top+Vector3.UP*.06,rings[7][(i+1)%10]]:
			st.add_vertex(p)
	st.generate_normals()
	return st.commit()

# An open boat, planks bent around seven ribs.
static func hull() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var grid := []
	for j in 13:
		var t := j/12.*2.-1.
		var wide := .78*pow(1.-pow(absf(t),2.6),.62)
		var row := []
		for i in 9:
			var a := (i/8.-.5)*PI*.94
			row.append(Vector3(sin(a)*wide,.62+.36*t*t-cos(a)*(.62-.12*t*t),t*2.35))
		grid.append(row)
	for face in [1,-1]:
		for j in 12:
			for i in 8:
				var quad := [grid[j][i],grid[j][i+1],grid[j+1][i],grid[j][i+1],grid[j+1][i+1],grid[j+1][i]]
				if face<0:
					quad.reverse()
				for p: Vector3 in quad:
					st.set_uv(Vector2(p.z*.5,p.y*2.+p.x))
					if face<0:
						# Boards on the bottom, so the water stays outside.
						p = p*.955+Vector3(0,.035,0)
						p.y = maxf(p.y,.21)
					st.add_vertex(p)
	st.generate_normals()
	# The boxes below carry an index: without one the planks would be lost.
	st.index()
	for z in [-1.25,.1,1.3]:
		var box := BoxMesh.new()
		box.size = Vector3(1.38-.22*absf(z),.05,.3)
		st.append_from(box,0,Transform3D(Basis.IDENTITY,Vector3(0,.5,z)))
	for z in [-2.32,2.32]:
		var stem := BoxMesh.new()
		stem.size = Vector3(.1,1.15,.12)
		st.append_from(stem,0,Transform3D(Basis(Vector3.RIGHT,signf(z)*.22),Vector3(0,.78,z)))
	return st.commit()

static func timber() -> StandardMaterial3D:
	var wood := StandardMaterial3D.new()
	wood.albedo_texture = preload("res://assets/characters/staff_color.webp")
	wood.uv1_triplanar = true
	wood.uv1_scale = Vector3(.6,.6,.6)
	wood.albedo_color = Color("6a5a54")
	wood.roughness = .6
	return wood

func boat(parent: Node3D,at: Vector3,turn: Vector3,lit:=true) -> Node3D:
	var root := Node3D.new()
	parent.add_child(root)
	root.position = at
	root.rotation = turn
	var mesh := MeshInstance3D.new()
	mesh.mesh = hull()
	mesh.material_override = timber()
	mesh.visibility_range_end = 60.
	root.add_child(mesh)
	if lit:
		preload("res://passage.gd").light(root,Vector3(0,1.95,-2.5),Vector2(.75,.95),Color("79e8ff"),false)
		var pole := MeshInstance3D.new()
		var shaft := CylinderMesh.new()
		shaft.top_radius = .025
		shaft.bottom_radius = .035
		shaft.height = 1.2
		shaft.radial_segments = 6
		pole.mesh = shaft
		pole.position = Vector3(0,1.3,-2.42)
		pole.material_override = mesh.material_override
		root.add_child(pole)
	return root

# Runs once the grain exists. Everything here hides with the stage.
func plant(land,wilds,grain: Texture2D,road):
	stage = Node3D.new()
	stage.name = "IsleStage"
	land.add_child(stage)
	stage.position = C
	stage.visible = false
	var earth := MeshInstance3D.new()
	earth.mesh = ground()
	var soil := ShaderMaterial.new()
	soil.shader = preload("res://isle.gdshader")
	soil.set_shader_parameter("grain",grain)
	soil.set_shader_parameter("heart",C)
	land.scenery.dress(soil)
	earth.material_override = soil
	earth.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.add_child(earth)
	var lake := MeshInstance3D.new()
	var sheet := PlaneMesh.new()
	sheet.size = Vector2(420,420)
	lake.mesh = sheet
	var water := ShaderMaterial.new()
	water.shader = preload("res://lake.gdshader")
	water.set_shader_parameter("grain",grain)
	water.set_shader_parameter("heart",C)
	lake.material_override = water
	lake.position.y = -.3
	lake.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.add_child(lake)
	land.mirror.add(lake,water,func(x,z): return Vector2((x-C.x)*1.28,z-C.z).length()>30.)
	rim = Node3D.new()
	stage.add_child(rim)
	for one in rocks:
		land.shape(rim,one[0],one[1],"50525b","stone").rotation.y = one[2]
	land.scenery.settle(rim,false)
	lent.soil = soil
	circle(land,grain)
	gongs()
	ferry = boat(stage,Vector3(2.35,-.42,30.6),Vector3(0,.12,.03))
	boat(stage,Vector3(-19.2,-.35,-9.),Vector3(.1,.9,.5),false)
	boat(stage,Vector3(18.8,-.2,13.),Vector3(-.2,2.2,-.42),false)
	boat(stage,Vector3(9.4,-.5,-27.2),Vector3(.24,1.9,.16),false)
	thicket(land,wilds,road)
	ridge(grain)
	bank(land,grain)

func circle(land,grain):
	for i in 6:
		var at := seat(i)
		var root := Node3D.new()
		stage.add_child(root)
		root.position = at
		root.look_at_from_position(stage.global_position+at,stage.global_position+RING)
		land.blockers.append(Vector3(C.x+at.x,1.,C.z+at.z))
		var stone := MeshInstance3D.new()
		stone.mesh = menhir(i)
		var rock := StandardMaterial3D.new()
		rock.albedo_color = Color("6c7078")
		rock.roughness = .85
		rock.uv1_triplanar = true
		rock.uv1_scale = Vector3(.7,.7,.7)
		rock.albedo_texture = grain
		rock.normal_enabled = false
		stone.material_override = rock
		root.add_child(stone)
		stones.append(rock)
		var icon := MeshInstance3D.new()
		var quad := QuadMesh.new()
		quad.size = Vector2.ONE*1.15
		icon.mesh = quad
		var carve := ShaderMaterial.new()
		carve.shader = preload("res://carve.gdshader")
		var cell: Rect2 = Emblem.piece(SIGNS[i])
		var whole := Vector2(Emblem.SHEET.get_size())
		carve.set_shader_parameter("sheet",Emblem.SHEET)
		carve.set_shader_parameter("grain",grain)
		carve.set_shader_parameter("cell",Vector4(cell.position.x/whole.x,cell.position.y/whole.y,cell.size.x/whole.x,cell.size.y/whole.y))
		icon.material_override = carve
		icon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		icon.position = Vector3(0,1.75,-.52)
		icon.rotation.y = PI
		root.add_child(icon)
		marks.append(carve)
		var ray = preload("res://passage.gd").light(root,Vector3(0,3.9,0),Vector2(3.2,8.4),Color(TINTS[i]),true)
		ray.hide()
		rays.append(ray)
		var steel: Mesh = Look.model(ARMS[i])
		if steel:
			var arm := MeshInstance3D.new()
			arm.mesh = steel
			root.add_child(arm)
			var box := steel.get_aabb()
			# Point down, beside the stone.
			arm.rotation = Vector3(PI+.12,.5,.1)
			arm.position = Vector3(1.35,box.end.y*1.1-.22,-.5)
			arm.scale = Vector3.ONE*1.1

func gongs():
	var smith = preload("res://wanderer.gd").new()
	smith.surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	smith.loft([[0.,.52,.52,0,0,"2a3a34"],[.01,.58,.58,0,0,"4d7a68"],[.08,.55,.55,0,0,"5a4a34"],[.2,.46,.46,0,0,"3f5c50"],
		[.5,.37,.37,0,0,"55483a"],[.74,.33,.33,0,0,"456a5c"],[.86,.24,.24,0,0,"4d4436"],[.92,.08,.08,0,0,"3a3228"],[.93,.01,.01,0,0,"3a3228"]])
	var first = smith.finish(stage,"LakeBell",Vector3.ZERO)
	var bronze := StandardMaterial3D.new()
	bronze.vertex_color_use_as_albedo = true
	bronze.metallic = .55
	bronze.roughness = .5
	bronze.albedo_color = Color(1.5,1.5,1.45)
	for i in 3:
		var pivot := Node3D.new()
		stage.add_child(pivot)
		pivot.position = BELLS[i]+Vector3.UP*2.65
		var bell := MeshInstance3D.new()
		bell.mesh = first.mesh
		bell.material_override = bronze
		bell.position.y = -1.12
		pivot.add_child(bell)
		var flame = preload("res://passage.gd").light(pivot,Vector3(0,-1.5,0),Vector2(1.,1.3),Color("79e8ff"),false)
		flame.hide()
		flames.append(flame)
		bells.append(pivot)
	first.free()

func thicket(land,wilds,road):
	var rng := RandomNumberGenerator.new()
	rng.seed = 66
	var kinds := [road.snag(wilds,1),road.snag(wilds,2)]
	lent.snags = kinds
	lent.ash = road.ash
	var lots := [[],[]]
	for i in 90:
		var a := rng.randf()*TAU
		var r := shore(a)*sqrt(rng.randf_range(.35,1.05))
		var at := Vector3(sin(a)*r,-.1,cos(a)*r)
		if absf(at.x)<4.2 or at.distance_to(RING)<11.5 or at.distance_to(HUT)<4.6 or at.distance_to(GRAVE)<9. or BELLS.any(func(b): return at.distance_to(b)<5.2) or absf(at.z-20.)<6. and at.x<0. and at.x>-6.:
			continue
		var close := false
		for lot in lots:
			for t: Transform3D in lot:
				close = close or t.origin.distance_to(at)<3.1
		if close:
			continue
		var size := rng.randf_range(.72,1.25)
		lots[i%2].append(Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3.ONE*size),at))
		land.blockers.append(Vector3(C.x+at.x,.55*size,C.z+at.z))
	for k in 2:
		hang(land,wilds.batch(land,kinds[k],lots[k],80,true,0,road.ash))
	# Reeds stand in the shallows, thin grass on the moss.
	var straw: ShaderMaterial = land.wind.duplicate()
	straw.set_shader_parameter("ash",1.)
	lent.straw = straw
	var tufts := []
	for i in 620:
		var a := rng.randf()*TAU
		var t := rng.randf()
		var out := i%3==0
		var r := shore(a)*(rng.randf_range(.98,1.07) if out else sqrt(t)*.98)
		var at := Vector3(sin(a)*r,-.03 if not out else -.2,cos(a)*r)
		if absf(at.x)<1.9 and (at.z>3. or at.z<-9.) or at.distance_to(RING)<9. and not at.distance_to(RING)>8. or absf(at.x)<1.7 and at.z>22.:
			continue
		var size := rng.randf_range(1.5,2.6) if out else rng.randf_range(.6,1.4)
		tufts.append(Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3(size*.8,size,size*.8)),at))
	hang(land,wilds.batch(land,land.scenery.near_grass,tufts,46,false,0,straw))

func hang(land,node):
	if node:
		land.remove_child(node)
		stage.add_child(node)

# The far shore, seen through the mist.
func ridge(grain):
	var st := SurfaceTool.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	var crag := SurfaceTool.new()
	crag.create_from(preload("res://wilds.gd").new().peak_mesh(47),0)
	crag.index()
	var stone := crag.commit()
	for i in 19:
		var a := TAU*i/19.+rng.randf_range(-.1,.1)
		var far := rng.randf_range(105.,150.)
		var high := rng.randf_range(18.,46.)
		st.append_from(stone,0,Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled_local(Vector3(58,high,40)),Vector3(sin(a)*far,high*.3-4.,cos(a)*far)))
	var far_shore := MeshInstance3D.new()
	far_shore.mesh = st.commit()
	var veil := shore_paint
	veil.shader = preload("res://keep.gdshader")
	veil.set_shader_parameter("grain",grain)
	veil.set_shader_parameter("foot",Vector2(9.,-1.))
	veil.set_shader_parameter("breath",Vector3(.055,.078,.098))
	far_shore.material_override = veil
	far_shore.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.add_child(far_shore)

func bank(land,grain):
	var mist := ShaderMaterial.new()
	mist.shader = preload("res://valley_mist.gdshader")
	mist.set_shader_parameter("grain",grain)
	var quad := QuadMesh.new()
	quad.size = Vector2(16.,3.)
	var spots := []
	for i in 14:
		var a := TAU*i/14.
		var r := shore(a)*(1.02 if i%2 else .72)
		spots.append(Transform3D(Basis.IDENTITY,Vector3(sin(a)*r,.55,cos(a)*r)))
	hang(land,preload("res://wilds.gd").new().batch(land,quad,spots,0,false,0,mist))
