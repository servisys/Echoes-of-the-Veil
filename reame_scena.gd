extends "res://lande_scena.gd"

# What the newer lands have in common to look at: ground, grass, trees, rocks,
# far hills, mist, the signs, and the things an errand asks for. nevi_scena.gd
# and palude_scena.gd say what stands where. Points are given from the middle
# of the land; "steps" builds it a little at a time.
const Ground = preload("res://reame_terra.gd")
const LETTERS = preload("res://assets/fonts/alegreya-latin-700-normal.woff2")
var C := Vector3.ZERO
var T
var soil := ShaderMaterial.new()
var leaves: ShaderMaterial
var grain: Texture2D
var wilds
# By number of errand, one node for each of its points.
var things := {}
var grown := []

func spot(p: Vector2) -> Vector3:
	return terra.spot(p)

func wall(p: Vector2,radius: float):
	terra.block(Vector3(C.x+p.x,0,C.z+p.y),radius)

func wall_at(node: Node3D,at: Vector3,radius: float):
	var p: Vector3 = node.transform*at
	wall(Vector2(p.x-C.x,p.z-C.z),radius)

func fence(node: Node3D,a: Vector3,b: Vector3,radius: float):
	var n := maxi(1,ceili(a.distance_to(b)/(radius*1.2)))
	for i in n+1:
		wall_at(node,a.lerp(b,float(i)/n),radius)

# ----------------------------------------------- said by each of the lands

func make_ground():
	return null

func paints():
	pass

# The pieces of its own, in order.
func pieces() -> Array:
	return []

func sward_of(_x: float,_z: float,_h: float,_walked: float) -> Vector2:
	return Vector2.ZERO

func tone() -> Vector3:
	return Vector3.ONE

func roomy(p: Vector2,margin: float,path:=.02) -> bool:
	if absf(p.x)>214. or absf(p.y)>174. or terra.track(C.x+p.x,C.z+p.y)>path:
		return false
	for pad in terra.level:
		if Vector2(pad.x,pad.y).distance_to(p)<pad.z+margin*3.:
			return false
	return true

func hill_spots() -> Array:
	return range(30).map(func(i): return i*TAU/30.)

# ------------------------------------------------------------ the pieces

func steps(where,wilds_,grain_: Texture2D) -> Array:
	land = where
	wilds = wilds_
	grain = grain_
	terra = make_ground()
	C = terra.C
	var list := [func(): terra.trace()]
	for j in range(0,Ground.ROWS,16):
		list.append(terra.rise.bind(j,j+16))
	for j in range(0,Ground.ROWS,46):
		list.append(func(): terra.survey(sward_of,j,j+46))
	list.append(func():
		land.add_child(stage)
		land.scenery.dress(soil)
		soil.set_shader_parameter("grain",grain)
		soil.set_shader_parameter("seat",Vector2(C.x,C.z))
		paints())
	for cz in range(0,Ground.ROWS-1,Ground.CHUNK):
		list.append(floor_of.bind(cz))
	list.append(func(): carpet(terra.chart))
	list += pieces()
	list += [signs,func():
		for i in T.TOWERS.size():
			beacon(T.TOWERS[i][0],i)
		for i in T.HOARDS.size():
			chest(T.HOARDS[i],i)]
	return list

func floor_of(cz: int):
	for cx in range(0,Ground.COLUMNS-1,Ground.CHUNK):
		var node := MeshInstance3D.new()
		node.mesh = terra.patch(cx,cz)
		node.material_override = soil
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		stage.add_child(node)

func carpet(chart: ImageTexture):
	super.carpet(chart)
	for node in grass:
		var m: ShaderMaterial = node.material_override
		m.set_shader_parameter("dawn",1.)
		m.set_shader_parameter("tone",tone())
		m.set_shader_parameter("origin",Vector2(Ground.WIDE-C.x,Ground.LONG-C.z))
		m.set_shader_parameter("cells",Vector2(Ground.COLUMNS,Ground.ROWS))
		node.position = C

func post_light(p: Vector2,tint:="ffb468"):
	var r := root(p)
	put(r,Vector3(0,1.5,0),Vector3(.13,3.,.13),"392b30",1)
	put(r,Vector3(0,3.02,0),Vector3(.5,.08,.5),"392b30")
	put(r,Vector3(0,3.3,0),Vector3(.26,.42,.26),"ffcb78")
	put(r,Vector3(0,3.62,0),Vector3(.56,.26,.56),"393748",0)
	light(r,Vector3(0,3.2,0),Color(tint),1.5,8.)
	wall(p,.3)
	seal(r,110.)

func signs():
	for spec in T.SIGNS:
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

# A small thing on the ground that an errand asks for, with its own glow.
func thing(i: int,p: Vector2,tint: String,make: Callable,shine:=1.):
	var r := root(p,p.x)
	make.call(r)
	if shine>0.:
		light(r,Vector3(0,.8,0),Color(tint),shine,4.5)
	for part in r.get_children():
		if part is GeometryInstance3D:
			part.visibility_range_end = 70.
	r.hide()
	if not things.has(i):
		things[i] = []
	things[i].append(r)
	return r

# ---------------------------------------------------------- what grows

# Points for trees and stones: "chance" says how thick, from noise and place.
func sow(tries: int,gap: float,margin: float,chance: Callable) -> Array:
	var chosen := {}
	var list := []
	for i in tries:
		var p := Vector2(rng.randf_range(-216.,216.),rng.randf_range(-176.,176.))
		if not roomy(p,margin) or rng.randf()>chance.call(p,terra.noise.get_noise_2d(p.x*2.1+900.,p.y*2.1)):
			continue
		var slot := Vector2i(floori(p.x/gap),floori(p.y/gap))
		var free := true
		for k in 9:
			for q in chosen.get(slot+Vector2i(k%3-1,k/3-1),[]):
				free = free and p.distance_squared_to(q)>gap*gap
		if not free:
			continue
		if not chosen.has(slot):
			chosen[slot] = []
		chosen[slot].append(p)
		list.append(p)
	return list

# Three meshes by distance, from near to far, in plots of 24 metres.
func grove(list: Array,plan: Array,paint: Material,thick: float,sizes: Vector2,far:=230.):
	var plots := {}
	for p in list:
		var size := rng.randf_range(sizes.x,sizes.y)
		wall(p,thick*size)
		var slot := Vector2i(floori(p.x/24.),floori(p.y/24.))
		if not plots.has(slot):
			plots[slot] = []
		plots[slot].append(Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3(size,size*rng.randf_range(.9,1.15),size)),spot(p)-Vector3.UP*.12))
	for slot in plots:
		for spec in [[0,0.,26.],[1,26.,66.],[2,66.,far]]:
			scatter(plan[spec[0]],plots[slot],spec[1],spec[2]).material_override = paint
		var shade := scatter(plan[1],plots[slot],0.,36.)
		shade.material_override = paint
		shade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY

func boulders(many: int,cast: Vector3,green: float):
	var crag := ShaderMaterial.new()
	crag.shader = preload("res://boulder.gdshader")
	crag.set_shader_parameter("grain",grain)
	crag.set_shader_parameter("cast",cast)
	crag.set_shader_parameter("green",green)
	var shapes := [rock(71),rock(72)]
	var plots := {}
	for i in many:
		var p := Vector2(rng.randf_range(-212.,214.),rng.randf_range(-174.,174.))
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
	return crag

func far_hills(low: float,high: float):
	var st := SurfaceTool.new()
	var crag := SurfaceTool.new()
	crag.create_from(wilds.peak_mesh(53),0)
	crag.index()
	var stone := crag.commit()
	for a in hill_spots():
		var far := rng.randf_range(300.,360.)
		var tall := rng.randf_range(low,high)
		st.append_from(stone,0,Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled_local(Vector3(120,tall,90)),C+Vector3(sin(a)*far,tall*.3-6.,cos(a)*far*.95)))
	var node := MeshInstance3D.new()
	node.mesh = st.commit()
	var veil := ShaderMaterial.new()
	veil.shader = preload("res://keep.gdshader")
	veil.set_shader_parameter("grain",grain)
	veil.set_shader_parameter("foot",Vector2(26.,-2.))
	veil.set_shader_parameter("thick",.6)
	node.material_override = veil
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.add_child(node)
	grown.append(veil)

func mist(points: Array,size: Vector2):
	var haze := ShaderMaterial.new()
	haze.shader = preload("res://valley_mist.gdshader")
	haze.set_shader_parameter("grain",grain)
	var quad := QuadMesh.new()
	quad.size = size
	var node = wilds.batch(land,quad,points.map(func(p): return Transform3D(Basis.IDENTITY,spot(p)+Vector3.UP*.8)),130.,false,0,haze)
	land.remove_child(node)
	stage.add_child(node)
	# "batch" measures from the origin: these lands are far from it.
	node.visibility_range_end = 0.

# Something small that floats, round and soft at the edge.
static func dot() -> GradientTexture2D:
	var t := GradientTexture2D.new()
	t.width = 16
	t.height = 16
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(.5,.5)
	t.fill_to = Vector2(.5,0)
	t.gradient = Gradient.new()
	t.gradient.offsets = [0.,.35,1.]
	t.gradient.colors = [Color.WHITE,Color(1,1,1,.8),Color(1,1,1,0)]
	return t

# A plain colour, with or without a glow of its own.
static func plain_paint(tint: String,glow:="",force:=1.,clear:=1.) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(tint)
	m.roughness = .8
	if clear<1.:
		m.albedo_color.a = clear
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.roughness = .08
		m.rim_enabled = true
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
	if glow:
		m.emission_enabled = true
		m.emission = Color(glow)
		m.emission_energy_multiplier = force
	return m

func solid(node: Node3D,mesh: Mesh,at: Vector3,paint: Material,far:=140.) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.material_override = paint
	part.position = at
	part.visibility_range_end = far
	node.add_child(part)
	return part

static func cone(top: float,bottom: float,height: float,sides:=14) -> CylinderMesh:
	var m := CylinderMesh.new()
	m.top_radius = top
	m.bottom_radius = bottom
	m.height = height
	m.radial_segments = sides
	m.rings = 1
	return m
