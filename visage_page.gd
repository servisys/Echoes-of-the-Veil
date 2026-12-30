extends RefCounted

# The page where a character gets a face: the figure on one side, on the other
# one shelf at a time of what can be chosen. Every choice has its name, colours
# are shown as they are. Used to create a character and to change its looks.
const Visage = preload("res://visage.gd")
const Folio = preload("res://folio.gd")
const Glass = preload("res://glass.gd")
const Heroes = preload("res://heroes.gd")
const SHELVES := [
	["Corpo",[Visage.SEX,Visage.HEIGHT,Visage.BUILD]],
	["Pelle",[Visage.SKIN]],
	["Occhi",[Visage.EYES,Visage.IRIS]],
	["Naso",[Visage.NOSE]],
	["Bocca",[Visage.MOUTH]],
	["Capelli",[Visage.HAIR,Visage.DYE]],
	["Barba",[Visage.BEARD]]]
const TITLES := ["Sesso","Altezza","Corporatura","Carnagione","Forma degli occhi","Colore degli occhi","Naso","Bocca","Acconciatura","Colore dei capelli","Barba"]
# From the smallest to the largest: the middle one is the first in the list.
const STEPS := [1,2,0,3,4]
const COLOURS := {Visage.SKIN:Visage.SKINS,Visage.IRIS:Visage.IRISES,Visage.DYE:Visage.DYES}

# "view" holds {hero, list, shelf, next, end}: a portrait to dress, the look
# being made, the open shelf, the word on the last button and what it calls.
# "back" is called to leave without keeping anything.
static func open(g,view: Dictionary,back: Callable):
	var Roster = load("res://roster.gd")
	var big := Glass.bold(g)
	var main: VBoxContainer = Roster.frame(g,"Aspetto",true)
	Glass.watch(g,open.bind(g,view,back))
	view.shelf = clampi(view.get("shelf",0),0,SHELVES.size()-1)
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation",26)
	main.add_child(body)
	var side := VBoxContainer.new()
	side.custom_minimum_size.x = main.custom_minimum_size.x*.33
	side.add_theme_constant_override("separation",8)
	body.add_child(side)
	var hero = view.hero
	hero.path.visage = view.list.duplicate()
	# Nothing covers the hair here.
	hero.loot.worn[1] = -1
	g.CharacterSheet.portrait(hero,side,Vector2(side.custom_minimum_size.x,200),true,true)
	var frame: Control = side.get_child(-1)
	frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",10)
	side.add_child(row)
	var chance := press(g,"A caso",func():
		view.list = Visage.any(hero.path.origin)
		show(g,view),big)
	chance.name = "Random"
	row.add_child(chance)
	var plain := press(g,"Da capo",func():
		view.list = Visage.plain()
		show(g,view),big)
	plain.name = "Plain"
	row.add_child(plain)
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation",8)
	body.add_child(column)
	if view.has("step"):
		load("res://creation.gd").steps(g,column,view.step)
	var choices := VBoxContainer.new()
	choices.name = "Choices"
	choices.size_flags_vertical = Control.SIZE_EXPAND_FILL
	choices.add_theme_constant_override("separation",6)
	column.add_child(choices)
	load("res://creation.gd").ends(g,column,["Back","Indietro",back],["Next" if view.has("step") else "Begin",view.next,func(): view.end.call(view.list)])
	show(g,view)

static func press(g,text: String,call: Callable,big: float) -> Button:
	var b: Button = g.button(text,call)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size.y = 56
	b.add_theme_font_size_override("font_size",roundi(18*big))
	return b

# The figure takes the new look where it stands, only the choices are drawn again.
static func show(g,view: Dictionary):
	var hero = view.hero
	var origin: int = hero.path.origin
	view.list = Visage.tidy(view.list,origin)
	hero.path.visage = view.list.duplicate()
	if view.has("keep"):
		view.keep.call(view.list,view.shelf)
	var frame: Control = g.panel.find_child("Portrait",true,false)
	frame.find_child("Preview",true,false).look.outfit(hero)
	g.CharacterSheet.approach(frame,view.shelf>0)
	var choices: Control = g.panel.find_child("Choices",true,false)
	for node in choices.get_children():
		choices.remove_child(node)
		node.queue_free()
	var big := Glass.bold(g)
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation",6)
	choices.add_child(tabs)
	for i in SHELVES.size():
		var tab := press(g,SHELVES[i][0],func():
			view.shelf = i
			show(g,view),big)
		tab.name = "Shelf%d"%i
		dress(g,tab,view.shelf==i)
		tab.disabled = i==6 and Visage.count(Visage.BEARD,origin,view.list[Visage.SEX])<2
		tabs.add_child(tab)
	if tabs.get_child(view.shelf).disabled:
		view.shelf = 0
		show.call_deferred(g,view)
	var gap := Control.new()
	gap.custom_minimum_size.y = 2
	choices.add_child(gap)
	for field in SHELVES[view.shelf][1]:
		# Colours nobody would see are not offered.
		if field==Visage.DYE and not Visage.dyed(view.list,origin):
			continue
		shelf(g,choices,view,field,origin,big)

static func dress(g,b: Button,lit: bool):
	var Roster = load("res://roster.gd")
	for state in ["normal","hover"]:
		var box: StyleBoxFlat = Roster.slab(g,lit,"4a2a18" if lit else ("1a1513" if state=="normal" else "33231b"))
		box.set_content_margin_all(6)
		b.add_theme_stylebox_override(state,box)

static func words(field: int,origin: int) -> Array:
	match field:
		Visage.SEX: return Visage.SEXES
		Visage.HEIGHT: return Visage.HEIGHTS
		Visage.BUILD: return Visage.BUILDS
		Visage.EYES: return Visage.EYE
		Visage.NOSE: return Visage.NOSE_
		Visage.MOUTH: return Visage.MOUTH_
		Visage.HAIR: return Visage.STYLE
		Visage.BEARD: return Visage.BEARDS[origin]
	return []

static func shelf(g,parent: Control,view: Dictionary,field: int,origin: int,big: float):
	var title := Folio.words(TITLES[field],17,"f0d6a0")
	parent.add_child(title)
	var tones := COLOURS.has(field)
	var row: Container
	var order := range(Visage.count(field,origin,view.list[Visage.SEX]))
	if field in [Visage.HEIGHT,Visage.BUILD]:
		order = STEPS.duplicate()
	if field==Visage.HAIR:
		# What the origin already wears is not offered twice.
		if Visage.twin(origin,view.list[Visage.SEX])>0:
			order.erase(Visage.twin(origin,view.list[Visage.SEX]))
	if tones or order.size()<6:
		row = HBoxContainer.new()
		row.add_theme_constant_override("separation",14 if tones else 8)
	else:
		row = GridContainer.new()
		row.columns = 4
		row.add_theme_constant_override("h_separation",8)
		row.add_theme_constant_override("v_separation",8)
	parent.add_child(row)
	var names := words(field,origin)
	for i in order:
		var lit: bool = view.list[field]==i or (field==Visage.HAIR and i==0 and not view.list[field] in order)
		var choose := func():
			view.list[field] = i
			show(g,view)
		var b: Button
		if tones:
			b = g.button("",choose)
			b.custom_minimum_size = Vector2(76,76)
			b.tooltip_text = "%s %d"%[TITLES[field],i+1]
			for state in ["normal","hover","pressed"]:
				var box := StyleBoxFlat.new()
				box.bg_color = Color(COLOURS[field][origin][i])
				box.set_corner_radius_all(38)
				box.set_border_width_all(5 if lit else 2)
				box.border_color = Color("ffd27a") if lit else Color("5d4629")
				b.add_theme_stylebox_override(state,box)
		else:
			b = press(g,names[i],choose,big*.95)
			dress(g,b,lit)
		b.name = "Pick%d_%d"%[field,i]
		row.add_child(b)
