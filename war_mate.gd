extends "res://raid_mate.gd"

# A companion of the tactical combat, moved by the game. Each has a duty: the
# tank takes the enemies on himself, the healer looks after whoever is worse
# off and spares her mana, the others strike, break what they can and step out
# of the marked ground. They think a few times a second and answer late, so
# they are a help and not the player. The orders come from war.gd.
const Rules = preload("res://war_rules.gd")
const Tactics_ = preload("res://tactics.gd")
const THINK := .3
const BESIDE := [Vector3(-2.5,0,.7),Vector3(2.5,0,-1.)]
const FOLLOW := [Vector3(-1.7,0,1.3),Vector3(1.7,0,1.3)]
# Force of a blow in that of the hero, by role.
const FORCE := [.34,.16,.72]
const MANA := 100.
const PRAYER := [16.,9.]
const GREAT := [36.,16.]
var mana := MANA
var walking := false
var bite := 0.
var think := 0.
var prey = null
var call_rest := 2.
var guard_rest := 8.
var guarding := 0.
var praying := {}
var seen_song := 0.
var willing := true
var flee := Vector3.INF
var late := 0.

func _init(g,who: String,place: Vector3,index: int):
	super(g,who,place,index)
	cut_rest = 2.

func up() -> bool:
	return life>0. and is_instance_valid(body)

func who_() -> int:
	return slot+1

func wound(g,amount: int):
	if not up():
		return
	var hit: float = amount*card[3]*(.5 if guarding>0. else 1.)
	var held := minf(hit,shell)
	shell -= held
	life -= hit-held
	hurt = 1.
	body.recoil = .25
	if praying and randf()<.35:
		praying.left += .3
	if life>0.:
		return
	life = 0.
	strike = 0.
	praying = {}
	body.look.casting = -1.
	body.look.play("Death",.12,0.)
	Foley.at(g.land,body.position,"man_dying" if card[8]==0 else "woman_dying",-3.)
	g.say("%s è a terra • Si rialza a fine scontro"%name_)

# A step with the walls of wherever they are.
func stride(g,to: Vector3,stop: float,dt: float,speed:=5.9) -> bool:
	var line: Vector3 = (to-body.position).slide(Vector3.UP)
	if line.length()<=stop:
		return false
	var before := body.position
	var step := line.normalized()*minf(speed*dt,line.length()-stop*.5)
	var a = g.craft
	var after: Vector3 = a.stride(before,step)
	if after.distance_to(before)<step.length()*.35:
		after = a.stride(before,step.rotated(Vector3.UP,1.25 if slot%2 else -1.25))
	body.position = Vector3(after.x,ground(g,after),after.z)
	turn(line,dt)
	return true

func ground(g,p: Vector3) -> float:
	return g.land.terra.at(p.x,p.z) if g.land.terra.within(p) or g.land.abroad(p) else (p.y if absf(p.y-g.hero.position.y)<1.5 else g.hero.position.y)

func tick(g,dt: float):
	hurt = maxf(0.,hurt-dt*1.6)
	var d = g.duel
	if down():
		body.look.player.advance(dt)
		if not d.fighting and d.calm>2.:
			rise(g,40.)
		return
	wait -= dt
	strike = maxf(0.,strike-dt)
	grace_ = maxf(0.,grace_-dt)
	cut_rest = maxf(0.,cut_rest-dt)
	call_rest = maxf(0.,call_rest-dt)
	guard_rest = maxf(0.,guard_rest-dt)
	guarding = maxf(0.,guarding-dt)
	shell = maxf(0.,shell-dt*1.5)
	mana = minf(MANA,mana+dt*(2.2 if d.fighting else 12.))
	if cursed>0.:
		cursed -= dt
		bite -= dt
		if bite<=0.:
			bite = 2.
			life = maxf(1.,life-4.)
	if not d.fighting:
		life = minf(FULL,life+dt*9.)
		praying = {}
	if body.position.distance_to(g.hero.position)>26. or absf(body.position.y-g.hero.position.y)>7.:
		body.position = g.craft.stride(g.hero.position,FOLLOW[slot%2].rotated(Vector3.UP,g.hero.rotation.y))
		body.position.y = ground(g,body.position)
	var before := body.position
	if prey and not is_instance_valid(prey.actor):
		prey = null
	think -= dt
	if think<=0.:
		think = THINK
		choose(g)
		flee = away(g)
	var moving := false
	if praying:
		pray_on(g,dt)
	elif flee!=Vector3.INF:
		moving = stride(g,flee,.3,dt)
	else:
		moving = walk(g,dt)
	if not moving and not praying:
		act_(g,dt)
	body.threatened = d.fighting
	body.pose(dt,before.distance_to(body.position),strike,0.,0.)

# Out of what is marked on the ground, a moment later than a good player.
func away(g) -> Vector3:
	var Guide = preload("res://combat_guide.gd")
	var all: Array = Guide.threats(g)
	if not Guide.struck(all,body.position):
		late = 0.
		return Vector3.INF
	late += THINK
	if late<.5+.15*slot:
		return Vector3.INF
	for ring in [1.4,2.6,4.,5.5]:
		for i in 10:
			var p: Vector3 = body.position+Vector3.FORWARD.rotated(Vector3.UP,i*TAU/10.)*ring
			if not Guide.struck(all,p) and g.craft.stride(body.position,p-body.position).distance_to(p)<.6:
				return p
	return Vector3.INF

# ------------------------------------------------------------ whom, and where

func choose(g):
	var d = g.duel
	prey = null
	if not d.fighting:
		return
	var list: Array = g.foes.values().filter(func(f): return d.engaged(g,f) and g.battle_bar.valid(f) and Rules.held(f,"trasformato")<=0.)
	if list.is_empty() or d.order_=="segui":
		return
	if d.order_=="concentra" and g.foes.has(d.focus):
		prey = g.foes[d.focus]
		return
	var mine = g.battle_bar.current()
	if d.order_=="difendi":
		# Whoever is on the hero comes first.
		for f in list:
			if Rules.quarry(g,f)==0:
				prey = f
				break
	if role==TANK and not prey:
		var least := INF
		for f in list:
			if Rules.quarry(g,f)!=who_():
				var gap: float = f.actor.position.distance_to(body.position)
				if gap<least:
					least = gap
					prey = f
	if not prey:
		prey = mine if mine in list else list[0]

func walk(g,dt: float) -> bool:
	var d = g.duel
	var home: Vector3 = g.hero.position+FOLLOW[slot%2].rotated(Vector3.UP,g.hero.rotation.y)
	if d.order_=="tieni":
		home = d.post_+FOLLOW[slot%2]*.6
		if not prey or prey.actor.position.distance_to(d.post_)>card[4]+6.:
			return stride(g,home,.6,dt)
	if not prey:
		return stride(g,home,.7 if d.fighting else 1.2,dt)
	var at: Vector3 = prey.actor.position
	var gap: float = body.position.distance_to(at)
	if role==TANK:
		return stride(g,at,clampf(1.6*prey.actor.scale.x,1.7,2.6),dt)
	if d.neat(g) and gap<=card[4] and d.sight(g,body.position,at):
		# In the ordered fight a companion stands at the side of the hero, in the
		# picture, and stays there until the fight has moved on.
		var front: Vector3 = (at-g.hero.position).slide(Vector3.UP)
		var side_: Vector3 = g.hero.position+BESIDE[slot%2].rotated(Vector3.UP,atan2(-front.x,-front.z))
		var off: float = side_.distance_to(body.position)
		if off>2.6: walking = true
		if off<.5: walking = false
		return walking and stride(g,side_,.4,dt)
	if gap>card[4] or not d.sight(g,body.position,at):
		return stride(g,at,card[4]*.8,dt)
	if role==HEALER and body.position.distance_to(g.hero.position)>15.:
		return stride(g,g.hero.position,12.,dt)
	return false

# ------------------------------------------------------------- what they do

func act_(g,dt: float):
	var d = g.duel
	if prey and is_instance_valid(prey.actor):
		turn((prey.actor.position-body.position).slide(Vector3.UP),dt)
	if not d.fighting:
		return
	if role==HEALER and tend(g):
		return
	if not prey or not is_instance_valid(prey.actor):
		return
	if role==TANK:
		keep(g)
	elif role==STRIKER:
		silence_(g,dt)
	if wait>0. or body.position.distance_to(prey.actor.position)>card[4]+(1.6 if role==TANK else 3.):
		return
	wait = card[5]
	if role==TANK:
		strike = .4
		body.hand = -body.hand if body.hand else 1
	else:
		cast(g,prey.actor.position+Vector3.UP*1.3,.4)
	hit(g,prey,FORCE[role])
	if role==TANK:
		# His blows are heard by all those around.
		for f in g.foes.values():
			if f!=prey and d.engaged(g,f) and f.actor.position.distance_to(body.position)<5.:
				Rules.anger(g,f,who_(),6.)

func hit(g,f,part: float):
	var d = g.duel
	d.crediting = who_()
	g.arts.hit(g,f.key,g.arts.force(g)*part,0.,true,"ferro")
	d.crediting = 0

# The tank calls whoever looks at somebody else, and braces for the worst.
func keep(g):
	var d = g.duel
	if call_rest<=0.:
		for f in g.foes.values():
			var whom: int = Rules.quarry(g,f)
			if d.engaged(g,f) and whom!=who_() and f.actor.position.distance_to(body.position)<11. and not (whom==0 and d.role(g).role=="Tank"):
				Rules.provoke(g,f,who_())
				call_rest = 8.
				d.hud.float_text(body,"Provoca",Color("7fb0ff"))
				break
	if guard_rest<=0.:
		for f in g.foes.values():
			if f.weave and f.on==who_() and f.wind>0. and f.wind<1.2 and f.plan_[Rules.HURT]>=1.2 or life<35.:
				guarding = 4.
				guard_rest = 24.
				d.hud.float_text(body,"In guardia",Color("7fb0ff"))
				break

# Two times in three they notice a spell that can be broken.
func silence_(g,dt: float):
	if cut_rest>0.:
		return
	var d = g.duel
	var song = null
	for f in g.foes.values():
		if d.engaged(g,f) and f.singing() and not f.firm and f.get("calling")!=true and f.actor.position.distance_to(body.position)<16.:
			song = f
			break
	if not song:
		seen_song = 0.
		return
	if seen_song==0.:
		willing = randf()<.66
	seen_song += dt
	# The player comes first, if they can.
	if willing and seen_song>(1.5 if g.parry_wait<=0. else .8):
		seen_song = 0.
		cut_rest = 18.
		d.cut(g,song)
		d.hud.float_text(body,"Interrompe",Color("ffe09c"))

# Whoever is worse off: 0 the hero, one and more the companions.
func worst(g) -> Array:
	var who := 0
	var least := float(g.health)
	for m in g.duel.band():
		if m.up() and m.life<least:
			least = m.life
			who = m.who_()
	return [who,least]

func tend(g) -> bool:
	var d = g.duel
	if wait>0.:
		return true
	# A curse first, when nobody is about to fall.
	var state := worst(g)
	if state[1]>45. and mana>=8. and call_rest<=0.:
		var ill := -1
		if d.woes.keys().any(func(w): return Rules.WOES[w][3]):
			ill = 0
		for m in d.band():
			if m.cursed>0.:
				ill = m.who_()
		if ill>=0:
			call_rest = 8.
			wait = 1.5
			mana -= 8.
			if ill:
				d.band()[ill-1].cursed = 0.
			else:
				for w in d.woes.keys():
					if Rules.WOES[w][3]:
						d.woes.erase(w)
						break
			d.hud.float_text(g.hero if ill==0 else d.band()[ill-1].body,"Purificato",Color("a8f0e8"))
			return true
	if state[1]<46. and grace_<=0. and mana>=GREAT[1]:
		praying = {"who":state[0],"left":1.4,"time":1.4,"n":GREAT[0],"cost":GREAT[1]}
		grace_ = 9.
	elif state[1]<82. and mana>=PRAYER[1]:
		praying = {"who":state[0],"left":1.7,"time":1.7,"n":PRAYER[0],"cost":PRAYER[1]}
	else:
		return false
	body.look.play("Cast",.1,3.)
	return true

func pray_on(g,dt: float):
	praying.left -= dt
	body.look.action = .3
	if praying.left>0.:
		return
	var p := praying
	praying = {}
	wait = .3
	if not Rules.standing(g,p.who):
		return
	mana -= p.cost
	cast(g,Rules.spot(g,p.who)+Vector3.UP*1.2,.4)
	if p.who==0:
		g.heal(int(p.n))
		g.duel.hud.float_text(g.hero,"+%d"%int(p.n),Color("8dffb0"))
	else:
		g.duel.band()[p.who-1].heal(g,p.n)
		g.duel.hud.float_text(g.duel.band()[p.who-1].body,"+%d"%int(p.n),Color("8dffb0"))
	Rules.care(g,who_(),p.n)
