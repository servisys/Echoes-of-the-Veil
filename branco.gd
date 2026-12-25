extends "res://husk.gd"

# Enemies of the open lands. The blows are those of the common enemies; each
# family adds one habit of its own: wolves circle and bite in turn, toll men
# rob and run, the drowned rise from the mud and pull toward the water, the
# mourner of the vineyards calls back whoever falls near her, and those who
# never stopped burning burst a moment after they fall (lande.gd, smoulder).
# Those of salt stand still while one looks at them (mare.gd, petrify).
const Foley = preload("res://foley.gd")
const Wolf = preload("res://wolf.gd")
const Stiva = preload("res://stiva.gd")
enum {WOLF,ALPHA,TOLL,CHIEF,DROWNED,FERRYMAN,WEEPER,FALLEN,BURNER,FOUNDER,SALT,TURNED}
const NAMES := ["Lupo grigio","Il capobranco","Gabelliere","Il Ricevitore","Annegato","Il Barcaiolo","Prefica dei filari","Vignaiolo caduto","Ardente","Il Fonditore","Statua di sale","La Voltata"]
const ROLES := [HUSK,HUSK,HUSK,CAPTAIN,HUSK,DIGGER,MOURNER,HUSK,HUSK,DIGGER,HUSK,MOURNER]
const STRENGTH := [55,190,75,330,85,420,230,80,65,470,95,430]
const WOUND := [9,14,10,16,12,17,12,11,11,17,14,17]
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

func prepare(target: Vector3):
	super.prepare(target)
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
	if wolf and alert and root<=0. and wind<=0. and not turn:
		# Round and round, just out of reach.
		wait = maxf(wait-dt,.1)
		var out: Vector3 = (actor.position-g.hero.position).slide(Vector3.UP)
		var gap := out.length()
		if gap<11. and gap>.1 and actor.position.distance_to(post)<leash:
			var ring: float = 4.6+.8*sin(clock*.9)
			var goal: Vector3 = g.hero.position+out.normalized().rotated(Vector3.UP,.55*spin)*ring
			face(goal if gap<7. else g.hero.position,dt)
			break_wait = maxf(0.,break_wait-dt)
			actor.threatened = true
			actor.recoil = maxf(0.,actor.recoil-dt)
			var before := actor.position
			glide(g,dt,goal,4.9)
			if before.distance_to(actor.position)<dt*.8:
				spin = -spin
			return false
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
