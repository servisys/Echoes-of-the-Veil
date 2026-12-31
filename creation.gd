extends RefCounted

# A new character, one question for each page: race, class, looks, name. The
# figure keeps a third of the glass, a page shows few large things, and what
# one may want to know more about waits behind a button.
const Heroes = preload("res://heroes.gd")
const Folio = preload("res://folio.gd")
const Emblem = preload("res://emblem.gd")
const Glass = preload("res://glass.gd")
const Pages = preload("res://pages.gd")
const Path = preload("res://path.gd")
const Calls = preload("res://calling_pages.gd")
const Look = preload("res://visage_page.gd")
const Races = preload("res://races.gd")
const Trade = preload("res://trade_pages.gd")
const STEPS := ["Razza","Classe","Valori","Aspetto","Nome"]
enum {RACE,CLASS,SCORES,LOOKS,NAME}

static func desk():
	return load("res://roster.gd")

# "draft" of roster.gd is what is being made: name, origin, vocation, visage,
# step, and while a class is read "reading" and "side".
static func draw(g):
	var draft: Dictionary = desk().draft
	match draft.get("step",RACE):
		RACE: race(g,draft)
		CLASS:
			if draft.get("reading",false):
				read(g,draft)
			else:
				calling(g,draft)
		SCORES: scores(g,draft)
		LOOKS: looks(g,draft)
		NAME: named(g,draft)

static func go(g,step: int):
	# Nobody walks past the class with one that their people does not teach.
	if step>CLASS and not Races.allows(desk().draft.origin,desk().draft.vocation):
		step = CLASS
	desk().draft.step = step
	desk().draft.reading = false
	draw(g)

static func figure(draft: Dictionary) -> Heroes.Portrait:
	var hero := Heroes.Portrait.new()
	# The page of the classes shows what each may find, the others how one starts.
	hero.whole = draft.get("step",RACE)==CLASS
	hero.path.origin = draft.origin
	hero.path.choose(draft.vocation)
	hero.path.visage = Path.Visage.tidy(draft.get("visage",[]),draft.origin)
	return hero

# The figure on the left, a column for the page on the right.
static func stage(g,draft: Dictionary) -> VBoxContainer:
	var main: VBoxContainer = desk().frame(g,"",true)
	Glass.watch(g,draw.bind(g))
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation",18)
	main.add_child(body)
	g.CharacterSheet.portrait(figure(draft),body,Vector2(main.custom_minimum_size.x*.33,300),draft.get("step",RACE)==NAME,true)
	if draft.get("step",RACE)==CLASS:
		var later := Folio.words("Anteprima: corredo da trovare",17,"e8c06a")
		later.name = "Later"
		later.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		body.get_child(0).add_child(later)
		later.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE,Control.PRESET_MODE_MINSIZE,10)
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation",12)
	body.add_child(column)
	steps(g,column,draft.get("step",RACE))
	return column

# Where one is, and the way to any other page.
static func steps(g,parent: Control,now: int):
	var row := HBoxContainer.new()
	row.name = "Steps"
	row.add_theme_constant_override("separation",8)
	parent.add_child(row)
	for i in STEPS.size():
		var b := Look.press(g,STEPS[i],go.bind(g,i),Emblem.big)
		b.name = "Step%d"%i
		b.custom_minimum_size.y = 58
		b.focus_mode = Control.FOCUS_NONE
		Look.dress(g,b,i==now)
		row.add_child(b)

static func ends(g,parent: Control,back: Array,next: Array):
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",12)
	parent.add_child(row)
	for end in [back,next]:
		var last: bool = end==next
		var b: Button = g.button(end[1],end[2])
		b.name = end[0]
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.size_flags_stretch_ratio = 1.5 if last else 1.
		b.custom_minimum_size.y = 74
		b.add_theme_font_size_override("font_size",roundi((21 if last else 18)*Emblem.big))
		if last:
			b.add_theme_stylebox_override("normal",desk().slab(g,true,"6a2b1a"))
		row.add_child(b)

# Words that scroll under a finger when they are longer than their place.
static func pane(parent: Control) -> VBoxContainer:
	var scroll := ScrollContainer.new()
	scroll.name = "Words"
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	parent.add_child(scroll)
	var words := VBoxContainer.new()
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.add_theme_constant_override("separation",8)
	words.mouse_filter = Control.MOUSE_FILTER_PASS
	scroll.add_child(words)
	return words

static func title(g,parent: Control,value: String,tint:="f0d6a0") -> Label:
	var l := Folio.words(value,25,tint)
	l.add_theme_font_override("font",g.skin.TITLE)
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	parent.add_child(l)
	return l

# ------------------------------------------------------------- the pages

static func race(g,draft: Dictionary):
	var column := stage(g,draft)
	var row := GridContainer.new()
	row.name = "Peoples"
	row.columns = ceili(Path.ORIGINS.size()/2.)
	row.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	row.add_theme_constant_override("h_separation",26)
	row.add_theme_constant_override("v_separation",6)
	column.add_child(row)
	# Two rows of the same length, as large as the page allows.
	var side := clampf((Glass.room(g).size.x*.64-30.)/ceilf(Path.ORIGINS.size()/2.)-34.,56.*Emblem.big,68.*Emblem.big)
	for i in Path.ORIGINS.size():
		var b: Emblem = desk().seal("Origin%d"%i,Pages.ORIGIN[i],"8c6a3c",side,Path.ORIGINS[i],func():
			draft.origin = i
			draft.vocation = Races.near(i,draft.vocation)
			draft.erase("shelf")
			draw(g),Races.SHORT.get(i,Path.ORIGINS[i]))
		b.on = draft.origin==i
		b.lit = b.on
		row.add_child(b)
	var top := HBoxContainer.new()
	column.add_child(top)
	title(g,top,Path.ORIGINS[draft.origin]).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var first: bool = Heroes.seats().is_empty()
	# On a new device this is the first page, and the list has the same button.
	var entry: Button = desk().account(g) if first else null
	# Whoever has no character yet finds the way out only here.
	if entry and desk().Cloud.one:
		entry.text = "Account • Esci"
	if entry:
		top.add_child(entry)
	# In the wrong account there are no characters: this says why.
	if entry and desk().whose():
		var whose := Folio.words(desk().whose(),16,"d8c9a8")
		whose.name = "Who"
		column.add_child(whose)
	var plan: Array = g.arts.ORIGIN[draft.origin]
	var words := pane(column)
	var root := Folio.words(Path.ROOTS[draft.origin]+".",18,"e9dcc2")
	words.add_child(root)
	var gift := Folio.words("%s: %s"%[plan[1],plan[6]],18,"d2c9b8")
	gift.name = "GiftOrigin"
	words.add_child(gift)
	ends(g,column,["Import","Importa",desk().import.bind(g)] if first else ["Back","Indietro",desk().open.bind(g)],["Next","Avanti",go.bind(g,CLASS)])
	# No window for files there, see moves().
	if first and not desk().moves(g):
		column.find_child("Import",true,false).hide()

static func calling(g,draft: Dictionary):
	var column := stage(g,draft)
	var again := draw.bind(g)
	Calls.shelves(g,column,draft,again)
	Calls.medals(column,draft,again,Glass.room(g).size.x*.64-30.)
	var p := Calls.Vocations.page(draft.vocation)
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation",14)
	line.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(line)
	var about := VBoxContainer.new()
	about.name = "About"
	about.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	about.add_theme_constant_override("separation",0)
	line.add_child(about)
	title(g,about,p.name,Color(p.tint).lerp(Color("ffe7b8"),.5).to_html(false)).name = "ClassName"
	var words := pane(about)
	words.add_theme_constant_override("separation",0)
	words.add_child(Folio.words(" • ".join(p.roles)+" • "+Calls.HARD[p.hard],17,"e9dcc2"))
	words.add_child(Folio.words(p.line,17,"d2c9b8"))
	if not Races.allows(draft.origin,draft.vocation):
		var no := Folio.words("Non è un mestiere per %s."%Races.MANY[draft.origin],17,"ff9f7c")
		no.name = "Barred"
		words.add_child(no)
		words.move_child(no,0)
	var more := Look.press(g,"Scopri",func():
		draft.reading = true
		draft.side = ""
		draw(g),Emblem.big*1.05)
	more.name = "Read"
	more.size_flags_horizontal = Control.SIZE_FILL
	more.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	more.custom_minimum_size = Vector2(150*Emblem.big,70)
	line.add_child(more)
	ends(g,column,["Back","Indietro",go.bind(g,RACE)],["Next","Avanti",go.bind(g,SCORES)])
	bar(g,draft)

static func bar(g,draft: Dictionary):
	g.panel.find_child("Next",true,false).disabled = not Races.allows(draft.origin,draft.vocation)

# Everything about a class and its three paths, on a page of its own.
static func read(g,draft: Dictionary):
	var column := stage(g,draft)
	Calls.about(g,column,draft,draw.bind(g))
	ends(g,column,["Close","Altre classi",go.bind(g,CLASS)],["Next","Scelgo questa",go.bind(g,SCORES)])
	bar(g,draft)

# Six abilities with the distribution of the class already made: whoever is in
# a hurry goes on, whoever wants another character moves the points.
static func scores(g,draft: Dictionary):
	var column := stage(g,draft)
	var held: Dictionary = draft.get("sheet",{})
	# A distribution belongs to the class it was made for.
	if held.get("vocation","")!=draft.vocation:
		held = {"vocation":draft.vocation,"scores":Path.Dice.suggested(draft.vocation)}
		draft.sheet = held
	Trade.spend(g,column,{"vocation":draft.vocation,"origin":draft.origin,"scores":held.scores},func(list: Array):
		held.scores = list
		draw(g))
	var p := Calls.Vocations.page(draft.vocation)
	pane(column).add_child(Folio.words("%s: già distribuite nel modo consigliato. La caratteristica principale è %s, in oro. I tiri li fa il gioco da solo."%[p.name,Path.Dice.NAMES[Path.Talents.trade(draft.vocation).KEY]],17,"d2c9b8"))
	ends(g,column,["Back","Indietro",go.bind(g,CLASS)],["Next","Avanti",go.bind(g,LOOKS)])

static func looks(g,draft: Dictionary):
	var view := {"hero":figure(draft),"list":Path.Visage.tidy(draft.get("visage",[]),draft.origin),"next":"Avanti","step":LOOKS,"shelf":draft.get("face",0)}
	view.end = func(list: Array):
		draft.visage = list
		go(g,NAME)
	view.keep = func(list: Array,shelf: int):
		draft.visage = list.duplicate()
		draft.face = shelf
	Look.open(g,view,go.bind(g,SCORES))

static func named(g,draft: Dictionary):
	var column := stage(g,draft)
	var space := Control.new()
	space.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(space)
	column.add_child(Folio.words("Come si chiama?",20,"f0d6a0"))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",14)
	column.add_child(row)
	var name_: Button = g.button(draft.name,func():
		desk().ask(g,"Come si chiama?",draft.name,func(value: String):
			draft.name = Heroes.tidy(value)
			draw(g)))
	name_.name = "Name"
	name_.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_.custom_minimum_size.y = 92
	name_.add_theme_font_size_override("font_size",roundi(28*Emblem.big))
	name_.tooltip_text = "Tocca per cambiare nome"
	row.add_child(name_)
	row.add_child(desk().seal("Dice","sync","6a5236",92.,"Un altro nome",func():
		draft.name = Heroes.NAMES.filter(func(n): return n!=draft.name).pick_random()
		draw(g)))
	column.add_child(Folio.words("Tocca il nome per scriverne uno tuo.",17,"a99c88"))
	var p := Calls.Vocations.page(draft.vocation)
	column.add_child(Folio.words("%s • %s"%[Path.ORIGINS[draft.origin],p.name],21,"e9dcc2"))
	column.add_child(space.duplicate())
	ends(g,column,["Back","Indietro",go.bind(g,LOOKS)],["Begin","Inizia l’avventura",func():
		# The account may have filled the place meanwhile.
		if Heroes.exists(desk().picked):
			desk().picked = Heroes.vacant()
		if Heroes.create(desk().picked,draft.name,draft.origin,p.trunk,draft.vocation,Path.Visage.tidy(draft.get("visage",[]),draft.origin),draft.get("sheet",{}).get("scores",[]) if draft.get("sheet",{}).get("vocation","")==draft.vocation else []):
			desk().play(g,desk().picked)
		else:
			desk().open(g,"Non riesco a salvare su questo dispositivo.")])
