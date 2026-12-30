extends RefCounted

# The looks a player chooses for the character: sex, height, build, colours,
# eyes, nose, mouth, hair and beard. A look is a list of small numbers, one for
# each entry of FIELDS; zero is always what the origin had before there was a
# choice, so characters made earlier stay as they were. Shapes come from
# art/visage.py.
enum {SEX,HEIGHT,BUILD,SKIN,EYES,IRIS,NOSE,MOUTH,HAIR,DYE,BEARD}
enum {HUMAN,ELF,DWARF,BEAST,DEAD,ORC,GOBLIN,HILL,IRON,HALFELF,HALFORC,TROLL}
const FIELDS := ["sex","height","build","skin","eyes","iris","nose","mouth","hair","dye","beard"]
const SEXES := ["Maschio","Femmina"]
const HEIGHTS := ["Media","Molto bassa","Bassa","Alta","Molto alta"]
const TALL := [1.,.92,.96,1.04,1.08]
const BUILDS := ["Media","Esile","Snella","Robusta","Massiccia"]
const BULK := [0.,-3.2,-1.6,1.9,3.8]
const EYE := ["Naturali","A mandorla","Grandi","Stretti","Malinconici","Infossati","Allungati"]
const NOSE_ := ["Naturale","Aquilino","Dritto","Largo","All’insù","Sottile","Tondo"]
const MOUTH_ := ["Naturale","Sottile","Carnosa","Larga","Piccola","Severa","Sorridente"]
# Pictures and meshes are numbered as in STYLES of art/visage.py.
# How far each choice goes from the first: as they were drawn some could not be
# told apart on the heavier heads, or on the small screen of a phone.
const PUSH := {"eyes":[0.,2.2,1.,1.3,1.8,1.6,1.8],"nose":[0.,1.3,3.,1.5,1.25,1.7,1.35],"mouth":[0.,1.6,1.3,1.6,1.4,1.6,1.5]}
const STYLE := ["Della stirpe","Corti","Folti","Ciuffo","Rasati ai lati","Caschetto","Caschetto e ciuffo","Lunghi","Coda","Treccia","Ricci","Nessuno"]
const BALD := 11
# Hair modelled for one people alone (art/manes.py), what "Della stirpe" is for
# the peoples of SCULPTED.
const OWN := 20
# One for each origin, men and women: two people of the same people must not
# be taken for each other from behind.
const OWN_STYLE := [[1,7,1,BALD,BALD,4,BALD,10,7,8,2,3],[7,7,10,7,5,9,8,6,8,7,9,10]]
const BEARDS := [["Nessuna","Corta","Lunga"],[],["Intrecciata","Corta","Lunga","Nessuna"],[],["Nessuna","Corta","Lunga"],["Nessuna","Corta","Lunga","Intrecciata"],[],[],["Nessuna","Corta","Lunga"],["Nessuna","Corta"],["Nessuna","Corta","Lunga","Intrecciata"],["Nessuna","Lunga"]]
# Colours, the first is the one of the origin.
const SKINS := [
	["daa48b","cd8f70","b57554","90573d","663d2d"],
	["9698d0","80a8f1","d7d3d0","656196","9bb8a3"],
	["e2a18b","d08969","ae6b4d","8a4f38","e28870"],
	["b8743a","8a8a90","e2d6c0","5a3a28","3a363c"],
	["98bcc5","d8d6c5","6f9198","b5bc8a","928bac"],
	["7e8a61","5d7e79","949181","615f48","435b3c"],
	["949c5b","6d9969","aa9f57","60858d","987552"],
	["dea189","cf896f","b47155","8e543d","eb997b"],
	["949599","b99481","83977c","d3d1d8","696b70"],
	["deb29d","d39d7f","bd8260","95624a","c1abad"],
	["a3997b","8c957f","b58d73","796452","c0b0a0"],
	["6a8e9d","5c8070","848ea4","748e50","4e6681"]]
# What the picture of the skin, or the fur of the beast folk, is multiplied by.
# The first is the picture as it was painted. SKINS shows the cheek in the light
# of the page: change the two together.
const FLESH := [
	[Color(1.,1.,1.),Color(.94,.87,.80),Color(.83,.71,.60),Color(.66,.53,.44),Color(.47,.37,.32)],
	[Color(1.,1.,1.),Color(.85,1.10,1.16),Color(1.43,1.39,1.),Color(.67,.64,.72),Color(1.03,1.21,.78)],
	[Color(1.,1.,1.),Color(.92,.85,.75),Color(.77,.66,.55),Color(.61,.49,.40),Color(1.,.84,.80)],
	[Color(1.,1.,1.),Color(.75,1.05,1.75),Color(1.9,2.3,3.),Color(.62,.55,.55),Color(.36,.44,.66)],
	[Color(1.,1.,1.),Color(1.42,1.14,1.),Color(.73,.77,.77),Color(1.19,1.,.70),Color(.96,.74,.87)],
	[Color(1.,1.,1.),Color(.74,.91,1.25),Color(1.18,1.05,1.34),Color(.77,.69,.75),Color(.53,.66,.62)],
	[Color(1.,1.,1.),Color(.74,.98,1.15),Color(1.15,1.02,.95),Color(.65,.85,1.55),Color(1.03,.75,.90)],
	[Color(1.,1.,1.),Color(.93,.85,.81),Color(.81,.70,.62),Color(.64,.52,.45),Color(1.06,.93,.90)],
	[Color(1.,1.,1.),Color(1.25,.99,.84),Color(.89,1.01,.81),Color(1.43,1.4,1.41),Color(.71,.72,.73)],
	[Color(1.,1.,1.),Color(.95,.88,.81),Color(.85,.73,.61),Color(.67,.55,.47),Color(.87,.96,1.1)],
	[Color(1.,1.,1.),Color(.86,.97,1.03),Color(1.11,.92,.94),Color(.74,.65,.67),Color(1.18,1.15,1.3)],
	[Color(1.,1.,1.),Color(.87,.90,.71),Color(1.24,1.,1.04),Color(1.09,1.,.51),Color(.73,.72,.82)]]
const FACE := [[0,0,0,1,1],[0,0,0,0,0],[2,2,2,1,2],[0,0,0,0,0],[3,3,3,3,3],[2,2,2,2,2],[3,3,3,3,3],[0,0,0,1,0],[2,2,2,2,2],[0,0,0,1,0],[2,2,2,2,2],[3,3,3,3,3]]
# Peoples whose head is of the second generation (art/heads.py): a skin painted
# and engraved for them, a neck, eyeballs behind the lids. The number is that
# of the picture; the colour of the cheeks in it goes to the body.
const SCULPTED := {HUMAN:Vector3(.540,.388,.312),ELF:Vector3(.290,.278,.381),DWARF:Vector3(.555,.356,.284),DEAD:Vector3(.285,.342,.349),ORC:Vector3(.216,.226,.145),GOBLIN:Vector3(.288,.280,.148),HILL:Vector3(.575,.385,.306),
	IRON:Vector3(.232,.226,.226),HALFELF:Vector3(.545,.412,.345),HALFORC:Vector3(.300,.265,.196),TROLL:Vector3(.185,.248,.276)}
const IRISES := [
	["7a5a3a","3f78c0","4f9a4a","8a8f98","b8862a","2c2420"],
	["9fd0ff","62ffd8","c79bff","ffe08a","ff9ab0","ffffff"],
	["7a5a3a","3f78c0","4f9a4a","8a8f98","b8862a","2c2420"],
	["ffb030","9ae04a","62b8ff","ff6a30","e8e8e8","c79bff"],
	["62ffd8","62b4ff","c79bff","ff6a4a","e8f0ff","b8ff62"],
	["b8862a","c0482a","8a8f98","4f9a4a","7a5a3a","2c2420"],
	["ffd83a","ff8a30","9ae04a","ff5a4a","62d8ff","e8e8e8"],
	["7a5a3a","4f9a4a","3f78c0","8a8f98","b8862a","2c2420"],
	["ff5a2a","ffd83a","ff9a50","e8e8e8","9ae04a","ff4a6a"],
	["4f9a7a","3f78c0","7a5a3a","8a8f98","b8862a","7a5aa0"],
	["7a5a3a","b8862a","4f9a4a","8a8f98","c0482a","2c2420"],
	["ffb84a","9ae04a","62d8ff","ff7a4a","e8e8e8","c79bff"]]
const DYES := [
	["8a5230","1e1916","4a2f20","b88548","e0c48a","c04a1a","8c8c90","ece8e0"],
	["dfe6f4","1e1c2a","5a5f9a","e0c48a","8fd0d8","b27ac8","8c8c98","c86a5a"],
	["c04a1a","1e1916","5a3420","b88548","e0c48a","8a5230","8c8c90","ece8e0"],
	["4a2c18","1e1916","8a5230","c07a34","e0c48a","c04a1a","8c8c90","ece8e0"],
	["2a2c38","ece8e0","6a7480","3a5a60","5a3a5c","62b8a8","8a2a30","c8b890"],
	["1e1916","4a2f20","8c8c90","ece8e0","8a2a20","5a3420","3a4a30","c07a34"],
	["2a2620","ece8e0","8a3a20","5a5a30","b88548","8c8c90","4a2a4a","c04a1a"],
	["7a4a28","4a2f20","b88548","1e1916","c04a1a","e0c48a","8c8c90","ece8e0"],
	["1a1614","3a3432","8c8c90","ece8e0","6a1a18","4a2f20","2a3440","8a5230"],
	["b88548","1e1916","5a3a24","e0c48a","dfe6f4","c04a1a","8c8c98","ece8e0"],
	["2a201a","5a5650","5a3420","8a5230","b88548","8a2a20","8c8c90","ece8e0"],
	["b85a24","3a4a30","2a3a5a","8c8c90","ece8e0","7a2a5a","1e1916","4a6a5a"]]
static var store: Resource
static var heads := {}
static var paints := {}

# How many choices an entry has, for an origin and a sex.
static func count(field: int,origin: int,sex:=0) -> int:
	match field:
		SEX: return SEXES.size()
		HEIGHT: return HEIGHTS.size()
		BUILD: return BUILDS.size()
		SKIN: return SKINS[origin].size()
		EYES: return EYE.size()
		IRIS: return IRISES[origin].size()
		NOSE: return NOSE_.size()
		MOUTH: return MOUTH_.size()
		HAIR: return STYLE.size()
		DYE: return DYES[origin].size()
		BEARD: return maxi(1,BEARDS[origin].size()) if sex==0 else 1
	return 1

static func plain() -> Array:
	var list := []
	list.resize(FIELDS.size())
	list.fill(0)
	return list

# Anything read from a save becomes a look that exists.
static func tidy(list,origin: int) -> Array:
	var good := plain()
	if list is Array:
		for i in mini(list.size(),good.size()):
			if list[i] is int and list[i]>=0 and list[i]<count(i,origin,good[SEX]):
				good[i] = list[i]
	return good

static func any(origin: int) -> Array:
	var list := plain()
	for i in list.size():
		list[i] = randi()%count(i,origin,list[SEX])
	return list

# The number of the style really worn, BALD for none.
static func style(list: Array,origin: int) -> int:
	return list[HAIR] if list[HAIR]>0 else (OWN if SCULPTED.has(origin) else OWN_STYLE[list[SEX]][origin])

# The style that would be there twice in the list, 0 for none. A sculpted
# people has hair of its own, that is none of the others.
static func twin(origin: int,sex: int) -> int:
	return 0 if SCULPTED.has(origin) else OWN_STYLE[sex][origin]

# Whether the colour of the hair is seen anywhere.
static func dyed(list: Array,origin: int) -> bool:
	return style(list,origin)!=BALD or list[SEX]==0 and not BEARDS[origin].is_empty() and BEARDS[origin][list[BEARD]]!="Nessuna"

# ------------------------------------------------------------------ meshes

static func shelf(id: String) -> Dictionary:
	if not store:
		store = load("res://assets/characters/visage.res")
	return store.get_meta(id)

# A part of the head ("Skin", "Eyes", "Brows") with the features chosen.
static func part(id: String,origin: int,list: Array) -> Mesh:
	var features := [["eyes",list[EYES]],["nose",list[NOSE]],["mouth",list[MOUTH]]]
	var row: Dictionary = shelf("heads")["%s%d%d"%[id,list[SEX],origin]]
	var key := "%s%d%d"%[id,list[SEX],origin]
	for f in features:
		if row.shapes.has("%s%d"%f):
			key += "%s%d"%f
	if heads.has(key):
		return heads[key]
	# Trying many faces must not fill the memory of a phone.
	if heads.size()>40:
		heads.clear()
	var arrays: Array = row.arrays.duplicate()
	var before: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var after := before.duplicate()
	var touched := PackedByteArray()
	touched.resize(before.size())
	var moved := false
	for f in features:
		var shape: Array = row.shapes.get("%s%d"%f,[])
		if shape.is_empty():
			continue
		moved = true
		var moves: PackedVector3Array = shape[1]
		# The slits of the beast would close.
		var push: float = 1. if origin==BEAST and f[0]=="eyes" else PUSH[f[0]][f[1]]
		var at := 0
		for i in shape[0]:
			after[i] += moves[at]*push
			touched[i] = 1
			at += 1
	if moved:
		arrays[Mesh.ARRAY_VERTEX] = after
		arrays[Mesh.ARRAY_NORMAL] = bend(arrays[Mesh.ARRAY_NORMAL],before,after,arrays[Mesh.ARRAY_INDEX],touched)
	heads[key] = solid(arrays,true)
	return heads[key]

# The neck of a sculpted head, on the bones of the body.
static func neck(origin: int,sex: int,pattern: Skin) -> Mesh:
	var key := "Neck%d%d"%[sex,origin]
	if not heads.has(key):
		var row: Dictionary = shelf("heads")[key]
		var arrays: Array = row.arrays.duplicate()
		var place := {}
		for i in pattern.get_bind_count():
			place[String(pattern.get_bind_name(i))] = i
		var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES].duplicate()
		for i in bones.size():
			bones[i] = place[row.joints[bones[i]]]
		arrays[Mesh.ARRAY_BONES] = bones
		heads[key] = solid(arrays,true)
	return heads[key]

# Normals turn as much as the faces around them, so that the seams of the
# picture stay invisible.
static func bend(normals: PackedVector3Array,before: PackedVector3Array,after: PackedVector3Array,index: PackedInt32Array,touched: PackedByteArray,weld:=false) -> PackedVector3Array:
	# Points in the same place, parted by the border of a picture, turn as one.
	var same := PackedInt32Array()
	same.resize(before.size())
	var first := {}
	for i in before.size():
		same[i] = first.get_or_add(before[i],i) if weld and touched[i] else i
	var old := PackedVector3Array()
	var new := PackedVector3Array()
	old.resize(before.size())
	new.resize(before.size())
	for t in range(0,index.size(),3):
		var a := index[t]
		var b := index[t+1]
		var c := index[t+2]
		if touched[a]+touched[b]+touched[c]==0:
			continue
		var was := (before[c]-before[a]).cross(before[b]-before[a])
		var is_ := (after[c]-after[a]).cross(after[b]-after[a])
		for i in [a,b,c]:
			old[same[i]] += was
			new[same[i]] += is_
	var out := normals.duplicate()
	for i in out.size():
		var one := same[i]
		if old[one]!=Vector3.ZERO and new[one]!=Vector3.ZERO:
			out[i] = (Quaternion(old[one].normalized(),new[one].normalized())*out[i]).normalized()
	return out

static func solid(arrays: Array,mapped: bool) -> Mesh:
	if mapped:
		var tool := SurfaceTool.new()
		tool.create_from_arrays(arrays)
		tool.generate_tangents()
		return tool.commit()
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	return mesh

# The hair of a people is modelled on its own head. The styles open to all were
# grown on the head nobody has: the locks follow the higher, flatter or wider
# skull of each people, or the skin would show.
static func hair(number: int,sex: int,origin: int = HUMAN) -> Mesh:
	var key := "own%d%d"%[origin,sex] if number==OWN else "hair%d%d%d"%[number,sex,origin]
	if not heads.has(key):
		var arrays: Array = shelf("styles")[key if number==OWN else "s%d%d"%[number,sex]].arrays.duplicate()
		if number!=OWN and origin!=BEAST:
			var after: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX].duplicate()
			var way := swell(origin,sex)
			for i in after.size():
				after[i] += led(way,after[i])
			arrays[Mesh.ARRAY_VERTEX] = after
		heads[key] = solid(arrays,true)
	return heads[key]

# Locks that are not the hair of the head: a tail, a mane round the neck.
static func tuft(id: String) -> Mesh:
	if not heads.has(id):
		heads[id] = solid(shelf("styles")[id].arrays,true)
	return heads[id]

# A beard modelled on the face of its people, null where there is none.
static func whiskers(kind: String,origin: int) -> Mesh:
	var id: String = {"Corta":"short","Lunga":"long","Intrecciata":"plait"}.get(kind,"")+str(origin)
	if not heads.has(id):
		heads[id] = solid(shelf("styles")[id].arrays,true) if shelf("styles").has(id) else null
	return heads[id]

# How far the skull of a people lies from the one the hair was grown on, seen
# from the middle of the head: rows from below to the top, columns around.
const MIDDLE := Vector3(0.,1.665,.03)
const ROWS := 16
const COLUMNS := 28
static var skulls := {}
static var jaws := {}
const GRAIN := .011

static func swell(origin: int,sex: int) -> PackedVector3Array:
	var key := origin*2+sex
	if skulls.has(key):
		return skulls[key]
	var first: Array = shelf("heads")["Skin%d%d"%[sex,HUMAN]].arrays
	var other: Array = shelf("heads")["Skin%d%d"%[sex,origin]].arrays
	# The same point of the picture is the same point of the face.
	var there := {}
	for i in other[Mesh.ARRAY_VERTEX].size():
		there[(other[Mesh.ARRAY_TEX_UV][i]*8192.).round()] = other[Mesh.ARRAY_VERTEX][i]
	# A sculpted head has a picture of its own, and says itself what was where.
	var twin: PackedVector3Array = shelf("heads")["Skin%d%d"%[sex,origin]].get("twin",PackedVector3Array())
	var sum := PackedVector3Array()
	var many := PackedFloat32Array()
	var chins := {}
	sum.resize(ROWS*COLUMNS)
	many.resize(ROWS*COLUMNS)
	for i in twin.size() if twin.size() else first[Mesh.ARRAY_VERTEX].size():
		var p: Vector3 = twin[i] if twin.size() else first[Mesh.ARRAY_VERTEX][i]
		var q = other[Mesh.ARRAY_VERTEX][i] if twin.size() else there.get((first[Mesh.ARRAY_TEX_UV][i]*8192.).round())
		if q!=null and sex==0 and p.y<1.67:
			var box := Vector3i((p/GRAIN).round())
			if not chins.has(box):
				chins[box] = []
			chins[box].append([p,q-p])
		# Ears go their own way, and the neck has no hair on it.
		if q==null or p.y<1.50 or absf(p.x)>.0735 and p.y<1.675:
			continue
		var at := spot(p)
		var cell := int(roundf(at.x))*COLUMNS+int(roundf(at.y))%COLUMNS
		sum[cell] += q-p
		many[cell] += 1.
	# Where no point fell, what lies around decides.
	var known: Array = range(sum.size()).map(func(i): return many[i]>0.)
	for i in sum.size():
		if known[i]:
			sum[i] /= many[i]
	for turn in ROWS:
		var next := sum.duplicate()
		var found := known.duplicate()
		for i in sum.size():
			if many[i]>0.:
				continue
			var row := i/COLUMNS
			var column := i%COLUMNS
			var total := Vector3.ZERO
			var n := 0
			for k in [row*COLUMNS+(column+1)%COLUMNS,row*COLUMNS+(column+COLUMNS-1)%COLUMNS,mini(row+1,ROWS-1)*COLUMNS+column,maxi(row-1,0)*COLUMNS+column]:
				if known[k]:
					total += sum[k]
					n += 1
			if n:
				next[i] = total/n
				found[i] = true
		sum = next
		known = found
	skulls[key] = sum
	if sex==0:
		jaws[origin] = chins
	return sum

static func spot(p: Vector3) -> Vector2:
	var d := p-MIDDLE
	return Vector2(clampf((atan2(d.y,Vector2(d.x,d.z).length())+PI*.5)/PI,0.,1.)*(ROWS-1),fposmod(atan2(d.x,d.z)/TAU,1.)*COLUMNS)

static func led(way: PackedVector3Array,p: Vector3) -> Vector3:
	var at := spot(p)
	var row := mini(int(at.x),ROWS-2)
	var column := int(at.y)%COLUMNS
	var side := (column+1)%COLUMNS
	var t := at.y-floorf(at.y)
	var low := way[row*COLUMNS+column].lerp(way[row*COLUMNS+side],t)
	var high := way[(row+1)*COLUMNS+column].lerp(way[(row+1)*COLUMNS+side],t)
	# Long hair lies on the shoulders, which are the same for everybody.
	return low.lerp(high,at.x-row)*smoothstep(1.46,1.57,p.y)

# What the skin right below does.
static func drawn(chins: Dictionary,way: PackedVector3Array,p: Vector3) -> Vector3:
	var box := Vector3i((p/GRAIN).round())
	var total := Vector3.ZERO
	var weight := .0
	for x in range(-1,2):
		for y in range(-1,2):
			for z in range(-1,2):
				for row in chins.get(box+Vector3i(x,y,z),[]):
					var w := 1./(p.distance_squared_to(row[0])+.00001)
					total += row[1]*w
					weight += w
	# Far from the skin the two ways join.
	var near := clampf(weight/20000.,0.,1.)
	return led(way,p).lerp(total/maxf(weight,1.),near)

# Fur lies under the hair.
static func crown(origin: int) -> Transform3D:
	if origin==BEAST:
		var middle := Vector3(0.,1.64,-.03)
		return Transform3D(Basis.from_scale(Vector3(1.09,1.07,1.09)),middle-middle*Vector3(1.09,1.07,1.09))
	return Transform3D.IDENTITY

# ---------------------------------------------------------------- materials

static func paint(id: String,make: Callable) -> Material:
	if not paints.has(id):
		paints[id] = make.call()
	return paints[id]

static func dye(list: Array,origin: int) -> Color:
	return Color(DYES[origin][list[DYE]])

# Hair lights up along its locks, see mane.gdshader. Under a hat or a helm
# only what lies below its edge is drawn.
static func locks(tint: Color,below:=9.) -> Material:
	return paint("mane%s%.2f"%[tint.to_html(),below],func():
		var m := ShaderMaterial.new()
		m.shader = load("res://mane.gdshader")
		m.set_shader_parameter("strands",load("res://champion.gd").texture("locks"))
		m.set_shader_parameter("dye",tint)
		m.set_shader_parameter("below",below)
		return m)

# The colour of the fur over the paleness of the skin in the pictures of the
# clothes: with it the body matches the head.
const PELT := Vector3(.50,.34,.21)
const PALE := 1.32

static func cast(list: Array,origin: int) -> Color:
	return FLESH[origin][list[SKIN]]

static func bareness(list: Array,origin: int) -> Color:
	var tint := cast(list,origin)
	if SCULPTED.has(origin):
		var own: Vector3 = SCULPTED[origin]*1.02
		return Color(own.x*tint.r,own.y*tint.g,own.z*tint.b)
	var mean: Vector3 = PELT/PALE
	return Color(minf(1.,mean.x*tint.r),minf(1.,mean.y*tint.g),minf(1.,mean.z*tint.b))

static func skin(list: Array,origin: int) -> Material:
	if SCULPTED.has(origin):
		return hide(list,origin)
	return paint("skin%d%d%d"%[origin,list[SEX],list[SKIN]],func():
		var tint: Color = FLESH[origin][list[SKIN]]
		var m := StandardMaterial3D.new()
		m.albedo_texture = load("res://champion.gd").texture("face_%d%d_color"%[FACE[origin][list[SKIN]],list[SEX]])
		m.albedo_color = tint
		m.vertex_color_use_as_albedo = true
		m.normal_enabled = true
		m.normal_texture = load("res://champion.gd").texture("face_%d%d_normal"%[FACE[origin][list[SKIN]],list[SEX]])
		m.normal_scale = .5
		m.roughness = .58
		m.metallic_specular = .42
		# Light goes a little way into the ears and the nose.
		m.backlight_enabled = true
		m.backlight = Color(.10,.035,.02) if origin in [HUMAN,DWARF,HILL,HALFELF,HALFORC] else Color(.03,.035,.05)
		m.rim_enabled = true
		m.rim = .22
		m.rim_tint = .6
		# The same faint light of its own as the rest of the figure.
		m.emission_enabled = true
		m.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
		m.emission_texture = m.albedo_texture
		m.emission = Color(.2*minf(1.,tint.r),.21*minf(1.,tint.g),.25*minf(1.,tint.b))
		return m)

# The skin of a sculpted head: how rough it is stands beside the colour, light
# goes round the edge of a shadow and reddens it. See visage.gdshader.
static func hide(list: Array,origin: int) -> Material:
	return paint("hide%d%d%d"%[origin,list[SEX],list[SKIN]],func():
		var m := ShaderMaterial.new()
		m.shader = load("res://visage.gdshader")
		var Look = load("res://champion.gd")
		m.set_shader_parameter("colour",Look.texture("face_%d%d_color"%[origin,list[SEX]]))
		m.set_shader_parameter("relief",Look.texture("face_%d%d_normal"%[origin,list[SEX]]))
		var tint := cast(list,origin)
		m.set_shader_parameter("tint",Vector3(tint.r,tint.g,tint.b))
		return m)

# Eyes of a sculpted head: the white, the iris with its own light, the shade
# the lids throw on the ball, all worked out in eyeball.gdshader.
static func gaze(list: Array,origin: int,living: bool) -> Material:
	var hue := Color(IRISES[origin][list[IRIS]])
	return paint("gaze%s%s"%[living,hue.to_html()],func():
		var m := ShaderMaterial.new()
		m.shader = load("res://eyeball.gdshader")
		m.set_shader_parameter("iris",Vector3(hue.r,hue.g,hue.b))
		m.set_shader_parameter("glow",0. if living else .75)
		return m)
