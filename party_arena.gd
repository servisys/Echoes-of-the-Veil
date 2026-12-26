extends RefCounted

# The rules of a class for one member of a group. It exists only on the host:
# a client sends which key it pressed and receives pictures to draw, so
# wounds, cures, summons and leaps are decided in one place for everybody.
# In a group there is one enemy, the Sentinel, known here as number 1.
const Craft = preload("res://craft.gd")
const Vocations = preload("res://vocations.gd")
const Evolutions = preload("res://evolutions.gd")
const Path = preload("res://path.gd")
const FOE := 1
# Keys of the arts, in the order of the rules.
const KEYS := [KEY_5,KEY_6,KEY_8,KEY_9]
const TOP_LEVEL := 7
# The Sentinel cannot be silenced for ever: all the holds of the group share
# one patience, that comes back with time.
const PATIENCE := 1.6
var party
var seat := 0
var c := Craft.new()
var known := []
var figure := ""
var words := ""
var words_left := 0.
var reach_ := 0.

func _init(group,who: int):
	party = group
	seat = who
	# Blows are few in the slow fight, and each one gathers more.
	c.slow = 2.

func p() -> Dictionary:
	return party.players[seat]

# Victories make a hero of the group grow: the host counts them.
static func level(wins: int) -> int:
	return clampi(1+wins,1,TOP_LEVEL)

func sync():
	var me := p()
	var now := [me.vocation,me.spec,level(me.wins),me.rise]
	if now==known:
		return
	if known and known[0]!=now[0]:
		figure = ""
		reach_ = 0.
	known = now
	c.deeds = party.deeds[seat]
	c.setup(self,me.vocation,me.spec,level(me.wins),me.rise)

func release():
	c.queue.clear()
	c.rules.clear()
	c.trade = null
	c.rise = null
	c.a = null
	party = null

func tick(dt: float):
	sync()
	words_left = maxf(0.,words_left-dt)
	c.tick(dt)

# What everybody sees of this hero.
func picture() -> Dictionary:
	var all := c.picture()
	all.figure = figure
	all.words = words if words_left>0. else ""
	all.advice = c.advise() if c.fighting() else -1
	return all

func use(key: int) -> bool:
	return c.use(KEYS.find(key))

# --------------------------------------------------- what the rules ask for

func foe(): return party.fight.foe
func foes() -> Array: return [FOE] if party.boss>0 else []
func at(_k: int) -> Vector3: return foe().at
func share(_k: int) -> float: return float(party.boss)/party.fullness()
func boss(_k: int) -> bool: return true
func casting(_k: int) -> bool: return party.boss>0 and foe().wind>0.
func stuck(_k: int) -> bool: return foe().root>0.
func back(_k: int) -> bool: return stuck(FOE) or foe().face.dot((me()-foe().at).slide(Vector3.UP).normalized())<-.15
func force() -> float: return Path.base_damage(p().job,false,0)+(5 if p().relic else 0)
func me() -> Vector3: return p().pos
func heading() -> Vector3: return p().face
func life() -> float: return float(p().hp)
func self_id() -> int: return seat
func mates() -> Array: return party.players.keys()
func mate_at(id: int) -> Vector3: return party.players[id].pos
func mate_life(id: int) -> float: return float(party.players[id].hp)
func chosen() -> int: return FOE if party.boss>0 and me().distance_to(foe().at)<18. else 0
func menaced() -> bool: return casting(FOE) and foe().contains(me())
func refresh_dash(): p().dash = 0.
func reach(n: float): reach_ = n
func shape(id: String): figure = id
func lure(_where: Vector3,_reach: float,seconds: float): halt(FOE,seconds*.5)
func revive(n: float): p().hp = roundi(n)
func shove(_k: int,_way: Vector3) -> float: return 0.

func target(far: float) -> int:
	if party.boss>0 and me().distance_to(foe().at)<=far:
		party.fight.face(seat,p())
		return FOE
	tell("La Sentinella è troppo lontana" if party.boss>0 else "Nessun nemico")
	return 0

func tell(text: String):
	words = text
	words_left = 2.

func wound(_k: int,n: float,_tag: String) -> bool:
	# Whoever stands still suffers more, as from the two main blows.
	return party.fight.hit(seat,n*(party.fight.Duel.STILL if foe().root>.15 else 1.),"art")

func halt(_k: int,seconds: float):
	var s: float = minf(seconds,party.patience)
	party.patience -= s
	if s<.15:
		return
	if foe().singing():
		foe().stagger()
	foe().root = maxf(foe().root,s)

# A chant always breaks. A blow already falling costs the patience of all.
func interrupt(_k: int):
	if foe().singing():
		foe().open_up()
	elif party.patience>=.5:
		party.patience -= .5
		foe().stagger()

func go(point: Vector3) -> bool:
	var before := me()
	p().pos = party.world.land.walkable(before,Vector3(point.x,before.y,point.z))
	return p().pos.distance_to(before)>.3

func mend(id: int,n: float) -> float:
	var who: Dictionary = party.players[id]
	who.care = who.get("care",0.)+n
	var whole := floori(who.care)
	who.care -= whole
	var good := mini(whole,100-who.hp)
	who.hp += good
	party.fight.cared(seat,good)
	return float(whole-good)

func bless(id: int,what: String,seconds: float,value: float):
	if party.arenas.has(id):
		party.arenas[id].c.buff(what,seconds,value)

func shelter(id: int,n: float,seconds: float):
	if party.arenas.has(id):
		party.arenas[id].c.ward(n,seconds)

func bleed(n: float):
	p().hp = maxi(1,roundi(p().hp-n))
