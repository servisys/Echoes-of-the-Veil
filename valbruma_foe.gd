extends "res://branco.gd"

# Enemies of the living lands: habits, each with an answer the player can
# see. They only know what can be seen from where they stand: where the hero
# is, that a weapon is swinging, that a companion fell. Never which key is
# pressed. Decisions are taken a few times a second (THINK), not at every
# frame, and whoever is far and has seen nobody does not think at all.
#
# PREY    prowls between the points of its ground, circles towards the back of
#         the hero, leaves wounded and comes back once.
# BLADE   holds its place, raises a shield when it sees blows arriving and
#         answers if they are wasted on it. Two cracks burst break the shield.
# SINGER   keeps its distance behind a blade, sings; a broken song opens it.
# HEAD    gives heart to who is near it. Alone it hits faster and guards less.
# OFFICER  the officer of the custom house: heavy blow, sentence to interrupt,
#         ring to enter, hammer that stays in the ground, second half.
# ECHO    something of the Veil: blows pass through it until its song breaks
#         or the cracks burst.
# BURIED   waits under the ground, where only a stir is seen. Struck to half
#         it goes down again and comes up behind the hero, where the ground
#         has just moved.
#
# The body is not the habit: each land gives its own ("shape"), and to its
# officer three blows of his own ("home", contrada.gd BLOWS).
enum {PREY,BLADE,SINGER,HEAD,OFFICER,ECHO,BURIED}
const THINK := .3
const SLEEP := 50.
const BODY := {PREY:WOLF,BLADE:TOLL,SINGER:WEEPER,HEAD:CHIEF,OFFICER:CHIEF,ECHO:WEEPER,BURIED:FALLEN}
# Life at the first level, wound, how far it sees.
const PLAN := {PREY:[80,16,17.],BLADE:[125,22,12.],SINGER:[95,20,14.],HEAD:[260,25,13.],OFFICER:[820,30,12.],ECHO:[340,24,13.],BURIED:[120,24,7.5]}
const SHIELD := 2.4
const SHIELD_REST := 5.5
# What a raised shield lets through, and how many blows it forgives.
const HELD := .22
const PATIENCE := 2
const BOND := 12.
const STUCK := 3.2
var breed := 0
var frame := 0
# The land it belongs to, or null in Valbruma.
var home = null
# An officer called by a story brings blows, words and a second half of its
# own (contrada_storie.gd, "boss"); the others have those of their land.
var rules = null
# Under the ground: seconds still to spend there, INF until somebody comes.
var below := 0.
var dived := false
var name_ := ""
var think := 0.
var sees := 12.
# Points of its round.
var ground := []
var leg := 0
var linger := 0.
# Shield.
var cover := 0.
var rested := 0.
var taken := 0
var plate: MeshInstance3D
var reply := false
# A wounded prowler leaves once.
var limped := false
var limp := 0.
# How many companions stand, the last time it looked.
var mates := 0
var alone := false
var hush_ := 0.
# The officer.
var second := false
var page := 0
var swinging_hammer := false
var chained := false
# Seconds for which something of the Veil has a body.
var flesh := 0.
var asked := false
var told := false

func _init(land,id: int,sort: int,place: Vector3,seed_value: int,force: float,called:="",shape:=-1):
	frame = shape if shape>=0 else BODY[sort]
	super(land,id,frame,place,seed_value,force)
	breed = sort
	var plan: Array = PLAN[sort]
	vital = int(plan[0]*force)
	harm = plan[1]
	sees = plan[2]
	notice = sees
	name_ = called if called else ["Lupo della bruma","Lama dei Gabellieri","Voce del pedaggio","Caporale della Dogana","Vidone Lamanera","Strappo","Sepolto"][sort]
	title = name_
	think = fmod(seed_value*.07,THINK)
	song = []
	match sort:
		PREY:
			leash = 30.
		BLADE:
			leash = 34.
			haste = 1.1
			shield()
		SINGER:
			leash = 34.
			song = ["Conta dei debiti",2]
			actor.set_meta("throat","woman")
		HEAD:
			leash = 34.
			song = ["Richiamo alle armi",3]
			actor.scale *= 1.04
			shield(Color("7a3a2a"))
		OFFICER:
			leash = 40.
			song = ["Sentenza di confisca",3]
			actor.scale *= 1.18
			var glow := OmniLight3D.new()
			actor.add_child(glow)
			glow.position = Vector3(0,1.4,-.6)
			glow.light_color = Color("ff7a3a")
			glow.light_energy = 1.6
			glow.omni_range = 4.5
		ECHO:
			leash = 28.
			song = ["Canto senza bocca",2]
			kindled_cold(actor.look)
		BURIED:
			leash = 30.
			haste = 1.2
			hide_below(INF)

func hide_below(time: float):
	below = time
	rising = 0.
	actor.look.position.y = -2.1

static var pale: ShaderMaterial

static func kindled_cold(look):
	if not pale:
		pale = ShaderMaterial.new()
		pale.shader = preload("res://ghost.gdshader")
		pale.set_shader_parameter("tint",Color("6f8cff"))
	for mesh: MeshInstance3D in look.find_children("*","MeshInstance3D",true,false):
		mesh.material_overlay = pale
	look.set_meta("ghost",true)

static var round_: CylinderMesh
static var hides := {}

# A round shield at the side, brought to the front when it is raised.
func shield(tint:=Color("5a4a44")):
	if not round_:
		round_ = CylinderMesh.new()
		round_.top_radius = .46
		round_.bottom_radius = .42
		round_.height = .08
		round_.radial_segments = 14
		round_.rings = 0
	if not hides.has(tint):
		var m := StandardMaterial3D.new()
		m.albedo_color = tint
		m.metallic = .35
		m.roughness = .5
		m.rim_enabled = true
		m.rim = .5
		hides[tint] = m
	plate = MeshInstance3D.new()
	plate.mesh = round_
	plate.material_override = hides[tint]
	plate.set_meta("shown",true)
	actor.add_child(plate)
	lower()

func lower():
	cover = 0.
	taken = 0
	title = name_
	if plate:
		plate.position = Vector3(-.42,1.02,.05)
		plate.rotation = Vector3(0,0,PI*.5)

func raise():
	if not plate or cover>0. or rested>0. or root>0. or wind>0.:
		return
	cover = SHIELD
	taken = 0
	title = name_+" • scudo alzato"
	plate.position = Vector3(-.05,1.2,-.52)
	plate.rotation = Vector3(PI*.5,0,0)
	Foley.at(actor.get_parent(),actor.position,"blow_metal",-9.,.8)

func stagger():
	super.stagger()
	if cover>0.:
		lower()
		rested = SHIELD_REST

# ------------------------------------------------------- what reaches it

# The share of a wound that goes through. "burst" is how many cracks the blow
# made explode.
func ward(g,payload: Dictionary,burst: int) -> float:
	var how: String = payload.get("duel","")
	var part := 1.
	if cover>0. and root<=.15:
		if burst>=2:
			lower()
			rested = SHIELD_REST
			root = maxf(root,2.4)
			g.say("Lo scudo si spezza • Colpisci ora")
			Foley.at(g.land,actor.position,"parry",1.,.7)
			return 1.2
		part *= HELD
		if how!="auto":
			taken += 1
			if taken>=PATIENCE:
				reply = true
	match breed:
		SINGER:
			if guard_of(g):
				part *= .55
		HEAD:
			part *= 1.3 if alone else .8
		OFFICER:
			if root>.15:
				part *= 1.6
			elif burst<2:
				part *= .55
		ECHO:
			if burst>=2:
				flesh = 5.
			if flesh<=0. and root<=.15:
				part *= .25
	if breed!=HEAD and breed!=OFFICER and breed!=PREY and led(g):
		part *= .8
	return part

# A blade that stands between this one and the hero.
func guard_of(g):
	for foe in g.foes.values():
		if foe!=self and foe.get("breed")==BLADE and foe.root<=.15 and foe.actor.position.distance_to(actor.position)<4.5:
			return foe
	return null

func led(g):
	for foe in g.foes.values():
		if foe!=self and foe.get("breed") in [HEAD,OFFICER] and foe.actor.position.distance_to(actor.position)<BOND:
			return true
	return false

func company(g) -> int:
	var n := 0
	for foe in g.foes.values():
		if foe!=self and foe.get("breed")!=null and foe.breed!=PREY and foe.key/100==key/100 and foe.actor.position.distance_to(actor.position)<20.:
			n += 1
	return n

# ------------------------------------------------------------- thinking

func decide(g,gap: float):
	notice = sees*g.viva.cover(g)
	if not alert and gap>2.4 and breed!=PREY and (-actor.global_basis.z).dot(g.hero.position-actor.position)<-.2*gap:
		# Nobody has eyes behind.
		notice *= .5
	match breed:
		PREY:
			if not alert:
				prowl()
			elif not limped and g.remaining[key]<vital*.38:
				limped = true
				limp = 5.5
				turn = false
				wind = 0.
				warning.hide()
				actor.look.casting = -1.
				g.say("Il lupo è ferito • Si allontana, ma tornerà")
			elif g.hero.position.distance_to(actor.position)>1.:
				# Towards the back of the hero, by the shorter side.
				var way: Vector3 = (actor.position-g.hero.position).slide(Vector3.UP)
				var side: float = g.facing.slide(Vector3.UP).signed_angle_to(way,Vector3.UP)
				if absf(side)<2.4:
					spin = signf(side) if side else spin
		BLADE,HEAD:
			if alert and gap<5.2 and (g.strike>.05 or not g.duel.casting.is_empty()):
				# It has seen the arm go up. The shield follows, a moment later.
				raise()
			if breed==HEAD:
				measure(g)
		OFFICER:
			measure(g)
		BURIED:
			if not alert and below<=0. and gap>16.:
				dived = false
				hide_below(INF)
			elif alert and below<=0. and not dived and g.remaining[key]<vital*.5:
				dived = true
				wind = 0.
				warning.hide()
				actor.look.casting = -1.
				hide_below(1.9)
				g.impact.sparks(g.land,actor.position+Vector3.UP*.2,Color("b8a890"))
				g.say(name_+" torna sotto terra • Guarda dove si muove il suolo")
	if not alert and ground:
		prowl()

func measure(g):
	var now := company(g)
	if now<mates and now==0 and alert and not alone:
		alone = true
		hurry = true
		title = name_+" • isolato"
		g.say(name_+" è rimasto solo • Picchia più in fretta, ma si copre meno")
	elif now>0:
		alone = false
		hurry = second
	mates = now

func prowl():
	if ground.is_empty() or alert:
		return
	linger -= THINK
	if actor.position.distance_to(post)<3.4 and linger<=0.:
		leg = (leg+1)%ground.size()
		var p: Vector2 = ground[leg]
		post = terra.on(p.x,p.y)
		linger = 5.+3.*absf(sin(clock))

# ------------------------------------------------------------- its blows

func prepare(target: Vector3):
	if breed==OFFICER:
		weigh(target)
		return
	# Its body is that of the toll men of the lands, but these stay and fight:
	# the habit of taking the coins and running is put aside in tick().
	var habit := family
	family = frame
	super.prepare(target)
	family = habit
	if reply:
		# The answer to who kept hitting the shield: short and frontal.
		reply = false
		fan = true
		inner = 0.
		center = actor.position
		radius = 3.4
		edge = .38
		duration = .62
		wind = duration
		paint_blow()

func paint_blow():
	paint.set_shader_parameter("pattern",5 if fan else (2 if inner>0. else 0))
	paint.set_shader_parameter("axis",cut)
	paint.set_shader_parameter("threshold",edge)
	paint.set_shader_parameter("hollow",inner/maxf(radius,.1))
	paint.set_shader_parameter("progress",0.)
	paint.set_shader_parameter("perfect",false)
	paint.set_shader_parameter("frozen",false)
	var at := Vector3(center.x,terra.at(center.x,center.z),center.z)
	var up: Vector3 = terra.slope(at.x,at.z)
	var side := up.cross(Vector3.BACK).normalized()
	warning.position = at+up*.12
	warning.basis = Basis(side*radius,up,side.cross(up)*radius)
	warning.visible = true

# The three heavy blows of the officer, always in the same order: a cut to
# walk around, a hammer to leave empty, a ring to enter.
func weigh(target: Vector3):
	calling = false
	page = page%(blows_().size() if home else 3)+1
	inner = 0.
	edge = .3
	if home:
		# shape, where, radius, hollow, seconds, whether it stays stuck, word,
		# whether the next one follows at once. "spear" is a long narrow cut,
		# "tail" one that falls behind him, "half" takes all that is in front.
		var one: Array = blows_()[page-1]
		fan = one[0] in ["fan","spear","tail","half"]
		edge = {"spear":.95,"half":.05}.get(one[0],.3)
		center = target if one[1] else actor.position
		radius = one[2]
		inner = one[3]
		duration = one[4]*(.86 if second else 1.)
		swinging_hammer = one[5]
		chained = one.size()>7 and one[7]
		aim_blow(target if one[0]!="tail" else actor.position*2.-target)
		return
	fan = page==1
	edge = .3
	swinging_hammer = page==2
	center = target if page==2 else actor.position
	radius = [4.8,2.9,7.4][page-1]
	duration = [1.,1.02,1.25][page-1]*(.86 if second else 1.)
	if page==3:
		inner = 2.7
	aim_blow(target)

func aim_blow(target: Vector3):
	wind = duration
	cut = Vector2(target.x-actor.position.x,target.z-actor.position.z).normalized()
	if cut==Vector2.ZERO:
		cut = Vector2.RIGHT
	paint_blow()

# What this officer knows, now.
func blows_() -> Array:
	if rules:
		return rules.second.blows if second and rules.second.has("blows") else rules.blows
	return home.BLOWS

func stuck_word() -> String:
	if rules:
		return rules.stuck
	return home.STUCK_WORD if home else "Il maglio è piantato a terra • Vidone è scoperto: colpisci!"

func cue() -> String:
	match breed:
		OFFICER:
			if home:
				return blows_()[clampi(page-1,0,blows_().size()-1)][6]
			return ["","Mannaia • Passa alle spalle","Maglio • Esci: resterà piantato a terra","Giro di catena • Entra accanto a lui"][page]
		BLADE,HEAD:
			return "Risposta • Passa alle spalle" if duration<.7 else "Fendente • Passa alle spalle"
		ECHO:
			return "Voce caduta • Esci dal cerchio"
	return super.cue()

# ----------------------------------------------------------------- living

func tick(g,dt: float) -> bool:
	var gap: float = actor.position.distance_to(g.hero.position)
	if not alert and gap>SLEEP:
		actor.visible = false
		return false
	think -= dt
	if think<=0.:
		think = THINK
		decide(g,gap)
	rested = maxf(0.,rested-dt)
	flesh = maxf(0.,flesh-dt)
	if below>0.:
		return lurk(g,dt,gap)
	if cover>0. and root<=0.:
		clock += dt
		cover -= dt
		face(g.hero.position,dt)
		actor.threatened = true
		actor.recoil = maxf(0.,actor.recoil-dt)
		age(dt)
		if gap>3.1:
			glide(g,dt,g.hero.position,1.6)
		elif actor.visible:
			actor.pose(dt,0.,0.,0.,0.)
		if cover<=0. or reply:
			lower()
			rested = SHIELD_REST
			if reply:
				beat = 1.
				prepare(g.hero.position)
		return false
	if limp>0. and root<=0.:
		limp -= dt
		clock += dt
		var away: Vector3 = (actor.position-g.hero.position).slide(Vector3.UP).normalized()
		var goal := actor.position+away.rotated(Vector3.UP,.6*spin)*4.
		if gap<17.:
			face(goal,dt)
			glide(g,dt,goal,6.6)
		else:
			face(g.hero.position,dt)
			glide(g,dt,actor.position,0.)
		if limp<=0.:
			g.remaining[key] = mini(vital,g.remaining[key]+vital/6)
			g.duel.mended(self,vital/6)
		return false
	if breed in [SINGER,ECHO] and alert and root<=0. and wind<=0. and swing<=0.:
		hush_ -= dt
		if gap<5.4 and hush_<=0. or hush_>1.8:
			if hush_<=0.:
				hush_ = 4.2
			var friend = behind(g)
			var out: Vector3 = (actor.position-g.hero.position).slide(Vector3.UP).normalized()
			var goal: Vector3 = actor.position+out*4.
			if friend:
				goal = friend.actor.position+(friend.actor.position-g.hero.position).slide(Vector3.UP).normalized()*2.6
			face(goal,dt)
			age(dt)
			wait -= dt*.5
			clock += dt
			glide(g,dt,goal,3.5)
			return false
	var sung := chant!="" and wind>0.
	var hammer := swinging_hammer and wind>0. and not sung
	if breed in [BLADE,HEAD]:
		family = -1
	var hit: bool = super.tick(g,dt)
	family = frame
	if sung and wind<=0. and chant!="" and root<=.4:
		finish(g)
	if hammer and wind<=0. and root<=0.:
		swinging_hammer = false
		if not hit:
			root = STUCK
			g.say(stuck_word())
			g.impact.sparks(g.land,center+Vector3.UP*.3,Color("ffd08a"))
	if chained and wind<=0. and root<=0.:
		# Two blows in one breath: the second is already coming.
		chained = false
		wait = .12
	if breed==OFFICER:
		turnover(g)
	if breed==ECHO:
		actor.look.set_meta("solid",flesh>0.)
		title = name_+(" • ha un corpo" if flesh>0. or root>.15 else "")
	return hit

# Under the ground: nothing but a stir where it is about to come out.
func lurk(g,dt: float,gap: float) -> bool:
	actor.visible = gap<46.
	clock += dt
	if is_inf(below):
		if gap>=notice and not alert:
			if gap<24. and int(clock*1.4)!=int((clock-dt)*1.4):
				g.impact.sparks(g.land,actor.position+Vector3.UP*.1,Color("8a7a66"))
			return false
		alert = true
	else:
		below -= dt
		if below>.75:
			# Behind the hero, and then it does not move any more.
			var back: Vector3 = g.hero.position-g.facing.slide(Vector3.UP).normalized()*2.6
			actor.position = g.land.walkable(actor.position,back)
		if int(clock*7.)!=int((clock-dt)*7.):
			g.impact.sparks(g.land,actor.position+Vector3.UP*.1,Color("c8b89a"))
		if below>0.:
			return false
	below = 0.
	rising = 1.
	wait = .7
	Foley.at(g.land,actor.position,"gush",-3.,.7)
	return false

func behind(g):
	var best = null
	var least := 14.
	for foe in g.foes.values():
		if foe!=self and foe.get("breed") in [BLADE,HEAD] and foe.actor.position.distance_to(actor.position)<least:
			least = foe.actor.position.distance_to(actor.position)
			best = foe
	return best

# A song that nobody stopped helps the others.
func finish(g):
	match breed:
		SINGER:
			for foe in g.foes.values():
				if foe.get("breed")!=null and foe.actor.position.distance_to(actor.position)<BOND:
					var good: int = mini(foe.vital-g.remaining[foe.key],foe.vital/5)
					if good>0:
						g.remaining[foe.key] += good
						g.duel.mended(foe,good)
		HEAD:
			for foe in g.foes.values():
				if foe!=self and foe.get("breed")==BLADE and foe.actor.position.distance_to(actor.position)<BOND:
					foe.rested = 0.
					foe.alert = true
					foe.raise()
		OFFICER:
			var good: int = mini(vital-g.remaining[key],vital/6)
			if good>0:
				g.remaining[key] += good
				g.duel.mended(self,good)
				g.say(song[0]+" • "+name_+" riprende vita: la prossima volta interrompi")

# Half of him gone, he calls the last two and pours pitch on the ground.
func turnover(g):
	if not alert:
		if second and g.remaining[key]>=vital:
			second = false
			hurry = false
			title = name_
			(home if home else g.viva).first_half.call_deferred(g)
		return
	if not second and g.remaining[key]<=vital/2:
		second = true
		hurry = true
		blows = 0
		page = 0
		title = name_+" • furioso"
		(home if home else g.viva).second_half(g,self)
