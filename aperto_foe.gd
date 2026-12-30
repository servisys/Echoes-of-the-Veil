extends "res://husk.gd"

# Enemies of the lands that have no story of their own (aperto.gd). Their
# names, strength and colours are in the list FOES of each land's words:
# name, role, strength, wound, colour of the coat, chief, name of the blow.
var family := 0
var terra
var rising := 0.
var row := []
static var coats := {}

func _init(land,id: int,sort: int,place: Vector3,ground,list: Array):
	row = list[sort]
	super(land,5300,row[1],place,id)
	key = id
	family = sort
	terra = ground
	title = row[0]
	vital = row[2]
	harm = row[3]
	leash = 26.
	if not coats.has(row[4]):
		var m := ShaderMaterial.new()
		m.shader = preload("res://ghost.gdshader")
		m.set_shader_parameter("tint",Color(row[4]))
		coats[row[4]] = m
	for mesh: MeshInstance3D in actor.look.find_children("*","MeshInstance3D",true,false):
		mesh.material_overlay = coats[row[4]]
	actor.look.set_meta("ghost",true)
	paint.set_shader_parameter("ember",Omen.VEIL[0])
	paint.set_shader_parameter("core",Omen.VEIL[1])
	warning.sorting_offset = .5

func chief() -> bool:
	return row[5]

func sing(id: String):
	super.sing(row[6] if row[6] else id)

func prepare(target: Vector3):
	super.prepare(target)
	# The danger lies on the slope, not on a level plane.
	var at := Vector3(center.x,terra.at(center.x,center.z),center.z)
	var up: Vector3 = terra.slope(at.x,at.z)
	var side := up.cross(Vector3.BACK).normalized()
	warning.position = at+up*.14
	warning.basis = Basis(side*radius,up,side.cross(up)*radius)

func tick(g,dt: float) -> bool:
	if rising>0.:
		rising = maxf(0.,rising-dt/.8)
		actor.look.position.y = -1.9*rising
		actor.visible = true
		face(g.hero.position,dt)
		actor.pose(dt,0.,0.,0.,0.)
		return false
	return super.tick(g,dt)
