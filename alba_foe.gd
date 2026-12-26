extends "res://husk.gd"

# Enemies of the shore where nobody can die. Whoever should have fallen a
# hundred years ago carries a watch: when he falls it goes on ticking, and he
# gets up again unless somebody steps on it (alba.gd, fell and count_down).
enum {LATE,HASTY,WIDOW,WARDEN,PUNCTUAL,MIDNIGHT,LAST_ONE,COSTANZA}
const NAMES := ["Attardato","Rubaminuti","Vedova della mezz’ora","Guardiano dell’ora","Il Puntuale","La Mezzanotte","L’Ultimo Minuto","Costanza, l’Orologiaia"]
const ROLES := [HUSK,HUSK,MOURNER,DIGGER,CAPTAIN,MOURNER,DIGGER,HELM]
const STRENGTH := [95,75,150,430,380,330,520,2100]
const WOUND := [13,10,13,17,17,17,18,20]
const CHIEFS := [WARDEN,PUNCTUAL,MIDNIGHT,LAST_ONE]
const SONGS := {WIDOW:"Mezz’ora di silenzio",WARDEN:"Rintocco mancato",PUNCTUAL:"Ordine d’orario",MIDNIGHT:"Dodici rintocchi",LAST_ONE:"Ancora un minuto",COSTANZA:"L’ora che non passa"}
static var amber: ShaderMaterial
static var cold: ShaderMaterial
var family := 0
var terra
var rising := 0.

func _init(land,id: int,sort: int,place: Vector3,seed_value: int,force: float):
	super(land,id,ROLES[sort],place,seed_value)
	family = sort
	terra = land.terra
	title = NAMES[sort]
	vital = int(STRENGTH[sort]*force)
	harm = WOUND[sort]
	leash = 26.
	if not amber:
		amber = veil("5a3410")
		cold = veil("2a2c5a")
	match sort:
		LATE:
			haste = 1.05
		HASTY:
			haste = 1.5
			notice = 13.
			actor.scale *= .94
		PUNCTUAL:
			school = 0
		LAST_ONE:
			actor.scale *= 1.08
		COSTANZA:
			# Four blows out of the book of the masters: ground, circle, ring.
			school = 4
			leash = 60.
			notice = 30.
			slack = 1.08
	var coat := cold if sort in [WIDOW,MIDNIGHT] else amber
	for mesh: MeshInstance3D in actor.look.find_children("*","MeshInstance3D",true,false):
		mesh.material_overlay = coat
	actor.look.set_meta("ghost",true)
	warning.sorting_offset = .5

static func veil(tint: String) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = preload("res://ghost.gdshader")
	m.set_shader_parameter("tint",Color(tint))
	return m

func chief() -> bool:
	return family in CHIEFS

func sing(id: String):
	super.sing(SONGS.get(family,id))

func prepare(target: Vector3):
	super.prepare(target)
	# The danger lies on the slope, not on a level plane.
	var at := Vector3(center.x,terra.at(center.x,center.z),center.z)
	var up: Vector3 = terra.slope(at.x,at.z)
	var side := up.cross(Vector3.BACK).normalized()
	warning.position = at+up*.14
	warning.basis = Basis(side*radius,up,side.cross(up)*radius)

func cue() -> String:
	if family==COSTANZA:
		return "Rintocco • Entra al centro o salta" if inner>0. else "L’ora si chiude • Esci dal cerchio"
	return super.cue()

func tick(g,dt: float) -> bool:
	if rising>0.:
		rising = maxf(0.,rising-dt/.8)
		actor.look.position.y = -1.9*rising
		actor.visible = true
		face(g.hero.position,dt)
		actor.pose(dt,0.,0.,0.,0.)
		return false
	var hit: bool = super.tick(g,dt)
	if hit and not light and g.guard<=0. and family==HASTY and g.echo>0.:
		# He runs off with a moment of whoever he touches.
		g.echo = minf(g.echo+1.5,6.)
		g.say.call_deferred("Rubaminuti • Ti ha preso un secondo e mezzo di Eco")
	return hit
