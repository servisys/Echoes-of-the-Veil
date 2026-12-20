extends RefCounted

const TRACKS = [Vector3(-1.6,0,-5),Vector3(1.7,0,-16),Vector3(-1.8,0,-27)]
const LINES = ["Mira • La volpe correva verso l’abbazia. Segui le sue orme.",
	"Una voce • Brina vegliava sui custodi, anche dopo la morte.",
	"Una voce • Ogni notte portava loro un frammento di luce.",
	"Brina • Ora le loro ombre dormono. Posso restare con te?"]
const GIFTS = ["","Alba • Il terzo colpo cura 6 vita","Notte • Il terzo colpo riduce di 0,75 s la ricarica di Eco"]
var step := 0
var bond := 0
var fox: Node3D
var body: Node3D
var tail: Node3D
var paws := []
var trace: Node3D
var time := 0.
var stride := 0.

func restore(data):
	step = clampi(data.get_value("brina","step",0),0,4)
	if step==4:
		bond = clampi(data.get_value("brina","bond",0),0,2)

func store(data):
	data.set_value("brina","step",step)
	data.set_value("brina","bond",bond)

func target(g) -> Vector3:
	return g.land.MIRA if step==0 else TRACKS[mini(step-1,2)]

func choosing(g):
	return g.feather and not g.spirit and not bond and step==4 and g.near(target(g),3)

func interact(g,alt):
	if not g.feather or g.spirit or bond:
		return false
	if not step and not alt and g.near(g.land.MIRA):
		step = 1
		g.say(LINES[0])
	elif choosing(g):
		bond = 2 if alt else 1
		g.path.renown += 3
		g.say("Fama +3 • "+GIFTS[bond])
		g.impact.sparks(g.land,fox.position,Color("79fff1"))
	else:
		return false
	return true

func listen(g):
	if not g.feather or step<1 or step>3 or not g.near(target(g),3):
		return
	g.say(LINES[step])
	g.impact.sparks(g.land,target(g),Color("79fff1"))
	step += 1
	refresh(g)

func guide(g,q):
	if step==0:
		return q.step(g,"Le orme di Brina",target(g),4,"Porta la Piuma a Mira","T Parla con Mira della volpe",[KEY_E],"Mira riconosce la Piuma del Vespro. Parla con lei al borgo per trovare la volpe dei custodi.")
	if step==4:
		return q.step(g,"Il patto di Brina",target(g),3,"Torna da Brina all’ultima traccia","Scelta definitiva • T Alba +6 vita • F Notte −0,75 s Eco",[KEY_E,KEY_F],"Scegli un legame permanente con Brina. "+GIFTS[1]+". "+GIFTS[2]+".")
	return q.step(g,"Le orme di Brina",target(g),3,"Segui Brina • Traccia %d/3"%step,"K Usa Eco sulle orme di Brina",[KEY_K],LINES[step-1]+" Usa Eco sulle impronte turchesi. Hai trovato %d tracce su 3."%(step-1))

func build(land):
	fox = Node3D.new()
	land.add_child(fox)
	body = Node3D.new()
	fox.add_child(body)
	var fur := "e7f6ff"
	var shadow := "538299"
	var black := "272544"
	land.shape(body,Vector3(0,.52,0),Vector3(.44,.46,1.04),shadow,"sphere")
	land.shape(body,Vector3(0,.65,-.29),Vector3(.5,.57,.53),fur,"sphere")
	land.shape(body,Vector3(0,.91,-.48),Vector3(.52,.46,.54),fur,"sphere")
	land.shape(body,Vector3(0,.84,-.74),Vector3(.27,.2,.29),fur,"stone")
	land.shape(body,Vector3(0,.87,-.89),Vector3(.1,.076,.075),black,"stone")
	for side in [-1,1]:
		land.shape(body,Vector3(.18*side,1.17,-.46),Vector3(.22,.38,.2),shadow,0).rotation.z = -.26*side
		land.shape(body,Vector3(.18*side,1.17,-.52),Vector3(.14,.28,.13),"79fff1",0).rotation.z = -.26*side
		land.shape(body,Vector3(.137*side,.96,-.69),Vector3(.1,.068,.07),black,"sphere")
		land.shape(body,Vector3(.137*side,.96,-.72),Vector3(.046,.05,.04),"79fff1","sphere")
		for end in [-1,1]:
			var leg := Node3D.new()
			fox.add_child(leg)
			paws.append(leg)
			leg.position = Vector3(.138*side,.47,.3*end)
			land.shape(leg,Vector3(0,-.11,0),Vector3(.165,.37,.22),fur,"sphere")
			land.shape(leg,Vector3(0,-.32,0),Vector3(.095,.28,.12),black,1)
			land.shape(leg,Vector3(0,-.42,-.038),Vector3(.145,.105,.2),"79fff1","stone")
	tail = Node3D.new()
	body.add_child(tail)
	tail.position = Vector3(0,.48,.37)
	land.shape(tail,Vector3(0,.16,.44),Vector3(.38,.4,1.08),fur,"sphere").rotation.x = -.35
	land.shape(tail,Vector3(0,.36,.91),Vector3(.31,.43,.32),"79fff1",0).rotation.x = 1.08
	trace = Node3D.new()
	land.add_child(trace)
	for i in 4:
		var pad := Vector3(.18 if i%2 else -.18,.07,.8-.44*i)
		land.shape(trace,pad,Vector3(.22,.04,.19),"79fff1","sphere")
		for toe in [-1,0,1]:
			land.shape(trace,pad+Vector3(toe*.098,0,-.17+.04*absf(toe)),Vector3(.08,.04,.112),"79fff1","sphere")
	land.shape(trace,Vector3(0,1.56,0),Vector3(.24,.54,.24),"ffcb78","stone")

func refresh(g):
	if not fox and g.feather and step:
		build(g.land)
		fox.position = g.hero.position+Vector3.RIGHT
	if not fox:
		return
	fox.visible = not g.spirit and not g.archive.inside(g)
	trace.visible = fox.visible and step<4
	trace.position = target(g)

func tick(g,dt):
	if not fox or not fox.visible:
		return
	time += dt
	trace.position.y = .035+.035*sin(time*4)
	var hero: Vector3 = g.hero.position
	var goal := hero+Vector3(1.28,0,.7).rotated(Vector3.UP,g.yaw)
	if not bond:
		var track := target(g)
		var offset := Vector3.RIGHT.rotated(Vector3.UP,g.yaw)*1.5
		goal = hero.move_toward(track,4.6)+offset
		if hero.distance_to(track)<5.:
			goal = track+Vector3.RIGHT*(1.65 if track.x<0 else -1.65)
	if fox.position.distance_to(hero)>13:
		fox.position = hero
	var before := fox.position
	fox.position = before.move_toward(goal,dt*7.2)
	var move := fox.position-before
	var running := move.length()>.001
	var look := move if running else hero-fox.position
	if not bond and not running and hero.distance_to(target(g))>5.:
		look = target(g)-fox.position
	if Vector2(look.x,look.z).length()>.01:
		fox.rotation.y = lerp_angle(fox.rotation.y,atan2(-look.x,-look.z),minf(dt*10,1.))
	stride += move.length()*2.9
	var gait := sin(stride) if running else 0.
	for i in 4:
		paws[i].rotation.x = gait*(.83 if i in [0,3] else -.83)
	fox.position.y = goal.y
	body.position.y = .07*absf(gait)+.018*sin(time*3)
	tail.rotation.y = sin(time*3.5)*.37
	tail.rotation.x = -.24+.14*cos(time*4)
