extends RefCounted

var residents := []
var approach := 0.

func register(actor: Node3D):
	var mesh: MeshInstance3D = actor.get_node("Resident")
	var solid: StandardMaterial3D = mesh.material_override
	var faded: StandardMaterial3D = solid.duplicate()
	faded.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	faded.cull_mode = BaseMaterial3D.CULL_BACK
	residents.append({"actor":actor,"mesh":mesh,"solid":solid,"faded":faded})

# Project each resident onto the ground segment between camera and player.
# The hero occupies a taller band near the player than at the camera.
static func obstruction(eye: Vector3,feet: Vector3,person: Vector3) -> float:
	var line := Vector2(feet.x-eye.x,feet.z-eye.z)
	if line.length_squared()<.001:
		return 0.
	var offset := Vector2(person.x-eye.x,person.z-eye.z)
	var along := offset.dot(line.normalized())
	var remaining := line.length()-along
	if along<-.55 or remaining<0.:
		return 0.
	var t := clampf(along/line.length(),0.,1.)
	var lateral := absf(offset.cross(line.normalized()))
	var low := lerpf(eye.y,feet.y+.24,t)-person.y
	var high := lerpf(eye.y,feet.y+2.1,t)-person.y
	var across := 1.-smoothstep(.48+.19*t,.86+.22*t,lateral)
	var vertical := (1.-smoothstep(2.07,2.52,low))*smoothstep(-.25,.12,high)
	return across*vertical*smoothstep(-.55,0.,along)*smoothstep(0.,.32,remaining)

func update(eye: Vector3,feet: Vector3):
	for entry in residents:
		var actor: Node3D = entry.actor
		var amount := obstruction(eye,feet,actor.global_position) if actor.visible else 0.
		var mesh: MeshInstance3D = entry.mesh
		if amount<=.001:
			if mesh.material_override!=entry.solid:
				mesh.material_override = entry.solid
				mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			continue
		var faded: StandardMaterial3D = entry.faded
		faded.albedo_color = Color(1.,1.,1.,1.-.94*amount)
		if mesh.material_override!=faded:
			mesh.material_override = faded
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func advance(dt: float):
	approach = move_toward(approach,0.,dt*2.7)

func orbit(g,base: float,distance: float) -> Vector3:
	# Leave yaw and zoom untouched. Ease back after pickup or cancellation.
	if g.seeking and g.land.chests[g.seeking-1].visible:
		var delta: Vector3 = g.land.chests[g.seeking-1].position-g.hero.position
		approach = maxf(approach,1.-smoothstep(2.4,8.,delta.length()))
	var pitch := lerpf(base,maxf(base,.68),approach)
	var shoulder := -.51*approach*(1.-smoothstep(6.,11.,distance))
	return Vector3(0,sin(pitch),cos(pitch)).rotated(Vector3.UP,g.yaw+shoulder)*distance
