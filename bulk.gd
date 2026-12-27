extends RefCounted

# Armour larger than life. The shoulder pieces, the elbows, the cuffs and the
# knees of the models are made to human measure; from the height of the camera
# a hero is read by the outline, so each is grown here around the joint that
# carries it. It happens once for each model, on the points themselves: no new
# models to download, no more triangles or draw calls, the same bones.
# How much a shoulder grows, across, up and in depth, and how far it is lifted.
const SHOULDERS := {
	"Shoulders":[Vector3(1.42,1.40,1.34),.022],
	"ShPlate":[Vector3(1.50,1.46,1.36),.026],
	"ShGreat":[Vector3(1.40,1.42,1.26),.030],
	"ShOne":[Vector3(1.52,1.52,1.40),.028],
	"ShLeather":[Vector3(1.36,1.32,1.26),.018],
	"ShBone":[Vector3(1.40,1.44,1.32),.022],
	"ShHorn":[Vector3(1.42,1.46,1.30),.020],
	"ShCrystal":[Vector3(1.42,1.52,1.34),.018],
	"ShFur":[Vector3(1.26,1.28,1.24),.016],
	"ShLeaf":[Vector3(1.26,1.26,1.22),.014],
	"ShTassel":[Vector3(1.20,1.20,1.16),.010]}
# Plates of the forearm, and greaves: how much they flare.
const ARMS := {"Arms":.20,"ArmPlate":.20}
const LEGS := {"Boots":.17,"BootPlate":.17}
# The joints, on the hero as he was modelled.
const SHOULDER := Vector3(.185,1.385,.012)
const ELBOW := .47
const CUFF := .69
const KNEE := .50
static var made := {}

static func grown(mesh: Mesh,id: String) -> Mesh:
	if not (SHOULDERS.has(id) or ARMS.has(id) or LEGS.has(id)):
		return mesh
	if not made.has(id):
		var new := ArrayMesh.new()
		for part in mesh.get_surface_count():
			var arrays := mesh.surface_get_arrays(part)
			var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
			for i in points.size():
				var at := points[i]
				points[i] = place(at,id)
				# The side of a stretched surface turns the other way.
				var size := stretch(at,id)
				normals[i] = (normals[i]/size).normalized()
			arrays[Mesh.ARRAY_VERTEX] = points
			arrays[Mesh.ARRAY_NORMAL] = normals
			new.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays,[],{},mesh.surface_get_format(part) & Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS)
			new.surface_set_material(part,mesh.surface_get_material(part))
		made[id] = new
	return made[id]

static func bump(x: float,middle: float,width: float) -> float:
	return exp(-pow((x-middle)/width,2.))

static func stretch(at: Vector3,id: String) -> Vector3:
	if SHOULDERS.has(id):
		var size: Vector3 = SHOULDERS[id][0]
		# Towards the neck it keeps its measure, or it would close on the face.
		return Vector3(size.x if absf(at.x)>SHOULDER.x else 1.,lerpf(1.,size.y,smoothstep(.09,.17,absf(at.x))),lerpf(1.,size.z,smoothstep(.09,.17,absf(at.x))))
	if ARMS.has(id):
		var wide: float = 1.+ARMS[id]*maxf(bump(absf(at.x),ELBOW,.05),1.25*bump(absf(at.x),CUFF,.045))
		return Vector3(1.,wide,wide)
	var wide: float = 1.+LEGS[id]*maxf(1.2*bump(at.y,KNEE,.07),.5*bump(at.y,.30,.12))
	return Vector3(wide,1.,wide)

static func place(at: Vector3,id: String) -> Vector3:
	var side := signf(at.x)
	var size := stretch(at,id)
	var joint := Vector3(SHOULDER.x*side,SHOULDER.y,SHOULDER.z)
	if LEGS.has(id):
		joint = Vector3(.10*side,at.y,.0)
	var to := joint+(at-joint)*size
	if SHOULDERS.has(id):
		to.y += SHOULDERS[id][1]*smoothstep(.09,.17,absf(at.x))
	return to
