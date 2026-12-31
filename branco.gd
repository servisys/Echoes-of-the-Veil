extends "res://husk.gd"

# Enemies of the open lands. The blows are those of the common enemies; each
# family adds one habit of its own: wolves circle and bite in turn, toll men
# rob and run, the drowned rise from the mud and pull toward the water, the
# mourner of the vineyards calls back whoever falls near her, and those who
# never stopped burning burst a moment after they fall (lande.gd, smoulder).
# The strige fights from the air: there it suffers half, it dives along a line,
# and if it finds nobody it stays on the ground for a while. A copy of wax cut
# in half becomes two, unless it is burst or struck while it stands still
# (lande.gd, melt).
# Those of salt stand still while one looks at them (mare.gd, petrify).
const Foley = preload("res://foley.gd")
const Wolf = preload("res://wolf.gd")
const Stiva = preload("res://stiva.gd")
const Strige = preload("res://strige.gd")
enum {WOLF,ALPHA,TOLL,CHIEF,DROWNED,FERRYMAN,WEEPER,FALLEN,BURNER,FOUNDER,SALT,TURNED,STRIGE,MOTHER,WAX,MOULD}
const NAMES := ["Lupo grigio","Il capobranco","Gabelliere","Il Ricevitore","Annegato","Il Barcaiolo","Prefica dei filari","Vignaiolo caduto","Ardente","Il Fonditore","Statua di sale","La Voltata","Strige","La madre delle strigi","Copia di cera","Il Calco"]
const ROLES := [HUSK,HUSK,HUSK,CAPTAIN,HUSK,DIGGER,MOURNER,HUSK,HUSK,DIGGER,HUSK,MOURNER,HUSK,HUSK,HUSK,HUSK]
const STRENGTH := [55,190,75,330,85,420,230,80,65,470,95,430,85,330,120,360]
const WOUND := [9,14,10,16,12,17,12,11,11,17,14,17,14,18,12,17]
# A toll man takes this much and drops it all if he is caught.
const TOLL_TAKEN := 12
var family := 0
var terra
var wolf: Node3D
# A wolf waits, circling, until the pack gives it the turn to bite.
var turn := false
var spin := 1.
var fled := false
var gone := false
var flight := 0.
var purse := 0
var rising := 0.
var clock := 0.
var bird: Node3D
# Where a dive ends, how long it still takes, how high the bird is drawn.
var landing := Vector3.ZERO
var dart := 0.
var high := 0.
# This copy cannot be divided any more.
var whole := false
var solid := false

func _init(land,id: int,sort: int,place: Vector3,seed_value: int,force: float):
	super(land,id,ROLES[sort],place,seed_value)
	family = sort
	terra = land.terra
	title = NAMES[sort]
	vital = int(STRENGTH[sort]*force)
	harm = WOUND[sort]
	spin = 1. if seed_value%2 else -1.
	clock = seed_value*.7
	match sort:
		WOLF,ALPHA:
			bite = true
			actor.set_meta("throat","wolf")
			haste = 1.75
			notice = 15.
			leash = 26.
			actor.look.get_child(0).hide()
			actor.look.set_meta("ghost",true)
			wolf = Wolf.new()
			actor.add_child(wolf)
			wolf.build(Color("ff5a34") if sort==ALPHA else Color("ffb845"))
			wolf.scale = Vector3.ONE*(1.3 if sort==ALPHA else [.92,1.,1.06][seed_value%3])
		TOLL,CHIEF:
			actor.set_meta("throat","man")
			haste = 1.25 if sort==TOLL else 1.05
			notice = 11.
			leash = 30.
			school = 0
		DROWNED,FERRYMAN:
			Stiva.wet(actor.look)
			rising = 1.
			actor.look.position.y = -2.1
			leash = 24.
		BURNER,FOUNDER:
			kindled(actor.look)
			haste = 1.12 if sort==BURNER else 1.
			leash = 26.
		SALT,TURNED:
			actor.set_meta("throat","none")
		FALLEN:
			leash = 22.
		STRIGE,MOTHER:
			throws = false
			actor.set_meta("throat","breath")
			notice = 17.
			leash = 30.
			haste = 1.5
			actor.look.get_child(0).hide()
			actor.look.set_meta("ghost",true)
			bird = Strige.new()
			actor.add_child(bird)
			bird.build(Color("ff5a34") if sort==MOTHER else Color("ffb02e"))
			bird.scale = Vector3.ONE*(1.45 if sort==MOTHER else [.95,1.05,1.][seed_value%3])
			if sort==MOTHER:
				song = ["Canto della civetta",3]
		WAX,MOULD:
			actor.look.free()
			actor.look = cast_in_wax(actor,seed_value,sort==MOULD)
			actor.set_meta("throat","none")
			leash = 26.
			haste = 1.1
			if sort==MOULD:
				actor.scale *= 1.18
				song = ["Colata di cera",3]
	warning.sorting_offset = .5

static var coat: ShaderMaterial

# Fire under the skin.
static func kindled(look):
	if not coat:
		coat = ShaderMaterial.new()
		coat.shader = preload("res://ghost.gdshader")
		coat.set_shader_parameter("tint",Color("ff5a14"))
	for mesh: MeshInstance3D in look.find_children("*","MeshInstance3D",true,false):
		mesh.material_overlay = coat
	look.set_meta("ghost",true)

static var tallow: StandardMaterial3D

# Somebody who came this way, copied from head to foot.
static func cast_in_wax(actor: Node3D,seed_value: int,chief: bool):
	var look = Look.attach(actor,"hero")
	look.dress([1 if chief else 0,seed_value%2,0,0 if chief else -1,-1,-1,[0,4,2,3,1,5][seed_value%6]])
	if not tallow:
		tallow = StandardMaterial3D.new()
		tallow.albedo_color = Color("b59a68")
		tallow.roughness = .46
		tallow.rim_enabled = true
		tallow.rim = .25
		tallow.emission_enabled = true
		tallow.emission = Color("4a3010")
		tallow.emission_energy_multiplier = .22
	if look.cape:
		look.cape.hide()
	for mesh: MeshInstance3D in look.find_children("*","MeshInstance3D",true,false):
		if mesh!=look.cape:
			mesh.material_override = tallow
	look.set_meta("ghost",true)
	look.scale = Vector3.ONE*(1.1+.03*(seed_value%3))
	return look

func prepare(target: Vector3):
	super.prepare(target)
	if bird:
		# A dive: a long strip through whoever is looked at.
		fan = true
		inner = 0.
		center = actor.position
		edge = .945
		radius = clampf(actor.position.distance_to(target)+2.6,6.,13.)
		duration = 1.05
		wind = duration
		paint.set_shader_parameter("pattern",5)
		paint.set_shader_parameter("threshold",edge)
		paint.set_shader_parameter("hollow",0.)
	if family==TOLL:
		duration *= .92
		wind = duration
	# The danger lies on the slope, not on a level plane.
	var at := Vector3(center.x,terra.at(center.x,center.z),center.z)
	var up: Vector3 = terra.slope(at.x,at.z)
	var side := up.cross(Vector3.BACK).normalized()
	warning.position = at+up*.12
	warning.basis = Basis(side*radius,up,side.cross(up)*radius)

func cue() -> String:
	if bird:
		return "Picchiata • Un passo di lato"
	if family in [WOLF,ALPHA] and fan:
		return "Morso • Spostati di lato"
	return super.cue()

func glide(g,dt: float,goal: Vector3,speed: float):
	var before := actor.position
	var step := (goal-actor.position).slide(Vector3.UP)
	if step.length()>.05:
		actor.position = g.land.walkable(before,before+step.limit_length(speed*dt))
	var done := before.distance_to(actor.position)
	actor.visible = actor.position.distance_to(g.hero.position)<46.
	if actor.visible:
		actor.pose(dt,done,0.,0.,0.)
	if wolf:
		wolf.position = Vector3.ZERO
		wolf.run(clock,clampf(done/maxf(dt,.0001)/4.,0.,1.))

func flee(g,dt: float):
	flight += dt
	wind = 0.
	warning.hide()
	actor.look.casting = -1.
	var away: Vector3 = (actor.position-g.hero.position).slide(Vector3.UP).normalized()
	# Along the ground, a little to one side: a straight line ends on a wall.
	var goal: Vector3 = actor.position+away.rotated(Vector3.UP,.5*spin*sin(flight*1.3))*4.
	face(goal,dt)
	glide(g,dt,goal,7.4 if wolf else 6.3)
	gone = flight>7. or actor.position.distance_to(g.hero.position)>32.

func tick(g,dt: float) -> bool:
	clock += dt
	if rising>0.:
		rising = maxf(0.,rising-dt/.9)
		actor.look.position.y = -2.1*rising
		actor.visible = true
		face(g.hero.position,dt)
		actor.pose(dt,0.,0.,0.,0.)
		return false
	if fled and root<=0.:
		flee(g,dt)
		return false
	if (wolf or bird) and alert and root<=0. and wind<=0. and dart<=0. and not turn:
		# Round and round, just out of reach.
		wait = maxf(wait-dt,.1)
		var out: Vector3 = (actor.position-g.hero.position).slide(Vector3.UP)
		var gap := out.length()
		if gap<11. and gap>.1 and actor.position.distance_to(post)<leash:
			var ring: float = (6.2 if bird else 4.6)+.8*sin(clock*.9)
			if gifts:
				Ranks.tick(g,self,dt)
			var goal: Vector3 = g.hero.position+out.normalized().rotated(Vector3.UP,.55*spin)*ring
			face(goal if gap<7. else g.hero.position,dt)
			break_wait = maxf(0.,break_wait-dt)
			actor.threatened = true
			actor.recoil = maxf(0.,actor.recoil-dt)
			var before := actor.position
			glide(g,dt,goal,4.9)
			if before.distance_to(actor.position)<dt*.8:
				spin = -spin
			if bird:
				aloft = true
				glance(g,dt,1.5,0.,1.)
			return false
	if bird:
		return soar(g,dt)
	var had := wind
	var from := actor.position
	var hit: bool = super.tick(g,dt)
	if wolf:
		var ready := 1.-wind/duration if wind>0. else 0.
		wolf.position = Vector3(0,-.16*ready,.35*ready)
		wolf.run(clock,minf(1.,from.distance_to(actor.position)/maxf(dt,.0001)/4.))
		if had>0. and wind<=0.:
			turn = false
			wait = .4
	if hit and not light and g.guard<=0.:
		if family in [DROWNED,FERRYMAN]:
			drag(g)
		elif family==TOLL and g.satchel.coins>0:
			purse += mini(TOLL_TAKEN,g.satchel.coins)
			g.satchel.coins -= purse
			fled = true
			flight = 0.
			g.say.call_deferred("Gabelliere • «Il pedaggio, grazie.»   −%d corone: inseguilo!"%purse)
			Foley.play(g.land,"coins",-5.,1.2)
	return hit

# Cold hands pull the hero a step toward the nearest water.
func drag(g):
	var at: Vector3 = g.hero.position
	var low := at
	for i in 12:
		var p := at+Vector3(sin(i*TAU/12.),0,cos(i*TAU/12.))*1.9
		p.y = terra.at(p.x,p.z)
		if p.y<low.y:
			low = p
	g.hero.position = g.land.walkable(at,at+(low-at).slide(Vector3.UP))
	Foley.play(g.land,"gush",-6.,.8)

const DOWN := 3.2
const PLUNGE := .3

# How the bird is drawn: height, lean and wings follow slowly.
func glance(g,dt: float,to: float,dive: float,spread: float):
	high = lerpf(high,to,1.-exp(-dt*(14. if dart>0. else 5.)))
	actor.look.position = Vector3.ZERO
	bird.fly(clock,high,dive,spread,.25*sin(clock*1.1) if not alert else 0.)

# In the air it waits its turn, then dives. Who has stepped aside finds it on
# the ground, still, for a while: that is the moment to strike.
func soar(g,dt: float) -> bool:
	actor.visible = actor.position.distance_to(g.hero.position)<46.
	if dart>0.:
		dart -= dt
		actor.position = g.land.walkable(actor.position,actor.position.lerp(landing,clampf(dt/maxf(dart+dt,.001),0.,1.)))
		glance(g,dt,.25,1.,1.)
		if dart<=0.:
			g.impact.sparks(g.land,actor.position+Vector3.UP*.2,Color("cbb48c"))
			Foley.at(g.land,actor.position,"cloth",-1.,.7)
			if root<=0.:
				root = DOWN
			aloft = false
		return false
	aloft = alert and root<=0.
	if alert and turn and root<=0. and wind<=0.:
		face(g.hero.position,dt)
		if actor.position.distance_to(g.hero.position)<11.5 and g.duel.turn(g,self):
			g.duel.compose(g,self,g.duel.prey(g,self))
			if chant=="":
				Foley.at(g.land,actor.position,"echo",-9.,2.1)
	var had := wind
	var sung := chant!=""
	var hit: bool = super.tick(g,dt)
	if had>0. and wind<=0.:
		turn = false
		wait = .5
		if not sung and root<=0.:
			dart = PLUNGE
			landing = center+Vector3(cut.x,0,cut.y)*(radius-1.6)
			if hit and not light and g.guard<=0.:
				# It drinks and is up again at once.
				root = .35
				landing = g.hero.position
				var good: int = mini(vital-g.remaining[key],vital/6)
				if good>0:
					g.remaining[key] += good
					g.duel.mended(self,good)
	if wind>0.:
		glance(g,dt,1.5+.9*(1.-wind/duration),.35 if chant=="" else 0.,1.)
	elif root>0.:
		glance(g,dt,0.,0.,.35+.3*absf(sin(clock*7.)))
	else:
		glance(g,dt,1.4 if alert else 1.1,0.,1.)
	return hit
