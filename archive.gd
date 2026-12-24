extends RefCounted

const CENTER = Vector3(0,0,-1000)
const SITES = [Vector3(-6,0,-995),Vector3(6,0,-995),Vector3(0,0,-1008)]
const ALTAR = CENTER
const NAMES = ["Nera","Elio","Leda"]
const LINES = ["Nera • La mia voce si nasconde tra i raggi del giorno.","Elio • Mi sveglio quando il cielo si riempie di stelle.","Leda • Cerco i miei figli."]
var room: Node3D
var lights := []
var notes := 0
var choice := 0
var clock := 0.

func inside(game) -> bool:
	return absf(game.hero.position.z-CENTER.z)<60.

func entrance(game) -> bool:
	return game.salt.complete and not choice and not game.spirit and game.near(game.land.ABBEY,8.)

func store(data):
	data.set_value("archive","notes",notes)
	data.set_value("archive","choice",choice)

func restore(game,data):
	if game.salt.complete:
		notes = clampi(data.get_value("archive","notes",0),0,3)
		if notes==3:
			choice = clampi(data.get_value("archive","choice",0),0,2)
	if inside(game):
		if game.spirit or not game.salt.complete or choice:
			game.hero.position = game.land.ABBEY
		else:
			game.hero.position = walk(game.hero.position)

func walk(p: Vector3):
	return CENTER+Vector3(clampf(p.x,-9,9),0,clampf(p.z-CENTER.z,-11,11))

func build(land):
	room = Node3D.new()
	land.add_child(room)
	land.shape(room,CENTER-Vector3.UP*.25,Vector3(42,.5,46),"363145")
	land.shape(room,CENTER,Vector3(3,.014,27),"882f46")
	for side in [-1,1]:
		land.shape(room,CENTER+Vector3.RIGHT*side*1.52,Vector3(.09,.02,27),"bf914b")
		for i in 7:
			var p := CENTER+Vector3(17*side,0,6*i-18)
			land.shape(room,p+Vector3.UP*5,Vector3(1.6,10,1.6),"555574",.75)
			for y in [.6,6.6,9.7]:
				land.shape(room,p+Vector3.UP*y,Vector3(1.84,.22,1.84),"bc8b54",1)
			land.shape(room,p+Vector3(-side*.91,3,0),Vector3(.33,1.56,.33),"ffcb78","stone")
			land.shape(room,p+Vector3(-side*8,11,0),Vector3(18,.6,.7),"685775").rotation.z = -side*.36
		for i in 8:
			var p := CENTER+Vector3(i*4-14,0,side*19)
			land.shape(room,p+Vector3.UP*4,Vector3(3.9,8,.6),"432c38")
			for j in 6:
				land.shape(room,p+Vector3(0,.52+j*1.16,-side*.37),Vector3(3.84,.13,.43),"ab7547")
			land.shape(room,p+Vector3(0,5,-side*.48),Vector3(1.4,5,.06),"812a45")
			land.shape(room,p+Vector3(0,5,-side*.54),Vector3(.64,.64,.06),"ffcb78").rotation.z = PI/4
	for i in 4:
		var p: Vector3 = SITES[i] if i<3 else ALTAR
		land.shape(room,p,Vector3(3.6,.045,3.6),"caa65a",1)
		land.shape(room,p+Vector3.UP*.02,Vector3(3.35,.04,3.35),"463a54",1)
		var bell := Node3D.new()
		room.add_child(bell)
		bell.position = p
		lights.append(bell)
		land.shape(bell,Vector3.UP*1.96,Vector3(1.36,1.34,1.36),"b87c34",.49)
		land.shape(bell,Vector3.UP*2.7,Vector3(.48,.49,.48),"edc17d","sphere")
		land.shape(bell,Vector3.UP*1.24,Vector3(1.52,.17,1.52),"ffcb78",1)
		land.shape(bell,Vector3.UP*.98,Vector3(.39,.5,.39),"79fff1","sphere")

func refresh(game):
	if inside(game) and not room:
		build(game.land)
	if room:
		room.visible = inside(game)
		for i in lights.size():
			lights[i].visible = i>=notes and (i<3 or notes==3)
			lights[i].scale = Vector3.ONE*(1. if i==notes else .58)

func tick(dt):
	clock += dt
	for i in lights.size():
		lights[i].position.y = .17*sin(clock*2.+i)
		lights[i].rotation.z = .12*sin(clock*3+i)

func target():
	return SITES[notes] if notes<3 else ALTAR

func moon(game):
	return notes==1 or (notes==2 and game.village.choice==2)

func caption(game):
	if notes==3:
		return "Altare   •   T   Custodia (−3 danni subiti)   •   F   Canto (+8 Eco)"
	var clue: String = ["giorno","stelle","alba" if game.village.choice==1 else "notte"][notes]
	return "%s canta di %s   •   T   Sole   •   F   Luna   •   %d/3"%[NAMES[notes],clue,notes]

func journal():
	if choice:
		return "ARCHIVIO   •   "+("Custodia, −3 danni subiti" if choice==1 else "Canto, +8 potenza Eco")
	return "ARCHIVIO   •   T alla campana dell’abbazia. Voci accordate %d/3"%notes

func leave(game):
	game.hero.position = game.land.ABBEY
	game.facing = Vector3.BACK
	game.yaw = PI
	game.hero.rotation.y = PI
	game.cancel_motion()

func interact(game,alt):
	if not inside(game):
		if not entrance(game) or alt:
			return false
		game.hero.position = CENTER+Vector3.BACK*10
		game.yaw = 0
		game.hero.rotation.y = 0
		game.facing = Vector3.FORWARD
		game.cancel_motion()
		game.say("Archivio • Segui Orienta e accorda le tre campane.")
	elif not game.near(target(),2.8):
		game.say("Avvicinati alla meta con Orienta. Dal Diario puoi uscire.")
	elif notes==3:
		choice = 2 if alt else 1
		game.path.renown += 4
		leave(game)
		game.say("Fama +4 • "+journal())
	elif alt!=moon(game):
		game.say(LINES[notes] if notes!=2 else ("Leda • Cerco il sole." if not moon(game) else "Leda • Cerco la luna."))
	else:
		game.say(NAMES[notes]+" • La mia voce è tornata.")
		notes += 1
	return true

func frame_view(camera: Vector3,focus: Vector3) -> Vector3:
	var result := camera
	for axis in [0,2]:
		var limit := 15. if axis==0 else 17.
		var distance: float = result[axis]-CENTER[axis]
		if absf(distance)>limit:
			var edge: float = CENTER[axis]+signf(distance)*limit
			result = focus.lerp(result,(edge-focus[axis])/(result[axis]-focus[axis]))
	for i in lights.size():
		var p: Vector3 = lights[i].position+Vector3.UP*1.7
		var point := Geometry3D.get_closest_point_to_segment(p,result,focus)
		var behind := (p-focus).dot(result-focus)>0 and p.distance_squared_to(point)<1.9
		lights[i].visible = not behind and i>=notes and (i<3 or notes==3)
	return result
