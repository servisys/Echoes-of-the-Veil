extends RefCounted

# A member who does what the screen advises, on the host alone: steps out of
# the ground that burns, breaks the chants, opens cracks and bursts them. It
# walks with the same inputs as a person, so spells break under its feet.
const Party = preload("res://party.gd")
const DT := 1./30

static func member(p,seat: int):
	p.players[seat] = {"pos":p.Valley.MIRA,"hp":100,"job":-1,"wins":0,"relic":false,"oath":false,"ready":false,"echo":0.,"strike":0.,"dash":0.,"rush":0.,"jump":0.,"roll":0.,"run":false,"face":Vector3.FORWARD,"sigil":0,"ferry":false,"origin":0}
	p.inputs[seat] = {"dir":Vector3.ZERO,"ttl":0.}
	p.learn(seat,str(seat))

# Fresh against a fresh Sentinel, whatever happened before.
static func ready(p,seats: Array):
	p.fight.threat.clear()
	p.fight.ranks.clear()
	p.respawn = 0.
	p.boss = p.fullness()
	p.fight.rest_()
	p.fight.home()
	p.patience = p.Arena.PATIENCE
	for seat in seats:
		p.fight.men.erase(seat)
		p.players[seat].merge({"hp":100,"echo":0.,"strike":0.,"dash":0.,"rush":0.,"jump":0.,"roll":0.,"pos":p.SENTINEL+Vector3(seat*1.5-3.,0,8)},true)
		p.arenas[seat].c.clear()

static func play(p,seat: int,used:={},wise:=true,wishes:=[]):
	var f = p.fight
	var foe = f.foe
	var me: Dictionary = p.players[seat]
	var m = f.enlist(seat)
	var way: Vector3 = (me.pos-foe.at).slide(Vector3.UP)
	var out := way.normalized() if way.length()>.1 else Vector3.BACK
	var dir := Vector3.ZERO
	# A person needs a moment to see the ground burn.
	if wise and foe.contains(me.pos) and foe.duration-foe.wind>.45:
		match foe.page()[2]:
			foe.UNDER:
				for spot in foe.spots:
					if spot.distance_to(me.pos)<=foe.radius:
						dir = (me.pos-spot).slide(Vector3.UP).normalized() if spot.distance_to(me.pos)>.1 else out.cross(Vector3.UP)
			foe.RING: dir = -out
			foe.FAN: dir = -out if way.length()>1.5 else -Vector3(foe.cut.x,0,foe.cut.y)
			_: dir = out
		if foe.wind<.5:
			p.apply(seat,KEY_L)
	elif way.length()>f.reach(seat)*.85:
		dir = -out
	p.inputs[seat] = {"dir":dir,"ttl":1.}
	if not wise:
		p.apply(seat,[KEY_J,KEY_K,KEY_5,KEY_6][randi()%4])
		return
	if foe.singing() and foe.duration-foe.wind>.5:
		p.apply(seat,KEY_V)
	if me.hp<50:
		p.apply(seat,KEY_H)
	if m.gcd>0. or me.strike>0. or m.early or dir:
		return
	for key in wishes.duplicate():
		var had: int = me.get("cast",0)
		p.apply(seat,key)
		if me.get("cast",0)!=had:
			wishes.erase(key)
			return
	var n: int = p.arenas[seat].c.advise()
	if n>=0:
		var before: int = me.get("cast",0)
		p.apply(seat,p.Arena.KEYS[n])
		if me.get("cast",0)!=before:
			used[n] = true
			return
	p.apply(seat,KEY_K if m.cracks==3 and me.echo<=0. else KEY_J)

# Seconds until the Sentinel falls, or "most" if it does not.
static func fight(p,seats: Array,most: float,used:={},wise:=true) -> float:
	ready(p,seats)
	var time := 0.
	while time<most and p.boss>0:
		for seat in seats:
			play(p,seat,used,wise)
		p.simulate(DT)
		time += DT
	for seat in seats:
		p.inputs[seat] = {"dir":Vector3.ZERO,"ttl":0.}
	return time
