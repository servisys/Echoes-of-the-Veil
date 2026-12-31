extends "res://duel_mate.gd"

# A companion of the raid, moved by the game. Each has one duty: the tank keeps
# the Founder on himself, the healer looks after whoever is worse off, the
# others strike and run to the slag. They leave the marked ground, but a moment
# later than a good player would, so they do get hurt.
const Kin = preload("res://kin.gd")
const Visage = preload("res://visage.gd")
# Seconds a curse still lasts, see war.gd.
var cursed := 0.
enum {TANK,HEALER,STRIKER}
const ROLES := ["Tank","Healer","Attaccante"]
const TINTS := ["7fb0ff","8dffb0","ffb45e"]
# name, role, trade (its number in calling.gd), what is left of a wound,
# distance kept, seconds between two blows, strength of a blow, colour, woman,
# hair colour
const CAST := {
	"oreste":["Oreste",TANK,0,.52,2.8,1.6,19.,"ffd9a0",0,0],
	"ilde":["Ilde",HEALER,4,.9,10.,1.7,0.,"ffe08a",1,2],
	"nerio":["Nerio",STRIKER,3,.95,10.5,1.5,33.,"a8f07a",0,1],
	"ambra":["Ambra",STRIKER,1,1.,11.5,2.1,46.,"7fc4ff",1,3]
}
# What the healer gives back with each prayer, and with the great one.
const MEND := 11.
const GRACE := 38.
const GRACE_REST := 11.
const RAISE := 5.
const RAISE_REST := 40.
const BREAK_REST := 45.
# How long before they notice a mark on the ground.
const NOTICE := .7
var id := ""
var role := STRIKER
var card := []
var slot := 0
var grace_ := 0.
var raise := 0.
var raise_rest := 0.
var cut_rest := 12.
var shell := 0.
var goal := Vector3.INF
var look_in := 0.
var hall

func _init(g,who: String,place: Vector3,index: int):
	super(g)
	id = who
	slot = index
	card = CAST[who]
	name_ = card[0]
	role = card[1]
	body.position = place
	var trade: int = card[2]
	body.look.dress([2 if trade in [1,4] else 1,1,0,-1,-1,-1,trade])
	var list := Visage.plain()
	list[Visage.SEX] = card[8]
	list[Visage.DYE] = card[9]
	list[Visage.HAIR] = 7 if card[8] else 2
	Kin.wear(body.look,0,false,Calling.hat(trade),list)
	Calling.wear(body.look,trade,false,false)
	wait = .5+.3*index

func down() -> bool:
	return life<=0.

func heal(_g,amount: float):
	if up():
		life = minf(FULL,life+amount)

func wound(g,amount: int):
	if not up():
		return
	var hit: float = amount*card[3]
	var held := minf(hit,shell)
	shell -= held
	life -= hit-held
	hurt = 1.
	body.recoil = .25
	if life>0.:
		return
	life = 0.
	strike = 0.
	raise = 0.
	body.look.casting = -1.
	body.look.play("Death",.12,0.)
	Foley.at(g.land,body.position,"man_dying" if card[8]==0 else "woman_dying",-3.)
	g.say("%s è a terra%s"%[name_," • Ora Ferrante cerca te" if role==TANK else " • Avvicinati per rialzare"])

func rise(g,amount: float):
	life = amount
	wait = 1.
	body.look.play("Idle",.3)
	g.arts.light(body,Vector3.UP*2.1,Vector2(1.7,4.4),Color("ffe08a"),true,1.2)
	Foley.at(g.land,body.position,"echo",-6.,1.3)

# Somewhere to stand when there is nothing to run from.
func station(g) -> Vector3:
	var boss = hall.boss
	if boss==null:
		return g.hero.position+Vector3([-1.7,1.7,-3.][slot%3],0,1.6+.9*(slot%2)).rotated(Vector3.UP,g.hero.rotation.y)
	var at: Vector3 = boss.actor.position
	var mine: Vector3 = (body.position-at).slide(Vector3.UP)
	if role==TANK:
		return at+mine.normalized()*card[4]
	# Behind him: his hammer falls on whoever stands in front.
	var back: Vector3 = boss.actor.basis.z.slide(Vector3.UP).normalized()
	var place: Vector3 = at+back.rotated(Vector3.UP,[-.75,.8,.1][slot%3])*card[4]*.8
	return hall.C+(place-hall.C).limit_length(13.2)

func reachable(g,point: Vector3) -> bool:
	return g.land.walkable(point,point).distance_to(point)<.05

# The nearest ground nobody is about to strike.
func shelter(g) -> Vector3:
	var best := INF
	var found := body.position
	for i in 12:
		var way := Vector3.FORWARD.rotated(Vector3.UP,i*TAU/12.)
		for j in range(1,14):
			var gap := j*.9
			if gap>=best:
				break
			var point := body.position+way*gap
			if not reachable(g,point):
				break
			if not hall.unsafe(point):
				best = gap
				found = point+way*.35
				break
	return found

func move_to(g,dt: float,to: Vector3,stop: float) -> bool:
	var line: Vector3 = (to-body.position).slide(Vector3.UP)
	if line.length()<=stop:
		return false
	var before := body.position
	var step := line.normalized()*minf(5.6*dt,line.length()-stop*.5)
	var after: Vector3 = g.land.walkable(before,before+step)
	if after.distance_to(before)<step.length()*.35:
		# Around whatever stands in the way.
		after = g.land.walkable(before,before+step.rotated(Vector3.UP,1.25 if slot%2 else -1.25))
	body.position = after
	turn(line,dt)
	return true

func turn(line: Vector3,dt: float):
	if line.length()>.1:
		body.rotation.y = rotate_toward(body.rotation.y,atan2(-line.x,-line.z),dt*10.)

func tick(g,dt: float):
	hurt = maxf(0.,hurt-dt*1.6)
	if down():
		body.look.player.advance(dt)
		return
	wait -= dt
	strike = maxf(0.,strike-dt)
	grace_ = maxf(0.,grace_-dt)
	raise_rest = maxf(0.,raise_rest-dt)
	cut_rest = maxf(0.,cut_rest-dt)
	shell = maxf(0.,shell-dt*2.)
	var before := body.position
	if hall.step!=hall.FIGHT:
		life = minf(FULL,life+dt*20.)
	look_in -= dt
	if look_in<=0.:
		look_in = .22
		goal = hall.haven(self) if hall.boss and hall.boss.ringing() and hall.standing else Vector3.INF
		if goal==Vector3.INF and hall.danger(body.position,NOTICE+.12*slot):
			goal = shelter(g)
	var moving := false
	if goal!=Vector3.INF:
		moving = move_to(g,dt,goal,.3)
	elif raise<=0.:
		moving = move_to(g,dt,station(g),.5 if role==TANK else 2.2)
	if not moving:
		act(g,dt)
	elif raise>0.:
		raise = 0.
	body.threatened = hall.step==hall.FIGHT
	body.pose(dt,before.distance_to(body.position),strike,0.,0.)

func act(g,dt: float):
	var target = hall.quarry(self)
	if target:
		turn((target.actor.position-body.position).slide(Vector3.UP),dt)
	if hall.step!=hall.FIGHT:
		return
	if role==HEALER and pray(g,dt):
		return
	if target==null or wait>0.:
		return
	if body.position.distance_to(target.actor.position)>card[4]+(2.2 if role==TANK else 7.):
		return
	wait = card[5]
	if role==HEALER:
		return
	if role==TANK:
		strike = .4
		body.hand = -body.hand if body.hand else 1
		Foley.at(g.land,target.actor.position,"blow_metal",-11.)
	else:
		cast(g,target.actor.position+Vector3.UP*1.5,.45)
	hall.chip(g,target,int(card[6]*(1.5 if target.root>.15 else 1.)))

# A light that leaves the hand and arrives.
func cast(g,to: Vector3,size: float):
	body.look.play("Cast",.08,3.)
	body.look.action = .4
	var wisp: Node3D = g.arts.wisp(g,body.position+Vector3.UP*1.4,Color(card[7]),size)
	var tween := wisp.create_tween()
	tween.tween_property(wisp,"position",to,.22)
	tween.tween_callback(wisp.queue_free)

# True while the healer has something better to do than waiting.
func pray(g,dt: float) -> bool:
	var fallen = hall.fallen()
	if raise>0.:
		raise -= dt
		if fallen==null:
			raise = 0.
		elif raise<=0.:
			raise_rest = RAISE_REST
			fallen.rise(g,50.)
			g.say("%s ha rialzato %s"%[name_,fallen.name_])
		return true
	if fallen and raise_rest<=0. and hall.lowest(g)>55.:
		raise = RAISE
		body.look.play("Cast",.1,3.)
		g.arts.light(fallen.body,Vector3.UP*2.1,Vector2(1.4,4.),Color("ffe08a"),true,RAISE)
		return true
	if wait>0.:
		return true
	wait = card[5]
	var who = hall.weakest(g)
	var left: float = float(g.health) if who==null else who.life
	if left>96.:
		return false
	var amount := MEND
	if left<48. and grace_<=0.:
		amount = GRACE
		grace_ = GRACE_REST
	cast(g,hall.spot(g,who)+Vector3.UP*1.2,.4)
	if who==null:
		g.heal(int(amount))
		g.duel.hud.float_text(g.hero,"+%d"%int(amount),Color("8dffb0"))
	else:
		# The life of the others is in their own bars.
		who.heal(g,amount)
	return true
