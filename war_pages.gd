extends RefCounted

# What Opzioni says of the fight: the abilities of the class, who goes with the
# hero, and which of the two ways of fighting is used.
const Duel = preload("res://duel.gd")

static func open(g):
	var d = g.duel
	if d.trial and d.bench:
		d.yard.pause(g)
		return
	var rows := []
	if d.tactical and g.craft.active:
		rows.append(["%s\nCosa sa fare solo la tua classe"%d.kit(g).heart[0],heart.bind(g)])
		rows.append(["Le tue abilità\nCosa fanno e quando usarle",abilities.bind(g)])
		rows.append(["Compagni\n"+(" e ".join(d.company.map(func(id): return d.Squad.CAST[id][0])) if d.company else "Nessuno"),mates.bind(g)])
	if d.neat(g):
		rows.append(["Sistema le tue magie\nMettile nelle caselle che vuoi",func():
			g.close()
			d.hud.bars.open()])
		rows.append(["Cosa vedi\nNumeri, diario, effetti minori",looks.bind(g)])
	rows.append(["Combattimento %s\n%s"%["classico" if d.tactical else "tattico","Torna alle tre crepe e allo scoppio" if d.tactical else "Bersaglio, risorse di classe, lanci e compagni"],change.bind(g)])
	if not d.trial and not g.party and not g.raid.on():
		rows.append(["Banco di prova\nTre nemici e il riepilogo",bench.bind(g)])
	rows.append(["Chiudi",g.close])
	g.land.road.sheet(g,"COMBATTIMENTO",("Ora: tattico. Scegli un nemico, l’arma colpisce da sola, tu decidi le abilità." if d.tactical else "Ora: classico. Apri tre crepe e falle scoppiare."),rows)

# What can be taken off the screen, or put on it.
static func looks(g,back:=Callable()):
	var d = g.duel
	var rows := []
	for one in [["numeri","Numeri dei danni"],["diario","Diario dello scontro\nSolo sul computer, in basso a sinistra"],["effetti","Effetti minori\nBenefici su di te e sul bersaglio"]]:
		var parts: PackedStringArray = one[1].split("\n")
		rows.append(["%s: %s%s"%[parts[0],"sì" if d.shows(one[0]) else "no","\n"+parts[1] if parts.size()>1 else ""],func():
			d.shown_[one[0]] = not d.shows(one[0])
			if g.file: g.save()
			looks(g,back)])
	rows.append(["Indietro",back if back.is_valid() else open.bind(g)])
	g.land.road.sheet(g,"COSA VEDI","La vita, la risorsa, il bersaglio e l’avviso urgente ci sono sempre. Il resto lo scegli tu.",rows)

# The bench opens as another world, with nothing to save: the character in
# play is saved first and is found again where it was.
static func bench(g):
	if g.file and not g.save():
		g.say("Non riesco a salvare: il banco di prova resta chiuso")
		return
	g.land.road.get_script().chosen = "banco"
	g.file = ""
	g.get_tree().reload_current_scene()

static func leave(g):
	g.land.road.get_script().chosen = ""
	g.file = ""
	g.get_tree().reload_current_scene()

# What only this class can do, and how each way of living changes it.
static func heart(g):
	var d = g.duel
	var page: Dictionary = d.kit(g)
	var specs: Dictionary = g.path.Vocations.page(g.path.vocation).specs
	var said: String = "%s\n\nFUORI DAI COMBATTIMENTI\nCon la prima abilità, quando non c’è nessuno da colpire. %s"%[page.heart[1],page.world]
	for id in specs:
		said += "\n\n%s%s\n%s"%[specs[id].name.to_upper()," • LA TUA" if id==g.path.spec else "",page.specs[id]]
	g.land.road.sheet(g,page.heart[0].to_upper(),said,[["Le tue abilità",abilities.bind(g)],["Indietro",open.bind(g)]])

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
