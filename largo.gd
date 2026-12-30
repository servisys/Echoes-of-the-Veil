extends "res://aperto.gd"

# Il Largo, the open sea without its water, beyond Secca. One goes there on a
# sail with wheels, from the shore of the sea without water. It has no story of
# its own: see largo_vita.gd for the people who live inside the hulls.
const Texts = preload("res://largo_testi.gd")
const Land = preload("res://largo_terra.gd")
const Stand = preload("res://largo_scena.gd")
const Mare = preload("res://mare.gd")
# Beside the arch of salt, on the shore.
const GATE := Mare.C+Vector3(6.6,0,44.)
const BUOY := Vector3(Land.LANDING.x,0,Land.LANDING.y-5700.)
const REST := Vector3(2.6,0,-1.6)
var sail_: Node3D

func _init():
	T = Texts
	index = 3
	id = "largo"
	zone = "largo"
	first = 12000
	C = Ground.MIDDLES[3]
	landing = BUOY
	gate = GATE
	outward = [GATE,Mare.C+Vector3(8.6,0,38.),Mare.C+Vector3(5.5,0,28.),Mare.C+Vector3(1.,0,16.)]
	inward = [Vector3(-206,0,146),Vector3(-198,0,136),Vector3(-186,0,127),Vector3(Land.LANDING.x,0,Land.LANDING.y)]
	camps = T.CAMPS
	empty_lists()

func open(g) -> bool:
	return g.stage>=3 and not g.party and g.sea.open(g) and g.sea.step>g.sea.CALL

func make_scene():
	var s := Stand.new()
	s.T = T
	return s

func vessel(g) -> Node3D:
	if not sail_:
		sail_ = Stand.sailcart()
		g.land.add_child(sail_)
		moor(g)
	return sail_

func moor(g):
	var here: bool = within(g.hero.position) and g.ride.out
	var at: Vector3 = (landing if here else GATE)+REST
	sail_.position = Vector3(at.x,g.land.terra.at(at.x,at.z),at.z)
	sail_.rotation = Vector3(0,-PI*.5 if here else .3,0)

func tick(g,dt: float):
	if not sail_ and (g.sea.inside or inside) and open(g):
		vessel(g)
	super.tick(g,dt)

# From the valley the way is through the arch of salt.
func target(g) -> Vector3:
	var here: Vector3 = g.hero.position
	if not within(here) and not g.land.abroad(here) and not g.isle.within(here):
		if not g.sea.within(here):
			return g.sea.PASS
		if g.sea.place(here)!=g.sea.SHORE:
			return g.sea.landing(here)
	return super.target(g)

func weather(g,_dt: float):
	if scene and scene.dust:
		scene.dust.visible = inside
		scene.dust.emitting = inside
		scene.dust.position = g.hero.position+Vector3(0,1.4,0)
