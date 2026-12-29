extends RefCounted

# What each class carries, whatever it finds on the road: gear on the back, on
# the head and in the hand, the colour of the cloth and the cut of the cloak.
# Seen from behind, this is what tells one hero from another. The meshes come
# from art/calling.py.
enum {WARRIOR,MAGE,THIEF,WARDEN,CLERIC,NECROMANCER}
# Cloak and what glows. The clothes are in garb.gd.
const CLOAK := ["8e201b","264a9c","4c2a66","34642c","e6d9b8","25222c",
	"6a3218","d8ac3c","d2661a","a82878","1f3c1c","6c6230","c23468","6c0816","a4c2d8","8a602e","5638a0","c89a68","4c4c54","d8ccae","16748a"]
const LIGHT := ["ff7a4a","6fb4ff","b06bff","8fe06a","ffd98a","62ffb0",
	"ff6a3c","ffe08a","8fe0d0","ff7ad0","8dff6a","b8d86a","ffb0d8","ff3a52","9ad0ff","e0a860","b89aff","f0c8a0","ffa040","e8e0c8","6ae0ff"]
# Threads of the hem and of the sign on the cloak.
const TRIM := ["e0b060","ffd67a","8f6bc4","b9d36a","d8982c","4fd6a0",
	"d89050","fff0c0","ffd890","ff9ad8","7ad050","a8c860","ffd070","ff5a5a","e8f4ff","e8c080","c8b0ff","fff0d8","ff9a40","8a7a58","9aecff"]
# The sign on the cloak, which mantle.gdshader also cuts to the class.
const SIGN := ["sword-cross","wizard-hat","domino-mask","crosshairs","cross-celtic","skull",
	"axe-battle","shield-sun","sync","flash","eye","leaf","music-note","water","creation","paw","star-crescent","drama-masks","anvil","bone","compass-rose"]
# How the ranger and the classes after the first six put together their gear: the cut of the
# cloak, the pieces on the back, on the belt and on the head, and the weapon.
# A name after "+" is one of the finds of the road, one that starts with Wp or
# Hd is in garb.gd. They all share the same bones.
const KIT := {
	0:{"cut":0,"back":["Back0"],"hip":"Hip0","weapon":"WpForged"},
	1:{"cut":1,"back":["Back1"],"hip":"Hip1","head":"Head1","weapon":"WpMage"},
	2:{"cut":2,"back":["Back2"],"hip":"Hip2","weapon":"WpThief","pair":true},
	3:{"cut":3,"weapon":"WpHunter"},
	4:{"cut":4,"back":["Back4"],"hip":"Hip4","weapon":"WpCleric"},
	5:{"cut":5,"back":["Back5"],"hip":"Hip5","weapon":"WpNecro"},
	6:{"cut":5,"weapon":"WpBarbarian","size":1.16},
	7:{"cut":4,"back":["Back0"],"weapon":"WpPaladin","size":1.06},
	8:{"cut":1,"weapon":"WpMonk"},
	9:{"cut":2,"weapon":"WpSorcerer"},
	10:{"cut":5,"back":["Back1"],"weapon":"WpWarlock"},
	11:{"cut":3,"back":["Back3"],"weapon":"WpDruid","size":1.05},
	12:{"cut":1,"weapon":"WpBard"},
	13:{"cut":5,"weapon":"WpHemomancer"},
	14:{"cut":4,"weapon":"WpWeaver"},
	15:{"cut":5,"weapon":"WpPack"},
	16:{"cut":2,"weapon":"WpDreamer"},
	17:{"cut":2,"weapon":"WpPuppeteer","off":"WpCross"},
	18:{"cut":0,"weapon":"WpForgeman"},
	19:{"cut":3,"weapon":"WpOssuary"},
	20:{"cut":1,"weapon":"WpMapmaker"}}

# Those with a generated weapon have a better weapon to find: they leave home with a plain one.
const PLAIN := {0:"Weapon0",1:"Weapon1",2:"Weapon2",4:"Weapon4",5:"Weapon5",10:"Weapon2",6:"+Axe",19:"Weapon5",20:"WpCompass",18:"WpMaul",16:"Weapon1",17:"Weapon2",15:"WpSpear",11:"Weapon3",13:"WpSickle",14:"WpNeedle",12:"WpRapier",8:"Weapon3",7:"Weapon0",9:"+Astral"}

# 1 a hat, 2 a hood, that the hair has to make room for.
static func hat(job: int) -> int:
	if job<0:
		return 0
	if job==1:
		return 1
	return {"HdHood":2,"HdCowl":2,"HdVeil":2,"HdWolf":2,"HdBeret":1,"HdTricorn":1}.get(Garb.SETS[job][1],0)
const Garb = preload("res://garb.gd")
# How high the hair is seen under what the class wears on its head.
static func brim(job: int) -> float:
	return 9. if job<0 else {1:1.715,12:1.725,20:1.715,6:1.72}.get(job,9.)

static var shapes := {}
static var capes := {}

static func shape(id: String) -> Mesh:
	if shapes.is_empty():
		var scene: Node3D = load("res://assets/characters/calling.glb").instantiate()
		for mesh: MeshInstance3D in scene.find_children("*","MeshInstance3D",true,false):
			shapes[String(mesh.name)] = mesh.mesh
		scene.free()
	return shapes.get(id)

static func put(seat: Node3D,id: String,tint: Color,job:=0):
	if id.begins_with("Wp"):
		var item := MeshInstance3D.new()
		item.name = id
		item.mesh = Garb.thing(id,job)
		item.extra_cull_margin = 1.
		item.set_meta("shown",true)
		seat.add_child(item)
		return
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
	var clad: Array = look.clad
	var state := [job,helm,armed,rough,clad.duplicate()]
	if look.calling==state:
		return
	look.calling = state
	for node in look.badges:
		node.free()
	look.badges.clear()
	if job<0:
		return
	var tint := Color(LIGHT[job])
	var kit: Dictionary = KIT.get(job,{"back":["Back%d"%job],"hip":"Hip%d"%job,"head":"Head1" if job==MAGE else "","weapon":"Weapon%d"%job,"pair":job==THIEF})
	var pieces := []
	for id in kit.get("back",[]) if clad[Garb.ARMS] else []:
		pieces.append([id,"spine_03"])
	if clad[Garb.CHEST]:
		pieces.append([kit.get("hip",""),"pelvis"])
	if not helm and clad[Garb.CHEST]:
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
	if kit.get("pair",false) or kit.has("off"):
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
		seat.scale = look.BULK*(.9 if rough else 1.)*kit.get("size",1.)
		var held: String = kit.weapon if hand==look.grip else kit.get("off",kit.weapon)
		put(seat,held if clad[Garb.ARMS] else PLAIN.get(job,held),tint,job)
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
