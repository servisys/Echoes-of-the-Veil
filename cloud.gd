extends Node

# The characters of an account. They are played from this device, as always,
# and each change also goes to the account when there is a network. A ledger
# beside the files remembers which version of each one the account has. Nothing
# is ever overwritten that somebody has played: two versions wait for a choice.
# The other side is accounts/service.mjs.
const Heroes = preload("res://heroes.gd")
const SOON := 12.
# How often a game with nothing to send asks whether it is still the only one.
const LOOK := 60.
const WAITS := [15.,30.,60.,120.,300.]
# The account of the page around the game, see scripts/public_web.py; null
# where there is none. Asked first because looking for it would log an error.
# Tests put their own here.
static var service = JavaScriptBridge.get_interface("veilAccount") if OS.has_feature("web") and JavaScriptBridge.eval("!!window.veilAccount") else null
# Outside a browser, for the installed game (account.gd) and the tests: where
# the service is and who one is.
static var address := ""
static var headers := PackedStringArray()
# How the service knows a page of its own from an installed game.
static var badge := "1"
# One for the whole visit: it outlives the world, which is built again for
# each character.
static var one
# The e-mail of the account, to tell the person which one it is. Empty until the
# account has said it, or when it has none.
static var email := ""

var g
var ask := HTTPRequest.new()
var clock := Timer.new()
# "first" until the account has answered once; then "well", "away" without a
# network, "out" when the session has ended.
var state := "first"
var tries := 0
# Whether the account knows that one plays here now, and nowhere else.
var begun := false
var busy := false
# What was sent, to know what has changed meanwhile.
var sent := {}
signal settled

static func player() -> String:
	return str(service.who()) if service else ""

# Called before the first character is read.
static func begin(world):
	if one:
		one.g = world
		return
	var who := player()
	if not who:
		return
	Heroes.folder = "user://players/"+who
	# What was on this device before the account stays apart.
	Heroes.ancient = ""
	one = new()
	one.g = world
	one.name = "Cloud"
	Heroes.changed = one.touched
	world.get_tree().root.add_child.call_deferred(one)

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(ask)
	ask.request_completed.connect(answered)
	clock.one_shot = true
	clock.timeout.connect(go)
	add_child(clock)
	go()

func _notification(what):
	# Whoever puts the phone away may not come back to this page.
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_APPLICATION_PAUSED] and is_inside_tree() and state!="out" and pending():
		go()

func touched():
	service.unsaved(true)
	if state=="out" or not is_inside_tree():
		return
	if clock.is_stopped() or clock.time_left>SOON:
		clock.start(SOON)

# Whose account it is, as the service says.
static func meet(reply: Dictionary):
	var said = reply.get("email")
	email = said if said is String else ""
	if service is Node:
		service.known(email)

# --------------------------------------------------------------- the ledger

static func book() -> String:
	return Heroes.folder+"/ledger.json"

static func ledger() -> Dictionary:
	var page = JSON.parse_string(FileAccess.get_file_as_string(book())) if FileAccess.file_exists(book()) else null
	if not page is Dictionary or not page.get("seats") is Dictionary:
		page = {"seats":{},"gone":[],"aside":[]}
	return page

static func keep(page: Dictionary):
	Heroes.put(book(),JSON.stringify(page))

static func text(seat: int) -> String:
	return FileAccess.get_file_as_string(Heroes.path(seat)) if Heroes.exists(seat) else ""

# The other version of a character that was played on two devices, or null.
static func clash(seat: int):
	if not one:
		return null
	var line = ledger().seats.get(str(seat))
	return line.get("clash") if line is Dictionary else null

static func note(data: ConfigFile) -> String:
	return load("res://roster.gd").rank(Heroes.portrait(data))

# Compares the files with the ledger. A file without a line is a new
# character, a line without a file is one that was deleted.
static func collect() -> Dictionary:
	var page := ledger()
	var body := {"push":[],"hold":[],"drop":[],"aside":page.aside}
	for key in page.seats.keys():
		if not Heroes.exists(int(key)):
			if page.seats[key].base>0:
				page.gone.append({"id":page.seats[key].id,"base":int(page.seats[key].base)})
			page.seats.erase(key)
	for seat in Heroes.seats():
		var data := Heroes.read(Heroes.path(seat))
		# One that cannot be read is not sent: the account may have it whole.
		if not data:
			continue
		if not page.seats.has(str(seat)):
			page.seats[str(seat)] = {"id":Crypto.new().generate_random_bytes(16).hex_encode(),"base":0,"sum":""}
		var line: Dictionary = page.seats[str(seat)]
		var words := text(seat)
		if words.sha256_text()==line.sum:
			body.hold.append({"id":line.id,"version":int(line.base)})
		else:
			body.push.append({"id":line.id,"base":int(line.base),"data":words,"note":note(data),"chosen":line.get("chosen",false)})
	body.drop = page.gone.map(func(d): return {"id":d.id,"base":int(d.base)})
	# Written before it is sent, so that a second try says the same.
	keep(page)
	return body

static func pending() -> bool:
	var body := collect()
	return not (body.push.is_empty() and body.drop.is_empty() and body.aside.is_empty())

# ------------------------------------------------------------------ the trip

func go():
	if busy or not is_inside_tree():
		return
	clock.stop()
	# While the game opens, a slow device does not look at the answer for long.
	ask.timeout = 60. if state=="first" else 25.
	var body := collect()
	body.start = not begun
	sent = {"drop":body.drop.size(),"aside":body.aside.size(),"sums":{}}
	for p in body.push:
		sent.sums[p.id] = p.data.sha256_text()
	var where: String = address if address else str(JavaScriptBridge.eval("new URL('api/',document.baseURI).href"))
	busy = ask.request(where+"sync",PackedStringArray(["Content-Type: application/json","X-Veil: "+badge])+headers,HTTPClient.METHOD_POST,JSON.stringify(body))==OK
	if not busy:
		answered(HTTPRequest.RESULT_CANT_CONNECT,0,[],PackedByteArray())

func answered(result: int,code: int,_headers,raw: PackedByteArray):
	busy = false
	var before := state
	var reply = JSON.parse_string(raw.get_string_from_utf8()) if result==HTTPRequest.RESULT_SUCCESS else null
	if reply is Dictionary and reply.get("error")=="moved":
		state = "out"
		clock.stop()
		settled.emit()
		moved()
		return
	if reply is Dictionary and reply.get("error") in ["session","blocked"]:
		state = "out"
		clock.stop()
		# Nobody is playing yet: the entrance asks who it is.
		if before=="first" and not playing():
			service.leave("scaduto")
		elif is_instance_valid(g):
			g.say("Accesso scaduto • I progressi restano qui finché non rientri")
	elif code==200 and reply is Dictionary:
		state = "well"
		tries = 0
		begun = true
		learn(reply)
		if pending():
			clock.start(SOON)
		else:
			service.unsaved(false)
			clock.start(LOOK)
	else:
		state = "away"
		clock.start(WAITS[mini(tries,WAITS.size()-1)])
		tries += 1
	settled.emit()
	var Roster = load("res://roster.gd")
	if Roster.listing and is_instance_valid(g) and (before!=state or code==200 and changes(reply)):
		Roster.open(g)

# The same person began to play elsewhere: here the game stops. What was done
# is kept on this device, and goes to the account when they enter here again.
func moved():
	while not is_instance_valid(g):
		await get_tree().process_frame
	if playing() and not g.save():
		return
	if OS.has_feature("web"):
		await get_tree().create_timer(.6).timeout
	service.leave("altrove")

static func changes(reply: Dictionary) -> bool:
	return ["fresh","gone","shelved","conflicts"].any(func(k): return not reply[k].is_empty())

# While the game opens, the list has not been shown yet: nobody plays.
func playing() -> bool:
	return is_instance_valid(g) and Heroes.greeted and not g.choosing

# In play the world holds the character and will write it again.
func played(seat: int) -> bool:
	return playing() and seat==Heroes.current and g.file==Heroes.path(seat)

# The world behind the page still holds the older one.
func release(seat: int):
	if seat==Heroes.current:
		Heroes.current = -1
		if is_instance_valid(g):
			g.file = ""

func learn(reply: Dictionary):
	meet(reply)
	var page := ledger()
	var at := {}
	for key in page.seats:
		at[page.seats[key].id] = int(key)
	for id in reply.kept:
		if at.has(id):
			var line: Dictionary = page.seats[str(at[id])]
			line.base = reply.kept[id]
			line.sum = sent.sums.get(id,line.sum)
			line.erase("chosen")
			line.erase("clash")
	page.gone = page.gone.slice(sent.drop)
	page.aside = page.aside.slice(sent.aside)
	for id in reply.shelved+reply.gone:
		if not at.has(id):
			continue
		var seat: int = at[id]
		var line: Dictionary = page.seats[str(seat)]
		page.seats.erase(str(seat))
		# Played meanwhile, or in play: it goes back to the account as new.
		if played(seat) or text(seat).sha256_text()!=sent.sums.get(id,line.sum):
			continue
		if id in reply.shelved:
			var data := Heroes.read(Heroes.path(seat))
			load("res://roster.gd").news = "I dieci posti dell’account erano occupati: %s è fra i personaggi messi da parte, nella pagina Account."%Heroes.called(data)
		release(seat)
		Heroes.drop(seat)
	for other in reply.conflicts:
		# Unless a person has just chosen, while this answer was on its way.
		if at.has(other.id) and page.seats[str(at[other.id])].base!=other.version:
			page.seats[str(at[other.id])].clash = {"version":other.version,"data":other.data,"note":other.note,"when":other.when}
			if played(at[other.id]) and is_instance_valid(g):
				g.say("Questo personaggio è andato avanti anche altrove • Scegli da Opzioni, Personaggi")
	for one_ in reply.fresh:
		# The account is ours, but a file is believed only when it is sound.
		if not Heroes.decode(one_.data):
			continue
		var seat: int = at.get(one_.id,Heroes.vacant())
		if seat<0:
			continue
		if at.has(one_.id):
			# In play here: the next save meets the other version and asks.
			var whole: bool = Heroes.read(Heroes.path(seat))!=null
			if played(seat) or whole and text(seat).sha256_text()!=page.seats[str(seat)].sum:
				continue
		release(seat)
		if Heroes.put(Heroes.path(seat),one_.data):
			page.seats[str(seat)] = {"id":one_.id,"base":one_.version,"sum":one_.data.sha256_text()}
	keep(page)

# ------------------------------------------------------------------ choices

# Of two versions this one goes on; the other stays thirty days in the account.
func choose(seat: int,mine: bool):
	var page := ledger()
	var line: Dictionary = page.seats[str(seat)]
	var other: Dictionary = line.clash
	line.erase("clash")
	line.base = other.version
	if mine:
		line.chosen = true
	else:
		page.aside.append({"data":text(seat),"note":note(Heroes.read(Heroes.path(seat)))})
		line.sum = other.data.sha256_text()
		release(seat)
		Heroes.put(Heroes.path(seat),other.data)
	keep(page)
	service.unsaved(true)
	go()

# Sends what is new before one leaves, if that is quick.
func deliver(seconds: float):
	# A trip already on its way may not carry the last save.
	for i in 2:
		if state=="out" or i and state=="away" or not pending():
			return
		go()
		if busy:
			get_tree().create_timer(seconds).timeout.connect(func(): settled.emit())
			await settled

# To the page of the account, or with "esci" to the way out of it.
func visit(why:=""):
	await deliver(6.)
	if OS.has_feature("web"):
		# The browser takes a moment to keep the files.
		await get_tree().create_timer(.6).timeout
	service.leave(why)
