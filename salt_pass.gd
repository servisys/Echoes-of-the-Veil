extends RefCounted

const STONES = [Vector3(-7,0,139),Vector3(7,0,159)]
const WALLS = [130.0,150.0]
const ALTAR = Vector3(0,0,175)
const HALF_GAP = 2.45
var found := 0
var complete := false
var clock := 0.0
var seals := []
var curtains := []
var wisps := []
var arch: Node3D
var lock: Node3D
var wind: Node3D

func store(data):
	data.set_value("salt","found",found)
	data.set_value("salt","complete",complete)

func restore(data):
	found = clampi(data.get_value("salt","found",0),0,3)
	complete = found==3 and data.get_value("salt","complete",false)

func build(land):
	lock = Node3D.new()
	land.add_child(lock)
	for i in 3:
		storm(land,lock,Vector3(0,6.+i,120.2+i*3.),Vector3(50,12.+i*2.,.1),.8+i*.12,.12)
	for i in 2:
		var gem = land.shape(land,STONES[i]+Vector3.UP*1.7,Vector3(.68,1.1,.68),"79fff1","stone")
		seals.append(gem)
		var wisp = land.shape(land,STONES[i],Vector3.ONE*.32,"ffcb78","sphere")
		wisps.append(wisp)
		var gate := Node3D.new()
		land.add_child(gate)
		gate.position.z = WALLS[i]
		for s in [-1,1]:
			storm(land,gate,Vector3(s*(12+HALF_GAP),1.7,0),Vector3(24,3.4,.1),.85)
			storm(land,gate,Vector3(s*(12+HALF_GAP),1.1,.7),Vector3(24,2.2,.1),.6)
			land.shape(gate,Vector3(s*HALF_GAP,1.,0),Vector3(.13,2.,.13),"392b30",1)
			land.shape(gate,Vector3(s*HALF_GAP,2.02,0),Vector3(.44,.2,.44),"353038",1.5)
			preload("res://hearth.gd").flame(gate,Vector3(s*HALF_GAP,2.08,0),Vector2(.62,1.15))
		curtains.append(gate)
	# The same wind shuts the four breaches of the cliffs.
	wind = Node3D.new()
	land.add_child(wind)
	for g in land.terra.Sale.GATES:
		for k in 2:
			var sheet := Node3D.new()
			wind.add_child(sheet)
			sheet.position = Vector3(g.x*(15.+k*3.),0,g.y)
			sheet.rotation.y = PI*.5
			storm(land,sheet,Vector3(0,3.+k,0),Vector3(11,6.+k*2.,.1),.95,.2)
	arch = land.shape(land,ALTAR+Vector3.UP*2.7,Vector3(1.2,1.8,1.2),"ffcb78","stone")

func storm(land,parent: Node3D,at: Vector3,size: Vector3,body: float,heat:=.8):
	var veil = land.shape(parent,at,size,"67414c")
	var material := ShaderMaterial.new()
	material.shader = preload("res://salt_wind.gdshader")
	material.set_shader_parameter("grain",land.scenery.lit.get_shader_parameter("grain"))
	material.set_shader_parameter("body",body)
	material.set_shader_parameter("heat",heat)
	veil.material_override = material
	veil.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func refresh(game):
	var active: bool = game.village.choice!=0 and not game.spirit
	game.land.south_limit = 181 if game.village.choice else 118
	lock.visible = not game.village.choice
	arch.visible = active and found==3
	# When both voices are home the wind drops and the breaches open.
	game.land.terra.calm = complete and active and not game.party
	wind.visible = not complete
	for i in 2:
		var taken := bool(found & (1<<i))
		seals[i].visible = active and not taken and (i==0 or found>0)
		wisps[i].visible = active and taken and not complete
		curtains[i].visible = active and not taken

func tick(game,dt,previous: Vector3):
	if not game.village.choice or game.spirit:
		return
	var dust := smoothstep(112,131,game.hero.position.z)
	game.land.atmosphere.fog_light_color = game.land.mist.lerp(Color("6a5350"),dust)
	game.land.atmosphere.ambient_light_color = game.land.fill.lerp(Color("b8a7a2"),dust)
	clock += dt
	var here: Vector3 = game.hero.position
	arch.rotation.y = clock
	for i in 2:
		seals[i].rotation.y = clock
		var angle := clock*1.7+i*PI
		wisps[i].position = here+Vector3(sin(angle),1.65+.24*sin(angle*2),cos(angle))
		if not curtains[i].visible:
			continue
		var x := 7*sin(clock*.81+i*PI)
		curtains[i].position.x = x
		# Outbound travel is always free. Sweep forward movement across the plane.
		if previous.z<WALLS[i] and here.z>=WALLS[i] and game.rush<=0:
			var crossing := previous.lerp(here,(WALLS[i]-previous.z)/(here.z-previous.z))
			if absf(crossing.x-x)>HALF_GAP:
				game.hero.position.z = WALLS[i]-1.2
				game.say("Vento di sale • Passa tra le luci o usa Schiva")

func target(game) -> Vector3:
	if complete:
		return ALTAR if game.hero.position.z>118 else game.land.ABBEY
	for i in 2:
		if found & (1<<i):
			continue
		if game.hero.position.z<WALLS[i]:
			return Vector3(curtains[i].position.x,0,WALLS[i]+.5)
		return STONES[i]
	return ALTAR

func objective(game):
	if complete:
		if game.near(game.land.MIRA):
			return "F   Carro per il Passo del Sale   •   T   Riposa"
		if game.hero.position.z>118:
			return "F   Carro per il borgo di Mira" if game.near(ALTAR) else "Raggiungi l’arco del Sale per tornare da Mira"
		if game.archive.choice:
			return "Archivio concluso   •   B   Diario e attività libere"
		return "Archivio   •   Raggiungi la campana a nord e usa T"
	if game.hero.position.z<118:
		return "Oltre il pozzo   •   Segui le voci nel Passo del Sale"
	if found==3:
		return "T   Accompagna le due luci all’arco in fondo al passo"
	var i := 1 if found & 1 else 0
	if game.hero.position.z<WALLS[i]:
		return "Vento di sale   •   Passa tra le luci dorate o usa Schiva"
	return "K   Eco presso la pietra di "+("Nera" if i==0 else "Elio")

func listen(game):
	if not game.village.choice or complete:
		return
	var i := 1 if found & 1 else 0
	if found==0 and game.near(STONES[1],3):
		game.say("Elio • Trova prima mia sorella alla pietra a nord.")
	if found!=3 and game.near(STONES[i],3):
		found |= 1<<i
		game.say("Nera • Ho tenuto stretta la mano di Elio." if i==0 else "Elio • Mamma ci aspetta sotto l’arco.")
		refresh(game)

func interact(game,alt):
	if game.spirit or not game.village.choice:
		return false
	if complete and alt and (game.near(ALTAR) or game.near(game.land.MIRA)):
		# Ivo's cart covers the road between the arch and the village.
		game.ride.drive(game,0 if game.near(game.land.MIRA) else 4,4 if game.near(game.land.MIRA) else 0)
		return true
	if not complete and game.near(ALTAR) and found==3:
		complete = true
		refresh(game)
		game.path.renown += 3
		game.heal(100)
		game.say("Le due luci hanno trovato Leda. Fama +3 • Il vento cala: le brecce del passo sono aperte")
		return true
	return false

func journal(game):
	if complete:
		return "Nera ed Elio sono tornati a casa." if game.village.choice==1 else "Nera ed Elio riposano con Leda oltre il Velo."
	return "PASSO DEL SALE   •   Voci ritrovate %d/2"%(int(bool(found&1))+int(bool(found&2)))
