extends "res://tests/esordio.gd"

# The chapter of the Nani, from Fondocorvo to Mira: see esordio.gd.
func _initialize():
	label = "esordio_nano"
	people = "nano"
	deep()
	super()

# The city by itself: every room is reached, nobody ends up in the rock and
# the camera never leaves it.
func deep():
	var Deep = preload("res://fondocorvo.gd")
	for room in Deep.ROOMS:
		var c: Vector2 = room[0].get_center()
		var goal := Vector3(c.x+4.2*float(room[0].size.x>30.),0,c.y+Deep.MIDDLE)
		var at := Vector3(0,0,Deep.HOME.y+Deep.MIDDLE)
		for i in 900:
			if at.distance_to(goal)<.4:
				break
			at = Deep.hold(at,at+(Deep.way(at,goal)-at).limit_length(.25))
			assert(Deep.room(Deep.flat(at))>=0)
			var eye: Vector3 = Deep.frame(at+Vector3(9.*sin(i*.3),4.,9.*cos(i*.3)),at+Vector3.UP*1.6)
			assert(Deep.room(Deep.flat(eye),.65)>=0 and eye.y<12.)
		assert(at.distance_to(goal)<.4 or Deep.SOLID.any(func(s): return Vector2(s.x,s.y).distance_to(c)<4.),"%s %s"%[room,at])
