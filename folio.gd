extends RefCounted

# The shared frame of every menu: symbols along the top, medallions on the
# page and one card below that explains the medallion just touched.
const Emblem = preload("res://emblem.gd")
const Glass = preload("res://glass.gd")
# Pages that stand in two columns on a phone: medallions and their card.
const PAIRED := [0,3,6,10,11,12]
const TABS := [[0,"treasure-chest","Equipaggiamento e zaino","SheetTab0"],[3,"star-four-points","Talenti","Talents"],[10,"map-marker-path","Classe","SheetTab10"],[11,"ghost","Velo","SheetTab11"],[5,"human-male","Patto","SheetTab5"],[6,"book-open-variant","Diario","SheetTab6"],[9,"compass-rose","Mappa","SheetTab9"],[2,"sack","Mercanti","SheetTab2"],[7,"cog","Opzioni","SheetTab7"]]
# Last medallion touched on each page.
static var picked := {}

static func words(value: String,pixels:=17,color:="d2c9b8") -> Label:
	var l := Label.new()
	l.text = value
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size",roundi(pixels*Emblem.big))
	l.add_theme_color_override("font_color",Color(color))
	return l

static func amount(symbol: String,value: String,color: String,pixels:=20) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",4)
	row.add_child(Emblem.glyph(symbol,pixels*1.45,Color(color)))
	var l := Label.new()
	l.text = value
	l.add_theme_font_size_override("font_size",pixels)
	l.add_theme_color_override("font_color",Color("f3e6cb"))
	row.add_child(l)
	return row

static func shell(g,tab: int) -> VBoxContainer:
	g.close()
	g.reset_touch()
	g.panel = PanelContainer.new()
	g.panel.name = "CharacterSheet"
	g.panel.set_meta("page",tab)
	var back = g.style("120f10fb")
	back.set_content_margin_all(12)
	back.border_color = Color("8a6a3f")
	back.set_border_width_all(2)
	g.panel.add_theme_stylebox_override("panel",back)
	var room := Glass.room(g)
	var paired: bool = tab in PAIRED and (Glass.pocket(g) if tab==0 else Glass.wide(g))
	if paired:
		Emblem.big = Glass.bold(g)
		var free := room.grow(-6)
		g.place(g.panel,free.position.x,free.position.y,free.size.x,free.size.y,0.,0.)
	else:
		g.place(g.panel,-552,-312,1104,624,.5,.5)
		# Above the gesture bar, a hair smaller if need be.
		var fit := minf(1.,(room.size.y-8.)/624.)
		if fit<1.:
			g.panel.pivot_offset = Vector2(552,312)
			g.panel.scale = Vector2.ONE*fit
			g.panel.position += room.get_center()-g.hud.get_viewport().get_visible_rect().get_center()
	Glass.watch(g,g.CharacterSheet.open.bind(g,tab))
	var main := VBoxContainer.new()
	main.add_theme_constant_override("separation",8)
	g.panel.add_child(main)
	var nav := HBoxContainer.new()
	nav.add_theme_constant_override("separation",7)
	main.add_child(nav)
	for page in TABS:
		var b := Emblem.new()
		b.name = page[3]
		b.symbol = page[1]
		b.side = 66. if paired else 54.
		b.tint = Color("a8752f") if page[0]==tab else Color("4d4038")
		b.lit = page[0]==tab
		b.tooltip_text = page[2]
		if page[0]==3 and g.path.available():
			b.badge = str(g.path.available())
		if page[0]==10 and g.path.vocation and not g.path.spec and g.path.level()>=3:
			b.badge = "!"
		b.pressed.connect(func(): g.CharacterSheet.open(g,page[0]))
		nav.add_child(b)
	var heading := words({0:"Zaino" if paired else "Equipaggiamento",3:"Talenti",5:"Patto",6:"Diario",2:"Mercanti",7:"Opzioni",8:"Legami",10:"Classe",11:"Velo",12:"Maestro"}[tab],27,"f0d6a0")
	heading.add_theme_font_override("font",g.skin.TITLE)
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nav.add_child(heading)
	var purse := HBoxContainer.new()
	purse.name = "Purse"
	purse.add_theme_constant_override("separation",14)
	purse.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	nav.add_child(purse)
	# Letters one can read on the smallest phone too.
	var coin := 24 if paired else 20
	purse.add_child(amount("circle-multiple",str(g.satchel.coins),"ffc659",coin))
	purse.add_child(amount("diamond-stone",str(g.satchel.fragments),"cfe0ee",coin))
	purse.add_child(amount("star",str(g.path.renown),"e5a3ff",coin))
	var leave := Emblem.new()
	leave.name = "CloseSheet"
	leave.symbol = "close-thick"
	leave.side = 58.
	leave.tint = Color("8a2c20")
	leave.tooltip_text = "Chiudi"
	leave.pressed.connect(g.close)
	nav.add_child(leave)
	var rule := ColorRect.new()
	rule.color = Color("5d4629")
	rule.custom_minimum_size.y = 1
	main.add_child(rule)
	if not paired:
		return main
	var halves := HBoxContainer.new()
	halves.name = "Halves"
	halves.size_flags_vertical = Control.SIZE_EXPAND_FILL
	halves.add_theme_constant_override("separation",14)
	main.add_child(halves)
	var scroll := ScrollContainer.new()
	scroll.name = "Medals"
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_stretch_ratio = 1.3
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.scroll_deadzone = 14
	halves.add_child(scroll)
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left.add_theme_constant_override("separation",8)
	scroll.add_child(left)
	return left

# A medallion for an entry. Keys: id, icon or item, tint, title, line, more,
# act, verb, off, why, on, locked, pips, badge, caption.
static func medal(g,page: int,entry: Dictionary,side:=78.) -> Emblem:
	var b := Emblem.new()
	b.name = entry.id
	b.symbol = entry.get("icon","star")
	b.item = entry.get("item",-1)
	b.mount = entry.get("mount",-1)
	b.tint = Color(entry.get("tint","7a5a34"))
	b.side = side
	b.on = entry.get("on",false)
	b.locked = entry.get("locked",false)
	b.pips = entry.get("pips",[0,0])
	b.badge = entry.get("badge","")
	b.caption = entry.get("caption","")
	b.price = entry.get("price",0)
	b.tooltip_text = entry.title
	b.set_meta("entry",entry)
	if paired(g):
		# A finger that moves scrolls the page instead.
		b.mouse_filter = Control.MOUSE_FILTER_PASS
	b.pressed.connect(func(): show(g,page,b))
	# Twice in a row does what the card offers.
	b.gui_input.connect(func(event):
		if event is InputEventMouseButton and event.double_click and event.button_index==MOUSE_BUTTON_LEFT:
			use.call_deferred(g,String(b.name)))
	return b

# Touches a medallion and then the button of its card.
static func use(g,id: String) -> bool:
	var b = g.panel.find_child(id,true,false) if g.panel else null
	if not b:
		return false
	b.pressed.emit()
	var act = g.panel.find_child("Act",true,false) if g.panel else null
	if not act or act.disabled:
		return false
	act.pressed.emit()
	return true

static func paired(g) -> bool:
	return g.panel!=null and g.panel.find_child("Halves",true,false)!=null

# The same entries with their names under them, on two lines when long.
static func named(entries: Array) -> Array:
	for entry in entries:
		var name_: String = entry.get("caption",entry.title.get_slice("   •   ",0))
		if name_=="Non ancora scoperto":
			name_ = "Da scoprire"
		if name_.length()>11 and " " in name_ and not "\n" in name_:
			var best := -1
			for i in name_.length():
				if name_[i]==" " and (best<0 or absi(i*2-name_.length())<absi(best*2-name_.length())):
					best = i
			name_ = name_.left(best)+"\n"+name_.substr(best+1)
		entry.caption = name_
	return entries

static func row(g,page: int,parent: Control,entries: Array,side:=78.,gap:=12) -> HFlowContainer:
	var flow := HFlowContainer.new()
	flow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	flow.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	flow.add_theme_constant_override("h_separation",gap)
	flow.add_theme_constant_override("v_separation",8)
	parent.add_child(flow)
	for entry in entries:
		flow.add_child(medal(g,page,entry,side))
	return flow

# A task as a line: its medallion, what it asks, how far it is, one touch to
# follow it. The card tells the rest.
static func line(g,page: int,parent: Control,entry: Dictionary):
	var frame := PanelContainer.new()
	frame.name = "Line_"+String(entry.id)
	frame.mouse_filter = Control.MOUSE_FILTER_PASS
	frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var back = g.style("2a2014f0" if entry.followed else "17120fd0")
	back.set_content_margin_all(6)
	back.border_color = Color("d9a84e") if entry.followed else Color("3d3023")
	frame.add_theme_stylebox_override("panel",back)
	parent.add_child(frame)
	var row_ := HBoxContainer.new()
	row_.mouse_filter = Control.MOUSE_FILTER_PASS
	row_.add_theme_constant_override("separation",12)
	frame.add_child(row_)
	var icon := entry.duplicate()
	icon.erase("caption")
	var b := medal(g,page,icon,54.)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row_.add_child(b)
	# A touch anywhere on the line opens its card; a finger that moves scrolls.
	var down := [Vector2.INF]
	frame.gui_input.connect(func(event):
		if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
			if event.pressed:
				down[0] = event.global_position
			elif down[0].distance_to(event.global_position)<14.:
				show(g,page,b))
	var text := VBoxContainer.new()
	text.mouse_filter = Control.MOUSE_FILTER_PASS
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	text.add_theme_constant_override("separation",0)
	row_.add_child(text)
	var tally: String = entry.get("tally","")
	text.add_child(words(entry.title+("   •   "+tally if tally else ""),19,"ffdc96" if entry.followed else "e9dcc2"))
	text.add_child(words(g.words(entry.line),16,"a99c88"))
	if entry.followed:
		var here := words("Sullo schermo",16,"d9b26a")
		here.autowrap_mode = TextServer.AUTOWRAP_OFF
		here.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row_.add_child(here)
	elif entry.has("act"):
		var go = g.button("Sulla mappa" if String(entry.id).begins_with("Call") else "Segui",entry.act)
		go.name = "Follow"
		go.disabled = entry.get("off",false)
		go.mouse_filter = Control.MOUSE_FILTER_PASS
		go.custom_minimum_size = Vector2(110,60 if paired(g) else 46)
		go.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row_.add_child(go)

# The name of a row, for pages where two rows look alike.
static func heading(parent: Control,value: String) -> Label:
	var l := words(value,17,"d9b26a")
	l.add_theme_font_override("font",Emblem.BOLD)
	parent.add_child(l)
	return l

# A line of the page: a small symbol names it, medallions follow.
static func shelf(g,page: int,parent: Control,symbol: String,entries: Array,side:=78.,gap:=12) -> HFlowContainer:
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation",14)
	parent.add_child(line)
	line.add_child(Emblem.glyph(symbol,34,Color("8f7446")))
	var bar := ColorRect.new()
	bar.color = Color("4a3a26")
	bar.custom_minimum_size = Vector2(1,side*.7)
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.add_child(bar)
	return row(g,page,line,entries,side,gap)

static func footer(g,page: int,main: Control,first:=""):
	var halves: Control = g.panel.find_child("Halves",true,false)
	if not halves:
		var space := Control.new()
		space.size_flags_vertical = Control.SIZE_EXPAND_FILL
		main.add_child(space)
	var frame := PanelContainer.new()
	frame.name = "Card"
	frame.custom_minimum_size.y = 128
	var parchment = g.style("1a1513f5")
	parchment.set_content_margin_all(12)
	parchment.border_color = Color("6a5030")
	frame.add_theme_stylebox_override("panel",parchment)
	if halves:
		frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		halves.add_child(frame)
	else:
		main.add_child(frame)
	var chosen: Emblem = null
	for b in g.panel.find_children("*","Button",true,false):
		if b is Emblem and b.has_meta("entry"):
			if b.name==picked.get(page,""):
				chosen = b
				break
			if b.name==first:
				chosen = b
	if not chosen:
		for b in g.panel.find_children("*","Button",true,false):
			if b is Emblem and b.has_meta("entry"):
				chosen = b
				break
	if chosen:
		show(g,page,chosen)

static func show(g,page: int,b: Emblem):
	picked[page] = String(b.name)
	for other in g.panel.find_children("*","Button",true,false):
		if other is Emblem and other.has_meta("entry"):
			other.lit = other==b
			other.queue_redraw()
	var frame: PanelContainer = g.panel.find_child("Card",true,false)
	for old in frame.get_children():
		frame.remove_child(old)
		old.queue_free()
	var e: Dictionary = b.get_meta("entry")
	# Beside the medallions the card is tall: its button stands below the words.
	var tall: bool = g.panel.find_child("Halves",true,false)!=null
	var line: BoxContainer = VBoxContainer.new() if tall else HBoxContainer.new()
	line.add_theme_constant_override("separation",10 if tall else 16)
	frame.add_child(line)
	var picture := Emblem.new()
	picture.symbol = b.symbol
	picture.item = b.item
	picture.mount = b.mount
	picture.tint = b.tint
	picture.on = false
	picture.locked = b.locked
	picture.side = 100.
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	picture.focus_mode = Control.FOCUS_NONE
	picture.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.add_child(picture)
	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	line.add_child(scroll)
	var body := VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.alignment = BoxContainer.ALIGNMENT_BEGIN if tall else BoxContainer.ALIGNMENT_CENTER
	body.add_theme_constant_override("separation",2)
	scroll.add_child(body)
	body.add_child(words(e.title,23,b.tint.lerp(Color("ffe7b8"),.7).to_html(false)))
	if e.get("line",""):
		var effect := words(g.words(e.line),18,"e9dcc2")
		effect.name = "Effect"
		body.add_child(effect)
	if e.get("more",""):
		body.add_child(words(g.words(e.more),16,"a99c88"))
	if e.get("off",false) and e.get("why",""):
		body.add_child(words(g.words(e.why),16,"ff9f7c"))
	if e.has("act"):
		var act = g.button(e.get("verb","Scegli"),e.act)
		act.name = "Act"
		act.disabled = e.get("off",false)
		act.custom_minimum_size = Vector2(150,72 if paired(g) else 62)
		act.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		act.add_theme_font_size_override("font_size",roundi(19*Emblem.big))
		var hot = g.style("6a2b1a")
		hot.border_color = Color("e0b26a")
		act.add_theme_stylebox_override("normal",hot)
		act.add_theme_stylebox_override("disabled",g.style("1c191b"))
		act.add_theme_color_override("font_disabled_color",Color("6f675d"))
		line.add_child(act)
	if e.has("quit"):
		var quit = g.button("Abbandona",func(): pass)
		quit.name = "Quit"
		quit.custom_minimum_size = Vector2(150,60 if paired(g) else 62)
		quit.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		# What was done is lost, so it asks once more.
		quit.pressed.connect(func():
			if quit.has_meta("sure"):
				e.quit.call()
			else:
				quit.set_meta("sure",true)
				quit.text = "Sicuro?")
		line.add_child(quit)

# Where a waystone leads: a row of places, one touch goes there.
# Rows: [name, symbol, tint, call, here, portrait of a mount].
static func crossroads(g,title: String,rows: Array):
	g.close()
	g.reset_touch()
	g.panel = PanelContainer.new()
	g.panel.name = "Tale"
	var back = g.style("120f10f5")
	back.set_content_margin_all(18)
	back.border_color = Color("8a6a3f")
	g.panel.add_theme_stylebox_override("panel",back)
	var wide := 176.*rows.size()+130.
	g.place(g.panel,-wide*.5,-118,wide,236,.5,.5)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation",18)
	g.panel.add_child(list)
	var top := words(title,24,"f0d6a0")
	top.add_theme_font_override("font",g.skin.TITLE)
	top.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	list.add_child(top)
	var line := HBoxContainer.new()
	line.alignment = BoxContainer.ALIGNMENT_CENTER
	line.add_theme_constant_override("separation",30)
	list.add_child(line)
	for row in rows:
		var b := Emblem.new()
		b.symbol = row[1]
		b.tint = Color(row[2])
		b.caption = row[0]
		b.tooltip_text = row[0]
		b.side = 128.
		b.mount = row[5] if row.size()>5 else -1
		b.lit = row[4]
		b.on = row[4]
		b.pressed.connect(g.close if row[4] else row[3])
		line.add_child(b)
	var leave := Emblem.new()
	leave.symbol = "close-thick"
	leave.tint = Color("8a2c20")
	leave.side = 72.
	leave.tooltip_text = "Resta qui"
	leave.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	leave.pressed.connect(g.close)
	line.add_child(leave)

# The symbol of a story answer, from the words it uses.
const SIGNS := [["spezza","hammer"],["intreccia","link-variant"],["prendi il posto","crown"],["veglia","eye"],["prest","handshake"],["campan","bell"],["incidi","feather"],["compra","sack"],["corone","circle-multiple"],["combatt","sword-cross"],["affront","sword-cross"],["avanza","run-fast"],["continua","script-text"],["sussurro","ghost"],["registro","book-open-variant"],["ascolta","music-note"],["chiedi","help-circle"],["presto","close-thick"],["resta","close-thick"],["lascia","close-thick"],["chiudi","close-thick"],["varca","door-open"],["entra","door-open"],["sali","castle"],["torna","undo-variant"],["scendi","stairs-down"]]

static func symbol_of(value: String) -> String:
	var low := value.to_lower()
	for pair in SIGNS:
		if pair[0] in low:
			return pair[1]
	return "script-text"

static func answer(g,caption: String,call: Callable) -> Button:
	var b = g.button(caption,call)
	var cut := AtlasTexture.new()
	cut.atlas = Emblem.SHEET
	cut.region = Emblem.piece(symbol_of(caption)).grow(-8)
	b.icon = cut
	b.add_theme_constant_override("icon_max_width",38)
	b.add_theme_constant_override("h_separation",16)
	for state in ["normal","hover","pressed","focus"]:
		b.add_theme_color_override("icon_%s_color"%state,Color("f0c878"))
	return b
