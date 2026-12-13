extends RefCounted

var rng := RandomNumberGenerator.new()
var st := SurfaceTool.new()
var leaves := StandardMaterial3D.new()

func landscape(land,floors,pines):
	rng.seed = 3788
	var noise := FastNoiseLite.new()
	noise.frequency = 0.026
	noise.fractal_octaves = 5
	var img := noise.get_seamless_image(512,512)
	img.generate_mipmaps()
	var grain := ImageTexture.create_from_image(img)
	land.scenery.lit.set_shader_parameter("grain",grain)
	var soil := ShaderMaterial.new()
	soil.shader = preload("res://meadow.gdshader")
	soil.set_shader_parameter("grain",grain)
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
		var index := floori(pos.z/24)
		if not forest.has(index):
			forest[index] = []
		forest[index].append(transform(pos,rng.randf_range(0.83,1.38)))
	var branches = pine()
	var distant = pine(true)
	for group in forest.values():
		batch(land,branches,group,30,true)
		batch(land,distant,group,64,false,30)
	var glow := ShaderMaterial.new()
	glow.shader = preload("res://lantern.gdshader")
	var quad := QuadMesh.new()
	quad.size = Vector2(1.95,1.95)
	var lights := []
	for pos in land.lamps:
		lights.append(Transform3D(Basis.IDENTITY,pos+Vector3.UP*1.8))
	batch(land,quad,lights,0,false,0,glow)
	var wind := ShaderMaterial.new()
	wind.shader = preload("res://breeze.gdshader")
	var grass = turf(false)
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

func transform(pos,size):
	return Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3.ONE*size),pos)

func batch(land,mesh,items,distance,shadow=false,near=0,material=null,strip=null):
	if items.is_empty():
		return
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

func vertex(p,c):
	st.set_color(c)
	st.set_normal(Vector3.UP)
	st.add_vertex(p)

func turf(bloom):
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in (4 if bloom else 13):
		var out := Vector3.FORWARD.rotated(Vector3.UP,i*2.4)
		var base := out*rng.randf_range(0,.37)
		var side := out.cross(Vector3.UP)*rng.randf_range(.026,.06)
		var tip := base+out*rng.randf_range(.08,.27)+Vector3.UP*rng.randf_range(.17,.36)
		if bloom:
			tip.y += .14
		vertex(base-side,Color("263b16"))
		vertex(base+side,Color("577322"))
		vertex(tip,Color("608e29").lerp(Color("c3cf5b"),rng.randf()))
		if bloom:
			for j in 5:
				var petal := Vector3.FORWARD.rotated(Vector3.UP,j*TAU/5)*.078
				vertex(tip,Color("ffb735"))
				vertex(tip+petal+Vector3.UP*.021,Color("fffde6") if i%2 else Color("b997fd"))
				vertex(tip+petal.rotated(Vector3.UP,1)+Vector3.UP*.025,Color("ffefbf") if i%2 else Color("7452cb"))
	return st.commit()

func pine(simple:=false):
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in range(0,8,2 if simple else 1):
		var y := 2.85+k*.75
		var deep := Color("102b2b").lerp(Color("256044"),k*.09)
		for j in 9:
			var out := Vector3.FORWARD.rotated(Vector3.UP,j*TAU/9+k*2.4)
			var len := (2.43-.274*k)*rng.randf_range(.74,1.24)
			var root := Vector3.UP*(y+rng.randf_range(.1,.6))
			var end := root+out*len-Vector3.UP*(.88+.19*len)
			var sun := Color("367342").lerp(Color("718d42"),rng.randf()*.72)
			for side in [-1,1]:
				var fan: Vector3 = out.cross(Vector3.UP)*side*len*.31
				if simple:
					vertex(root,sun)
					vertex(root+fan*1.76-Vector3.UP*1.74,deep)
					vertex(end,deep)
					continue
				for l in 2:
					var f := l*.5
					var spine := root.lerp(end,f)
					var lip := spine+fan*(1-f)+out*.25-Vector3.UP*.58
					vertex(spine,sun)
					vertex(lip,deep)
					vertex(root.lerp(end,f+.52),deep.lerp(sun,.45))
					vertex(lip,deep)
					vertex(spine,sun)
					vertex(root+fan*.82-Vector3.UP*.38,deep)
	return st.commit()
