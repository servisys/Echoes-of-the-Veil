extends RefCounted

const LENSES = [Vector3(26,3,44),Vector3(43,8,56)]
const ORRERY = Vector3(51,8,50)
const RETURN = Vector3(7,0,47)
var tracked := false
var leaving := false
var found := 0
var choice := 0
var sparks := []
var rings := []
var star: MeshInstance3D
var clock := 0.0

static func elevation(x: float) -> float:
	return 3.*clampf((x-13.)/11.,0,1)+5.*clampf((x-28.)/14.,0,1)

# Whether a place lies on the ridge and not in the open land around it.
static func upon(at: Vector3) -> bool:
	return at.x>13. and at.x<61. and at.z>38. and at.z<62.

static func ground(x: float,z: float) -> Vector3:
	return Vector3(x,elevation(x),z)

func floor_mesh(land):
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for x in range(13,60):
		for uv in [Vector2(0,0),Vector2(1,0),Vector2(0,1),Vector2(1,0),Vector2(1,1),Vector2(0,1)]:
			var p := ground(x+uv.x,38.5+23*uv.y)
			var slope := elevation(p.x+.5)-elevation(p.x-.5)
			st.set_normal(Vector3(-slope,1,0).normalized())
			st.add_vertex(p)
	var hill := MeshInstance3D.new()
	hill.mesh = st.commit()
	land.add_child(hill)
	return hill

func build(land):
	var stone := "515164"
	for side in [-1,1]:
		for i in 12:
			var x := 16+i*4
			var foot := ground(x,50+side*11.9)
			land.shape(land,foot-Vector3.UP*5,Vector3(6,10.7,3.8),stone,"box")
			land.shape(land,foot,Vector3(5,2.4+sin(i*4.8),3.3),"495867","stone")
			if i%3==0:
				land.shape(land,foot+Vector3.UP*2,Vector3(.58,4,.58),"342730",.6)
				land.pines.append(foot)
		for x in [15,23,31,39,47]:
			var foot := ground(x,50+side*3.1)
			land.blockers.append(Vector3(foot.x,.54,foot.z))
			land.shape(land,foot+Vector3.UP*.48,Vector3(.55,1.3,.55),stone,.8)
			land.shape(land,foot+Vector3.UP*1.24,Vector3(.28,.49,.28),"ffcb78","stone")
		for i in 4:
			var base := ground(47+i*3,50+side*7.8)
			land.blockers.append(Vector3(base.x,1.04,base.z))
			var h := 3.2+i*1.35
			land.shape(land,base+Vector3.UP*h*.5,Vector3(1.45,h,1.45),stone,.82)
			land.shape(land,base+Vector3.UP*h,Vector3(1.8,.4,1.8),"c5954c",1)
		for i in 10:
			var a := i*PI/20
			land.shape(land,Vector3(56,15+6*sin(a),50+side*6*cos(a)),Vector3(2.2,1.52,1.04),"676379").rotation.x=-side*a
		land.shape(land,Vector3(56,11.4,50+side*6),Vector3(2,7.3,1.9),stone)
		land.shape(land,Vector3(56,13,50+side*4.87),Vector3(.18,5.2,1.13),"176569")
		land.shape(land,Vector3(56,10.6,50+side*4.87),Vector3(.22,.24,1.17),"ffcb78")
	# The end of the ridge falls into the vineyards.
	for i in 7:
		land.shape(land,Vector3(61.4,2.9+.3*sin(i*2.),39+i*3.7),Vector3(3.6,10.2,4.4),stone)
		land.shape(land,Vector3(62.4,1.2,38+i*4),Vector3(3.4,6.+2.6*sin(i*4.8),4.2),"495867","stone")
	for i in 3:
		land.shape(land,ORRERY+Vector3.UP*(.004+i*.008),Vector3(4.2-i*.6,.008,4.2-i*.6),"676379" if i!=1 else "c5954c",1)
	for i in 12:
		var a := i*TAU/12
		land.shape(land,ORRERY+Vector3(sin(a)*1.28,.032,cos(a)*1.28),Vector3(.1,.014,.36),"ffcb78").rotation.y = a
	for p in LENSES:
		land.blockers.append(Vector3(p.x,1.04,p.z))
		for j in 3:
			land.shape(land,p+Vector3.UP*(.16+j*.32),Vector3(2.-.38*j,.32,2.-.38*j),stone,.9)

func mount(land):
	for p in LENSES:
		var crystal = land.shape(land,p+Vector3.UP*1.73,Vector3(.76,1.36,.76),"79fff1","stone")
		sparks.append(crystal)
	for i in 3:
		var frame := MeshInstance3D.new()
		var circle := TorusMesh.new()
		circle.inner_radius = 1.48+i*.34
		circle.outer_radius = 1.55+i*.34
		circle.rings = 48
		circle.ring_segments = 6
		frame.mesh = circle
		var brass := StandardMaterial3D.new()
		brass.albedo_color = Color("c5954c")
		brass.metallic = .75
		brass.roughness = .34
		brass.emission_enabled = true
		brass.emission = Color("5a3410")
		frame.material_override = brass
		frame.position = ORRERY+Vector3.UP*3.05
		land.add_child(frame)
		rings.append(frame)
	star = land.shape(land,ORRERY+Vector3.UP*3.05,Vector3(1.23,1.8,1.23),"79fff1","stone")
	tick(0)

func tick(dt):
	clock += dt
	for i in rings.size():
		rings[i].rotation = Vector3(.38+i*.49,clock*(.32+i*.17),.7+i*.37)
	star.rotation.y = clock
	for i in sparks.size():
		sparks[i].rotation.y = clock
		sparks[i].position.y = LENSES[i].y+1.73+.16*sin(clock*1.65+i*PI)

func frame_view(camera: Vector3,focus: Vector3):
	if not upon(focus):
		leaving = false
	var nearest := Geometry3D.get_closest_point_to_segment(star.position,camera,focus)
	var show_orbit := nearest.distance_to(star.position)>2.35 or (star.position-focus).dot(camera-focus)<=0
	star.visible = show_orbit
	for ring in rings:
		ring.visible = show_orbit

func restore(data):
	found = clampi(data.get_value("stars","found",0),0,3)
	choice = clampi(data.get_value("stars","choice",0),0,2) if found==3 else 0
	tracked = not choice and data.get_value("stars","tracked",false)

func store(data):
	data.set_value("stars","found",found)
	data.set_value("stars","choice",choice)
	data.set_value("stars","tracked",tracked)

func refresh(land):
	for i in sparks.size():
		sparks[i].material_override = land.materials["ffcb78" if found & (1<<i) else "79fff1"]
	star.material_override = land.materials["ffcb78" if choice==1 else ("79fff1" if found==3 else "515164")]

func target(here: Vector3):
	if choice or leaving:
		return RETURN
	if found==3:
		return ORRERY
	return LENSES[1] if found==1 or (found==0 and here.x>35) else LENSES[0]

func listen(game):
	for i in 2:
		if not (found & (1<<i)) and game.near(LENSES[i],2.65):
			found |= 1<<i
			game.say(["Alise • La luce guidava le barche nel buio.","Alise • Anche i morti la seguivano. Dove li condurrai?"][i])
			refresh(game.land)

func decide(game,alt):
	if not game.near(ORRERY,3) or game.spirit or found!=3 or choice:
		return false
	tracked = false
	choice = 2 if alt else 1
	game.path.renown += 3
	game.say("Fama +3 • "+gift())
	refresh(game.land)
	game.save()
	return true

func journal():
	if choice:
		return gift()
	if found==3:
		return "Alise • Una luce per due rive. Decidi chi guiderà il faro."
	if found:
		return "Alise • La seconda lente custodisce l’altra metà del messaggio."
	return "Osservatorio • A est del guado, risveglia le due lenti di Alise con Eco."

func gift():
	return "Via dei morti • Schiva si ricarica 0,25 s prima" if choice==2 else "Faro dei vivi • Schivata perfetta cura 5"

func objective(game):
	if choice or leaving:
		return "Osservatorio • Scendi verso il guado"
	if found==3:
		if game.near(ORRERY,3):
			return "T Vivi • Schivata perfetta +5 vita    F Morti • Schiva −0,25 s"
		return "Osservatorio • Porta la luce all’astrolabio"
	return "Osservatorio • K Eco accanto alle lenti   %d/2"%int(found!=0)
