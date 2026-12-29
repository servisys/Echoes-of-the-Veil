extends RefCounted

# The looks of a member of a group: race first, then the same page a character
# of the journey gets (visage_page.gd). The host keeps them and tells everybody.
const Heroes = preload("res://heroes.gd")
const Visage = preload("res://visage.gd")
const Page = preload("res://visage_page.gd")
const Path = preload("res://path.gd")

# A figure to dress, as every menu shows a character that is not in play.
static func figure(me: Dictionary,look: Array) -> Heroes.Portrait:
	var hero := Heroes.Portrait.new()
	# A group plays with what the class gives, without finds.
	hero.whole = true
	hero.path.origin = look[0]
	hero.path.visage = Visage.tidy(look[1],look[0])
	hero.path.job = me.get("job",-1)
	hero.path.vocation = me.get("vocation","")
	return hero

# What arrives from outside becomes a look that exists.
static func tidy(origin,visage,name) -> Array:
	var race := clampi(origin,0,Path.ORIGINS.size()-1) if origin is int else 0
	var called := ""
	if name is String and name.strip_edges():
		called = Heroes.tidy(name)
		if called==Heroes.NAMELESS:
			called = ""
	return [race,Visage.tidy(visage,race),called]

static func open(g):
	var now: Array = g.party.look_of(g.party.slot)
	var rows := []
	for i in Path.ORIGINS.size():
		rows.append([Path.ORIGINS[i]+("\nAdesso" if i==now[0] else ""),face.bind(g,i)])
	g.land.road.sheet(g,"ASPETTO","Scegli la stirpe, poi il volto. Tutta la compagnia ti vedrà così.",rows)

static func face(g,origin: int):
	var now: Array = g.party.look_of(g.party.slot)
	var hero := figure(g.party.players.get(g.party.slot,{}),[origin,now[1] if now[0]==origin else []])
	var view := {"hero":hero,"list":hero.path.visage.duplicate(),"next":"Conferma"}
	view.end = func(list: Array):
		shut(g)
		g.party.present.rpc_id(1,origin,list,now[2])
	Page.open(g,view,shut.bind(g))

static func shut(g):
	g.close()
	g.choosing = false
	g.set_physics_process(true)
