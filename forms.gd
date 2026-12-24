extends RefCounted

const Beasts = preload("res://beasts.gd")
const DURATION := 10.0
const GIFTS := [
	"",
	"Tre attacchi a segno caricano Sangue. R apre le ali per 10 s.\nEco infligge 24 danni in più e cura 8 per bersaglio.\nVicino alle lanterne il tempo scorre tre volte più in fretta.",
	"Tre attacchi a segno caricano Furia. R assume la forma di lupo per 10 s.\nCorri più veloce e Colpo guadagna 16 danni e portata.\nIn forma bestiale non puoi usare Eco. R ti fa tornare umano."
]
var curse := 0
var charge := 0
var left := 0.0
var illuminated := false
const Pinions = preload("res://pinions.gd")
var wings: MeshInstance3D
var spread := 0.
var wolf: Node3D
var legs := []
var tail: Node3D
var body: Node3D
var human := []
var marks := [[],[],[]]
var phase := 0.0

func build(land,hero):
	human = hero.get_children()
	human.erase(hero.get_node("Contact"))
	wolf = Node3D.new()
	hero.add_child(wolf)
	body = Node3D.new()
	wolf.add_child(body)
	Beasts.part(body,"WolfBody")
	tail = Node3D.new()
	body.add_child(tail)
	tail.position = Vector3(0,.98,.62)
	Beasts.part(tail,"WolfTail")
	for side in [-1,1]:
		Beasts.eye(body,Vector3(side*.088,1.345,-1.125),.023,Color("ffb845"))
		for end in [-1,1]:
			var joint := Node3D.new()
			wolf.add_child(joint)
			joint.position = Vector3(side*.2,.85,end*.47)
			legs.append(joint)
			Beasts.part(joint,"WolfHind" if end==1 else "WolfFore")
	refresh()

func beast():
	return curse==2 and left>0

func vampire():
	return curse==1 and left>0

# The curse shows on the clothes: a high velvet collar or a fur ruff.
func mark():
	var look = human[0].get_parent().get("look") if human else null
	if not curse or marks[curse] or not look or not look.skeleton:
		return
	var seat: Node3D = look.strap("spine_03")
	look.extras.erase(seat.get_parent())
	if curse==1:
		var cloth := MeshInstance3D.new()
		cloth.mesh = Beasts.collar(false)
		var velvet := StandardMaterial3D.new()
		velvet.vertex_color_use_as_albedo = true
		velvet.vertex_color_is_srgb = true
		velvet.roughness = .7
		cloth.material_override = velvet
		cloth.rotation.y = PI
		seat.add_child(cloth)
	else:
		Beasts.fleece(seat,Beasts.collar(true),Beasts.coat(false)).rotation.y = PI
	marks[curse].append(seat)
	if curse==1:
		wings = Pinions.pair(look.strap("spine_03"))
		look.extras.pop_back()
		# The figure faces the other way in its own space.
		wings.rotation.y = PI
		wings.hide()

func refresh():
	mark()
	for node in human:
		node.visible = not beast()
	for i in [1,2]:
		for mark in marks[i]:
			mark.visible = curse==i and not beast()
	if wings:
		wings.visible = vampire()
	wolf.visible = beast()
	wolf.get_parent().get_node("Contact").scale.z = 1.65 if beast() else 1.

func choose(value):
	if curse!=value:
		curse = value
		reset()

func reset():
	left = 0
	charge = 0
	illuminated = false
	refresh()

func hit():
	if curse!=0 and left<=0:
		charge = mini(3,charge+1)

func toggle():
	if left>0:
		reset()
	elif curse and charge==3:
		left = DURATION
		spread = 0.
		charge = 0
		refresh()

func tick(dt,velocity,game):
	if left<=0:
		return
	illuminated = false
	if vampire():
		for lamp in game.land.lamps:
			if game.near(lamp,3.0):
				illuminated = true
				break
	left = maxf(0,left-dt*(3 if illuminated else 1))
	if left<=0:
		reset()
		return
	phase += dt
	if beast():
		var stride := minf(1,velocity.length()/4)
		body.position.y = absf(sin(phase*14))*0.09*stride
		tail.rotation.y = 0.26*sin(phase*6)
		for i in 4:
			legs[i].rotation.x = (1 if i in [0,3] else -1)*sin(phase*14)*0.63*stride
	else:
		# They burst open, and close again in the last moments.
		spread = move_toward(spread,1. if left>.35 else 0.,dt*3.2)
		if wings:
			var skin: ShaderMaterial = wings.material_override
			skin.set_shader_parameter("spread",smoothstep(0.,1.,spread))
			skin.set_shader_parameter("beat",phase*(5.5 if velocity.length()>.5 else 3.2))

func caption():
	if left>0:
		return ("Luce " if illuminated else "R   ")+str(ceili(left))+" s"
	return ("Sangue" if curse==1 else "Furia")+" %d/3"%charge if charge<3 else "R   Muta"

func store(data):
	data.set_value("form","charge",charge)
	data.set_value("form","left",left)

func restore(data,value):
	choose(value)
	if curse:
		left = clampf(data.get_value("form","left",0.0),0,DURATION)
		charge = 0 if left>0 else clampi(data.get_value("form","charge",0),0,3)
		refresh()
