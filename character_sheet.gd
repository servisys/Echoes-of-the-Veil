extends RefCounted

const Bag = preload("res://satchel.gd")
const Gear = preload("res://relics.gd")
const WEAPONS = ["Lama da viaggio", "Lama di ferro", "Bastone di frassino"]

static func text(value: String,size:=20,color:="d2c9b8") -> Label:
	var l := Label.new()
	l.text = value
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size",size)
	l.add_theme_color_override("font_color",Color(color))
	return l

static func open(g,tab:=0,merchant:=-1):
	if g.party:
		return
	g.satchel.settle(g)
	g.satchel.apply(g)
	g.close()
	g.reset_touch()
	g.panel = PanelContainer.new()
	g.panel.name = "CharacterSheet"
	g.panel.add_theme_stylebox_override("panel",g.style("15191ffc"))
	g.place(g.panel,-415,-287,830,574,.5,.5)
	var main := VBoxContainer.new()
	main.add_theme_constant_override("separation",10)
	g.panel.add_child(main)
	var nav := HBoxContainer.new()
	main.add_child(nav)
	for i in 3:
		var b = g.button(["Personaggio", "Zaino", "Mercanti"][i],open.bind(g,i,-1))
		b.name = "SheetTab%d"%i
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.disabled = i==tab and merchant<0
		nav.add_child(b)
	var exit_button = g.button("Chiudi ×",g.close)
	exit_button.name = "CloseSheet"
	nav.add_child(exit_button)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main.add_child(scroll)
	var body := VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation",9)
	scroll.add_child(body)
	var balance = text("%d corone   •   Fama %d   •   Tonici %d/9"%[g.satchel.coins,g.path.renown,g.satchel.tonics],22,"d5b986")
	balance.name = "Purse"
	body.add_child(balance)
	match tab:
		0: character(g,body)
		1: inventory(g,body)
		2: shop(g,body,merchant)

static func portrait(g,parent):
	var column := VBoxContainer.new()
	column.custom_minimum_size.x = 260
	parent.add_child(column)
	var container := SubViewportContainer.new()
	container.name = "Portrait"
	container.custom_minimum_size = Vector2(260,322)
	container.stretch = true
	column.add_child(container)
	var viewport := SubViewport.new()
	viewport.size = Vector2i(260,322)
	viewport.own_world_3d = true
	container.add_child(viewport)
	var scene := Node3D.new()
	viewport.add_child(scene)
	var actor = preload("res://wanderer.gd").new().build(scene,Vector3.ZERO,"79232a","879ba0")
	preload("res://wanderer.gd").dress_class(actor,g.path.job)
	var fabric = actor.get_node("Cloak").material_override
	fabric.set_shader_parameter("mantle",g.path.worn[1])
	fabric.set_shader_parameter("seal",g.path.worn[0])
	actor.rotation.y = .3
	actor.name = "Preview"
	actor.set_process(true)
	container.mouse_default_cursor_shape = Control.CURSOR_DRAG
	container.gui_input.connect(func(event):
		# Primary touch also generates mouse motion. Apply the gesture once.
		if event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
			actor.rotation.y -= event.relative.x*TAU/container.size.x
			container.accept_event())
	preload("res://kit_visual.gd").dress(actor,g.satchel.weapon,g.satchel.boots)
	var environment := WorldEnvironment.new()
	var settings := Environment.new()
	settings.background_mode = Environment.BG_COLOR
	settings.background_color = Color("20252b")
	settings.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	settings.ambient_light_color = Color("a5afba")
	settings.ambient_light_energy = .65
	environment.environment = settings
	scene.add_child(environment)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-35,-35,0)
	light.light_color = Color("e8d5b4")
	light.light_energy = 1.6
	scene.add_child(light)
	var fill := OmniLight3D.new()
	fill.position = Vector3(-1.35,2.45,-1.65)
	fill.omni_range = 7.
	fill.light_energy = 3.2
	fill.light_color = Color("bcc9d0")
	scene.add_child(fill)
	var camera := Camera3D.new()
	scene.add_child(camera)
	camera.position = Vector3(0,1.35,-4.3)
	camera.look_at(Vector3(0,1.17,0))
	camera.fov = 35
	var spin := HBoxContainer.new()
	column.add_child(spin)
	for direction in [-1,1]:
		var b = g.button("↶ Ruota" if direction==-1 else "Ruota ↷",func(): actor.rotation.y+=direction*PI/4)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		spin.add_child(b)

static func cycle(g,slot: int):
	var bag = g.satchel
	if slot==0:
		for offset in [1,2]:
			var next: int = (bag.weapon+offset)%3
			if bag.owned[next]:
				bag.wear(g,next)
				open(g)
				return
	elif slot==3:
		if bag.owned[3]:
			bag.wear(g,3)
			open(g)
			return
	else:
		var choices := [-1]
		for i in range((slot-1)*2,slot*2):
			if g.path.owned[i]:
				choices.append(i)
		if choices.size()==1:
			Gear.open(g)
			return
		var current: int = g.path.worn[slot-1]
		var next: int = choices[(choices.find(current)+1)%choices.size()]
		g.path.wear(current if next==-1 else next)
		Gear.dress(g)
		g.save()
		open(g)
		return
	open(g,2)

static func character(g,body):
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",20)
	body.add_child(row)
	portrait(g,row)
	var details := VBoxContainer.new()
	details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(details)
	details.add_child(text(g.path.title().to_upper(),29,"e2d3b4"))
	details.add_child(text(g.Path.ORIGINS[g.path.origin]+" • "+g.Path.CURSES[g.path.curse]))
	var stats = text("Vita %d / 100\nColpo %d   •   Eco %d\nRaggio Eco %.1f m"%[g.health,g.path.damage(false,g.stage)+(5 if g.village.choice==1 else 0),g.path.damage(true,g.stage)+(8 if g.archive.choice==2 else 0),g.echo_radius()],23)
	stats.name = "CharacterStats"
	details.add_child(stats)
	var seal: String = g.Path.ITEMS[g.path.worn[0]][0] if g.path.worn[0]>=0 else "Nessun sigillo"
	var cloak: String = g.Path.ITEMS[g.path.worn[1]][0] if g.path.worn[1]>=0 else "Mantello da viaggio"
	var slots := GridContainer.new()
	slots.columns = 2
	details.add_child(slots)
	var names := [WEAPONS[g.satchel.weapon],seal,cloak,"Stivali da viandante" if g.satchel.boots else "Stivali consumati"]
	for i in 4:
		var b = g.button(["MANO","SIGILLO","SPALLE","PIEDI"][i]+"\n"+names[i],cycle.bind(g,i))
		b.name = "GearSlot%d"%i
		b.custom_minimum_size = Vector2(240,68)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		slots.add_child(b)
	details.add_child(text("Tocca uno slot per cambiare oggetto o scoprire dove trovarlo.",17))
	details.add_child(text(Gear.NAMES[Gear.active(g.path)]+"\n"+Gear.EFFECTS[Gear.active(g.path)],19,"c6b789"))
	details.add_child(g.button("Sigilli, mantelli e legami",Gear.open.bind(g)))
	body.add_child(g.button("Patto e talenti • torna al Diario",g.menu.bind(false)))

static func inventory(g,body):
	body.add_child(text("Gli oggetti acquistati restano nello zaino. Storia e forzieri assegnano corone una sola volta.",19))
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation",10)
	grid.add_theme_constant_override("v_separation",10)
	body.add_child(grid)
	var tonic = g.button("Tonico di achillea ×%d\n+35 vita • Usa"%g.satchel.tonics,func():
		g.satchel.drink(g)
		open(g,1))
	tonic.name = "DrinkTonic"
	tonic.disabled = g.satchel.tonics==0 or g.health>=100 or not g.satchel.safe(g)
	tonic.custom_minimum_size = Vector2(394,76)
	grid.add_child(tonic)
	for i in 4:
		if not g.satchel.owned[i]:
			continue
		var selected: bool = g.satchel.boots if i==3 else g.satchel.weapon==i
		var title: String = WEAPONS[i] if i<3 else Bag.STOCK[i][0]
		var desc: String = "Nessun bonus" if i==0 else Bag.STOCK[i][1]
		var b = g.button(title+"\n"+desc+(" • Indossato" if selected else " • Indossa"),func():
			g.satchel.wear(g,i)
			open(g,1))
		b.name = "PackItem%d"%i
		b.custom_minimum_size = Vector2(394,76)
		grid.add_child(b)
	for i in 4:
		if g.path.owned[i]:
			var b = g.button(g.Path.ITEMS[i][0]+"\n"+("Indossato" if i in g.path.worn else "Nello zaino"),Gear.open.bind(g))
			b.custom_minimum_size = Vector2(394,76)
			grid.add_child(b)
	if not g.satchel.safe(g):
		body.add_child(text("Usa i tonici a terra, lontano dai nemici e fuori dal Velo.",19,"d7b18b"))

static func shop(g,body,merchant: int):
	var current: int = g.satchel.nearby(g)
	if merchant not in [0,1] or current!=merchant:
		body.add_child(text("MERCANTI DELLA VALLE",27,"dfccaa"))
		body.add_child(text("Rugo lavora lungo la strada a sud di Mira. Ada prepara i tonici prima del ponte. Avvicinati al banco e premi E per commerciare.",22))
		for i in 2:
			var distance: float = g.hero.position.distance_to(Bag.SITES[i])
			var b = g.button(Bag.NAMES[i]+" • %.0f m"%distance,open.bind(g,2,i))
			b.disabled = current!=i
			body.add_child(b)
		return
	body.add_child(text(Bag.NAMES[merchant].to_upper(),27,"dfccaa"))
	body.add_child(text("Corone guadagnate esplorando",18,"a6b0b2"))
	for i in Bag.OFFERS[merchant]:
		var item = Bag.STOCK[i]
		var sold: bool = g.satchel.tonics>=9 if i==0 else g.satchel.owned[i]
		var b = g.button(item[0]+" • %d corone\n"%item[2]+item[1]+(" • Già nello zaino" if sold else " • Acquista"),func():
			g.satchel.buy(g,merchant,i)
			open(g,2,merchant))
		b.name = "Buy%d"%i
		b.custom_minimum_size.y = 78
		b.disabled = sold or g.satchel.coins<item[2] or not g.satchel.safe(g)
		body.add_child(b)
	if merchant==1:
		var sell = g.button("Vendi un tonico • +4 corone",func():
			g.satchel.sell_tonic(g)
			open(g,2,merchant))
		sell.name = "SellTonic"
		sell.disabled = g.satchel.tonics<=0 or not g.satchel.safe(g) or g.satchel.coins>9995
		body.add_child(sell)
	if not g.satchel.safe(g):
		body.add_child(text("Torna al banco dopo aver lasciato il combattimento.",20,"d7b18b"))
