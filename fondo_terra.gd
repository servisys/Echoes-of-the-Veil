extends "res://approdo_terra.gd"

# The rooms of Fondocorvo that open later: Bassavolta, the dig, the garden of
# the mushrooms, the vein. Rectangles like those of fondocorvo.gd, which holds
# everybody inside; here are only the things one walks round.
const Deep = preload("res://fondocorvo.gd")

func _init():
	super(Vector3(0,0,Deep.MIDDLE-40.),[])
