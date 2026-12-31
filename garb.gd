extends RefCounted

# What each class wears from the neck down and on its head. The pieces come
# from art/garb.py, all on the hero's bones and painted in pale tones: a class
# is a list of pieces and a list of dyes. They are sewn into one mesh, so a
# dressed hero costs two draw calls whatever it wears. Things found on the road
# take the place of the piece they cover.
const Visage = preload("res://visage.gd")
const Bulk = preload("res://bulk.gd")
const Loot = preload("res://loot.gd")
# Zones of the pieces, in the order of art/garb.py: main cloth, second cloth,
# trim, metal, leather, skin, fur, things with a colour of their own, light and
# the dark cloth underneath.
enum {MAIN,SECOND,TRIM,METAL,LEATHER,SKIN,FUR,OWN,GLOW,DARK}
const SETS := [
	# The six of the beginning: guerriero, mago, ladro, ranger, chierico, negromante.
	[["LegForged","BootForged","HandGlove","ArmForged","TopForged","LowKilt","ShForged"],"",["9c2a20","5a1512","c9a25c","c4c8d0","5a3826","","","ffffff","ff7a4a","3a3638"]],
	[["LegSlim","BootMage","HandBare","ArmCoat","CuffMage","TopMage","LowRobe","ShMage"],"",["3c5ca8","1c2c60","e8c06a","c4c8d0","4a3428","","","fff6e0","6fb4ff","20222e"]],
	[["LegHide","BootThief","HandGlove","ArmSleeve","CuffThief","TopThief","ShThief"],"HdHood",["4a2e66","2c1d38","9a8a9c","9a98a8","4a3a44","","","ffffff","b06bff","2a2430"]],
	[["LegHide","BootWarden","HandGlove","ArmSleeve","CuffWarden","TopWarden","ShWarden","BkWarden","BkQuiver"],"HdHood",["3c5a34","2a4228","c0a468","a8a898","7a5432","","","ffffff","8fe06a","4a4232"]],
	[["LegSlim","BootCleric","HandBare","ArmSleeve","CuffCleric","TopCleric","LowRobe","ShCleric"],"",["bdb39a","a8802e","e6b44e","d8d4c8","7a5a3a","","","fffaf0","ffd98a","6a6050"]],
	[["LegSlim","BootNecro","HandBare","ArmSleeve","CuffNecro","TopNecro","LowRag","ShNecro"],"",["2a2834","1e4a40","5a7a70","70707c","38303a","","","ffffff","62ffb0","16151c"]],
	# barbaro, paladino, monaco, stregone, warlock, druido.
	[["LegHide","BootBarbarian","HandBare","ArmBare","CuffBarbarian","TopBarbarian","LowFur","ShBarbarian"],"HdHorned",["8a4a24","5a3420","b08a50","a8a49c","5a3a26","","8a6a48","ffffff","ff6a3c","2c2220"]],
	[["LegPlate","BootPaladin","HandGlove","ArmSleeve","CuffPaladin","TopPaladin","LowTabard","ShPaladin"],"",["c0b79e","c89a34","ffcc5c","f4ecd8","8a6236","","","ffffff","ffe08a","5a5040"]],
	[["LegBaggy","BootMonk","HandBare","ArmBare","CuffMonk","TopMonk","ShMonk"],"HdBand",["e07a22","8a2c18","ffd890","c4c8d0","5a3826","","","ffffff","8fe0d0","3a2418"]],
	[["LegSlim","BootSorcerer","HandBare","ArmBare","CuffSorcerer","TopSorcerer","LowTail","ShSorcerer"],"HdCirclet",["a82878","3a1444","ffb0d0","c4c8d0","4a2038","","","ffffff","ff7ad0","241424"]],
	[["LegSlim","BootWarlock","HandBare","ArmSleeve","CuffWarlock","TopWarlock","LowRag","ShWarlock"],"HdHorns",["263a26","4a1c50","8a9a50","70786c","30302a","","","ffffff","8dff6a","141a14"]],
	[["LegHide","BootDruid","HandBare","ArmBare","CuffDruid","TopDruid","LowLeaf","ShDruid"],"",["6c6230","5a4a2c","c0a060","a8a088","6a4c2c","","8a7454","ffffff","b8d86a","3a3422"]],
	# bardo, emomante, tessitore, branco, onironauta, burattinaio.
	[["LegSlim","BootBard","HandBare","ArmSleeve","CuffBard","TopBard","ShBard"],"HdBeret",["d03468","f0c05a","ffd070","c4c8d0","7a4a30","","","ffffff","ffb0d8","4a2440"]],
	[["LegSlim","BootHemomancer","HandGlove","ArmSleeve","CuffHemomancer","TopHemomancer","LowTail","ShHemomancer"],"",["2a1418","a01020","c89a58","98989c","241418","","","ffffff","ff2038","1a1214"]],
	[["LegSlim","BootWeaver","HandBare","ArmSleeve","CuffWeaver","TopWeaver","LowRobe","ShWeaver"],"HdVeil",["a8cce4","3c6490","f4faff","dce8f4","5a6a78","","","ffffff","9ad0ff","38506a"]],
	[["LegHide","BootPack","HandBare","ArmBare","CuffPack","TopPack","ShPack"],"HdWolf",["8a602e","5a3c1c","c0a070","a8a49c","5a4030","","a8a4a0","ffffff","ffb040","30261e"]],
	[["LegSlim","BootDreamer","HandBare","ArmSleeve","CuffDreamer","TopDreamer","LowRobe","ShDreamer"],"HdMoon",["4a34a0","1c1650","e0d0ff","c4c8d0","2c2450","","","ffffff","c0a8ff","1c1838"]],
	[["LegSlim","BootPuppeteer","HandGlove","ArmSleeve","CuffPuppeteer","TopPuppeteer","LowTail","ShPuppeteer"],"HdMask",["5a1c34","e8d8b8","e8c078","c4c8d0","2c1c20","","","ffffff","ffe8c0","241a20"]],
	# forgiatore, architetto, cartografo.
	[["LegHide","BootForgeman","HandGlove","ArmBare","CuffForgeman","TopForgeman","LowApron","ShForgeman"],"HdGoggles",["6c3c1a","4a2c18","d08a3c","8c8a8c","6a4026","","","ffffff","ff8a2a","2a2422"]],
	[["LegSlim","BootOssuary","HandBare","ArmSleeve","CuffOssuary","TopOssuary","LowRag","ShOssuary"],"HdBone",["8a7e64","5a5038","a89868","98948c","5a4a3a","","b0a48c","ffffff","ffe8b0","3c352c"]],
	[["LegSlim","BootMapmaker","HandGlove","ArmCoat","CuffMapmaker","TopMapmaker","LowTail","ShMapmaker"],"HdTricorn",["17788e","e0c890","e8b860","c4c8d0","6e4a2e","","","ffffff","6ae0ff","2a3038"]]]
# Classes without a cloak of their own: only a mantle found gives them one.
const OPEN := [6,8,9,11,12,13,14,15,16,17,18,19,20]
# The first gear made by art/forged.py: how its pieces end, and their picture.
const FORGES := {"Forged":"forged","Thief":"thief","Mage":"mage","Cleric":"cleric","Warden":"warden","Necro":"necro","Warlock":"warlock","Barbarian":"barbarian","Ossuary":"ossuary","Mapmaker":"mapmaker","Forgeman":"forgeman","Dreamer":"dreamer","Puppeteer":"puppeteer","Pack":"pack","Druid":"druid","Hemomancer":"hemomancer","Weaver":"weaver","Bard":"bard","Monk":"monk","Paladin":"paladin","Sorcerer":"sorcerer","Linen":"linen","Skin":"body","Lean":"body_lean","Pelt":"body_fur","Human":"rag_human","Elf":"rag_elf","Dwarf":"rag_dwarf","Beast":"rag_beast","Dead":"rag_dead","Orc":"rag_orc","Goblin":"rag_goblin","Hill":"rag_hill","Iron":"rag_iron","Halfelf":"rag_halfelf","Halforc":"rag_halforc","Troll":"rag_troll"}
# Peoples with a body of their own (art/body.py) and what they wear before they
# find anything (art/rags.py).
const RAGS := {
	0:{"set":"Human","skin":["Lean","Lean"],"bare":[],"wears":["Top","Low","Wa","Cuff","Leg","Boot"]},
	1:{"set":"Elf","skin":["Lean","Lean"],"bare":["Arm"],"wears":["Top","Low","Wa","Cuff","Leg","Boot"]},
	2:{"set":"Dwarf","skin":["Skin","Lean"],"bare":[],"wears":["Top","Low","Wa","Cuff","Leg","Boot"]},
	3:{"set":"Beast","skin":["Pelt","Pelt"],"bare":["Top","Arm","Leg","Foot"],"wears":["Top","Low","Wa","Cuff","Leg","Boot","Bind"]},
	4:{"set":"Dead","skin":["Lean","Lean"],"bare":["Top","Arm","Leg","Foot"],"wears":["Top","Low","Wa","Cuff","Leg","Boot"]},
	5:{"set":"Orc","skin":["Skin","Lean"],"bare":["Top","Arm"],"wears":["Top","Low","Wa","Cuff","Leg","Boot","Bind"]},
	6:{"set":"Goblin","skin":["Lean","Lean"],"bare":["Top","Arm","Leg","Foot"],"wears":["Top","Wa","Cuff","Leg","Boot"]},
	7:{"set":"Hill","skin":["Lean","Lean"],"bare":["Arm","Leg","Foot"],"wears":["Top","Wa","Leg"]},
	8:{"set":"Iron","skin":["Skin","Skin"],"bare":["Top","Arm"],"wears":["Top","Low","Wa","Cuff","Leg","Boot","Bind"]},
	9:{"set":"Halfelf","skin":["Lean","Lean"],"bare":[],"wears":["Top","Low","Wa","Cuff","Leg","Boot"]},
	10:{"set":"Halforc","skin":["Skin","Lean"],"bare":["Top","Arm"],"wears":["Top","Low","Wa","Cuff","Leg","Boot","Bind"]},
	11:{"set":"Troll","skin":["Skin","Lean"],"bare":["Top","Arm","Leg","Foot"],"wears":["Top","Low","Wa","Cuff","Wrist","Leg","Bind"]}}
# Their trousers end inside their own tall boots: over lower ones the shin
# would be missing.
const CROPPED := [0,2,5,9,10]
const LOW_BOOTS := ["BootForged","BootPlate"]
# What goes under a breastplate found on the road in place of a piece of those.
const OLDER := {"TopThief":["TopJerkin","WaBelt"],"TopMage":["TopRobe","WaSash"],"TopCleric":["TopMail","WaRope"],"TopWarden":["TopJerkin","WaBelt"],"TopNecro":["TopBone","WaPlain"],"TopWarlock":["TopRobe","NeHigh"],"TopMonk":["TopGi","WaRope"],"TopBard":["TopDoublet","WaBelt"],"TopDruid":["TopFur","WaRope"],"TopHemomancer":["TopCoat","WaVials"],"TopWeaver":["TopGi","WaSash"],"TopPack":["TopFur","WaBelt"],"TopDreamer":["TopVest","WaSash"],"TopPuppeteer":["TopDoublet","NeRuff"],"TopForgeman":["TopStrap","WaPlain"],"TopMapmaker":["TopCoat","WaBelt"],"TopOssuary":["TopBone","WaPlain"],"TopPaladin":["TopPlate","WaPlain"],"TopBarbarian":["TopStrap","WaPlain"],"TopSorcerer":["TopVest","WaSash"]}
# What of the class one has earned, see champion.gd clad: the places of the body.
enum {CHEST,HANDS,LEGS,FEET,ARMS}
# Things found that have the shape of what a class wears on its head: a hood, a
# horned helm, a mask, a crown of bone. Nobody shows a hat that was not found.
const HATS := {6:["HdHood","HdVeil"],7:["HdHorned"],8:["HdMask"],9:["HdBone"]}
# Those made for a class look the same on everybody. The first is in calling.glb.
const CAPS := {40:"Head1",41:"HdBand",42:"HdCirclet",43:"HdHorns",44:"HdBeret",45:"HdWolf",46:"HdMoon",47:"HdGoggles",48:"HdTricorn"}
# Two finds dressed in the same generated piece: worn leather, gilded steel.
const STAIN := {10:Color(.74,.62,.52),36:Color(1.,.86,.56)}
# Pieces that hang around the neck and would fight with a collar of fur.
const COLLARS := ["ShCape","ShRag","NeHigh","NeRuff","NeBeads"]
static var pieces := {}
static var opened := {}
static var skin_: Skin
static var sewn := {}
static var cloths := {}

static func piece(id: String) -> Mesh:
	# Only what somebody wears is read. What art/forged.py and art/rags.py make
	# hangs on the same bones, in the same order.
	var set_ := painted(id)
	for file in ["garb",set_]:
		if file=="gear" or opened.has(file):
			continue
		opened[file] = true
		var scene: Node3D = load("res://assets/characters/%s.glb"%file).instantiate()
		for mesh: MeshInstance3D in scene.find_children("*","MeshInstance3D",true,false):
			pieces[String(mesh.name)] = Bulk.grown(mesh.mesh,String(mesh.name))
			if mesh.skin and not skin_:
				skin_ = mesh.skin
		scene.free()
	return pieces.get(id)

static func cloth(set_: String,cloaked:=false) -> ShaderMaterial:
	if not cloths.has(set_):
		var m := ShaderMaterial.new()
		m.shader = load("res://garb.gdshader")
		for map in ["color","normal","orm"]:
			m.set_shader_parameter(map+"_map",load("res://assets/characters/%s_%s.webp"%[set_,map]))
		m.set_shader_parameter("weave",load("res://assets/materials/weave.webp"))
		m.set_shader_parameter("threads",{"garb":240.,"gear":150.}.get(set_,70.))
		cloths[set_] = m
	if cloaked and not cloths.has(set_+"/"):
		cloths[set_+"/"] = cloths[set_].duplicate()
		cloths[set_+"/"].set_shader_parameter("under",.62)
	return cloths[set_+"/" if cloaked else set_]

# Clothes and things that are carried are painted on two pictures, the first
# gear of a class on one of its own.
static func painted(id: String) -> String:
	for end in FORGES:
		if id.ends_with(end):
			return FORGES[end]
	return "gear" if id.substr(0,2) in ["Sh","Wa","Ne","Hd","Bk","Wp"] else "garb"

# Sews the pieces together and dyes them.
static func sew(ids: Array,dyes: Array,cloaked:=false,stain:=Color.WHITE,caps:=[]) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	for set_ in ["garb","gear"]+FORGES.values():
		var points := PackedVector3Array()
		var normals := PackedVector3Array()
		var tangents := PackedFloat32Array()
		var colours := PackedColorArray()
		var places := PackedVector2Array()
		var bones := PackedInt32Array()
		var weights := PackedFloat32Array()
		var index := PackedInt32Array()
		var held := true
		for id in ids:
			var form := piece(id) if painted(id)==set_ else null
			if not form:
				continue
			var a := form.surface_get_arrays(0)
			var first := points.size()
			points.append_array(a[Mesh.ARRAY_VERTEX])
			normals.append_array(a[Mesh.ARRAY_NORMAL])
			tangents.append_array(a[Mesh.ARRAY_TANGENT])
			places.append_array(a[Mesh.ARRAY_TEX_UV])
			held = held and a[Mesh.ARRAY_BONES]!=null
			if held:
				bones.append_array(a[Mesh.ARRAY_BONES])
				weights.append_array(a[Mesh.ARRAY_WEIGHTS])
			var zones: PackedColorArray = a[Mesh.ARRAY_COLOR]
			for i in zones.size():
				zones[i] = (caps if caps and id.begins_with("Hd") else dyes)[roundi(zones[i].r*16.)]*(stain if id.begins_with("Top") else Color.WHITE)
			colours.append_array(zones)
			var own: PackedInt32Array = a[Mesh.ARRAY_INDEX]
			for i in own.size():
				own[i] += first
			index.append_array(own)
		if points.is_empty():
			continue
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = points
		arrays[Mesh.ARRAY_NORMAL] = normals
		arrays[Mesh.ARRAY_TANGENT] = tangents
		arrays[Mesh.ARRAY_COLOR] = colours
		arrays[Mesh.ARRAY_TEX_UV] = places
		if held:
			arrays[Mesh.ARRAY_BONES] = bones
			arrays[Mesh.ARRAY_WEIGHTS] = weights
		arrays[Mesh.ARRAY_INDEX] = index
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
		mesh.surface_set_material(mesh.get_surface_count()-1,cloth(set_,cloaked and set_!="gear"))
	return mesh

const DEEP := 1.65

static func dyes_of(job: int,flesh: Color,plate:="") -> Array:
	var list := []
	for hue in SETS[job][2]:
		list.append(Color(hue) if hue else Color.WHITE)
	# Cloth that has been on the road.
	for zone in [MAIN,SECOND]:
		list[zone] = Color.from_hsv(list[zone].h,list[zone].s*.85,list[zone].v*.94)
	# The pictures are pale: a deeper dye keeps the night on the clothes.
	for zone in list.size():
		var dye: Color = list[zone]
		list[zone] = Color(pow(dye.r,DEEP),pow(dye.g,DEEP),pow(dye.b,DEEP))*Color(.88,.88,.88)
	list[SKIN] = flesh
	if plate:
		list[METAL] = Color(plate)*Color(.8,.8,.8)
	list[GLOW].a = 0.
	return list

# The scarf that closes the collar.
static func scarf(job: int) -> Color:
	return Color("3a2a20") if job<0 else Color(SETS[job][2][SECOND]).darkened(.35)

# A weapon or another thing that is not worn.
static func thing(id: String,job: int) -> Mesh:
	var key := "%s%d"%[id,job]
	if not sewn.has(key):
		sewn[key] = sew([id],dyes_of(job,Color.WHITE))
	return sewn[key]

# The pieces a hero shows, after what was found on the road took its place.
static func choice(look: Node3D,job: int,woman: bool,helm: bool,origin:=0) -> Array:
	var ids: Array = SETS[job][0].duplicate()
	var swap := func(start: String,to: String):
		for i in range(ids.size()-1,-1,-1):
			if ids[i].begins_with(start):
				ids.remove_at(i)
		if to:
			ids.append(to)
	if woman and ("TopStrap" in ids or "TopFur" in ids or "TopGi" in ids or "TopVest" in ids):
		ids.append("Bind")
	var worn: Array = look.trophies
	var gear: Array = look.gear
	var clad: Array = look.clad
	# Where nothing was found yet there are only linen, wool and plain shoes.
	if not clad[CHEST]:
		for start in ["Top","Low","Wa","Ne","Sh","Bk","Bind"]:
			swap.call(start,"")
		if clad[ARMS] and "BkWarden" in SETS[job][0]:
			ids.append_array(["BkWarden","BkQuiver"])
		ids.append_array(["TopLinen","WaPlain"])
		swap.call("Arm","ArmLinen" if not (clad[HANDS] and "ArmForged" in ids) else "ArmForged")
	# The bow is a weapon, though it hangs on the back.
	if not clad[ARMS]:
		ids.erase("BkWarden")
		ids.erase("BkQuiver")
	if not clad[HANDS]:
		swap.call("Cuff","")
		if "ArmForged" in ids or "ArmPlate" in ids:
			swap.call("Arm","ArmSleeve")
		swap.call("Hand","HandBare")
	if not clad[LEGS]:
		swap.call("Leg","LegLinen")
	if not clad[FEET] and not "FootBare" in ids:
		swap.call("Boot","BootPoor")
	if RAGS.has(origin):
		var rag: Dictionary = RAGS[origin]
		var flesh: String = rag.skin[int(woman)]
		var dress := func(start: String):
			if start in rag.wears:
				ids.append(start+rag.set)
			if start in rag.bare:
				ids.append(start+flesh)
		if not clad[CHEST]:
			for start in ["Top","Arm","Wa"]:
				# Found gauntlets keep the steel of the arm.
				if start=="Arm" and "ArmForged" in ids:
					continue
				swap.call(start,"")
				dress.call(start)
			dress.call("Low")
			if woman:
				dress.call("Bind")
			if not clad[HANDS]:
				dress.call("Cuff")
				dress.call("Wrist")
		if not clad[LEGS]:
			swap.call("Leg","")
			dress.call("Leg")
		if not clad[FEET] and not "FootBare" in ids:
			swap.call("Boot","")
			dress.call("Boot")
			dress.call("Foot")
		# The root of the neck: armour covers it, and the pictures of the body are
		# not read for that alone. A coat of fur has no other neck.
		if not clad[CHEST] or origin==3:
			ids.append("Throat"+flesh)
		for id in ["Arm","Hand","Foot"]:
			if id+"Bare" in ids:
				swap.call(id,id+flesh)
	# The bracer of a ring is cut on the plate of old, or it would go through
	# the forged steel.
	if gear[5]>=0 and "ArmForged" in ids:
		swap.call("Arm","ArmPlate")
	if gear[5]>=0:
		swap.call("Cuff","")
	if gear[1]==1 and not shod(job):
		swap.call("Foot","")
		swap.call("Boot","BootPlate" if robed(ids) else "")
	if gear[3]>=0:
		swap.call("Sh","")
	if gear[4]>=0:
		for id in COLLARS:
			ids.erase(id)
	# Steel on the forearm does not go through a wide sleeve.
	if gear[5]>=0 and not "ArmPlate" in ids and not "ArmBare" in ids and not "ArmSkin" in ids and not "ArmLean" in ids and not "ArmPelt" in ids and not "ArmLinen" in ids:
		swap.call("Arm","ArmSleeve")
	if worn.size()>4:
		var apt: bool = worn[2]>=0 and suits(job,2,Loot.FINDS[worn[2]][4])
		if worn[2]>=0 and not apt:
			# Their buckles would come through a breastplate.
			for id in OLDER:
				if id in ids:
					swap.call("Top",OLDER[id][0])
					ids.append(OLDER[id][1])
		if worn[2]>=0 and not "TopPlate" in ids and not apt:
			ids.append("Breast")
		# A plain jerkin has no shoulders.
		if worn[2]>=0 and Loot.FINDS[worn[2]][2]==0:
			swap.call("Sh","")
		if worn[3]>=0:
			swap.call("Hand","")
			# No rags under a glove.
			if RAGS.has(origin):
				ids.erase("Cuff"+RAGS[origin].set)
		if worn[4]>=0 and not suits(job,4,Loot.FINDS[worn[4]][4]):
			swap.call("Leg","")
			var steel: bool = "BootPlate" in ids or ids.any(func(id): return id.begins_with("Boot") and forged(id) and id!="BootPoor")
			swap.call("Boot" if steel else "?","BootTall" if steel else "")
	if origin in CROPPED and "Leg"+RAGS[origin].set in ids and ids.any(func(id): return id in LOW_BOOTS):
		swap.call("Leg","LegLinen")
	var cap: String = SETS[job][1] if look.hat=="own" else look.hat
	if not helm and cap.begins_with("Hd"):
		ids.append(cap)
	return ids

# The headgear this find is shown with, "" when it has a shape of its own.
static func hat(job: int,find: int) -> String:
	if CAPS.has(find):
		return CAPS[find]
	return SETS[job][1] if job>=0 and SETS[job][1] in HATS.get(find,[]) else ""

# A class with a gear of its own (art/forged.py) wears that when it finds a
# thing without a shape of its own: a plain breastplate, plain greaves.
static func suits(job: int,slot: int,form: String) -> bool:
	if slot==2:
		return form in ["","Strap"] and SETS[job][0].any(func(id): return id.begins_with("Top") and forged(id))
	return slot==4 and form=="LegPlate" and "LegForged" in SETS[job][0]

static func shod(job: int) -> bool:
	return job>=0 and SETS[job][0].any(func(id): return id.begins_with("Boot") and forged(id))

static func forged(id: String) -> bool:
	return FORGES.keys().any(func(end): return id.ends_with(end))

static func robed(ids: Array) -> bool:
	return "LowRobe" in ids or "LowRag" in ids

# Dresses the body, see champion.gd outfit(). An unchanged one costs a comparison.
static func wear(look: Node3D,job: int,origin: int,list: Array,helm: bool):
	var body: MeshInstance3D = look.pieces.Hero
	if job<0:
		return
	var ids := choice(look,job,list[Visage.SEX]==1,helm,origin)
	var plate := ""
	if look.trophies.size()>2 and look.trophies[2]>=0:
		plate = look.PLATE[look.trophies[2]][0]
	var key := "%d/%d/%d/%s/%s"%[job,origin,list[Visage.SKIN],plate,"".join(ids)]
	look.pieces.Skirt.visible = false
	look.pieces.Shoes.visible = false
	look.cape.visible = not job in OPEN and look.cloaked or look.gear[4]>=0
	var cloaked: bool = look.cape.visible
	if cloaked:
		key += "/cloak"
	# A wide skirt pushes the cloak away from the legs.
	var wide := robed(ids) or "LowTail" in ids
	# Found greaves reach the hips and would come through a robe.
	look.pieces.Boots.visible = look.gear[1]==1 and not robed(ids) and not shod(job)
	look.cape.material_override.set_shader_parameter("clear",.13 if wide else (.09 if "LowTabard" in ids else .05))
	# A long beard lies over a breastplate, not through it.
	var chin: Node = look.find_child("Chin",true,false)
	if chin:
		if not chin.has_meta("rest"):
			chin.set_meta("rest",chin.position)
		chin.position = chin.get_meta("rest")+(Vector3(0,.03,.045) if "Breast" in ids or "TopForged" in ids else Vector3.ZERO)
	# The gorget closes the neck: no scarf.
	var wrap: Node = look.find_child("Wrap",true,false)
	if wrap:
		wrap.visible = not "TopForged" in ids and not (RAGS.has(origin) and "Top"+RAGS[origin].set in ids)
	if look.get_meta("garb","")!=key:
		look.set_meta("garb",key)
		if not sewn.has(key):
			# Trying many looks must not fill the memory of a phone.
			if sewn.size()>24:
				sewn.clear()
			# A hat keeps the colours of the class it was made for.
			var from = Loot.CAPS.find_key(look.trophies[1]) if look.trophies.size()>1 else null
			var caps := dyes_of(from,Color.WHITE) if from!=null else []
			var chest: int = look.trophies[2] if look.trophies.size()>2 else -1
			sewn[key] = sew(ids,dyes_of(job,Visage.bareness(list,origin),plate),cloaked,STAIN.get(chest,Color.WHITE),caps)
		body.mesh = sewn[key]
		body.skin = look.bound("garb",skin_)
		for mark in ["pattern","flat","cut"]:
			body.remove_meta(mark)
	body.material_override = null

# Another figure in the same clothes: the doubles of the arts.
static func copy(from: Node3D,to: Node3D):
	if not from.has_meta("garb"):
		return
	for id in ["Hero","Skirt","Shoes"]:
		to.pieces[id].visible = from.pieces[id].visible
	to.cape.visible = from.cape.visible
	to.pieces.Hero.mesh = from.pieces.Hero.mesh
	to.pieces.Hero.skin = from.pieces.Hero.skin
	to.pieces.Hero.material_override = null
	to.set_meta("garb",from.get_meta("garb"))
