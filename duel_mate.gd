extends RefCounted

# The squire who fights beside the healer in the slow fight. He keeps the
# enemies on himself and does not leave the marked ground, so his life is what
# the healer has to watch. Out of a fight he recovers, even when he has fallen.
const Look = preload("res://champion.gd")
const Calling = preload("res://calling.gd")
const Foley = preload("res://foley.gd")
const NAME := "Oreste"
const FULL := 100.
# He is worn down faster than a hero, or there would be little to heal.
const SOAK := 1.3
const RHYTHM := 1.5
const STRENGTH := .45
var body: Node3D
var life := FULL
var wait := 1.
var strike := 0.
var hurt := 0.
# At the side of the healer. In the open game only while there is a fight.
var here := true

func _init(g):
	body = g.land.body(g.hero.position+Vector3(1.6,0,.6))
	body.look = Look.attach(body,"hero")
	body.look.dress([1,1,0,-1,-1,-1,0])
	Calling.wear(body.look,0,false,false)

func leave():
	if is_instance_valid(body):
		body.queue_free()

func up() -> bool:
	return here and life>0.

func appear(g):
	here = true
	life = maxf(life,60.)
	body.visible = true
	body.position = g.land.walkable(g.hero.position,g.hero.position+Vector3(1.6,0,.6))
	g.heft.release(g.land,body.position,Color("ffe08a"),1.)

func vanish(g):
	if here and body.visible:
		g.heft.release(g.land,body.position,Color("ffe08a"),1.)
	here = false
	body.visible = false

func heal(g,amount: float):
	if not up():
		return
	life = minf(FULL,life+amount)
	g.impact.sparks(g.land,body.position+Vector3.UP,Color("8dffb0"))
	g.duel.hud.float_text(body,"+%d"%int(amount),Color("8dffb0"))

func wound(g,amount: int):
	if not up():
		return
	life -= amount*SOAK
	hurt = 1.
	body.recoil = .25
	Foley.at(g.land,body.position,"blow_body",-8.,1.1)
	if life<=0.:
		life = 0.
		strike = 0.
		body.visible = false
		g.heft.release(g.land,body.position,Color("ff7a4a"),1.4)
		g.say(NAME+" è a terra • Ora i nemici vengono da te")

func tick(g,dt: float):
	hurt = maxf(0.,hurt-dt*1.6)
	if not here:
		life = FULL
		return
	if not g.duel.fighting:
		if not up():
			body.visible = true
			body.position = g.land.walkable(g.hero.position,g.hero.position+Vector3(1.6,0,.6))
			life = 1.
		life = minf(FULL,life+dt*14.)
	if not up():
		return
	wait -= dt
	strike = maxf(0.,strike-dt)
	var prey = g.battle_bar.current()
	if not g.duel.fighting or not prey or not g.duel.engaged(g,prey):
		prey = null
		var gap := 16.
		for foe in g.foes.values():
			if g.duel.engaged(g,foe) and foe.actor.position.distance_to(body.position)<gap:
				prey = foe
				gap = foe.actor.position.distance_to(body.position)
	var goal: Vector3 = g.hero.position+Vector3(1.6,0,.6).rotated(Vector3.UP,g.hero.rotation.y)
	var stop := .5
	if prey:
		goal = prey.actor.position
		stop = clampf(1.6*prey.actor.scale.x,1.6,2.2)
	var line: Vector3 = (goal-body.position).slide(Vector3.UP)
	var before := body.position
	if line.length()>stop:
		body.position = g.land.walkable(before,before+line.normalized()*minf(6.2*dt,line.length()-stop))
	if line.length()>.1:
		body.rotation.y = rotate_toward(body.rotation.y,atan2(-line.x,-line.z),dt*10.)
	if prey and wait<=0. and line.length()<=stop+.4:
		wait = RHYTHM
		strike = .4
		body.hand = -body.hand if body.hand else 1
		g.arts.hit(g,prey.key,g.arts.force(g)*STRENGTH)
	body.pose(dt,before.distance_to(body.position),strike,0.,0.)
