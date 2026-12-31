extends Node3D

# Skinned character shown in place of the procedural figure. The figure keeps
# running underneath: it owns the timers, the hitboxes and the attachment nodes.
const Foley = preload("res://foley.gd")
# Guardians share the hero's skeleton and clips. Colour of what glows in them.
const FOES := {"pine":"ff6a1c","rune":"35e4ff","bell":"ff6a18","name":"ff9a2c","dusk":"62b4ff","husk":"d2e6ff","grave":"d2e6ff","herald":"ffb45e","king":"ff8a3a"}
const FOLK := ["mira","smith","ferry"]
const CASTERS := ["rune","name","dusk"]
const PIECES = ["Resident","Armour","Cloak","Leg-1","Leg1","Arm-1","Arm1"]
const LOOPS = ["Idle","Walk","Jog","Sprint","Guard","Wait","Talk"]
const CLOTH = ["ffffff","7f86e8","b06a86","6fae8c","e8d2a0","8a7ab0"]
# Frames per second of the authored clips.
const FPS := 30.
const STRIKE := .4
const CONTACT := .13
static var materials := {}
var kind := ""
var player: AnimationPlayer
var skeleton: Skeleton3D
var grip: BoneAttachment3D
var weapon: Node3D
# Colour cast and glow of a guardian that borrows another one's body.
var dye := Color.WHITE
var hair := Color("a5583a")
var light := ""
var cape: MeshInstance3D
var clip := ""
var previous_strike := 0.
var previous_cast := 0.
var previous_recoil := 0.
var previous_brace := 0.
var action := 0.
var refresh := 0.
var pieces := {}
var staff: Node3D
var gear := []
# Weapon, helm and armour found in the field, by catalogue index.
var trophies := []
# Which places of the body show the clothes of the class: chest, hands, legs,
# feet and weapon. The player earns them by finding things (outfit); everybody
# else is born dressed.
var clad := [true,true,true,true,true]
# The same for the cloak and the hat: a piece, "own" for the one of the class.
var hat := "own"
var cloaked := true
var extras := []
# Skinned clothes over the body, and one stone for each hand with two rings.
var garb := []
var gems := []
# What the player's own head was last made for, empty for borrowed bodies.
var kin := []
# Size of the whole figure, see figure.gd.
var stature := 1.12
# Without hood, hat or crown: the page of the looks shows the hair.
var bare := false
var traits := []
# Class gear and what it was last dressed for. Pieces of Calling.
var calling := []
var badges := []
var left: BoneAttachment3D
var tail: Node3D
var wag := 0.
const Kin = preload("res://kin.gd")
const Calling = preload("res://calling.gd")
const Garb = preload("res://garb.gd")
const Figure = preload("res://figure.gd")
const Loot = preload("res://loot.gd")
# Cuirass tint and skirt colour of each found armour.
const PLATE := {10:["e6a672","4a3524"],11:["b08a6c","35302c"],12:["bfe2ff","1c3350"],13:["767078","2b2622"],14:["4a4044","1b1214"],36:["e0b45a","2a1c10"]}
static var finds := {}
# Cast of the gloves, trousers and earrings that share a model.
const DYE := {16:"d8d4d0",17:"6f9cff",18:"6a5450",22:"8f8cff",23:"ff9f70",25:"d8e8ff",26:"6f6a78",27:"5a4a4a",28:"7fb8b0",29:"4fd8c4",30:"b98d6a",31:"ffc860",32:"6fe0d0",33:"ffd9a0",34:"9a7fd8",35:"5fc8b8",37:"b98d6a",38:"ff9a80",39:"e8f4ff"}
# Lobes of the ears in the rest pose, left and right.
const LOBE := Vector3(.081,1.588,.026)
# Shown in co-op, where the solo equipment does not apply.
const FULL := [1,1,0,0,2,0,-1]
const CHARMS := ["65c8cd","e2304a","ffb42e"]
const RINGS := ["ffb03a","8fd4ff","e08a4a","e2263c","c08bff","74e08c"]
# Enemy telegraph, 0..1 while a blow is being prepared.
var casting := -1.
var straining := false
var blaze: StandardMaterial3D
var ardour := 0.
var sweeping := false
var spread := 0.
var soles := Vector2i.ZERO
var opening := 0.
# Travel direction in the character's own frame, for sidesteps and backpedal.
var course := Vector3.ZERO
var lean := 0.
var waist := -1
# Hit stop and push-back, in seconds and metres of the actor's own frame.
var pause := 0.
var shove := Vector3.ZERO
# Finishing blow chosen for the hero, or the way this body falls.
var move := ""
var ending := ""
# Bones that are no longer there.
var lost := {}
# The trunk gives way where it is struck and swings back.
var sway := Vector3.ZERO
var swing := Vector3.ZERO
var ribs := Vector2i(-1,-1)
var last_tip := Vector3.ZERO
var stroke := Vector3.ZERO
var bloody := 0.
var smear: ShaderMaterial
var gory := 0.
var grime: ShaderMaterial
var soiled := false
# How the figure sits while it rides, see sit().
var saddle := {}

static func texture(name: String) -> Texture2D:
	return load("res://assets/characters/%s.webp"%name)

static func surface(name: String) -> StandardMaterial3D:
	if materials.has(name):
		return materials[name]
	var m := StandardMaterial3D.new()
	m.albedo_texture = texture(name+"_color")
	m.normal_enabled = true
	m.normal_texture = texture(name+"_normal")
	var orm := texture(name+"_orm")
	m.roughness_texture = orm
	m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	m.metallic = 1.
	m.metallic_texture = orm
	m.metallic_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_BLUE
	m.rim_enabled = true
	# A faint self light keeps faces and steel readable against the night.
	m.emission_enabled = true
	m.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
	m.emission_texture = m.albedo_texture
	m.emission = Color(.42,.44,.52) if name=="pine" else (Color(.36,.38,.46) if FOES.has(name) else Color(.2,.21,.25))
	# A cold edge parts whoever fights from the dark behind.
	m.rim = .85
	m.rim_tint = .22
	materials[name] = m
	return m

static func attach(actor: Node3D,model: String,dye:=Color.WHITE,light:="",hair:=Color("a5583a")):
	var look = load("res://champion.gd").new()
	look.name = "Look"
	look.kind = model
	look.dye = dye
	look.hair = hair
	look.light = light if light else FOES.get(model,"")
	actor.add_child(look)
	look.build()
	look.scale = Vector3.ONE*(1.12 if model=="hero" else 1.1)
	look.veil(actor)
	return look

# Read from disk once and kept: enemies come and go all the time.
static var models := {}
static func read(id: String) -> PackedScene:
	if not models.has(id):
		models[id] = load("res://assets/characters/%s.glb"%id)
	return models[id]

func build():
	var scene: Node3D = read(kind).instantiate()
	add_child(scene)
	# Blender characters face +Z after conversion. The game walks toward -Z.
	scene.rotation.y = PI
	skeleton = scene.find_children("*","Skeleton3D",true,false)[0]
	player = scene.find_children("*","AnimationPlayer",true,false)[0] if not FOES.has(kind) else borrow(scene)
	if (kind=="hero" or FOES.has(kind)) and not player.has_animation("Reap"):
		school()
	player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	for id in player.get_animation_list():
		player.get_animation(id).loop_mode = Animation.LOOP_LINEAR if id in LOOPS else Animation.LOOP_NONE
	for mesh: MeshInstance3D in scene.find_children("*","MeshInstance3D",true,false):
		mesh.extra_cull_margin = 1.
		match String(mesh.name):
			"Body":
				mesh.material_override = skin()
			"Glow":
				mesh.material_override = ember(Color(light))
			"Face":
				mesh.material_override = surface(kind)
			"Mira":
				mesh.material_override = skin()
			"Hero","Pine":
				pieces[String(mesh.name)] = mesh
				mesh.material_override = surface(kind)
			"Boots","Arms","Shoulders","Mantle","Helm","Skirt":
				pieces[String(mesh.name)] = mesh
				mesh.mesh = preload("res://bulk.gd").grown(mesh.mesh,String(mesh.name))
				mesh.material_override = surface(kind)
			"Shoes":
				pieces.Shoes = mesh
				var leather := StandardMaterial3D.new()
				leather.albedo_color = Color("33241a")
				leather.roughness = .82
				mesh.material_override = leather
			"Amulet":
				pieces.Amulet = mesh
				var gold := StandardMaterial3D.new()
				gold.albedo_color = Color("c79a55")
				gold.metallic = .9
				gold.roughness = .38
				mesh.material_override = gold
			"Gem","ArmGem":
				pieces[String(mesh.name)] = mesh
			"Cape":
				cape = mesh
				var fabric := ShaderMaterial.new()
				fabric.shader = load("res://mantle.gdshader")
				for map in ["color","normal","orm"]:
					fabric.set_shader_parameter(map+"_map",texture("cape_"+map))
				mesh.material_override = fabric
			"Embers":
				var ember := StandardMaterial3D.new()
				ember.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				ember.albedo_color = Color(2.4,.55,.14)
				mesh.material_override = ember
			"Hair":
				mesh.material_override = strands("mira_hair" if kind=="mira" else "man_hair",hair)
			"Brows":
				mesh.material_override = strands("mira_brows" if kind=="mira" else "man_brows",hair.darkened(.35))
			"Eyes":
				var iris := StandardMaterial3D.new()
				iris.albedo_texture = texture("mira_eyes")
				iris.roughness = .2
				mesh.material_override = iris
	if kind in ["hero","pine"]:
		grip = BoneAttachment3D.new()
		skeleton.add_child(grip)
		grip.bone_name = "hand_r"
		weapon = read(kind+"_weapon").instantiate()
		grip.add_child(weapon)
		hold(weapon)
		for mesh in weapon.find_children("*","MeshInstance3D",true,false):
			mesh.material_override = surface("sword" if kind=="hero" else "axe")
	if kind in ["rune","bell","name","dusk","husk","grave","herald","king"]:
		grip = BoneAttachment3D.new()
		skeleton.add_child(grip)
		grip.bone_name = "hand_r"
		weapon = Node3D.new()
		grip.add_child(weapon)
		hold(weapon)
		arm("Weapon")
	if kind=="hero":
		staff = read("hero_staff").instantiate()
		grip.add_child(staff)
		hold(staff)
		for mesh: MeshInstance3D in staff.find_children("*","MeshInstance3D",true,false):
			mesh.material_override = jewel(Color("79d8e6")) if String(mesh.name)=="Stone" else surface("staff")
		dress(FULL)
		bear([])
	waist = skeleton.find_bone("spine_01")
	ribs = Vector2i(skeleton.find_bone("spine_02"),skeleton.find_bone("neck_01"))
	soles = Vector2i(skeleton.find_bone("foot_l"),skeleton.find_bone("foot_r"))
	play("Wait" if kind in FOLK else "Idle",0.)
	player.advance(0.)

# Finishing blows and deaths, made in art/combat.py for the shared skeleton.
func school():
	var scene: Node3D = read("combat").instantiate()
	var source: AnimationPlayer = scene.find_children("*","AnimationPlayer",true,false)[0]
	var shared := player.get_animation_library("")
	for id in source.get_animation_list():
		if not shared.has_animation(id):
			shared.add_animation(id,source.get_animation(id))
	scene.free()

func skin() -> StandardMaterial3D:
	if dye==Color.WHITE:
		return surface(kind)
	var key := kind+str(dye)
	if not materials.has(key):
		var m: StandardMaterial3D = surface(kind).duplicate()
		m.albedo_color = dye
		# The self light follows the dye, or a dark cloth would glow.
		m.emission = Color(m.emission.r*minf(1.,dye.r),m.emission.g*minf(1.,dye.g),m.emission.b*minf(1.,dye.b))
		materials[key] = m
	return materials[key]

# Loose parts of a guardian: weapon, halo, wing, lantern.
static func prop(model: String,id: String) -> Mesh:
	var key := model+"/"+id
	if not finds.has(key):
		var scene: Node3D = load("res://assets/characters/%s_props.glb"%model).instantiate()
		for mesh: MeshInstance3D in scene.find_children("*","MeshInstance3D",true,false):
			finds[model+"/"+String(mesh.name)] = mesh.mesh
		scene.free()
	return finds.get(key)

func arm(id: String,model:=kind):
	for child in weapon.get_children():
		child.free()
	mount(weapon,model,id)

func mount(parent: Node3D,model: String,id: String) -> Node3D:
	for part in ["","Glow"]:
		var shape := prop(model,id+part)
		if not shape:
			continue
		var mesh := MeshInstance3D.new()
		mesh.mesh = shape
		mesh.set_meta("shown",true)
		mesh.material_override = ember(Color(light)) if part else (skin() if model==kind else surface(model))
		if id=="Wing":
			mesh.material_override = mesh.material_override.duplicate()
			mesh.material_override.cull_mode = BaseMaterial3D.CULL_DISABLED
		parent.add_child(mesh)
	return parent

static func strands(name: String,tint: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = texture(name)
	m.albedo_color = tint
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.alpha_scissor_threshold = .42
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.roughness = .55
	return m

# The guardian shares the hero's skeleton and clips.
func borrow(scene: Node3D) -> AnimationPlayer:
	var donor: Node3D = read("hero").instantiate()
	var source: AnimationPlayer = donor.find_children("*","AnimationPlayer",true,false)[0]
	var copy := AnimationPlayer.new()
	for id in source.get_animation_library_list():
		copy.add_animation_library(id,source.get_animation_library(id))
	scene.add_child(copy)
	copy.root_node = NodePath("..")
	donor.free()
	return copy

# Weapons are modelled along +Y with the grip at the origin. They are shown
# broader than they were made, so that they read from afar; edge() and every
# reach stay as they were.
const BULK := Vector3(1.3,1.1,1.3)
func hold(item: Node3D):
	item.transform = Transform3D(Basis(Vector3.RIGHT,PI/2.).scaled_local(BULK),Vector3(-.03,.085,0.))

# Keep the old geometry for logic and tests, but out of every camera and shadow.
func veil(actor: Node3D):
	for id in PIECES:
		if actor.has_node(id):
			hush(actor.get_node(id))

func hush(node: Node):
	if node.has_meta("shown"):
		return
	if node is VisualInstance3D:
		node.layers = 0
	for child in node.get_children():
		hush(child)

func play(id: String,blend:=.16,from:=-1.):
	if clip==id and from<0.:
		return
	clip = id
	if from>=0.:
		player.stop(true)
	player.play(id,blend)
	if from>=0.:
		player.seek(from/FPS,false)

static func jewel(tint: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = tint.darkened(.6)
	m.roughness = .12
	m.metallic_specular = .8
	m.emission_enabled = true
	m.emission = tint
	m.emission_energy_multiplier = .55
	return m

static func plated(tint: Color) -> StandardMaterial3D:
	var key := "hero"+tint.to_html()
	if not materials.has(key):
		var m: StandardMaterial3D = surface("hero").duplicate()
		m.albedo_color = tint
		materials[key] = m
	return materials[key]

# What the player wears decides what is visible. Called often, so an
# unchanged outfit costs one comparison.
func outfit(g):
	var bag: Array = g.loot.worn
	var whole: bool = g.get("whole")==true or g.get("party")!=null
	# Every piece one sees is a thing one wears. Plain gloves bring no bracers, the
	# blade in use hides the bow, a hat or a cloak has to be found.
	clad = [whole or bag[2]>=0,whole or bag[3]>=0 and Loot.FINDS[bag[3]][2]>0,whole or bag[4]>=0,whole or g.satchel.boots,whole or g.satchel.weapon==1 and bag[0]<0]
	var job: int = g.path.attire()
	hat = "" if bare else Garb.hat(job,bag[1])
	cloaked = false
	var helm: bool = bare or bag[1]>=0 and hat==""
	dress([g.satchel.weapon,int(g.satchel.boots),g.satchel.charm,g.path.worn[0],g.path.worn[1],g.path.ring if g.path.ring>=0 else g.path.ring2,g.path.attire()])
	bear(g.loot.worn)
	pair(g.path.ring,g.path.ring2)
	Kin.wear(self,g.path.origin,bag[1]>=0 and hat=="",-1 if bare else Calling.room(hat),g.path.visage)
	Calling.wear(self,job,helm,not plain_hand(),gear[0]==0)
	Garb.wear(self,job,g.path.origin,g.path.visage,helm)
	Figure.wear(self,g.path.origin,g.path.visage)

# The class puts its own weapon in a hand that holds nothing better.
func plain_hand() -> bool:
	return gear[6]>=0 and gear[0]!=2 and trophies[0]<0

static func model(id: String) -> Mesh:
	if not finds.has("Axe"):
		var scene: Node3D = load("res://assets/characters/finds.glb").instantiate()
		for mesh: MeshInstance3D in scene.find_children("*","MeshInstance3D",true,false):
			finds[String(mesh.name)] = mesh.mesh
		scene.free()
	return finds.get(id)

# Rigid pieces are modelled in the rest pose, so undo the bone's rest place.
func strap(bone: String) -> Node3D:
	var hook := BoneAttachment3D.new()
	skeleton.add_child(hook)
	hook.bone_name = bone
	var place := Transform3D.IDENTITY
	var node: Node = skeleton
	while node!=get_child(0):
		place = node.transform*place
		node = node.get_parent()
	var seat := Node3D.new()
	seat.transform = (place*skeleton.get_bone_global_rest(skeleton.find_bone(bone))).affine_inverse()
	hook.add_child(seat)
	extras.append(hook)
	return seat

# Clothes made by art/wear.py on the hero's own skeleton.
static func garment(id: String) -> MeshInstance3D:
	if not finds.has("wear"):
		finds.wear = {}
		var scene: Node3D = load("res://assets/characters/wear.glb").instantiate()
		for mesh: MeshInstance3D in scene.find_children("*","MeshInstance3D",true,false):
			finds.wear[String(mesh.name)] = [mesh.mesh,mesh.skin]
		scene.free()
	if not finds.wear.has(id):
		return null
	var mesh := MeshInstance3D.new()
	mesh.name = id
	mesh.mesh = finds.wear[id][0]
	mesh.skin = finds.wear[id][1]
	mesh.extra_cull_margin = 1.
	mesh.set_meta("shown",true)
	return mesh

func clothe(id: String,look: Material) -> MeshInstance3D:
	var mesh := garment(id)
	if not mesh:
		return null
	mesh.skin = bound(id,mesh.skin)
	mesh.material_override = look
	skeleton.add_child(mesh)
	mesh.skeleton = NodePath("..")
	return mesh

# Every file holds the same rest pose, whatever the axes of its bones.
func bound(id: String,pattern: Skin) -> Skin:
	var own := "bind"+id
	if not finds.has(own):
		var place := Transform3D.IDENTITY
		var node: Node = skeleton
		while node!=get_child(0):
			place = node.transform*place
			node = node.get_parent()
		var bind := Skin.new()
		for i in pattern.get_bind_count():
			var bone: String = pattern.get_bind_name(i)
			bind.add_named_bind(bone,(place*skeleton.get_bone_global_rest(skeleton.find_bone(bone))).affine_inverse())
		finds[own] = bind
	return finds[own]

static func dyed(id: int,cloth_:="wear") -> StandardMaterial3D:
	if not DYE.has(id):
		return surface(cloth_)
	var key := "wear%d"%id
	if not materials.has(key):
		var m: StandardMaterial3D = surface(cloth_).duplicate()
		m.albedo_color = Color(DYE[id])
		materials[key] = m
	return materials[key]

# Two rings light one stone on each arm.
func pair(one: int,two: int):
	var both := one>=0 and two>=0
	pieces.ArmGem.visible = pieces.Arms.visible and gear!=FULL and not both
	if gems.is_empty():
		if not both:
			return
		gems = [clothe("GemR",null),clothe("GemL",null)]
	for i in 2:
		gems[i].visible = both
		if both:
			gems[i].material_override = stone([one,two][i])

static func stone(id: int) -> StandardMaterial3D:
	var key := "stone%d"%id
	if not materials.has(key):
		materials[key] = jewel(Color(RINGS[id]))
	return materials[key]

func bear(list: Array):
	var next := list.duplicate()
	while next.size()<Loot.SEATS:
		next.append(-1)
	if trophies==next or kind!="hero":
		return
	trophies = next
	garb.clear()
	for node in extras:
		node.free()
	extras.clear()
	weapon.visible = next[0]<0 and gear[0]!=2 and gear[6]<0
	staff.visible = next[0]<0 and gear[0]==2
	pieces.Helm.visible = next[1]<0 and kin.is_empty()
	# The clothes of a class are in garb.gd.
	if gear[6]<0:
		pieces.Hero.material_override = surface("hero") if next[2]<0 else plated(Color(PLATE[next[2]][0]))
		pieces.Skirt.material_override = surface("hero")
	for slot in 3:
		if next[slot]<0 or slot==1 and hat:
			continue
		var find: Array = Loot.FINDS[next[slot]]
		if find[4]=="" or slot==2 and gear[6]>=0 and Garb.suits(gear[6],2,find[4]):
			continue
		var seat: Node3D
		if slot==0:
			seat = Node3D.new()
			grip.add_child(seat)
			hold(seat)
			extras.append(seat)
		else:
			seat = strap("Head" if slot==1 else "spine_03")
		for part in ["","Glow"]:
			var shape := model(find[4]+part)
			if not shape:
				continue
			var mesh := MeshInstance3D.new()
			mesh.mesh = shape
			mesh.extra_cull_margin = 1.
			mesh.material_override = dyed(next[slot],"finds") if part=="" else ember(Color(find[5]))
			seat.add_child(mesh)
	for slot in [3,4]:
		if next[slot]<0:
			continue
		var find: Array = Loot.FINDS[next[slot]]
		if slot==4 and gear[6]>=0 and Garb.suits(gear[6],4,find[4]):
			continue
		for part in ["","Glow"]:
			var mesh := clothe(find[4]+part,dyed(next[slot]) if part=="" else ember(Color(find[5] if find[5] else "ffffff")))
			if mesh:
				extras.append(mesh)
				if part=="":
					garb.append(mesh)
					mesh.material_overlay = grime if soiled else null
	# A helm covers the ears, a light hat does not.
	for slot in [Loot.EAR,Loot.EAR+1]:
		if next[slot]<0 or next[1]>=0 and (hat=="" or Calling.room(hat)==2):
			continue
		var find: Array = Loot.FINDS[next[slot]]
		var seat := strap("Head")
		for part in ["","Glow"]:
			var mesh := garment(find[4]+part)
			if mesh:
				mesh.skin = null
				mesh.material_override = dyed(next[slot]) if part=="" else jewel(Color(find[5]))
				mesh.position = LOBE*Vector3(1. if slot==Loot.EAR else -1.,1.,1.)
				seat.add_child(mesh)

static func ember(tint: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	# Stay inside the display range so that amber does not turn yellow.
	m.albedo_color = tint.lightened(.12)
	return m

static func cloth(tint: Color) -> StandardMaterial3D:
	var key := "skirt"+tint.to_html()
	if not materials.has(key):
		var m: StandardMaterial3D = surface("hero").duplicate()
		m.albedo_texture = null
		m.emission_texture = null
		m.emission_operator = BaseMaterial3D.EMISSION_OP_ADD
		m.emission = tint*.12
		m.albedo_color = tint
		materials[key] = m
	return materials[key]

# weapon, boots, amulet, seal, mantle, ring, class
func dress(next: Array):
	if gear==next or kind!="hero":
		return
	gear = next.duplicate()
	trophies = []
	weapon.visible = gear[0]!=2 and gear[6]<0
	staff.visible = gear[0]==2
	# The travelling blade is a short, dull version of the iron sword.
	weapon.scale = BULK*(Vector3(1.,1.,1.) if gear[0]==1 else Vector3(.9,.76,.9))
	for mesh in weapon.find_children("*","MeshInstance3D",true,false):
		mesh.material_override = surface("sword") if gear[0]==1 else worn_steel()
	if gear[6]>=0:
		Calling.drape(self,gear[6])
	pieces.Boots.visible = gear[1]==1
	pieces.Shoes.visible = gear[1]!=1
	pieces.Amulet.visible = gear[2]>0
	pieces.Gem.visible = gear[2]>0
	if gear[2]>0:
		pieces.Gem.material_override = jewel(Color(CHARMS[gear[2]-1]))
	pieces.Shoulders.visible = gear[3]>=0
	pieces.Shoulders.material_override = plated(Color(1.5,.98,.6) if gear[3]==0 else Color(1.05,1.3,1.75)) if gear!=FULL else surface("hero")
	pieces.Mantle.visible = gear[4]>=0
	pieces.Mantle.material_override = plated(Color(.75,1.5,1.75)) if gear[4]==3 else surface("hero")
	pieces.Arms.visible = gear[5]>=0
	pieces.ArmGem.visible = gear[5]>=0 and gear!=FULL
	if gear[5]>=0:
		pieces.ArmGem.material_override = jewel(Color(RINGS[gear[5]]))

static func worn_steel() -> StandardMaterial3D:
	if not materials.has("worn"):
		var m: StandardMaterial3D = surface("sword").duplicate()
		m.albedo_color = Color(.72,.6,.5)
		m.metallic = .7
		materials.worn = m
	return materials.worn

# Grip, point and travel of the blade, in the world.
func edge() -> Array:
	var hand := skeleton.global_transform*Figure.Posture.place(skeleton,skeleton.find_bone("hand_r"))*Transform3D(Basis(Vector3.RIGHT,PI/2.),Vector3(-.03,.085,0.))
	return [hand.origin,hand*Vector3(0,1.,0),stroke]

# A push on the trunk, in world space.
func jolt(direction: Vector3,strength: float):
	var axis := Vector3.UP.cross(direction)
	if axis.length()>.01:
		swing += axis.normalized()*strength*13.

func reel(dt: float):
	# Slower than the hit stop, so the body is seen giving way.
	swing += (-sway*150.-swing*15.)*dt
	sway += swing*dt
	if sway.length_squared()<.00002 or ribs.x<0:
		return
	var turn := skeleton.global_basis.orthonormalized().inverse()*sway
	for spec in [[ribs.x,.62],[ribs.y,-.35]]:
		var above := skeleton.get_bone_global_pose(skeleton.get_bone_parent(spec[0])).basis.orthonormalized()
		var pose := skeleton.get_bone_global_pose(spec[0]).basis.orthonormalized()
		skeleton.set_bone_pose_rotation(spec[0],(above.inverse()*Basis(turn.normalized(),turn.length()*spec[1])*pose).get_rotation_quaternion())

func lose(bone: String):
	lost[bone] = true
	skeleton.set_bone_pose_scale(skeleton.find_bone(bone),Vector3.ONE*.001)

# Blood on the hero's weapon. It dries off with time.
func stain(amount: float):
	bloody = clampf(bloody+amount,0.,1.)
	if not smear:
		smear = ShaderMaterial.new()
		smear.shader = preload("res://blood.gdshader")
		smear.set_shader_parameter("grain",preload("res://assets/materials/gore.webp"))
	smear.set_shader_parameter("soak",bloody)
	for mesh: MeshInstance3D in grip.find_children("*","MeshInstance3D",true,false):
		mesh.material_overlay = smear

# What the hero carries away from a fight, all over the clothes.
func soil(amount: float):
	gory = clampf(gory+amount,0.,.62)
	if not grime:
		grime = ShaderMaterial.new()
		grime.shader = preload("res://blood.gdshader")
		grime.set_shader_parameter("grain",preload("res://assets/materials/gore.webp"))
		set_meta("blood",grime)
	grime.set_shader_parameter("soak",.02+gory)
	if soiled!=(gory>.03):
		soiled = gory>.03
		for id in ["Hero","Arms","Boots","Skirt","Shoulders","Mantle"]:
			if pieces.has(id) and pieces[id].material_overlay in [null,grime]:
				pieces[id].material_overlay = grime if soiled else null
		for mesh in garb:
			mesh.material_overlay = grime if soiled else null

func dry(dt: float):
	if gory>0.:
		soil(-dt*.0045)

func strike_rate(elapsed: float) -> float:
	# Reach the contact frame exactly when the wave resolves its first hit.
	return 7.5/FPS/CONTACT if elapsed<CONTACT else 8.5/FPS/(STRIKE-CONTACT)

func follow(actor,dt: float,travel: float,strike: float,jump: float,roll: float,pace: float):
	Figure.Posture.seat(self,false)
	visible = actor.get_node("Leg1").visible
	if not visible:
		return
	if not saddle.is_empty():
		refresh -= dt
		if refresh<=0.:
			refresh = .5
			veil(actor)
		shove = Vector3.ZERO
		if cape:
			cape.material_override.set_shader_parameter("speed",clampf(travel/maxf(dt,.001)/9.,0.,1.))
		sit(dt,saddle)
		return
	refresh -= dt
	if refresh<=0.:
		refresh = .5
		veil(actor)
	var speed := travel/maxf(dt,.001)
	var rate := 1.
	action = maxf(0.,action-dt)
	position.y = actor.Motion.height(jump) if jump>0. else 0.
	position.x = shove.x
	position.z = shove.z
	if pause>0.:
		pause -= dt
		dt *= .06
	else:
		shove *= exp(-dt*9.)
	if casting>=0. and not straining and visible and pause<=0.:
		Foley.voice(actor,Foley.STRAIN,-2.,.6)
	straining = casting>=0.
	if roll>0.:
		if clip!="Roll" and actor.is_inside_tree():
			Foley.play(actor.get_parent(),"cloth",-3.,.72)
		play("Roll",.05)
		rate = 18./FPS/actor.Motion.ROLL
		action = .08
	elif casting>=0.:
		telegraph(dt)
		return
	elif strike>previous_strike+.05:
		if kind!="hero" and actor.is_inside_tree():
			Foley.at(actor.get_parent(),actor.global_position,"swing",-2.,.9)
		play(move if move else ("Slash3" if actor.overhead else ("Slash1" if actor.hand==1 else "Slash2")),.05,0.)
		action = .5
		rate = strike_rate(0.)
	elif strike>0. and (clip.begins_with("Slash") or clip in ["Thrust","Reap"]):
		rate = strike_rate(STRIKE-strike)
	elif actor.cast>previous_cast+.2:
		play("Cast",.06,3.)
		action = .55
		rate = 1.5
	elif actor.brace>previous_brace+.1:
		play("Parry",.04,0.)
		action = .4
		rate = 1.2
	elif actor.recoil>previous_recoil+.1:
		play("Hit",.05,0.)
		action = .3
		rate = 1.15
	elif jump>0.:
		play("Jump",.1)
		rate = .8
	elif action>0. and speed<1.5:
		pass
	elif speed>.4:
		action = 0.
		if speed>6.8 or pace>.6:
			play("Sprint",.18)
			rate = speed/6.1
		elif speed>2.6:
			play("Jog",.16)
			rate = speed/3.75
		else:
			play("Walk",.18)
			rate = speed/1.3
	elif actor.threatened:
		play("Guard",.24)
	else:
		play("Idle",.3)
	previous_strike = strike
	previous_cast = actor.cast
	previous_recoil = actor.recoil
	previous_brace = actor.brace
	if ardour>0.:
		kindle(maxf(0.,ardour-dt*4.))
	if cape:
		cape.material_override.set_shader_parameter("speed",clampf(speed/8.,0.,1.))
		var tint := Color(CLOTH[clampi(actor.outfit,0,5)])
		var glow := Color.BLACK
		if gear[6]>=0:
			tint = Color(Calling.CLOAK[gear[6]])
		if gear==FULL or gear[4]<0:
			pass
		elif gear[4]==3:
			glow = Color(.05,.42,.5)
		else:
			glow = Color(.95,.24,.05)
		cape.material_override.set_shader_parameter("tint",tint)
		cape.material_override.set_shader_parameter("dyed",0. if tint==Color.WHITE else 1.)
		cape.material_override.set_shader_parameter("fringe",glow)
	if tail:
		wag += dt*(4.+speed)
		tail.rotation.y = PI+sin(wag)*(.16+.02*minf(speed,8.))
	# Hips follow the feet while the chest keeps facing the heading.
	var goal := 0.
	if speed>.4 and course.length()>.05 and roll<=0. and jump<=0. and clip in ["Walk","Jog","Sprint"]:
		var back := course.z>.05
		goal = atan2(course.x,course.z) if back else atan2(-course.x,-course.z)
		if back:
			rate = -rate
	lean = lerp_angle(lean,goal,1.-exp(-dt*11.))
	rotation.y = lean
	player.advance(dt*rate)
	if absf(lean)>.01 and waist>=0:
		var above := skeleton.get_bone_global_pose(skeleton.get_bone_parent(waist)).basis.orthonormalized()
		var pose := skeleton.get_bone_global_pose(waist).basis.orthonormalized()
		var up := (skeleton.global_basis.inverse()*Vector3.UP).normalized()
		skeleton.set_bone_pose_rotation(waist,(above.inverse()*Basis(up,-lean*.85)*pose).get_rotation_quaternion())
	reel(dt)
	if kind=="hero" and is_inside_tree():
		if strike>0. or action>0.:
			var tip: Vector3 = edge()[1]
			stroke = (tip-last_tip)/maxf(dt,.001) if last_tip!=Vector3.ZERO else Vector3.ZERO
			last_tip = tip
		else:
			last_tip = Vector3.ZERO
		if bloody>0.:
			bloody = maxf(0.,bloody-dt*.03)
			smear.set_shader_parameter("soak",bloody)
			if bloody<=0.:
				for mesh: MeshInstance3D in grip.find_children("*","MeshInstance3D",true,false):
					mesh.material_overlay = null
	if speed>.4 and jump<=0. and roll<=0. and not Foley.silent:
		plant(actor,speed)

# Limbs of whoever sits, for the left side: bone, next bone and where it
# points. The figure looks toward -z and its left is -x.
const SEATED := {
	"drive":[["thigh","calf",Vector3(-.24,-.1,-1.)],["calf","foot",Vector3(0.,-1.,-.32)],["foot","ball",Vector3(-.12,-.3,-1.)],
		["upperarm","lowerarm",Vector3(-.24,-1.,-.42)],["lowerarm","hand",Vector3(.3,-.08,-1.)]],
	"bench":[["thigh","calf",Vector3(-.2,-.06,-1.)],["calf","foot",Vector3(0.,-1.,-.12)],["foot","ball",Vector3(-.12,-.2,-1.)],
		["upperarm","lowerarm",Vector3(-.2,-1.,-.22)],["lowerarm","hand",Vector3(.24,-.42,-1.)]]}

# Seated on a horse, a cart or a boat: the idle clip breathes underneath and
# the limbs are laid over it. "lift" is the height of the hips.
func sit(dt: float,how: Dictionary):
	if how.has("steed"):
		straddle(dt,how)
		return
	play("Wait" if kind in FOLK else "Idle",.2)
	player.advance(dt)
	if grip:
		grip.visible = false
	rotation = Vector3.ZERO
	lean = 0.
	var inner := within()
	var hips := inner*skeleton.get_bone_global_pose(skeleton.find_bone("pelvis")).origin
	position = Vector3(-hips.x*scale.x,how.lift-hips.y*scale.y,how.get("back",0.)-hips.z*scale.z)
	var axes := inner.basis.orthonormalized().inverse()
	var bow: float = how.get("bow",.04)
	var spine := skeleton.find_bone("spine_01")
	var pose := skeleton.get_bone_global_pose(spine).basis.orthonormalized()
	set_turn(spine,Basis(axes*Vector3.LEFT,bow)*pose)
	var head := skeleton.find_bone("neck_01")
	pose = skeleton.get_bone_global_pose(head).basis.orthonormalized()
	set_turn(head,Basis(axes*Vector3.LEFT,-bow*.7)*pose)
	for limb in SEATED[how.kind]:
		for side in ["_l","_r"]:
			var way: Vector3 = limb[2]*(Vector3.ONE if side=="_l" else Vector3(-1.,1.,1.))
			aim(skeleton.find_bone(limb[0]+side),skeleton.find_bone(limb[1]+side),(axes*way).normalized())

# The skeleton as this figure sees it, without its own size and place.
func within() -> Transform3D:
	var inner := Transform3D.IDENTITY
	var node: Node = skeleton
	while node!=self:
		inner = node.transform*inner
		node = node.get_parent()
	return inner

# In the saddle. The animal says where one sits, where the feet rest and where
# the reins are; hips, legs and arms are solved from there, so that every body
# fits every animal, on a slope as well. The trunk stays more upright than
# the back of the animal.
func straddle(dt: float,how: Dictionary):
	Figure.Posture.seat(self,true)
	play("Idle",.2)
	player.advance(dt)
	if grip:
		grip.visible = false
	lean = 0.
	var steed: Node3D = how.steed
	var slope := Basis(Vector3.RIGHT,steed.rotation.x)
	rotation = Vector3(steed.rotation.x*.55,0,0)
	var inner := within()
	var axes := inner.basis.orthonormalized().inverse()
	var hips := inner*skeleton.get_bone_global_pose(skeleton.find_bone("pelvis")).origin
	var seat: Vector3 = slope*steed.place()
	position = seat*how.get("rise",1.)-basis*hips
	var bow: float = how.get("bow",.04)
	tilt("spine_01",axes,bow*.5)
	tilt("spine_02",axes,bow*.5)
	tilt("neck_01",axes,-bow*.75)
	var here := transform.affine_inverse()
	var measure := scale.x
	for side in ["_l","_r"]:
		var hand := -1. if side=="_l" else 1.
		var out := Vector3(hand,1.,1.)
		var hip := transform*(inner*skeleton.get_bone_global_pose(skeleton.find_bone("thigh"+side)).origin)
		var long := (span("thigh"+side,"calf"+side)+span("calf"+side,"foot"+side))*measure
		var ankle: Vector3 = slope*steed.foothold(hand,slope.inverse()*hip,long)
		reach("thigh"+side,"calf"+side,"foot"+side,inner,here*ankle,Vector3(.75,.5,-1.)*out)
		var ball := skeleton.find_bone("ball"+side)
		aim(skeleton.find_bone("foot"+side),ball,(axes*Vector3(.2*hand,-.16,-1.)).normalized())
		# The iron hangs under the ball of the foot.
		steed.hang(hand,slope.inverse()*(transform*(inner*skeleton.get_bone_global_pose(ball).origin)))
		var rein: Vector3 = slope*steed.rein(hand)
		reach("upperarm"+side,"lowerarm"+side,"hand"+side,inner,here*rein,Vector3(.55,-1.,.5)*out)
		hold_rein(side,hand,axes)
		steed.take(hand,slope.inverse()*(transform*(inner*skeleton.get_bone_global_pose(skeleton.find_bone("middle_01"+side)).origin)))

func tilt(id: String,axes: Basis,angle: float):
	var bone := skeleton.find_bone(id)
	var pose := skeleton.get_bone_global_pose(bone).basis.orthonormalized()
	set_turn(bone,Basis((axes*Vector3.LEFT).normalized(),angle)*pose)

func span(id: String,next: String) -> float:
	return skeleton.get_bone_global_pose(skeleton.find_bone(id)).origin.distance_to(skeleton.get_bone_global_pose(skeleton.find_bone(next)).origin)*within().basis.get_scale().x

# Two bones and the joint between them: the end goes to "goal" and the joint
# bends toward "pole", both as the figure sees them.
func reach(first: String,second: String,last: String,inner: Transform3D,goal: Vector3,pole: Vector3):
	var a := skeleton.find_bone(first)
	var b := skeleton.find_bone(second)
	var c := skeleton.find_bone(last)
	var from := skeleton.get_bone_global_pose(a).origin
	var one := from.distance_to(skeleton.get_bone_global_pose(b).origin)
	var two := skeleton.get_bone_global_pose(b).origin.distance_to(skeleton.get_bone_global_pose(c).origin)
	var line := inner.affine_inverse()*goal-from
	var far := clampf(line.length(),absf(one-two)+.01,(one+two)*.995)
	var way := line.normalized()
	var side := (inner.basis.inverse()*pole).slide(way).normalized()
	var angle := acos(clampf((one*one+far*far-two*two)/(2.*one*far),-1.,1.))
	aim(a,b,way*cos(angle)+side*sin(angle))
	aim(b,c,(from+way*far-skeleton.get_bone_global_pose(b).origin).normalized())

# A closed fist, thumb on top, that lets the rein through.
func hold_rein(side: String,hand: float,axes: Basis):
	var bone := skeleton.find_bone("hand"+side)
	var rest := skeleton.get_bone_global_rest(bone).basis.orthonormalized()
	var palm := rest.inverse()*Vector3.DOWN
	var way := (axes*Vector3(-.35*hand,-.12,-1.)).normalized()
	var face := (axes*Vector3(-hand,-.45,0.)).slide(way).normalized()
	var mine := Basis(palm.cross(Vector3.UP),palm,Vector3.UP)
	set_turn(bone,Basis(face.cross(way),face,way)*mine.inverse())
	for finger in ["index","middle","ring","pinky"]:
		for i in 3:
			curl("%s_0%d%s"%[finger,i+1,side],[1.05,1.45,.8][i])
	curl("thumb_02"+side,.35)
	curl("thumb_03"+side,.5)

func curl(id: String,angle: float):
	var bone := skeleton.find_bone(id)
	if bone>=0:
		skeleton.set_bone_pose_rotation(bone,skeleton.get_bone_rest(bone).basis.get_rotation_quaternion()*Quaternion(Vector3.RIGHT,angle))

func aim(bone: int,next: int,way: Vector3):
	var here := skeleton.get_bone_global_pose(bone)
	var now := (skeleton.get_bone_global_pose(next).origin-here.origin).normalized()
	set_turn(bone,Basis(Quaternion(now,way))*here.basis.orthonormalized())

func set_turn(bone: int,wanted: Basis):
	var above := skeleton.get_bone_global_pose(skeleton.get_bone_parent(bone)).basis.orthonormalized()
	skeleton.set_bone_pose_rotation(bone,(above.inverse()*wanted).get_rotation_quaternion())

func rise():
	saddle = {}
	position = Vector3.ZERO
	rotation = Vector3.ZERO
	if grip:
		grip.visible = true

# A foot lands where the stride stops opening.
func plant(actor: Node3D,speed: float):
	var feet: Vector3 = skeleton.get_bone_global_pose(soles.x).origin-skeleton.get_bone_global_pose(soles.y).origin
	var gap := feet.z
	var change := gap-spread
	if change*opening<0. and absf(gap)>.2:
		var volume := -17. if speed<2.6 else -12.
		if kind=="hero":
			Foley.play(actor.get_parent(),Foley.ground(actor.position),volume,.82)
			if randf()<.35:
				Foley.play(actor.get_parent(),"cloth",volume-9.,.8)
		elif actor.is_inside_tree():
			Foley.at(actor.get_parent(),actor.global_position,Foley.ground(actor.position),volume+4.,.6)
	if absf(change)>.0005:
		opening = change
	spread = gap

# The weapon heats up with the blow and cools right after it.
func kindle(heat: float):
	if not is_instance_valid(weapon):
		return
	if not blaze:
		if heat<=0.:
			return
		blaze = StandardMaterial3D.new()
		blaze.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		blaze.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		blaze.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ardour = heat
	var tint := Color("7fc4ff") if kind in CASTERS else Color("ff6a1e")
	blaze.albedo_color = Color(tint.lerp(Color.WHITE,.45*heat*heat),.85*heat)
	for mesh in weapon.find_children("*","MeshInstance3D",true,false):
		if heat>0. and mesh.material_overlay==null:
			mesh.material_overlay = blaze
		elif heat<=0. and mesh.material_overlay==blaze:
			mesh.material_overlay = null

# Hold the wind-up until the ground marker fills, then release on the hit.
func telegraph(dt: float):
	kindle(smoothstep(.1,.85,casting))
	if kind in CASTERS:
		# Gather below the chest, then throw the hand forward on the hit.
		if clip!="Cast":
			play("Cast",.18,0.)
		var beat := 5.*smoothstep(0.,.5,casting)+.3*sin(casting*30.)*smoothstep(.4,.7,casting) if casting<.86 else lerpf(5.,9.,(casting-.86)/.14)
		player.advance(0.)
		player.seek(maxf(0.,beat)/FPS,true)
		reel(dt)
		action = .55
		return
	var id := "Slash1" if sweeping else "Slash3"
	if clip!=id:
		play(id,.18,0.)
	var frame := 4.*smoothstep(0.,.42,casting)+.35*sin(casting*26.)*smoothstep(.42,.7,casting) if casting<.86 else lerpf(4.,8.5,(casting-.86)/.14)
	player.advance(0.)
	player.seek(maxf(0.,frame)/FPS,true)
	reel(dt)
	action = .55
	previous_strike = 0.

# Residents reuse the greeting state of the procedural figure.
func converse(actor: Node3D,dt: float,distance: float):
	action = maxf(0.,action-dt)
	var fresh: bool = actor.has_meta("welcome") and clip!="Greet" and not get_meta("greeted",false)
	set_meta("greeted",actor.has_meta("welcome"))
	if fresh:
		play("Greet",.25,0.)
		action = 1.5
	elif action<=0.:
		play("Talk" if distance<3.4 else "Wait",.45)
	player.advance(dt)

# Leave a body behind for a moment after the figure has been removed.
func fall(land: Node3D):
	var at := global_transform
	get_parent().remove_child(self)
	land.add_child(self)
	global_transform = at
	set_meta("fallen",true)
	play(ending if ending else "Death",.07 if ending else .12,0.)
	player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_IDLE
	if ending:
		# This body stays: gore.gd decides when the ground takes it.
		return
	var tween := create_tween()
	tween.tween_interval(3.4)
	tween.tween_property(self,"position:y",position.y-1.1,1.6).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tween.tween_callback(queue_free)
