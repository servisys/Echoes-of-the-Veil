extends RefCounted

const KEY := 90
const HEALTH := 280
const RADIUS := 9.0
const COS_HALF := .5
var axis := Vector2.UP
var reverse := false
var beat := 0
var angry := false
var lanterns := []

func dress(land,actor):
	actor.scale *= 1.48
	var chest = actor.get_node("Armour")
	# Crescent crown with a suspended amber eye.
	for side in [-1,1]:
		for i in 6:
			var a := i*.38
			var x: float = side*(.26+.37*sin(a))
			var y := 1.89+.44*(1.-cos(a))
			land.shape(chest,Vector3(x,y,.04),Vector3(.18-.018*i,.29,.16),"d49b50",.62).rotation.z = side*(a-1.6)
		land.shape(chest,Vector3(side*.27,1.71,-.21),Vector3(.18,.69,.19),"48214a",.2).rotation.z = side*.07
	land.shape(chest,Vector3(0,2.4,-.14),Vector3(.25,.39,.2),"ffcb78","stone")
	for i in 3:
		var lamp := Node3D.new()
		actor.add_child(lamp)
		lanterns.append(lamp)
		land.shape(lamp,Vector3.ZERO,Vector3(.27,.44,.27),"ffcb78",1)
		for s in [-1,1]:
			land.shape(lamp,Vector3(0,.27*s,0),Vector3(.41,.19,.41),"743444",.23).rotation.z = PI if s<0 else 0.
			land.shape(lamp,Vector3(.139*s,0,0),Vector3(.035,.48,.039),"532946")
		land.shape(lamp,Vector3(0,-.43,0),Vector3(.115,.24,.115),"79fff1","stone")

func pose(time: float,charge: float):
	for i in 3:
		var a := time*.84+TAU*i/3.
		lanterns[i].position = Vector3(sin(a)*(1.09+.39*charge),1.25+.29*sin(a*2.)+.62*charge,cos(a)*(1.09+.39*charge))
		lanterns[i].rotation.y = a

func prepare(foe,target: Vector3):
	var delta: Vector3 = target-foe.center
	axis = Vector2(delta.x,delta.z).normalized()
	if axis==Vector2.ZERO:
		axis = Vector2.UP
	reverse = beat%2==1
	beat += 1
	# On alternate beats the safe gap is to the player's side.
	if reverse:
		axis = axis.rotated(PI*.5 if beat%4==2 else -PI*.5)
	foe.radius = RADIUS
	foe.duration = (1.45 if reverse else 1.13) - (.23 if angry else 0.)
	foe.paint.set_shader_parameter("pattern",6 if reverse else 5)
	foe.paint.set_shader_parameter("axis",axis)
	foe.paint.set_shader_parameter("threshold",COS_HALF)

func hits(delta: Vector3) -> bool:
	var flat := Vector2(delta.x,delta.z)
	if flat.length()<.001:
		return true
	var front := axis.dot(flat.normalized())>=COS_HALF
	return not front if reverse else front

func cue():
	return "Cerca lo spicchio libero" if reverse else "Esci dal ventaglio"
