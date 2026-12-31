extends "res://hearts/heart.gd"

# Ladro: he takes a body apart. Three weak points are opened one by one, each
# from its own place and at its own risk, and the last blow does what the open
# ones allow. A feint or the shadow gives him the back of the enemy.
const POINTS := {"gola":["Gola","knife","ff5a6a"],"fianco":["Fianco","crosshairs","ffb060"],"tendine":["Tendine","link-variant","8fe0ff"]}
const PAGE := {
	"heart":["Punti deboli","Fagli perdere le tue tracce, apri gola, fianco e tendine, poi chiudi. Il colpo finale fa cose diverse secondo quali punti hai aperto."],
	"specs":{"assassino":"I punti aperti dall’ombra restano aperti il doppio e non costano. Con tutti e tre, il Colpo mortale uccide chi è sotto un quarto di vita.","avvelenatore":"Ogni punto aperto è una via per il veleno. Il Colpo mortale non li chiude: fa correre tutto il veleno insieme.","ombra":"Quando sparisci o fingi, un doppio resta al tuo posto e prende i colpi. Il Colpo mortale parte anche da lui."},
	"world":"Per 25 secondi i nemici ti notano solo da vicino.",
	"res":["Energia","flash","ffe070","energia",10.],
	"J":["stoccata","Stoccata","knife","c8a8ff",1,"colpo",28.,0.,0.,1.,3.2,{},[],"Costa 28 energia. Alle spalle, o dall’ombra, fa molto più male.","tienilo sotto pressione",[]],
	"K":["mortale","Colpo mortale","fencing","ffce5a",1,"fine",30.,1.,0.,1.,3.4,{},[],"Usa i punti aperti, tutti insieme. Gola: gli toglie la voce. Fianco: ferisce il doppio. Tendine: lo inchioda e torni nell’ombra.","i punti sono aperti",[]],
	"arts":[
		["gola","Taglio alla gola","knife","ff5a6a",2,"segno",25.,0.,0.,1.,3.2,{},[],"Solo alle spalle o dall’ombra: apre la Gola per 12 secondi.","è di spalle: apri la gola",[]],
		["fianco","Affondo al fianco","crosshairs","ffb060",4,"segno",25.,0.,0.,1.,3.2,{},[],"Solo di fronte: apre il Fianco per 12 secondi, ma per 2 secondi subisci di più.","apri il fianco",[]],
		["sparire","Sparire","ghost","b8b0ff",6,"difesa",0.,18.,0.,0.,0.,{},[],"Per 3 secondi nessuno ti vede e i colpi ti mancano. La prossima mossa parte dall’ombra: metà più forte.","sparisci adesso",["pericolo"]],
		["tendine","Taglio al tendine","link-variant","8fe0ff",8,"segno",25.,0.,0.,1.,3.2,{},[["rallenta",.4,6.]],"Da dovunque: apre il Tendine per 12 secondi e lo rallenta.","apri il tendine",[]],
		["finta","Finta","drama-masks","ffe0a0",3,"controllo",10.,7.,0.,0.,8.,{},[],"Il nemico colpisce dove non sei: per 2 secondi e mezzo ti dà le spalle.","fagli voltare le spalle",[]],
		["fumo","Cortina di fumo","mushroom","d8d0c0",10,"slancio",15.,24.,0.,0.,0.,{},[],"Per 6 secondi, dentro la nube di 4 metri, sei sempre nell’ombra.","combatti dentro il fumo",[]]],
	"faces":{"finta_l":["Ti cerca altrove","drama-masks","ffe0a0"]}}
var points := {}
var turned := {}
var hidden := 0.
var sneaking := 0.
var ghost_ := {}
var backs := 0

func start(_c):
	points.clear()
	turned.clear()
	hidden = 0.

func weapon() -> float: return .85
func quiet() -> float: return .3 if sneaking>0. else 1.

func shadow() -> bool: return hidden>0. or c.within("fumo",g.hero.position)
func rear(f) -> bool: return f!=null and (turned.has(f.key) or shadow() or behind(f))
func opened(k) -> Array: return points.get(k,{}).keys()
func price(id,n) -> float: return 0. if spec=="assassino" and shadow() and id in POINTS else n

func block(id) -> String:
	var f = g.battle_bar.current()
	match id:
		"gola": if f and not rear(f): return "Solo alle spalle, o dall’ombra"
		"fianco": if f and rear(f) and not shadow(): return "Solo di fronte"
		"mortale": if f and opened(f.key).is_empty(): return "Prima apri un punto debole"
	return ""

func out(m: float) -> float:
	# The first gesture out of the shadow counts more, and ends it.
	if hidden>0.:
		hidden = 0.
		return m*1.5
	return m

func does(id,k):
	var f = foe(k)
	var back := rear(f)
	if back and id in ["stoccata","gola","mortale"]: backs += 1
	match id:
		"stoccata": hit(k,out(.75*(1.45 if back else 1.)),"ferro")
		"gola","fianco","tendine":
			var list: Dictionary = points.get_or_add(k,{})
			list[id] = 24. if spec=="assassino" and shadow() else 12.
			if id=="fianco": c.buff("frail.fianco",2.,.25)
			hit(k,out({"gola":.7,"fianco":.95,"tendine":.5}[id]),"ferro")
			if f: pop(f,POINTS[id][0]+" aperta" if id=="gola" else POINTS[id][0]+" aperto",POINTS[id][2])
			if spec=="avvelenatore": c.dot(k,"veleno."+id,.2,10,1.2,"natura")
		"mortale": finish(f,k,back)
		"sparire":
			hidden = 3.
			leave_double()
			c.fx("burst",g.hero.position,"ombra",1.6)
		"finta":
			turned[k] = 2.6
			if f and not grave(f): f.stagger()
			pop(f,"Dov’è?","ffe0a0")
			leave_double()
		"fumo": c.zone("fumo",g.hero.position,4.,6.,99.,"ombra")

func leave_double():
	if spec=="ombra":
		for m in c.company("doppio_l"): c.part(m)
		ghost_ = c.summon("doppio_l",{"look":"double","pos":g.hero.position,"left":6.,"hp":40.,"still":true,"reach":2.8,"power":.2,"every":1.2,"tag":"ombra","tint":"8f7bff"})

func finish(f,k,back: bool):
	var list := opened(k)
	var m := .8+.45*list.size()
	if "fianco" in list: m *= 1.7
	if back: m *= 1.2
	m = out(m)
	if spec=="avvelenatore":
		var sum := 0.
		for id in list: sum += c.ripen(k,"veleno."+id)
		hit(k,m*.45+sum*1.5,"natura")
		for id in list:
			if g.foes.has(k): c.dot(k,"veleno."+id,.2,10,1.2,"natura")
	else:
		if spec=="assassino" and list.size()==3 and f and not boss(f) and Rules.share(g,f)<.25: m = 40.
		points.erase(k)
		hit(k,m,"ferro")
		if ghost_ in c.minions: c.later(.25,func(): hit(k,m*.5,"ombra"))
	g.heft.kick(g.camera,.25+.15*list.size(),g.facing)
	if not g.foes.has(k): return
	if "gola" in list: d.hold(g,f,"muto",4.)
	if "tendine" in list:
		d.hold(g,f,"radicato",3.)
		hidden = 2.

func fooled(f,_h) -> bool:
	if hidden>0. or c.within("fumo",g.hero.position) and randf()<.5:
		pop(f,"Non ti trova","b8b0ff")
		return true
	if turned.has(f.key): return true
	if ghost_ in c.minions and spec=="ombra" and randf()<.7:
		c.hurt(ghost_,10.)
		return true
	return false

func tick(_c,dt):
	hidden = maxf(0.,hidden-dt)
	sneaking = maxf(0.,sneaking-dt) if not d.fighting else 0.
	for k in turned.keys():
		turned[k] -= dt
		if turned[k]<=0. or not g.foes.has(k): turned.erase(k)
		else:
			var a: Node3D = g.foes[k].actor
			var way := flat(a.position-g.hero.position)
			a.rotation.y = rotate_toward(a.rotation.y,atan2(-way.x,-way.z),dt*14.)
	for k in points.keys():
		if not g.foes.has(k):
			points.erase(k)
			continue
		for id in points[k].keys():
			points[k][id] -= dt
			if points[k][id]<=0.: points[k].erase(id)

func ripe(f) -> bool: return opened(f.key).size()>=(3 if knows("tendine") else 1)

func think(f) -> Array:
	var list := opened(f.key)
	var back := rear(f)
	if can("sparire") and hidden<=0. and (coming(1.) or g.health<50): return ["sparire","sparisci adesso",true]
	var full := ["gola","fianco","tendine"].filter(func(id): return knows(id))
	if can("mortale") and list.size()>0 and (list.size()>=full.size() or Rules.share(g,f)<.15 or points[f.key].values().min()<2.5):
		return ["mortale","i punti sono aperti",true]
	if can("gola") and not "gola" in list: return ["gola","è di spalle: apri la gola",true]
	if can("finta") and not back and not "gola" in list and d.energy>=35.: return ["finta","fagli voltare le spalle",true]
	if can("tendine") and not "tendine" in list: return ["tendine","apri il tendine",true]
	if can("fianco") and not "fianco" in list and not coming(1.5): return ["fianco","apri il fianco",true]
	if can("fumo") and list.is_empty() and Rules.share(g,f)>.5: return ["fumo","combatti dentro il fumo"]
	if not full.all(func(id): return id in list) and d.energy<62. and not full.is_empty():
		return [null,"Tieni l’energia per il prossimo punto"] if d.energy<27. else (["stoccata","è di spalle"] if back and can("stoccata") else [null,"Tieni l’energia per il prossimo punto"])
	return ["stoccata","tienilo sotto pressione"] if can("stoccata") else []

# His poison asks for energy: only when it does not take it from the points.
func shy(key) -> bool: return key==KEY_8 and spec=="avvelenatore" and (d.energy<75. or c.pool<3.)

func moment(id,f) -> String:
	var t: Array = think(f) if f else []
	return t[1] if t and t[0]==id else ""

func panel() -> Array:
	var f = g.battle_bar.current()
	var list := []
	for id in POINTS:
		var left: float = points.get(f.key,{}).get(id,0.) if f else 0.
		list.append([POINTS[id][1],POINTS[id][2],POINTS[id][0],1. if left<=0. else left/12.,left>0.])
	var word := "NELL’OMBRA" if shadow() else ("ALLE SPALLE" if f and rear(f) else "Di fronte")
	return [words(word,"b8b0ff" if shadow() else ("ffe39a" if f and rear(f) else "a89c90")),slots("",list)]

# Past the enemies without a sound.
func roam(_g):
	sneaking = 0. if sneaking>0. else 25.
	c.fx("burst",g.hero.position,"ombra",1.)
	g.say("Passo d’ombra • Per 25 secondi i nemici ti notano solo da vicino" if sneaking>0. else "Passo d’ombra • Finito")
