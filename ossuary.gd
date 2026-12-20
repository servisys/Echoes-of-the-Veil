extends "res://wanderer.gd"

# Bake the rubble, bones and roots into one local mesh per variation.
# Each bay can still disappear independently when the camera orbits.
var variants := {}
var rng := RandomNumberGenerator.new()
var haze := ShaderMaterial.new()

func dress(land,bay,index):
	var variant: int = index%5
	if not variants.has(variant):
		rng.seed = 7231+variant
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		sculpt(variant)
		variants[variant] = surface.commit()
	var art := MeshInstance3D.new()
	art.mesh = variants[variant]
	art.material_override = paint
	bay.add_child(art)
	art.position.z = -10.
	if index%3==1:
		if not haze.shader:
			haze.shader = preload("res://valley_mist.gdshader")
			haze.set_shader_parameter("grain",land.scenery.lit.get_shader_parameter("grain"))
		var fog := MeshInstance3D.new()
		var curtain := QuadMesh.new()
		curtain.size = Vector2(8,2.1)
		fog.mesh = curtain
		fog.material_override = haze
		fog.position = Vector3(0,.41,-8.7)
		fog.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		bay.add_child(fog)

func sculpt(variant: int):
	var stone := ["473e40","373338","5c5251","524a49"]
	# Fractured plinth with a shallow ledge for funerary offerings.
	loft([[-.1,2.14,1.34,0,0],[.34,1.96,1.14,0,.03,"3c3438"],
		[.72,1.77,.88,.12,0,"54484a"],[.81,1.83,.91,.11,0,"786458"],
		[.83,.01,.01,0,0,"46383b"]])
	for i in 12:
		var x := rng.randf_range(-1.9,1.9)
		var z := rng.randf_range(.62,1.31)
		var r := rng.randf_range(.15,.43)
		loft([[-.14,r,r*.75,x,z],[r*.52,r*.97,r*.67,x+.03,z,stone[i%4]],
			[r*1.14,.014,.025,x-.08,z+.023,stone[(i+1)%4]]],6)
	for s in [-1,1]:
		var shift := rng.randf_range(-.33,.33)
		# A split root wraps around the stone and arches over the recess.
		for j in 3:
			var size := .38/(1.+j*.87)
			var rows := []
			for k in 13:
				var u := k/12.
				var a := u*8.+variant+j*1.4
				var x: float = s*(1.67+.27*sin(a)+shift-cos(a*2.)*.11-1.6*smoothstep(.57,1.,u))
				var z := .21+.31*cos(a)+.98*pow(1.-u,5.)
				var w := size*(1.1-.48*u+.23*cos(a*3.))
				rows.append([u*5.7,w,w*.92,x,z,"392828" if j else "553a30"])
			loft(rows,7)
		for j in 4:
			var x: float = s*rng.randf_range(.33,1.62)
			var y := rng.randf_range(2.,4.7)
			loft([[y,.003,.003,x,.43],[y+.66,.035,.038,x-.1,.37,"684735"],
				[5.,.075,.061,x+.18,.28,"473632"],[6.,.108,.102,x,.1,"3f3030"]],6)
		skull(s*.68,.83,.44,.78+variant*.08)
		if variant%2:
			skull(s*1.28,.83,.06,.65)
	# Rib-like remnants encircling the central burial niche.
	for i in 4:
		for s in [-1,1]:
			var x: float = s*(1.35-i*.108)
			var y := 1.+i*.48
			loft([[y,.17,.13,x,-.13],[y+.43,.125,.11,x*.92,.1,"897360"],
				[y+.85,.078,.073,x*.57,.23,"b6a387"],[y+1.12,.005,.01,x*.15,.28,"d8c29e"]],7)

func skull(x,y,z,r):
	var rows := []
	for p in [[0.,.111,.16],[.09,.135,.17],[.17,.169,.205],[.27,.213,.215],[.398,.204,.2],[.49,.136,.154],[.534,.01,.01]]:
		rows.append([y+p[0]*r,p[1]*r,p[2]*r,x,z,"ad9675" if p[0]<.25 else "cdbb9a"])
	loft(rows,9)
	for s in [-1,1]:
		var u: float = x+s*.088*r
		loft([[y+.183*r,.012,.02,u,z+.189*r],[y+.25*r,.072*r,.036*r,u,z+.192*r,"201a1b"],
			[y+.314*r,.047*r,.02,u,z+.187*r,"312628"],[y+.33*r,.01,.01,u,z+.179*r,"493934"]],6)
	loft([[y+.114*r,.042*r,.029*r,x,z+.199*r],[y+.208*r,.009,.01,x,z+.214*r,"271e20"]],6)
