extends RefCounted

# A fight without a world, to try and to measure the rules of the classes.
# Three enemies that prepare a blow for a second and then hurt whoever is near.
class Foe:
	var pos := Vector3.ZERO
	var hp := 1.
	var full := 1.
	var boss := false
	var root := 0.
	var wind := 0.
	var wait := 1.
	# Whoever plays avoids most blows: this is what still gets through.
	var harm := 6.
var craft
var pack := {}
var pos := Vector3.ZERO
var face := Vector3.FORWARD
var life_ := 100.
var power := 20.
var goal := 0
var next := 0
var dt := .05
# What is measured.
var dealt := 0.
var trace := []
var cured := 0.
var hurt := 0.
var raw := 0.
var held := 0.
var moved := 0.
var paid := 0.
var wasted := 0
var words := []
# Everything seen in the fight that is not a number: zones, company, marks.
var seen := {}
var immortal := true
var override := 0.
var figure := ""

func add(at: Vector3,hp:=1.,boss:=false) -> int:
	next += 1
	var f := Foe.new()
	f.pos = at
	f.hp = hp
	f.full = hp
	f.boss = boss
	f.wait = .7+next*.4
	pack[next] = f
	return next

func foes() -> Array: return pack.keys()
func at(k: int) -> Vector3: return pack[k].pos if pack.has(k) else pos
func share(k: int) -> float: return pack[k].hp/pack[k].full if pack.has(k) else 0.
func boss(k: int) -> bool: return pack.has(k) and pack[k].boss
func casting(k: int) -> bool: return pack.has(k) and pack[k].wind>0.
func stuck(k: int) -> bool: return pack.has(k) and pack[k].root>0.
func back(k: int) -> bool: return pack.has(k) and pack[k].root>0.
func force() -> float: return power
func me() -> Vector3: return pos
func heading() -> Vector3: return face
func life() -> float: return life_
func self_id() -> int: return 0
func mates() -> Array: return [0]
func mate_at(_id) -> Vector3: return pos
func mate_life(_id) -> float: return life_
func chosen() -> int: return goal if pack.has(goal) else 0
func menaced() -> bool: return pack.values().any(func(f): return f.wind>0. and f.pos.distance_to(pos)<4.)
func tell(text: String): words.append(text)
func shape(name: String): figure = name
func reach(n: float): override = n
func refresh_dash(): pass
func lure(_at,_r,_s): pass

func target(r: float) -> int:
	if chosen() and at(goal).distance_to(pos)<=r:
		return goal
	var near: Array = craft.near(pos,r)
	return near[0] if near else 0

func wound(k: int,n: float,_tag: String) -> bool:
	if not pack.has(k):
		return false
	dealt += n
	trace.append([craft.time,n])
	pack[k].hp -= n
	if pack[k].hp<=0.:
		var where: Vector3 = pack[k].pos
		craft.slew(k,where)
		pack.erase(k)
		return true
	return false

func halt(k: int,s: float):
	held += maxf(0.,s-pack[k].root)
	pack[k].root = maxf(pack[k].root,s)
	pack[k].wind = 0.

func interrupt(k: int):
	pack[k].wind = 0.
	pack[k].wait = 1.6
	held += 1.

func shove(k: int,way: Vector3) -> float:
	pack[k].pos += way
	return way.length()

func go(p: Vector3) -> bool:
	moved += p.distance_to(pos)
	pos = Vector3(p.x,0,p.z)
	return true

func mend(_id: int,n: float) -> float:
	var good := minf(n,100.-life_)
	life_ += good
	cured += good
	return n-good

func bless(_id,id: String,seconds: float,value: float): craft.buff(id,seconds,value)
func shelter(_id,n: float,seconds: float): craft.ward(n,seconds)
func bleed(n: float):
	life_ -= n
	paid += n
func revive(n: float): life_ = n

# Whoever plays stays at the distance their class likes, follows the advice and
# strikes in between.
func play(seconds: float,random:=false):
	var strike := 0.
	var chain := 0
	for i in int(seconds/dt):
		var b: Dictionary = craft.blow()
		var r: float = override if override else b.reach
		if not chosen() and pack:
			goal = craft.near(pos,99.)[0]
		if chosen():
			var way: Vector3 = at(goal)-pos
			face = way.normalized() if way.length()>.1 else face
			var want: float = r*.8
			if way.length()>want:
				pos += face*minf(way.length()-want,5.4*dt)
			var press: int = craft.advise() if not random else craft.roll(4)-1
			if press>=0 and i%5==0:
				if not craft.use(press):
					wasted += 1
			strike -= dt
			if strike<=0. and chosen() and at(goal).distance_to(pos)<=r+.2:
				strike = b.tempo
				chain = chain%3+1
				var k := goal
				wound(k,power*craft.temper(k,b.power,b.tag),b.tag)
				if pack.has(k):
					craft.struck(k,chain==3)
		for k in pack.keys():
			var f: Foe = pack[k]
			if f.root>0.:
				f.root -= dt
				continue
			if f.wind>0.:
				f.wind -= dt
				if f.wind<=0. and f.pos.distance_to(pos)<3.2:
					raw += f.harm
					var n: float = craft.suffer(k,f.harm)
					life_ -= n
					hurt += n
					if life_<=0.:
						if immortal and not craft.spare():
							life_ = 100.
							craft.clear()
				continue
			f.wait -= dt
			if f.pos.distance_to(pos)>2.6:
				f.pos += (pos-f.pos).normalized()*2.9*dt
			elif f.wait<=0.:
				f.wind = .9
				f.wait = 1.3
		craft.tick(dt)
		if true:
			for z in craft.zones: seen["zona "+z.id] = true
			for m in craft.minions: seen["alleato "+m.id] = true
			for id in craft.buffs: seen["dono "+id] = true
			for m in craft.marks.values():
				for id in m: seen["segno "+id] = true
			for d in craft.dots: seen["ferita "+d.id] = true
			for e in craft.events.slice(-6): seen["effetto %s %s %d"%[e[1],e[3],roundi(e[4])]] = true
