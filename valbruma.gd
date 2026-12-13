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
var started := false
var found := 0
var choice := 0
var tide := 8.0
var leda: Node3D
var markers := []
var shelter := []
var people := []
var surge: Node3D
var flame: Node3D

func store(data: ConfigFile):
	for key in ["started","found","choice","tide"]:
		data.set_value("valbruma",key,get(key))

func restore(data: ConfigFile):
	started = data.get_value("valbruma","started",false)
	if started:
		found = clampi(data.get_value("valbruma","found",0),0,7)
		if found==7:
			choice = clampi(data.get_value("valbruma","choice",0),0,2)
		tide = clampf(data.get_value("valbruma","tide",8.0),0,8)

func build(land):
	leda = land.figure(GATE,"684e83","79fff1")
	land.shape(leda,Vector3.UP*2.35,Vector3.ONE*0.24,"ffcb78").rotation.z = PI/4
	for pos in SITES:
		var marker = land.shape(land,pos+Vector3.UP*1.6,Vector3.ONE*0.42,"79fff1")
		marker.rotation_degrees = Vector3(45,0,45)
		markers.append(marker)
		var ring = land.shape(land,pos+Vector3.UP*0.09,Vector3(6,0.015,6),"ffcb78",1)
		land.shape(ring,Vector3.UP*0.7,Vector3(0.96,1,0.96),"39414a",1)
		shelter.append(ring)
	for i in 3:
		var villager = land.figure(SITES[i],["994a3a","316a62","857645"][i],"ffcb78")
		villager.rotation.y = -signf(SITES[i].x)*PI/2
		people.append(villager)
	flame = land.shape(land,WELL+Vector3.UP*1.6,Vector3(0.76,1.3,0.76),"79fff1",0)
	surge = land.shape(land,Vector3(0,0.065,90),Vector3(27,0.01,34),"ff554d")

func refresh(game):
	var active: bool = game.phase==4 and not game.spirit
	leda.visible = active and choice==0
	flame.visible = active and found==7 and choice!=1
	surge.hide()
	for i in 3:
		markers[i].visible = active and started and not (found & (1<<i))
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
		return "Valbruma   •   E   Parla con Leda a sud del guado"
	if choice:
		return "Valbruma rivive   •   Colpo +5" if choice==1 else "Il pozzo custodisce i nomi   •   Eco cura 10"
	if found==7:
		if game.near(WELL,3):
			return "E   Richiama gli abitanti (+5 colpo)   •   F   Lasciali riposare (+10 cura Eco)"
		return "Valbruma   •   Raggiungi il pozzo dei nomi a sud"
	var i := SITES.find(target(game))
	var text: String = "K   Usa Eco presso "+NAMES[i]
	if exposed(game):
		text += "   •   Onda tra %.1f s   •   Scatta o cerca l’oro"%tide
	return text

func interact(game,alt):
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
	surge.visible = tide<0.85 and tide>0
	if tide>0:
		return
	tide = 8.0 if game.stage==3 else 6.0
	if exposed(game) and game.guard<=0:
		game.health -= 24
		if game.health<=0:
			game.hero.position = GATE
			game.forms.reset()
			game.health = 100
			game.say("Leda • Ti ho trovato al limitare del bosco.")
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
	return "\n".join(lines)
