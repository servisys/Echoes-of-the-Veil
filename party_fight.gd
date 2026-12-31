extends RefCounted

# The slow fight of a group, on the host alone. duel.gd plays it for one hero
# with the world at hand; here every member has the same numbers and the same
# rules, but no screen: a client asks with a key and is told what happened.
# Each member opens and bursts their own cracks. What stops the Sentinel stops
# it for everybody, and it goes for whoever worries it most: a tank three times
# as much as the others.
const Foe = preload("res://sentinel.gd")
const Arts = preload("res://arts.gd")
const Duel = preload("res://duel.gd")
const Lore = preload("res://duel_lore.gd")
const Path = preload("res://path.gd")
const Motion = preload("res://movement.gd")
const Sigils = preload("res://sigils.gd")
const NEAR := 3.1
const SIGHT := 9.
# From here on is the village: it neither sees nor sets foot there.
const VILLAGE := 5.2
# How hard it strikes one, two, three or four members.
const MIGHT := [.7,.85,1.,1.1]
# What every level of who fights adds to its life.
const GRADE := .07
# Metres from its post that it will walk, and from which it forgets.
const LEASH := 13.
const FAR := 27.
const PACE := 3.3
const REST := 4.7
const JAB := 2.5
const LIGHT := 9.
const TONICS := 3
const THIRST := 20.
const TANK := 3.
# Seconds of peace before it goes back and heals.
const PEACE := 5.
# Below this share of life it hurries.
const HURRY := .3
var party
var foe := Foe.new()
var men := {}
var threat := {}
# The levels of all the members seen in this fight: its life is made for them.
var ranks := {}
var calm := 99.
var step := 0
# What clients show once: serial, member, amount, what it was, strong.
var events := []
var serial := 0

class Man:
	var energy := 100.
	var gcd := 0.
	var swing := 0.
	var cracks := 0
	var fading := 0.
	var casting := {}
	var flights := []
	var shell := 0.
	var lasting := 0.
	var riposte := 0.
	var tonics := 3
	var thirst := 0.
	var parry := 0.
	var blood := 0.
	var power := -1
	var left := 0.
	var beat := 0.
	var calm := 99.
	var mending := 0.
	var early := 0
	var patience := 0.
	var wanted := 0.

func _init(group):
	party = group
	home()

func home():
	foe.at = party.SENTINEL
	foe.face = Vector3.BACK

func release():
	party = null
	men.clear()

func enlist(seat: int) -> Man:
	if not men.has(seat):
		men[seat] = Man.new()
	return men[seat]

func dismiss(seat: int):
	men.erase(seat)
	threat.erase(seat)

# Death, another class: nothing of the fight goes along but the waits.
func settle(seat: int):
	var m := enlist(seat)
	m.cracks = 0
	m.casting = {}
	m.flights.clear()
	m.shell = 0.
	m.riposte = 0.
	m.early = 0
	m.power = -1

# ------------------------------------------------------------ who they are

func body(seat: int) -> Dictionary:
	var c = party.arenas[seat].c
	var p: Dictionary = c.trade.data()
	var i: int = c.trade.stance(c) if p.has("bodies") else 0
	return p.bodies[i-1] if i else p.duel

func gap(seat: int) -> float:
	return party.players[seat].pos.distance_to(foe.at)

func far(seat: int) -> bool:
	var reach: float = party.arenas[seat].reach_
	return body(seat).far>0. and not (reach>0. and reach<4.5)

# The same reaches a client works out for its own screen, see duel.gd "touch".
func touch(seat: int) -> float:
	var arena = party.arenas[seat]
	var own: float = arena.reach_ if arena.reach_>0. else (arena.c.blow().reach if arena.c.blow().reach<4.5 else 2.8)
	return maxf(NEAR,clampf(own,2.8,3.6))

func reach(seat: int) -> float:
	return body(seat).far if far(seat) else touch(seat)

func burst_reach(seat: int) -> float:
	var p: Dictionary = party.players[seat]
	return body(seat).far if far(seat) else Path.reach(p.job,true)+(1. if p.origin==1 else 0.)

func voice(seat: int) -> float:
	return body(seat).far if far(seat) else Duel.BREAK_REACH

func rhythm(seat: int) -> float:
	return body(seat).rhythm/(1.+.5*party.arenas[seat].c.worth("haste"))

func fighting(seat: int) -> bool:
	return threat.has(seat)

func moving(seat: int) -> bool:
	var input: Dictionary = party.inputs.get(seat,{})
	return not input.is_empty() and input.ttl>0. and input.dir.length()>.05

func tell(seat: int,text: String):
	party.arenas[seat].tell(text)

func note(seat: int,amount: float,how: String,strong:=false):
	serial += 1
	events.append([serial,seat,int(amount),how,strong])
	if events.size()>16:
		events.pop_front()

# ------------------------------------------------------------- a key pressed

func press(seat: int,key: int):
	var p: Dictionary = party.players[seat]
	var m := enlist(seat)
	if p.roll>0.:
		return
	match key:
		KEY_L: dodge(seat,p,m)
		KEY_V: interrupt(seat,p,m)
		KEY_H: sip(seat,p,m)
		KEY_U: arm(seat,p,m)
		_:
			if not m.casting.is_empty():
				return
			if m.gcd>0. or p.strike>0.:
				# A key pressed a little early waits for its moment.
				if m.gcd<=Duel.EARLY:
					m.early = key
					m.patience = Duel.EARLY+.1
				return
			m.early = 0
			match key:
				KEY_J,KEY_K: blow(seat,p,m,key)
				KEY_7: blood(seat,p,m)
				_: art(seat,p,m,key)

func afford(seat: int,m: Man,cost: float) -> bool:
	if m.energy>=cost:
		return true
	tell(seat,"Energia insufficiente • Ne servono %d"%int(cost))
	return false

func blow(seat: int,p: Dictionary,m: Man,key: int):
	var burst := key==KEY_K
	if burst and p.echo>0.:
		return
	var here: bool = party.boss>0 and gap(seat)<=(burst_reach(seat) if burst else reach(seat))
	if burst and not fighting(seat) and not here:
		# With nobody to strike it is the Echo the world listens to.
		p.echo = 3. if p.sigil==Sigils.PRISM else 4.
		m.gcd = Duel.PACE*.5
		party.listen(seat)
		return
	if party.boss<=0:
		tell(seat,"Nessun nemico")
		return
	var main: Array = body(seat).burst if burst else body(seat).open
	if not afford(seat,m,main[Lore.PRICE]):
		return
	if not here:
		tell(seat,"Troppo lontano • Avvicinati")
		return
	if main[Lore.CAST]>0.:
		if moving(seat):
			# The spell starts as soon as the feet stop.
			m.early = key
			m.patience = .8
			tell(seat,"Fermati per lanciare "+main[Lore.NAME])
			return
		m.casting = {"key":key,"left":main[Lore.CAST],"time":main[Lore.CAST]}
		m.gcd = main[Lore.CAST]+.1
		return
	loose(seat,p,m,key,main)

# The blow leaves the hand and lands a moment later.
func loose(seat: int,p: Dictionary,m: Man,key: int,main: Array):
	m.energy -= main[Lore.PRICE]
	m.gcd = Duel.PACE
	if key==KEY_K:
		p.echo = Duel.ECHO_REST*(.75 if p.sigil==Sigils.PRISM else 1.)
	send(seat,p,m,"echo" if key==KEY_K else "heavy",main[Lore.CAST]>0.)

func send(seat: int,p: Dictionary,m: Man,how: String,slow:=false):
	face(seat,p)
	engage(seat)
	var arena = party.arenas[seat]
	var special := how=="echo"
	var power: float = Path.base_damage(p.job,special,0)+(5. if p.relic else 0.)+2.*(arena.level(p.wins)-1)
	if how=="heavy":
		power = (power+8.)*(1.25 if slow else 1.)
	var counter: bool = how=="heavy" and m.riposte>0.
	if counter:
		m.riposte = 0.
	power *= body(seat).strength*Duel.WEIGHT[how]*(body(seat).rhythm/Duel.RHYTHM if how=="auto" else 1.)
	if counter:
		power = (power+14.)*Duel.ANSWER
	var bolt := far(seat) and (how!="auto" or gap(seat)>touch(seat))
	var time := .13
	if bolt:
		time = maxf(.1,gap(seat)/26.)
		arena.c.fx("bolt",p.pos+Vector3.UP*1.5+p.face*.6,arena.c.blow().tag,{"auto":.45,"heavy":.8,"echo":1.3}[how],foe.at+Vector3.UP*.4)
		if how!="auto":
			p.cast = p.get("cast",0)+1
	elif not special:
		p.strike = .4
		p.over = how=="heavy"
	m.flights.append({"left":time,"how":how,"power":power,"counter":counter})

func face(_seat: int,p: Dictionary):
	var way: Vector3 = (foe.at-p.pos).slide(Vector3.UP)
	if party.boss>0 and way.length()>.2:
		p.face = way.normalized()

func engage(seat: int):
	if party.boss>0 and not threat.has(seat):
		threat[seat] = 1.

# Cracks, bursts and what the class gets back: "struck" of duel.gd.
func land(seat: int,m: Man,flight: Dictionary):
	if party.boss<=0:
		return
	var arena = party.arenas[seat]
	var special: bool = flight.how=="echo"
	var damage: float = flight.power*arena.c.temper(arena.FOE,1.,"anima" if special else arena.c.blow().tag)
	var still := foe.root>.15
	if still and flight.how!="auto":
		damage *= Duel.STILL
	var strong: bool = flight.counter
	match flight.how:
		"auto":
			m.energy = minf(Duel.FULL,m.energy+Duel.GAIN*body(seat).rhythm/Duel.RHYTHM)
		"heavy":
			if m.cracks==Duel.CRACKS and not still:
				damage *= Duel.WASTE
			var fx: Dictionary = body(seat).open[Lore.FX]
			crack(m,2 if still and fx.has("still") else 1)
			if fx.has("far") and gap(seat)>7.:
				damage *= fx.far
			if fx.has("rot"):
				arena.c.dot(arena.FOE,"marcio",damage*fx.rot/maxf(1.,arena.force()),4,1.5,arena.c.blow().tag)
			reward(seat,m,fx,1)
		"echo":
			if m.cracks==0:
				damage *= Duel.HOLLOW
			else:
				var fx: Dictionary = body(seat).burst[Lore.FX]
				var burst: float = Duel.BURST[m.cracks]*(Duel.STILL if still else 1.)
				if fx.has("execute") and arena.share(arena.FOE)<.33:
					burst *= fx.execute
				if fx.has("hold"):
					arena.halt(arena.FOE,fx.hold)
				reward(seat,m,fx,m.cracks)
				damage += burst
				strong = strong or m.cracks==Duel.CRACKS
				m.cracks = 0
	hit(seat,damage,flight.how,strong)
	if party.boss>0:
		if special:
			arena.c.resound(arena.FOE)
		else:
			arena.c.struck(arena.FOE,flight.how=="heavy")

func crack(m: Man,count: int):
	m.cracks = mini(Duel.CRACKS,m.cracks+count)
	m.fading = Duel.FADE

func reward(seat: int,m: Man,fx: Dictionary,times: int):
	var arena = party.arenas[seat]
	if fx.has("shell"):
		m.shell = minf(45.,m.shell+fx.shell*times)
		m.lasting = 10.
	if fx.has("mend"):
		arena.c.heal(fx.mend*times)
	if fx.has("mate"):
		# In a group the place of the squire belongs to whoever is worse off.
		arena.c.aid(arena.c.weakest(24.),fx.mate*times)
	if fx.has("energy"):
		m.energy = minf(Duel.FULL,m.energy+fx.energy*times)
	if fx.has("gain"):
		arena.c.gain(fx.gain*times)
	if fx.has("dash"):
		party.players[seat].dash = 0.

# Every wound to the Sentinel, whoever or whatever deals it.
func hit(seat: int,n: float,how: String,strong:=false) -> bool:
	if party.boss<=0:
		return true
	engage(seat)
	enlist(seat).calm = 0.
	threat[seat] += n*(TANK if party.arenas.has(seat) and body(seat).role=="Tank" else 1.)
	if n>=1.:
		note(seat,n,how,strong)
	return party.wound(seat,n)

# Care draws the eye too, but less than a wound.
func cared(seat: int,n: float):
	if threat.has(seat):
		threat[seat] += n*.4

func art(seat: int,_p: Dictionary,m: Man,key: int):
	var arena = party.arenas[seat]
	var slot: int = arena.KEYS.find(key)
	var plan: Dictionary = arena.c.plan(slot)
	if plan.is_empty():
		return
	var row := Lore.fee(plan)
	if not afford(seat,m,row[0]):
		return
	if not arena.use(key):
		return
	m.energy -= row[0]
	m.gcd = Duel.BRIEF
	_p.cast = _p.get("cast",0)+1
	if Lore.kind(plan)[0] in ["apre","colpo"] and party.boss>0 and gap(seat)<=maxf(plan.reach,6.):
		crack(m,1)

# The art of the origin.
func blood(seat: int,p: Dictionary,m: Man):
	if m.blood>0.:
		return
	var arena = party.arenas[seat]
	var c = arena.c
	m.power = p.origin
	match p.origin:
		0:
			c.heal(30.)
			p.echo = 0.
			c.wait[0] = 0.
			c.wait[1] = 0.
			m.left = 0.
		1:
			m.left = 3.
			c.buff("swift",3.,.35)
		2:
			m.left = 7.
			c.buff("guard",7.,.55)
		3:
			m.left = 8.
			c.buff("might",8.,.3)
			if party.boss>0 and gap(seat)<=8.:
				if foe.singing():
					foe.open_up()
				arena.halt(arena.FOE,1.2)
		4:
			m.left = 8.
			m.beat = 0.
		5:
			m.left = 0.
			if party.boss>0 and gap(seat)<=4.:
				hit(seat,26.,"art")
				arena.halt(arena.FOE,1.6)
		6:
			m.left = 0.
			if party.boss<=0 or gap(seat)>14.:
				tell(seat,"Nessun nemico entro 14 metri")
				m.power = -1
				return
			hit(seat,38.,"art")
			arena.halt(arena.FOE,1.)
		7:
			m.left = 8.
			m.beat = 0.
		8:
			m.left = 8.
			c.buff("guard",8.,.33)
			c.buff("swift",8.,.25)
		9:
			c.heal(20.)
			p.echo = 0.
			m.left = 4.
			c.buff("swift",4.,.3)
		10:
			m.left = 8.
			c.buff("might",8.,.15+.3*(1.-p.hp/100.))
		11:
			m.left = 0.
			if party.boss<=0 or gap(seat)>14.:
				tell(seat,"Nessun nemico entro 14 metri")
				m.power = -1
				return
			hit(seat,34.,"art")
			arena.halt(arena.FOE,2.)
	m.blood = party.world.arts.ORIGIN[p.origin][5]
	m.gcd = Duel.BRIEF
	p.cast = p.get("cast",0)+1

func dodge(seat: int,p: Dictionary,m: Man):
	if p.dash>0. or not afford(seat,m,Duel.COST[KEY_L]):
		return
	m.energy -= Duel.COST[KEY_L]
	m.casting = {}
	p.jump = 0.
	p.roll = Motion.ROLL
	p.dash = (.85 if p.job==2 or p.origin==3 else 1.3)*(Duel.DODGE_REST/1.3 if fighting(seat) else 1.)
	p.rush = .26
	if moving(seat):
		p.face = party.inputs[seat].dir.normalized()
	if foe.perfect_window(p.pos):
		m.riposte = 2.5
		p.echo = maxf(0.,p.echo-2.)
		tell(seat,"Schivata perfetta • La Risposta è pronta")
	party.arenas[seat].c.dodged()

func interrupt(seat: int,p: Dictionary,m: Man):
	if m.parry>0.:
		return
	if party.boss<=0 or not foe.singing() or gap(seat)>voice(seat):
		tell(seat,"Nessun canto da interrompere entro %d metri"%int(voice(seat)))
		return
	engage(seat)
	foe.open_up()
	m.parry = Duel.BREAK_REST
	m.energy = minf(Duel.FULL,m.energy+15.)
	face(seat,p)
	note(seat,0.,"spezza",true)
	for other in threat:
		tell(other,"Canto spezzato • È ferma: ogni colpo fa più male")

func sip(seat: int,p: Dictionary,m: Man):
	if m.thirst>0. or p.hp>=100:
		return
	if m.tonics<=0:
		tell(seat,"Nessun tonico • Mira te ne dà altri")
		return
	m.tonics -= 1
	m.thirst = THIRST
	p.hp = mini(100,p.hp+35)

# The weapon in the hand, whatever the class.
func arm(seat: int,p: Dictionary,m: Man):
	if p.strike>0. or not m.casting.is_empty():
		return
	if party.boss>0 and gap(seat)<=touch(seat):
		engage(seat)
		m.wanted = rhythm(seat)
	else:
		p.strike = .4
		p.over = false

# --------------------------------------------------------- a wound suffered

func wounded(seat: int,harm: float,light: bool):
	var p: Dictionary = party.players[seat]
	var m := enlist(seat)
	if p.rush>0. or m.power==1 and m.left>0. or Arts.missed(p.origin):
		return
	var n := harm*might()
	if not light and p.sigil==Sigils.BASTION:
		n -= 5.
	if party.event.blessing>0.:
		n *= .6
	n *= body(seat).soak
	if body(seat).role=="Tank":
		m.energy = minf(Duel.FULL,m.energy+(4. if light else 10.))
	var held := minf(m.shell,n)
	m.shell -= held
	m.calm = 0.
	note(seat,n-held,"lieve" if light else "ferita")
	party.hurt(seat,n-held,party.Valley.START)

# The fires of the threshold keep the Morvani on their feet, once each.
func saved(seat: int) -> bool:
	var m := enlist(seat)
	if m.power!=4 or m.left<=0.:
		return false
	m.power = -1
	m.left = 0.
	return true

# Called when a member has fallen and stands again at the village.
func fell(seat: int):
	settle(seat)
	threat.erase(seat)
	enlist(seat).energy = 50.
	note(seat,0.,"caduto")
	if threat.is_empty():
		rest_()

# ------------------------------------------------------------------- time

func tick(dt: float):
	for seat in party.arenas:
		member(seat,enlist(seat),party.players[seat],dt)
	watch()
	foe.vital = party.fullness()
	if party.boss>0:
		sentinel(dt)

func member(seat: int,m: Man,p: Dictionary,dt: float):
	for key in ["gcd","swing","lasting","riposte","thirst","parry","blood","left","patience","wanted","fading"]:
		m.set(key,maxf(0.,m.get(key)-dt))
	if m.lasting<=0.:
		m.shell = 0.
	if m.fading<=0.:
		m.cracks = 0
	var war := fighting(seat)
	m.energy = minf(Duel.FULL,m.energy+dt*(body(seat).ease if war else Duel.EASE))
	m.calm = 0. if war else m.calm+dt
	if p.origin==11 and p.hp>0 and p.hp<100:
		m.mending += dt/Arts.MEND
		if m.calm<=Duel.CALM and m.mending>=1.:
			m.mending -= 1.
			p.hp += 1
	if m.calm>Duel.CALM and p.hp<100:
		m.mending += dt*Duel.MENDING
		var whole := int(m.mending)
		m.mending -= whole
		p.hp = mini(100,p.hp+whole)
	if not war and m.tonics<TONICS and p.pos.distance_to(party.Valley.MIRA)<4.:
		m.tonics = TONICS
	if m.power==4 and m.left>0. and party.boss>0 and gap(seat)<=4.:
		m.beat -= dt
		if m.beat<=0.:
			m.beat = 1.
			hit(seat,14.,"art")
	if m.power==7 and m.left>0.:
		m.beat -= dt
		if m.beat<=0.:
			m.beat = .8
			p.hp = mini(100,p.hp+5)
	if m.left<=0.:
		m.power = -1
	for flight in m.flights.duplicate():
		flight.left -= dt
		if flight.left<=0.:
			m.flights.erase(flight)
			land(seat,m,flight)
	if not m.casting.is_empty():
		if moving(seat) or p.roll>0. or party.boss<=0:
			m.casting = {}
			m.gcd = 0.
			tell(seat,"Lancio interrotto")
		else:
			face(seat,p)
			m.casting.left -= dt
			if m.casting.left<=0.:
				var key: int = m.casting.key
				m.casting = {}
				loose(seat,p,m,key,body(seat).burst if key==KEY_K else body(seat).open)
				# The time of the pause has gone into the spell.
				m.gcd = .15
	if m.early and m.patience>0. and m.gcd<=0. and p.strike<=0. and p.roll<=0.:
		press(seat,m.early)
	elif m.patience<=0.:
		m.early = 0
	if party.boss<=0 or not war:
		return
	if not moving(seat) and p.roll<=0.:
		face(seat,p)
	if m.wanted>0. and gap(seat)>touch(seat):
		m.wanted = 0.
	if m.swing<=0. and p.strike<=0. and p.roll<=0. and m.gcd<Duel.PACE-.55 and m.casting.is_empty() and gap(seat)<=reach(seat):
		m.swing = rhythm(seat)
		send(seat,p,m,"auto")

# Who is in the fight. It sees whoever comes near, and forgets who leaves.
func watch():
	for seat in threat.keys():
		if not party.players.has(seat) or party.players[seat].pos.distance_to(party.SENTINEL)>FAR:
			threat.erase(seat)
	if party.boss>0:
		for seat in party.arenas:
			if not threat.has(seat) and gap(seat)<=SIGHT and party.players[seat].pos.z<VILLAGE:
				threat[seat] = 1.
	for seat in threat:
		if not ranks.has(seat):
			# Whoever joins brings life with them: the share left is the same.
			var share: float = float(party.boss)/party.fullness()
			ranks[seat] = party.Arena.level(party.players[seat].wins)
			party.boss = ceili(share*party.fullness())
	foe.alert = not threat.is_empty()

func might() -> float:
	return MIGHT[clampi(threat.size(),1,MIGHT.size())-1]

# Life against one member of the first level is one: more of both, more life.
func grade() -> float:
	if ranks.is_empty():
		return 1.
	return 1.+GRADE*(float(ranks.values().reduce(func(sum,n): return sum+n,0))/ranks.size()-1.)

func rest_():
	threat.clear()
	foe.wind = 0.
	foe.swing = 0.
	foe.chant = ""
	foe.root = 0.
	foe.wait = 1.5
	foe.prey = 0
	step = 0
	ranks.clear()
	calm = 99.
	if party.boss>0:
		party.boss = party.fullness()
	for m in men.values():
		m.cracks = 0

func worst() -> int:
	var best := 0
	var most := 0.
	for seat in threat:
		# It does not change its mind for a trifle.
		var n: float = threat[seat]*(1.25 if seat==foe.prey else 1.)
		if n>most:
			most = n
			best = seat
	return best

func sentinel(dt: float):
	if threat.is_empty():
		calm += dt
		if calm>PEACE and calm<90.:
			rest_()
		# Back to its post on its own feet.
		var road: Vector3 = party.SENTINEL-foe.at
		if calm>1. and road.length()>.01:
			foe.face = road.normalized() if road.length()>.3 else Vector3.BACK
			foe.at = foe.at.move_toward(party.SENTINEL,PACE*1.4*dt)
		return
	calm = 0.
	foe.age(dt)
	if foe.root>0.:
		var held := minf(foe.root,dt)
		foe.root -= held
		dt -= held
		if dt<=0.:
			return
	foe.prey = worst()
	var aim: Vector3 = party.players[foe.prey].pos
	var way: Vector3 = (aim-foe.at).slide(Vector3.UP)
	if foe.wind>0.:
		foe.wind = maxf(0.,foe.wind-dt)
		if foe.wind<=0.:
			strike()
		return
	if way.length()>.1:
		foe.face = way.normalized()
	if foe.swing>0.:
		var had := foe.swing
		foe.swing = maxf(0.,had-dt)
		if had>foe.LANDING and foe.swing<=foe.LANDING and way.length()<=4.2:
			wounded(foe.prey,LIGHT,true)
		return
	foe.wait -= dt
	if way.length()>2.5:
		var goal: Vector3 = party.world.land.walkable(foe.at,foe.at+foe.face*PACE*dt)
		if goal.distance_to(party.SENTINEL)<=LEASH and goal.z<VILLAGE-.4:
			foe.at = goal
	if foe.wait<=0.:
		prepare()
	elif foe.beat<=0.:
		foe.beat = JAB
		if way.length()>4.5:
			# From afar it is a cold breath, and it does not miss.
			note(foe.prey,0.,"soffio")
			wounded(foe.prey,LIGHT,true)
		else:
			foe.swing = foe.SWING

func prepare():
	var id: String = Foe.ORDER[step%Foe.ORDER.size()]
	# A blow around it is wasted when nobody is there: it digs instead.
	if id in ["fendente","schianto","onda"] and not threat.keys().any(func(s): return gap(s)<=6.):
		id = "fosse"
	step += 1
	var places := [foe.at]
	if Foe.BOOK[id][2]==Foe.UNDER:
		places = threat.keys().map(func(s): return party.players[s].pos)
	foe.cut = Vector2(foe.face.x,foe.face.z).normalized()
	foe.begin(id,places,.82 if float(party.boss)/party.fullness()<HURRY else 1.)

func strike():
	foe.wait = REST-.35*mini(3,threat.size()-1)
	foe.beat = maxf(foe.beat,.9)
	var harm: float = foe.page()[6]
	var sung: bool = foe.chant!=""
	# "contains" speaks of a blow in the making.
	foe.wind = .001
	var caught := threat.keys().filter(func(s):
		return sung or foe.contains(party.players[s].pos) and not (foe.inner>0. and Motion.over_ring(party.players[s].jump)))
	foe.wind = 0.
	foe.chant = ""
	for seat in caught:
		if threat.has(seat):
			wounded(seat,harm,false)

# The Sentinel is down: everybody breathes.
func won():
	foe.wind = 0.
	foe.swing = 0.
	foe.chant = ""
	threat.clear()
	foe.alert = false
	for m in men.values():
		m.cracks = 0
		m.casting = {}
		m.flights.clear()
		m.tonics = TONICS

# What stands on a member and what they have put on the Sentinel, with the
# seconds left: auras.gd reads it on their screen as in the journey alone.
func auras(seat: int) -> Array:
	var c = party.arenas[seat].c
	var gifts := {}
	for id in c.buffs:
		gifts[id] = c.buffs[id].left
	var marks := {}
	var own: Dictionary = c.marks.get(party.arenas[seat].FOE,{})
	for id in own:
		marks[id] = [own[id].n,own[id].left]
	return [gifts,c.shield_left,marks,c.dots.map(func(d): return [d.id,d.wait+(d.times-1)*d.every])]

# What a client needs of one member: their own bars, and what others see.
func picture(seat: int) -> Dictionary:
	var m := enlist(seat)
	return {"energy":m.energy,"gcd":m.gcd,"swing":m.swing,"cracks":m.cracks,"shell":m.shell,"riposte":m.riposte,"tonics":m.tonics,"thirst":m.thirst,
		"parry":m.parry,"fading":m.fading,"lasting":m.lasting,"auras":auras(seat),"blood":m.blood,"power":m.power,"left":m.left,"war":fighting(seat),
		"casting":[m.casting.key,m.casting.left,m.casting.time] if m.casting else [],"body":party.arenas[seat].c.trade.stance(party.arenas[seat].c),"reach":party.arenas[seat].reach_}
