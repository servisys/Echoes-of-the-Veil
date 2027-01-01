extends RefCounted

# What happened in a fight, counted while it goes on: the page at the end of
# the bench (war_bench.gd) and the bots (tests/anti_spam.gd) read the same
# numbers. Nothing here changes the fight.
#   hurt, healed   life lost and given back      cuts      spells interrupted
#   through        dangerous spells that ended   spilled   resource that came with no room
#   void           paid for nothing              invalid   presses the fight refused
#   broken         own casts lost                moved     seconds on the move
#   kept           seconds in the fight
const COUNTS := ["hurt","healed","cuts","through","spilled","void","invalid","broken","moved","kept","pressed"]
var n := {}
var last := -1
var why := {}
# Which blow of theirs cost how much life.
var by := {}

func _init(): clear()

func clear():
	for id in COUNTS:
		n[id] = 0.
	last = -1
	why = {}
	by = {}

func add(id: String,x:=1.): n[id] += x

func refuse(reason: String):
	n.invalid += 1.
	var short := reason.get_slice(" • ",0).get_slice(" fra ",0)
	why[short] = why.get(short,0)+1

func blow(name_: String,x: float): by[name_] = by.get(name_,0.)+x

func tick(g,dt: float):
	if last>=0:
		if g.health<last: n.hurt += last-g.health
		elif g.duel.fighting: n.healed += g.health-last
	last = g.health
	if g.duel.fighting:
		n.kept += dt
		if g.travel().length()>.05 or g.roll>0.: n.moved += dt

# The blow that ends it: the page opens before the next tick could see it.
func fall(g):
	if last>0: n.hurt += last-clampi(g.health,0,last)
	last = -1

func wasted() -> float: return n.spilled+n.void
