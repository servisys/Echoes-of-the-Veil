extends RefCounted

const TITLES = {-5:"Guardia dei pini",-16:"Tessitrice di rune",-30:"Campanaro del Velo"}
const TINT = {-5:"983533",-16:"6437aa",-30:"88224a"}
var actor: Node3D
var warning := MeshInstance3D.new()
var paint := ShaderMaterial.new()
var wait := 0.0
var root := 0.0
var wind := 0.0
var duration := 0.0
var radius := 0.0
var inner := 0.0
var center := Vector3.ZERO
var key: int
var ring_next := false

func _init(land,z):
	key = z
	actor = land.figure(Vector3(0,0,z),TINT[z],"ff554d")
	actor.rotation.y = PI
	if key==-30:
		actor.scale *= 1.65
		for i in 7:
			var a := i*TAU/7
			land.shape(actor,Vector3(.19*sin(a),2.04,.19*cos(a)),Vector3(.12,.38,.12),"bf863b",0)
	if key==-16:
		for i in 5:
			var a := i*TAU/5
			land.shape(actor,Vector3(.54*sin(a),1.96+.54*cos(a),.28),Vector3(.13,.21,.13),"79fff1","stone")
	paint.shader = preload("res://omen.gdshader")
	warning.mesh = PlaneMesh.new()
	warning.material_override = paint
	warning.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	actor.add_child(warning)
	warning.top_level = true
	warning.hide()

func contains(point: Vector3) -> bool:
	var d := point.distance_to(center)
	return d>=inner and d<=radius

func perfect_window(point: Vector3) -> bool:
	return root<=0 and wind>0 and wind<=.24 and contains(point)

func cue() -> String:
	if inner>0:
		return "Rintocco • Entra al centro"
	return "Runa • Spostati" if key==-16 else "Impatto • Schiva"

func prepare(target: Vector3):
	inner = 0
	center = actor.position
	duration = .78
	radius = 2*actor.scale.x
	if key==-16:
		center = target
		duration = 1.15
		radius = 2.25
	elif key==-30:
		if ring_next:
			duration = 1.35
			inner = 2.45
			radius = 6.5
		ring_next = not ring_next
	wind = duration
	warning.position = center+Vector3.UP*.075
	warning.scale = Vector3(radius,1,radius)
	paint.set_shader_parameter("hollow",inner/radius)
	paint.set_shader_parameter("progress",0.0)
	warning.show()

# A cast locks its footprint. The visible bounds are also the damage bounds.
func tick(game,dt: float) -> bool:
	wait -= dt
	root -= dt
	if root>0:
		return false
	if wind>0:
		wind = maxf(0,wind-dt)
		var progress := 1.0-wind/duration
		paint.set_shader_parameter("progress",progress)
		for side in [-1,1]:
			actor.get_node("Arm"+str(side)).rotation.x = 1.55*sin(progress*PI)
		if wind==0:
			warning.hide()
			wait = 1.45 if key==-16 else 1.05
			return contains(game.hero.position)
		return false
	var reach := 1.68*actor.scale.x
	if key==-16 or (key==-30 and ring_next and wait<=0):
		reach = 6.25
	if game.near(actor.position,reach):
		if wait<=0:
			prepare(game.hero.position)
	elif game.near(actor.position,10):
		actor.look_at(game.hero.position)
		actor.position = game.land.walkable(actor.position,actor.position.move_toward(game.hero.position,dt*2.35))
	return false
