extends RefCounted

# The body of the hero: every origin has proportions of its own, a woman is
# not a smaller man, and the player chooses height and build. Nothing is
# modelled again: bones become longer or shorter, and what they carry grows
# around them, so armour, gloves and cloaks found later fit any body.
const Visage = preload("res://visage.gd")
const Posture = preload("res://posture.gd")
# Size of the whole figure. Legs, trunk, neck and arms: length of the bones.
# Shoulders: their width. The rest is thickness. Sister: how much the women
# differ from the men, 1 as WOMAN says.
const RACE := [
	{"size":1.12,"throat":1.04,"shoulders":1.03},
	{"size":1.13,"legs":1.11,"trunk":1.02,"neck":1.20,"arms":1.05,"shoulders":.97,"chest":.89,"waist":.82,"hips":.90,"limb":.83,"head":.97,"hands":.95,"feet":.95,"throat":.98},
	{"size":1.09,"legs":.74,"trunk":.93,"neck":.74,"arms":.93,"shoulders":1.24,"chest":1.30,"waist":1.32,"hips":1.20,"limb":1.40,"head":1.14,"hands":1.24,"feet":1.18,"throat":1.26,"sister":.70},
	{"size":1.21,"legs":1.,"trunk":1.03,"neck":.92,"arms":1.09,"shoulders":1.18,"chest":1.16,"waist":.92,"hips":.98,"limb":1.16,"head":1.04,"hands":1.14,"feet":1.12,"throat":1.16,"sister":.80},
	{"size":1.11,"legs":1.08,"trunk":1.04,"neck":1.14,"arms":1.14,"shoulders":.97,"chest":.88,"waist":.76,"hips":.88,"limb":.79,"head":1.,"hands":1.06,"throat":.95},
	{"size":1.22,"legs":.95,"trunk":1.04,"neck":.82,"arms":1.13,"shoulders":1.28,"chest":1.29,"waist":1.10,"hips":1.06,"limb":1.36,"head":1.06,"hands":1.22,"feet":1.12,"throat":1.24,"sister":.65},
	{"size":.90,"legs":.86,"trunk":.90,"neck":.92,"arms":1.24,"shoulders":.92,"chest":.86,"waist":.88,"hips":.90,"limb":.80,"head":1.26,"hands":1.34,"feet":1.32,"throat":1.02},
	{"size":.92,"legs":.80,"trunk":.92,"neck":.80,"arms":.93,"shoulders":.93,"chest":1.02,"waist":1.16,"hips":1.10,"limb":1.,"head":1.20,"hands":1.08,"feet":1.32,"throat":1.16},
	{"size":1.24,"legs":.95,"trunk":1.03,"neck":.80,"arms":1.12,"shoulders":1.30,"chest":1.34,"waist":1.13,"hips":1.08,"limb":1.38,"head":1.10,"hands":1.25,"feet":1.14,"sister":.60},
	{"size":1.125,"legs":1.08,"trunk":1.02,"neck":1.14,"arms":1.03,"shoulders":1.02,"chest":.95,"waist":.86,"hips":.93,"limb":.90,"head":.98,"hands":.96,"feet":.97,"throat":1.02},
	{"size":1.17,"legs":.98,"trunk":1.03,"neck":.88,"arms":1.07,"shoulders":1.18,"chest":1.20,"waist":1.04,"hips":1.03,"limb":1.24,"head":1.04,"hands":1.12,"feet":1.06,"throat":1.14,"sister":.75},
	{"size":1.29,"legs":1.03,"trunk":1.02,"neck":1.12,"arms":1.32,"shoulders":1.17,"chest":1.09,"waist":.86,"hips":.94,"limb":1.08,"head":1.07,"hands":1.42,"feet":1.34,"throat":1.14,"sister":.70}]
const WOMAN := {"size":.935,"legs":1.04,"trunk":.97,"neck":1.06,"arms":.95,"shoulders":.80,"chest":.86,"waist":.76,"hips":1.06,"limb":.78,"head":.97,"hands":.90,"feet":.94}
const KEYS := ["size","legs","trunk","neck","arms","shoulders","chest","waist","hips","limb","head","hands","feet"]
# Where a people is made otherwise than the hero, on the points of whatever it
# wears: the middle of the place, how wide it is, and how the points move. Both
# sides are alike. "out": away from the bone of the arm that lies there.
const FORM := {
	2:[[Vector3(.0,1.10,.12),Vector3(.15,.12,.10),Vector3(.0,.0,.034)],
		[Vector3(.085,1.455,-.02),Vector3(.075,.055,.09),Vector3(.0,.026,-.002)],
		[Vector3(.215,1.405,-.01),Vector3(.075,.10,.12),Vector3(.005,.016,.0)],
		[Vector3(.0,1.33,-.13),Vector3(.16,.12,.09),Vector3(.0,.0,-.014)]],
	3:[[Vector3(.085,1.455,-.02),Vector3(.075,.055,.09),Vector3(.0,.022,-.006)],
		[Vector3(.10,1.30,.11),Vector3(.11,.10,.09),Vector3(.0,.0,.018)],
		[Vector3(.0,1.40,-.13),Vector3(.16,.12,.09),Vector3(.0,.006,-.020)],
		[Vector3(.0,1.06,.11),Vector3(.13,.08,.09),Vector3(.0,.0,-.012)]],
	4:[[Vector3(.0,1.08,.11),Vector3(.13,.09,.09),Vector3(.0,.0,-.022)],
		[Vector3(.0,1.36,-.13),Vector3(.15,.12,.09),Vector3(.0,.004,-.014)],
		[Vector3(.0,1.30,.12),Vector3(.12,.09,.08),Vector3(.0,.0,-.008)]],
	5:[[Vector3(.085,1.455,-.02),Vector3(.075,.055,.09),Vector3(.0,.040,-.003)],
		[Vector3(.215,1.405,-.01),Vector3(.075,.10,.12),Vector3(.006,.024,.0)],
		[Vector3(.10,1.31,.11),Vector3(.11,.09,.09),Vector3(.0,.0,.024)],
		[Vector3(.17,1.24,-.03),Vector3(.07,.12,.12),Vector3(.026,.0,-.008)],
		[Vector3(.0,1.38,-.13),Vector3(.16,.12,.09),Vector3(.0,.0,-.022)]],
	6:[[Vector3(.0,1.38,-.13),Vector3(.16,.13,.10),Vector3(.0,.010,-.032)],
		[Vector3(.0,1.06,.12),Vector3(.12,.08,.09),Vector3(.0,.0,.016)],
		[Vector3(.0,1.32,.12),Vector3(.13,.09,.08),Vector3(.0,.0,-.010)]],
	7:[[Vector3(.0,1.08,.12),Vector3(.15,.10,.10),Vector3(.0,.0,.028)],
		[Vector3(.12,1.02,.0),Vector3(.09,.09,.13),Vector3(.010,.0,.0)]],
	8:[[Vector3(.085,1.455,-.02),Vector3(.075,.055,.09),Vector3(.0,.048,-.004)],
		[Vector3(.215,1.405,-.01),Vector3(.075,.10,.12),Vector3(.006,.030,.0)],
		[Vector3(.10,1.31,.11),Vector3(.11,.09,.09),Vector3(.0,.0,.028)],
		[Vector3(.17,1.24,-.03),Vector3(.07,.12,.12),Vector3(.030,.0,-.010)],
		[Vector3(.0,1.36,-.13),Vector3(.16,.12,.09),Vector3(.0,.0,-.022)],
		[Vector3(.0,1.06,.12),Vector3(.13,.09,.10),Vector3(.0,.0,.010)]],
	10:[[Vector3(.085,1.455,-.02),Vector3(.075,.055,.09),Vector3(.0,.024,-.002)],
		[Vector3(.215,1.405,-.01),Vector3(.075,.10,.12),Vector3(.003,.016,.0)],
		[Vector3(.10,1.31,.11),Vector3(.11,.09,.09),Vector3(.0,.0,.016)],
		[Vector3(.17,1.24,-.03),Vector3(.07,.12,.12),Vector3(.018,.0,-.005)]],
	11:[[Vector3(.0,1.40,-.13),Vector3(.17,.13,.10),Vector3(.0,.012,-.038)],
		[Vector3(.09,1.455,-.03),Vector3(.07,.055,.09),Vector3(.0,.026,-.010)],
		[Vector3(.17,1.25,-.03),Vector3(.07,.11,.12),Vector3(.022,.0,-.008)],
		[Vector3(.0,1.08,.10),Vector3(.13,.09,.09),Vector3(.0,.0,-.014)]]}
# Thicker towards the hand: the forearms of those who carry iron.
const FOREARM := {2:.26,3:.14,4:0.,5:.24,6:.10,7:0.,8:.30,10:.16,11:.34}
# How much one step of build adds to each part.
const HEAVY := {"shoulders":.03,"chest":.07,"waist":.10,"hips":.06,"limb":.09}
static var skins := {}
static var breasts := {}
static var moulds := {}

static func plan(origin: int,list: Array) -> Dictionary:
	var p := {}
	var bulk: float = Visage.BULK[list[Visage.BUILD]]
	for key in KEYS:
		p[key] = RACE[origin].get(key,1.)*(lerpf(1.,WOMAN[key],RACE[origin].get("sister",1.)) if list[Visage.SEX]==1 else 1.)*(1.+HEAVY.get(key,0.)*bulk)
	p.size *= Visage.TALL[list[Visage.HEIGHT]]
	p["throat"] = RACE[origin].get("throat",sqrt(p.limb))*(.92 if RACE[origin].has("throat") and list[Visage.SEX]==1 else 1.)
	return p

# Length of each bone, as the place of the next one, and thickness: x and z
# across the bone, y along it.
static func measure(p: Dictionary) -> Array:
	var long := {"spine_01":p.trunk,"spine_02":p.trunk,"spine_03":p.trunk,"neck_01":p.trunk,"Head":p.neck}
	var thick := {"pelvis":Vector3(p.hips,1.,p.hips),"spine_01":Vector3(p.waist,p.trunk,p.waist),"spine_02":Vector3(lerpf(p.waist,p.chest,.5),p.trunk,lerpf(p.waist,p.chest,.5)),
		"spine_03":Vector3(p.chest,p.trunk,p.chest),"neck_01":Vector3(p.throat,p.neck,p.throat)}
	for side in ["_l","_r"]:
		for finger in ["thumb","index","middle","ring","pinky"]:
			for joint in ["_01","_02","_03"]:
				long[finger+joint+side] = p.hands
				thick[finger+joint+side] = Vector3.ONE*p.hands
		thick["hand"+side] = Vector3.ONE*p.hands
		thick["foot"+side] = Vector3.ONE*p.feet
		thick["ball"+side] = Vector3.ONE*p.feet
		long["ball"+side] = p.feet
		long["upperarm"+side] = p.shoulders
		long["lowerarm"+side] = p.arms
		long["hand"+side] = p.arms
		long["calf"+side] = p.legs
		long["foot"+side] = p.legs
		var arm := Vector3(p.limb,p.arms,p.limb)
		thick["clavicle"+side] = Vector3(sqrt(p.chest),p.shoulders,sqrt(p.chest))
		thick["upperarm"+side] = arm
		thick["lowerarm"+side] = arm
		thick["thigh"+side] = Vector3(lerpf(p.limb,p.hips,.4),p.legs,lerpf(p.limb,p.hips,.4))
		thick["calf"+side] = Vector3(p.limb,p.legs,p.limb)
	return [long,thick]

# Called whenever the outfit is drawn: new clothes have to fit as well.
static func wear(look: Node3D,origin: int,list: Array):
	var key := "%d%d%d%d"%[origin,list[Visage.SEX],list[Visage.BUILD],list[Visage.HEIGHT]]
	var p := {}
	if look.get_meta("figure","")!=key:
		look.set_meta("figure",key)
		p = plan(origin,list)
		look.stature = p.size
		look.scale = Vector3.ONE*p.size
		stand(look.skeleton,p)
		Posture.give(look,origin,list[Visage.SEX]==1)
	for mesh in look.skeleton.get_children():
		if mesh is MeshInstance3D and mesh.skin and mesh.get_meta("cut","")!=key:
			if not p:
				p = plan(origin,list)
			mesh.set_meta("cut",key)
			if not mesh.has_meta("pattern"):
				mesh.set_meta("pattern",mesh.skin)
				mesh.set_meta("flat",mesh.mesh)
			mesh.skin = fit(mesh.get_meta("pattern"),look.skeleton,p,key)
			if mesh==look.pieces.get("Hero"):
				mesh.mesh = tailored(mesh.get_meta("flat")) if list[Visage.SEX]==1 else mesh.get_meta("flat")
			if FORM.has(origin) and mesh.mesh:
				mesh.mesh = moulded(mesh.mesh if mesh==look.pieces.get("Hero") else mesh.get_meta("flat"),origin,list[Visage.SEX]==1)
			elif mesh!=look.pieces.get("Hero"):
				mesh.mesh = mesh.get_meta("flat")

static func stand(bones: Skeleton3D,p: Dictionary):
	var long: Dictionary = measure(p)[0]
	for id in long:
		var bone := bones.find_bone(id)
		if bone<0:
			continue
		bones.set_bone_pose_position(bone,bones.get_bone_rest(bone).origin*long[id])
	# The clips move the hips by the length of the old legs: the root carries
	# them at the new height and the hips undo the change for the rest.
	var root := bones.find_bone("root")
	bones.set_bone_pose_scale(root,Vector3.ONE*p.legs)
	# Big feet grow around the ankle: the rest rises, or the soles would sink.
	bones.set_bone_pose_position(root,bones.get_bone_rest(root).origin+Vector3.UP*tread(bones,p))
	bones.set_bone_pose_scale(bones.find_bone("pelvis"),Vector3.ONE/p.legs)
	bones.set_bone_pose_scale(bones.find_bone("Head"),Vector3.ONE*p.head)

static func tread(bones: Skeleton3D,p: Dictionary) -> float:
	return bones.get_bone_global_rest(bones.find_bone("foot_l")).origin.y*(p.get("feet",1.)-1.)*1.6

static func fit(pattern: Skin,bones: Skeleton3D,p: Dictionary,key: String) -> Skin:
	var id := "%d/%s"%[pattern.get_instance_id(),key]
	if skins.has(id):
		return skins[id]
	if skins.size()>120:
		skins.clear()
	var thick: Dictionary = measure(p)[1]
	var cut: Skin = pattern.duplicate()
	for i in cut.get_bind_count():
		var bone := String(cut.get_bind_name(i))
		if bone=="" and cut.get_bind_bone(i)>=0:
			bone = bones.get_bone_name(cut.get_bind_bone(i))
		if thick.has(bone):
			cut.set_bind_pose(i,Transform3D(Basis.from_scale(thick[bone]),Vector3.ZERO)*pattern.get_bind_pose(i))
	skins[id] = cut
	return cut

# Clothes and armour on the body of a people, see FORM.
static func moulded(mesh: Mesh,origin: int,woman: bool) -> Mesh:
	var id := "%d/%d/%d"%[mesh.get_instance_id(),origin,int(woman)]
	if not moulds.has(id):
		if moulds.size()>24:
			moulds.clear()
		var made := ArrayMesh.new()
		# The first is kept, or its number could go to another mesh.
		moulds[id] = [made,mesh]
		var much := .6 if woman else 1.
		for part in mesh.get_surface_count():
			var arrays := mesh.surface_get_arrays(part)
			var before: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var after := before.duplicate()
			var touched := PackedByteArray()
			touched.resize(before.size())
			for i in before.size():
				var move := push(before[i],origin)*much
				if move.length_squared()<.0000002:
					continue
				after[i] = before[i]+move
				touched[i] = 1
			arrays[Mesh.ARRAY_VERTEX] = after
			arrays[Mesh.ARRAY_NORMAL] = Visage.bend(arrays[Mesh.ARRAY_NORMAL],before,after,arrays[Mesh.ARRAY_INDEX],touched,true)
			made.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays,[],{},mesh.surface_get_format(part) & Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS)
			made.surface_set_material(part,mesh.surface_get_material(part))
	return moulds[id][0]

# How far a point of the hero moves on the body of a people.
static func push(v: Vector3,origin: int) -> Vector3:
	var at := Vector3(absf(v.x),v.y,v.z)
	var move := Vector3.ZERO
	if at.y<.85 or at.x>.75:
		return move
	var middle := smoothstep(0.,.04,at.x)
	for lump in FORM[origin]:
		var near: float = ((at-lump[0])/lump[1]).length_squared()
		if near<6.:
			move += lump[2]*exp(-near)*Vector3(middle,1.,1.)
	if at.x>.40 and at.y>1.2:
		var more: float = smoothstep(.40,.52,at.x)*smoothstep(.72,.60,at.x)*FOREARM[origin]
		move += Vector3(0.,at.y-1.384,at.z+.015)*more
	return Vector3(move.x*(1. if v.x>=0. else -1.),move.y,move.z)

# A breastplate made for a woman.
static func tailored(mesh: Mesh) -> Mesh:
	if not breasts.has(mesh):
		if breasts.size()>8:
			breasts.clear()
		var made := ArrayMesh.new()
		breasts[mesh] = made
		for part in mesh.get_surface_count():
			swell(mesh,part,made)
	return breasts[mesh]

static func swell(mesh: Mesh,part: int,made: ArrayMesh):
	var arrays := mesh.surface_get_arrays(part)
	var before: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var after := before.duplicate()
	var touched := PackedByteArray()
	touched.resize(before.size())
	for i in before.size():
		var v := cut(before[i])
		if v.z>.02 and v.y>1.1 and v.y<1.46 and absf(v.x)<.17:
			var d := Vector2((absf(v.x)-.072)/.062,(v.y-1.285)/(.085 if v.y>1.285 else .058))
			var rise := exp(-d.length_squared())*.046
			v += Vector3(signf(v.x)*rise*.16,0.,rise)
		if v.distance_squared_to(before[i])>.0000002:
			after[i] = v
			touched[i] = 1
	arrays[Mesh.ARRAY_VERTEX] = after
	arrays[Mesh.ARRAY_NORMAL] = Visage.bend(arrays[Mesh.ARRAY_NORMAL],before,after,arrays[Mesh.ARRAY_INDEX],touched,true)
	made.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays,[],{},mesh.surface_get_format(part) & Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS)
	made.surface_set_material(part,mesh.surface_get_material(part))

# A narrow waist over full hips, small shoulder pieces, thin sleeves. Heights
# are those of the hero as he was modelled, with the arms straight out.
static func cut(v: Vector3) -> Vector3:
	var wide := absf(v.x)
	if v.y<1.24:
		if wide<.42:
			var waist := exp(-pow((v.y-1.07)/.085,2.))
			var hips := exp(-pow((v.y-.90)/.12,2.))
			return Vector3(v.x*(1.-.15*waist+.13*hips),v.y,v.z*(1.-.08*waist+.09*hips))
	elif wide>.13 and v.y<1.56:
		# Towards the joint, so that the inner edge stays where it was.
		var much := smoothstep(.13,.21,wide)*.24
		var joint := Vector3(signf(v.x)*minf(wide,.17),1.385,.012)
		return v.lerp(Vector3(v.x if wide>.30 else joint.x,joint.y,joint.z),much)
	return v
