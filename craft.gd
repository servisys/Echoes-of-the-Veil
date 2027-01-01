extends RefCounted

# The rules of a class while it fights: resource, arts, marks, wounds over
# time, company, zones. It never sees a screen, a model or a key. All it knows
# of the world comes from an arena: solo_arena.gd for the journey alone,
# party_arena.gd on the host of a group. So the same rules hold in both, and in
# a group only the host runs them.
const Vocations = preload("res://vocations.gd")
const Evolutions = preload("res://evolutions.gd")
const Disciplines = preload("res://disciplines.gd")
enum {FIRST,SECOND,PATH,RISE,NEW0,NEW1}
# Where a wound comes from, when it is not an art: a main blow of the class.
const OPEN := -2
const BURST := -3
# Ceilings that no mixture of class, path, evolution and discipline can pass.
const TOP := 2.2
const FLOOR := .35
const SHIELD := 60.
const COMPANY := 6
# Whoever has not taken an evolution knows their own trade better.
const PURE := .12
const HASTE := .6
# A supernatural condition is not a class: it bends whole schools of power.
const CONDITION := [{},{"sangue":1.25,"ombra":1.1,"luce":.7,"natura":.9},{"natura":1.25,"ferro":1.1,"arcano":.8,"luce":.9}]
# Seconds without a wound dealt or suffered before the fight is over.
const CALM := 5.
var a
var vocation := ""
var spec := ""
var evolution := ""
var lore := {}
var level := 1
var condition := 0
var rules := []
var trade
var rise
var facts := {}
var pool := 0.
var cap := 100.
var wait := [0.,0.,0.,0.,0.,0.]
var window := [0.,0.,0.,0.,0.,0.]
# Talents, privileges and learnt spells of the character (talents.gd), only in
# the journey alone, and the art at work, whose rank counts for all it leaves.
var book
var src := -1
var dotting := ""
var marks := {}
var numb := {}
var dots := []
var minions := []
var zones := []
var buffs := {}
var shield := 0.
var shield_left := 0.
var queue := []
var time := 0.
var calm := 99.
var still := 0.
var spot := Vector3.INF
var events := []
var serial := 0
var count := 0
var rng := RandomNumberGenerator.new()
# Wounds, care and use of each school: what a character has practised.
var deeds := {}
var depth := 0
var last_slot := -1
# Set while a companion or a zone deals the wound.
var by := ""
# And which one of the company, by its number.
var by_n := 0

func setup(arena,who: String,path_:="",level_:=1,evolution_:="",lore_:={},condition_:=0):
	a = arena
	level = level_
	condition = condition_
	if who==vocation and path_==spec and evolution_==evolution and lore_==lore:
		bind(book)
		return
	var fresh := who!=vocation
	vocation = who
	spec = path_ if Vocations.has_spec(who,path_) else ""
	evolution = evolution_ if Evolutions.known(evolution_) else ""
	lore = lore_.duplicate()
	trade = Vocations.make(vocation)
	rise = Evolutions.make(evolution) if evolution else null
	rules = [trade]
	if rise:
		rules.append(rise)
	for id in lore:
		var r = Disciplines.make(id,lore[id])
		if r:
			rules.append(r)
	bind(book)
	clear(fresh)

# The book of the character comes after the class: it answers to its moments.
func bind(with):
	if book:
		rules.erase(book)
	book = with
	if book:
		rules.append(book)
	cap = trade.data().pool.max*(1.25 if level>=6 and trade.data().pool.max>12 else 1.)+(book.total("pool") if book else 0.)

# Death, a door, another class: nothing of a fight goes along.
func clear(waits:=false):
	marks.clear()
	numb.clear()
	dots.clear()
	minions.clear()
	zones.clear()
	buffs.clear()
	queue.clear()
	facts.clear()
	shield = 0.
	calm = 99.
	spot = Vector3.INF
	window = [0.,0.,0.,0.,0.,0.]
	src = -1
	if waits:
		wait = [0.,0.,0.,0.,0.,0.]
	pool = trade.data().pool.get("start",0.)
	for r in rules:
		r.start(self)

# ------------------------------------------------------------------ arts

# Arts that take another form in some fights, by their place (hearts/).
var altered := {}
func plan(slot: int) -> Dictionary:
	if altered.has(slot): return altered[slot]
	match slot:
		FIRST,SECOND: return trade.data().arts[slot]
		PATH: return trade.data().specs[spec].art if spec else {}
		RISE: return rise.data().art if rise else {}
		NEW0,NEW1: return book.spell(slot-NEW0) if book else {}
	return {}

# Shorter rests from the talents of the character.
var ease := 1.
func full(slot: int) -> float:
	var usual: float = plan(slot).get("wait",10.)*(.85 if level>=7 else 1.)*(.75 if level>=9 and slot==PATH else 1.)*ease
	return maxf(usual*.4,usual-book.spared(book.SLOTS[slot])) if book else usual

# What an art asks of the resource of the class.
func bill(slot: int) -> float:
	var n: float = plan(slot).get("cost",0.)
	return maxf(minf(n,1.),n-book.cheaper(book.SLOTS[slot])) if book and n>0. else n

# How much greater all that comes from the art at work is, for its rank.
func grown() -> float:
	return book.grade(book.path,book.SLOTS[src]) if book and src>=0 else 1.

func ready(slot: int) -> bool:
	var p := plan(slot)
	return not p.is_empty() and (wait[slot]<=0. or window[slot]>0.) and pool>=bill(slot)

func use(slot: int) -> bool:
	var p := plan(slot)
	if p.is_empty() or (wait[slot]>0. and window[slot]<=0.):
		return false
	if pool<bill(slot):
		a.tell("Serve %d %s"%[bill(slot),trade.data().pool.name])
		return false
	var k := 0
	if p.get("reach",0.)>0.:
		k = a.target(p.reach)
		if not k:
			return false
	window[slot] = 0.
	var paid := bill(slot)
	pool -= paid
	src = slot
	var done: bool = (book if slot>=NEW0 else (rise if slot==RISE else trade)).act(self,slot,k)
	src = -1
	if not done:
		pool += paid
		return false
	rest(slot,k)
	return true

# An art has been used: also those that arts.gd plays for the first six classes.
func rest(slot: int,k:=0):
	calm = 0.
	if window[slot]<=0.:
		wait[slot] = full(slot)
	for r in rules:
		r.used(self,slot,k)
	if level>=12 and slot==PATH:
		for i in [FIRST,SECOND]:
			wait[i] *= .5
	last_slot = slot
	deed(plan(slot).get("tag","ferro"),1.,"uso")

# The same art may be pressed again within a few seconds.
func again(slot: int,seconds: float):
	window[slot] = seconds

func hasten(slot: int,seconds: float):
	wait[slot] = maxf(0.,wait[slot]-seconds)

# ---------------------------------------------------------------- wounds

func alive(k: int) -> bool:
	return k!=0 and a.foes().has(k)

func hit(k: int,m: float,tag: String,stun:=0.) -> bool:
	if not alive(k) or depth>3:
		return false
	depth += 1
	calm = 0.
	var where: Vector3 = a.at(k)
	var n: float = a.force()*temper(k,m,tag)
	var dead: bool = a.wound(k,n,tag)
	practise(tag,n)
	for r in rules:
		r.wounded(self,k,n,tag)
	if stun>0. and not dead:
		halt(k,stun)
	fx("spark",where,"",1.)
	depth -= 1
	return dead

# Everything that makes a wound greater or smaller, under one ceiling.
func temper(k: int,m: float,tag: String) -> float:
	var v := m
	for r in rules:
		v = r.tune(self,k,v,tag)
	v *= 1.+worth("might")
	v *= 1.+.01*marked(k,"esposto")
	return minf(v,m*TOP)*CONDITION[condition].get(tag,1.)

func near(at: Vector3,r: float) -> Array:
	var keys: Array = a.foes().filter(func(k): return flat(a.at(k)-at).length()<=r)
	keys.sort_custom(func(x,y): return a.at(x).distance_squared_to(at)<a.at(y).distance_squared_to(at))
	return keys

func blast(at: Vector3,r: float,m: float,tag: String,stun:=0.) -> Array:
	var keys := near(at,r)
	fx("ring",at,tag,r)
	for k in keys:
		hit(k,m,tag,stun)
	return keys

func cone(r: float,wide: float,m: float,tag: String,stun:=0.) -> Array:
	var keys := ahead(r,wide)
	fx("fan",a.me(),tag,r,a.me()+a.heading()*r)
	for k in keys:
		hit(k,m,tag,stun)
	return keys

func ahead(r: float,wide: float) -> Array:
	return near(a.me(),r).filter(func(k):
		var to := flat(a.at(k)-a.me())
		return to.length()<1. or a.heading().dot(to.normalized())>=wide)

func line(from: Vector3,to: Vector3,wide: float,m: float,tag: String,stun:=0.) -> Array:
	var keys: Array = a.foes().filter(func(k):
		var p := Geometry3D.get_closest_point_to_segment(a.at(k),from,to)
		return flat(a.at(k)-p).length()<=wide)
	fx("beam",from,tag,wide,to)
	for k in keys:
		hit(k,m,tag,stun)
	return keys

static func flat(v: Vector3) -> Vector3:
	return Vector3(v.x,0,v.z)

func dot(k: int,id: String,m: float,times: int,every: float,tag: String):
	for d in dots:
		if d.k==k and d.id==id:
			d.times = maxi(d.times,times)
			d.m = maxf(d.m,m)
			return
	dots.append({"src":src,"k":k,"id":id,"m":m,"times":times,"every":every,"wait":every,"tag":tag})

func festering(k: int,id:="") -> bool:
	return dots.any(func(d): return d.k==k and (id=="" or d.id==id))

# All that was still to come, at once. Returns its strength.
func ripen(k: int,id: String) -> float:
	var sum := 0.
	for i in range(dots.size()-1,-1,-1):
		if dots[i].k==k and dots[i].id==id:
			sum += dots[i].m*dots[i].times
			dots.remove_at(i)
	return sum

# ----------------------------------------------------------------- marks

func mark(k: int,id: String,n:=1.,top:=1.,seconds:=8.) -> float:
	if not alive(k):
		return 0.
	var m: Dictionary = marks.get_or_add(k,{})
	var v: Dictionary = m.get_or_add(id,{"n":0.,"left":0.})
	v.n = minf(top,v.n+n)
	v.left = seconds
	return v.n

func marked(k: int,id: String) -> float:
	return marks.get(k,{}).get(id,{}).get("n",0.)

func unmark(k: int,id: String) -> float:
	var n := marked(k,id)
	if marks.has(k):
		marks[k].erase(id)
	return n

func bearing(id: String) -> Array:
	return a.foes().filter(func(k): return marked(k,id)>0.)

# --------------------------------------------------------------- control

# Chiefs resist, and nobody can be held for ever: each new hold on the same
# enemy lasts half as long until it has been free for a while.
func halt(k: int,seconds: float) -> float:
	if not alive(k):
		return 0.
	var tired: Dictionary = numb.get_or_add(k,{"n":0,"left":0.})
	var s: float = seconds*(1.+book.share("hold") if book else 1.)*(.5 if a.boss(k) else 1.)*pow(.5,tired.n)
	tired.n = mini(4,tired.n+1)
	tired.left = 7.
	if s>=.15:
		a.halt(k,s)
	return s

func interrupt(k: int) -> bool:
	if alive(k) and a.casting(k):
		a.interrupt(k)
		return true
	return false

func pull(k: int,to: Vector3,metres: float) -> float:
	if not alive(k) or a.boss(k):
		return 0.
	var way := flat(to-a.at(k))
	return a.shove(k,way.limit_length(minf(metres,maxf(0.,way.length()-1.4))))

func push(k: int,from: Vector3,metres: float) -> float:
	if not alive(k) or a.boss(k):
		return 0.
	var way := flat(a.at(k)-from)
	return a.shove(k,(way.normalized() if way.length()>.1 else a.heading())*metres)

# ------------------------------------------------------------------ care

func heal(n: float,tag:="") -> float:
	return aid(a.self_id(),n,tag)

func aid(who: int,n: float,tag:="") -> float:
	var good: float = n*(CONDITION[condition].get(tag,1.) if tag else 1.)
	for r in rules:
		good = r.care(self,good,tag)
	if level>=10 and trade.data().duel.role=="Healer":
		good *= 1.2
	good *= grown()
	var over: float = a.mend(who,good)
	deed("cura",good-over)
	for r in rules:
		r.mended(self,good-over,over)
	return over

func friends(r: float) -> Array:
	return a.mates().filter(func(id): return flat(a.mate_at(id)-a.me()).length()<=r)

# The friend who needs it most.
func weakest(r: float) -> int:
	var best: int = a.self_id()
	for id in friends(r):
		if a.mate_life(id)<a.mate_life(best):
			best = id
	return best

func aid_all(n: float,r: float,tag:=""):
	for id in friends(r):
		aid(id,n,tag)

func rally(id: String,seconds: float,value: float,r: float):
	for who in friends(r):
		a.bless(who,id,seconds,value)

func ward(n: float,seconds:=8.):
	shield = minf(SHIELD,shield+n*grown())
	shield_left = maxf(shield_left,seconds)
	fx("shield",a.me(),"",1.)

func ward_all(n: float,seconds: float,r: float):
	for who in friends(r):
		# The rank is counted once, when the shield closes on the hero.
		a.shelter(who,n if who==a.self_id() else n*grown(),seconds)

# Life given up. It never kills.
func pay(n: float) -> float:
	var given: float = minf(n,a.life()-1.)
	if given<=0.:
		return 0.
	a.bleed(given)
	deed("sacrificio",given)
	return given

# In the slow fight of duel.gd blows are few, and each one gathers more.
var slow := 1.
# What is left of the small cures that come by themselves, blow after blow.
var mercy := 1.
var rate := 1.
func gain(n: float):
	pool = clampf(pool+n*(rate*(1.2 if level>=11 else 1.)*(1.+book.share("gain") if book else 1.) if n>0. else 1.),0.,cap)

func spend(n: float) -> bool:
	if pool<n:
		return false
	pool -= n
	return true

func drain() -> float:
	var n := pool
	pool = 0.
	return n

# might, guard, haste, swift and regen mean something to everybody.
func buff(id: String,seconds: float,value:=1.):
	if src>=0 and id.get_slice(".",0) in ["might","guard","haste","regen"]:
		value = value*(1.+.6*(grown()-1.)) if not id.begins_with("guard") else minf(.8,value*(1.+.6*(grown()-1.)))
	var b: Dictionary = buffs.get_or_add(id,{"left":0.,"value":value})
	b.left = maxf(b.left,seconds)
	b.value = maxf(b.value,value)

func has(id: String) -> bool:
	return buffs.has(id)

func worth(id: String) -> float:
	var n: float = buffs[id].value if buffs.has(id) else 0.
	for key in buffs:
		if key.begins_with(id+"."):
			n += buffs[key].value
	return n

func drop(id: String):
	buffs.erase(id)

func speed() -> float:
	return clampf(1.+worth("swift"),.6,1.5)

# The wound that reaches the hero, after all that may soften it.
func suffer(k: int,n: float) -> float:
	calm = 0.
	var v := n
	for r in rules:
		v = r.suffer(self,k,v)
	v *= 1.-worth("guard")
	v *= 1.+worth("frail")
	v = maxf(v,n*FLOOR) if v>0. else v
	for m in minions.duplicate():
		if m.guard>0. and v>1. and flat(m.pos-a.me()).length()<6.:
			var part: float = v*m.guard
			v -= part
			hurt(m,part)
			break
	if shield>0. and v>0.:
		var held := minf(shield,v)
		shield -= held
		v -= held
		deed("riparo",held)
		if shield<=0.:
			fx("shatter",a.me(),"",1.4)
	deed("ferite",v)
	return v

func spare() -> bool:
	for r in rules:
		if r.spare(self):
			return true
	return false

# --------------------------------------------------------------- movement

func leap(k: int,gap:=1.6) -> bool:
	var way := flat(a.at(k)-a.me())
	return a.go(a.me()+way.normalized()*maxf(0.,way.length()-gap)) if way.length()>gap else true

func behind(k: int) -> bool:
	var way := flat(a.at(k)-a.me())
	return a.go(a.at(k)+way.normalized()*1.7) if way.length()>.3 else false

func blink(metres: float) -> bool:
	return a.go(a.me()+a.heading()*metres)

# --------------------------------------------------------------- company

func summon(id: String,plan_: Dictionary) -> Dictionary:
	while minions.size()>=COMPANY:
		part(minions[0])
	count += 1
	var m := {"n":count,"id":id,"look":"wolf","pos":a.me()+a.heading().rotated(Vector3.UP,1.2+count*1.3)*1.6,"face":a.heading(),"left":12.,"hp":40.,"max":0.,"power":.4,"every":1.1,"wait":.5,"reach":1.8,"speed":6.,
		"tag":"natura","tint":"9be8b0","size":1.,"guard":0.,"still":false,"act":0.,"prey":0}
	m.merge(plan_,true)
	m.src = src
	if book:
		m.hp *= (1.+book.share("company.hp"))*grown()
		m.left *= 1.+book.share("company.left")
	m.max = m.hp
	minions.append(m)
	fx("rise",m.pos,m.tag,m.size)
	deed("evocazioni",1.)
	return m

func company(id:="") -> Array:
	return minions.filter(func(m): return id=="" or m.id==id)

func hurt(m: Dictionary,n: float):
	m.hp -= n
	if m.hp<=0.:
		part(m)

func part(m: Dictionary):
	if not m in minions:
		return
	minions.erase(m)
	fx("burst",m.pos,m.tag,m.size)
	for r in rules:
		r.parted(self,m)

func escort(dt: float):
	for m in minions.duplicate():
		m.left -= dt
		m.wait -= dt
		m.act = maxf(0.,m.act-dt)
		if m.get("idle",false):
			# It has its own master, or none for now.
			continue
		if m.left<=0.:
			part(m)
			continue
		if flat(m.pos-a.me()).length()>30. and not m.has("post"):
			m.pos = a.me()+a.heading().rotated(Vector3.UP,PI*.7)*1.8
		var k: int = m.prey if alive(m.prey) else a.chosen()
		if not alive(k) or flat(a.at(k)-a.me()).length()>18.:
			k = 0
			var close := near(m.pos,12. if not m.still else m.reach)
			if close:
				k = close[0]
		var stop: float = m.reach if k else .4
		var goal: Vector3 = a.at(k) if k else a.me()-a.heading().rotated(Vector3.UP,.5+m.n*1.1)*2.4
		var way := flat(goal-m.pos)
		if m.still and way.length()>m.reach:
			var close := near(m.pos,m.reach)
			k = close[0] if close else 0
			way = flat(a.at(k)-m.pos) if k else Vector3.ZERO
		elif not m.still and not m.has("post") and way.length()>stop:
			m.pos += way.normalized()*minf(m.speed*dt,way.length()-stop*.9)
		if m.has("post") and not m.still:
			# Told where to stand: it goes there, and strikes who comes near.
			way = flat(m.post-m.pos)
			if way.length()>.15:
				m.pos += way.normalized()*minf(m.speed*dt,way.length())
			var close := near(m.pos,m.reach+.4)
			k = m.prey if alive(m.prey) and m.prey in close else (close[0] if close else 0)
			if k:
				way = flat(a.at(k)-m.pos)
				stop = m.reach+.4
		if way.length()>.1:
			m.face = way.normalized()
		m.pos.y = a.me().y
		if k and m.wait<=0. and way.length()<=stop+.3:
			m.wait = m.every
			m.act = .4
			if m.reach>3.5:
				fx("bolt",m.pos+Vector3.UP,m.tag,.5,a.at(k))
			by = m.id
			by_n = m.n
			src = m.src
			hit(k,m.power*(1.+book.share("company.power") if book else 1.),m.tag)
			src = -1
			by = ""
			by_n = 0
			for r in rules:
				r.bite(self,m,k)

# ----------------------------------------------------------------- zones

func zone(id: String,at: Vector3,r: float,seconds: float,every: float,tag: String,more:={}) -> Dictionary:
	count += 1
	if book:
		seconds *= 1.+book.share("zone")
	var z := {"src":src,"n":count,"id":id,"pos":at,"r":r,"left":seconds,"every":every,"wait":.05,"tag":tag,"follow":false}
	z.merge(more,true)
	zones.append(z)
	if zones.size()>8:
		zones.pop_front()
	return z

func area(id: String) -> Array:
	return zones.filter(func(z): return z.id==id)

func within(id: String,at: Vector3) -> bool:
	return zones.any(func(z): return z.id==id and flat(z.pos-at).length()<=z.r)

# ------------------------------------------------------------------ time

func later(delay: float,what: Callable):
	queue.append({"left":delay,"what":what,"src":src})

func fx(kind: String,at: Vector3,tag:="",size:=1.,to:=Vector3.ZERO):
	serial += 1
	events.append([serial,kind,at,tag,size,to])
	if events.size()>24:
		events.pop_front()

func deed(id: String,n: float,kind:=""):
	var name := id+("."+kind if kind else "")
	deeds[name] = minf(99999.,deeds.get(name,0.)+n)

func practise(tag: String,n: float):
	deed(tag,n)

# Called by the arena, whoever or whatever killed.
func slew(k: int,at: Vector3):
	deed("vittorie",1.)
	for r in rules:
		r.slew(self,k,at)
	if level>=6 and trade.data().pool.max<=12.:
		for i in 3:
			hasten(i,4.)
	marks.erase(k)
	numb.erase(k)
	dots = dots.filter(func(d): return d.k!=k)

func struck(k: int,heavy: bool):
	calm = 0.
	practise(blow().tag,a.force())
	rate = slow
	src = OPEN
	for r in rules:
		r.strike(self,k,heavy)
	src = -1
	rate = 1.

func resound(k: int):
	calm = 0.
	src = BURST
	for r in rules:
		r.echo(self,k)
	src = -1

func dodged():
	for r in rules:
		r.dodge(self)

# Reach in metres, seconds between blows, strength and school of the main blow.
func blow() -> Dictionary:
	return trade.data().blow

func fighting() -> bool:
	return calm<CALM

func roll(n: int) -> int:
	return rng.randi_range(1,n)

func tick(dt: float):
	time += dt
	calm += dt
	var here: Vector3 = a.me()
	still = still+dt if spot!=Vector3.INF and flat(here-spot).length()<=dt*.8 else 0.
	spot = here
	var quick := 1.+minf(HASTE,worth("haste")+(0. if rise else PURE))
	for i in wait.size():
		wait[i] = maxf(0.,wait[i]-dt*quick)
		window[i] = maxf(0.,window[i]-dt)
	shield_left -= dt
	if shield_left<=0.:
		shield = 0.
	for id in buffs.keys():
		buffs[id].left -= dt
		if buffs[id].left<=0.:
			buffs.erase(id)
	if has("regen"):
		a.mend(a.self_id(),worth("regen")*dt)
	for k in marks.keys():
		if not alive(k):
			marks.erase(k)
			continue
		for id in marks[k].keys():
			marks[k][id].left -= dt
			if marks[k][id].left<=0.:
				marks[k].erase(id)
	for k in numb.keys():
		numb[k].left -= dt
		if numb[k].left<=0.:
			numb.erase(k)
	for q in queue.duplicate():
		q.left -= dt
		if q.left<=0.:
			queue.erase(q)
			src = q.src
			q.what.call()
			src = -1
	for d in dots.duplicate():
		d.wait -= dt
		if d.wait<=0.:
			d.wait = d.every
			d.times -= 1
			by = d.id
			dotting = d.id
			src = d.src
			hit(d.k,d.m,d.tag)
			src = -1
			dotting = ""
			by = ""
			if d.times<=0:
				dots.erase(d)
	for z in zones.duplicate():
		z.left -= dt
		z.wait -= dt
		if z.follow:
			z.pos = here
		if z.wait<=0.:
			z.wait = z.every
			by = z.id
			src = z.src
			for r in rules:
				r.pulse(self,z,near(z.pos,z.r))
			src = -1
			by = ""
		if z.left<=0.:
			zones.erase(z)
	escort(dt)
	for r in rules:
		r.tick(self,dt)

func status() -> String:
	return trade.status(self)

# The art worth pressing now, -1 when a blow is better.
func advise() -> int:
	if rise and ready(RISE) and fighting():
		var n: int = rise.advise(self)
		if n>=0:
			return n
	return trade.advise(self)

# What the clients of a group need to draw. Plain values only.
func picture() -> Dictionary:
	return {"who":vocation,"spec":spec,"rise":evolution,"pool":pool,"cap":cap,"wait":wait.duplicate(),"window":window.duplicate(),"shield":shield,"buffs":buffs.keys(),"say":status(),
		"minions":minions.map(func(m): return [m.n,m.look,m.pos,m.face,m.tint,m.size,m.act]),
		"zones":zones.map(func(z): return [z.n,z.id,z.pos,z.r,z.tag,z.left]),"events":events.slice(-10)}
