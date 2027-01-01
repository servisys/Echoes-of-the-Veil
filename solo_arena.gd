extends RefCounted

# The journey alone, as the rules of a class see it (craft.gd). Wounds go
# through world.resolve_contact and steps through the walls of each place, so
# bosses, rites and rooms keep their own rules.
const Craft = preload("res://craft.gd")
const Vocations = preload("res://vocations.gd")
const Show = preload("res://craft_view.gd")
const Husk = preload("res://husk.gd")
const Guide = preload("res://combat_guide.gd")
# Bigger than this and nobody pushes them about.
const MIGHTY := 600
const Talents = preload("res://talents.gd")
const PLACE := {0:0,1:1,3:2,4:3,5:4,6:5}
var g
var c
var view
# Talents, privileges and learnt spells, see talents.gd.
var book
var active := false
var known := []
# Blows and falls of this step, told to the rules once the world is at rest.
var news := []
var locked := false
var pending := []
var drip := 0.
var leak := 0.
var length := 0.
var figure := ""
var bait := {}
var last := [0.,0.]
var warned := ""
var hush := 0.

func sync(game):
	g = game
	var p = g.path
	if p.vocation=="" or g.party:
		if active:
			stop()
		return
	var now := [p.vocation,p.spec,p.level(),p.rise,p.learnt(),p.curse,p.sheet(),g.duel.on]
	if active and now==known:
		return
	known = now
	if active and figure and c.vocation!=p.vocation:
		shape("")
	if not c:
		c = Craft.new()
		view = Show.new()
	active = true
	c.slow = 2. if g.duel.on and not g.duel.tactical else 1.
	c.mercy = .35 if g.duel.tactical and g.duel.strict(g) else 1.
	c.deeds = p.deeds
	c.setup(self,p.vocation,p.spec,Talents.step(p.level()),p.rise,p.learnt(),p.curse)
	if not book:
		book = Talents.new()
	book.gather(g,p)
	c.bind(book)

func stop():
	if c:
		c.clear()
		view.clear()
		if figure:
			shape("")
	active = false
	known = []

# The rules and their arena hold each other: part them when the world goes.
func release():
	if c:
		c.queue.clear()
		c.rules.clear()
		c.trade = null
		c.rise = null
		c.a = null
		c.book = null
		c = null
	if book:
		book.g = null
		book.path = null
		book = null
	active = false

# Death, a door or another character.
func clear():
	news.clear()
	pending.clear()
	bait = {}
	length = 0.
	if active:
		c.clear()
		view.clear()

# The first six classes keep the two arts of arts.gd here.
func native() -> bool:
	return Vocations.native(c.vocation)

func owns(slot: int) -> bool:
	return active and PLACE.has(slot) and (slot>2 or not native())

func plan(slot: int) -> Array:
	var p: Dictionary = c.plan(PLACE[slot])
	return [p.cap,p.title,p.icon,p.tint,p.reach,p.wait,p.text] if p else []

func page(slot: int) -> Dictionary:
	return c.plan(PLACE[slot])

# Whether a clock of the class is running.
func busy() -> bool:
	return active and Array(c.wait).any(func(w): return w>.05)

func offers(slot: int) -> bool:
	return active and not c.plan(PLACE[slot]).is_empty()

func wait(slot: int) -> float:
	return c.wait[PLACE[slot]] if c.window[PLACE[slot]]<=0. else 0.

func full(slot: int) -> float:
	return c.full(PLACE[slot])

func short(slot: int) -> bool:
	return active and c.pool<c.bill(PLACE[slot])

func use(slot: int) -> bool:
	align()
	return c.use(PLACE[slot])

# An art that arts.gd has just played.
func after(slot: int):
	if active and slot<2:
		align()
		c.rest(slot,chosen())
		if c.window[slot]>0.:
			c.window[slot] = 0.
			c.wait[slot] = 0.
			settle(slot,0.)
		last[slot] = c.wait[slot]

func rested():
	if active:
		c.wait[0] = 0.
		c.wait[1] = 0.
		last = [0.,0.]

func clock(slot: int) -> float:
	return g.battle_bar.cooldown if slot==0 else g.arts.second

func settle(slot: int,value: float):
	if slot==0:
		g.battle_bar.cooldown = value
	else:
		g.arts.second = value

# For those six the clocks of arts.gd rule: what the class took off is passed on.
func align():
	if not native():
		return
	for i in 2:
		settle(i,maxf(0.,clock(i)-maxf(0.,last[i]-c.wait[i])))
		c.wait[i] = clock(i)
		last[i] = c.wait[i]

func tick(dt: float):
	if not active:
		return
	sync(g)
	hush = maxf(0.,hush-dt)
	if bait:
		bait.left -= dt
		if bait.left<=0.:
			bait = {}
	align()
	for n in news.duplicate():
		match n[0]:
			"blow":
				if g.foes.has(n[1]):
					c.struck(n[1],n[2])
			"echo":
				if g.foes.has(n[1]):
					c.resound(n[1])
			"fall": c.slew(n[1],n[2])
			"moment": book.moment(c,n[1],n[2])
	news.clear()
	c.tick(dt)
	if native():
		# The clocks of arts.gd already ran for this step: only what went faster
		# than time, by haste or by a gift, is taken off them.
		for i in 2:
			settle(i,maxf(0.,clock(i)-maxf(0.,last[i]-c.wait[i]-dt)))
			c.wait[i] = clock(i)
			last[i] = c.wait[i]
	for id in g.path.study:
		g.path.lore[id] = maxf(g.path.lore.get(id,0.),0.)+c.deeds.get("disciplina."+id,0.)
		c.deeds.erase("disciplina."+id)
	view.draw(g,g.land,[[c.picture(),g.hero]],dt)

# ------------------------------------------------- what the world asks for

# A main blow or an Echo about to land.
func temper(k: int,damage: int,special: bool) -> int:
	if not active:
		return damage
	var b: Dictionary = c.blow()
	return maxi(1,int(damage*c.temper(k,1. if special or g.duel.on else b.power,b.tag if not special else "anima")))

# Whoever is struck from beyond its sight comes looking.
func rouse(k: int):
	var f = g.foes.get(k)
	if f and g.duel.on:
		g.duel.wake(g,f)
	elif f is Husk and not f.alert:
		f.alert = true

func landed(k: int,heavy: bool,special: bool):
	if active:
		rouse(k)
		news.append(["echo" if special else "blow",k,heavy])

func fell(k: int,where: Vector3):
	if active:
		news.append(["fall",k,where])

func suffer(k: int,damage: int) -> int:
	if not active:
		return damage
	return maxi(0,roundi(c.suffer(k,float(damage))))

func spare() -> bool:
	return active and c.spare()

func dodged():
	if active:
		c.dodged()

func melee(usual: float) -> float:
	if not active:
		return usual
	if g.duel.on:
		# There whoever fights from afar has spells, and a weapon for who is near.
		return clampf(length if length>0. else (c.blow().reach if c.blow().reach<4.5 else usual),usual,3.6)
	return length if length>0. else maxf(usual,c.blow().reach)

func far() -> bool:
	return active and melee(2.8)>4.5

# Seconds between two blows, .4 for a class without its own.
func tempo() -> float:
	return c.blow().tempo/(1.+.5*c.worth("haste")) if active and not g.duel.on else .4

func speed() -> float:
	return c.speed() if active else 1.

# A blow from afar leaves the hand.
func loose(target: Node3D):
	if far():
		c.fx("bolt",me()+Vector3.UP*1.3,c.blow().tag,.55,target.position)

# Where an enemy believes the hero is.
func decoy(f) -> Vector3:
	if bait and g.Ranks.plain(f,f.vital)<MIGHTY and f.actor.position.distance_to(bait.at)<bait.reach+3.:
		return bait.at
	return g.hero.position

# Wounds asked for while the world counts its own enemies wait their turn.
func lock(on: bool):
	locked = on
	if not on and pending:
		var list := pending
		pending = []
		for p in list:
			c.src = p[3]
			c.by = p[4]
			c.dotting = p[5]
			c.by_n = p[6]
			wound(p[0],p[1],p[2])
		c.src = -1
		c.by = ""
		c.by_n = 0
		c.dotting = ""

# ----------------------------------------------------- what the rules ask for

func foes() -> Array:
	return g.foes.keys().filter(func(k): return g.battle_bar.valid(g.foes[k]) and not g.foes[k].get("sunk"))

func at(k: int) -> Vector3:
	return g.foes[k].actor.position if g.foes.has(k) and is_instance_valid(g.foes[k].actor) else g.hero.position

func share(k: int) -> float:
	return clampf(float(g.remaining[k])/maxf(1.,g.encounter.full(g,g.foes[k])),0.,1.) if g.foes.has(k) and g.remaining.has(k) else 0.

func boss(k: int) -> bool:
	return g.foes.has(k) and g.Ranks.plain(g.foes[k],g.encounter.full(g,g.foes[k]))>=MIGHTY

func casting(k: int) -> bool:
	return g.foes.has(k) and g.foes[k].wind>0.

func stuck(k: int) -> bool:
	return g.foes.has(k) and g.foes[k].root>0.

func back(k: int) -> bool:
	if not g.foes.has(k):
		return false
	var body: Node3D = g.foes[k].actor
	var to: Vector3 = (me()-body.position).slide(Vector3.UP).normalized()
	return stuck(k) or (-body.basis.z.normalized()).dot(to)<-.15

func force() -> float: return g.arts.force(g)

func wound(k: int,n: float,tag: String) -> bool:
	if locked:
		pending.append([k,n,tag,c.src,c.by,c.dotting,c.by_n])
		return false
	if g.foes.has(k):
		rouse(k)
		# Whatever the class does by itself is nobody's art.
		var was: String = g.arts.source
		g.arts.source = ""
		g.arts.hit(g,k,n,0.,true,tag)
		g.arts.source = was
	return not g.foes.has(k)

func halt(k: int,s: float):
	if g.duel.tactical:
		g.duel.daze(g,g.foes[k],s)
		return
	g.foes[k].stagger()
	g.foes[k].root = maxf(g.foes[k].root,s)

func interrupt(k: int):
	if g.duel.tactical:
		g.duel.cut(g,g.foes[k])
	else:
		g.foes[k].stagger()

func shove(k: int,way: Vector3) -> float:
	var f = g.foes[k]
	if not f is Husk or g.Ranks.plain(f,f.vital)>=MIGHTY:
		return 0.
	var from: Vector3 = f.actor.position
	var spot := from
	for i in ceili(way.length()/.5):
		spot = g.land.walkable(spot,spot+way.normalized()*minf(.5,way.length()-i*.5))
	f.actor.position = Vector3(spot.x,from.y,spot.z)
	return from.distance_to(f.actor.position)

func me() -> Vector3: return g.hero.position
func heading() -> Vector3: return g.facing.slide(Vector3.UP).normalized() if g.facing.length()>.1 else Vector3.FORWARD

# One stride, with the walls of wherever the hero is.
func stride(from: Vector3,step: Vector3) -> Vector3:
	if g.archive.inside(g):
		return g.archive.walk(from+step)
	if g.cloister.inside(g):
		return g.cloister.CENTER+(from+step-g.cloister.CENTER).limit_length(16.6)
	if g.descent.level==g.descent.CROSSING:
		return g.descent.CENTER+g.descent.crossing.walk(from-g.descent.CENTER,step)
	if g.descent.level==g.descent.TRAIL:
		return g.descent.CENTER+g.descent.trail.walk(from-g.descent.CENTER,step)
	return g.land.walkable(from,from+step)

func go(point: Vector3) -> bool:
	if g.ride.active():
		return false
	var from: Vector3 = me()
	var spot := from
	var way := Craft.flat(point-from)
	for i in ceili(way.length()/.45):
		var next := stride(spot,way.normalized()*minf(.45,way.length()-i*.45))
		if next.distance_to(spot)<.05:
			break
		spot = next
	if spot.distance_to(from)<minf(1.,way.length()*.5):
		return false
	view.vanish(g.land,from,spot,Color(c.trade.data().tint))
	g.reach_left = 0.
	g.hero.position = Vector3(spot.x,from.y,spot.z)
	return true

func life() -> float: return float(g.health)

func mend(who: int,n: float) -> float:
	if who:
		var m = mate(who)
		var room: float = m.FULL-m.life
		if n>=1.:
			m.heal(g,n)
		else:
			m.life = minf(m.FULL,m.life+n)
		return maxf(0.,n-room)
	var room: float = 100.-g.health
	drip += n
	var whole := int(drip)
	drip -= whole
	if whole:
		g.heal(whole)
	if g.health>=100:
		drip = 0.
	return maxf(0.,n-room)

func bleed(n: float):
	leak += n
	var whole := int(leak)
	leak -= whole
	g.health = maxi(1,g.health-whole)

func revive(n: float):
	g.health = int(n)
	g.guard = maxf(g.guard,1.)

func self_id() -> int: return 0
# The squire of a healer is 1. In a raid the three companions are 1, 2 and 3.
func mates() -> Array:
	if g.raid.on():
		return [0]+range(1,g.raid.mates.size()+1).filter(func(who): return mate(who).up())
	if g.duel.tactical:
		return [0]+range(1,g.duel.band().size()+1).filter(func(who): return mate(who).up())
	return [0,1] if g.duel.on and g.duel.mate and g.duel.mate.up() else [0]
func mate(who: int): return g.raid.mates[who-1] if g.raid.on() else (g.duel.band()[who-1] if g.duel.tactical else g.duel.mate)
func mate_at(who: int) -> Vector3: return mate(who).body.position if who else me()
func mate_life(who: int) -> float: return mate(who).life if who else life()

func bless(who: int,id: String,seconds: float,value: float):
	if who==0:
		c.buff(id,seconds,value)

func shelter(who: int,n: float,seconds: float):
	if who==0:
		c.ward(n,seconds)
	elif g.raid.on() or g.duel.tactical:
		mate(who).shell = maxf(mate(who).shell,n)

func target(reach_: float) -> int:
	var f = g.arts.aim(g,reach_)
	if not f:
		return 0
	g.arts.face(g,f)
	return g.arts.key_of(g,f)

func chosen() -> int:
	var f = g.battle_bar.current()
	if not f:
		f = Guide.focus(g)
	return g.arts.key_of(g,f) if f and g.near(f.actor.position,16.) else 0

func menaced() -> bool:
	for f in g.foes.values():
		if f.wind>0. and f.contains(me()):
			return true
	return false

func lure(where: Vector3,reach_: float,seconds: float):
	bait = {"at":where,"reach":reach_,"left":seconds*2.}
	for k in c.near(where,reach_):
		if g.foes[k].wind>0. and not boss(k):
			g.foes[k].stagger()

# The same words are not said over and over.
func tell(text: String):
	if text!=warned or hush<=0.:
		g.say(text)
	warned = text
	hush = 4.

func shape(id: String):
	figure = id
	view.shape(g,g.hero,id)

func reach(n: float): length = n
func refresh_dash(): g.dash = 0.
