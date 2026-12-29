extends "res://husk.gd"

# Enemies of the Bassa dei Lumi. The drowned are tied two by two: whoever
# falls alone is pulled up again by the other (palude.gd, haul).
enum {TIED,LAMPER,REEDS,TOLLMAN,BRIDE,PILOT,SMEMORA}
const NAMES := ["Annegato alla corda","Spegnilumi","Prefica dei giunchi","L’Ultimo Remo","La Sposa dell’acqua","Il Doganiere affogato","La Smemora"]
const ROLES := [HUSK,HUSK,MOURNER,DIGGER,MOURNER,CAPTAIN,HELM]
const STRENGTH := [100,80,155,450,350,410,2350]
const WOUND := [14,13,13,18,17,18,20]
const CHIEFS := [TOLLMAN,BRIDE,PILOT]
const SONGS := {REEDS:"Canto dei giunchi",TOLLMAN:"Voga a vuoto",BRIDE:"Velo d’acqua",PILOT:"Dazio dell’annegato",SMEMORA:"Dimentica"}
static var bog: ShaderMaterial
static var lume: ShaderMaterial
var family := 0
var terra
var rising := 0.
# The key of whoever holds the other end of the rope, how often it was pulled.
var mate := -1
var hauled := 0

func _init(land,id: int,sort: int,place: Vector3,ground):
	super(land,5200,ROLES[sort],place,id)
	key = id
	family = sort
	terra = ground
	title = NAMES[sort]
	vital = STRENGTH[sort]
	harm = WOUND[sort]
	leash = 26.
	if not bog:
		bog = veil("1f5a50")
		lume = veil("5a2f8a")
	match sort:
		LAMPER:
			haste = 1.5
			notice = 13.
			actor.scale *= .92
		PILOT:
			school = 0
		SMEMORA:
			# Ground, circle, ring, always in the same order.
			school = 4
			leash = 60.
			notice = 30.
			slack = 1.05
	var coat := lume if sort in [REEDS,BRIDE,SMEMORA] else bog
	for mesh: MeshInstance3D in actor.look.find_children("*","MeshInstance3D",true,false):
		mesh.material_overlay = coat
	actor.look.set_meta("ghost",true)
	paint.set_shader_parameter("ember",Omen.VEIL[0])
	paint.set_shader_parameter("core",Omen.VEIL[1])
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
	if family==SMEMORA:
		return "Vuoto • Entra al centro o salta" if inner>0. else "Dimentica • Esci dal cerchio"
	return super.cue()

func tick(g,dt: float) -> bool:
	if rising>0.:
		rising = maxf(0.,rising-dt/.8)
		actor.look.position.y = -1.9*rising
		actor.visible = true
		face(g.hero.position,dt)
		actor.pose(dt,0.,0.,0.,0.)
		return false
	return super.tick(g,dt)
