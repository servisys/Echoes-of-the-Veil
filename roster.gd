extends RefCounted

# The characters of this device: choose one, create one, carry one to another
# device. Shown when the game opens and from the options.
const Heroes = preload("res://heroes.gd")
const Folio = preload("res://folio.gd")
const Emblem = preload("res://emblem.gd")
const Pages = preload("res://pages.gd")
const Path = preload("res://path.gd")
const Calls = preload("res://calling_pages.gd")
const Glass = preload("res://glass.gd")
const Look = preload("res://visage_page.gd")
const PAGE := 9
const GOLD := "f0d6a0"
# The character touched last, -1 for none.
static var picked := -1
# The one being created.
static var draft := {"name":"","origin":0,"vocation":"guerriero"}
# What a browser calls back must stay alive until it answers.
static var answer: JavaScriptObject

# From the options: the journey is saved first.
static func leave(g):
	if g.rostered and g.save():
		open(g)

static func open(g,message:=""):
	Heroes.greeted = true
	var seats := Heroes.seats()
	if seats.is_empty() and not message:
		create(g)
		return
	if picked not in range(Heroes.SEATS):
		picked = Heroes.current if Heroes.current>=0 else (seats[0] if seats else 0)
	var main := frame(g,"I tuoi personaggi")
	if Heroes.exists(Heroes.current) and g.file==Heroes.path(Heroes.current):
		var back := seal("BackToGame","close-thick","8a2c20",58.,"Torna al gioco",play.bind(g,Heroes.current))
		main.get_child(0).add_child(back)
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation",20)
	main.add_child(body)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation",12)
	grid.add_theme_constant_override("v_separation",12)
	body.add_child(grid)
	for seat in Heroes.SEATS:
		grid.add_child(card(g,seat))
	var side := VBoxContainer.new()
	side.name = "Side"
	side.custom_minimum_size.x = 350
	side.add_theme_constant_override("separation",8)
	body.add_child(side)
	if Heroes.exists(picked):
		chosen(g,side,message)
	else:
		empty(g,side,message)

# A dark page over everything. The world stands still behind it.
static func frame(g,title: String,columns:=false) -> VBoxContainer:
	g.close()
	g.reset_touch()
	g.choosing = true
	g.set_physics_process(false)
	g.panel = PanelContainer.new()
	g.panel.name = "Roster"
	var night := StyleBoxFlat.new()
	night.bg_color = Color("0d0a0d")
	g.panel.add_theme_stylebox_override("panel",night)
	g.hud.add_child(g.panel)
	g.panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# Clear of the notch and of the gesture bar.
	var free := Glass.room(g)
	var glass: Vector2 = g.hud.get_viewport().get_visible_rect().size
	var edge := MarginContainer.new()
	edge.add_theme_constant_override("margin_left",roundi(free.position.x))
	edge.add_theme_constant_override("margin_right",roundi(glass.x-free.end.x))
	edge.add_theme_constant_override("margin_bottom",roundi(glass.y-free.end.y))
	g.panel.add_child(edge)
	var middle := CenterContainer.new()
	edge.add_child(middle)
	var main := VBoxContainer.new()
	main.custom_minimum_size = Vector2(1060,minf(604.,free.size.y))
	if columns:
		main.custom_minimum_size = Vector2(minf(free.size.x-32.,1760.),free.size.y-16.)
		main.add_theme_constant_override("separation",0)
		middle.add_child(main)
		Emblem.big = Glass.letters(g)
		return main
	main.add_theme_constant_override("separation",12)
	if Glass.wide(g):
		main.custom_minimum_size.x = 1250
		Emblem.big = minf(Glass.letters(g),1.25)
	middle.add_child(main)
	var top := HBoxContainer.new()
	top.custom_minimum_size.y = 58
	main.add_child(top)
	var heading := Folio.words(title,30,GOLD)
	heading.add_theme_font_override("font",g.skin.TITLE)
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(heading)
	return main

static func seal(id: String,symbol: String,tint: String,side: float,title: String,call: Callable,caption:="") -> Emblem:
	var b := Emblem.new()
	b.name = id
	b.symbol = symbol
	b.tint = Color(tint)
	b.side = side
	b.caption = caption
	b.tooltip_text = title
	b.pressed.connect(call)
	return b

static func slab(g,lit: bool,color:="1a1513") -> StyleBoxFlat:
	var box: StyleBoxFlat = g.style(color)
	box.set_content_margin_all(12)
	box.border_color = Color("f0c878") if lit else Color("5d4629")
	box.set_border_width_all(2 if lit else 1)
	return box

static func card(g,seat: int) -> Button:
	var b: Button = g.button("",select.bind(g,seat))
	b.name = "Seat%d"%seat
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var lit := seat==picked
	b.add_theme_stylebox_override("normal",slab(g,lit,"2b1d17" if lit else "1a1513"))
	b.add_theme_stylebox_override("hover",slab(g,lit,"33231b"))
	var row := HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT,Control.PRESET_MODE_MINSIZE,8)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation",12)
	b.add_child(row)
	var medal := Emblem.new()
	medal.side = 64.
	medal.mouse_filter = Control.MOUSE_FILTER_IGNORE
	medal.focus_mode = Control.FOCUS_NONE
	medal.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(medal)
	var lines := VBoxContainer.new()
	lines.alignment = BoxContainer.ALIGNMENT_CENTER
	lines.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lines.add_theme_constant_override("separation",0)
	row.add_child(lines)
	if not Heroes.exists(seat):
		medal.symbol = "creation"
		medal.tint = Color("4d4038")
		lines.add_child(Folio.words("Posto libero",20,"8f8371"))
		return b
	var data := Heroes.read(Heroes.path(seat))
	if not data:
		medal.symbol = "help-circle"
		medal.locked = true
		lines.add_child(Folio.words("Salvataggio illeggibile",19,"ff9f7c"))
		return b
	var hero := Heroes.portrait(data)
	medal.symbol = hero.path.page().icon
	medal.tint = Color(hero.path.page().tint).darkened(.25)
	medal.on = lit
	lines.add_child(Folio.words(Heroes.called(data),23,"ffe7b8"))
	lines.add_child(Folio.words(rank(hero),17,"e9dcc2"))
	# Ten cards fit a low screen only if each line stays one.
	for line in lines.get_children():
		line.autowrap_mode = TextServer.AUTOWRAP_OFF
		line.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	return b

static func rank(hero: Heroes.Portrait) -> String:
	return "Livello %d • %s"%[hero.path.level(),hero.path.title()]

static func select(g,seat: int):
	picked = seat
	open(g)

static func notice(side: Control,message: String):
	if message:
		var line := Folio.words(message,17,"ffb98a")
		line.name = "Notice"
		line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		side.add_child(line)

static func chosen(g,side: Control,message: String):
	var seat := picked
	var data := Heroes.read(Heroes.path(seat))
	if not data:
		notice(side,message)
		var gap := Control.new()
		gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
		side.add_child(gap)
		side.add_child(Folio.words("Questo file non si legge più. Resta sul dispositivo finché non lo elimini.",18))
		side.add_child(remove(g,seat))
		return
	var hero := Heroes.portrait(data)
	g.CharacterSheet.portrait(hero,side,Vector2(350,150))
	side.get_child(-1).size_flags_vertical = Control.SIZE_EXPAND_FILL
	var origin := Folio.words("%s • %s"%[Path.ORIGINS[hero.path.origin],hero.path.title()],18,GOLD)
	origin.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	side.add_child(origin)
	var spot := Folio.words("%s • %s"%[Heroes.where(data),Heroes.ago(data)],17,"a99c88")
	spot.name = "Spot"
	spot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	side.add_child(spot)
	notice(side,message)
	var go: Button = g.button("Gioca",play.bind(g,seat))
	go.name = "Play"
	go.custom_minimum_size.y = 66
	go.add_theme_font_size_override("font_size",25)
	go.add_theme_stylebox_override("normal",slab(g,true,"6a2b1a"))
	side.add_child(go)
	var tools := HBoxContainer.new()
	tools.alignment = BoxContainer.ALIGNMENT_CENTER
	tools.add_theme_constant_override("separation",14)
	side.add_child(tools)
	var name_ := Heroes.called(data)
	tools.add_child(seal("Rename","feather","6a5236",60.,"Cambia nome",func():
		ask(g,"Come si chiama?",name_,func(value: String):
			if Heroes.rename(seat,value) and seat==Heroes.current:
				g.who = Heroes.tidy(value)
			open(g)),"Nome"))
	tools.add_child(seal("Look","human-male","7a4a5c",60.,"Cambia aspetto",reshape.bind(g,seat),"Aspetto"))
	tools.add_child(seal("Export","undo-variant","3f74a4",60.,"Salva una copia da portare altrove",export.bind(g,seat),"Esporta"))
	side.add_child(remove(g,seat))

static func remove(g,seat: int) -> Button:
	var b: Button = g.button("Elimina personaggio",farewell.bind(g,seat))
	b.name = "Erase"
	b.add_theme_font_size_override("font_size",roundi(19*Emblem.big))
	b.add_theme_color_override("font_color",Color("ffab94"))
	return b

static func empty(g,side: Control,message: String):
	var space := Control.new()
	space.size_flags_vertical = Control.SIZE_EXPAND_FILL
	side.add_child(space)
	notice(side,message)
	var fresh: Button = g.button("Crea un personaggio",create.bind(g))
	fresh.name = "Create"
	fresh.custom_minimum_size.y = 66
	fresh.add_theme_font_size_override("font_size",23)
	fresh.add_theme_stylebox_override("normal",slab(g,true,"6a2b1a"))
	side.add_child(fresh)
	var from: Button = g.button("Importa da un file",import.bind(g))
	from.name = "Import"
	side.add_child(from)
	var hint := Folio.words("Un file esportato da un altro dispositivo diventa un nuovo personaggio. Quelli che hai già restano come sono.",16,"a99c88")
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	side.add_child(hint)
	var below := space.duplicate()
	side.add_child(below)

static func play(g,seat: int):
	if not Heroes.exists(seat):
		return
	if seat==Heroes.current and g.file==Heroes.path(seat):
		g.close()
		g.choosing = false
		g.set_physics_process(true)
		g.view()
		return
	Heroes.current = seat
	# What is left of the old world must not write anything any more.
	g.file = ""
	g.get_tree().reload_current_scene()

# ---------------------------------------------------------------- create

static func create(g):
	draft = {"name":Heroes.NAMES.pick_random(),"origin":0,"vocation":"guerriero"}
	if Heroes.exists(picked) or picked<0:
		picked = Heroes.vacant()
	forge(g)

static func forge(g):
	var wide := Glass.wide(g)
	var big := Glass.letters(g) if wide else 1.
	var main := frame(g,"Un nuovo personaggio",wide)
	Glass.watch(g,forge.bind(g))
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation",26)
	main.add_child(body)
	var side := VBoxContainer.new()
	side.custom_minimum_size.x = maxf(330.,main.custom_minimum_size.x*.235) if wide else 330.
	side.add_theme_constant_override("separation",10)
	body.add_child(side)
	var hero := Heroes.Portrait.new()
	hero.path.origin = draft.origin
	hero.path.choose(draft.vocation)
	hero.path.visage = Path.Visage.tidy(draft.get("visage",[]),draft.origin)
	g.CharacterSheet.portrait(hero,side,Vector2(side.custom_minimum_size.x,150 if wide else 250))
	side.get_child(-1).size_flags_vertical = Control.SIZE_EXPAND_FILL
	origins(g,side)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",10)
	side.add_child(row)
	var name_: Button = g.button(draft.name,func():
		ask(g,"Come si chiama?",draft.name,func(value: String):
			draft.name = Heroes.tidy(value)
			forge(g)))
	name_.name = "Name"
	name_.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_.add_theme_font_size_override("font_size",roundi(24*minf(big,1.2)))
	name_.tooltip_text = "Tocca per cambiare nome"
	row.add_child(name_)
	row.add_child(seal("Dice","sync","6a5236",56.,"Un altro nome",func():
		draft.name = Heroes.NAMES.filter(func(n): return n!=draft.name).pick_random()
		forge(g)))
	var choices := VBoxContainer.new()
	choices.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	choices.add_theme_constant_override("separation",6)
	body.add_child(choices)
	Calls.choose(g,choices,draft,forge.bind(g))
	var ends := HBoxContainer.new()
	ends.add_theme_constant_override("separation",14)
	choices.add_child(ends)
	if Heroes.seats().is_empty():
		var from: Button = g.button("Importa da un file",import.bind(g))
		from.name = "Import"
		from.custom_minimum_size = Vector2(230*big,66)
		from.add_theme_font_size_override("font_size",roundi(19*big))
		ends.add_child(from)
	else:
		var back: Button = g.button("Indietro",open.bind(g))
		back.name = "Back"
		back.custom_minimum_size = Vector2(230*big,66)
		back.add_theme_font_size_override("font_size",roundi(19*big))
		ends.add_child(back)
	var go: Button = g.button("Avanti: aspetto",features.bind(g))
	go.name = "Next"
	go.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	go.custom_minimum_size.y = 66
	go.add_theme_font_size_override("font_size",roundi(24*minf(big,1.25)))
	go.add_theme_stylebox_override("normal",slab(g,true,"6a2b1a"))
	ends.add_child(go)

# The second step: the face and the body.
static func features(g):
	var hero := Heroes.Portrait.new()
	hero.path.origin = draft.origin
	hero.path.choose(draft.vocation)
	var view := {"hero":hero,"list":Path.Visage.tidy(draft.get("visage",[]),draft.origin),"next":"Inizia l’avventura"}
	view.end = func(list: Array):
		if Heroes.create(picked,draft.name,draft.origin,Calls.Vocations.page(draft.vocation).trunk,draft.vocation,list):
			play(g,picked)
		else:
			open(g,"Non riesco a salvare su questo dispositivo.")
	Look.open(g,view,func():
		draft.visage = view.list
		forge(g))

# The same page for a character that already travels.
static func reshape(g,seat: int):
	var hero := Heroes.portrait(Heroes.read(Heroes.path(seat)))
	var view := {"hero":hero,"list":hero.path.visage.duplicate(),"next":"Conferma"}
	view.end = func(list: Array):
		var done := Heroes.reshape(seat,list)
		if done and seat==Heroes.current:
			g.path.visage = list.duplicate()
			g.view()
		open(g,"" if done else "Non riesco a salvare su questo dispositivo.")
	Look.open(g,view,open.bind(g))

# Where the hero comes from, under the figure that shows it.
static func origins(g,side: Control):
	var line := HBoxContainer.new()
	line.alignment = BoxContainer.ALIGNMENT_CENTER
	line.add_theme_constant_override("separation",6)
	side.add_child(line)
	for i in Path.ORIGINS.size():
		var b := seal("Origin%d"%i,Pages.ORIGIN[i],"8c6a3c",56.,Path.ORIGINS[i],func():
			draft.origin = i
			forge(g),Path.ORIGINS[i].get_slice(" ",0))
		b.on = draft.origin==i
		b.lit = b.on
		line.add_child(b)
	var plan: Array = g.arts.ORIGIN[draft.origin]
	var gift := Folio.words("%s. %s: %s"%[Path.ROOTS[draft.origin],plan[1],plan[6]],16,"d2c9b8")
	gift.name = "GiftOrigin"
	gift.custom_minimum_size.y = 66
	side.add_child(gift)

# Asks before deleting: who is about to go, and that there is no way back.
static func farewell(g,seat: int):
	var data := Heroes.read(Heroes.path(seat))
	var main := frame(g,"Eliminare questo personaggio?")
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation",36)
	main.add_child(body)
	var side := VBoxContainer.new()
	side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	side.alignment = BoxContainer.ALIGNMENT_CENTER
	side.add_theme_constant_override("separation",14)
	if data:
		var hero := Heroes.portrait(data)
		var figure := VBoxContainer.new()
		body.add_child(figure)
		g.CharacterSheet.portrait(hero,figure,Vector2(400,300))
		figure.get_child(-1).size_flags_vertical = Control.SIZE_EXPAND_FILL
		side.add_child(Folio.words(Heroes.called(data),34,"ffe7b8"))
		side.add_child(Folio.words(rank(hero),21,"e9dcc2"))
		side.add_child(Folio.words("%s • %s"%[Heroes.where(data),Heroes.ago(data)],18,"a99c88"))
	else:
		side.add_child(Folio.words("Salvataggio illeggibile",30,"ff9f7c"))
	body.add_child(side)
	side.add_child(Folio.words("Sparisce per sempre da questo dispositivo, con il livello, gli oggetti e la storia. Non si può annullare.",20,"ffb98a"))
	if data:
		side.add_child(Folio.words("Se un giorno potresti rivolerlo, annulla e usa prima Esporta.",17))
	var ends := HBoxContainer.new()
	ends.add_theme_constant_override("separation",14)
	main.add_child(ends)
	# The way back lies where the finger has just touched "Elimina personaggio".
	for end in [["EraseYes","Elimina per sempre",erase.bind(g,seat),"7c1620"],["EraseNo","Annulla",open.bind(g),"1c1418"]]:
		var b: Button = g.button(end[1],end[2])
		b.name = end[0]
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size.y = 66
		b.add_theme_font_size_override("font_size",24)
		b.add_theme_stylebox_override("normal",slab(g,false,end[3]))
		ends.add_child(b)

static func erase(g,seat: int):
	var data := Heroes.read(Heroes.path(seat))
	var mine := seat==Heroes.current
	if not Heroes.erase(seat):
		open(g,"Non riesco a eliminarlo da questo dispositivo.")
		return
	if mine:
		# The world behind still holds the deleted character.
		g.file = ""
		g.who = ""
	picked = -1
	open(g,"%s è stato eliminato."%("Il personaggio "+Heroes.called(data) if data else "Il file"))

# -------------------------------------------------------- other devices

static func export(g,seat: int):
	var data := Heroes.read(Heroes.path(seat))
	if not data:
		return
	var text := Heroes.encode(data)
	var file := "echoes-%s.json"%Heroes.called(data).to_lower().replace(" ","-").uri_encode().replace("%","")
	var page = browser()
	if page:
		page.save(file,text)
		return
	pick_file(g,FileDialog.FILE_MODE_SAVE_FILE,file,func(where: String):
		var f := FileAccess.open(where,FileAccess.WRITE)
		var kept := f!=null and f.store_string(text)
		open(g,"Copia salvata." if kept else "Copia non riuscita."))

static func import(g):
	var page = browser()
	if page:
		answer = JavaScriptBridge.create_callback(func(args):
			if args[0]!=null:
				receive(g,str(args[0])))
		page.open(answer)
		return
	pick_file(g,FileDialog.FILE_MODE_OPEN_FILE,"",func(where: String):
		var f := FileAccess.open(where,FileAccess.READ)
		receive(g,f.get_as_text() if f and f.get_length()<=Heroes.LIMIT else ""))

static func receive(g,text: String) -> bool:
	var data := Heroes.inspect(text,g.snapshot())
	var seat := Heroes.vacant()
	if not data or seat<0 or not Heroes.write(Heroes.path(seat),data):
		if picked<0 or Heroes.exists(picked):
			picked = maxi(seat,0)
		open(g,"Tutti i posti sono occupati." if seat<0 else "Questo file non è un personaggio di Echoes of the Veil, oppure è rovinato.")
		return false
	picked = seat
	open(g,"%s è qui."%Heroes.called(data))
	return true

# ---------------------------------------------------------------- dialogs

# The page around the game offers real text and file fields, which a phone
# keyboard needs. See scripts/public_web.py.
static func browser():
	return JavaScriptBridge.get_interface("veilDialog") if OS.has_feature("web") else null

static func ask(g,title: String,value: String,then: Callable):
	var page = browser()
	if page:
		answer = JavaScriptBridge.create_callback(func(args):
			if args[0]!=null:
				then.call(str(args[0])))
		page.ask(title,value,Heroes.LONGEST,answer)
		return
	var box := ConfirmationDialog.new()
	box.name = "Ask"
	box.title = title
	box.ok_button_text = "Conferma"
	box.cancel_button_text = "Annulla"
	var field := LineEdit.new()
	field.name = "Field"
	field.text = value
	field.max_length = Heroes.LONGEST
	field.custom_minimum_size.x = 420
	box.add_child(field)
	box.register_text_enter(field)
	box.confirmed.connect(func(): then.call(field.text))
	box.visibility_changed.connect(func():
		if not box.visible:
			box.queue_free())
	g.hud.add_child(box)
	box.popup_centered()
	field.grab_focus()

static func pick_file(g,mode: int,file: String,then: Callable):
	var box := FileDialog.new()
	box.access = FileDialog.ACCESS_FILESYSTEM
	box.file_mode = mode
	box.filters = ["*.json"]
	box.current_file = file
	box.file_selected.connect(then)
	box.visibility_changed.connect(func():
		if not box.visible:
			box.queue_free())
	g.hud.add_child(box)
	box.popup_centered(Vector2i(900,560))
