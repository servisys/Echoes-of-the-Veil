extends Node

# The account in the installed game, where no page stands around it. The person
# enters in the browser of the system: the game shows a code, they confirm it
# on the page of the account, and a secret born here becomes the session. The
# rules are in accounts/README.md, "Le app installate". To cloud.gd this is the
# same as veilAccount in the page. One setting switches it on, account_site in
# project.godot: with an address one plays only with an account.
const Heroes = preload("res://heroes.gd")
const Native = preload("res://native.gd")
const FILE := "user://accesso.dat"
const NOWHERE := "user://nobody"
# Characters made before there was an account, and where it is written that
# they have already gone into one.
const BEFORE := "user://heroes"
static var one
# Tests write the address, the file and what opens the browser here.
static var site := str(ProjectSettings.get_setting("application/config/account_site","")).trim_suffix("/")
static var opened := Callable()

var g
var kept := {}
var late := false
var busy := false
var said := ""
var asked := HTTPRequest.new()
var clock := Timer.new()

static func on() -> bool:
	return Native.on() and site!=""

# Before the characters are read.
static func begin(world):
	if not on():
		return
	if not one:
		one = new()
		one.name = "Account"
		one.kept = one.recall()
		one.ready_cloud()
		world.get_tree().root.add_child.call_deferred(one)
	one.g = world
	if not one.who():
		Heroes.folder = NOWHERE
		Heroes.ancient = ""

# Whether the entrance stands before everything else.
static func outside() -> bool:
	return one!=null and one.who()==""

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	asked.timeout = 20.
	# The secret goes to one address and to no other.
	asked.max_redirects = 0
	add_child(asked)
	clock.one_shot = true
	clock.timeout.connect(poll)
	add_child(clock)
	if waiting():
		poll()

func _notification(what):
	# Back from the browser: the answer may already be there.
	if what in [NOTIFICATION_APPLICATION_FOCUS_IN,NOTIFICATION_APPLICATION_RESUMED] and is_inside_tree() and waiting():
		poll()

# ----------------------------------------------------------- what is remembered

# The secret, and whose it is. Never in a log nor beside the characters. The
# lock is the number of the device: a copy of the file opens nothing elsewhere.
func recall() -> Dictionary:
	if not FileAccess.file_exists(FILE):
		return {}
	var f := FileAccess.open_encrypted_with_pass(FILE,FileAccess.READ,lock())
	var page = JSON.parse_string(f.get_as_text()) if f else null
	return page if page is Dictionary and page.get("site")==site and page.get("secret") is String else {}

func remember(page: Dictionary):
	kept = page
	if page.is_empty():
		DirAccess.remove_absolute(FILE)
		return
	page.site = site
	var f := FileAccess.open_encrypted_with_pass(FILE,FileAccess.WRITE,lock())
	if f:
		f.store_string(JSON.stringify(page))

static func lock() -> String:
	return "veil "+OS.get_unique_id()

static func base64url(bytes: PackedByteArray) -> String:
	return Marshalls.raw_to_base64(bytes).replace("+","-").replace("/","_").replace("=","")

# ------------------------------------------------------- as veilAccount answers

func who() -> String:
	return str(kept.get("player",""))

# Kept with the secret, to be said without a network too.
func known(email: String):
	if who() and kept.get("email","")!=email:
		kept.email = email
		remember(kept)

func unsaved(yes: bool):
	late = yes

func leave(why: String):
	if why=="altrove":
		remember({})
		said = "Hai cominciato a giocare con questo account da un altro dispositivo, quindi qui sei uscito. I progressi fatti qui non sono persi: arrivano all’account quando rientri."
		again()
	elif why=="scaduto":
		# Nobody is playing yet: back to the entrance, the characters stay here.
		remember({})
		said = "L’accesso è scaduto. Entra di nuovo: i personaggi ti aspettano."
		# Behind the first curtain the list has still to come, and finds the door.
		if g.choosing:
			again()
	elif g.Cloud.one and g.Cloud.one.state=="out":
		door("L’accesso è scaduto. Entra di nuovo per mandare i progressi al tuo account.")
	else:
		desk(why=="esci")

func ready_cloud():
	var Cloud = load("res://cloud.gd")
	Cloud.service = self
	Cloud.email = str(kept.get("email",""))
	Cloud.badge = "app"
	Cloud.address = site+"/api/"
	Cloud.headers = PackedStringArray(["Authorization: Bearer "+str(kept.get("secret",""))])

# ------------------------------------------------------------------ the way in

func waiting() -> bool:
	return kept.has("code")

# A new secret each time. Only its digest leaves the game before the yes.
func enter():
	if busy:
		return
	said = ""
	var secret := base64url(Crypto.new().generate_random_bytes(32))
	var reply := await post("/auth/app/ask",{"app":"ios" if Native.apple() else "android" if Native.phone() else "windows","key":base64url(secret.sha256_buffer())},"")
	if reply.code!=200:
		door(trouble(reply))
		return
	var code := str(reply.body.get("code",""))
	var page := str(reply.body.get("page",""))
	# Nothing but the page of the account is ever opened.
	if code.length()!=8 or not page.begins_with(site+"/"):
		door("Il server ha risposto in modo inatteso. Riprova più tardi.")
		return
	remember({"secret":secret,"code":code,"page":page,"until":Time.get_unix_time_from_system()+float(reply.body.get("seconds",600)),"every":clampf(float(reply.body.get("every",5)),1.,30.),"back":kept if who() else {}})
	door()
	browser(page)
	clock.start(kept.every)

static func browser(page: String):
	if opened.is_valid():
		opened.call(page)
	else:
		OS.shell_open(page)

func poll():
	if busy or not waiting():
		return
	clock.stop()
	var secret: String = kept.secret
	var reply := await post("/auth/app/ready",{},secret)
	# Given up while the answer was on its way.
	if not waiting() or kept.secret!=secret:
		return
	if reply.code==200 and reply.body.get("result")=="in" and str(reply.body.get("player","")):
		var email = reply.body.get("email")
		entered(str(reply.body.player),email if email is String else "")
	elif reply.code in [401,403]:
		give_up("Il codice è scaduto o è stato rifiutato. Ricomincia da Entra." if reply.code==401 else trouble(reply))
	elif Time.get_unix_time_from_system()>kept.until+60.:
		give_up("Il codice è scaduto. Ricomincia da Entra.")
	else:
		# No network: the same question again, nothing is lost.
		clock.start(kept.every)

func give_up(why:=""):
	clock.stop()
	# Whoever was only entering again keeps playing as before.
	remember(kept.back)
	if who() and not g.Cloud.one:
		# The game was opened again meanwhile, as if nobody were inside.
		again()
	else:
		door(why)

func entered(player: String,email: String):
	remember({"secret":kept.secret,"player":player,"email":email})
	adopt(player)
	# The browser is still in front.
	if Native.desk():
		DisplayServer.window_request_attention()
	again()

# Characters made on this device before the account go with the first who
# enters. The files stay where they were, too.
static func adopt(player: String):
	var gone := BEFORE+"/account"
	var folder := "user://players/"+player
	if FileAccess.file_exists(gone) or not DirAccess.dir_exists_absolute(BEFORE):
		return
	DirAccess.make_dir_recursive_absolute(folder)
	for seat in Heroes.SEATS:
		var old := "%s/%d.json"%[BEFORE,seat]
		if not FileAccess.file_exists(old):
			continue
		for free in Heroes.SEATS:
			var place := "%s/%d.json"%[folder,free]
			if not FileAccess.file_exists(place):
				DirAccess.copy_absolute(old,place)
				break
	var f := FileAccess.open(gone,FileAccess.WRITE)
	if f:
		f.store_string(player)

static func older() -> bool:
	return DirAccess.dir_exists_absolute(BEFORE) and not FileAccess.file_exists(BEFORE+"/account") and range(Heroes.SEATS).any(func(seat): return FileAccess.file_exists("%s/%d.json"%[BEFORE,seat]))

# The world is built again for whoever is inside now, or for nobody.
func again():
	var Cloud = load("res://cloud.gd")
	if Cloud.one:
		# It may be the one that is calling.
		Cloud.one.clock.stop()
		Cloud.one.queue_free()
		Cloud.one = null
	Heroes.changed = Callable()
	Heroes.current = -1
	Heroes.greeted = false
	Heroes.folder = NOWHERE
	Heroes.ancient = ""
	g.Roster.picked = -1
	g.Roster.listing = false
	g.file = ""
	late = false
	ready_cloud()
	g.get_tree().reload_current_scene()

func out():
	# Without a network the session stays open there until it ends by itself or
	# is closed from the page of the account; here it is gone.
	if busy:
		return
	if g.Cloud.one and g.Cloud.one.state!="out":
		await post("/auth/leave",{},kept.secret)
	remember({})
	again()

func post(path: String,body: Dictionary,secret: String) -> Dictionary:
	busy = true
	var head := PackedStringArray(["Content-Type: application/json","X-Veil: app"])
	if secret:
		head.append("Authorization: Bearer "+secret)
	var reply := {"code":0,"body":{}}
	if asked.request(site+path,head,HTTPClient.METHOD_POST,JSON.stringify(body))==OK:
		var came: Array = await asked.request_completed
		if came[0]==HTTPRequest.RESULT_SUCCESS:
			var page = JSON.parse_string(came[3].get_string_from_utf8())
			reply = {"code":came[1],"body":page if page is Dictionary else {}}
	busy = false
	return reply

static func trouble(reply: Dictionary) -> String:
	var words = reply.body.get("message")
	if words is String and words:
		return words.left(200)
	return "Non riesco a collegarmi. Controlla la rete e riprova." if reply.code==0 else "Il server non risponde come dovrebbe. Riprova più tardi."

# ------------------------------------------------------------------- the pages

func sheet(title: String,id: String) -> VBoxContainer:
	var main: VBoxContainer = g.Roster.frame(g,title)
	var middle := VBoxContainer.new()
	middle.name = id
	middle.size_flags_vertical = Control.SIZE_EXPAND_FILL
	middle.alignment = BoxContainer.ALIGNMENT_CENTER
	middle.add_theme_constant_override("separation",16)
	main.add_child(middle)
	return middle

func words(parent: Control,id: String,text: String,size: int,color:="e9dcc2") -> Label:
	var line: Label = g.CharacterSheet.Folio.words(text,size,color)
	line.name = id
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	parent.add_child(line)
	return line

func act(parent: Control,id: String,text: String,call: Callable):
	var b: Button = g.button(text,call)
	b.name = id
	b.custom_minimum_size = Vector2(460,64)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.add_theme_font_size_override("font_size",roundi(19*g.Roster.Emblem.big))
	parent.add_child(b)

# The entrance, and the code while it waits for its yes.
func door(why:=""):
	if not is_instance_valid(g):
		return
	var middle := sheet("Echoes of the Veil","Door")
	if waiting():
		words(middle,"Hint","Conferma questo codice nella pagina che si è aperta nel browser",21)
		words(middle,"Code",kept.code.left(4)+"-"+kept.code.right(4),52,"ffdfaa").add_theme_font_override("font",g.skin.TITLE)
		words(middle,"First","La pagina dice quale account userà: lì puoi anche sceglierne un altro.",18,"d8c9a8")
		words(middle,"Care","Conferma solo il codice che vedi qui, mai uno ricevuto da altri.",17,"ffb98a")
		act(middle,"Browser","Apri di nuovo la pagina",func(): browser(kept.page))
		act(middle,"Stop","Annulla",func(): give_up())
		return
	var note := why if why else said
	said = ""
	words(middle,"Hint","Entra con il tuo account. Si apre il browser: dopo la conferma torna al gioco.",21)
	if older() and not who():
		words(middle,"Older","I personaggi già presenti su questo dispositivo entreranno nel tuo account.",17,"d8c9a8")
	if note:
		words(middle,"Notice",note,18,"ffb98a")
	act(middle,"Enter","Entra",enter)
	if who():
		act(middle,"Back","Torna ai personaggi",func(): g.Roster.open(g))

# For who is inside. Whoever asked to leave sees only that.
func desk(leaving:=false):
	var middle := sheet("Esci dall’account" if leaving else "Il tuo account","Desk")
	if g.Roster.whose():
		words(middle,"Who",g.Roster.whose(),23,"ffdfaa")
	words(middle,"Hint","Su questo dispositivo dovrai entrare di nuovo per giocare. I personaggi restano nel tuo account. Per usarne un altro, dopo Entra sceglilo nel browser." if leaving else "Accessi, dispositivi e personaggi messi da parte sono nella pagina dell’account, nel browser.",21)
	if late:
		words(middle,"Late","Ci sono progressi non ancora arrivati all’account. Se esci restano su questo dispositivo e partono quando rientri.",17,"ffb98a")
	if not leaving:
		act(middle,"Page","Apri la pagina dell’account",func(): browser(site+"/accesso/"))
	act(middle,"Out","Esci dall’account",out)
	act(middle,"Back","Torna ai personaggi",func(): g.Roster.open(g))
