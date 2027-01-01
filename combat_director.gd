extends RefCounted

# Who may press the hero now, and when. War.gd asks here before any blow of an
# enemy, light or prepared, in the fights of the pilot classes (strict). It
# gives turns, it never makes anybody invulnerable or still: who has no turn
# moves around, keeps its distance, mends and shields the others.
#
#   place     at most "pressing" enemies attack, at most "melee" of them from near
#   prepared  one at a time, then a silence to look at the field and think
#   light     one beat shared by all of them, silent near a dangerous blow
#
# Great enemies (Rules.BOSS) keep the pace written for them and only take a
# place away from their company. Every number can be changed here.
const Tactics = preload("res://tactics.gd")
const Rules = preload("res://war_rules.gd")
const Husk = preload("res://husk.gd")
var plan := {
	"pressing":2,"melee":1,
	# Seconds a turn lasts when somebody else is waiting for it.
	"turn":9.,
	# Seconds between two light blows, whoever gives them, and how much it varies.
	"light":4.6,"light_more":.9,
	# Seconds without prepared blows after one has ended, from and to.
	"silence":[1.8,3.],
	# How much longer it is when there is one enemy only.
	"alone":2.4,
	# No light blow so soon after a prepared one, nor so close to a grave one.
	"recover":1.6,"before":1.3,
	# The first seconds of a fight are for looking.
	"first_light":1.5,"first_prepared":2.6,
	# Where who waits its turn stays, and how fast it walks.
	"ring":5.6,"far":9.,"step":2.5,"drift":1.3}
# What a blow is worth on the hero by class, in points of a life of 100: a
# light one, and a prepared one for each point of its strength (Rules.HURT).
const PAIN := {"guerriero":[2.,16.],"mago":[2.1,11.],"negromante":[3.5,14.]}
# How much of its usual strength each class has here: one fight against three
# lasts 35 to 55 seconds in a calm hand.
const POWER := {"guerriero":1.05,"mago":.85,"negromante":1.7}
# Who has just begun has fewer abilities: the same at level 1, gone by level 7.
const EARLY := {"negromante":1.5}
# Against the great ones only who lives of servants needs more: three to five
# minutes, as for the others.
const GREAT := {"negromante":2.3}
static func power(g) -> float:
	var id: String = g.path.vocation
	return POWER[id]*lerpf(1.,EARLY.get(id,1.),clampf((7.-g.path.level())/6.,0.,1.))
# The same on a servant, before what its armour takes away.
const SERVANT := [11.,18.5]
var clock := 0.
# Key of who has a turn: since when. Key of who has had one: when it ended.
var holders := {}
var ended := {}
# Who asks to prepare something, and when each did it the last time.
var asked := {}
var spoke := {}
var silence := 0.
var hush := 0.
var was := false
var busy := false

func clear():
	holders.clear()
	ended.clear()
	asked.clear()
	spoke.clear()
	silence = 0.
	hush = 0.
	was = false
	busy = false

static func afar(f) -> bool:
	return f.duty in [Tactics.HEAL,Tactics.CAST,Tactics.CALLER] or f is Husk and f.kind==Husk.MOURNER and not f.get("folk")

static func able_(f) -> bool:
	return f.root<1. and f.apart<=0. and not ["trasformato","impaurito","accecato"].any(func(id): return Rules.held(f,id)>0.)

static func field(g) -> Array:
	return g.foes.values().filter(func(f): return g.remaining.get(f.key,0)>0 and g.duel.engaged(g,f) and f.get("calling")!=true)

func has(f) -> bool: return holders.has(f.key)

func tick(g,dt: float):
	clock += dt
	if not g.duel.fighting:
		if was: clear()
		return
	if not was:
		was = true
		silence = plan.first_prepared
		hush = plan.first_light
	silence = maxf(0.,silence-dt)
	hush = maxf(0.,hush-dt)
	var all := field(g)
	var now := false
	for f in all:
		if f.wind<=0.: continue
		now = true
		spoke[f.key] = clock
		if f.wind<plan.before and (not f.weave or f.plan_[Rules.HURT]>0.): hush = maxf(hush,.05)
	if busy and not now:
		silence = randf_range(plan.silence[0],plan.silence[1])*(plan.alone if all.size()<2 else 1.)
		hush = maxf(hush,plan.recover)
	busy = now
	turns(g,all)

func turns(g,all: Array):
	var chosen = g.battle_bar.current()
	var great := all.filter(func(f): return Rules.tier(g,f)==Rules.BOSS).size()
	var able := all.filter(func(f): return Rules.tier(g,f)<Rules.BOSS and able_(f))
	for key in holders.keys():
		if not able.any(func(f): return f.key==key): give_up(key)
	for side in [false,true]:
		var mine := able.filter(func(f): return afar(f)==side)
		var held := mine.filter(has)
		var seats: int = (plan.melee if not side else plan.pressing-holders.size()+held.size())
		seats = mini(seats,plan.pressing-great-(holders.size()-held.size()))
		# Who has pressed long enough lets another one in.
		if held and mine.size()>held.size():
			for f in held:
				if clock-holders[f.key]>plan.turn*(1.6 if f==chosen and not side else 1.) and f.wind<=0. and f.swing<=0.:
					give_up(f.key)
		held = mine.filter(has)
		while held.size()<seats and held.size()<mine.size():
			var best = null
			var most := -INF
			for f in mine:
				if has(f): continue
				var worth_: float = minf(60.,clock-ended.get(f.key,clock-30.))-f.actor.position.distance_to(g.hero.position)*.4
				# The one the hero has chosen answers first.
				if f==chosen and not ended.has(f.key): worth_ += 40.
				if worth_>most:
					most = worth_
					best = f
			holders[best.key] = clock
			held.append(best)
		while held.size()>maxi(0,seats):
			give_up(held.pop_back().key)

func give_up(key: int):
	holders.erase(key)
	ended[key] = clock

# May it prepare something now? One at a time, and who has waited most first.
func may_prepare(g,f) -> bool:
	if Rules.tier(g,f)==Rules.BOSS: return true
	if silence>0. or busy or field(g).any(func(o): return o!=f and o.wind>0.): return false
	if not has(f) and (g.duel.old_way(g,f) or not Rules.next_spell(g,f)): return false
	asked[f.key] = clock
	for key in asked:
		if key!=f.key and clock-asked[key]<.12 and spoke.get(key,-1.)<spoke.get(f.key,-1.) and g.foes.has(key): return false
	return true

# May it give a light blow now? The beat belongs to all of them together.
func may_strike(g,f) -> bool:
	if Rules.tier(g,f)==Rules.BOSS: return true
	if hush>0. or not has(f): return false
	hush = (plan.light+randf_range(-1.,1.)*plan.light_more)*(1.25 if field(g).size()<2 else 1.)
	return true

# Where it walks when it is not attacking: [place, speed], empty for the usual.
func post(g,f,aim: Vector3,span: float,arm: float) -> Array:
	if Rules.tier(g,f)==Rules.BOSS: return []
	var at: Vector3 = f.actor.position
	var side := 1. if (f.key+int((clock+f.key*3.)/7.))%2 else -1.
	if afar(f):
		if span>arm: return []
		# Near or far it stays on its feet and casts: nobody has to chase it.
		if span<5.: return [at,0.]
		return [around(aim,at,lerpf(span,plan.far,.3),side*.3),plan.drift]
	if has(f) or span>plan.ring+2.5: return []
	# The hero has come to it: it stands its ground.
	if at.distance_to(g.hero.position)<3.: return [at,0.]
	return [around(aim,at,plan.ring+.9*sin(clock*.9+f.key),side*.45),plan.step]

static func around(aim: Vector3,at: Vector3,far_: float,turn: float) -> Vector3:
	var way := (at-aim).slide(Vector3.UP)
	if way.length()<.1: way = Vector3.BACK
	var to := aim+way.normalized().rotated(Vector3.UP,turn)*far_
	return Vector3(to.x,at.y,to.z)

# ---------------------------------------------------------- what a blow costs

static func heavy(f) -> float: return f.strain if f.strain>0. else f.force_()

# On the hero, before defences. "damage" is what armour has left of it.
func pain(g,f,damage: float) -> float:
	var table: Array = PAIN[g.path.vocation]
	var base: float = maxf(damage,Rules.harm(f)*.67)/13.
	return base*(table[0]*Rules.force(g,f) if f.light else table[1]*heavy(f))

static func pain_servant(g,f,hurt: float) -> float:
	return Rules.harm(f)/13.*(SERVANT[0] if f.light else SERVANT[1]*hurt)*Rules.force(g,f)*(.85 if field(g).size()<2 else 1.)
