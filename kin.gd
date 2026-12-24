extends RefCounted

# What each origin looks like: build, head, and the traits that still show
# under a helm. The heads are reshaped in art/kin.py.
const Beasts = preload("res://beasts.gd")
enum {HUMAN,ELF,DWARF,BEAST,DEAD}
const BUILD := [Vector3(1.12,1.12,1.12),Vector3(1.06,1.17,1.06),Vector3(1.14,.94,1.14),Vector3(1.18,1.14,1.18),Vector3(1.07,1.14,1.07)]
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
static func wear(look: Node3D,origin: int,helm: bool):
	var state := origin*2+int(helm)
	if look.kin==state:
		return
	look.kin = state
	for node in look.traits:
		node.free()
	look.traits.clear()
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
		if HAIR[origin]!=Color.BLACK:
			put(seat,"Hair%d"%origin,paint("hair%d"%origin,func(): return Look.strands("mira_hair" if origin==ELF else "man_hair",HAIR[origin])))
	match origin:
		ELF:
			if helm:
				put(seat,"Ears1",tone)
		DWARF:
			# Under a helm the beard hangs from the chin guard.
			var chin := Node3D.new()
			seat.add_child(chin)
			chin.position = Vector3(0.,-.075,.05) if helm else Vector3.ZERO
			put(chin,"Beard2",paint("beard",flesh.bind(Color(1.45,.62,.32))))
			put(chin,"Braid2",paint("braid",plain.bind(Color("7a3214"))))
			put(chin,"Ring2",paint("ring",metal.bind(Color("d9a04a"))))
		BEAST:
			# Ears stand through the helm rather than vanish in it.
			var ears := Beasts.fleece(seat,shape("Tuft3"),paint("coat",coat))
			if helm:
				ears.scale = Vector3(1.32,1.1,1.1)
				ears.position = Vector3(0.,-.115,-.01)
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
	for node in look.traits:
		for part in node.find_children("*","GeometryInstance3D",true,false):
			part.set_meta("shown",true)
