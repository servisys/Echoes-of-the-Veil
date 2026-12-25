extends Node3D

# The great wolf: the hero's beast form and the old wolf of the hunt.
const Beasts = preload("res://beasts.gd")
var body: Node3D
var tail: Node3D
var legs := []

func build(gaze:=Color("ffb845")):
	body = Node3D.new()
	add_child(body)
	Beasts.part(body,"WolfBody")
	tail = Node3D.new()
	body.add_child(tail)
	tail.position = Vector3(0,.98,.62)
	Beasts.part(tail,"WolfTail")
	for side in [-1,1]:
		Beasts.eye(body,Vector3(side*.088,1.345,-1.125),.023,gaze)
		for end in [-1,1]:
			var joint := Node3D.new()
			add_child(joint)
			joint.position = Vector3(side*.2,.85,end*.47)
			legs.append(joint)
			Beasts.part(joint,"WolfHind" if end==1 else "WolfFore")

func run(phase: float,stride: float):
	body.position.y = absf(sin(phase*14))*0.09*stride
	tail.rotation.y = 0.26*sin(phase*6)
	for i in 4:
		legs[i].rotation.x = (1 if i in [0,3] else -1)*sin(phase*14)*0.63*stride
