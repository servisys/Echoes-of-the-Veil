extends RefCounted

# The page of a group member for class, path and evolution. It asks: the host
# decides (party.gd, become). Everything is changed near Mira.
const Calls = preload("res://calling_pages.gd")
const Folio = preload("res://folio.gd")
const Vocations = preload("res://vocations.gd")
const Evolutions = preload("res://evolutions.gd")
static var view := {}

static func open(g):
	var me: Dictionary = g.party.players.get(g.party.slot,{})
	view = {"vocation":me.get("vocation","") if me.get("vocation","") else "guerriero"}
	draw(g)

static func draw(g):
	var me: Dictionary = g.party.players.get(g.party.slot,{})
	g.close()
	g.reset_touch()
	if me.is_empty():
		return
	g.panel = PanelContainer.new()
	g.panel.name = "PartyCalling"
	var back = g.style("120f10fb")
	back.set_content_margin_all(12)
	g.panel.add_theme_stylebox_override("panel",back)
	g.place(g.panel,-440,-320,880,640,.5,.5)
	var main := VBoxContainer.new()
	main.add_theme_constant_override("separation",8)
	g.panel.add_child(main)
	Calls.shelves(g,main,view,draw.bind(g))
	Calls.medals(main,view,draw.bind(g),850.)
	Calls.about(g,main,view,draw.bind(g))
	var near: bool = me.pos.distance_to(g.Valley.MIRA)<=4.
	var level: int = g.party.Arena.level(me.wins)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",10)
	main.add_child(row)
	var side: String = view.get("side","")
	if view.vocation!=me.get("vocation",""):
		ask(g,row,"Take","Diventa "+Vocations.page(view.vocation).name,"vocation",view.vocation,near)
	elif side and side!=me.spec:
		ask(g,row,"Follow","Segui "+Vocations.page(view.vocation).specs[side].name if level>=Vocations.PATH_LEVEL else "Servono %d vittorie"%(Vocations.PATH_LEVEL-1),"spec",side,near and level>=Vocations.PATH_LEVEL)
	else:
		var word := Folio.words("È la tua classe"+(" • "+Vocations.page(me.vocation).specs[me.spec].name if me.spec else "")+" • Livello %d, uno per vittoria"%level,18,"c9bda6")
		word.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(word)
	var veil: Button = g.button("Evoluzioni",rites.bind(g))
	veil.name = "Rites"
	row.add_child(veil)
	row.add_child(g.button("Chiudi",g.close))
	if not near:
		main.add_child(Folio.words("Si cambia accanto a Mira, al borgo.",16,"ff9f7c"))

static func ask(g,row: Control,id: String,caption: String,kind: String,what: String,able: bool):
	var b: Button = g.button(caption,func():
		g.party.calling.rpc_id(1,kind,what)
		g.close())
	b.name = id
	b.disabled = not able
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(b)

# Only what the group has begun to deserve is named.
static func rites(g):
	var me: Dictionary = g.party.players.get(g.party.slot,{})
	g.close()
	if me.is_empty():
		return
	var rows := []
	var story := "In compagnia un’evoluzione si guadagna con un voto: pronuncialo accanto a Mira, poi abbatti la Sentinella."
	if not me.relic or not me.oath or me.wins<4:
		story += "\n\nIl Velo tace ancora. Servono quattro vittorie, il giuramento all’abbazia e il Prisma della cripta."
	else:
		for id in Evolutions.ALL:
			var name: String = Evolutions.page(id).name
			if me.rise==id:
				rows.append(["Lascia • "+name,send.bind(g,"")])
			elif id in me.risen:
				rows.append(["Accogli • "+name,send.bind(g,id)])
			elif id in me.get("ripe",[]):
				rows.append([("Voto pronunciato • " if me.vow==id else "Pronuncia il voto • ")+name,send.bind(g,id)])
		if rows.is_empty():
			story += "\n\nContinua a combattere con la tua classe: il Velo guarda che cosa fai, non chi sei."
	rows.append(["Chiudi",g.close])
	g.land.road.sheet(g,"VOCI DAL VELO",story,rows)

static func send(g,id: String):
	g.party.calling.rpc_id(1,"rise",id)
	g.close()
