extends "res://contrada.gd"

# A living land beyond the roads (reame.gd, alba.gd): made of the same tables,
# but its ground is built only when somebody travels there. Until then it has
# its save, its hours and its stories, and nothing to see. Places are written
# from the middle of the land, like everything else out there.
const Middles = preload("res://reame_terra.gd").MIDDLES
var index := 0

func settle_down(i: int):
	index = i
	C = Vector2(Middles[i].x,Middles[i].z)

func realm(g):
	return g.land.realms[index]

func build(g):
	world = weakref(g)
	land = g.land
	tales.viva = weakref(self)

# The first step on its ground.
func arrive(g):
	scene = g.land.open.vite[id]
	folk.build(g,self)
	ready = true
	dress(g)

func within(p: Vector3) -> bool:
	return preload("res://reame_terra.gd").which(p)==index

# The sky out there belongs to its own story, see air() of reame.gd.
func daylight(_p: Vector3) -> float:
	return 0.

func calm(g) -> bool:
	return ready and not g.party and not g.spirit and within(g.hero.position) and not g.ride.passive() and not g.descent.level and not g.raid.on() and not g.duel.trial

# The camps of the valley are none of its business.
func clears(_g,_c: int) -> bool:
	return false

# Those of its own land whose place it takes.
func holds_camp(c: int) -> bool:
	return c in TAKEN or c in KIN and camp in [FREED,REBUILT]

func tick(g,dt: float):
	if not ready:
		if g.party or not within(g.hero.position) or not realm(g).built():
			return
		arrive(g)
	super.tick(g,dt)

# The last fight of the land wants no other guests.
func happen(g,dt: float):
	var r = realm(g)
	if r.step==r.DUEL and flat(g.hero.position).distance_to(quiet)<50.:
		return
	super.happen(g,dt)

# Where the last fight is.
var quiet := Vector2.INF
