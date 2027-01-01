extends "res://classes/base.gd"

# What only one class can do in the tactical combat: its central mechanic. The
# page (PAGE) says what its eight keys are called, cost and do on their own, in
# the columns of war_kits.gd; the functions below are what no page can say.
# war.gd asks them at fixed moments, and the rules of craft.gd speak to a heart
# as they do to the class itself (base.gd): blows, wounds, falls, company, time.
#
# A heart is owned by the fight and must not hold it: "d" is a weak link.
# Every heart must work with no screen, alone, with companions and in a raid.
#
# PAGE: "heart" [name, one line on how it is played], "specs" {id: what that
# way of living changes in the mechanic}, "res", "J", "K", "arts", "faces".
const Tactics = preload("res://tactics.gd")
const Rules = preload("res://war_rules.gd")
const GOLD := "ffe39a"
var duel_: WeakRef
var d:
	get: return duel_.get_ref()
var g:
	get: return d.g_
var c:
	get: return d.g_.craft.c
var spec: String:
	get: return d.g_.path.spec if d.g_.path.level()>2 else ""

# ------------------------------------------------- what war.gd asks a heart

# The row of an ability as it is now: another body has other hands.
func guise(r: Array) -> Array: return r
# Price, rest, seconds of casting, shared pause and reach of an ability now.
func price(_id: String,n: float) -> float: return n
func rest(_id: String,n: float) -> float: return n
func cast_time(_id: String,n: float) -> float: return n
func pace(_id: String,n: float) -> float: return n
func span(_id: String,n: float) -> float: return n
func walks(_id: String) -> bool: return false
# Why it cannot be used now, empty when it can.
func block(_id: String) -> String: return ""
# The ability has left: "k" is whom it was for, 0 nobody.
func does(_id: String,_k: int): pass
# What was held for a while has come to its end.
func ended(_id: String): pass
# Pressed while something else is being cast. True when it changed that.
func bend(_id: String) -> bool: return false
# A wound the hero deals, before the shields of the enemy. "how" is auto or nothing.
func dealt(_f,n: int,_how: String) -> int: return n
# A wound that reaches the hero, before the shields. Nothing to stop it whole.
func hurt(_f,n: int) -> int: return n
# True when a blow meant for the hero has found something else.
func fooled(_f,_hurt: float) -> bool: return false
# How far off enemies at peace notice the hero.
func quiet() -> float: return 1.
# Whether the first two keys count as the blows the old class listens to.
func known_blows() -> bool: return true
# How much the weapon by itself is worth, whether it feeds the main resource,
# how much company and curses do, how high the resource goes and comes back.
func weapon() -> float: return 1.
func fed() -> bool: return true
func brim() -> float: return 100.
func breath_(n: float) -> float: return n
# The enemy is in the state this class works for: the bars show it.
func ripe(_f) -> bool: return false
# [ability, why, at once?]. With an empty ability the words are a reason to wait.
func think(_f) -> Array: return []
# Whether the arts of the class may be thought of before the heart.
func leans() -> bool: return true
# An art of the class that the advice leaves to who wants it.
func shy(_key: int) -> bool: return false
# Where to stand now, INF when anywhere is good. The bots walk there.
func stand(_f) -> Vector3: return Vector3.INF
# A few words when this ability is worth pressing, for the light on its key.
func moment(id: String,f) -> String:
	for r in d.kit(g).arts+[d.kit(g).J,d.kit(g).K]:
		if r[d.Kits.ID]==id:
			return r[d.Kits.WHY] if r[d.Kits.BEST] and r[d.Kits.BEST].all(func(t): return d.holds(g,f,t)) else ""
	return ""
# What the screen shows over the life of the hero, see war_hud.gd (soul).
func panel() -> Array: return []
# Under the life of the enemy: [part, colour, words], empty for nothing.
func brand(_f) -> Array: return []
# An art of the class in another form (arts.gd, spec), what it does, and when.
func own_art(_slot: int) -> Array: return []
func does_art() -> bool: return false
func art_moment() -> String: return ""
# A servant has taken a blow that was for him: [enemy, servant, how hard].
func struck_servant(_f,_m,_hurt: float): pass
# Out of the fights: what this class does to the world with its first key.
func roam(_g): pass

# --------------------------------------------------------------- shorthands

func can(id: String) -> bool:
	var key: int = d.art_key(id,g)
	return key!=0 and not d.folded(g,key) and d.check(g,key,true)==""

func knows(id: String) -> bool:
	var key: int = d.art_key(id,g)
	return d.known(g,key) and not d.folded(g,key)

func resting(id: String) -> float:
	return d.rests.get(id,0.)

func foe(k: int): return g.foes.get(k)

func boss(f) -> bool: return Rules.tier(g,f)==Rules.BOSS

func fighters(r:=16.) -> Array:
	return g.foes.values().filter(func(f): return g.battle_bar.valid(f) and d.engaged(g,f) and f.actor.position.distance_to(g.hero.position)<=r)

func gap(f) -> float: return f.actor.position.distance_to(g.hero.position)

func say(text: String,tint:=GOLD): d.hud.float_text(g.hero,text,Color(tint))
func pop(f,text: String,tint:=GOLD):
	if f: d.hud.float_text(f.actor,text,Color(tint))

# The enemy whose prepared blow falls on the hero within so many seconds.
func coming(within: float):
	var best = null
	for f in fighters(20.):
		if f.wind>0. and f.wind<=within and (f.weave and f.on==0 and f.plan_[Rules.HURT]>0. or not f.weave and Rules.quarry(g,f)==0):
			if not best or f.wind<best.wind:
				best = f
	return best

# A blow is on its way: seconds left, INF for none. Light ones count too.
func blow_in() -> float:
	var least := INF
	for f in fighters(20.):
		if Rules.quarry(g,f)!=0:
			continue
		if f.wind>0. and (not f.weave or f.on==0 and f.plan_[Rules.HURT]>0.):
			least = minf(least,f.wind)
		elif f.swing>f.LANDING:
			least = minf(least,f.swing-f.LANDING)
	return least

func grave(f) -> bool: return f.weave!="" and f.plan_[Rules.HURT]>=1.2

func hit(k: int,m: float,tag: String): return c.hit(k,m,tag)

func spot(at: Vector3) -> Vector3:
	var p: Vector3 = c.a.stride(g.hero.position,at-g.hero.position) if at.distance_to(g.hero.position)<.6 else at
	return Vector3(p.x,g.hero.position.y,p.z)

func flat(v: Vector3) -> Vector3: return Vector3(v.x,0,v.z)

func beside(f,metres: float,turn:=0.) -> Vector3:
	var way := flat(g.hero.position-f.actor.position).normalized()
	return f.actor.position+way.rotated(Vector3.UP,turn)*metres

func behind(f) -> bool:
	var to := flat(g.hero.position-f.actor.position).normalized()
	return (-f.actor.basis.z.normalized()).dot(to)<-.1 or f.root>0.

# A widget of the panel.
static func gauge(name_: String,part: float,tint: String,words:="",zones:=[]) -> Dictionary:
	return {"kind":"bar","name":name_,"part":part,"tint":tint,"words":words,"zones":zones}
static func dots(name_: String,n: float,top: int,tint: String) -> Dictionary:
	return {"kind":"dots","name":name_,"n":n,"top":top,"tint":tint}
# Each: [symbol, colour, short words, part still left, lit].
static func slots(name_: String,list: Array) -> Dictionary:
	return {"kind":"slots","name":name_,"list":list}
static func words(text: String,tint:=GOLD) -> Dictionary:
	return {"kind":"words","words":text,"tint":tint}
