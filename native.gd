extends Node

# What the page does around the game in a browser (scripts/public_web.py), for
# the installed game on Windows, Android, iPhone and iPad: the notice about age, the whole
# screen, the Back button and the way out. Nothing here runs in a browser or
# from the sources.
const TITLE = preload("res://assets/fonts/cinzel-latin-700-normal.woff2")
const TEXT = preload("res://assets/fonts/alegreya-latin-700-normal.woff2")
const FILE := "user://schermo.cfg"
const ADULT := "user://adulto.cfg"
# Tests put "windows", "android" or "ios" here.
static var trial := ""
static var screen: Screen
var g

static func on() -> bool:
	return trial!="" or (OS.has_feature("template") and not OS.has_feature("web") and DisplayServer.get_name()!="headless")

static func phone() -> bool:
	return trial in ["android","ios"] or (trial=="" and on() and OS.has_feature("mobile"))

# iPhone and iPad. Apple wants no button that closes an app, and brings the new
# versions itself.
static func apple() -> bool:
	return trial=="ios" or (trial=="" and on() and OS.has_feature("ios"))

static func desk() -> bool:
	return on() and not phone()

static func setup(game):
	if not on():
		return
	var n = new()
	n.name = "Native"
	n.g = game
	n.process_mode = Node.PROCESS_MODE_ALWAYS
	game.add_child(n)
	# The world is built again for every character: the window only once.
	if desk() and not screen:
		screen = Screen.new()
		screen.begin()
	if not FileAccess.file_exists(ADULT):
		n.gate()

# --------------------------------------------------------------- the window

# Answers like veilFull in the page, see glass.gd.
class Screen:
	var full := true
	func can() -> bool:
		return true
	func on() -> bool:
		return full
	func begin():
		var data := ConfigFile.new()
		if data.load(FILE)==OK:
			full = data.get_value("schermo","intero",true)==true
		put()
	func turn():
		full = not full
		var data := ConfigFile.new()
		data.set_value("schermo","intero",full)
		data.save(FILE)
		put()
	func put():
		if DisplayServer.get_name()=="headless":
			return
		DisplayServer.window_set_min_size(Vector2i(960,540))
		if full:
			# The game opens like this, see project.godot.
			if DisplayServer.window_get_mode()!=DisplayServer.WINDOW_MODE_FULLSCREEN:
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
			return
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		var free := DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen())
		var size := Vector2i(Vector2(free.size)*.8)
		DisplayServer.window_set_size(size)
		DisplayServer.window_set_position(free.position+(free.size-size)/2)

func _input(event):
	if not screen or not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.keycode==KEY_F11 or (event.keycode==KEY_ENTER and event.alt_pressed):
		screen.turn()
		get_viewport().set_input_as_handled()
		if g.panel and g.panel.find_child("Full",true,false):
			g.CharacterSheet.open(g,7)

# -------------------------------------------------------------- the way out

func _notification(what):
	if what==NOTIFICATION_WM_GO_BACK_REQUEST:
		back()

# The Back button of Android closes what is open, one step at a time. From the
# world it opens the options, where the way out is.
func back():
	if get_tree().paused:
		leave(g)
	elif g.choosing:
		var roster = g.Roster
		var listed: bool = g.panel and g.panel.find_child("Seats",true,false)
		if g.Renew.due() and g.panel and g.panel.find_child("Renew",true,false):
			leave(g)
			return
		if g.Account.one and g.Account.one.waiting():
			g.Account.one.give_up()
			return
		if not listed and (not roster.Heroes.seats().is_empty() or g.panel and g.panel.find_child("Desk",true,false)):
			roster.open(g)
		elif listed and roster.Heroes.exists(roster.Heroes.current) and g.file==roster.Heroes.path(roster.Heroes.current):
			roster.play(g,roster.Heroes.current)
		else:
			leave(g)
	elif g.panel:
		g.action(KEY_ESCAPE)
	elif g.party or not g.is_physics_processing():
		return
	else:
		g.CharacterSheet.open(g,7)

static func leave(g):
	if not g.party and not g.save():
		return
	# What is new goes to the account, if that is quick.
	var cloud = g.Cloud.one
	if cloud and cloud.state!="out" and cloud.pending():
		g.say("Mando i progressi al tuo account…")
		await cloud.deliver(4.)
	g.Full.left()
	g.get_tree().quit()

static func version() -> String:
	return str(ProjectSettings.get_setting("application/config/version",""))

# ------------------------------------------------------- the notice about age

# Asked once. The game underneath stands still and receives nothing.
func gate():
	get_tree().paused = true
	var layer := CanvasLayer.new()
	layer.name = "Gate"
	layer.layer = 99
	add_child(layer)
	var night := ColorRect.new()
	night.color = Color("120c10")
	night.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(night)
	var middle := CenterContainer.new()
	middle.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	night.add_child(middle)
	var list := VBoxContainer.new()
	list.custom_minimum_size.x = 760
	list.add_theme_constant_override("separation",20)
	middle.add_child(list)
	for line in [["18+",TITLE,64,"d8574f"],["Vietato ai minori di 18 anni",TITLE,34,"ffdfaa"],["Questo gioco mostra violenza esplicita, sangue e mutilazioni.",TEXT,25,"e9dcc6"]]:
		var l := Label.new()
		l.text = line[0]
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.add_theme_font_override("font",line[1])
		l.add_theme_font_size_override("font_size",line[2])
		l.add_theme_color_override("font_color",Color(line[3]))
		list.add_child(l)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation",24)
	list.add_child(row)
	for act in [["No","Esci",func(): g.Full.left(); get_tree().quit()],["Yes","Ho almeno 18 anni",func(): grown(layer)]]:
		var b: Button = g.button(act[1],act[2])
		b.name = act[0]
		b.custom_minimum_size = Vector2(300,76)
		b.add_theme_font_size_override("font_size",24)
		row.add_child(b)
	if apple():
		# One leaves with the gesture of the system; the notice stays until then.
		row.get_node("No").hide()

func grown(layer: Node):
	var data := ConfigFile.new()
	data.set_value("adulto","si",true)
	data.save(ADULT)
	layer.queue_free()
	get_tree().paused = false
