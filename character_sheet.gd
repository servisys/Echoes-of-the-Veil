extends RefCounted

const Bag = preload("res://satchel.gd")
const Gear = preload("res://relics.gd")
const Field = preload("res://loot.gd")
const Wardrobe = preload("res://wardrobe.gd")

static func text(value: String,size:=20,color:="d2c9b8") -> Label:
	var l := Label.new()
	l.text = value
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size",size)
	l.add_theme_color_override("font_color",Color(color))
	return l

# Page 0 is the hero with the bag; 1 and 4 are its older addresses.
static func open(g,tab:=0,merchant:=-1):
	if g.party:
		return
	if tab in [1,4]:
		tab = 0
	if not g.panel:
		Wardrobe.chosen = -1
		Wardrobe.place = -1
	g.satchel.settle(g)
	g.satchel.apply(g)
	g.close()
	g.reset_touch()
	g.panel = PanelContainer.new()
	g.panel.name = "CharacterSheet"
	g.panel.add_theme_stylebox_override("panel",g.style("14110ffb"))
	g.place(g.panel,-552,-312,1104,624,.5,.5)
	var main := VBoxContainer.new()
	main.add_theme_constant_override("separation",10)
	g.panel.add_child(main)
	var nav := HBoxContainer.new()
	main.add_child(nav)
	nav.add_theme_constant_override("separation",8)
	for page in [[0,"Equipaggiamento","SheetTab0"],[3,"Talenti"+("  (%d)"%g.path.available() if g.path.available() else ""),"Talents"],[2,"Mercanti","SheetTab2"]]:
		var b = g.button(page[1],open.bind(g,page[0],-1))
		b.name = page[2]
		b.custom_minimum_size = Vector2(178,48)
		b.disabled = page[0]==tab and merchant<0
		var here = g.style("43301f")
		here.border_color = Color("e3bd7c")
		b.add_theme_stylebox_override("disabled",here)
		b.add_theme_color_override("font_disabled_color",Color("fff0cf"))
		nav.add_child(b)
	var purse := text("%d corone   •   %d argento"%[g.satchel.coins,g.satchel.fragments],19,"d5b986")
	purse.name = "Purse"
	purse.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	purse.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	purse.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nav.add_child(purse)
	var exit_button = g.button("Chiudi ×",g.close)
	exit_button.name = "CloseSheet"
	exit_button.custom_minimum_size = Vector2(130,48)
	nav.add_child(exit_button)
	if tab==0:
		Wardrobe.build(g,main)
		return
	var scroll := ScrollContainer.new()
	if tab==2 and merchant>=0:
		scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main.add_child(scroll)
	var body := VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation",9)
	scroll.add_child(body)
	match tab:
		2: shop(g,body,merchant)
		3: talents(g,body)

# Both traders' errands and the ring they forge together.
static func pact(g,body):
	var bag = g.satchel
	var safe: bool = bag.safe(g)
	body.add_child(text("PATTO DELLE BOTTEGHE   •   "+("Completato" if bag.forged else "Consegna i trofei e forgia l’anello"),20,"e3c18d"))
	for i in 2:
		var nearby: bool = bag.nearby(g)==i
		var job = g.button(Bag.JOBS[i][2]+"   •   "+bag.commission(g,i),open.bind(g,2,i) if nearby else bag.track.bind(g,i))
		job.custom_minimum_size.y = 40
		job.add_theme_font_size_override("font_size",17)
		job.disabled = bool(bag.delivered & (1<<i)) or (not nearby and not bag.can_guide(g))
		body.add_child(job)
	if not bag.forged:
		var forge = g.button("Forgia da Rugo o Ada   •   %d/3 frammenti d’argento"%mini(bag.fragments,3),func():
			if bag.forge(g):
				open(g,2))
		forge.name = "Forge"
		forge.disabled = not safe or bag.nearby(g)<0 or bag.delivered!=3 or bag.fragments<3
		body.add_child(forge)
		body.add_child(text("Argento dai custodi della valle. Dopo la scelta all’abbazia puoi sfidarli di nuovo.",16))

static func invest(g,branch: int,tier: int):
	if g.descent.level or not g.satchel.safe(g):
		return
	var old: Array = g.path.branches.duplicate()
	if branch==-1:
		g.path.branches = [0,0,0]
	elif not g.path.learn(branch,tier):
		return
	if not g.save():
		g.path.branches = old
	open(g,3)

static func talents(g,body):
	var p = g.path
	var safe: bool = not g.descent.level and g.satchel.safe(g)
	body.add_child(text("%s     •     Punti disponibili %d"%[p.progress(),p.available()],23,"ffdc94"))
	body.add_child(text("Ogni Fama vale 50 PE. A ogni livello scegli una tecnica dall’alto verso il basso." if safe else "Per cambiare i talenti, torna in valle e allontanati dai nemici.",18))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",10)
	body.add_child(row)
	for i in 3:
		var column := VBoxContainer.new()
		column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(column)
		var color: String = ["edaf71","81d6ed","92d8a1"][i]
		var heading := text("%s   %d/3"%[p.BRANCHES[i],p.branches[i]],21,color)
		heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		column.add_child(heading)
		for tier in 3:
			var known: bool = p.branches[i]>tier
			var b = g.button(("• " if known else "")+p.NODES[i][tier],invest.bind(g,i,tier))
			b.name = "Node%d%d"%[i,tier]
			b.custom_minimum_size.y = 63
			b.add_theme_font_size_override("font_size",17)
			b.disabled = not safe or not p.available() or p.branches[i]!=tier
			var locked = g.style("1c222c")
			locked.border_color = Color("39414b")
			b.add_theme_stylebox_override("disabled",locked)
			b.add_theme_color_override("font_disabled_color",Color("acb3bc"))
			if known:
				b.add_theme_stylebox_override("disabled",g.style(["402b20","163341","173629"][i]))
				b.add_theme_color_override("font_disabled_color",Color(color))
			column.add_child(b)
	var refund = g.button("Riassegna tutti i punti gratis",invest.bind(g,-1,0))
	refund.name = "Refund"
	refund.disabled = not safe or p.available()==p.level()-1
	body.add_child(refund)

static func portrait(g,parent,frame: Vector2):
	var container := SubViewportContainer.new()
	container.name = "Portrait"
	container.custom_minimum_size = frame
	container.stretch = true
	parent.add_child(container)
	var viewport := SubViewport.new()
	viewport.size = Vector2i(frame)
	viewport.own_world_3d = true
	viewport.transparent_bg = true
	# A pool of warm light in a dark niche, behind the figure.
	var niche := TextureRect.new()
	var fade := Gradient.new()
	fade.set_color(0,Color("4a3a33"))
	fade.set_color(1,Color("0d0a0d"))
	var halo := GradientTexture2D.new()
	halo.gradient = fade
	halo.fill = GradientTexture2D.FILL_RADIAL
	halo.fill_from = Vector2(.5,.42)
	halo.fill_to = Vector2(1.02,.95)
	niche.texture = halo
	niche.show_behind_parent = true
	niche.mouse_filter = Control.MOUSE_FILTER_IGNORE
	niche.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	container.add_child(niche)
	container.add_child(viewport)
	var scene := Node3D.new()
	viewport.add_child(scene)
	var actor = preload("res://wanderer.gd").new().build(scene,Vector3.ZERO,"79232a","879ba0")
	actor.look = preload("res://champion.gd").attach(actor,"hero")
	actor.look.outfit(g)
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
	preload("res://kit_visual.gd").dress(actor,g.satchel.weapon,g.satchel.boots,g.satchel.charm)
	var environment := WorldEnvironment.new()
	var settings := Environment.new()
	settings.background_mode = Environment.BG_CLEAR_COLOR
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
	# Include the rotating brim, antlers and halo, leaving space for idle sway.
	var armour := actor.get_node("Armour") as MeshInstance3D
	var height := maxf(2.26,armour.get_aabb().end.y*armour.scale.y)
	var focus := Vector3.UP*height*.5
	camera.position = focus+Vector3(0,.18,-height*1.78)
	camera.look_at(focus)
	camera.fov = 35

static func equipped(g) -> Array:
	return Wardrobe.equipped(g)

static func accepts(g,item,slot: int) -> bool:
	return Wardrobe.accepts(g,item,slot)

const QUALITY := [0,1,1,1,2,2,2,2,2,3,4,0]
const QUALITY_COLOR := ["bbb6aa","79d497","58b8ef","be85fa","ffac42"]

static func rank(id: int) -> int:
	if id>=100:
		return Field.FINDS[id-100][2]
	return Bag.RINGS[id-12][3] if id>=12 else QUALITY[id]

static func card(g,grid,b,id: int,selected: bool):
	var icon = preload("res://pack_icon.gd").new(id)
	b.add_child(icon)
	b.custom_minimum_size = Vector2(262,73)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.clip_text = true
	b.add_theme_font_size_override("font_size",15)
	for state in ["normal","pressed","hover","disabled"]:
		var panel = g.style("213532" if selected else "151a24")
		panel.content_margin_left = 64
		panel.set_content_margin(SIDE_TOP,3)
		panel.set_content_margin(SIDE_BOTTOM,3)
		panel.border_color = Color(QUALITY_COLOR[rank(id)])
		if state in ["pressed","hover"]:
			panel.bg_color = Color("44312a")
			panel.border_color = Color("e4bf87")
		b.add_theme_stylebox_override(state,panel)
	grid.add_child(b)

static func shop(g,body,merchant: int):
	var current: int = g.satchel.nearby(g)
	if merchant not in [0,1] or current!=merchant:
		body.add_child(text("MERCANTI DELLA VALLE",27,"dfccaa"))
		body.add_child(text("Scegli una bottega e segui il rombo dorato. Al banco "+("tocca Commercia." if g.skin.arranged==1 else "premi T per commerciare.") if g.satchel.can_guide(g) else "Torna in valle, lontano dai nemici e fuori dalle prove a tempo, per seguire un mercante.",20))
		for i in 2:
			var distance: float = g.hero.position.distance_to(Bag.SITES[i])
			var action := "Apri bottega" if current==i else ("Annulla percorso" if g.satchel.destination==i else "Segui")
			var stock := "Lama o bastone  24   •   Stivali  18" if i==0 else "Tonico  8   •   Rivendita  4"
			var b = g.button(Bag.NAMES[i]+"    •    %.0f m    •    "%distance+action+"\n"+stock+" corone",open.bind(g,2,i) if current==i else g.satchel.track.bind(g,i))
			b.name = "Trader%d"%i
			b.custom_minimum_size.y = 96
			b.disabled = current!=i and not g.satchel.can_guide(g)
			body.add_child(b)
		pact(g,body)
		return
	if g.satchel.destination==merchant:
		g.satchel.destination = -1
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation",16)
	body.add_child(columns)
	var shop_side := VBoxContainer.new()
	var bag_side := VBoxContainer.new()
	for side in [shop_side,bag_side]:
		side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		side.add_theme_constant_override("separation",7)
		columns.add_child(side)
	shop_side.add_child(text(Bag.NAMES[merchant].to_upper(),20,"dfccaa"))
	bag_side.add_child(text("IL TUO ZAINO",20,"dfccaa"))
	var target = g.button("Trascina qui per vendere",func(): pass)
	target.name = "SellTarget"
	target.custom_minimum_size.y = 74
	target.add_theme_stylebox_override("normal",g.style("203932"))
	target.add_theme_stylebox_override("hover",g.style("30554a"))
	target.add_theme_color_override("font_color",Color("a9e3ca"))
	target.focus_mode = Control.FOCUS_ALL
	shop_side.add_child(target)
	var commit = func(id):
		var amount: int = g.satchel.offer(g,merchant,id)
		if g.panel and g.panel.is_ancestor_of(target) and g.satchel.sell(g,merchant,id):
			open(g,2,merchant)
			var receipt = g.panel.find_child("TradeHint",true,false)
			if receipt:
				receipt.text = "Venduto • %s    +%d corone"%[g.satchel.sale_name(id),amount]
	target.pressed.connect(func(): commit.call(target.get_meta("selected",-1)))
	var valid = func(_at,data):
		return data is Dictionary and data.get("vendor")==merchant and g.satchel.offer(g,merchant,data.get("stock"))>0
	var receive = func(at,data):
		if valid.call(at,data):
			commit.call(data.stock)
	target.set_drag_forwarding(Callable(),valid,receive)
	for i in Bag.OFFERS[merchant]:
		var item = Bag.STOCK[i]
		var sold: bool = g.satchel.tonics>=9 if i==0 else g.satchel.owned[i]
		var title := "Nello zaino" if sold else "Acquista • %d corone"%item[2]
		if i==0 and sold:
			title = "Scorta piena"
		var effect: String = "+35 vita fuori dal combattimento" if i==0 else item[1]
		var b = g.button(item[0]+"\n"+effect+"\n"+title,func():
			g.satchel.buy(g,merchant,i)
			open(g,2,merchant))
		b.name = "Buy%d"%i
		b.disabled = sold or g.satchel.coins<item[2] or not g.satchel.safe(g)
		card(g,shop_side,b,11 if i==0 else i,false)
	if g.satchel.fragments:
		var quote: int = g.satchel.offer(g,merchant,Bag.SHARD)
		var silver = g.button("Argento ×%d   •   Vendi 1 per 3 corone"%g.satchel.fragments,func():
			target.set_meta("selected",Bag.SHARD)
			target.text = "Vendi 1 frammento • +3 corone")
		silver.name = "TradeSilver"
		silver.custom_minimum_size.y = 40
		silver.add_theme_font_size_override("font_size",16)
		silver.disabled = quote==0
		bag_side.add_child(silver)
		trade_drag(g,silver,target,merchant,Bag.SHARD)
	for id in Bag.STOCK.size():
		if (g.satchel.tonics==0 if id==0 else not g.satchel.owned[id]):
			continue
		var price: int = g.satchel.offer(g,merchant,id)
		var label: String = Bag.STOCK[id][0]
		if id==0:
			label += " ×%d"%g.satchel.tonics
		var reason := "Non vendibile"
		if id>0 and id in equipped(g):
			reason = "In uso • Riponi prima nello zaino"
		elif g.satchel.safe(g) and price==0:
			reason = "Borsa delle corone piena"
		var quote := "Vendi 1 • +%d corone"%price if price else reason
		var source = g.button(label+"\n"+quote,func():
			target.set_meta("selected",id)
			target.text = "Vendi 1 • +%d corone\n"%price+Bag.STOCK[id][0])
		source.name = "TradeItem%d"%id
		source.focus_mode = Control.FOCUS_ALL
		source.disabled = price==0
		card(g,bag_side,source,11 if id==0 else id,false)
		if g.satchel.fragments:
			source.custom_minimum_size.y = 61
			source.get_child(0).position.y = 6
		if price>0:
			trade_drag(g,source,target,merchant,id)
	if bag_side.get_child_count()==1:
		bag_side.add_child(text("Nessun oggetto da vendere.",18))
	var hint = text("Trascina sul banco oppure tocca un oggetto e poi Vendi. Il prezzo vale per un pezzo.",17,"bcd5cc")
	hint.name = "TradeHint"
	if not g.satchel.safe(g):
		hint.text = "Per commerciare torna a terra e allontanati dai nemici."
	body.add_child(hint)
	if g.satchel.has_trophy(g,merchant):
		var title := "Consegna %s • +%d corone e +1 fama"%[Bag.JOBS[merchant][0],Bag.PURSE]
		var full: bool = g.satchel.coins+Bag.PURSE>9999
		var turn_in = g.button("Spendi prima alcune corone" if full else title,func():
			if g.satchel.deliver(g,merchant):
				open(g,2,merchant)
				g.panel.find_child("TradeHint",true,false).text = ["Rugo • Con questo corno rifarò il manico del martello.","Ada • Ora posso preparare la cura per il borgo."][merchant]+"  +16 corone e +1 fama")
		turn_in.name = "DeliverTrophy"
		turn_in.disabled = full or not g.satchel.safe(g)
		body.add_child(turn_in)
	else:
		body.add_child(text(g.satchel.commission(g,merchant),18,"e3c18d"))

static func trade_drag(g,source,target,merchant: int,id: int):
	var start = func(_at):
		var price: int = g.satchel.offer(g,merchant,id)
		if price<=0:
			return null
		var preview := PanelContainer.new()
		preview.add_theme_stylebox_override("panel",g.style("203932"))
		var caption := Label.new()
		caption.text = "%s   +%d corone"%[g.satchel.sale_name(id),price]
		preview.add_child(caption)
		target.set_meta("selected",-1)
		target.text = "Rilascia per vendere • +%d corone"%price
		target.add_theme_stylebox_override("normal",g.style("30554a"))
		preview.tree_exiting.connect(func():
			if is_instance_valid(target):
				target.text = "Trascina qui per vendere"
				target.add_theme_stylebox_override("normal",g.style("203932")))
		source.set_drag_preview(preview)
		return {"vendor":merchant,"stock":id}
	source.set_drag_forwarding(start,Callable(),Callable())
