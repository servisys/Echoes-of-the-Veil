extends "res://lande_scena.gd"

# The tools of lande_scena.gd for ground that comes up around an older place
# (approdo_terra.gd): points are given from the middle of that place, and all
# that is made hides with it.
func start(where,ground):
	land = where
	terra = ground
	rng.seed = 1231
	land.add_child(stage)
	stage.name = "Landing"
	stage.hide()

func spot(p: Vector2) -> Vector3:
	return terra.spot(p)

func wall(p: Vector2,radius: float):
	terra.block(terra.spot(p),radius)

func fence(node: Node3D,a: Vector3,b: Vector3,radius: float):
	var n := maxi(1,ceili(a.distance_to(b)/(radius*1.2)))
	for i in n+1:
		terra.block(node.transform*a.lerp(b,float(i)/n),radius)

# Shapes scattered on the ground, one draw for each kind.
func strew(mesh: Mesh,spots: Array,paint: Material,far:=0.,shadow:=false) -> MultiMeshInstance3D:
	var many := MultiMeshInstance3D.new()
	many.multimesh = MultiMesh.new()
	many.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	many.multimesh.mesh = mesh
	many.multimesh.instance_count = spots.size()
	for i in spots.size():
		many.multimesh.set_instance_transform(i,spots[i])
	if paint:
		many.material_override = paint
	many.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	many.visibility_range_end = far
	stage.add_child(many)
	many.position = terra.C
	return many
