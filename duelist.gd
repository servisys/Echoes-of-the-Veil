extends "res://husk.gd"

# Enemies of the slow fight, see duel.gd. They wear the figures of the common
# enemies but keep another time: a light blow now and then that cannot be
# avoided, and a heavy one, announced for two or three seconds. A heavy blow is
# either on the ground, to be left, or a chant, to be broken.
enum {GROUND,CHANT}
# Shapes of a blow on the ground.
enum {AROUND,UNDER,RING,FAN}
# caption, kind, shape, reach, hollow, seconds of warning, wound, life given back
const BOOK := {
	"falciata":["Falciata",GROUND,FAN,3.8,0.,1.9,26,0],
	"lamento":["Lamento",GROUND,UNDER,2.4,0.,2.,24,0],
	"ricuce":["Canto che ricuce",CHANT,AROUND,0.,0.,2.8,0,120],
	"fossa":["Fossa",GROUND,UNDER,2.6,0.,1.8,30,0],
	"smossa":["Terra smossa",GROUND,RING,7.,2.5,2.3,28,0],
	"sepolcro":["Nome sepolto",CHANT,AROUND,0.,0.,3.,38,0],
	"fendente":["Fendente",GROUND,FAN,5.,0.,1.8,30,0],
	"rintocco":["Rintocco",CHANT,AROUND,0.,0.,2.7,36,0],
	"onda":["Onda di bronzo",GROUND,RING,8.,2.8,2.2,32,0],
	"cratere":["Cratere",GROUND,AROUND,4.6,0.,2.,34,0],
	"giuramento":["Giuramento",CHANT,AROUND,0.,0.,3.4,0,260]
}
# title, role of the figure, life, light wound, seconds between light wounds,
# distance kept, seconds between heavy blows, the heavy blows in their order
const FOLK := {
	"svuotato":["Svuotato",HUSK,500,10,2.3,1.9,6.,["falciata"]],
	"prefica":["Prefica che ricuce",MOURNER,320,9,2.8,7.5,4.2,["lamento","lamento"]],
	"becchino":["Il Becchino",DIGGER,1000,14,2.8,2.7,5.2,["fossa","sepolcro","smossa"]],
	"giurato":["Ser Brando, il Giurato",CAPTAIN,2300,16,2.8,2.8,4.6,["fendente","rintocco","onda","cratere","rintocco"]]
}
# Below this share of life the last one swears again, and then hurries.
const OATH := .6
const HURRY := .3
const SWING := .4
const LANDING := .27
# How long a chant that has been broken leaves its singer open.
const OPEN := 2.6
var folk := ""
var plan := []
var pack := 0
var move := []
var cracks := 0
var fading := 0.
# Time before the next light blow, and the light blow on its way.
var beat := 1.2
var swing := 0.
var light := false
var step_ := 0
var sworn := false
var strong := false
var hurried := false

func _init(land,id: int,who: String,place: Vector3,seed_value: int,company: int):
	plan = FOLK[who]
	super(land,id,plan[1],place,seed_value)
	folk = who
	pack = company
	title = plan[0]
	vital = plan[2]
	strong = who in ["becchino","giurato"]
	leash = 30.
	wait = plan[6]*.6

func singing() -> bool:
	return wind>0. and not move.is_empty() and move[1]==CHANT

func heavy() -> bool:
	return wind>0. and not move.is_empty() and move[1]==GROUND

# Only a blow on the ground can be left. A chant reaches everywhere.
func contains(point: Vector3) -> bool:
	return heavy() and super.contains(point)

func perfect_window(point: Vector3) -> bool:
	return root<=0. and wind>0. and wind<=.42 and contains(point)

func cue() -> String:
	if singing():
		return move[0]+" • Interrompi"
	if inner>0.:
		return move[0]+" • Entra al centro"
	return move[0]+(" • Passa alle spalle" if fan else " • Esci dal cerchio")

# A heavy blow of the strong ones does not stop for a push. A chant always does.
func stagger():
	if heavy() and strong:
		return
	var broken := singing()
	wind = 0.
	swing = 0.
	actor.look.casting = -1.
	warning.hide()
	root = maxf(root,.45)
	if broken:
		wait = maxf(wait,plan[6]*.7)

func open_up():
	stagger()
	root = maxf(root,OPEN)

func begin(id: String,target: Vector3):
	move = BOOK[id]
	fan = move[2]==FAN
	radius = maxf(.1,move[3])
	inner = move[4]
	duration = move[5]*(.82 if hurried else 1.)
	harm = move[6]
	wind = duration
	swing = 0.
	center = target if move[2]==UNDER else actor.position
	cut = Vector2(target.x-actor.position.x,target.z-actor.position.z).normalized()
	if cut==Vector2.ZERO:
		cut = Vector2.RIGHT
	paint.set_shader_parameter("pattern",5 if fan else (2 if inner>0. else (1 if move[2]==UNDER else 0)))
	paint.set_shader_parameter("axis",cut)
	paint.set_shader_parameter("threshold",edge)
	paint.set_shader_parameter("hollow",inner/radius)
	paint.set_shader_parameter("progress",0.)
	paint.set_shader_parameter("perfect",false)
	paint.set_shader_parameter("frozen",false)
	warning.position = center+Vector3.UP*.075
	warning.scale = Vector3(radius,1.,radius)
	warning.visible = move[1]==GROUND



# Which heavy blow comes now. The mourner heals whoever needs it.
func choose(g) -> String:
	var share: float = float(g.remaining[key])/vital
	if folk=="prefica" and wounded(g):
		return "ricuce"
	if folk=="giurato":
		if share<OATH and not sworn:
			sworn = true
			return "giuramento"
		hurried = share<HURRY
	step_ += 1
	return plan[7][(step_-1)%plan[7].size()]

# Whether the next heavy blow also reaches who stays far away.
func afar() -> bool:
	var next: Array = BOOK[plan[7][step_%plan[7].size()]]
	return next[1]==CHANT or next[2]==UNDER

# The companion, or herself, who has lost most.
func wounded(g):
	var found = null
	var least := .82
	for foe in g.foes.values():
		if foe.get("pack")!=pack or not g.remaining.has(foe.key):
			continue
		var share: float = float(g.remaining[foe.key])/foe.vital
		if share<least:
			least = share
			found = foe
	return found

func mend(g,foe,amount: int):
	g.remaining[foe.key] = mini(foe.vital,g.remaining[foe.key]+amount)
	g.impact.sparks(g.land,foe.actor.position+Vector3.UP,Color("8dffb0"))
	g.duel.mended(foe,amount)

# True on the frame a blow lands on the player.
func tick(g,dt: float) -> bool:
	# The squire of a healer draws them. The hero is only seen, then.
	var aim: Vector3 = g.duel.prey(g)
	var gap: float = actor.position.distance_to(aim)
	var sight: float = actor.position.distance_to(g.hero.position)
	actor.visible = sight<46.
	actor.threatened = alert
	light = false
	fading = maxf(0.,fading-dt)
	if fading<=0.:
		cracks = 0
	if root>0.:
		var paused := minf(root,dt)
		root -= paused
		dt -= paused
		paint.set_shader_parameter("frozen",root>0.)
		if dt<=0.:
			actor.look.follow(actor,paused,0.,0.,0.,0.,0.)
			actor.recoil = maxf(0.,actor.recoil-paused)
			return false
	if wind>0.:
		return windup(g,dt)
	if swing>0.:
		var had := swing
		swing = maxf(0.,swing-dt)
		actor.pose(dt,0.,swing,0.,0.)
		if had>LANDING and swing<=LANDING and gap<=plan[5]+1.3:
			harm = plan[3]
			if g.duel.guarded():
				g.duel.mate.wound(g,harm)
				return false
			light = true
			return true
		return false
	if not alert:
		# Whoever sees the hero calls the whole pack.
		if sight<8.5:
			g.duel.rouse(g,pack)
	elif actor.position.distance_to(post)>leash or sight>26.:
		g.duel.forget(g,pack)
	var before := actor.position
	var goal := actor.position
	var speed: float = SPEED[kind]*(1.35 if gap>5. else 1.)
	if alert:
		if g.duel.far(g) and gap>plan[5]+1.:
			# Whoever fights from afar must not be able to run in circles for ever.
			speed = maxf(speed,4.7)
		face(aim,dt)
		wait -= dt
		beat -= dt
		if gap>plan[5]:
			goal = aim
		elif folk=="prefica" and gap<4.:
			goal = actor.position+aim.direction_to(actor.position)*3.
		if (gap<=plan[5]+.6 or gap<=15. and g.duel.far(g) and afar()) and wait<=0. and g.duel.turn(g,self):
			var next := choose(g)
			# Every other pit opens under the hero, squire or not.
			begin(next,g.hero.position if BOOK[next][2]==UNDER and step_%2==1 else aim)
			return false
		if gap<=plan[5]+.4 and beat<=0.:
			beat = plan[4]
			actor.hand = -actor.hand if actor.hand else 1
			if folk=="prefica":
				# A cold breath from afar: it never misses, so it is light.
				light = true
				harm = plan[3]
				g.duel.breath(g,actor.position)
				return true
			swing = SWING
			return false
	else:
		idle += dt
		goal = post+Vector3(sin(idle*.31),0,cos(idle*.23))*1.3
		speed = .8 if actor.position.distance_to(post)<4. else 4.
	var stride := (goal-actor.position).slide(Vector3.UP)
	if stride.length()>.08:
		actor.position = g.land.walkable(actor.position,actor.position+stride.limit_length(speed*dt))
		if not alert:
			face(goal,dt*.5)
	for foe in g.foes.values():
		if foe==self or not foe.actor.visible:
			continue
		var away: Vector3 = (actor.position-foe.actor.position).slide(Vector3.UP)
		if away.length()<1.7 and away.length()>.001:
			actor.position = g.land.walkable(actor.position,actor.position+away.normalized()*dt*1.6)
	if actor.visible:
		actor.pose(dt,before.distance_to(actor.position),0.,0.,0.)
	return false

func windup(g,dt: float) -> bool:
	wind = maxf(0.,wind-dt)
	var progress := 1.-wind/duration
	actor.look.sweeping = fan
	actor.look.casting = progress if wind>0. else -1.
	paint.set_shader_parameter("progress",progress)
	paint.set_shader_parameter("perfect",wind>0. and wind<=.42)
	actor.pose(dt,0.,0.,0.,0.)
	if wind>0.:
		return false
	wait = plan[6]*(.6 if hurried else 1.)
	beat = maxf(beat,.9)
	if move[1]==CHANT:
		g.impact.sparks(g.land,actor.position+Vector3.UP,Color("ffd070"))
		if move[7]:
			var whom = wounded(g) if folk=="prefica" else self
			mend(g,whom if whom else self,move[7])
		if move[6] and g.duel.guarded():
			g.duel.mate.wound(g,move[6])
		return move[6]>0
	Omen.strike(g.land,warning)
	warning.hide()
	if g.duel.guarded() and super.contains(g.duel.mate.body.position):
		g.duel.mate.wound(g,move[6])
	return super.contains(g.hero.position)
