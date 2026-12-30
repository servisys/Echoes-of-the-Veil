extends RefCounted

# What each origin looks like: head and the traits that still show under a
# helm. The body is in figure.gd, what the player chooses in visage.gd. The
# heads are reshaped in art/kin.py and art/visage.py.
const Visage = preload("res://visage.gd")
const Beasts = preload("res://beasts.gd")
enum {HUMAN,ELF,DWARF,BEAST,DEAD,ORC,GOBLIN,HILL,IRON,HALFELF,HALFORC,TROLL}
static var shapes := {}
static var paints := {}

static func shape(id: String) -> Mesh:
	if shapes.is_empty():
		for file in ["kin","races"]:
			var scene: Node3D = load("res://assets/characters/%s.glb"%file).instantiate()
			for mesh: MeshInstance3D in scene.find_children("*","MeshInstance3D",true,false):
				shapes[String(mesh.name)] = mesh.mesh
			scene.free()
	return shapes.get(id)

static func paint(id: String,make: Callable) -> Material:
	if not paints.has(id):
		paints[id] = make.call()
	return paints[id]

static func flesh(tint: Color) -> Material:
	var m: StandardMaterial3D = load("res://champion.gd").surface("smith").duplicate()
	m.albedo_color = tint
	m.vertex_color_use_as_albedo = true
	m.emission = Color(m.emission.r*minf(1.,tint.r),m.emission.g*minf(1.,tint.g),m.emission.b*minf(1.,tint.b))
	return m

static func coat(tint: Color) -> Material:
	var fur: ShaderMaterial = Beasts.coat(true).duplicate()
	fur.set_shader_parameter("reach",.017)
	fur.set_shader_parameter("grain",210.)
	fur.set_shader_parameter("ghost",0.)
	fur.set_shader_parameter("comb",Vector3(0.,-.7,-.5))
	fur.set_shader_parameter("dye",Vector3(tint.r,tint.g,tint.b))
	# Grey, white and black coats would keep the orange of the first.
	var warm := tint.b<=tint.r
	fur.set_shader_parameter("fade",0. if warm else .85)
	if not warm:
		fur.set_shader_parameter("dye",Vector3(1.50,1.36,1.12) if tint.r>1. else Vector3(tint.r,tint.r,tint.r)*1.25+Vector3(0.,0.,.06))
	return fur

static func metal(tint: Color) -> Material:
	var m := StandardMaterial3D.new()
	m.albedo_color = tint
	m.metallic = .85
	m.roughness = .4
	return m

# Tusks painted point by point, from the gum to the worn tip.
static func horn() -> Material:
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.roughness = .38
	m.metallic_specular = .6
	return m

static func plain(tint: Color) -> Material:
	var m := StandardMaterial3D.new()
	m.albedo_color = tint
	m.roughness = .75
	return m

static func put(seat: Node3D,id: String,look: Material,form: Mesh=null) -> Node3D:
	var mesh := MeshInstance3D.new()
	mesh.name = id
	mesh.mesh = form if form else shape(id)
	mesh.material_override = look
	mesh.extra_cull_margin = 1.
	seat.add_child(mesh)
	return mesh

# A head of its own shows whenever no helm covers it.
static func wear(look: Node3D,origin: int,helm: bool,job:=-1,list:=[]):
	if list.is_empty():
		list = Visage.plain()
	var state := [job,origin,helm,list]
	if look.kin==state:
		return
	look.kin = state.duplicate(true)
	for node in look.traits:
		node.free()
	look.traits.clear()
	look.tail = null
	look.pieces.Helm.visible = false
	var Look = look.get_script()
	var seat: Node3D = look.strap("Head")
	look.traits.append(look.extras.pop_back())
	var woman: bool = list[Visage.SEX]==1
	var tone := Visage.skin(list,origin)
	var dye := Visage.dye(list,origin)
	var style := Visage.style(list,origin)
	var pelt: Color = Visage.FLESH[BEAST][list[Visage.SKIN]]
	var fur := paint("coat%d"%list[Visage.SKIN],coat.bind(pelt)) if origin==BEAST else null
	if Visage.SCULPTED.has(origin):
		var Garb = Look.Garb
		if not Garb.skin_:
			Garb.piece("HdHood")
		var nape := MeshInstance3D.new()
		nape.name = "Neck"
		nape.mesh = Visage.neck(origin,list[Visage.SEX],Garb.skin_)
		nape.skin = look.bound("garb",Garb.skin_)
		nape.material_override = tone
		look.skeleton.add_child(nape)
		nape.skeleton = NodePath("..")
		look.traits.append(nape)
	if not helm:
		var scarf: Color = Look.Garb.scarf(look.gear[6]) if look.gear else Color("3a2a20")
		put(seat,"Wrap",paint("wrap"+scarf.to_html(),plain.bind(scarf)))
		var face := Visage.part("Skin",origin,list)
		if origin==BEAST:
			Beasts.fleece(seat,face,fur)
		else:
			put(seat,"Skin",tone,face)
		if origin!=BEAST and not Visage.SCULPTED.has(origin):
			put(seat,"Brows",paint("brows%d%s"%[int(woman),dye.to_html()],func():
				var hairs: StandardMaterial3D = Look.strands("mira_brows" if woman else "man_brows",dye.darkened(.35))
				if woman:
					hairs.alpha_scissor_threshold = .12
				return hairs),Visage.part("Brows",origin,list))
		var iris_: String = Visage.IRISES[origin][list[Visage.IRIS]]
		# The eyes of the living take a colour, those of the other origins shine.
		var living := origin in [HUMAN,DWARF,ORC,HILL,HALFELF,HALFORC]
		put(seat,"Eyes",Visage.gaze(list,origin,living) if Visage.SCULPTED.has(origin) else paint("eyes%s%s"%[living,iris_ if not living or list[Visage.IRIS]>0 else ""],func():
			var iris := StandardMaterial3D.new()
			iris.albedo_texture = Look.texture("mira_eyes")
			iris.roughness = .06
			iris.metallic_specular = .8
			if living and list[Visage.IRIS]>0:
				iris.albedo_texture = stained(Color(iris_))
			elif not living:
				iris.albedo_color = Color(iris_)
				iris.emission_enabled = true
				iris.emission = Color(iris_)
				iris.emission_texture = iris.albedo_texture
				iris.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
				iris.emission_energy_multiplier = 1.6
			return iris),Visage.part("Eyes",origin,list))
		# A hat hides the top of the hair. Under a hood it lies close to the
		# head, but a forehead without any looks shaven.
		if style!=Visage.BALD:
			var hair := put(seat,"Hair",Visage.locks(dye,Look.Calling.brim(job)),Visage.hair(style,list[Visage.SEX],origin))
			hair.transform = Visage.crown(origin)
			if job==2:
				hair.transform = Transform3D(Basis.from_scale(Vector3(.97,.98,.97)),Vector3(0.,.032,-.002))*hair.transform
	if helm and style in [7,8,9,Visage.OWN]:
		# Long hair falls out from under the helm.
		var fall := put(seat,"Mane",Visage.locks(dye,1.60),Visage.hair(style,list[Visage.SEX],origin))
		fall.transform = Transform3D(Basis.from_scale(Vector3(.96,.93,1.)),Vector3(0.,.02,-.045))*Visage.crown(origin)
	if not woman:
		bristle(seat,origin,helm,list,dye)
	match origin:
		HUMAN:
			# The road on their back: a bedroll and a flask.
			var belt: Node3D = look.strap("pelvis")
			look.traits.append(look.extras.pop_back())
			Look.Calling.put(belt,"Road",Color.WHITE)
		ELF:
			# Under a helm or a hood the ears stand out of it.
			if helm or job==2:
				put(seat,"Ears1",flesh_(list,ELF)).scale = Vector3(1.32,1.,1.)
		DWARF:
			# The same braids, long, down the back.
			var nape := Node3D.new()
			seat.add_child(nape)
			nape.scale = Vector3(1.5,1.7,1.4)
			nape.position = Vector3(0.,-1.08,.015)
			nape.rotation.y = PI
			braids(nape,dye)
		BEAST:
			# Ears stand through the helm rather than vanish in it.
			var ears := Beasts.fleece(seat,shape("Tuft3"),fur)
			if helm:
				ears.scale = Vector3(1.55,1.35,1.2)
				ears.position = Vector3(0.,-.56,-.01)
			elif job in [1,2]:
				ears.scale = Vector3(1.55,1.35,1.2)
				ears.position = Vector3(0.,-.56,-.01)
			var rump: Node3D = look.strap("pelvis")
			look.traits.append(look.extras.pop_back())
			look.tail = Node3D.new()
			rump.add_child(look.tail)
			look.tail.position = Vector3(0.,1.,-.17)
			look.tail.rotation = Vector3(-.25,PI,0.)
			# Tail and mane take the colours of the coat.
			var brush := Visage.locks(Color(pelt.r*.58,pelt.g*.33,pelt.b*.17))
			put(look.tail,"Tail",brush,Visage.tuft("tail3")).rotation.y = PI
			put(seat,"Ruff",brush,Visage.tuft("ruff3%d"%int(woman)))
		DEAD:
			# The keepers of the border carry a light for those who cross it.
			var hip: Node3D = look.strap("pelvis")
			look.traits.append(look.extras.pop_back())
			var lamp := Node3D.new()
			lamp.name = "Lantern"
			hip.add_child(lamp)
			lamp.position = Vector3(.262,.80,.115)
			lamp.scale = Vector3.ONE*.36
			for part in ["Lamp","LampGlow"]:
				var mesh := MeshInstance3D.new()
				mesh.mesh = Look.prop("name",part)
				mesh.material_override = Look.surface("name") if part=="Lamp" else paint("wisp",func(): return Look.ember(Color("4dffd0")))
				lamp.add_child(mesh)
			# Two cold flames keep them company, above the shoulders.
			var back: Node3D = look.strap("spine_03")
			look.traits.append(look.extras.pop_back())
			for side in [-1,1]:
				preload("res://passage.gd").light(back,Vector3(side*.31,1.66+.05*side,-.10),Vector2(.17,.30),Color("4dffd0"),false)
		ORC:
			# Tusks part the lips, and come out under the edge of a helm.
			put(seat,"Fangs",paint("fangs",horn),Visage.part("Fangs",origin,list))
			hang(seat,ORC,helm or job==2,list,1.32)
		GOBLIN:
			# No helm was ever made for these ears.
			hang(seat,GOBLIN,helm or job==2,list,1.12)
			put(seat,"Rings6",paint("ring",metal.bind(Color("d9a04a"))))
		HILL:
			# Whoever leaves the hills takes the pan along.
			var hook: Node3D = look.strap("pelvis")
			look.traits.append(look.extras.pop_back())
			var pan := put(hook,"Pan7",paint("pan",metal.bind(Color("4a4440"))))
			pan.position = Vector3(-.13,.90,-.195)
			pan.rotation = Vector3(.10,0.,2.75)
		IRON:
			# They cap their tusks with the iron they forge.
			put(seat,"Fangs",paint("fangs",horn),Visage.part("Fangs",origin,list))
			hang(seat,IRON,helm or job==2,list,1.32)
		HALFELF:
			hang(seat,HALFELF,helm or job==2,list,1.32)
		HALFORC:
			if Visage.SCULPTED.has(origin):
				put(seat,"Fangs",paint("fangs",horn),Visage.part("Fangs",origin,list))
			else:
				put(seat,"Tusks2",paint("tusk",plain.bind(Color("d8c9a4"))))
			hang(seat,HALFORC,helm or job==2,list,1.32)
		TROLL:
			if Visage.SCULPTED.has(origin):
				put(seat,"Fangs",paint("fangs",horn),Visage.part("Fangs",origin,list))
			else:
				put(seat,"Tusks%d"%(4 if woman else 3),paint("tusk",plain.bind(Color("d8c9a4"))))
			hang(seat,TROLL,helm or job==2,list,1.12)
	for node in look.traits:
		for part in node.find_children("*","GeometryInstance3D",true,false):
			part.set_meta("shown",true)

# Ears that come out of a helm or a hood. Without one the head has its own.
static func hang(seat: Node3D,origin: int,covered: bool,list: Array,wide: float):
	if covered:
		put(seat,"Ears%d"%origin,flesh_(list,origin)).scale = Vector3(wide,1.,1.)

# Beards hang from the chin guard under a helm.
static func bristle(seat: Node3D,origin: int,helm: bool,list: Array,dye: Color):
	if Visage.BEARDS[origin].is_empty():
		return
	var kind: String = Visage.BEARDS[origin][list[Visage.BEARD]]
	if kind=="Nessuna" or helm and kind=="Corta":
		return
	var chin := Node3D.new()
	chin.name = "Chin"
	seat.add_child(chin)
	chin.position = Vector3(0.,-.075,.05) if helm else Vector3.ZERO
	put(chin,"Beard",Visage.locks(dye),Visage.whiskers(kind,origin))

static func braids(seat: Node3D,dye: Color):
	put(seat,"Braid2",paint("braid"+dye.to_html(),plain.bind(dye.darkened(.35))))
	put(seat,"Ring2",paint("ring",metal.bind(Color("d9a04a"))))

# These ears come from the smith's head, whatever the face: from his skin to
# that of the people.
static func flesh_(list: Array,origin: int) -> Material:
	var bare := Visage.bareness(list,origin)
	var his: Vector3 = Visage.SCULPTED[HUMAN]
	return paint("ears%d%d"%[origin,list[Visage.SKIN]],flesh.bind(Color(bare.r/his.x,bare.g/his.y,bare.b/his.z)))

# The picture of the eye with an iris of another colour. The white and the
# pupil have no colour of their own, so they stay as they are.
static func stained(tint: Color) -> Texture2D:
	var image: Image = load("res://champion.gd").texture("mira_eyes").get_image()
	if image.is_compressed() and image.decompress()!=OK:
		return load("res://champion.gd").texture("mira_eyes")
	image.convert(Image.FORMAT_RGB8)
	image.clear_mipmaps()
	for y in image.get_height():
		for x in image.get_width():
			var c := image.get_pixel(x,y)
			var much := smoothstep(.18,.42,c.s)*smoothstep(.04,.14,c.v)
			if much>0.:
				image.set_pixel(x,y,c.lerp(tint*clampf(c.v*2.1,0.,1.5),much))
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)
