extends RefCounted

# What each class carries, whatever it finds on the road: gear on the back, on
# the head and in the hand, the colour of the cloth and the cut of the cloak.
# Seen from behind, this is what tells one hero from another. The meshes come
# from art/calling.py.
enum {WARRIOR,MAGE,THIEF,WARDEN,CLERIC,NECROMANCER}
# Cloak, skirt, armour and what glows.
const CLOAK := ["8e201b","264a9c","4c2a66","34642c","e6d9b8","25222c",
	"6a3218","d8ac3c","d2661a","a82878","1f3c1c","6c6230","c23468","6c0816","a4c2d8","8a602e","5638a0","c89a68","4c4c54","d8ccae","16748a"]
const SKIRT := ["5a1512","1f3670","2c1d38","2c4220","8d7f60","17141d",
	"4a2c18","7a5a1c","9a4814","561842","142410","4a4420","6e1c44","340810","465c74","5a3c1c","2a1a54","642636","6c3c1a","6a6048","0e3a48"]
const ARMOUR := ["ffffff","9fb6ff","8b7aa6","a8c288","fff0c8","8a8698",
	"c8a080","ffe6a8","d8b890","d8a0c8","8a9a80","b0a878","e0a8b8","a07078","b8d0e8","c8a070","a898e0","d8b898","c89a78","e8e0c8","90d0e0"]
const LIGHT := ["ff7a4a","6fb4ff","b06bff","8fe06a","ffd98a","62ffb0",
	"ff6a3c","ffe08a","8fe0d0","ff7ad0","8dff6a","b8d86a","ffb0d8","ff3a52","9ad0ff","e0a860","b89aff","f0c8a0","ffa040","e8e0c8","6ae0ff"]
# Threads of the hem and of the sign on the cloak.
const TRIM := ["e0b060","ffd67a","8f6bc4","b9d36a","d8982c","4fd6a0",
	"d89050","fff0c0","ffd890","ff9ad8","7ad050","a8c860","ffd070","ff5a5a","e8f4ff","e8c080","c8b0ff","fff0d8","ff9a40","8a7a58","9aecff"]
# The sign on the cloak, which mantle.gdshader also cuts to the class.
const SIGN := ["sword-cross","wizard-hat","domino-mask","tree","cross-celtic","skull",
	"axe-battle","shield-sun","sync","flash","eye","leaf","music-note","water","creation","paw","star-crescent","drama-masks","anvil","bone","compass-rose"]
# How the classes after the first six put together their gear: the cut of the
# cloak, the pieces on the back, on the belt and on the head, and the weapon.
# A name after "+" is one of the finds of the road, which share the same bones.
const KIT := {
	6:{"cut":5,"head":"+Horned","weapon":"+Axe","size":1.16,"fur":true},
	7:{"cut":4,"back":["Back0","Back4"],"weapon":"Weapon0","size":1.06},
	8:{"cut":1,"hip":"Hip2","weapon":"Weapon3"},
	9:{"cut":2,"weapon":"+Astral"},
	10:{"cut":5,"back":["Back1"],"head":"+Hood","weapon":"Weapon2"},
	11:{"cut":3,"back":["Back3"],"head":"+Horned","weapon":"Weapon3","size":1.05,"fur":true},
	12:{"cut":1,"hip":"Hip2","weapon":"+Scimitar"},
	13:{"cut":5,"head":"+Hood","weapon":"Weapon5"},
	14:{"cut":4,"back":["Back4"],"weapon":"+Astral"},
	15:{"cut":5,"weapon":"+Axe","fur":true},
	16:{"cut":2,"head":"Head1","weapon":"Weapon1"},
	17:{"cut":2,"hip":"Hip2","head":"Head2","weapon":"Weapon2","pair":true},
	18:{"cut":0,"hip":"Hip2","weapon":"+Hammer","size":1.1},
	19:{"cut":3,"back":["+Ribs"],"head":"+Skull","weapon":"Weapon5"},
	20:{"cut":1,"back":["Back1"],"weapon":"Weapon1"}}

# 1 a hat, 2 a hood, that the hair has to make room for.
static func hat(job: int) -> int:
	if job<6:
		return job if job in [1,2] else 0
	return {"Head1":1,"Head2":2,"+Hood":2}.get(KIT[job].get("head",""),0)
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
	var found := id.begins_with("+")
	for part in ["","Glow"]:
		var form: Mesh = Look.model(id.substr(1)+part) if found else shape(id+part)
		if not form:
			continue
		var mesh := MeshInstance3D.new()
		mesh.name = id+part
		mesh.mesh = form
		mesh.extra_cull_margin = 1.
		mesh.set_meta("shown",true)
		mesh.material_override = Look.ember(tint) if part else (Look.dyed(0,"finds") if found else Look.surface("calling"))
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
	var kit: Dictionary = KIT.get(job,{"back":["Back%d"%job],"hip":"Hip%d"%job,"head":"Head%d"%job,"weapon":"Weapon%d"%job,"pair":job==THIEF})
	var pieces := []
	for id in kit.get("back",[]):
		pieces.append([id,"spine_03"])
	pieces.append([kit.get("hip",""),"pelvis"])
	if not helm:
		pieces.append([kit.get("head",""),"Head"])
	for spot in pieces:
		var id: String = spot[0]
		if id=="" or not id.begins_with("+") and not shape(id):
			continue
		put(look.strap(spot[1]),id,tint)
		look.badges.append(look.extras.pop_back())
	if kit.get("fur",false):
		var Beasts = load("res://beasts.gd")
		Beasts.fleece(look.strap("spine_03"),Beasts.collar(true),Beasts.coat(false)).rotation.y = PI
		look.badges.append(look.extras.pop_back())
	if armed:
		return
	var hands := [look.grip]
	if kit.get("pair",false):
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
		seat.scale = Vector3.ONE*(.9 if rough else 1.)*kit.get("size",1.)
		put(seat,kit.weapon,tint)
		look.badges.append(seat)

# Colours of the cloak, or the ones a mantle found on the way adds to it.
static func drape(look: Node3D,job: int):
	var paint: ShaderMaterial = look.cape.material_override
	look.cape.mesh = cape(look.cape.mesh)
	var Emblem = load("res://emblem.gd")
	var cell: Rect2 = Emblem.piece(SIGN[job])
	var size: Vector2 = Emblem.SHEET.get_size()
	paint.set_shader_parameter("cut",KIT[job].cut if KIT.has(job) else job)
	paint.set_shader_parameter("trim",Color(TRIM[job]))
	paint.set_shader_parameter("signs",Emblem.SHEET)
	paint.set_shader_parameter("patch_",Vector4(cell.position.x/size.x,cell.position.y/size.y,cell.size.x/size.x,cell.size.y/size.y))
