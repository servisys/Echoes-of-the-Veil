extends Node

# iPhone and iPad: Apple brings the new versions, through TestFlight, and the
# game may not fetch code by itself (App Review Guidelines, 2.5.2). It may say
# that a newer one is out. It only reads which version the site names; Apple may
# need some time more, so nothing here ever stands in the way of playing.
const Ota = preload("res://ota.gd")
const Heroes = preload("res://heroes.gd")
const HOURS := 6.
static var one
var g
var ask := HTTPRequest.new()
# The newer version, empty when there is none.
var next := ""
var asked_at := -INF

static func begin(world):
	if not world.Account.on():
		return
	if not one:
		one = new()
		one.name = "Flight"
		world.get_tree().root.add_child.call_deferred(one)
	one.g = world

static func due() -> String:
	return one.next if one else ""

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	ask.max_redirects = 0
	ask.use_threads = true
	ask.timeout = 20.
	ask.body_size_limit = 1<<16
	ask.request_completed.connect(came)
	add_child(ask)
	check()

func _notification(what):
	# A phone keeps a game open for days.
	if what==NOTIFICATION_APPLICATION_RESUMED and is_inside_tree() and is_instance_valid(g) and Time.get_unix_time_from_system()-asked_at>HOURS*3600.:
		check()

func check():
	if ask.request(g.Account.site+"/versione.json",["Cache-Control: no-cache"])==OK:
		asked_at = Time.get_unix_time_from_system()

func came(result: int,code: int,_headers,body: PackedByteArray):
	if result!=HTTPRequest.RESULT_SUCCESS or code!=200:
		# No network: the next return to the game asks again.
		asked_at = -INF
		return
	var before := next
	next = newest(body.get_string_from_utf8())
	# Whoever is playing meets it at the list of the characters.
	if next!=before and is_instance_valid(g) and g.choosing and g.Roster.listing:
		g.Roster.open(g)

# The version the site names, if it is newer than this game. One commit makes
# the page and every app, so the one of the other apps is the one of this.
static func newest(text: String) -> String:
	var page := JSON.new()
	if page.parse(text)!=OK or not page.data is Dictionary or not page.data.get("app") is Dictionary:
		return ""
	var best := ""
	var form := RegEx.create_from_string("^\\d{1,6}(\\.\\d{1,6}){1,4}$")
	for it in page.data.app.values():
		var said = it.get("versione") if it is Dictionary else null
		if said is String and form.search(said) and Ota.numbers(best if best else Heroes.version())<Ota.numbers(said):
			best = said
	return best
