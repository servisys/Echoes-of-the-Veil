extends "res://reame_scena.gd"

# What stands in the Nevi Mute: Sottovoce, the pipes of ice, the glass lake,
# the gully with its boulders, the choir. The common part is reame_scena.gd.
const Land = preload("res://nevi_terra.gd")
const Pipes := [Vector2(-5.4,-3.2),Vector2(-2.,-5.8),Vector2(2.,-5.8),Vector2(5.4,-3.2)]
# Boulders that shelter whoever climbs the gully.
const SHELTERS := [Vector2(-50,-66),Vector2(-60,-78),Vector2(-55,-91),Vector2(-49,-104),Vector2(-53,-117)]
const CROWD := 40
static var ice: StandardMaterial3D
var pipes := []
var glows := []
var voices := []
var slide: MultiMeshInstance3D
var flakes: CPUParticles3D
var spikes := []
var fir: ShaderMaterial

func make_ground():
	return Land.new()

func paints():
	soil.shader = preload("res://nevi.gdshader")
	ice = plain_paint("9fd0ea","2c5a78",.7,.62)
	fir = land.canopy.duplicate()
	fir.set_shader_parameter("snow",1.)

func tone() -> Vector3:
	return Vector3(2.1,1.7,1.35)

func sward_of(x: float,z: float,h: float,walked: float) -> Vector2:
	# Only dry stalks that stick out of the snow, here and there.
	if Land.lake(x,z)<1.2 or h>18.:
		return Vector2.ZERO
	var n: float = terra.detail.get_noise_2d(x*1.4+300.,z*1.4)
	return Vector2(clampf(.10+.45*n,0.,.3)*(1.-smoothstep(.1,.4,walked)),0.)

func roomy(p: Vector2,margin: float,path:=.02) -> bool:
	if Land.lake(p.x,p.y)<1.12 or absf(p.x-Land.gully(p.y))<13. and p.y<-40. and p.y>-146.:
		return false
	return super.roomy(p,margin,path)

func pieces() -> Array:
	return [houses.bind(0,3),houses.bind(3,6),square,organ,lake,climb,choir,choir_stands,church,camps_of,woods,
		boulders_of,far_hills.bind(60.,130.),errands,weather,
		func(): mist(range(26).map(func(i): return Land.LAKE+Vector2(sin(i*2.4)*Land.LAKE_SIZE.x,cos(i*2.4)*Land.LAKE_SIZE.y)*(.3+.04*i)),Vector2(17,2.6))]

func white(p: Vector2,size: Vector3,turn:=0.):
	var r := root(p,turn)
	put(r,Vector3.ZERO,size,"d5dfec","sphere")
	seal(r,150.)

# -------------------------------------------------------------- the town

func houses(first: int,last: int):
	for i in range(first,last):
		var a: float = [36.,84.,142.,214.,262.,322.][i]*PI/180.
		var out := Vector2(sin(a),cos(a))
		var r = cottage(Land.TOWN+out*22.,a+PI)
		# Snow on the roof, thick as a mattress, and icicles under it.
		for s in [-1,1]:
			put(r,Vector3(0,4.28,s*1.62),Vector3(7.1,.36,3.7),"dfe8f2","box",Vector3(s*.6,0,0))
			for k in 9:
				put(r,Vector3(-3.2+k*.8,2.82-.12*sin(k*3.),s*3.24),Vector3(.09,.5+.25*sin(k*5.),.09),"a9d4ea",0,Vector3(PI,0,0))
		put(r,Vector3(0,5.36,0),Vector3(7.2,.34,.8),"dfe8f2")
		seal(r)
		white(Land.TOWN+out*26.5,Vector3(8.,1.7,3.),a)

func square():
	var t := Land.TOWN
	# The well, and over it a bell post with no bell.
	var r := root(t+Vector2(0,0))
	for i in 10:
		var a := i*TAU/10.
		put(r,Vector3(sin(a)*1.5,.45,cos(a)*1.5),Vector3(1.,.9,.4),"8a90a0" if i%2 else "6c7384","box",Vector3(0,a,0))
	put(r,Vector3(0,.62,0),Vector3(2.7,.12,2.7),"9fcbe2",1)
	for s in [-1,1]:
		put(r,Vector3(s*1.5,1.6,0),Vector3(.2,3.2,.2),"493137")
	put(r,Vector3(0,3.15,0),Vector3(3.6,.2,.24),"493137")
	put(r,Vector3(0,3.32,0),Vector3(3.7,.16,.5),"dfe8f2")
	put(r,Vector3(0,2.4,0),Vector3(.05,1.4,.05),"b09a78")
	seal(r,130.)
	wall(t,1.9)
	for p in [Vector2(-9,-5),Vector2(10,-3),Vector2(-5,12),Vector2(8,11)]:
		post_light(t+p)
	campfire(t+Vector2(6.5,-9.5),.5)
	joined(t+Vector2(-13.,-6.),.4,func(j):
		for i in 9:
			j.bar("wood",Vector3(-1.2+.42*(i%4)+.2*(i/4),.22+.36*(i/4),-.9),Vector3(-1.2+.42*(i%4)+.2*(i/4),.22+.36*(i/4),.9),.2,.2,8),70.)
	wall(t+Vector2(-13.,-6.),1.5)
	# Boards with chalk words: here one writes rather than speak.
	for spec in [[Vector2(-6,-10),"PIANO"],[Vector2(12,5),"GRAZIE"]]:
		var b := root(t+spec[0],.3)
		put(b,Vector3(0,1.3,0),Vector3(1.7,1.,.08),"2a3038")
		put(b,Vector3(0,.5,0),Vector3(.12,1.,.12),"493137")
		var text := Label3D.new()
		text.text = spec[1]
		text.font = LETTERS
		text.font_size = 64
		text.pixel_size = .005
		text.outline_size = 0
		text.modulate = Color("dfe8f2")
		text.double_sided = false
		text.visibility_range_end = 26.
		b.add_child(text)
		text.position = Vector3(0,1.3,.05)
		seal(b,60.)
		wall(t+spec[0],.5)
	post_light(Land.LANDING+Vector2(5,-6))

# --------------------------------------------------------- the three voices

func pipe_at(i: int) -> Vector2:
	return Land.PIPES+Pipes[i]

func organ():
	var r := root(Land.PIPES)
	put(r,Vector3(0,-.1,0),Vector3(9.,.3,9.),"8a90a0",1)
	seal(r,160.)
	for i in 4:
		var p := root(pipe_at(i),atan2(-Pipes[i].x,-Pipes[i].y))
		var tall: float = [9.5,7.6,6.,4.6][i]
		for k in 3:
			solid(p,cone(.16,.42,tall-k*1.3,8),Vector3((k-1)*.72,(tall-k*1.3)*.5,-.2*absf(k-1)),ice,190.)
		put(p,Vector3(0,.4,0),Vector3(2.4,.9,1.3),"d5dfec","stone").visibility_range_end = 160.
		wall(pipe_at(i),1.15)
		var paint := plain_paint("d8f2ff",["5aa0ff","62e0d8","c8a0ff","ffd890"][i],2.6)
		var heart := solid(p,cone(.05,.3,tall*.8,8),Vector3(0,tall*.42,.1),paint,150.)
		heart.hide()
		pipes.append(heart)
		glows.append(light(p,Vector3(0,2.,1.2),Color(["5aa0ff","62e0d8","c8a0ff","ffd890"][i]),0.,9.))

# A voice held in the ice: a slow light in a clear shell.
func voice(p: Vector2) -> Node3D:
	var r := root(p)
	var bead := SphereMesh.new()
	bead.radius = .26
	bead.height = .6
	bead.radial_segments = 12
	bead.rings = 6
	solid(r,bead,Vector3(0,1.2,0),plain_paint("fff0d0","ffce80",2.4),130.)
	bead = bead.duplicate()
	bead.radius = .55
	bead.height = 1.5
	solid(r,bead,Vector3(0,1.15,0),ice,130.)
	light(r,Vector3(0,1.4,0),Color("ffd89a"),1.6,9.)
	return r

func lake():
	voices.append(voice(Land.LAKE))
	# A rowing boat caught when it froze, far from the way across.
	joined(Land.LAKE+Vector2(-20,-9),.7,func(j):
		for k in 9:
			var x := -2.+k*.5
			var w: float = .75*sin((k+.6)*PI/9.4)
			for s in [-1,1]:
				j.bar("wood",Vector3(x,.05,s*w*.5),Vector3(x,.55,s*w),.06)
		for s in [-1,1]:
			for k in 8:
				j.bar("dark",Vector3(-2.+k*.5,.5,s*.75*sin((k+.6)*PI/9.4)),Vector3(-1.5+k*.5,.5,s*.75*sin((k+1.6)*PI/9.4)),.07)
		j.box("wood",Vector3(0,.35,0),Vector3(.3,.06,1.4)),110.)
	wall(Land.LAKE+Vector2(-20,-9),1.2)

func climb():
	var crag: ShaderMaterial = ShaderMaterial.new()
	crag.shader = preload("res://boulder.gdshader")
	crag.set_shader_parameter("grain",grain)
	crag.set_shader_parameter("cast",Vector3(.8,.88,1.05))
	crag.set_shader_parameter("cover",Vector3(.72,.79,.88))
	var shape := rock(91)
	for i in SHELTERS.size():
		var r := root(SHELTERS[i],i*1.7)
		var stone := solid(r,shape,Vector3(0,.9,0),crag,170.)
		stone.scale = Vector3(2.3,2.6,2.1)
		wall(SHELTERS[i],1.75)
		# A strip of red cloth on the side that shelters.
		put(r,Basis(Vector3.UP,-i*1.7)*Vector3(0,1.7,1.7),Vector3(.12,1.5,.05),"b03a34","box",Vector3(.2,-i*1.7,0)).visibility_range_end = 90.
	voices.append(voice(Land.WHISTLE))
	slide = MultiMeshInstance3D.new()
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	var puff := SphereMesh.new()
	puff.radius = 1.
	puff.height = 2.
	puff.radial_segments = 8
	puff.rings = 5
	many.mesh = puff
	many.instance_count = 60
	slide.multimesh = many
	slide.material_override = plain_paint("dfe8f2","46525f",.6)
	slide.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	slide.custom_aabb = AABB(C+Vector3(-90,-10,-150),Vector3(80,90,120))
	stage.add_child(slide)
	slide.hide()

# The front of the snow at "z", from the middle of the land.
func roll(z: float,time: float):
	slide.visible = z<900.
	if not slide.visible:
		return
	var middle := Land.gully(z)
	for i in slide.multimesh.instance_count:
		var x := middle+(fmod(i*.618,1.)-.5)*19.
		var back := fmod(i*.387,1.)*9.
		var size := .7+1.3*fmod(i*.277,1.)
		var at := spot(Vector2(x,z-back))+Vector3.UP*(size*.35+.5*absf(sin(time*7.+i)))
		slide.multimesh.set_instance_transform(i,Transform3D(Basis(Vector3.UP,i+time*3.).scaled(Vector3(size*1.3,size,size)),at))

# ---------------------------------------------------------------- the choir

func choir():
	# Forty people of ice in three rows, with their mouths open.
	var body := MultiMeshInstance3D.new()
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	var st := SurfaceTool.new()
	for part in [[cone(.17,.36,1.25,9),Vector3(0,.62,0)],[cone(.30,.19,.5,9),Vector3(0,1.36,0)]]:
		st.append_from(part[0],0,Transform3D(Basis.IDENTITY,part[1]))
	var head := SphereMesh.new()
	head.radius = .16
	head.height = .38
	head.radial_segments = 9
	head.rings = 6
	st.append_from(head,0,Transform3D(Basis.IDENTITY,Vector3(0,1.8,0)))
	many.mesh = st.commit()
	many.instance_count = CROWD
	for i in CROWD:
		var row := i%3
		var a := -1.05+2.1*(i/3)/13.+.03*sin(i*7.)
		var out := 18.6+row*1.7
		var p := Land.CHOIR+Vector2(cos(a),sin(a))*out
		many.set_instance_transform(i,Transform3D(Basis(Vector3.UP,a).scaled(Vector3.ONE*(.95+.12*sin(i*3.))),spot(p)+Vector3.UP*(row*.55)))
	body.multimesh = many
	body.material_override = plain_paint("a8d6ee","24506c",.8,.8)
	body.visibility_range_end = 150.
	body.custom_aabb = AABB(spot(Land.CHOIR)-Vector3(30,4,30),Vector3(60,14,60))
	stage.add_child(body)

func choir_stands():
	var r := root(Land.CHOIR)
	put(r,Vector3(0,-.12,0),Vector3(34.,.24,34.),"aebccd",1)
	for row in 3:
		for k in 15:
			var a := -1.12+2.24*k/14.
			var out := 18.7+row*1.7
			put(r,Vector3(cos(a)*out,row*.28,sin(a)*out),Vector3(1.7,.1+row*.56,3.1),"7b8598" if (k+row)%2 else "69738a","box",Vector3(0,-a,0))
	put(r,Vector3(0,.15,0),Vector3(2.2,.4,2.2),"8a90a0",1)
	seal(r,190.)
	for k in 13:
		var a := -1.12+2.24*k/12.
		wall_at(r,Vector3(cos(a),0,sin(a))*19.8,2.2)
	for a in [1.9,2.7,3.6,4.4]:
		post_light(Land.CHOIR+Vector2(cos(a),sin(a))*19.5,"a8d0ff")
	# Icicles that fall while the Master conducts.
	for i in 5:
		var spike := solid(stage,cone(.55,.02,3.4,7),Vector3.ZERO,ice,90.)
		spike.hide()
		spikes.append(spike)

func church():
	# Only the bell tower and the ridge of the roof come out of the snow.
	var p := Vector2(26,-150)
	var r := root(p,.5)
	for i in 4:
		put(r,Vector3(0,1.+i*1.9,0),Vector3(3.9-i*.1,1.92,3.9-i*.1),"8a90a0" if i%2 else "737b8d")
	for s in [-1,1]:
		for z in [-1,1]:
			put(r,Vector3(s*1.5,9.2,z*1.5),Vector3(.6,2.2,.6),"737b8d")
	put(r,Vector3(0,11.4,0),Vector3(4.6,3.,4.6),"dfe8f2",0)
	put(r,Vector3(-8.,.3,0),Vector3(12.,2.4,.5),"3f4757","box",Vector3(0,0,0))
	for s in [-1,1]:
		put(r,Vector3(-8.,.1,s*1.7),Vector3(12.4,.3,3.6),"dfe8f2","box",Vector3(s*.6,0,0))
	seal(r,220.)
	wall(p,2.7)
	fence(r,Vector3(-13.5,0,0),Vector3(-3,0,0),2.4)

func camps_of():
	for spec in [[Vector2(148,118),.4],[Vector2(-146,-108),1.3],[Vector2(178,-114),2.4]]:
		tent(spec[0],spec[1])
	for p in [Vector2(-10,96),Vector2(74,22),Vector2(-168,60),Vector2(120,-36),Vector2(-118,-60)]:
		white(p,Vector3(7,1.6,5),p.x)

# ---------------------------------------------------------- what grows here

func woods():
	var list := sow(5200,4.,1.,func(p,n):
		if terra.at(C.x+p.x,C.z+p.y)>34.:
			return .0
		return .7 if n>.1 or p.distance_to(Vector2(60,136))<40. else (.05 if absf(p.x)<185. and absf(p.y)<150. else .4))
	grove(list,[wilds.pine(),wilds.pine(true),sketch(wilds,"pine")],fir,.42,Vector2(.55,1.05))

func boulders_of():
	var crag = boulders(420,Vector3(.8,.88,1.05),1.)
	crag.set_shader_parameter("cover",Vector3(.72,.79,.88))

# ------------------------------------------------------------ small things

func errands():
	for p in T.ERRANDS[0].points:
		thing(0,p,"a8dcff",func(r):
			for k in 3:
				solid(r,cone(.02,.13,.7-.15*k,6),Vector3((k-1)*.2,.34-.07*k,.05*k),ice).rotation.z = (k-1)*.35)
	for i in 4:
		thing(1,T.ERRANDS[1].points[i],"ffd9a0",func(r):
			for k in 7:
				put(r,Vector3(.16*(k%2*2-1),.03,-1.6+k*.5),Vector3(.17,.05,.22),"4a5668","sphere"),0.)
	for p in T.ERRANDS[2].points:
		var post := root(p)
		put(post,Vector3(0,1.4,0),Vector3(.12,2.8,.12),"392b30",1)
		put(post,Vector3(0,2.75,0),Vector3(.5,.6,.5),"35262e",1)
		seal(post,140.)
		wall(p,.3)
		thing(2,p,"ffb060",func(r):
			var flame: MeshInstance3D = Hearth.flame(r,Vector3(0,2.6,0),Vector2(.7,1.))
			flame.visibility_range_end = 200.,2.)
	thing(3,T.ERRANDS[3].points[0],"ff9a48",func(r): Hearth.bed(land,r,Vector3(0,.06,0),.7,2.1),2.4)
	joined(T.ERRANDS[3].points[0],.2,func(j):
		for i in 6:
			var a := i*TAU/6.
			j.bar("dark",Vector3(sin(a)*2.6,.24,cos(a)*2.6),Vector3(sin(a+.7)*2.6,.24,cos(a+.7)*2.6),.22,.2,8))
	for p in T.ERRANDS[5].points:
		thing(5,p,"ffcf80",func(r):
			put(r,Vector3(0,.05,0),Vector3(1.6,.6,1.4),"d5dfec","sphere")
			put(r,Vector3(0,.36,0),Vector3(.55,.4,.45),"a83a34","box",Vector3(.2,.5,.1))
			put(r,Vector3(0,.37,0),Vector3(.57,.42,.1),"ffcb78","box",Vector3(.2,.5,.1)))

func weather():
	flakes = CPUParticles3D.new()
	flakes.amount = 220
	flakes.lifetime = 5.
	flakes.preprocess = 5.
	flakes.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	flakes.emission_box_extents = Vector3(13,1,13)
	flakes.direction = Vector3(.5,-1,.2)
	flakes.spread = 22.
	flakes.gravity = Vector3(.25,-.3,.1)
	flakes.initial_velocity_min = .8
	flakes.initial_velocity_max = 1.9
	var quad := QuadMesh.new()
	quad.size = Vector2(.05,.05)
	var paint := StandardMaterial3D.new()
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	paint.albedo_color = Color(.86,.9,.97)
	paint.albedo_texture = dot()
	paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	quad.material = paint
	flakes.mesh = quad
	flakes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.add_child(flakes)

# The sledge that waits by the refuge, with the horse in front.
static func sledge() -> Node3D:
	var node := Node3D.new()
	var j := Joiner.new()
	j.soft = true
	for s in [-1,1]:
		j.bar("dark",Vector3(s*.5,.08,1.),Vector3(s*.5,.08,-1.1),.05)
		j.bar("dark",Vector3(s*.5,.08,-1.1),Vector3(s*.42,.5,-1.6),.05)
		for z in [-.7,0.,.7]:
			j.bar("wood",Vector3(s*.5,.08,z),Vector3(s*.42,.4,z),.04)
		j.bar("wood",Vector3(s*.42,.42,-1.3),Vector3(s*.34,.95,-3.7),.035)
	for i in 7:
		j.box("wood" if i%3 else "dark",Vector3(-.42+i*.14,.43,-.1),Vector3(.13,.05,2.))
	j.box("wood",Vector3(0,.58,.95),Vector3(.95,.3,.06),Vector3(-.2,0,0))
	j.blob("sack",Vector3(0,.55,.35),Vector3(.85,.3,.7))
	j.finish(node)
	return node
