extends RefCounted

const CENTER = Vector3(0,0,-1000)
const SITES = [Vector3(-6,0,-995),Vector3(6,0,-995),Vector3(0,0,-1008)]
const ALTAR = CENTER
const NAMES = ["Nera","Elio","Leda"]
const LINES = ["Nera • La mia voce si nasconde tra i raggi del giorno.","Elio • Mi sveglio quando il cielo si riempie di stelle.","Leda • Cerco i miei figli."]
var room: Node3D
var lights := []
var stands := []
var racks := []
var piles := []
var glow: OmniLight3D
# Position, colour, strength and reach. A phone gives four lamps to a quarter
# of the hall: both crowns, the one of its side and the one of the bell.
const LAMPS := [[Vector3(0,6.4,-7.6),"ffaa66",6.4,21.],[Vector3(0,6.4,7.6),"ffaa66",6.4,21.],
	[Vector3(-13,3.2,0),"ff9850",4.4,11.5],[Vector3(13,3.2,0),"ff9850",4.4,11.5]]
var notes := 0
var choice := 0
var clock := 0.
var traced := false

func inside(game) -> bool:
	return absf(game.hero.position.z-CENTER.z)<60.

func entrance(game) -> bool:
	return game.salt.complete and not choice and not game.spirit and game.near(game.land.ABBEY,8.)

func store(data):
	data.set_value("archive","notes",notes)
	data.set_value("archive","choice",choice)

func restore(game,data):
	if game.salt.complete:
		notes = clampi(data.get_value("archive","notes",0),0,3)
		if notes==3:
			choice = clampi(data.get_value("archive","choice",0),0,2)
	if inside(game):
		if game.spirit or not game.salt.complete or choice:
			game.hero.position = game.land.ABBEY
		else:
			game.hero.position = walk(game.hero.position)

func walk(p: Vector3):
	var at := Vector3(clampf(p.x,-9,9),0,clampf(p.z-CENTER.z,-11,11))
	# Nobody walks through a bell frame.
	for site in SITES:
		var gap: Vector3 = at-(site-CENTER)
		if gap.length()<1.75:
			at = site-CENTER+(gap.normalized() if gap else Vector3.BACK)*1.75
	return CENTER+at

# A library under the abbey: stone walls, books to the beams, three bells on
# their frames and the great one over the altar.
func build(land):
	room = Node3D.new()
	land.add_child(room)
	room.position = CENTER
	var rng := RandomNumberGenerator.new()
	rng.seed = 1207
	land.shape(room,Vector3(0,-.32,0),Vector3(44,.5,42),"2f2a2c")
	for x in range(-10,11):
		for z in range(-10,11):
			var slab = land.shape(room,Vector3(x*2.05+.5*(absi(z)%2),-.09+rng.randf()*.02,z*1.98),Vector3(1.98,.16,1.91),["5a5868","625c68","5a5868","6b6878"][rng.randi()%4])
			slab.rotation = Vector3(rng.randf_range(-.004,.004),0,rng.randf_range(-.004,.004))
	for side in [-1,1]:
		walls(land,side)
		for i in 5:
			var p := Vector3(16.6*side,0,7.6*i-15.2)
			land.shape(room,p+Vector3.UP*.35,Vector3(2.2,.7,2.2),"5a5868")
			land.shape(room,p+Vector3.UP*.8,Vector3(1.9,.24,1.9),"6b6878",1)
			land.shape(room,p+Vector3.UP*4.9,Vector3(1.24,8.2,1.24),"74707e",1)
			for a in 4:
				var turn := a*PI/2.+PI/4.
				land.shape(room,p+Vector3(sin(turn)*.66,4.9,cos(turn)*.66),Vector3(.34,8.2,.34),"6b6878",1)
			land.shape(room,p+Vector3.UP*9.1,Vector3(1.9,.4,1.9),"625c68",1)
			land.shape(room,p+Vector3.UP*9.5,Vector3(2.3,.4,2.3),"5a5868")
			# Hammer beams carry the roof over the hall.
			land.shape(room,p+Vector3(-side*2.,10.1,0),Vector3(6.6,.56,.6),"422f30")
			land.shape(room,p+Vector3(-side*2.3,8.8,0),Vector3(3.9,.36,.4),"4a3332").rotation.z = -side*.68
			land.shape(room,p+Vector3(-side*8.2,13.3,0),Vector3(18.6,.5,.56),"422f30").rotation.z = -side*.36
			land.shape(room,p+Vector3(-side*5.2,11.3,0),Vector3(.44,2.3,.44),"4a3332")
		for i in 6:
			land.shape(room,Vector3(side*(2.+3.4*i),16.3-1.24*i,0),Vector3(.3,.3,41),"4a3332")
		land.shape(room,Vector3(side*10.6,13.85,0),Vector3(23.4,.3,42),"372b32").rotation.z = -side*.36
	for i in 5:
		land.shape(room,Vector3(0,12.2,7.6*i-15.2),Vector3(22,.44,.5),"422f30")
		land.shape(room,Vector3(0,14.4,7.6*i-15.2),Vector3(.44,4.2,.44),"4a3332")
	for side in [-1,1]:
		gable(land,side)
	study(land,rng)
	rug()
	for i in 4:
		belfry(land,i)
	for i in 3:
		seat(land,SITES[i]-CENTER,1.62)
	seat(land,ALTAR-CENTER+Vector3.UP*.04,2.05)
	land.scenery.settle(room)
	library(land,rng)
	for p in LAMPS:
		var fire := OmniLight3D.new()
		room.add_child(fire)
		fire.position = p[0]
		fire.light_color = Color(p[1])
		fire.light_energy = p[2]
		fire.omni_range = p[3]
		fire.omni_attenuation = .8
	# Moonlight and amber through the lancets, down to the flags.
	for i in 4:
		for side in [-1,1]:
			land.air.blade(room,Vector3(side*19.6,9.6,i*7.6-11.4),Vector3(side*9.4,.1,i*7.6-10.2),1.9,Color("2c8f98") if side<0 else Color("b0672a"),.40)
	for s in [-1,1]:
		land.air.blade(room,Vector3(s*2.6,7.6,-19.4),Vector3(s*3.4,.1,-7.5),1.7,Color("2c8f98"),.42)
	land.air.blade(room,Vector3(0,10.6,-19.2),Vector3(0,.1,-4.5),2.2,Color("4aa0ac"),.30)
	if not traced:
		bounce(land)
	glow = OmniLight3D.new()
	room.add_child(glow)
	glow.light_color = Color("ffb45e")
	glow.light_energy = 2.6
	glow.omni_range = 7.

# The light that bounces from floor to shelves, followed once by art/bounce.py.
# With the light of the rays, see rays.gd, it is followed at every moment.
func bounce(land,share:=2.5):
	var sheet: Image = preload("res://assets/materials/bounce.webp").get_image()
	if sheet.is_compressed():
		sheet.decompress()
	sheet.clear_mipmaps()
	sheet.convert(Image.FORMAT_RGB8)
	var slices: Array[Image] = []
	for side in 6:
		for z in 42:
			slices.append(sheet.get_region(Rect2i(z*44,side*17,44,17)))
	var grid := ImageTexture3D.new()
	grid.create(Image.FORMAT_RGB8,44,17,252,false,slices)
	land.scenery.lit.set_shader_parameter("bounce",grid)
	land.scenery.lit.set_shader_parameter("bounced",share)

# Long walls: shelves between the pillars, lancets above them.
func walls(land,side: int):
	for i in 6:
		var z := i*7.-17.5
		land.shape(room,Vector3(side*21.,5.4,z),Vector3(1.4,11.4,7.02),"515164")
		land.shape(room,Vector3(side*20.2,.5,z),Vector3(.5,1.,7.02),"454256")
		land.shape(room,Vector3(side*20.2,6.05,z),Vector3(.6,.3,7.02),"646072")
	for i in 4:
		var z := i*7.6-11.4
		land.shape(room,Vector3(side*20.22,8.4,z),Vector3(.3,4.9,2.4),"646072")
		var pane = land.shape(room,Vector3(side*20.04,8.35,z),Vector3(1.5,4.23,.05),"79fff1" if side<0 else "ffcb78")
		pane.rotation.y = PI/2.
		shelf(land,Transform3D(Basis(Vector3.UP,-side*PI/2.),Vector3(side*19.7,0,z)),5.6)
		if i%2:
			ladder(land,Vector3(side*18.6,0,z+1.1),side)

# Short walls: shelves, and a tall window to the north, a door to the south.
func gable(land,side: int):
	for i in 6:
		land.shape(room,Vector3(i*7.-17.5,5.4,side*20.6),Vector3(7.02,11.4,1.2),"515164")
		land.shape(room,Vector3(i*7.-17.5,.5,side*19.85),Vector3(7.02,1.,.5),"454256")
	for i in 5:
		land.shape(room,Vector3(0,11.6+i*1.,side*20.6),Vector3(32.-i*7.,1.04,1.2),"515164")
	for x in [-14.6,-8.9,8.9,14.6]:
		shelf(land,Transform3D(Basis(Vector3.UP,PI if side>0 else 0.),Vector3(x,0,side*19.4)),5.4)
	for s in [-1,1]:
		land.shape(room,Vector3(s*4.9,4.6,side*19.7),Vector3(1.2,9.2,1.1),"646072")
		land.shape(room,Vector3(s*4.9,9.3,side*19.7),Vector3(1.6,.4,1.5),"6b6878")
	if side<0:
		for s in [-1,0,1]:
			land.shape(room,Vector3(s*2.6,5.9-absi(s)*.5,-19.9),Vector3(2.2,5.1,.2),"646072")
			land.shape(room,Vector3(s*2.6,5.9-absi(s)*.5,-19.76),Vector3(1.6,4.23,.05),"79fff1" if s else "ffcb78")
		land.shape(room,Vector3(0,10.2,-19.8),Vector3(3.3,3.3,.2),"646072")
		land.shape(room,Vector3(0,10.2,-19.66),Vector3(2.72,2.72,.05),"79fff1","sphere")
		preload("res://passage.gd").light(room,Vector3(0,4.4,-16.6),Vector2(6.,9.),Color("6fa8c8")*.5,true)
	else:
		for i in 7:
			land.shape(room,Vector3((i-3)*.62,2.9,19.7),Vector3(.6,5.8,.3),"392b30" if i%2 else "422f30")
		for h in [.8,2.9,5.]:
			land.shape(room,Vector3(0,h,19.5),Vector3(4.2,.24,.12),"9a7554")
		for s in [-1,1]:
			land.shape(room,Vector3(s*2.5,3.2,19.6),Vector3(.7,6.4,.8),"6b6878")
		land.shape(room,Vector3(0,6.5,19.6),Vector3(5.8,.8,.9),"6b6878")

func shelf(land,at: Transform3D,wide: float):
	var put := func(where: Vector3,size: Vector3,tint: String):
		var part = land.shape(room,Vector3.ZERO,Vector3.ONE,tint)
		part.transform = at*Transform3D(Basis.from_scale(size),where)
	put.call(Vector3(0,2.8,-.36),Vector3(wide,5.6,.1),"372b32")
	for s in [-1,0,1]:
		put.call(Vector3(s*(wide*.5-.1),2.8,.05),Vector3(.2,5.7,.86),"4a3332")
	for j in 7:
		put.call(Vector3(0,.16+j*.88,.05),Vector3(wide,.1,.82),"64504a")
	put.call(Vector3(0,5.75,.08),Vector3(wide+.3,.26,1.),"633e32")
	racks.append([at,wide])

func ladder(land,at: Vector3,side: int):
	for s in [-1,1]:
		land.shape(room,at+Vector3(0,2.5,s*.3),Vector3(.09,5.4,.09),"795641").rotation.z = -side*.24
	for i in 9:
		land.shape(room,at+Vector3(side*(i-4)*.139,.42+i*.55,0),Vector3(.07,.06,.6),"6d554b")

# One batch holds the books of every shelf, another the loose papers.
func library(land,rng: RandomNumberGenerator):
	var dyes := ["4a1a1c","5c2a1e","2c3040","3a3322","2a3a30","4d3a26","59492f","30202e","6e5a38","3a2620"]
	var pieces := []
	for rack in racks:
		var wide: float = rack[1]
		for j in 6:
			var x := -wide*.5+.24
			while x<wide*.5-.26:
				if absf(x)<.16 or rng.randf()<.06:
					x += .2
					continue
				var w := rng.randf_range(.07,.17)
				var h := rng.randf_range(.46,.7)
				var lean := rng.randf_range(-.03,.03) if rng.randf()<.9 else .2
				var spot := Transform3D(Basis(Vector3.BACK,lean).scaled_local(Vector3(w,h,.5)),Vector3(x+w*.5,.22+j*.88+h*.5,.08+rng.randf()*.09))
				pieces.append([rack[0]*spot,Color(dyes[rng.randi()%dyes.size()])*rng.randf_range(1.6,2.8),0.])
				x += w+.012
	for p in piles:
		for j in p[1]:
			var size := Vector3(rng.randf_range(.36,.5),rng.randf_range(.07,.14),rng.randf_range(.46,.62))
			pieces.append([Transform3D(Basis(Vector3.UP,rng.randf_range(-.5,.5)).scaled_local(size),p[0]+Vector3.UP*(.06+j*.115)),Color(dyes[rng.randi()%dyes.size()])*rng.randf_range(1.7,3.),0.])
	# Neighbouring shelves share a batch, so that a phone lights them all.
	var parts := {}
	for one in pieces:
		var at: Vector3 = one[0].origin
		var key := int(at.x>0)+2*int(at.z>0)
		if not parts.has(key):
			parts[key] = []
		parts[key].append(one)
	for key in parts:
		land.scenery.draw_batch(room,[land.primitives["box"],false,false],parts[key])
	var sheets := []
	for i in 46:
		var a := rng.randf()*TAU
		var at := Vector3(sin(a)*rng.randf_range(4.,14.),.025+i*.0006,cos(a)*rng.randf_range(4.,16.))
		sheets.append([Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled_local(Vector3(.3,.008,.42)),at),Color("a8977a")*rng.randf_range(1.2,2.),0.])
	land.scenery.draw_batch(room,[land.primitives["box"],false,false],sheets)

# Reading tables with open books and candles, outside the walkable hall.
func study(land,rng: RandomNumberGenerator):
	var Hearth = preload("res://hearth.gd")
	for side in [-1,1]:
		for z in [-11.4,-3.8,3.8,11.4]:
			var at := Vector3(side*12.6,0,z)
			land.shape(room,at+Vector3.UP*.94,Vector3(1.5,.12,3.1),"6d554b")
			for s in [-1,1]:
				land.shape(room,at+Vector3(0,.46,s*1.2),Vector3(1.1,.92,.16),"4a3332")
				land.shape(room,at+Vector3(side*1.4,.26,s*.8),Vector3(.52,.52,.52),"4a3332",.8)
				piles.append([at+Vector3(side*.35,1.,s*1.05),rng.randi_range(2,6)])
				var page = land.shape(room,at+Vector3(-side*.1+s*.17,1.05,0),Vector3(.34,.03,.46),"d9c6a0")
				page.rotation.z = s*.16
			for i in 3:
				var foot := at+Vector3(-side*.5,1.,-.62+i*.13)
				var tall: float = [.3,.18,.24][i]
				land.shape(room,foot+Vector3(.05*(i%2),tall*.5,0),Vector3(.09,tall,.09),"e8dcc0",1)
				if i!=1:
					Hearth.flame(room,foot+Vector3(.05*(i%2),tall,0),Vector2(.16,.34),"warm",true)
			piles.append([at+Vector3(side*2.6,0,1.9),rng.randi_range(5,11)])
	# Two iron crowns with candles hang from the beams.
	for z in [-7.6,7.6]:
		var hub := Vector3(0,7.,z)
		land.shape(room,hub+Vector3.UP*2.7,Vector3(.07,5.,.07),"353038",1)
		for i in 12:
			var a := i*TAU/12.
			var rim := Vector3(sin(a),0,cos(a))*1.7
			land.shape(room,hub+rim,Vector3(.94,.16,.09),"353038").rotation.y = a
			if i%2==0:
				land.shape(room,hub+rim+Vector3.UP*.22,Vector3(.12,.3,.12),"e8dcc0",1)
				Hearth.flame(room,hub+rim+Vector3.UP*.37,Vector2(.24,.5),"warm",true)
		for i in 3:
			var a := i*TAU/3.
			var chain = land.shape(room,hub+Vector3(sin(a)*.85,.9,cos(a)*.85),Vector3(.04,2.5,.04),"353038",1)
			chain.rotation = Vector3(-cos(a)*.75,0,sin(a)*.75)

func rug():
	var cloth := StandardMaterial3D.new()
	cloth.albedo_texture = preload("res://assets/materials/rug.webp")
	cloth.roughness = .95
	cloth.metallic_specular = .15
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Folds across the runner, flat at the hem.
	var at := func(u: float,v: float):
		var lift := .03+.03*pow(maxf(0.,sin(v*23.+sin(u*4.)*1.3)),9.)*sin(u*PI)
		st.set_uv(Vector2(u,v*3.))
		st.set_normal(Vector3(0,1,-.5*cos(v*23.)*lift*8.).normalized())
		st.add_vertex(Vector3((u-.5)*3.5,lift,(v-.5)*31.))
	for i in 124:
		for j in 6:
			for c in [[0,0],[1,0],[0,1],[1,0],[1,1],[0,1]]:
				at.call((j+c[0])/6.,(i+c[1])/124.)
	var runner := MeshInstance3D.new()
	runner.mesh = st.commit()
	runner.material_override = cloth
	runner.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	room.add_child(runner)

# Worn bronze set in the floor around each bell.
func seat(land,at: Vector3,radius: float):
	land.shape(room,at+Vector3.UP*.01,Vector3(radius*2.,.045,radius*2.),"353038",1)
	for i in 28:
		var a := i*TAU/28.
		land.shape(room,at+Vector3(sin(a)*radius,.035,cos(a)*radius),Vector3(radius*.2,.03,.1),"9a7554").rotation.y = a
	for i in 12:
		var a := i*TAU/12.
		var slab = land.shape(room,at+Vector3(sin(a)*radius*.55,.028,cos(a)*radius*.55),Vector3(.3,.04,radius*.58),"625c68" if i%2 else "74707e")
		slab.rotation.y = a

func belfry(land,i: int):
	var great := i==3
	var p: Vector3 = (ALTAR if great else SITES[i])-CENTER
	var frame := Node3D.new()
	room.add_child(frame)
	frame.position = p
	stands.append(frame)
	var high := 5.6 if great else 3.25
	if great:
		land.shape(frame,Vector3(0,high+3.4,0),Vector3(.09,6.8,.09),"353038",1)
	else:
		for s in [-1,1]:
			land.shape(frame,Vector3(s*1.3,.16,0),Vector3(.42,.32,1.7),"4a3332")
			land.shape(frame,Vector3(s*1.3,1.72,0),Vector3(.28,3.4,.28),"422f30")
			for d in [-1,1]:
				land.shape(frame,Vector3(s*1.3,.72,d*.42),Vector3(.15,1.4,.15),"4a3332").rotation.x = d*.56
			land.shape(frame,Vector3(s*.95,2.95,0),Vector3(.16,.95,.18),"4a3332").rotation.z = s*.8
			land.shape(frame,Vector3(s*1.3,3.2,0),Vector3(.34,.1,.36),"9a7554")
		land.shape(frame,Vector3(0,3.42,0),Vector3(3.5,.3,.36),"422f30")
		land.shape(frame,Vector3(0,3.3,0),Vector3(.4,.1,.44),"353038")
	land.scenery.settle(frame,false)
	var bell := Node3D.new()
	frame.add_child(bell)
	bell.position.y = high
	lights.append(bell)
	var body := MeshInstance3D.new()
	body.mesh = preload("res://torre.gd").bronze_bell()
	body.material_override = preload("res://torre.gd").bronze()
	bell.add_child(body)
	body.scale = Vector3.ONE*(.62 if great else .5)
	body.position.y = -3.06*body.scale.y
	land.shape(bell,Vector3(0,-2.6*body.scale.y,0),Vector3(.07,3.2*body.scale.y,.07),"353038",1)
	land.shape(bell,Vector3(0,-2.98*body.scale.y,0),Vector3(.24,.3,.24),"9a7554","sphere")

func refresh(game):
	if inside(game) and not room:
		build(game.land)
	if room:
		room.visible = inside(game)
		show_bells(-1)

# The bells already in tune hang still. The great one comes down at the end.
func show_bells(hidden: int):
	for i in stands.size():
		stands[i].visible = i!=hidden and (i<3 or notes==3)

func tick(dt):
	clock += dt
	for i in lights.size():
		var swing := .3 if i==notes else .025
		lights[i].rotation.x = swing*sin(clock*2.1+i)
	if glow:
		var here: Vector3 = target()-CENTER
		glow.position = here+Vector3(0,3.9 if notes<3 else 3.4,.0)
		glow.light_energy = 2.5+.5*sin(clock*2.1+notes)+.2*sin(clock*13.)

func target():
	return SITES[notes] if notes<3 else ALTAR

func moon(game):
	return notes==1 or (notes==2 and game.village.choice==2)

func caption(game):
	if notes==3:
		return "Altare   •   F   Custodia (−3 danni subiti)   •   G   Canto (+8 Eco)"
	var clue: String = ["giorno","stelle","alba" if game.village.choice==1 else "notte"][notes]
	return "%s canta di %s   •   F   Sole   •   G   Luna   •   %d/3"%[NAMES[notes],clue,notes]

func journal():
	if choice:
		return "ARCHIVIO   •   "+("Custodia, −3 danni subiti" if choice==1 else "Canto, +8 potenza Eco")
	return "ARCHIVIO   •   F alla campana dell’abbazia. Voci accordate %d/3"%notes

func leave(game):
	game.hero.position = game.land.ABBEY
	game.facing = Vector3.BACK
	game.yaw = PI
	game.hero.rotation.y = PI
	game.cancel_motion()

func interact(game,alt):
	if not inside(game):
		if not entrance(game) or alt:
			return false
		game.hero.position = CENTER+Vector3.BACK*10
		game.yaw = 0
		game.hero.rotation.y = 0
		game.facing = Vector3.FORWARD
		game.cancel_motion()
		game.say("Archivio • Segui Orienta e accorda le tre campane.")
	elif not game.near(target(),2.8):
		game.say("Avvicinati alla meta con Orienta. Dal Diario puoi uscire.")
	elif notes==3:
		choice = 2 if alt else 1
		game.path.renown += 4
		leave(game)
		game.say("Fama +4 • "+journal())
	elif alt!=moon(game):
		game.say(LINES[notes] if notes!=2 else ("Leda • Cerco il sole." if not moon(game) else "Leda • Cerco la luna."))
	else:
		game.say(NAMES[notes]+" • La mia voce è tornata.")
		notes += 1
	return true

func frame_view(camera: Vector3,focus: Vector3) -> Vector3:
	var result := camera
	for axis in [0,2]:
		var limit := 15. if axis==0 else 17.
		var distance: float = result[axis]-CENTER[axis]
		if absf(distance)>limit:
			var edge: float = CENTER[axis]+signf(distance)*limit
			result = focus.lerp(result,(edge-focus[axis])/(result[axis]-focus[axis]))
	# A frame between the camera and the hero steps aside.
	var hidden := -1
	for i in 3:
		var p: Vector3 = SITES[i]+Vector3.UP*1.7
		var point := Geometry3D.get_closest_point_to_segment(p,result,focus)
		if (p-focus).dot(result-focus)>0 and p.distance_squared_to(point)<2.6:
			hidden = i
	show_bells(hidden)
	return result
