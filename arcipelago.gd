extends "res://aperto.gd"

# Le Affiorate, the islands north of the lake: the black boat goes there. No
# story of its own, see arcipelago_vita.gd for who lives there.
const Texts = preload("res://arcipelago_testi.gd")
const Land = preload("res://arcipelago_terra.gd")
const Stand = preload("res://arcipelago_scena.gd")
const LAND := Vector3(Land.PIER.x-1.,.32,Land.PIER.y-6300.)

func _init():
	T = Texts
	index = 4
	id = "arcipelago"
	zone = "arcipelago"
	first = 12200
	C = Ground.MIDDLES[4]
	landing = LAND
	inward = [Vector3(-184,0,113.2),Vector3(-194,0,114),Vector3(-204,0,119),Vector3(-212,0,129),Vector3(-217,0,141)]
	camps = T.CAMPS
	empty_lists()

func open(g) -> bool:
	return g.alba.open(g)

func make_scene():
	var s := Stand.new()
	s.T = T
	return s
