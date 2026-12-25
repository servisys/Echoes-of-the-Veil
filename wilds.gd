extends RefCounted

var rng := RandomNumberGenerator.new()
var st := SurfaceTool.new()
var leaves := StandardMaterial3D.new()

# Shared ridgelines with a separate seed so terrain never changes prop placement.
func peak_mesh(seed_value: int) -> ArrayMesh:
	var local := RandomNumberGenerator.new()
	local.seed = seed_value
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_smooth_group(-1)
	var previous := PackedVector3Array()
	var lean := local.randf_range(-.16,.16)
	for layer in [Vector2(-.52,.52),Vector2(.05,.46),Vector2(.26,.32),Vector2(.39,.17),Vector2(.5,0.)]:
		var ring := PackedVector3Array()
		for i in 13:
			var angle := TAU*i/13.
			var radius: float = layer.y*local.randf_range(.76,1.11)
			var jitter := local.randf_range(-.06,.06) if radius>0 else 0.
			ring.append(Vector3(cos(angle)*radius+lean*(layer.x+.5),layer.x+jitter,sin(angle)*radius))
		if not previous.is_empty():
			for i in 13:
				var j := (i+1)%13
				for point in [previous[i],previous[j],ring[i]]:
					surface.add_vertex(point)
				if layer.y>0:
					for point in [ring[i],previous[j],ring[j]]:
						surface.add_vertex(point)
		previous = ring
	surface.generate_normals()
	return surface.commit()

func landscape(land,floors,pines):
	rng.seed = 3788
	var noise := FastNoiseLite.new()
	noise.frequency = 0.026
	noise.fractal_octaves = 5
	var img := noise.get_seamless_image(512,512)
	img.generate_mipmaps()
	var grain := ImageTexture.create_from_image(img)
	land.scenery.lit.set_shader_parameter("grain",grain)
	var crag := ShaderMaterial.new()
	crag.shader = preload("res://crag.gdshader")
	crag.set_shader_parameter("grain",grain)
	var profiles := [peak_mesh(1),peak_mesh(2),peak_mesh(3)]
	for i in land.peaks.size():
		var part = land.peaks[i]
		part.mesh = profiles[i%profiles.size()]
		part.material_override = crag
	var soil := ShaderMaterial.new()
	soil.shader = preload("res://meadow.gdshader")
	soil.set_shader_parameter("grain",grain)
	land.scenery.dress(soil)
	land.soil = soil
	land.wild_leaves = leaves
	for floor_mesh in floors:
		floor_mesh.material_override = soil
	var clouds := ShaderMaterial.new()
	clouds.shader = preload("res://heavens.gdshader")
	clouds.set_shader_parameter("grain",grain)
	land.atmosphere.sky = Sky.new()
	land.atmosphere.sky.sky_material = clouds
	land.atmosphere.background_mode = Environment.BG_SKY
	land.atmosphere.fog_sky_affect = 0.15
	leaves.vertex_color_use_as_albedo = true
	leaves.vertex_color_is_srgb = true
	leaves.cull_mode = BaseMaterial3D.CULL_DISABLED
	var forest := {}
	for pos in pines:
		var index := Vector2i(floori(pos.z/14.),int(pos.x>0))
		if not forest.has(index):
			forest[index] = []
		forest[index].append(transform(pos,rng.randf_range(0.83,1.38)))
	var needles: ShaderMaterial = land.canopy
	needles.shader = preload("res://needles.gdshader")
	needles.set_shader_parameter("bough",preload("res://assets/materials/bough.webp"))
	needles.set_shader_parameter("grain",grain)
	var branches = pine()
	var distant = pine(true)
	for group in forest.values():
		batch(land,branches,group,24,false,0,needles)
		batch(land,distant,group,64,false,24,needles)
		# The simpler tree is enough for a shadow.
		batch(land,distant,group,34,true,0,needles).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	var glow := ShaderMaterial.new()
	glow.shader = preload("res://lantern.gdshader")
	var quad := QuadMesh.new()
	quad.size = Vector2(1.95,1.95)
	var lights := []
	for pos in land.lamps:
		lights.append(Transform3D(Basis.IDENTITY,pos+Vector3.UP*1.8))
	batch(land,quad,lights,0,false,0,glow)
	var flag := ShaderMaterial.new()
	flag.shader = preload("res://procession.gdshader")
	flag.set_shader_parameter("grain",grain)
	var fabric := QuadMesh.new()
	fabric.size = Vector2(1.02,2.4)
	fabric.subdivide_width = 16
	fabric.subdivide_depth = 10
	var banners := []
	for side in [-1,1]:
		for z in [4,-8,-21,44,59]:
			banners.append(Transform3D(Basis.IDENTITY,Vector3(side*3.48,2.54,z)))
	batch(land,fabric,banners,0,false,0,flag)
	var mist := ShaderMaterial.new()
	mist.shader = preload("res://valley_mist.gdshader")
	mist.set_shader_parameter("grain",grain)
	var bank := QuadMesh.new()
	bank.size = Vector2(13.,2.65)
	var banks := []
	for z in range(-39,118,6):
		banks.append(Transform3D(Basis.IDENTITY,Vector3(3.9*sin(z*1.35),.52,z)))
	batch(land,bank,banks,0,false,0,mist)
	var wind: ShaderMaterial = land.wind
	wind.shader = preload("res://breeze.gdshader")
	var before_grass := rng.state
	var grass = turf(false)
	# Replay the tuft seed without moving any flowers or changing the world layout.
	land.scenery.near_grass = grass
	rng.state = before_grass
	land.scenery.far_grass = turf(false,true)
	var flowers = turf(true)
	for start in range(-48,120,12):
		var blades := []
		var footprints := []
		for house in land.buildings:
			if house.position.z<start+12 and house.end.z>start:
				footprints.append(house.grow(-.49))
		var blooms := []
		for i in 870:
			var x := rng.randf_range(-15,15)
			var z := start+rng.randf()*12
			var edge := absf(x-0.62*sin(z*0.27))
			if (z>24.8 and z<38.2) or edge<rng.randf_range(1.16,1.97):
				continue
			var size := rng.randf_range(.62,1.57)*minf(1,edge*.49)
			var pos := Vector3(x,-.025,z)
			# Consume the same seed sequence even for plants below floors.
			var blade = transform(pos,size)
			var indoors := false
			for floor_box in footprints:
				if floor_box.has_point(pos+Vector3.UP):
					indoors = true
					break
			if not indoors:
				blades.append(blade)
			if i%10==0 or (i%3==0 and sin(x*1.3+z*.91)>.86):
				var flower = transform(pos,size)
				if not indoors:
					blooms.append(flower)
		batch(land,grass,blades,28,false,0,wind,start+6)
		batch(land,flowers,blooms,28,false,0,wind,start+6)

	var upland := []
	var petals := []
	for i in 1680:
		var x := rng.randf_range(14,56)
		var z := rng.randf_range(39,61)
		if absf(z-50.-.58*sin(x*.43))<1.6:
			continue
		var point := Vector3(x,land.Ridge.elevation(x)-.03,z)
		var tuft = transform(point,rng.randf_range(.62,1.44))
		upland.append(tuft)
		if i%6==0:
			petals.append(tuft)
	batch(land,grass,upland,36,false,0,wind)
	batch(land,flowers,petals,36,false,0,wind)
	land.road.plant(land,self,grass,grain)
	land.open.plant(self,grain)

func transform(pos,size):
	return Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3.ONE*size),pos)

func batch(land,mesh,items,distance,shadow=false,near=0,material=null,strip=null):
	if items.is_empty():
		return null
	var draw := MultiMeshInstance3D.new()
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = mesh
	multi.instance_count = items.size()
	for i in items.size():
		multi.set_instance_transform(i,items[i])
	draw.multimesh = multi
	draw.material_override = material if material else leaves
	draw.visibility_range_begin = near
	draw.visibility_range_end = distance if strip==null else 0
	if strip!=null:
		land.scenery.meadows[draw] = strip
	if not shadow:
		draw.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	land.add_child(draw)
	if material is ShaderMaterial and material.shader==land.wind.shader:
		land.meadow.append(draw)
	return draw

func vertex(p,c):
	st.set_color(c)
	st.set_normal(Vector3.UP)
	st.add_vertex(p)

func turf(bloom,simple:=false):
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in (4 if bloom else 13):
		var out := Vector3.FORWARD.rotated(Vector3.UP,i*2.4)
		var base := out*rng.randf_range(0,.37)
		var side := out.cross(Vector3.UP)*rng.randf_range(.008,.018)
		var tip := base+out*rng.randf_range(.08,.27)+Vector3.UP*rng.randf_range(.15,.32)
		if bloom:
			tip.y += .14
		var leaf := Color("628047").lerp(Color("bbc179"),rng.randf())
		if simple and i%2:
			continue
		# Bend a few blades in each tuft and keep the fine shoots to one triangle.
		if simple or (not bloom and i%4!=0):
			vertex(base-side,Color("26361e"))
			vertex(base+side,Color("43532a"))
			vertex(tip,leaf)
			continue
		var knee := base.lerp(tip,.54)+Vector3.UP*.043-out*.029
		var mid := leaf.darkened(.28)
		vertex(base-side,Color("1c281a"))
		vertex(base+side,Color("33412a"))
		vertex(knee+side*.62,mid)
		vertex(base-side,Color("1c281a"))
		vertex(knee+side*.62,mid)
		vertex(knee-side*.62,mid.darkened(.16))
		vertex(knee-side*.62,mid.darkened(.16))
		vertex(knee+side*.62,mid)
		vertex(tip,leaf)
		if bloom:
			for j in 5:
				var petal := Vector3.FORWARD.rotated(Vector3.UP,j*TAU/5)*.078
				vertex(tip,Color("ffb735"))
				vertex(tip+petal+Vector3.UP*.021,Color("fffde6") if i%2 else Color("b997fd"))
				vertex(tip+petal.rotated(Vector3.UP,1)+Vector3.UP*.025,Color("ffefbf") if i%2 else Color("7452cb"))
	return st.commit()

func leaf(p: Vector3,n: Vector3,c: Color,u: float,v: float):
	st.set_uv(Vector2(u,v))
	st.set_color(c)
	st.set_normal(n)
	st.add_vertex(p)

# Vertex alpha separates bark, 0, from the textured boughs, 1.
func limb(points: Array,radii: Array,sides: int):
	for i in points.size()-1:
		for k in sides:
			for corner in [Vector2i(0,0),Vector2i(1,0),Vector2i(0,1),Vector2i(1,0),Vector2i(1,1),Vector2i(0,1)]:
				var a: float = TAU*(k+corner.x)/sides
				var n := Vector3(sin(a),0,cos(a))
				var flute := 1.+(.16*sin(a*3.+1.) if sides>4 else 0.)*(1. if i+corner.y==0 else .35)
				leaf(points[i+corner.y]+n*radii[i+corner.y]*flute,n,Color(1,1,1,0),float(k+corner.x)/sides,float(i+corner.y))

func bough(root: Vector3,out: Vector3,length: float,droop: float,width: float,tint: Color,parts: int):
	var side := out.cross(Vector3.UP)
	var rib := []
	for i in parts+1:
		var t := float(i)/parts
		# Boughs leave the trunk almost level, sink under their weight and lift at the tip.
		rib.append(root+out*length*t*(1.-.08*t)+Vector3.UP*length*(-droop*t*1.35+droop*.42*t*t*t))
	for i in parts:
		for s: float in [-1.,1.]:
			for corner in [Vector2i(0,0),Vector2i(1,0),Vector2i(0,1),Vector2i(1,0),Vector2i(1,1),Vector2i(0,1)]:
				var t := float(i+corner.x)/parts
				var p: Vector3 = rib[i+corner.x]+(side*s*width-Vector3.UP*width*.42)*corner.y
				var n: Vector3 = (out*(.35+.5*t)+side*s*corner.y*.45+Vector3.UP*.75).normalized()
				leaf(p,n,Color(tint,1.),t,.5+.5*s*corner.y)

func pine(simple:=false):
	# A separate stream keeps grass placement independent of the canopy.
	var tree := RandomNumberGenerator.new()
	tree.seed = 7049
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var trunk := [Vector3(0,-.1,0),Vector3(.02,.5,0),Vector3(.05,2.6,.03),Vector3(-.02,5.6,.04),Vector3(.03,9.3,0)]
	limb(trunk,[.52,.36,.3,.18,.015],5 if simple else 9)
	if not simple:
		# Dead snags below the living crown.
		for i in 9:
			var out := Vector3.FORWARD.rotated(Vector3.UP,i*2.4)
			var root := Vector3(.03,1.35+i*.24,.02)+out*.24
			var far := root+out*tree.randf_range(.5,1.15)+Vector3.UP*tree.randf_range(-.28,.16)
			limb([root,root.lerp(far,.5)+Vector3.UP*.07,far],[.032,.02,.003],3)
	var rows := 8 if simple else 13
	for k in rows:
		var h := float(k)/(rows-1)
		var y := lerpf(2.75,9.05,pow(h,.92))
		var count := 5 if simple else (7 if h<.7 else 6)
		for j in count:
			var out := Vector3.FORWARD.rotated(Vector3.UP,j*TAU/count+k*2.4+tree.randf_range(-.2,.2))
			var length := lerpf(2.75,.42,pow(h,.85))*tree.randf_range(.74,1.14)
			var shade := lerpf(.62,1.12,h)*tree.randf_range(.82,1.15)
			var tint := Color("2c4a3a").lerp(Color("5a6b45"),tree.randf()*.55)*shade
			bough(Vector3(0,y+tree.randf_range(-.18,.18),0)+out*.08,out,length,lerpf(.44,.2,h),length*(.62 if simple else .46),tint,2 if simple else 3)
	return st.commit()
