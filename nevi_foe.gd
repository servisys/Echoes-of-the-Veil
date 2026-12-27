extends "res://husk.gd"

# Enemies of the Nevi Mute. They sleep in the ice and hear much better than
# they see: a step beside them, a blow or the Echo within sixteen metres
# wakes them (nevi.gd, listen).
enum {MUTE,LISTENER,CHORISTER,BASS,CONTRALTO,TENOR,PRIOR,EVARISTO}
const NAMES := ["Infreddolito","Origliatore","Corista di brina","Il Basso","La Contralto","Il Tenore","Il Priore sepolto","Maestro Evaristo"]
const ROLES := [HUSK,HUSK,MOURNER,DIGGER,MOURNER,CAPTAIN,DIGGER,CAPTAIN]
const STRENGTH := [105,80,150,430,350,400,470,2200]
const WOUND := [14,12,13,18,16,17,18,20]
const CHIEFS := [BASS,CONTRALTO,TENOR,PRIOR]
const SONGS := {CHORISTER:"Nota gelata",BASS:"Pedale profondo",CONTRALTO:"Aria senza fiato",TENOR:"Do di petto",PRIOR:"Vespri sotto la neve",EVARISTO:"Tutti insieme"}
static var frost: ShaderMaterial
static var glass: ShaderMaterial
var family := 0
var terra
var rising := 0.
# Still in the ice.
var asleep := true

func _init(land,id: int,sort: int,place: Vector3,ground):
	super(land,5000+100*(3 if sort==EVARISTO else 0),ROLES[sort],place,id)
	key = id
	family = sort
	terra = ground
	title = NAMES[sort]
	vital = STRENGTH[sort]
	harm = WOUND[sort]
	leash = 26.
	notice = 4.2
	if not frost:
		frost = veil("4a86b8")
		glass = veil("9fd8ff")
	match sort:
		MUTE:
			haste = 1.
		LISTENER:
			haste = 1.45
			notice = 6.
			actor.scale *= .94
		TENOR:
			school = 4
		EVARISTO:
			# Ground, circle, ring: the book of the bell ringers.
			school = 3
			actor.scale *= 1.18
			leash = 60.
			notice = 30.
			slack = 1.05
			asleep = false
	var coat := glass if sort in [CHORISTER,CONTRALTO,EVARISTO] else frost
	for mesh: MeshInstance3D in actor.look.find_children("*","MeshInstance3D",true,false):
		mesh.material_overlay = coat
	actor.look.set_meta("ghost",true)
	paint.set_shader_parameter("ember",Omen.COLD[0])
	paint.set_shader_parameter("core",Omen.COLD[1])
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
	if family==EVARISTO:
		return "Accordo • Entra al centro o salta" if inner>0. else "Nota tenuta • Esci dal cerchio"
	return super.cue()

func tick(g,dt: float) -> bool:
	if alert and asleep:
		asleep = false
		rising = .5
		Foley_.at(g.land,actor.global_position,"slam",-9.,1.7)
		g.impact.sparks(g.land,actor.position+Vector3.UP,Color("bfe6ff"))
	if asleep:
		# Still as the ice, but it listens.
		var gap: float = actor.position.distance_to(g.hero.position)
		actor.visible = gap<46.
		alert = gap<notice*g.land.sides.veil()*g.ride.hush()
		return false
	if rising>0.:
		rising = maxf(0.,rising-dt/.8)
		actor.look.position.y = -1.9*rising if rising>.5 else 0.
		actor.visible = true
		face(g.hero.position,dt)
		actor.pose(dt,0.,0.,0.,0.)
		return false
	actor.look.position.y = 0.
	return super.tick(g,dt)

const Foley_ = preload("res://foley.gd")
