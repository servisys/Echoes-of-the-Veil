extends "res://contrada.gd"

# A living land that begins when the story of an older place is over: the
# island of the Six, the sea without water. New ground comes up around the old
# one (approdo_terra.gd) and somebody comes to live there. Until then nothing
# of it is seen, and nothing is built before somebody is there to see it.
# Whoever extends this says which place it is (place, grown, make_ground,
# make_scene).
var ground
var tools
# By day: the light all round, the air far away, how thick it is.
var bright := [Color("c4d2dc"),Color("66788a"),.013]

func settle_at(middle: Vector3):
	C = Vector2(middle.x,middle.z)

# The older place: isola.gd or mare.gd.
func place(_g):
	return null

# Its story is over.
func grown(_g) -> bool:
	return false

func make_ground():
	return null

func make_scene():
	return null

# Seen in this moment.
func near_(g) -> bool:
	return place(g).inside

# --------------------------------------------------------------------------

func build(g):
	world = weakref(g)
	land = g.land
	tales.viva = weakref(self)

func open(g) -> bool:
	return not g.party and grown(g)

func prepare(g):
	if ready:
		return
	ground = make_ground()
	tools = preload("res://approdo_scena.gd").new()
	tools.start(g.land,ground)
	scene = make_scene()
	scene.build(tools,self)
	g.land.open.vite[id] = scene
	place(g).wider = ground
	folk.build(g,self)
	ready = true
	change_place(g)
	dress(g)

# What the older place looks like from now on.
func change_place(_g):
	pass

func arrive(g):
	prepare(g)

func at(p: Vector2) -> Vector3:
	return Vector3(C.x+p.x,0,C.y+p.y)

func daylight(_p: Vector3) -> float:
	return 0.

func calm(g) -> bool:
	return ready and open(g) and not g.spirit and within(g.hero.position) and not g.ride.passive() and not g.descent.level and not g.raid.on() and not g.duel.trial

func clears(_g,_c: int) -> bool:
	return false

func tick(g,dt: float):
	if not ready:
		if not open(g) or not near_(g):
			return
		prepare(g)
	# Another traveller may come here whose story is not over yet.
	var mine_: bool = open(g)
	place(g).wider = ground if mine_ else null
	tools.stage.visible = near_(g) and mine_
	super.tick(g,dt)

# The light of the place, darker at night: called by its air().
func shade(a: Environment):
	if ready and inside:
		var dark := clock.night()
		# The story is over: by day the sky opens a little.
		a.ambient_light_color = a.ambient_light_color.lerp(bright[0],1.-dark)
		a.fog_light_color = a.fog_light_color.lerp(bright[1],1.-dark)
		a.fog_density = lerpf(a.fog_density,bright[2],1.-dark)
		a.ambient_light_color = a.ambient_light_color.lerp(Color("4a5a80"),.62*dark)
		a.fog_light_color = a.fog_light_color.lerp(Color("141b2a"),.7*dark)
		a.fog_density += .02*mist()
