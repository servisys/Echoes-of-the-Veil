extends RefCounted

var residents := []
var approach := 0.
var combat_lift := 0.
# At sword distance the camera steps aside, low, so that both bodies and the
# steel between them are seen from the flank.
var beside := 0.
# How much of the picture belongs to the ordered fight, 0 to 1: see world.gd.
var order := 0.
# Which shoulder the ordered picture looks over, and how much higher than usual
# it stands so that no slope comes between.
var hand := 1.
var raised := 0.
# Where the picture leans, eased so that turning to another foe never jolts.
var lean := Vector3.ZERO
# Radians the camera has moved round the hero to see past a resident, and the
# side it chose, kept so that walking straight at someone never makes it waver.
var aside := 0.
var side := 1.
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

# Only a body the lens is about to enter fades. Anyone else stays in the
# picture: people must never vanish from someone who comes to talk to them.
static func crowding(eye: Vector3,person: Vector3) -> float:
	var offset := eye-person
	var vertical := smoothstep(-.6,-.2,offset.y)*(1.-smoothstep(2.1,2.5,offset.y))
	return vertical*(1.-smoothstep(.55,1.05,Vector2(offset.x,offset.z).length()))

# How far to turn round the hero, so that a resident standing between the hero
# and the camera is seen beside the hero instead of in front.
func detour(g) -> float:
	if g.descent.level:
		return 0.
	var length := maxf(g.zoom,g.combat_zoom)
	var pitch: float = tilt(length) if is_inf(g.look_pitch) else g.look_pitch
	var feet: Vector3 = g.hero.global_position
	# Measure the unadjusted boom so the correction never cancels itself.
	var back := Vector3.BACK.rotated(Vector3.UP,g.yaw)
	var boom := cos(pitch)*length
	var eye := feet+Vector3.UP*(lerpf(1.67,1.,clampf((length-5.)/6.,0.,1.))+sin(pitch)*length)+back*boom
	var turn := 0.
	for entry in residents:
		var actor: Node3D = entry.actor
		if not actor.is_visible_in_tree():
			continue
		var offset := (actor.global_position-feet).slide(Vector3.UP)
		var gap := offset.length()
		if gap<.3 or gap>boom+2.:
			continue
		# Nothing to avoid below a steep view. Begin a little before the lens
		# reaches the body, so that it passes beside and not through.
		var between := feet+back*minf(gap,boom)
		between.y = actor.global_position.y
		var weight := obstruction(eye,feet,between)*(1.-smoothstep(boom+.5,boom+2.,gap))
		var bearing := angle_difference(g.yaw,atan2(offset.x,offset.z))
		var need := minf(asin(minf(1.,1.12/gap)),.95)
		if weight<=.001 or absf(bearing)>=need:
			continue
		if absf(bearing)>.12:
			side = -signf(bearing)
		var wanted := weight*(need+side*bearing)
		if wanted>absf(turn):
			turn = wanted*side
	return turn

func update(eye: Vector3,feet: Vector3):
	for entry in residents:
		var actor: Node3D = entry.actor
		var amount := crowding(eye,actor.global_position) if actor.visible else 0.
		# Here and not with the gestures, which rest while a page is open.
		if actor.has_meta("look"):
			actor.get_meta("look").visible = amount<.55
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
	order = move_toward(order,1. if g.duel.neat(g) and (g.duel.fighting or g.duel.bench) and not g.descent.level else 0.,dt*(1.2 if g.duel.neat(g) else 9.))
	var past := detour(g)
	aside = move_toward(aside,past,dt*minf(1.8,.4+3.*absf(past-aside)))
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

# Height of the ground, where there is a drawn one.
static func ground(g,p: Vector3) -> float:
	if g.land.Ridge.upon(p):
		return g.land.Ridge.elevation(p.x)
	# The same lands on which valley.gd keeps the eye over the ground.
	if g.land.abroad(p) or g.land.terra.within(p) or absf(p.x)>13. and (p.z<-41. and p.z>-160. or p.z>116. and p.z<198. and absf(p.x)>26.):
		return g.land.terra.at(p.x,p.z)
	return minf(g.hero.position.y,0.)

# From where the ordered fight is seen: [what is looked at, where the eye is].
# On a hillside the eye goes to the lower side, and climbs until the hero shows.
func perch(g,wide: float,dt: float) -> Array:
	var me: Vector3 = g.hero.position
	var right := Vector3(4.1,0,8.6).rotated(Vector3.UP,g.yaw)*wide
	var left := Vector3(-4.1,0,8.6).rotated(Vector3.UP,g.yaw)*wide
	var steep := ground(g,me+right)-ground(g,me+left)
	var to := hand
	if absf(steep)>1.6*wide:
		to = -signf(steep)
	elif order<.05:
		to = 1.
	hand = to if order<.05 else move_toward(hand,to,dt*1.6)
	var focus := me+Vector3(-.2*hand,1.1,-2.).rotated(Vector3.UP,g.yaw)*Vector3(wide,1.,wide)
	focus.y = maxf(focus.y,lerpf(me.y,ground(g,focus),.6)+.9)
	var eye := me+Vector3(3.9*hand,4.4*lerpf(1.,wide,.8),6.6).rotated(Vector3.UP,g.yaw)*Vector3(wide,1.,wide)
	var need := 0.
	var chest := me+Vector3.UP*1.2
	for i in range(2,11):
		var t := i/10.
		var p := chest.lerp(eye,t)
		need = maxf(need,(ground(g,p)+.7-p.y)/t)
	need = minf(need,9.*wide)
	raised = need if order<.05 else move_toward(raised,need,dt*(7. if need>raised else 2.5))
	return [focus,eye+Vector3.UP*raised]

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
		lamp.light_energy = 2.1*beside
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
	return Vector3(0,sin(pitch),cos(pitch)).rotated(Vector3.UP,g.yaw+shoulder+aside)*distance
