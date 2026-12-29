extends Control

# The first thing an installed game runs: it asks for the newest version, takes
# the files that changed and opens the game with them. Without a network, or
# without an answer in a few seconds, it opens what is here. See ota.gd.
const Ota = preload("res://ota.gd")
const FIRST := "res://world.tscn"
const PATIENCE := 4.
# On a phone, that may be on a paid network, a larger download waits for a yes.
const LARGE := 20e6
var ota := Ota.new()
var next := {}
var middle := VBoxContainer.new()
var line: Label
var bar := ProgressBar.new()
var fonts := []

func _ready():
	Engine.set_meta("veil_installed",Ota.plain(Ota.setting("version")))
	look()
	if not Ota.site() or not Ota.setting("update_key") or DisplayServer.get_name()=="headless" and not Ota.trial:
		enter()
		return
	add_child(ota)
	Ota.sweep()
	# What is laid over later must be known already: this version, not that of the installer.
	var before := Ota.laid()
	var text := await ask()
	if text:
		Engine.set_meta("veil_answer",text)
		next = Ota.newer(text)
		if before and next and not Ota.numbers(before.version)<Ota.numbers(next.version):
			next = {}
		if not next:
			Ota.drop()
		if next and Ota.light(next):
			start()
			return
	enter()

func ask() -> String:
	var line_ := HTTPRequest.new()
	line_.use_threads = true
	line_.max_redirects = 0
	line_.body_size_limit = 1<<16
	line_.timeout = PATIENCE
	add_child(line_)
	if line_.request(Ota.site()+"/versione.json",["Cache-Control: no-cache"])!=OK:
		return ""
	var came: Array = await line_.request_completed
	line_.queue_free()
	return came[3].get_string_from_utf8() if came[0]==HTTPRequest.RESULT_SUCCESS and came[1]==200 else ""

func start():
	clear()
	say("Aggiorno il gioco",21)
	line = say("",21,"ffdfaa")
	bar.custom_minimum_size = Vector2(460,14)
	bar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	bar.show_percentage = false
	bar.value = 0
	middle.add_child(bar)
	if not ota.runs and not await ota.compare(next):
		failed()
		return
	if Ota.kind()=="android" and ota.total>LARGE and not ota.taken:
		clear()
		say("C’è una versione nuova del gioco",21)
		say("I tuoi personaggi restano al loro posto.",17,"d8c9a8")
		act("Aggiorna • %d MB"%roundi(ota.total/1e6),bring)
		return
	bring()

func bring():
	if not is_instance_valid(line) or not line.is_inside_tree():
		clear()
		say("Aggiorno il gioco",21)
		line = say("",21,"ffdfaa")
		middle.add_child(bar)
	if await ota.bring(next):
		enter()
	else:
		failed()

func failed():
	clear()
	say("L’aggiornamento non è finito",21)
	say(ota.trouble,18,"ffb98a")
	act("Riprova",func():
		# The server may have a newer one by now, or have taken this one back.
		ota.runs = []
		get_tree().reload_current_scene())
	act("Scarica dal browser",func(): OS.shell_open(Ota.site()+"/accesso/"))

func _process(_delta):
	if ota.stage and is_instance_valid(line) and line.is_inside_tree():
		line.text = ota.words()
		bar.max_value = maxi(ota.total,1)
		bar.value = ota.so_far()

func enter():
	Ota.lay()
	# The words are painted before the game takes the whole computer.
	for i in 2:
		await get_tree().process_frame
	get_tree().change_scene_to_file(FIRST)

# ------------------------------------------------------------------- the page

func look():
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var night := ColorRect.new()
	night.color = Color(.0627,.0824,.1333)
	night.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(night)
	for file in ["cinzel-latin-700-normal","alegreya-latin-700-normal"]:
		var path := "res://assets/fonts/%s.woff2"%file
		fonts.append(load(path) if ResourceLoader.exists(path) else ThemeDB.fallback_font)
	middle.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	middle.alignment = BoxContainer.ALIGNMENT_CENTER
	middle.add_theme_constant_override("separation",16)
	add_child(middle)
	clear()

func clear():
	for child in middle.get_children():
		middle.remove_child(child)
		if child!=bar:
			child.queue_free()
	var title := say("Echoes of the Veil",44,"ffdfa3")
	title.add_theme_font_override("font",fonts[0])

func say(text: String,size_: int,color:="e9dcc2") -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_override("font",fonts[1])
	l.add_theme_font_size_override("font_size",size_)
	l.add_theme_color_override("font_color",Color(color))
	middle.add_child(l)
	return l

func act(text: String,call: Callable):
	var b := Button.new()
	b.name = "Act%d"%middle.get_child_count()
	b.text = text
	b.custom_minimum_size = Vector2(460,60)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.add_theme_font_override("font",fonts[1])
	b.add_theme_font_size_override("font_size",20)
	b.pressed.connect(call)
	middle.add_child(b)
	if get_viewport().gui_get_focus_owner()==null:
		b.grab_focus()

func _exit_tree():
	for one in [bar,ota]:
		if not one.get_parent():
			one.free()

func _notification(what):
	if what==NOTIFICATION_WM_GO_BACK_REQUEST:
		get_tree().quit()
