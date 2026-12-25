extends RefCounted

var residents := []
var approach := 0.
var combat_lift := 0.
# At sword distance the camera steps aside, low, so that both bodies and the
# steel between them are seen from the flank.
var beside := 0.
# Where the picture leans, eased so that turning to another foe never jolts.
var lean := Vector3.ZERO
var lamp: OmniLight3D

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

func advance(dt: float,g):
	approach = move_toward(approach,0.,dt*2.7)
	var target := 0.
	var flank := 0.
	if is_inf(g.look_pitch) and not g.descent.level and not g.foes.is_empty():
		# Measure the unadjusted boom so the correction never cancels itself.
		var length := maxf(g.zoom,g.combat_zoom)
		var pitch := tilt(length)
		var feet: Vector3 = g.hero.global_position
		var eye := feet+Vector3.UP*lerpf(1.67,1.,clampf((length-5.)/6.,0.,1.))
		eye += Vector3(0,sin(pitch),cos(pitch)).rotated(Vector3.UP,g.yaw)*length
		for foe in g.foes.values():
			var actor: Node3D = foe.actor
			if actor.is_visible_in_tree() and not actor.is_queued_for_deletion():
				target = maxf(target,obstruction(eye,feet,actor.global_position))
				flank = maxf(flank,1.-smoothstep(2.4,4.2,feet.distance_to(actor.global_position)))
	combat_lift = move_toward(combat_lift,target,dt*(4.5 if target>combat_lift else 2.4))
	if is_inf(g.look_pitch) and g.gore.close>0.:
		# Stay for the end of the blow, even when nobody is left standing.
		flank = 1.
	beside = move_toward(beside,flank,dt*(3.2 if flank>beside else .9))
	lean = lean.move_toward(g.facing.slide(Vector3.UP)*.9*beside,dt*3.)
	light(g)

# A cold glow follows the fight, so that dark cloth and blood stand out from
# the dark ground. One lamp without shadows, and none on the weakest phones.
func light(g):
	if not lamp:
		lamp = OmniLight3D.new()
		lamp.light_color = Color("c9d4ee")
		lamp.omni_range = 6.5
		lamp.omni_attenuation = .8
		lamp.light_specular = .7
		lamp.shadow_enabled = false
		g.land.add_child(lamp)
	lamp.visible = beside>.02 and not g.spirit and g.quality.step<3
	if lamp.visible:
		lamp.light_energy = 1.5*beside
		lamp.position = g.hero.position+Vector3(2.2,2.7,.9).rotated(Vector3.UP,g.yaw)

# The horizon stays in the picture at travelling distance.
static func tilt(length: float) -> float:
	return .089+maxf(0.,minf(length,8.)-5.)*.045+maxf(0.,length-8.)*.114

func orbit(g,base: float,distance: float) -> Vector3:
	# Leave yaw and zoom untouched. Ease back after pickup or cancellation.
	if g.seeking and g.land.chests[g.seeking-1].visible:
		var delta: Vector3 = g.land.chests[g.seeking-1].position-g.hero.position
		approach = maxf(approach,1.-smoothstep(2.4,8.,delta.length()))
	var pitch := lerpf(base,maxf(base,.68),approach)
	if is_inf(g.look_pitch):
		pitch = lerpf(pitch,maxf(pitch,.38),smoothstep(0.,1.,beside))
		pitch = lerpf(pitch,maxf(pitch,.60),combat_lift)
	var shoulder := -.51*approach*(1.-smoothstep(6.,11.,distance))
	if is_inf(g.look_pitch):
		shoulder += .66*smoothstep(0.,1.,beside)*(1.-approach)
	return Vector3(0,sin(pitch),cos(pitch)).rotated(Vector3.UP,g.yaw+shoulder)*distance
