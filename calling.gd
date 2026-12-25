extends RefCounted

# What each class carries, whatever it finds on the road: gear on the back, on
# the head and in the hand, the colour of the cloth and the cut of the cloak.
# Seen from behind, this is what tells one hero from another. The meshes come
# from art/calling.py.
enum {WARRIOR,MAGE,THIEF,WARDEN,CLERIC,NECROMANCER}
# Cloak, skirt, armour and what glows.
const CLOAK := ["8e201b","264a9c","4c2a66","34642c","e6d9b8","25222c"]
const SKIRT := ["5a1512","1f3670","2c1d38","2c4220","8d7f60","17141d"]
const ARMOUR := ["ffffff","9fb6ff","8b7aa6","a8c288","fff0c8","8a8698"]
const LIGHT := ["ff7a4a","6fb4ff","b06bff","8fe06a","ffd98a","62ffb0"]
# Threads of the hem and of the sign on the cloak.
const TRIM := ["e0b060","ffd67a","8f6bc4","b9d36a","d8982c","4fd6a0"]
# The sign on the cloak, which mantle.gdshader also cuts to the class.
const SIGN := ["sword-cross","wizard-hat","domino-mask","tree","cross-celtic","skull"]
static var shapes := {}
static var capes := {}

static func shape(id: String) -> Mesh:
	if shapes.is_empty():
		var scene: Node3D = load("res://assets/characters/calling.glb").instantiate()
		for mesh: MeshInstance3D in scene.find_children("*","MeshInstance3D",true,false):
			shapes[String(mesh.name)] = mesh.mesh
		scene.free()
	return shapes.get(id)

static func put(seat: Node3D,id: String,tint: Color):
	var Look = load("res://champion.gd")
	for part in ["","Glow"]:
		var form := shape(id+part)
		if not form:
			continue
		var mesh := MeshInstance3D.new()
		mesh.name = id+part
		mesh.mesh = form
		mesh.extra_cull_margin = 1.
		mesh.set_meta("shown",true)
		mesh.material_override = Look.ember(tint) if part else Look.surface("calling")
		seat.add_child(mesh)

# The cloak has scattered texture islands, so its cut follows a second set of
# coordinates taken from the pose it was modelled in.
static func cape(mesh: Mesh) -> Mesh:
	if not capes.has(mesh):
		var arrays := mesh.surface_get_arrays(0)
		var flat := PackedVector2Array()
		for v: Vector3 in arrays[Mesh.ARRAY_VERTEX]:
			flat.append(Vector2(v.x,v.y))
		arrays[Mesh.ARRAY_TEX_UV2] = flat
		var cut := ArrayMesh.new()
		cut.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays,[],{},mesh.surface_get_format(0) & Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS)
		capes[mesh] = cut
	return capes[mesh]

# Called whenever the outfit is drawn, so an unchanged one costs a comparison.
static func wear(look: Node3D,job: int,helm: bool,armed: bool,rough:=false):
	var state := [job,helm,armed,rough]
	if look.calling==state:
		return
	look.calling = state
	for node in look.badges:
		node.free()
	look.badges.clear()
	if job<0:
		return
	var tint := Color(LIGHT[job])
	for spot in [["Back","spine_03"],["Hip","pelvis"],["Head","Head"]]:
		var id: String = spot[0]+str(job)
		if not shape(id) or (spot[0]=="Head" and helm):
			continue
		put(look.strap(spot[1]),id,tint)
		look.badges.append(look.extras.pop_back())
	if armed:
		return
	var hands := [look.grip]
	if job==THIEF:
		if not look.left:
			look.left = BoneAttachment3D.new()
			look.skeleton.add_child(look.left)
			look.left.bone_name = "hand_l"
		hands.append(look.left)
	for hand in hands:
		var seat := Node3D.new()
		hand.add_child(seat)
		look.hold(seat)
		if hand==look.left:
			seat.position.x *= -1.
		# The blade one leaves home with is smaller than a good one.
		seat.scale = Vector3.ONE*(.9 if rough else 1.)
		put(seat,"Weapon"+str(job),tint)
		look.badges.append(seat)

# Colours of the cloak, or the ones a mantle found on the way adds to it.
static func drape(look: Node3D,job: int):
	var paint: ShaderMaterial = look.cape.material_override
	look.cape.mesh = cape(look.cape.mesh)
	var Emblem = load("res://emblem.gd")
	var cell: Rect2 = Emblem.piece(SIGN[job])
	var size: Vector2 = Emblem.SHEET.get_size()
	paint.set_shader_parameter("cut",job)
	paint.set_shader_parameter("trim",Color(TRIM[job]))
	paint.set_shader_parameter("signs",Emblem.SHEET)
	paint.set_shader_parameter("patch_",Vector4(cell.position.x/size.x,cell.position.y/size.y,cell.size.x/size.x,cell.size.y/size.y))
