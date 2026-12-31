extends RefCounted

# What Opzioni says of the fight: the abilities of the class, who goes with the
# hero, and which of the two ways of fighting is used.
const Duel = preload("res://duel.gd")

static func open(g):
	var d = g.duel
	var rows := []
	if d.tactical and g.craft.active:
		rows.append(["Le tue abilità\nCosa fanno e quando usarle",abilities.bind(g)])
		rows.append(["Compagni\n"+(" e ".join(d.company.map(func(id): return d.Squad.CAST[id][0])) if d.company else "Nessuno"),mates.bind(g)])
	rows.append(["Combattimento %s\n%s"%["classico" if d.tactical else "tattico","Torna alle tre crepe e allo scoppio" if d.tactical else "Bersaglio, risorse di classe, lanci e compagni"],change.bind(g)])
	rows.append(["Chiudi",g.close])
	g.land.road.sheet(g,"COMBATTIMENTO",("Ora: tattico. Scegli un nemico, l’arma colpisce da sola, tu decidi le abilità." if d.tactical else "Ora: classico. Apri tre crepe e falle scoppiare."),rows)

static func abilities(g):
	var d = g.duel
	var keys: Array = [KEY_J,KEY_K]+d.BAR.filter(func(key): return d.known(g,key))
	var next := ""
	for key in d.BAR:
		if not d.known(g,key):
			var r: Array = d.row(g,key)
			next += ("" if next else "\nArriveranno: ")+("" if next.ends_with(": ") or not next else ", ")+"%s al livello %d"%[r[d.Kits.NAME],r[d.Kits.LV]]
	d.price(g)
	d.hud.teach("LE TUE ABILITÀ",keys,g.path.trade()+" • "+d.role(g).role+" • "+d.res(g)[0]+next)

static func mates(g):
	var d = g.duel
	var rows := []
	for id in d.Squad.CAST:
		var plan: Array = d.Squad.CAST[id]
		var here: bool = id in d.company
		rows.append(["%s%s\n%s"%[plan[0]," • con te" if here else "",["Tank: tiene i nemici su di sé","Healer: ti cura e purifica","Attaccante: colpisce e interrompe"][plan[1]]],func():
			d.recruit(g,id)
			mates(g)])
	rows.append(["Indietro",open.bind(g)])
	g.land.road.sheet(g,"COMPAGNI","Fino a due, mossi dal gioco. Con loro i nemici reggono di più: aiutano, non vincono al posto tuo.",rows)

static func change(g):
	Duel.prefer("classico" if g.duel.tactical else "tattico")
	g.land.road.sheet(g,"COMBATTIMENTO","Fatto. Il cambio vale dalla prossima volta che apri il gioco. I tuoi personaggi non cambiano.",[["Ho capito",g.close]])
