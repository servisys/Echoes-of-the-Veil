extends Node

# What an installed game knows about newer versions of itself: whether one is
# out, who signed it, and how to take only the files that changed. The new files
# go into one pack beside the characters, laid over the installed ones at every
# start by boot.gd. See docs/ARCHITECTURE.md, "Updates in pieces".
#
# This file and boot.gd run before the pack is laid over, so a pack can never
# change them: they belong to the shell (scripts/apps.sh), and changing them
# means a whole new installer. For the same reason they use nothing of the game.
const PLACE := "user://aggiornamento"
const STATE := PLACE+"/stato.json"
const BITS := PLACE+"/pezzi/"
# One question asks for at most so much, unless a single file is larger, and
# takes unchanged files along rather than asking once more.
const PIECE := 4<<20
const GAP := 1<<16
const LINES := 3
const TRIES := 5
const STILL := 30.
# A start that did not arrive in the game twice gives the pack up.
const STARTS := 2
# Tests write their own here.
static var trial := {}

signal ended
var threads := []
var stage := ""
var trouble := ""
# The server has no such file: only the last versions stay there.
var gone := false
var plan := []
var runs := []
var total := 0
var taken := 0
var busy := []

# ------------------------------------------------------------ what is installed

static func setting(name_: String) -> String:
	return str(trial.get(name_,ProjectSettings.get_setting("application/config/"+name_,"")))

static func site() -> String:
	return setting("account_site").trim_suffix("/")

static func kind() -> String:
	return trial.get("kind","android" if OS.has_feature("mobile") else "windows")

static func plain(version: String) -> String:
	return version.get_slice(" ",0)

# The version of the installer, whatever lies over it.
static func installed() -> String:
	return Engine.get_meta("veil_installed") if Engine.has_meta("veil_installed") else plain(setting("version"))

static func current() -> String:
	return Engine.get_meta("veil_laid") if Engine.has_meta("veil_laid") else installed()

static func numbers(version: String) -> Array:
	return Array(plain(version).split(".")).map(func(n): return int(n))

static func state() -> Dictionary:
	var page := JSON.new()
	if not FileAccess.file_exists(STATE) or page.parse(FileAccess.get_file_as_string(STATE))!=OK or not page.data is Dictionary:
		return {}
	return page.data

static func remember(page: Dictionary) -> bool:
	DirAccess.make_dir_recursive_absolute(PLACE)
	var f := FileAccess.open(STATE+".nuovo",FileAccess.WRITE)
	if not f or not f.store_string(JSON.stringify(page)):
		return false
	f.close()
	return DirAccess.rename_absolute(STATE+".nuovo",STATE)==OK

# The pack that belongs over this installer, or nothing.
static func laid() -> Dictionary:
	var page := state()
	if page.get("base")!=installed() or page.get("shell")!=setting("shell") or not page.get("version") is String or not page.get("files") is Dictionary:
		return {}
	return page if numbers(installed())<numbers(page.version) and FileAccess.file_exists(pack(page.version)) else {}

static func pack(version: String) -> String:
	return "%s/%s.pck"%[PLACE,version]

# Lays the pack over the installed files. False when there is none, or when it
# is given up: then the installed version starts.
static func lay() -> bool:
	var page := laid()
	if page.is_empty():
		return false
	if page.get("starts",0)>=STARTS or FileAccess.get_sha256(pack(page.version))!=page.get("sum"):
		remember({"refused":page.version if page.get("starts",0)>=STARTS else ""})
		return false
	page.starts = page.get("starts",0)+1
	# Without the count a pack that breaks the start would break every start.
	if not remember(page) or not ProjectSettings.load_resource_pack(pack(page.version),true):
		return false
	Engine.set_meta("veil_laid",page.version)
	ProjectSettings.set_setting("application/config/version",page.get("full",page.version))
	return true

# The game is there: this pack is good.
static func proven():
	var page := state()
	if page.get("starts",0)>0:
		page.starts = 0
		remember(page)

# Only what is in use stays.
static func sweep():
	var page := laid()
	for file in DirAccess.get_files_at(PLACE) if DirAccess.dir_exists_absolute(PLACE) else PackedStringArray():
		if file.get_extension()=="pck" and (page.is_empty() or file!=page.version+".pck"):
			DirAccess.remove_absolute(PLACE+"/"+file)

static func drop():
	for file in DirAccess.get_files_at(BITS) if DirAccess.dir_exists_absolute(BITS) else PackedStringArray():
		DirAccess.remove_absolute(BITS+file)

# ----------------------------------------------------------------- the answer

# versione.json: for each kind a signed text, and the address of the files. The
# key that signs is on no server, so whoever takes a server cannot make the
# computers of the players run anything. Empty when there is nothing newer.
static func newer(text: String) -> Dictionary:
	var page := JSON.new()
	if page.parse(text)!=OK or not page.data is Dictionary or not page.data.get("app") is Dictionary:
		return {}
	var it = page.data.app.get(kind())
	if not it is Dictionary or not it.get("testo") is String or not it.get("firma") is String or not it.get("file") is String:
		return {}
	var key := CryptoKey.new()
	if not setting("update_key") or key.load_from_string(setting("update_key").replace("|","\n"),true)!=OK:
		return {}
	var said := HashingContext.new()
	said.start(HashingContext.HASH_SHA256)
	said.update(it.testo.to_utf8_buffer())
	var signature := Marshalls.base64_to_raw(it.firma)
	if signature.is_empty() or not Crypto.new().verify(HashingContext.HASH_SHA256,said.finish(),signature,key):
		return {}
	if page.parse(it.testo)!=OK or not page.data is Dictionary:
		return {}
	var told: Dictionary = page.data
	# Signed by us, but perhaps for the other system or an older one.
	if told.get("tipo")!=kind() or not told.get("versione") is String or not numbers(current())<numbers(told.versione):
		return {}
	var where: String = it.file.get_base_dir()
	if not (where.begins_with(site()+"/") or neighbour(it.file,site())):
		return {}
	return {"version":told.versione,"full":told.intera,"shell":told.guscio,"site":where,"file":where+"/"+told.installatore.nome,"name":told.installatore.nome,"size":int(told.installatore.peso),"sum":told.installatore.sha256,"bits":told.pezzi}

# The files lie on another machine of the same domain, and nowhere else.
static func neighbour(file: String,home: String) -> bool:
	var domain := RegEx.create_from_string("^https://[a-z0-9-]+\\.([a-z0-9-]+(\\.[a-z0-9-]+)+)$").search(home)
	return domain!=null and RegEx.create_from_string("^https://[a-z0-9-]+\\.%s(/[A-Za-z0-9.-]+)+$"%domain.get_string(1).replace(".","\\.")).search(file)!=null

# Whether the changed files are enough. The engine, its settings and the icons
# come only with an installer, and so does a version whose pack did not start.
static func light(next: Dictionary) -> bool:
	return next.shell==setting("shell") and next.shell!="" and state().get("refused")!=next.version

# ---------------------------------------------------------------- the download

# One question at a time, given up when nothing arrives any more.
class Line extends HTTPRequest:
	signal came(code: int,body: PackedByteArray)
	var still := 0.
	var seen := 0
	func _init():
		use_threads = true
		max_redirects = 0
		download_chunk_size = 1<<18
		request_completed.connect(func(result,code,_headers,body): came.emit(code if result==RESULT_SUCCESS else 0,body))
	func _process(delta):
		if get_http_client_status()==HTTPClient.STATUS_DISCONNECTED:
			return
		still = 0. if seen!=get_downloaded_bytes() else still+delta
		seen = get_downloaded_bytes()
		if still>STILL:
			still = 0.
			cancel_request()
			came.emit(0,PackedByteArray())
	func take(address: String,from: int,length: int) -> PackedByteArray:
		still = 0.
		if request(address,["Range: bytes=%d-%d"%[from,from+length-1]])!=OK:
			return PackedByteArray()
		var got: Array = await came
		if got[0] in [404,410]:
			get_parent().gone = true
		return got[1] if got[0]==206 and got[1].size()==length else PackedByteArray()

func _exit_tree():
	for t in threads:
		t.wait_to_finish()

# Work that would stop the picture.
func aside(work: Callable):
	var t := Thread.new()
	threads.append(t)
	t.start(work)
	while t.is_alive():
		await get_tree().process_frame
	threads.erase(t)
	return t.wait_to_finish()

func fail(why: String) -> bool:
	stage = ""
	trouble = why
	return false

# Compares the installed files with the new ones. Then total is what is missing.
func compare(next: Dictionary) -> bool:
	stage = "look"
	trouble = ""
	gone = false
	total = 0
	taken = 0
	DirAccess.make_dir_recursive_absolute(BITS)
	var line := Line.new()
	add_child(line)
	var raw := PackedByteArray()
	for i in TRIES:
		raw = await line.take(next.site+"/"+next.bits.nome,int(next.bits.indice),int(next.bits.lungo))
		if raw or gone:
			break
		await get_tree().create_timer(minf(i+1,3.)).timeout
	line.queue_free()
	if raw.is_empty() or digest(raw)!=next.bits.sha256:
		return fail("Il download si è interrotto. Controlla la rete e riprova: riparte da dove era arrivato.")
	var list = JSON.parse_string(raw.decompress_dynamic(1<<26,FileAccess.COMPRESSION_GZIP).get_string_from_utf8())
	plan = await aside(missing.bind(list))
	runs = []
	for it in plan.filter(func(p): return p[4]):
		var last = runs.back() if runs else null
		if last and it[1]<=last.to+GAP and it[1]+it[2]-last.from<=PIECE:
			last.files.append(it)
			last.to = maxi(last.to,it[1]+it[2])
		else:
			runs.append({"from":it[1],"to":it[1]+it[2],"files":[it]})
	for r in runs:
		total += r.to-r.from
	stage = ""
	return true

# The files of the new version that the installer does not have, in the order in
# which they lie on the server: name, place, length, digest, still to be taken.
static func missing(list: Array) -> Array:
	var before := laid()
	var old: Dictionary = before.get("files",{})
	var over: bool = Engine.has_meta("veil_laid")
	var places := contents(pack(before.version)) if before else {}
	var found := []
	var here := {}
	for it in list:
		var path := "res://"+str(it[0])
		var sum := str(it[3])
		if not old.has(path) or not over:
			# The same as in the installer: nothing to lay over it.
			if FileAccess.file_exists(path) and FileAccess.get_sha256(path)==sum:
				continue
		var there := FileAccess.file_exists(BITS+sum)
		if not there and old.get(path)==sum and places.has(path):
			there = keep(sum,bytes(pack(before.version),places[path]))
		# The same content twice is taken once.
		found.append([path,int(it[1]),int(it[2]),sum,not there and not here.has(sum)])
		here[sum] = true
	found.sort_custom(func(a,b): return a[1]<b[1])
	return found

static func digest(data: PackedByteArray) -> String:
	var c := HashingContext.new()
	c.start(HashingContext.HASH_SHA256)
	if data:
		c.update(data)
	return c.finish().hex_encode()

# A file goes to its place only whole and right.
static func keep(sum: String,data: PackedByteArray) -> bool:
	if digest(data)!=sum:
		return false
	var f := FileAccess.open(BITS+sum+".nuovo",FileAccess.WRITE)
	if not f or not f.store_buffer(data):
		return false
	f.close()
	return DirAccess.rename_absolute(BITS+sum+".nuovo",BITS+sum)==OK

static func bytes(file: String,place: Array) -> PackedByteArray:
	var f := FileAccess.open(file,FileAccess.READ)
	f.seek(place[0])
	return f.get_buffer(place[1])

# Where each file lies in a pack of ours. Of an unknown kind of pack nothing is
# used again: then everything that changed is taken once more.
static func contents(file: String) -> Dictionary:
	var f := FileAccess.open(file,FileAccess.READ)
	var found := {}
	if not f or f.get_buffer(4).get_string_from_ascii()!="GDPC" or not f.get_32() in [3,4]:
		return found
	f.seek(24)
	var base := f.get_64()
	f.seek(f.get_64())
	for i in f.get_32():
		var name_ := f.get_buffer(f.get_32()).get_string_from_utf8()
		var at := f.get_64()
		var length := f.get_64()
		f.get_buffer(16)
		f.get_32()
		found[name_ if name_.begins_with("res://") else "res://"+name_] = [base+at,length]
	return found

# Takes what is missing, several lines at once, and makes the new pack.
func bring(next: Dictionary) -> bool:
	stage = "pull"
	trouble = ""
	var space := DirAccess.open(PLACE).get_space_left()
	var need := total
	for it in plan:
		need += it[2]
	if space>0 and space<need+(32<<20):
		return fail("Non c’è abbastanza spazio: servono %d MB liberi."%roundi(need/1e6+32))
	var queue := runs.duplicate()
	busy = []
	var bad := []
	for i in LINES:
		worker(next,queue,bad)
	while busy.size()>0:
		await ended
	if bad:
		return fail("Il file della versione nuova non è sul server." if gone else "Il download si è interrotto. Controlla la rete e riprova: riparte da dove era arrivato.")
	runs = []
	stage = "lay"
	if not await aside(make.bind(next,plan)):
		return fail("Non riesco a scrivere l’aggiornamento. Controlla lo spazio libero e riprova.")
	stage = "done"
	return true

func worker(next: Dictionary,queue: Array,bad: Array):
	var line := Line.new()
	busy.append(line)
	add_child(line)
	await get_tree().process_frame
	while queue and not bad:
		var run: Dictionary = queue.pop_front()
		var good := false
		for i in TRIES:
			var got: PackedByteArray = await line.take(next.site+"/"+next.bits.nome,run.from,run.to-run.from)
			good = got.size()>0
			for it in run.files:
				good = good and keep(it[3],got.slice(it[1]-run.from,it[1]-run.from+it[2]))
			if good or gone or bad:
				break
			await get_tree().create_timer(minf(i+1,3.)).timeout
		if good:
			taken += run.to-run.from
		else:
			bad.append(run)
	busy.erase(line)
	line.queue_free()
	ended.emit()

func so_far() -> int:
	var sum := taken
	for line in busy:
		if line.get_http_client_status()!=HTTPClient.STATUS_DISCONNECTED:
			sum += line.get_downloaded_bytes()
	return mini(sum,total)

static func make(next: Dictionary,files: Array) -> bool:
	var to := pack(next.version)
	var packer := PCKPacker.new()
	if packer.pck_start(to)!=OK:
		return false
	var sums := {}
	for it in files:
		if packer.add_file(it[0],BITS+it[3])!=OK:
			return false
		sums[it[0]] = it[3]
	if packer.flush()!=OK or contents(to).size()!=files.size():
		return false
	packer = null
	if not remember({"base":installed(),"shell":setting("shell"),"version":next.version,"full":next.full,"sum":FileAccess.get_sha256(to),"files":sums,"starts":0}):
		return false
	drop()
	return true

func words() -> String:
	return {"look":"Guardo che cosa è cambiato…","pull":"Scarico… %.1f di %.1f MB"%[so_far()/1e6,total/1e6],"lay":"Preparo i file nuovi…"}.get(stage,"")
