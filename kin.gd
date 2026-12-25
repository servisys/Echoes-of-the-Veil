extends RefCounted

# What each origin looks like: build, head, and the traits that still show
# under a helm. The heads are reshaped in art/kin.py.
const Beasts = preload("res://beasts.gd")
enum {HUMAN,ELF,DWARF,BEAST,DEAD}
# Told apart at a glance even from behind: tall and thin, squat, massive.
const BUILD := [Vector3(1.12,1.12,1.12),Vector3(1.0,1.235,1.0),Vector3(1.32,.90,1.30),Vector3(1.29,1.19,1.27),Vector3(1.03,1.17,1.03)]
const SKIN := [Color(1.,1.,1.),Color(.70,.84,1.42),Color(1.,.87,.8),Color.WHITE,Color(.62,.86,1.02)]
const HAIR := [Color("8a5230"),Color(1.35,1.9,2.6),Color("c04a1a"),Color.BLACK,Color.BLACK]
const IRIS := ["","9fd0ff","","ffb030","62ffd8"]
static var shapes := {}
static var paints := {}

static func shape(id: String) -> Mesh:
	if shapes.is_empty():
		var scene: Node3D = load("res://assets/characters/kin.glb").instantiate()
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

static func coat() -> Material:
	var fur: ShaderMaterial = Beasts.coat(true).duplicate()
	fur.set_shader_parameter("reach",.017)
	fur.set_shader_parameter("grain",210.)
	fur.set_shader_parameter("ghost",0.)
	fur.set_shader_parameter("comb",Vector3(0.,-.7,-.5))
	return fur

static func metal(tint: Color) -> Material:
	var m := StandardMaterial3D.new()
	m.albedo_color = tint
	m.metallic = .85
	m.roughness = .4
	return m

static func plain(tint: Color) -> Material:
	var m := StandardMaterial3D.new()
	m.albedo_color = tint
	m.roughness = .75
	return m

static func put(seat: Node3D,id: String,look: Material) -> Node3D:
	var mesh := MeshInstance3D.new()
	mesh.name = id
	mesh.mesh = shape(id)
	mesh.material_override = look
	mesh.extra_cull_margin = 1.
	seat.add_child(mesh)
	return mesh

# A head of its own shows whenever no helm covers it.
static func wear(look: Node3D,origin: int,helm: bool,job:=-1):
	var state := (job+1)*16+origin*2+int(helm)
	if look.kin==state:
		return
	look.kin = state
	for node in look.traits:
		node.free()
	look.traits.clear()
	look.tail = null
	look.scale = BUILD[origin]
	look.pieces.Helm.visible = false
	var Look = look.get_script()
	var seat: Node3D = look.strap("Head")
	look.traits.append(look.extras.pop_back())
	var tone := paint("skin%d"%origin,flesh.bind(SKIN[origin]))
	if not helm:
		put(seat,"Wrap",paint("wrap",plain.bind(Color("3a2a20"))))
		if origin==BEAST:
			var fur := paint("coat",coat)
			Beasts.fleece(seat,shape("Skin3"),fur)
		else:
			put(seat,"Skin%d"%origin,tone)
			put(seat,"Brows%d"%origin,paint("brows%d"%origin,func(): return Look.strands("man_brows",(HAIR[origin] if origin!=ELF else Color("c8cee0")).darkened(.35))))
		put(seat,"Eyes%d"%origin,paint("eyes%d"%origin,func():
			var iris := StandardMaterial3D.new()
			iris.albedo_texture = Look.texture("mira_eyes")
			iris.roughness = .2
			if IRIS[origin]:
				iris.albedo_color = Color(IRIS[origin])
				iris.emission_enabled = true
				iris.emission = Color(IRIS[origin])
				iris.emission_texture = iris.albedo_texture
				iris.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
				iris.emission_energy_multiplier = 1.6
			return iris))
		# A hood hides the hair, a hat only its top.
		if HAIR[origin]!=Color.BLACK and job!=2:
			put(seat,"Hair%d"%origin,paint("hair%d"%origin,func(): return Look.strands("mira_hair" if origin==ELF else "man_hair",HAIR[origin])))
	match origin:
		HUMAN:
			# The road on their back: a bedroll and a flask.
			var belt: Node3D = look.strap("pelvis")
			look.traits.append(look.extras.pop_back())
			Look.Calling.put(belt,"Road",Color.WHITE)
		ELF:
			var ears := put(seat,"Ears1",tone)
			ears.scale = Vector3(1.32,1.,1.)
			if helm or job==2:
				# Long hair falls out from under the helm.
				var mane := put(seat,"Hair1",paint("hair1",func(): return Look.strands("mira_hair",HAIR[ELF])))
				mane.scale = Vector3(.96,.93,1.)
				mane.position = Vector3(0.,.02,-.045)
		DWARF:
			# Under a helm the beard hangs from the chin guard.
			var chin := Node3D.new()
			seat.add_child(chin)
			chin.position = Vector3(0.,-.075,.05) if helm else Vector3.ZERO
			put(chin,"Beard2",paint("beard",flesh.bind(Color(1.45,.62,.32))))
			put(chin,"Braid2",paint("braid",plain.bind(Color("7a3214"))))
			put(chin,"Ring2",paint("ring",metal.bind(Color("d9a04a"))))
			# The same braids, long, down the back.
			var nape := Node3D.new()
			seat.add_child(nape)
			nape.scale = Vector3(1.5,1.7,1.4)
			nape.position = Vector3(0.,-1.08,.015)
			nape.rotation.y = PI
			put(nape,"Braid2",paint("braid",plain.bind(Color("7a3214"))))
			put(nape,"Ring2",paint("ring",metal.bind(Color("d9a04a"))))
		BEAST:
			# Ears stand through the helm rather than vanish in it.
			var ears := Beasts.fleece(seat,shape("Tuft3"),paint("coat",coat))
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
			look.tail.scale = Vector3.ONE*.72
			Beasts.fleece(look.tail,Beasts.form("WolfTail"),paint("coat",coat))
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
	for node in look.traits:
		for part in node.find_children("*","GeometryInstance3D",true,false):
			part.set_meta("shown",true)
