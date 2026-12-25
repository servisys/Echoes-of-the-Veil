extends RefCounted

const GATE = Vector3(1.5,0,68)
const WELL = Vector3(0,0,111)
const SITES = [Vector3(-8,0,79),Vector3(8,0,90),Vector3(-8,0,101)]
const NAMES = ["il forno","la scuola","il mulino"]
const NOTES = [
	"Forno • Il pane era ancora caldo quando suonò la campana.",
	"Scuola • Sul registro, accanto a ogni nome, una piccola barca.",
	"Mulino • Una voce di donna. «Ivo, hai tempo per un solo viaggio!»"
]
const RESIDENTS = ["Toma","Ari","Nilo"]
const ACCOUNTS = [
	"Toma • Spezzai il pane in quattro. Leda ne prese solo due pezzi.",
	"Ari • Elio lasciò un disegno in classe. Un arco tra due pareti rosse.",
	"Nilo • Aprii la chiusa per la barca. Il vento li spinse verso il sale."
]
var heard := 0
var started := false
var found := 0
var choice := 0
var tide := 8.0
var leda: Node3D
var markers := []
var shelter := []
var people := []
const Omen = preload("res://omen.gd")
var surge: MeshInstance3D
var flame: Node3D

func store(data: ConfigFile):
	for key in ["started","found","choice","tide","heard"]:
		data.set_value("valbruma",key,get(key))

func restore(data: ConfigFile):
	started = data.get_value("valbruma","started",false)
	if started:
		found = clampi(data.get_value("valbruma","found",0),0,7)
		if found==7:
			choice = clampi(data.get_value("valbruma","choice",0),0,2)
		if choice:
			heard = clampi(data.get_value("valbruma","heard",0),0,7)
		tide = clampf(data.get_value("valbruma","tide",8.0),0,8)

func build(land):
	leda = land.resident(GATE,2)
	for pos in SITES:
		var marker = land.shape(land,pos+Vector3.UP*1.6,Vector3(.4,.72,.4),"79fff1","stone")
		markers.append(marker)
		# A ring of candles marks the shelter.
		var ring := Node3D.new()
		land.add_child(ring)
		ring.position = pos
		for i in 14:
			var a := i*TAU/14.+.13*sin(i*5.)
			var foot := Vector3(sin(a),0,cos(a))*2.9
			var tall := .24+.1*sin(i*2.3)
			land.shape(ring,foot+Vector3.UP*tall*.5,Vector3(.12,tall,.12),"e8dcc0",1)
			preload("res://hearth.gd").flame(ring,foot+Vector3.UP*tall,Vector2(.22,.46),"warm",true)
		land.scenery.settle(ring,false)
		shelter.append(ring)
	for i in 3:
		var villager = land.resident(SITES[i],3+i)
		villager.rotation.y = -signf(SITES[i].x)*PI/2
		people.append(villager)
	flame = preload("res://hearth.gd").flame(land,WELL+Vector3.UP*.95,Vector2(1.3,2.),"cold")
	surge = Omen.field(land,Vector3(0,.075,90),17.,Omen.COLD)
	surge.material_override.set_shader_parameter("pattern",7)
	surge.material_override.set_shader_parameter("axis",Vector2(13.5/17.,1.))

func refresh(game):
	var active: bool = game.phase==4 and not game.spirit
	leda.visible = active and choice==0
	flame.visible = active and found==7 and choice!=1
	surge.hide()
	for i in 3:
		markers[i].visible = active and started and (choice==2 or not (found & (1<<i)))
		shelter[i].visible = active and bool(found & (1<<i)) and choice!=1
		people[i].visible = active and choice==1

func target(game) -> Vector3:
	if not started:
		return GATE
	if found==7:
		return WELL
	var best: Vector3
	var distance := INF
	for i in 3:
		var d: float = game.hero.position.distance_to(SITES[i])
		if not (found & (1<<i)) and d<distance:
			distance = d
			best = SITES[i]
	return best

func objective(game):
	if not started:
		return "Valbruma   •   T   Parla con Leda a sud del guado"
	if choice:
		return "Valbruma rivive   •   Colpo +5" if choice==1 else "Il pozzo custodisce i nomi   •   Eco cura 10"
	if found==7:
		if game.near(WELL,3):
			return "T   Richiama gli abitanti (+5 colpo)   •   F   Lasciali riposare (+10 cura Eco)"
		return "Valbruma   •   Raggiungi il pozzo dei nomi a sud"
	var i := SITES.find(target(game))
	var text: String = "K   Usa Eco presso "+NAMES[i]
	if exposed(game):
		text += "   •   Onda tra %.1f s   •   Scatta o cerca l’oro"%tide
	return text

func witness(game) -> int:
	if choice and not game.spirit:
		for i in 3:
			if game.near(SITES[i],3):
				return i
	return -1

func interact(game,alt):
	var index := witness(game)
	if index>=0:
		var old := heard
		heard |= 1<<index
		game.say(ACCOUNTS[index])
		if heard==7 and old!=7:
			game.path.renown += 3
			game.say(ACCOUNTS[index]+"   •   Fama +3")
		return true
	if game.phase!=4 or game.spirit or choice:
		return false
	if game.near(GATE,3):
		started = true
		game.say("Leda • Ivo è tornato senza i miei figli. Ascolta i muri con Eco." if game.fate==1 else "Leda • Ivo aspetta ancora i miei figli. Ascolta i muri con Eco.")
		return true
	if started and game.near(WELL,3):
		if found!=7:
			game.say("Il pozzo tace. Mancano ancora dei nomi.")
		else:
			choice = 2 if alt else 1
			game.path.renown += 5
			game.say("Leda • Ora posso dormire.   Fama +5" if alt else "Leda • Sento i loro passi sulla strada.   Fama +5")
		return true
	return false

func listen(game):
	if not started or choice:
		return
	for i in 3:
		if game.near(SITES[i],3) and not (found & (1<<i)):
			found |= 1<<i
			game.say(NOTES[i])
			game.chime()
			refresh(game)
			return

func exposed(game):
	if not started or choice or game.spirit or game.hero.position.z<73 or game.hero.position.z>107:
		return false
	for i in 3:
		if found & (1<<i) and game.near(SITES[i],3):
			return false
	return true

func tick(game,dt):
	if not started or choice or game.spirit or game.hero.position.z<65:
		surge.hide()
		return
	for marker in markers:
		marker.rotation.y += dt
	tide -= dt
	Omen.ripen(surge,tide<.85 and tide>0,1.-tide/.85)
	if tide>0:
		return
	tide = 8.0 if game.stage==3 else 6.0
	if exposed(game) and game.guard<=0:
		game.health -= 24
		if game.health<=0:
			game.forms.reset()
			game.cancel_motion()
			game.health = 100
			game.passage.begin(game,GATE)
			game.refresh()
		else:
			game.say("La piena dei ricordi ti travolge. Vita −24")
		game.save()

func journal(game):
	if not started:
		return ""
	var lines := ["VALBRUMA   •   Il registro dei sommersi"]
	for i in 3:
		if found & (1<<i):
			lines.append(NOTES[i])
	if found==7:
		lines.append("La campana chiamava i bambini all’ultima barca. Il pozzo ne ricorda i nomi.")
	if choice:
		lines.append(objective(game))
		lines.append("TESTIMONIANZE   •   Ascolta il forno, la scuola e il mulino   •   %d/3"%[int(bool(heard&1))+int(bool(heard&2))+int(bool(heard&4))])
		for i in 3:
			if heard & (1<<i):
				lines.append(ACCOUNTS[i])
	return "\n".join(lines)
