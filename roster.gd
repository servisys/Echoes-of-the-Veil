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
const Cloud = preload("res://cloud.gd")
const PAGE := 9
const GOLD := "f0d6a0"
# The character touched last, -1 for none.
static var picked := -1
# The one being created.
static var draft := {"name":"","origin":0,"vocation":"guerriero"}
# What a browser calls back must stay alive until it answers.
static var answer: JavaScriptObject
# Whether the list is what one sees now: only then news may draw it again.
static var listing := false
# Something to say the next time the list is shown.
static var news := ""

# From the options: the journey is saved first.
static func leave(g):
	if g.rostered and g.save():
		open(g)

static func open(g,message:=""):
	Heroes.greeted = true
	if g.Renew.due():
		g.Renew.one.show()
		return
	if g.Account.outside():
		g.Account.one.door()
		return
	var seats := Heroes.seats()
	if news:
		message = news
		news = ""
	if seats.is_empty() and Cloud.one and Cloud.one.state in ["first","away"]:
		await_account(g)
		return
	if seats.is_empty() and not message:
		create(g)
		return
	if picked not in range(Heroes.SEATS):
		picked = Heroes.current if Heroes.current>=0 else (seats[0] if seats else 0)
	var main := frame(g,"I tuoi personaggi")
	listing = true
	var entry := account(g)
	if entry:
		if Cloud.one:
			# On a line of its own: the ways out fill the first.
			var sky := weather()
			sky.visible = sky.text!=""
			main.add_child(sky)
		main.get_child(0).add_child(entry)
		if Cloud.one and Cloud.one.state!="out":
			main.get_child(0).add_child(plain(g,"SignOut","Esci dall’account",sign_out.bind(g)))
	if Heroes.exists(Heroes.current) and g.file==Heroes.path(Heroes.current):
		main.get_child(0).add_child(plain(g,"BackToGame","Torna al gioco",play.bind(g,Heroes.current)))
	if g.Native.desk():
		main.get_child(0).move_child(main.get_child(0).get_node("Leave"),-1)
	if g.Renew.Flight.due():
		main.add_child(flight(g))
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation",20)
	main.add_child(body)
	# One list that a finger scrolls, the figure, and what one can do with it.
	var scroll := ScrollContainer.new()
	scroll.name = "Seats"
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_stretch_ratio = 1.15
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.scroll_deadzone = 14
	body.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation",10)
	scroll.add_child(list)
	for seat in Heroes.SEATS:
		list.add_child(card(g,seat))
	show_seat.call_deferred(scroll,list.get_child(picked))
	if Heroes.exists(picked):
		var data := Heroes.read(Heroes.path(picked))
		if data:
			g.CharacterSheet.portrait(Heroes.portrait(data),body,Vector2(main.custom_minimum_size.x*.3,300),false,true)
	var side := VBoxContainer.new()
	side.name = "Side"
	side.custom_minimum_size.x = main.custom_minimum_size.x*.31
	side.add_theme_constant_override("separation",10)
	body.add_child(side)
	if Heroes.exists(picked):
		chosen(g,side,message)
	else:
		empty(g,side,message)

static func show_seat(scroll: ScrollContainer,seat: Control):
	if is_instance_valid(scroll) and scroll.is_inside_tree():
		await scroll.get_tree().process_frame
		if is_instance_valid(scroll) and is_instance_valid(seat):
			scroll.ensure_control_visible(seat)

# A dark page over everything. The world stands still behind it.
static func frame(g,title: String,columns:=false) -> VBoxContainer:
	listing = false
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
	# On a computer the bar of the window is right above.
	if g.Native.desk():
		free = free.grow(-12.)
	var glass: Vector2 = g.hud.get_viewport().get_visible_rect().size
	var edge := MarginContainer.new()
	edge.add_theme_constant_override("margin_left",roundi(free.position.x))
	edge.add_theme_constant_override("margin_right",roundi(glass.x-free.end.x))
	edge.add_theme_constant_override("margin_top",roundi(free.position.y))
	edge.add_theme_constant_override("margin_bottom",roundi(glass.y-free.end.y))
	g.panel.add_child(edge)
	var middle := CenterContainer.new()
	edge.add_child(middle)
	var main := VBoxContainer.new()
	main.custom_minimum_size = Vector2(1060,minf(604.,free.size.y))
	if columns:
		main.custom_minimum_size = Vector2(minf(free.size.x-20.,1760.),free.size.y-14.)
		main.add_theme_constant_override("separation",0)
		middle.add_child(main)
		Emblem.big = Glass.bold(g)
		return main
	main.add_theme_constant_override("separation",10)
	main.custom_minimum_size = Vector2(minf(free.size.x-20.,1560.),free.size.y-10.)
	Emblem.big = Glass.bold(g)
	middle.add_child(main)
	var top := HBoxContainer.new()
	top.custom_minimum_size.y = 58
	main.add_child(top)
	var heading := Folio.words(title,30,GOLD)
	heading.add_theme_font_override("font",g.skin.TITLE)
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(heading)
	if g.Native.desk():
		top.add_child(plain(g,"Leave","Chiudi il gioco",g.Native.leave.bind(g)))
	return main

# A way out says in words where it leads: a symbol alone was not found.
static func plain(g,id: String,text: String,call: Callable) -> Button:
	var b: Button = g.button("  %s  "%text,call)
	b.name = id
	b.custom_minimum_size.y = 58
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.add_theme_font_size_override("font_size",roundi(18*Emblem.big))
	return b

# The ways out of the game, for the top of the options.
static func ways_out(g) -> VBoxContainer:
	var all := VBoxContainer.new()
	all.add_theme_constant_override("separation",6)
	var line := HBoxContainer.new()
	line.name = "WaysOut"
	line.alignment = BoxContainer.ALIGNMENT_CENTER
	line.add_theme_constant_override("separation",16)
	if g.rostered:
		line.add_child(plain(g,"Heroes","Torna ai personaggi",leave.bind(g)))
		if Cloud.one:
			line.add_child(plain(g,"SignOut","Rientra nell’account" if Cloud.one.state=="out" else "Esci dall’account",sign_out.bind(g)))
	if g.Native.on() and not g.Native.apple():
		var out := plain(g,"Leave","Chiudi il gioco",g.Native.leave.bind(g))
		out.tooltip_text = "Versione "+g.Native.version()
		line.add_child(out)
	all.add_child(line)
	if g.rostered and whose():
		var name := Folio.words(whose(),16,"d8c9a8")
		name.name = "Who"
		name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		all.add_child(name)
	return all

# Which account one is in, by its e-mail; nothing while it is not known.
static func whose() -> String:
	if not Cloud.one or not Cloud.email and Cloud.one.state!="well":
		return ""
	return "Sei nell’account "+(Cloud.email if Cloud.email.length()<=50 else Cloud.email.left(49)+"…") if Cloud.email else "Sei in un account senza email"

# Out of the account. What was played is kept and sent first. Among the
# characters it is already: the world behind may hold an older name.
static func sign_out(g):
	if not g.choosing and not g.save():
		return
	if Cloud.one.state=="out":
		Cloud.one.visit()
		return
	var main := frame(g,"Esci dall’account")
	var line := Folio.words("Salvo i progressi e li mando al tuo account…",22,"e9dcc2")
	line.name = "Sending"
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	line.size_flags_vertical = Control.SIZE_EXPAND | Control.SIZE_SHRINK_CENTER
	main.add_child(line)
	Cloud.one.visit("esci")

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
	b.custom_minimum_size.y = 72*Emblem.big
	# A finger that moves scrolls the list instead.
	b.mouse_filter = Control.MOUSE_FILTER_PASS
	var lit := seat==picked
	b.add_theme_stylebox_override("normal",slab(g,lit,"2b1d17" if lit else "1a1513"))
	b.add_theme_stylebox_override("hover",slab(g,lit,"33231b"))
	var row := HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT,Control.PRESET_MODE_MINSIZE,8)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation",12)
	b.add_child(row)
	var medal := Emblem.new()
	medal.side = 54*Emblem.big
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
	var other = Cloud.clash(seat)
	if Heroes.ahead(Heroes.path(seat)) or other and Heroes.newer(other.data):
		behind(g,side,data)
		return
	if other:
		versions(g,side,data,hero,other)
		return
	var above := Control.new()
	above.size_flags_vertical = Control.SIZE_EXPAND_FILL
	side.add_child(above)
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
	go.custom_minimum_size.y = 84
	go.add_theme_font_size_override("font_size",roundi(24*Emblem.big))
	go.add_theme_stylebox_override("normal",slab(g,true,"6a2b1a"))
	side.add_child(go)
	var tools := HBoxContainer.new()
	tools.alignment = BoxContainer.ALIGNMENT_CENTER
	tools.add_theme_constant_override("separation",14)
	side.add_child(tools)
	var name_ := Heroes.called(data)
	tools.add_child(seal("Rename","feather","6a5236",56*Emblem.big,"Cambia nome",func():
		ask(g,"Come si chiama?",name_,func(value: String):
			if Heroes.rename(seat,value) and seat==Heroes.current:
				g.who = Heroes.tidy(value)
			open(g)),"Nome"))
	tools.add_child(seal("Look","human-male","7a4a5c",56*Emblem.big,"Cambia aspetto",reshape.bind(g,seat),"Aspetto"))
	if moves(g):
		tools.add_child(seal("Export","undo-variant","3f74a4",56*Emblem.big,"Salva una copia da portare altrove",export.bind(g,seat),"Esporta"))
	side.add_child(above.duplicate())
	side.add_child(remove(g,seat))

# On iPhone and iPad: a newer version is out. One may go on playing.
static func flight(g) -> Control:
	var line := HBoxContainer.new()
	line.name = "Flight"
	line.add_theme_constant_override("separation",16)
	var words := Folio.words("È uscita la versione %s: aggiorna il gioco da TestFlight. Se lì non c’è ancora, arriva tra poco e intanto puoi giocare."%g.Renew.Flight.due(),17,"ffdfaa")
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.add_child(words)
	line.add_child(plain(g,"Update","Apri TestFlight",testflight))
	return line

static func testflight():
	OS.shell_open("itms-beta://")

# A newer game played this one: here it is only shown, see newer() in heroes.gd.
static func behind(g,side: Control,data: ConfigFile):
	var above := Control.new()
	above.size_flags_vertical = Control.SIZE_EXPAND_FILL
	side.add_child(above)
	for line in [["Behind","Aggiorna il gioco per continuare con questo personaggio",21,"ffdfaa"],
			["Safe","L’hai giocato con una versione più nuova di questa. Qui resta com’è, e non perde niente.",18,"e9dcc2"],
			["Spot","%s • %s"%[Heroes.where(data),Heroes.ago(data)],17,"a99c88"]]:
		var words := Folio.words(line[1],line[2],line[3])
		words.name = line[0]
		words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		side.add_child(words)
	var go: Button = g.button("Apri TestFlight",testflight)
	go.name = "Renew"
	go.custom_minimum_size.y = 84
	go.add_theme_font_size_override("font_size",roundi(22*Emblem.big))
	go.add_theme_stylebox_override("normal",slab(g,true,"6a2b1a"))
	side.add_child(go)
	side.add_child(Folio.words("Se lì non c’è ancora, continua dal browser. Gli altri personaggi si giocano anche qui.",16,"a99c88"))
	side.add_child(above.duplicate())

static func remove(g,seat: int) -> Button:
	var b: Button = g.button("Elimina personaggio",farewell.bind(g,seat))
	b.name = "Erase"
	b.custom_minimum_size.y = 62
	b.add_theme_font_size_override("font_size",roundi(17*Emblem.big))
	b.add_theme_color_override("font_color",Color("ffab94"))
	return b

static func empty(g,side: Control,message: String):
	var space := Control.new()
	space.size_flags_vertical = Control.SIZE_EXPAND_FILL
	side.add_child(space)
	notice(side,message)
	var fresh: Button = g.button("Crea un personaggio",create.bind(g))
	fresh.name = "Create"
	fresh.custom_minimum_size.y = 84
	fresh.add_theme_font_size_override("font_size",roundi(20*Emblem.big))
	fresh.add_theme_stylebox_override("normal",slab(g,true,"6a2b1a"))
	side.add_child(fresh)
	var below := space.duplicate()
	if not moves(g):
		side.add_child(below)
		return
	var from: Button = g.button("Importa da un file",import.bind(g))
	from.name = "Import"
	from.custom_minimum_size.y = 66
	from.add_theme_font_size_override("font_size",roundi(17*Emblem.big))
	side.add_child(from)
	var hint := Folio.words("Un file esportato da un altro dispositivo diventa un nuovo personaggio. Quelli che hai già restano come sono.",16,"a99c88")
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	side.add_child(hint)
	side.add_child(below)

static func play(g,seat: int):
	if not Heroes.exists(seat):
		return
	if Heroes.ahead(Heroes.path(seat)):
		open(g)
		return
	if seat==Heroes.current and g.file==Heroes.path(seat):
		listing = false
		g.close()
		g.choosing = false
		g.set_physics_process(true)
		g.view()
		return
	Heroes.current = seat
	listing = false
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
	load("res://creation.gd").draw(g)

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
		g.CharacterSheet.portrait(hero,figure,Vector2(main.custom_minimum_size.x*.33,300),false,true)
		figure.get_child(-1).size_flags_vertical = Control.SIZE_EXPAND_FILL
		side.add_child(Folio.words(Heroes.called(data),34,"ffe7b8"))
		side.add_child(Folio.words(rank(hero),21,"e9dcc2"))
		side.add_child(Folio.words("%s • %s"%[Heroes.where(data),Heroes.ago(data)],18,"a99c88"))
	else:
		side.add_child(Folio.words("Salvataggio illeggibile",30,"ff9f7c"))
	body.add_child(side)
	side.add_child(Folio.words("Sparisce per sempre%s, con il livello, gli oggetti e la storia. Non si può annullare."%(" da qui e dal tuo account" if Cloud.one else " da questo dispositivo"),20,"ffb98a"))
	if data and moves(g):
		side.add_child(Folio.words("Se un giorno potresti rivolerlo, annulla e usa prima Esporta.",17))
	var ends := HBoxContainer.new()
	ends.add_theme_constant_override("separation",14)
	main.add_child(ends)
	# The way back lies where the finger has just touched "Elimina personaggio".
	for end in [["EraseYes","Elimina per sempre",erase.bind(g,seat),"7c1620"],["EraseNo","Annulla",open.bind(g),"1c1418"]]:
		var b: Button = g.button(end[1],end[2])
		b.name = end[0]
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size.y = 74
		b.add_theme_font_size_override("font_size",roundi(20*Emblem.big))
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

# The engine has no window for files on iPhone and iPad (4.7.2): there the
# characters travel with the account.
static func moves(g) -> bool:
	return not g.Native.apple()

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

# ---------------------------------------------------------------- account

# The way to the page of the account, or to the entrance.
static func account(g) -> Button:
	if not Cloud.service:
		return null
	var b: Button = g.button("Account" if Cloud.one else "Accedi",func():
		if Cloud.one:
			Cloud.one.visit()
		else:
			Cloud.service.leave(""))
	b.name = "Account"
	b.tooltip_text = "I tuoi accessi, esci, personaggi messi da parte" if Cloud.one else "Entra con il tuo account"
	b.custom_minimum_size = Vector2(150*Emblem.big,58)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.add_theme_font_size_override("font_size",roundi(18*Emblem.big))
	return b

# In a few words, which account it is and whether the characters are safe there.
static func weather() -> Label:
	var sky: String = {"first":"Leggo il tuo account…","well":"","away":"Senza rete: tutto resta qui e parte al ritorno","out":"Accesso scaduto: rientra da Account"}[Cloud.one.state]
	sky = "  •  ".join([whose(),sky].filter(func(part): return part!=""))
	var line := Folio.words(sky,16,"ffb98a" if Cloud.one.state in ["away","out"] else "a99c88")
	line.name = "Weather"
	line.autowrap_mode = TextServer.AUTOWRAP_OFF
	line.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return line

# A new device: the characters are in the account and must arrive first.
static func await_account(g):
	var main := frame(g,"I tuoi personaggi")
	listing = true
	var away: bool = Cloud.one.state=="away"
	var middle := VBoxContainer.new()
	middle.size_flags_vertical = Control.SIZE_EXPAND_FILL
	middle.alignment = BoxContainer.ALIGNMENT_CENTER
	middle.add_theme_constant_override("separation",18)
	main.add_child(middle)
	var line := Folio.words("Non riesco a leggere i personaggi del tuo account. Controlla la rete: riprovo da solo." if away else "Leggo i personaggi del tuo account…",22,"ffb98a" if away else "e9dcc2")
	line.name = "Waiting"
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	middle.add_child(line)
	if not away:
		return
	for act in [["Retry","Riprova",Cloud.one.go],["Create","Crea un personaggio nuovo",create.bind(g)]]:
		var b: Button = g.button(act[1],act[2])
		b.name = act[0]
		b.custom_minimum_size = Vector2(420,66)
		b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		b.add_theme_font_size_override("font_size",roundi(19*Emblem.big))
		middle.add_child(b)

# The same character went on here and on another device.
static func versions(g,side: Control,data: ConfigFile,hero: Heroes.Portrait,other: Dictionary):
	var seat := picked
	side.add_child(Folio.words("Questo personaggio è andato avanti su due dispositivi. Con quale versione continui? L’altra resta trenta giorni nella pagina Account.",17,"ffb98a"))
	var there := Heroes.decode(other.data)
	for one in [["Mine","Questa, di qui",rank(hero),data,true],["Theirs","L’altra",str(other.note),there,false]]:
		if not one[3]:
			continue
		var b: Button = g.button("%s\n%s\n%s • %s"%[one[1],one[2],Heroes.where(one[3]),Heroes.ago(one[3])],func():
			Cloud.one.choose(seat,one[4])
			open(g))
		b.name = one[0]
		b.size_flags_vertical = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size.y = 96
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.add_theme_font_size_override("font_size",roundi(17*Emblem.big))
		b.add_theme_stylebox_override("normal",slab(g,true,"6a2b1a" if one[4] else "2b1d17"))
		side.add_child(b)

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
	if g.Native.phone():
		# Large, and at the top: the keyboard covers the lower half.
		for thing in [field,box.get_ok_button(),box.get_cancel_button()]:
			thing.add_theme_font_size_override("font_size",26)
			thing.custom_minimum_size.y = 62
		box.popup(Rect2i(Vector2i((g.hud.get_viewport().get_visible_rect().size.x-620.)*.5,44),Vector2i(620,170)))
	else:
		box.popup_centered()
	field.grab_focus()

static func pick_file(g,mode: int,file: String,then: Callable):
	var box := FileDialog.new()
	box.access = FileDialog.ACCESS_FILESYSTEM
	box.file_mode = mode
	box.filters = ["*.json"]
	box.current_file = file
	box.file_selected.connect(then)
	if g.Native.on():
		# The window of the system. Android greys out files whose kind it does not
		# know, so there every file can be chosen: what is not a character is refused.
		box.use_native_dialog = true
		if g.Native.phone() and mode==FileDialog.FILE_MODE_OPEN_FILE:
			box.filters = []
		box.file_selected.connect(func(_where): box.queue_free())
		box.canceled.connect(box.queue_free)
	box.visibility_changed.connect(func():
		if not box.visible:
			box.queue_free())
	g.hud.add_child(box)
	box.popup_centered(Vector2i(900,560))
