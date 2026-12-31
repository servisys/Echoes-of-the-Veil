extends RefCounted

# The list of the diary: the story and everything in hand, one line each.
# One of them leads on the screen, the others wait where they are.

# What the screen follows, in the same order as quest_guide.gd.
static func now(g) -> String:
	if g.seeking and g.Relics.available(g,g.seeking):
		return "Relic"
	var far = g.land.guide_of(g)
	if far:
		return far.tag+(str(far.tracked) if far.tracked>=0 and far.tracked<far.MAIN else "Story")
	if g.raid.guiding(g):
		return "RaidQuest"
	if g.isle.guiding(g):
		return "IsleQuest"
	if g.quest.seaward(g):
		return "SeaQuest"
	if g.sides.guiding(g):
		return "Banners" if g.sides.job<0 else "Task%d"%g.sides.job
	if g.bane.guiding(g):
		return "Rite"
	if g.rise.guiding(g):
		return "Voice"
	if g.viva.tales.guiding(g):
		return "Viva"+g.viva.tales.tracked
	var living = g.vite.leading(g)
	if living:
		return living.tales.prefix+living.tales.tracked
	if g.lands.guiding(g):
		return "Lande%d"%g.lands.tracked
	var ridge = g.land.ridge
	if ridge.tracked or g.land.Ridge.upon(g.hero.position) and not ridge.leaving and not ridge.choice:
		return "RidgeQuest"
	return "Story"

# Where one can choose what to follow, or why not.
static func bar(g) -> String:
	if g.spirit or g.archive.inside(g) or g.descent.level or g.passage.walking or g.raid.on():
		return "Prima torna in valle."
	if g.rise.trial:
		return "Prima finisci la prova."
	return ""

# A shore of its own leads by itself: from there only its tasks can be chosen.
static func abroad(g,id: String) -> String:
	var at: Vector3 = g.hero.position
	var far = g.land.abroad(at)
	for life in g.vite.lands:
		if life.C and id.begins_with(life.tales.prefix):
			return "" if life.within(at) else "Si segue sul posto: "+life.title+"."
	if far:
		return "" if id.begins_with(far.tag) else "Prima torna in valle con la %s."%("slitta" if far.gate else "barca")
	if g.isle.within(at):
		return "" if id=="IsleQuest" else "Prima torna in valle con la barca."
	if g.sea.within(at):
		return "" if id=="SeaQuest" else "Prima risali dal mare."
	return ""

static func follow(g,id: String):
	if bar(g) or abroad(g,id):
		return
	g.quest.quiet(g)
	g.land.ridge.leaving = g.land.Ridge.upon(g.hero.position)
	var far = g.land.realm_of(id)
	var n := id.trim_prefix(far.tag if far else "Lande").trim_prefix("Task").to_int()
	if id=="Story":
		g.sea.tracked = false
	elif far:
		far.tracked = far.MAIN if id.ends_with("Story") else n
	elif id=="RaidQuest":
		g.raid.tracked = true
	elif id=="IsleQuest":
		g.isle.tracked = true
	elif id=="SeaQuest":
		g.sea.tracked = true
	elif id=="Banners":
		g.sides.follow(g,-1)
	elif id=="Rite":
		g.bane.followed = true
	elif id=="Voice":
		g.rise.followed = true
	elif id=="RidgeQuest":
		g.land.ridge.leaving = false
		g.land.ridge.tracked = true
	elif id.begins_with("Task"):
		g.sides.follow(g,n)
	elif id.begins_with("Viva"):
		g.viva.tales.follow(g,id.trim_prefix("Viva"))
	elif id.begins_with("Vita"):
		g.vite.follow(g,id)
	elif id.begins_with("Lande"):
		g.lands.follow(g,n)
	settle(g)

# Back to the story, with the task still in hand.
static func rest(g):
	if now(g)=="SeaQuest":
		g.sea.tracked = false
	g.quest.quiet(g)
	g.land.ridge.leaving = g.land.Ridge.upon(g.hero.position)
	settle(g)

static func settle(g):
	g.close()
	g.refresh()
	g.save()
	g.view()

static func give_up(g,rite: bool):
	if rite:
		g.bane.end(g)
	else:
		g.rise.end(g)
	settle(g)

# What the story asks, read without moving what the screen shows.
static func story(g) -> Dictionary:
	var q = g.quest
	var kept := {}
	for key in ["chapter","instruction","detail","keys","destination","ready_here"]:
		kept[key] = q.get(key)
	q.tale(g)
	var out := {"id":"Story","icon":"script-text","tint":"a8752f","title":"Storia • "+q.chapter,"line":q.instruction,"more":q.detail,"caption":"Storia"}
	for key in kept:
		q.set(key,kept[key])
	return out

static func list(g) -> Array:
	var on := now(g)
	var out := [story(g)]
	if out[0].title.ends_with("Esplorazione libera") and on!="Story":
		out.clear()
	var ridge = g.land.ridge
	if not ridge.choice and (ridge.found or on=="RidgeQuest"):
		out.append({"id":"RidgeQuest","icon":"lighthouse-on","tint":"3d6fa0","title":"Osservatorio","line":ridge.journal()})
	if g.isle.open(g) and g.isle.step<g.isle.DONE:
		out.append({"id":"IsleQuest","icon":"grave-stone","tint":"3f7f8c","title":"L’isola dei Sei","line":g.isle.journal(g)})
	if g.sea.open(g) and g.sea.step<g.sea.DONE:
		out.append({"id":"SeaQuest","icon":"waves","tint":"7f98a4","title":"Il mare senza acqua","line":g.sea.journal(g)})
	for far in g.land.realms:
		if far.open(g) and far.step<far.DONE:
			var own: Dictionary = far.entries(g)[0]
			out.append({"id":far.tag+"Story","icon":own.icon,"tint":own.tint,"title":own.title,"line":own.line})
	out += g.sides.errands(g)
	if g.bane.want:
		var wolf: bool = g.bane.want==g.bane.WOLF
		out.append({"id":"Rite","icon":"paw" if wolf else "bat","tint":"8a2c30","title":g.bane.TITLES[g.bane.want],"line":["Trova il Vecchio Morso, a est del sentiero.","Segui le tracce di sangue.","Il lupo è a terra: decidi tu come finisce."][2 if g.bane.step==6 else int(g.bane.step in [2,4])] if wolf else ("Porta il calice all’altare a est, lontano dalle lanterne." if g.bane.step==2 else "Apri il sepolcro di Ysolde, a ovest dell’abbazia."),"more":"Il rito resta dov’era finché non lo riprendi.","tally":"" if wolf else "%d/3"%g.bane.chalice,"quit":give_up.bind(g,true)})
	if g.rise.want and g.rise.open(g):
		out.append({"id":"Voice","icon":"star-crescent","tint":"6a5a9c","title":g.rise.spot()[1],"line":"Un luogo che hai scelto nella pagina Velo.","quit":give_up.bind(g,false)})
	for entry in g.viva.tales.errands(g):
		entry.line += g.Ranks.easy(g,"valle")
		out.append(entry)
	out += g.vite.errands(g)
	if g.lands.scene:
		out += g.lands.errands(g)
	for far in g.land.realms:
		out += far.errands(g)
	if g.seeking and on=="Relic":
		out.append({"id":"Relic","icon":"treasure-chest","tint":"b08a3a","title":g.Path.ITEMS[g.seeking][0],"line":"Un legame da cercare, scelto nella pagina Legami."})
	if on=="RaidQuest":
		out.append({"id":"RaidQuest","icon":"anvil","tint":"c2662a","title":"Raid • La Fonderia","line":g.raid.journal()})
	var shut := bar(g)
	for entry in out:
		var id: String = entry.id
		entry.followed = id==on
		var why := shut if shut else abroad(g,id)
		var place: bool = id=="IsleQuest" and g.isle.within(g.hero.position) or id=="SeaQuest" and g.sea.within(g.hero.position) or id.ends_with("Story") and g.land.realm_of(id) and g.land.realm_of(id)==g.land.abroad(g.hero.position)
		if id=="Story" and id==on or place and id==on:
			pass
		elif id==on:
			entry.verb = "Non seguire"
			entry.act = rest.bind(g)
		else:
			entry.verb = "Segui"
			entry.act = follow.bind(g,id)
		entry.off = why!=""
		entry.why = why
		if why:
			entry.erase("quit")
	# What leads on the screen comes first, the rest keeps its order.
	return out.filter(func(e): return e.followed)+out.filter(func(e): return not e.followed)

# Who is looking for the hero, now that they have grown. Nothing is begun: the
# touch puts the place on the map.
const CALLS := 4
static func calls(g) -> Array:
	return g.vite.calls(g).slice(0,CALLS).map(func(c):
		var one: Dictionary = c[0].tales.TALES[c[1]]
		var who: String = c[0].folk.words.FOLK[one.giver][0]
		return {"id":"Call"+c[1],"icon":one.icon,"tint":one.tint,"title":who+" ti cerca","line":"%s • «%s», dal livello %d."%[c[0].title,one.title,one.level],"badge":"!","followed":false,"verb":"Segna sulla mappa","act":pin.bind(g,c[0],one.giver)})

static func pin(g,land,who: String):
	g.atlas.pin(land.at(land.folk.words.SPOTS[land.folk.words.MEET[who]][0]))
	settle(g)
	g.say("Segnato sulla mappa • "+land.title)
