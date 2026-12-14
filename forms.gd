extends RefCounted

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
var wings := []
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
	land.shape(body,Vector3(0,0.87,0),Vector3(0.7,0.7,1.62),"493f4a","sphere")
	land.shape(body,Vector3(0,1.02,-0.47),Vector3(0.87,0.92,0.94),"332f3e","sphere")
	land.shape(body,Vector3(0,1.25,-0.86),Vector3(0.64,0.63,0.78),"675760","sphere")
	land.shape(body,Vector3(0,1.15,-1.23),Vector3(0.35,0.28,0.46),"9e8876")
	land.shape(body,Vector3(0,1.25,-1.47),Vector3(0.22,0.15,0.09),"221f29")
	for i in 6:
		land.shape(body,Vector3(0,1.43-i*0.05,-0.55+i*0.16),Vector3(0.34,0.42,0.19),"48394a",0).rotation.x = 0.78
	tail = Node3D.new()
	body.add_child(tail)
	tail.position = Vector3(0,0.96,0.6)
	land.shape(tail,Vector3(0,-0.16,0.46),Vector3(0.35,0.4,1.07),"524354","sphere").rotation.x = 0.35
	land.shape(tail,Vector3(0,-0.34,0.89),Vector3(0.23,0.23,0.36),"b8a592","sphere").rotation.x = 0.35
	for side in [-1,1]:
		land.shape(body,Vector3(side*0.22,1.59,-0.8),Vector3(0.26,0.45,0.29),"37323f",0).rotation.z = -side*0.28
		land.shape(body,Vector3(side*0.16,1.35,-1.16),Vector3(0.1,0.05,0.07),"ffcb78","sphere")
		for end in [-1,1]:
			var joint := Node3D.new()
			wolf.add_child(joint)
			joint.position = Vector3(side*0.245,0.85,end*0.5)
			legs.append(joint)
			land.shape(joint,Vector3(0,-0.14,0),Vector3(0.3,0.68,0.4),"514756","sphere")
			land.shape(joint,Vector3(0,-0.57,0),Vector3(0.15,0.52,0.15),"302b39",1)
			land.shape(joint,Vector3(0,-0.77,-0.05),Vector3(0.21,0.14,0.3),"26232a")
		marks[2].append(land.shape(hero,Vector3(side*0.21,1.99,0.02),Vector3(0.18,0.33,0.24),"544456",0))
		var collar = land.shape(hero,Vector3(side*0.32,1.51,0.15),Vector3(0.18,0.46,0.44),"54162f",1.9)
		collar.rotation.z = -side*0.36
		marks[1].append(collar)
		wings.append(wing(land,hero,side))
	refresh()

func wing(land,hero,side):
	var hinge := Node3D.new()
	hero.add_child(hinge)
	hinge.position = Vector3(0.22*side,1.28,0.33)
	var tips := [Vector3(0,0,0),Vector3(0.62,0.82,0.14),Vector3(1.48,0.48,0.37),Vector3(1.12,-0.07,0.63),Vector3(0.63,-0.43,0.59),Vector3(0.23,-0.61,0.36)]
	for i in tips.size():
		tips[i].x *= side
	var mesh := ImmediateMesh.new()
	var velvet := StandardMaterial3D.new()
	velvet.cull_mode = BaseMaterial3D.CULL_DISABLED
	velvet.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	velvet.vertex_color_use_as_albedo = true
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES,velvet)
	for i in range(2,tips.size()):
		var bone: Vector3 = tips[i]-tips[1]
		var strut = land.shape(hinge,tips[1]+bone/2,Vector3(0.045,0.045,bone.length()),"ae735a")
		strut.look_at(hinge.to_global(tips[i]))
		var middle: Vector3 = tips[i].lerp(tips[(i+1)%tips.size()],0.5).lerp(tips[1],0.26)
		for point in [tips[i],tips[(i+1)%tips.size()]]:
			for vertex in [tips[1],point,middle]:
				mesh.surface_set_color(Color("b93146") if vertex==tips[1] else Color("481331"))
				mesh.surface_add_vertex(vertex)
	mesh.surface_end()
	var membrane := MeshInstance3D.new()
	membrane.mesh = mesh
	hinge.add_child(membrane)
	return hinge

func beast():
	return curse==2 and left>0

func vampire():
	return curse==1 and left>0

func refresh():
	for node in human:
		node.visible = not beast()
	for i in [1,2]:
		for mark in marks[i]:
			mark.visible = curse==i and not beast()
	for hinge in wings:
		hinge.visible = vampire()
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
		for i in 2:
			wings[i].rotation.y = (1 if i==0 else -1)*(0.26+sin(phase*5)*0.38)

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
