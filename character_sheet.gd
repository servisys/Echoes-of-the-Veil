extends RefCounted

const Bag = preload("res://satchel.gd")
const Gear = preload("res://relics.gd")
const Field = preload("res://loot.gd")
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
	if tab==2 and merchant>=0:
		scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main.add_child(scroll)
	var body := VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation",9)
	scroll.add_child(body)
	var balance = text("%d corone   •   Fama %d   •   Tonici %d/9"%[g.satchel.coins,g.path.renown,g.satchel.tonics],22,"d5b986")
	balance.name = "Purse"
	var purse := HBoxContainer.new()
	body.add_child(purse)
	balance.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	purse.add_child(balance)
	var loot_button = g.button("O  Bottino  •  %d argento"%g.satchel.fragments,open.bind(g,4))
	loot_button.name = "LootTab"
	loot_button.custom_minimum_size.y = 32
	loot_button.add_theme_font_size_override("font_size",16)
	loot_button.disabled = tab==4
	purse.add_child(loot_button)
	match tab:
		0: character(g,body)
		1: inventory(g,body)
		2: shop(g,body,merchant)
		3: talents(g,body)
		4: loot(g,body)

static func loot(g,body):
	var bag = g.satchel
	var safe: bool = bag.safe(g)
	finds(g,body,safe)
	body.add_child(text("ANELLI   •   "+("Scegline uno da indossare" if safe else "Allontanati dai nemici per cambiare anello"),19,"e3c18d"))
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation",7)
	body.add_child(grid)
	for id in Bag.RINGS.size():
		var item: Array = Bag.RINGS[id]
		var owned: bool = bag.unlocked(g,id)
		var worn: bool = bag.ring==id
		var action: String = ("◆ In uso • Riponi" if worn else "Indossa") if owned else item[2]
		var b = g.button(item[0]+"\n"+item[1]+"\n"+action,func():
			bag.wear_ring(g,-1 if worn else id)
			open(g,4))
		b.name = "Ring%d"%id
		b.disabled = not safe or not owned
		card(g,grid,b,12+id,worn)
		b.add_theme_color_override("font_color",Color(QUALITY_COLOR[item[3]]))
		b.add_theme_color_override("font_disabled_color",Color("adbac3"))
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
				open(g,4))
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
			var b = g.button(("◆ " if known else "")+p.NODES[i][tier],invest.bind(g,i,tier))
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

static func portrait(g,parent):
	var column := VBoxContainer.new()
	column.custom_minimum_size.x = 260
	parent.add_child(column)
	var talents_button = g.button("Talenti   •   %d punti"%g.path.available(),open.bind(g,3))
	talents_button.name = "Talents"
	column.add_child(talents_button)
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
	# Include the rotating brim, antlers and halo, leaving space for idle sway.
	var armour := actor.get_node("Armour") as MeshInstance3D
	var height := maxf(2.26,armour.get_aabb().end.y*armour.scale.y)
	var focus := Vector3.UP*height*.5
	camera.position = focus+Vector3(0,.18,-height*1.94)
	camera.look_at(focus)
	camera.fov = 35
	var spin := HBoxContainer.new()
	column.add_child(spin)
	for direction in [-1,1]:
		var b = g.button("↶ Ruota" if direction==-1 else "Ruota ↷",func(): actor.rotation.y+=direction*PI/4)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		spin.add_child(b)

static func cycle(g,slot: int):
	var bag = g.satchel
	if slot==4:
		if g.descent.completed:
			bag.equip_charm(g,(bag.charm+1)%(g.descent.completed+1))
			open(g)
		else:
			g.menu(false)
		return
	if slot==0 and (g.loot.worn[0]>=0 or g.loot.owned.slice(0,6).max()>0):
		open(g,4)
		return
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
	details.add_child(text(g.path.title().to_upper()+"   •   Liv. %d"%g.path.level(),25,"e2d3b4"))
	details.add_child(text(g.Path.ORIGINS[g.path.origin]+" • "+g.Path.CURSES[g.path.curse]))
	var stats = text("Vita %d / 100\nColpo %d   •   Eco %d\nRaggio Eco %.1f m"%[g.health,g.path.damage(false,g.stage)+(5 if g.village.choice==1 else 0)+g.loot.bonus(g,"colpo"),g.path.damage(true,g.stage)+(8 if g.archive.choice==2 else 0)+g.loot.bonus(g,"eco"),g.echo_radius()],23)
	stats.name = "CharacterStats"
	details.add_child(stats)
	var seal: String = g.Path.ITEMS[g.path.worn[0]][0] if g.path.worn[0]>=0 else "Nessun sigillo"
	var cloak: String = g.Path.ITEMS[g.path.worn[1]][0] if g.path.worn[1]>=0 else "Mantello da viaggio"
	var slots := GridContainer.new()
	slots.columns = 2
	details.add_child(slots)
	var names := [WEAPONS[g.satchel.weapon] if g.loot.worn[0]<0 else Field.FINDS[g.loot.worn[0]][0],seal,cloak,"Stivali da viandante" if g.satchel.boots else "Stivali consumati",Bag.CHARMS[g.satchel.charm]]
	for i in 5:
		var b = g.button(LABELS[i]+"\n"+names[i],cycle.bind(g,i))
		b.name = "GearSlot%d"%i
		b.custom_minimum_size = Vector2(240,68)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		slots.add_child(b)
	var ring = g.button("ANELLO\n"+(Bag.RINGS[g.satchel.ring][0] if g.satchel.ring>=0 else "Apri bottino"),open.bind(g,4))
	ring.name = "RingSlot"
	slots.add_child(ring)
	for slot in [1,2]:
		var id: int = g.loot.worn[slot]
		var piece = g.button(Field.SLOTS[slot]+"\n"+(Field.FINDS[id][0] if id>=0 else ["","Celata da viaggio","Corazza da viaggio"][slot]),open.bind(g,4))
		piece.name = "FieldSlot%d"%slot
		slots.add_child(piece)
	if g.satchel.charm:
		details.add_child(text(Bag.EFFECTS[g.satchel.charm],17,"b1cbc3"))
	details.add_child(text(Gear.NAMES[Gear.active(g.path)]+"\n"+Gear.EFFECTS[Gear.active(g.path)],19,"c6b789"))
	details.add_child(g.button("Sigilli, mantelli e legami",Gear.open.bind(g)))
	body.add_child(g.button("Allenamento • torna al Diario",g.menu.bind(false)))

# 0..3 satchel, 4..7 campaign relics, 8..10 Descent rewards.
const LABELS = ["MANO","SIGILLO","SPALLE","PIEDI","COLLO"]
const SLOTS = [0,0,0,3,1,1,2,2,4,4,4]

static func equipped(g) -> Array:
	return [g.satchel.weapon if g.loot.worn[0]<0 else -1,4+g.path.worn[0] if g.path.worn[0]>=0 else -1,4+g.path.worn[1] if g.path.worn[1]>=0 else -1,3 if g.satchel.boots else -1,7+g.satchel.charm if g.satchel.charm else -1]

static func accepts(g,item,slot: int) -> bool:
	if g.party or not item is int or item<0 or item>=SLOTS.size():
		return false
	if item>=8:
		if item-7>g.descent.completed:
			return false
	elif not (g.satchel.owned[item] if item<4 else g.path.owned[item-4]):
		return false
	var current: int = equipped(g)[SLOTS[item]]
	if slot==-1:
		return item!=0 and current==item
	return slot==SLOTS[item] and current!=item

static func drop(g,item,slot: int):
	if not accepts(g,item,slot):
		return
	if item>=8:
		g.satchel.equip_charm(g,0 if slot==-1 else item-7)
	elif item<4:
		g.satchel.wear(g,0 if slot==-1 and item!=3 else item)
	else:
		g.path.wear(item-4)
		Gear.dress(g)
		g.save()
	open(g,1)

static func drag_source(g,b,item: int,receiver: int):
	var drag = func(_at):
		if item<0 or (receiver>=0 and item==0):
			return null
		var preview := PanelContainer.new()
		preview.add_theme_stylebox_override("panel",g.style("422f23f5"))
		var caption := Label.new()
		caption.text = b.text.get_slice("\n",1 if receiver>=0 else 0)
		preview.add_child(caption)
		var destination := "Stash" if receiver>=0 else "DropSlot%d"%SLOTS[item]
		var target = g.panel.find_child(destination,true,false)
		if accepts(g,item,-1 if receiver>=0 else SLOTS[item]):
			var original = target.get_theme_stylebox("normal")
			target.add_theme_stylebox_override("normal",g.style("21534a"))
			preview.tree_exiting.connect(func():
				if is_instance_valid(target):
					target.add_theme_stylebox_override("normal",original))
		b.set_drag_preview(preview)
		return item
	var check = func(_at,value): return receiver>=0 and accepts(g,value,receiver)
	var apply = func(_at,value): drop(g,value,receiver)
	b.focus_mode = Control.FOCUS_ALL
	if receiver==0:
		b.grab_focus()
	b.set_drag_forwarding(drag,check,apply)

const QUALITY := [0,1,1,1,2,2,2,2,2,3,4,0]
const QUALITY_COLOR := ["bbb6aa","79d497","58b8ef","be85fa","ffac42"]

static func rank(id: int) -> int:
	if id>=100:
		return Field.FINDS[id-100][2]
	return Bag.RINGS[id-12][3] if id>=12 else QUALITY[id]

# What the enemies left on the field. The first bonus grows with each copy.
static func finds(g,body,safe: bool):
	var field = g.loot
	body.add_child(text("TROVATI SUL CAMPO   •   %d di %d"%[field.count(),Field.FINDS.size()],19,"e3c18d"))
	if not field.count():
		body.add_child(text("I nemici abbattuti lasciano armi, elmi e armature. Passa sul fascio di luce per raccoglierli.",17))
		return
	var grid := GridContainer.new()
	grid.name = "Finds"
	grid.columns = 3
	grid.add_theme_constant_override("h_separation",7)
	grid.add_theme_constant_override("v_separation",5)
	body.add_child(grid)
	for slot in 3:
		for id in Field.FINDS.size():
			var find: Array = Field.FINDS[id]
			if find[1]!=slot or not field.owned[id]:
				continue
			var worn: bool = field.worn[slot]==id
			var level: String = "" if field.owned[id]==1 else " +%d"%(field.owned[id]-1)
			var b = g.button(find[0]+"\n"+field.describe(id)+"\n"+("◆ Riponi" if worn else "Indossa")+" • "+Field.GRADES[find[2]]+level,func():
				field.wear(g,id)
				open(g,4))
			b.name = "Find%d"%id
			b.disabled = not safe
			card(g,grid,b,100+id,worn)
			b.add_theme_font_size_override("font_size",14)
			b.add_theme_color_override("font_color",Color(Field.COLORS[find[2]]))
			b.add_theme_color_override("font_disabled_color",Color("adbac3"))
	body.add_child(text("Difesa: danni in meno per ogni ferita. Vita: quanta ne recuperi a ogni colpo a segno. Una copia uguale migliora l’oggetto.",16))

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

static func inventory(g,body):
	var help := text("Trascina un oggetto sullo slot. Per toglierlo trascinalo su Riponi.",18)
	help.name = "PackHelp"
	body.add_child(help)
	var row := HBoxContainer.new()
	body.add_child(row)
	var worn := equipped(g)
	for i in 5:
		var id: int = worn[i]
		var title := "Vuoto"
		if id>=8:
			title = Bag.CHARMS[id-7]
		elif id>=0:
			title = (WEAPONS[id] if id<3 else Bag.STOCK[3][0]) if id<4 else g.Path.ITEMS[id-4][0]
		var b = g.button(LABELS[i]+"\n"+title,cycle.bind(g,i))
		b.name = "DropSlot%d"%i
		b.add_theme_font_size_override("font_size",13)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_stylebox_override("normal",g.style("342529"))
		row.add_child(b)
		drag_source(g,b,id,i)
	var stash = g.button("↓ Riponi",func(): g.panel.find_child("PackHelp",true,false).text = "Trascina qui un oggetto dalla fila degli slot per riporlo nello zaino.")
	stash.name = "Stash"
	stash.set_drag_forwarding(Callable(),func(_p,id): return accepts(g,id,-1),func(_p,id): drop(g,id,-1))
	stash.focus_mode = Control.FOCUS_ALL
	row.add_child(stash)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation",7)
	grid.add_theme_constant_override("v_separation",5)
	body.add_child(grid)
	var tonic = g.button("Tonico di achillea ×%d\n+35 vita • Usa"%g.satchel.tonics,func():
		g.satchel.drink(g)
		open(g,1))
	tonic.name = "DrinkTonic"
	tonic.focus_mode = Control.FOCUS_ALL
	tonic.disabled = g.satchel.tonics==0 or g.health>=100 or not g.satchel.safe(g)
	card(g,grid,tonic,11,false)
	for i in SLOTS.size():
		if i<4 and not g.satchel.owned[i]:
			continue
		if i>=4 and i<8 and not g.path.owned[i-4]:
			continue
		if i>=8 and i-7>g.descent.completed:
			continue
		var selected: bool = i in worn
		var title: String
		var desc: String
		if i<4:
			title = WEAPONS[i] if i<3 else Bag.STOCK[i][0]
			desc = ["Nessun bonus","Colpo +4","Eco +6","Schiva −0,15 s"][i]
		elif i<8:
			title = g.Path.ITEMS[i-4][0]
			desc = ["Colpo +12","Eco blocca per 1 s","Danni subiti −4","Schiva ricarica Eco"][i-4]
		else:
			title = Bag.CHARMS[i-7]
			desc = Bag.EFFECTS[i-7]
		var quality: String = ["Comune","Non comune"][QUALITY[i]] if QUALITY[i]<2 else Bag.RARITY[QUALITY[i]-1]
		var b = g.button(title+"\n"+desc+"\n"+("◆ In uso" if selected else "Indossa")+" • "+quality,func():
			drop(g,i,-1 if selected else SLOTS[i]))
		b.name = "PackItem%d"%i if i<4 else ("PackRelic%d"%(i-4) if i<8 else "PackCharm%d"%(i-7))
		drag_source(g,b,i,-1)
		card(g,grid,b,i,selected)
	for i in 2:
		if g.satchel.has_trophy(g,i):
			body.add_child(text("Incarico • "+g.satchel.commission(g,i),19,"e3c18d"))
	if not g.satchel.safe(g):
		body.add_child(text("Usa i tonici a terra, lontano dai nemici e fuori dal Velo.",19,"d7b18b"))

static func shop(g,body,merchant: int):
	var current: int = g.satchel.nearby(g)
	if merchant not in [0,1] or current!=merchant:
		body.add_child(text("MERCANTI DELLA VALLE",27,"dfccaa"))
		body.add_child(text("Scegli una bottega e segui il rombo dorato. Al banco premi T per commerciare." if g.satchel.can_guide(g) else "Torna in valle, lontano dai nemici e fuori dalle prove a tempo, per seguire un mercante.",20))
		for i in 2:
			var distance: float = g.hero.position.distance_to(Bag.SITES[i])
			var action := "Apri bottega" if current==i else ("Annulla percorso" if g.satchel.destination==i else "Segui")
			var stock := "Lama o bastone  24   •   Stivali  18" if i==0 else "Tonico  8   •   Rivendita  4"
			var b = g.button(Bag.NAMES[i]+"    •    %.0f m    •    "%distance+action+"\n"+stock+" corone",open.bind(g,2,i) if current==i else g.satchel.track.bind(g,i))
			b.name = "Trader%d"%i
			b.custom_minimum_size.y = 96
			b.disabled = current!=i and not g.satchel.can_guide(g)
			body.add_child(b)
			body.add_child(text(g.satchel.commission(g,i),18,"bcd5cc"))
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
