extends Node

# The installed game does not let one in while a newer one is out. Usually
# boot.gd has already taken the files that changed before the game opened; this
# is for the rest: a version that needs a whole new installer, an answer that
# came late, a game that stays open for days. The page of the game publishes the
# answer, versione.json, see ota.gd. Without a network, or without that answer,
# one plays: the game never waits for it.
const Native = preload("res://native.gd")
const Ota = preload("res://ota.gd")
const Flight = preload("res://flight.gd")
const PLACE := "user://aggiornamento"
# Which version was already tried: a second try waits for the person, so that
# an installer that fails cannot close the game for ever.
const TRIED := PLACE+"/tentativo"
const TRIES := 5
const PIECE := 8<<20
# Seconds without a byte after which a download starts again from there, and
# how long an answer lasts for a game that stays open for days.
const STILL := 30.
const HOURS := 6.
static var one
# Tests write their own here.
static var started := Callable()

signal ended(code: int,body: PackedByteArray)
var g
var ask := HTTPRequest.new()
var pull := HTTPRequest.new()
var ota := Ota.new()
# The newer version, empty when there is none.
var next := {}
var asked_at := -INF
var again := 3
var stage := ""
var trouble := ""
# The server has no such file: only the last installers stay there.
var gone := false
var quiet := 0.
var seen := 0
# When the game was there, 0 once its pack is known to be good.
var begun := 0

static func begin(world):
	# On iPhone and iPad TestFlight or the App Store bring the new versions, and
	# the words for Android must not be read there.
	if Native.apple():
		Flight.begin(world)
		return
	if not world.Account.on():
		return
	if not one:
		one = new()
		one.name = "Renew"
		world.get_tree().root.add_child.call_deferred(one)
	one.g = world

# Whether the update stands before everything else.
static func due() -> bool:
	return one!=null and not one.next.is_empty()

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	# Each request goes to one address and to no other.
	for r in [ask,pull]:
		r.max_redirects = 0
		add_child(r)
	# On their own: while the game opens a frame can last for seconds.
	ask.use_threads = true
	ask.timeout = 20.
	ask.body_size_limit = 1<<16
	pull.use_threads = true
	pull.download_chunk_size = 1<<20
	pull.request_completed.connect(func(result,code,_headers,body): ended.emit(code if result==HTTPRequest.RESULT_SUCCESS else 0,body))
	add_child(ota)
	begun = Time.get_ticks_msec()
	check()

func prove():
	if begun:
		begun = 0
		Ota.proven()

func _notification(what):
	# Closed by its owner, not by a fault.
	if what==NOTIFICATION_WM_CLOSE_REQUEST or what==NOTIFICATION_WM_GO_BACK_REQUEST:
		prove()
	# A phone keeps a game open for days.
	if what==NOTIFICATION_APPLICATION_RESUMED and is_inside_tree() and next.is_empty() and Time.get_unix_time_from_system()-asked_at>HOURS*3600.:
		check()

func check():
	var came: Array = await latest()
	if not came:
		# The network may be late: a few times more, while one goes on.
		if again>0:
			again -= 1
			get_tree().create_timer(20.).timeout.connect(check)
		return
	next = came[0]
	if next.is_empty():
		clear()
	elif is_instance_valid(g) and g.choosing:
		# Whoever is playing meets it at the list of the characters.
		show()

# The newer version in an array, or an empty array without a network.
func latest() -> Array:
	asked_at = Time.get_unix_time_from_system()
	# boot.gd has just asked.
	if Engine.has_meta("veil_answer"):
		var text: String = Engine.get_meta("veil_answer")
		Engine.remove_meta("veil_answer")
		return [Ota.newer(text)]
	if ask.request(g.Account.site+"/versione.json",["Cache-Control: no-cache"])!=OK:
		return []
	var came: Array = await ask.request_completed
	if came[0]!=HTTPRequest.RESULT_SUCCESS:
		return []
	# A hotel network may answer with a page of its own.
	return [Ota.newer(came[3].get_string_from_utf8()) if came[1]==200 else {}]

# Installers only: the packs beside them belong to ota.gd.
static func clear(but:=""):
	for file in DirAccess.get_files_at(PLACE) if DirAccess.dir_exists_absolute(PLACE) else PackedStringArray():
		if file.begins_with("Echoes") and file!=but or file==TRIED.get_file() and not but:
			DirAccess.remove_absolute(PLACE+"/"+file)

func tried() -> bool:
	return FileAccess.file_exists(TRIED) and FileAccess.get_file_as_string(TRIED)==next.version

# ------------------------------------------------------------------ the page

func show():
	var page = g.Account.one
	var middle: VBoxContainer = page.sheet("C’è una versione nuova","Renew")
	var light := Ota.light(next)
	page.words(middle,"Hint","Per continuare a giocare serve la versione %s."%next.version,21)
	page.words(middle,"Safe","I tuoi personaggi restano al loro posto.",17,"d8c9a8")
	if stage:
		page.words(middle,"Stage",words(),21,"ffdfaa")
		if stage=="shut":
			page.act(middle,"Shut","Chiudi il gioco",func(): Native.leave(g))
		if stage=="pull":
			var bar := ProgressBar.new()
			bar.name = "Bar"
			bar.max_value = ota.total if light else next.size
			bar.value = ota.so_far() if light else seen
			bar.show_percentage = false
			bar.custom_minimum_size = Vector2(460,14)
			bar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			middle.add_child(bar)
		return
	if Native.desk() and not trouble and (light or not tried()):
		# On a computer it goes on by itself; a phone may be on a paid network.
		install.call_deferred()
		return
	if not light and not trouble and tried():
		trouble = "Se l’installazione non è andata a buon fine, riprova o scarica il file dal browser."
	if trouble:
		page.words(middle,"Notice",trouble,18,"ffb98a")
	page.act(middle,"Install","Riprova" if trouble else "Aggiorna" if light else "Aggiorna • %d MB"%roundi(next.size/1e6),install)
	page.act(middle,"Browser","Scarica dal browser",func(): page.browser(g.Account.site+"/accesso/" if gone or light else next.file))

func words() -> String:
	if ota.stage:
		return ota.words()
	return {"shut":"È pronta. Chiudi il gioco e riaprilo.","pull":"Scarico… %d di %d MB"%[roundi(seen/1e6),roundi(next.size/1e6)],"check":"Controllo il file…","start":"Il gioco si chiude, si aggiorna e si riapre da solo."}.get(stage,"")

func turn(to: String,why:=""):
	stage = to
	trouble = why
	if g.choosing:
		show()

func _process(delta):
	# By the clock: the engine shortens the time of slow pictures.
	if begun and Time.get_ticks_msec()-begun>5000:
		prove()
	if stage!="pull":
		return
	if ota.stage:
		paint(ota.so_far())
		return
	var now := size(next.name)+pull.get_downloaded_bytes()
	quiet = 0. if now!=seen else quiet+delta
	seen = now
	if quiet>STILL and pull.get_http_client_status()!=HTTPClient.STATUS_DISCONNECTED:
		quiet = 0.
		pull.cancel_request()
		ended.emit(0,PackedByteArray())
	paint(seen)

func paint(value: int):
	var panel = g.panel if is_instance_valid(g) else null
	var line = panel.find_child("Stage",true,false) if panel else null
	if line:
		line.text = words()
		panel.find_child("Bar",true,false).value = value

# --------------------------------------------------------------- the download

static func size(name_: String) -> int:
	var f := FileAccess.open(PLACE+"/"+name_,FileAccess.READ) if FileAccess.file_exists(PLACE+"/"+name_) else null
	return f.get_length() if f else 0

func install():
	if stage:
		return
	if Ota.light(next):
		pieces()
		return
	gone = false
	seen = size(next.name)
	turn("pull")
	DirAccess.make_dir_recursive_absolute(PLACE)
	clear(next.name)
	var where: String = PLACE+"/"+next.name
	var turns := 0
	while size(next.name)<next.size and turns<TRIES and not gone:
		var before := size(next.name)
		await piece(where,before)
		if size(next.name)>before:
			turns = 0
		else:
			turns += 1
			await get_tree().create_timer(minf(turns,3.)).timeout
	if gone:
		await missing()
		return
	if size(next.name)<next.size:
		turn("","Il download si è interrotto. Controlla la rete e riprova: riparte da dove era arrivato.")
		return
	turn("check")
	await get_tree().process_frame
	await get_tree().process_frame
	if FileAccess.get_sha256(where)!=next.sum:
		DirAccess.remove_absolute(where)
		turn("","Il file scaricato non è integro e l’ho eliminato. Riprova.")
		return
	# Under the notice about age nothing happens yet.
	while get_tree().paused:
		await get_tree().process_frame
	FileAccess.open(TRIED,FileAccess.WRITE).store_string(next.version)
	var file := ProjectSettings.globalize_path(where)
	if Native.phone():
		# The system asks for the yes of the person, and closes the game.
		turn("","Conferma l’installazione nella finestra di Android, poi riapri il gioco. La prima volta Android chiede di consentire l’installazione da questa app.")
		if not launch(file):
			turn("","Android non ha aperto il file. Scaricalo dal browser.")
		return
	turn("start")
	await parting()
	preload("res://full.gd").left()
	if not launch(file):
		turn("","Windows non ha avviato l’installazione. Scarica il file dal browser.")
		return
	get_tree().quit()

# A newer one took its place meanwhile, or this one was withdrawn.
func missing():
	var was: String = next.version
	var came: Array = await latest()
	if came and came[0].is_empty():
		next = {}
		stage = ""
		clear()
		if g.choosing:
			g.Roster.open(g)
		return
	if came and came[0].version!=was:
		next = came[0]
		stage = ""
		install()
		return
	turn("","Il file della versione nuova non è sul server. Riprova più tardi o scaricala dalla pagina del gioco.")

# Only the files that changed. They are laid over at the next start: a game that
# runs cannot change the code it runs with.
func pieces():
	gone = false
	turn("pull")
	if not await ota.compare(next):
		gone = ota.gone
	else:
		turn("pull")
		if await ota.bring(next):
			ota.stage = ""
			if not Native.desk():
				turn("shut")
				return
			turn("start")
			await parting()
			preload("res://full.gd").left()
			if not launch(""):
				turn("shut")
				return
			get_tree().quit()
			return
		gone = ota.gone
	if gone:
		await missing()
	else:
		turn("",ota.trouble)

# The last changes of the character leave first.
func parting():
	if g.Cloud.one and g.Cloud.one.state!="out" and g.Cloud.one.pending():
		await g.Cloud.one.deliver(4.)

# scripts/windows.nsi waits until the game is closed and opens it again.
static func launch(file: String) -> bool:
	if started.is_valid():
		return started.call(file)
	if not file:
		OS.set_restart_on_exit(true)
		return true
	if Native.phone():
		return OS.shell_open(file)==OK
	return OS.create_process(file,["/S","/RENEW"])>0

# One piece after the other, each added to the file when it is whole: a line
# that falls costs one piece. The engine throws away what it got of a file that
# broke off, so it cannot be asked to go on by itself.
func piece(where: String,from: int):
	quiet = 0.
	if pull.request(next.file,["Range: bytes=%d-%d"%[from,mini(from+PIECE,next.size)-1]])!=OK:
		return
	var came: Array = await ended
	# A server that knows no pieces gives everything.
	gone = came[0] in [404,410]
	if not came[0] in [200,206]:
		return
	var f := FileAccess.open(where,FileAccess.READ_WRITE if came[0]==206 and from else FileAccess.WRITE)
	if f:
		f.seek_end()
		f.store_buffer(came[1])
		# Now: whoever waits for this function goes on before its end.
		f.close()
