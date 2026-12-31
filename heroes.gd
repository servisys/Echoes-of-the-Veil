extends RefCounted

# The characters kept on this device, one file each. A file holds plain data
# as JSON: unlike the older format it can never carry anything that runs, so
# it may also come from another device.
const Path = preload("res://path.gd")
const Bag = preload("res://satchel.gd")
const Loot = preload("res://loot.gd")
const Torre = preload("res://torre.gd")
const Isola = preload("res://isola.gd")
const Mare = preload("res://mare.gd")
const Reame = preload("res://reame_terra.gd")
const Guardian = preload("res://guardian.gd")
const Valley = preload("res://valley.gd")
const Native = preload("res://native.gd")
const Ota = preload("res://ota.gd")
const SEATS := 10
const KIND := "echoes-of-the-veil"
const VERSION := 1
const LONGEST := 16
# A finished story takes a few kilobytes.
const LIMIT := 200000
const NAMELESS := "Viandante"
const NAMES := ["Aldren","Brisa","Corvo","Dalia","Edran","Fosca","Galvano","Isotta","Lorno","Maelis","Norina","Orso","Rovena","Silvano","Tessa","Ulrico","Vesna","Zefiro"]
static var folder := "user://heroes"
# The only save before there were several characters. It is copied, not moved.
static var ancient := "user://bell.cfg"
# The character in play, kept while the world is built again.
static var current := -1
# Told when a character changes on this device, see cloud.gd.
static var changed := Callable()
# Whether the characters have been shown since the game was opened.
static var greeted := false

# Tests put the version of the game here.
static var trial := ""

# The version of this game, written in every file. In a browser the page knows it.
static func version() -> String:
	if trial:
		return trial
	if OS.has_feature("web"):
		if not page_version:
			page_version = str(JavaScriptBridge.eval("window.veilVersion||'0'",true))
		return page_version
	return Ota.plain(Native.version())
static var page_version := ""

# Whether a newer game wrote these words. On iPhone and iPad the App Store brings
# the new versions, when it can: until then the game there is older than the
# account. It would lose what it does not know, so it only looks. Elsewhere
# renew.gd and the page already ask for the newest, and a version taken back
# must still open every character.
static func newer(text: String) -> bool:
	if not Native.apple():
		return false
	var page = JSON.parse_string(text)
	var made = page.get("made") if page is Dictionary else null
	return made is String and made.length()<24 and Ota.numbers(version())<Ota.numbers(made)

static func ahead(where: String) -> bool:
	return Native.apple() and where.ends_with(".json") and FileAccess.file_exists(where) and newer(FileAccess.get_file_as_string(where))

static func path(seat: int) -> String:
	return "%s/%d.json"%[folder,seat]

static func exists(seat: int) -> bool:
	return seat in range(SEATS) and FileAccess.file_exists(path(seat))

static func seats() -> Array:
	return range(SEATS).filter(exists)

static func vacant() -> int:
	for seat in SEATS:
		if not exists(seat):
			return seat
	return -1

# Finds the character to open: the one in play, or the last one played.
static func begin() -> String:
	adopt()
	if not exists(current) or ahead(path(current)):
		current = -1
		var latest := -1.
		for seat in seats():
			var data := read(path(seat))
			if data and not ahead(path(seat)) and seen(data)>latest:
				latest = seen(data)
				current = seat
	return path(current) if current>=0 else ""

# The journey made before there were several characters becomes the first.
static func adopt():
	var done := folder+"/adopted"
	if FileAccess.file_exists(done) or not FileAccess.file_exists(ancient):
		return
	var seat := vacant()
	var data := ConfigFile.new()
	if seat<0 or data.load(ancient)!=OK:
		return
	christen(data,NAMELESS)
	if write(path(seat),data) and read(path(seat)):
		mark(done)

static func mark(where: String):
	DirAccess.make_dir_recursive_absolute(folder)
	var f := FileAccess.open(where,FileAccess.WRITE)
	if f:
		f.store_string("1")
		f.close()

static func christen(data: ConfigFile,name_: String):
	data.set_value("who","name",tidy(name_))
	data.set_value("who","seen",Time.get_unix_time_from_system())

static func seen(data: ConfigFile) -> float:
	var t = data.get_value("who","seen",0.)
	return t if t is float else 0.

static func called(data: ConfigFile) -> String:
	var n = data.get_value("who","name","")
	return tidy(n) if n is String else NAMELESS

# Letters, digits and a few signs. Nothing that could disturb a line of text.
static func tidy(value: String) -> String:
	var clean := ""
	for c in value.left(200):
		if c in " '’-." or c.is_valid_int() or c.to_upper()!=c.to_lower():
			clean += c
	while "  " in clean:
		clean = clean.replace("  "," ")
	clean = clean.strip_edges().left(LONGEST).strip_edges()
	return clean if clean else NAMELESS

static func create(seat: int,name_: String,origin: int,job: int,vocation:="",look:=[],scores:=[]) -> bool:
	if exists(seat) or seat not in range(SEATS):
		return false
	var data := ConfigFile.new()
	christen(data,name_)
	data.set_value("path","origin",clampi(origin,0,Path.ORIGINS.size()-1))
	data.set_value("path","visage",Path.Visage.tidy(look,clampi(origin,0,Path.ORIGINS.size()-1)))
	data.set_value("path","job",clampi(job,0,Path.CLASSES.size()-1))
	if Path.Vocations.known(vocation):
		data.set_value("path","job",Path.Vocations.page(vocation).trunk)
		data.set_value("calling","vocation",vocation)
		data.set_value("calling","talents",{})
		if Path.Dice.fair(scores):
			data.set_value("calling","scores",scores)
	preload("res://esordio.gd").prepare(data,clampi(origin,0,Path.ORIGINS.size()-1))
	return write(path(seat),data)

static func rename(seat: int,name_: String) -> bool:
	var data := read(path(seat))
	if not data:
		return false
	data.set_value("who","name",tidy(name_))
	return write(path(seat),data)

# Another look for a character that exists already.
static func reshape(seat: int,look: Array) -> bool:
	var data := read(path(seat))
	if not data:
		return false
	var origin = data.get_value("path","origin",0)
	data.set_value("path","visage",Path.Visage.tidy(look,clampi(origin,0,Path.ORIGINS.size()-1) if origin is int else 0))
	return write(path(seat),data)

static func erase(seat: int) -> bool:
	if not exists(seat) or DirAccess.remove_absolute(path(seat))!=OK:
		return false
	if current==seat:
		current = -1
	# A browser stores what changed only after a file has been written.
	mark(folder+"/touched")
	tell()
	return true

static func tell():
	if changed.is_valid():
		changed.call()

# A character that goes away because the account says so.
static func drop(seat: int):
	DirAccess.remove_absolute(path(seat))
	mark(folder+"/touched")

# ------------------------------------------------------------------ files

static func read(where: String) -> ConfigFile:
	if not where.ends_with(".json"):
		var old := ConfigFile.new()
		return old if old.load(where)==OK else null
	if not FileAccess.file_exists(where):
		return null
	return decode(FileAccess.get_file_as_string(where))

static func write(where: String,data: ConfigFile) -> bool:
	if where.ends_with(".json"):
		if ahead(where) or not put(where,encode(data)):
			return false
		if where.begins_with(folder+"/"):
			tell()
		return true
	var spare := where+".tmp"
	return data.save(spare)==OK and DirAccess.rename_absolute(spare,where)==OK

# Whole or not at all: the older file stays until the new one is complete.
static func put(where: String,text: String) -> bool:
	var spare := where+".tmp"
	DirAccess.make_dir_recursive_absolute(where.get_base_dir())
	var f := FileAccess.open(spare,FileAccess.WRITE)
	if not f:
		return false
	var stored := f.store_string(text)
	f.close()
	return stored and DirAccess.rename_absolute(spare,where)==OK

static func encode(data: ConfigFile) -> String:
	var pages := {}
	for section in data.get_sections():
		pages[section] = {}
		for key in data.get_section_keys(section):
			pages[section][key] = JSON.from_native(data.get_value(section,key))
	return JSON.stringify({"game":KIND,"version":VERSION,"made":version(),"data":pages},"",true,true)

static func decode(text: String) -> ConfigFile:
	if text.length()>LIMIT:
		return null
	var json := JSON.new()
	if json.parse(text)!=OK or not json.data is Dictionary:
		return null
	var page: Dictionary = json.data
	var version = page.get("version")
	if page.get("game")!=KIND or not version is float or version<1. or version>VERSION or not page.get("data") is Dictionary:
		return null
	var data := ConfigFile.new()
	for section in page.data:
		if not section.is_valid_identifier() or not page.data[section] is Dictionary:
			return null
		for key in page.data[section]:
			var value = page.data[section][key]
			if not key.is_valid_identifier() or not plain(value):
				return null
			value = JSON.to_native(value)
			if value==null or not finite(value):
				return null
			data.set_value(section,key,value)
	return data

# Only the few kinds of value that a save uses.
static func plain(value,depth:=0) -> bool:
	if depth>6:
		return false
	if value is bool:
		return true
	if value is String:
		return value.begins_with("s:") or (value.begins_with("i:") and value.length()<18 and value.substr(2).is_valid_int()) or (value.begins_with("f:") and value.substr(2).is_valid_float())
	if value is Array:
		return value.all(plain.bind(depth+1))
	if value is Dictionary and value.size()==2 and value.get("args") is Array:
		if value.get("type")=="Vector3":
			return value.args.size()==3 and value.args.all(func(n): return n is float)
		return value.get("type")=="Dictionary" and value.args.size()%2==0 and value.args.all(plain.bind(depth+1))
	return false

static func finite(value) -> bool:
	if value is float:
		return is_finite(value)
	if value is Vector3:
		return value.is_finite()
	if value is Array:
		return value.all(finite)
	if value is Dictionary:
		return value.keys().all(finite) and value.values().all(finite)
	return true

# A file from outside must look like a save of this version: same entries,
# same kinds of value. "model" is what the running game would write.
static func inspect(text: String,model: ConfigFile) -> ConfigFile:
	var data := decode(text)
	if not data or not data.has_section_key("who","name") or not data.has_section_key("path","job"):
		return null
	for section in data.get_sections():
		for key in data.get_section_keys(section):
			if section=="who" and key in ["name","seen"]:
				continue
			if not model.has_section_key(section,key):
				data.erase_section_key(section,key)
			elif typeof(data.get_value(section,key))!=typeof(model.get_value(section,key)):
				return null
	var at = data.get_value("hero","position",Valley.START)
	if absf(at.x)>620. or absf(at.y)>110. or absf(at.z)>4200. and not preload("res://fondocorvo.gd").within(at) and Reame.which(at)<0:
		return null
	var left: Dictionary = data.get_value("battle","remaining",{})
	for key in left.keys():
		if not key is int or key not in Guardian.TITLES or not (left[key] is int or left[key] is float) or left[key]<=0 or left[key]>5000:
			left.erase(key)
	data.set_value("who","name",called(data))
	data.set_value("who","seen",Time.get_unix_time_from_system())
	return data

# ------------------------------------------------------------------ cards

# What a menu needs to show a character that is not in play.
class Portrait:
	# In the clothes of the class, whatever was found: see champion.gd outfit().
	var whole := false
	var stage := 0
	var path := Path.new()
	var satchel := Bag.new()
	var loot := Loot.new()

static func portrait(data: ConfigFile) -> Portrait:
	var p := Portrait.new()
	var stage = data.get_value("hero","stage",0)
	p.stage = clampi(stage,0,4) if stage is int else 0
	p.path.restore(data,p.stage)
	var cleared = data.get_value("descent","completed",0)
	p.satchel.restore(data,clampi(cleared,0,3) if cleared is int else 0)
	p.path.ring = p.satchel.ring
	p.path.ring2 = p.satchel.ring2
	var worn := ConfigFile.new()
	for key in ["owned","levels","worn","more"]:
		worn.set_value("loot",key,data.get_value("loot",key,[]))
	p.loot.restore(p,worn)
	return p

static func where(data: ConfigFile) -> String:
	var at = data.get_value("hero","position",Valley.START)
	if not at is Vector3:
		return ""
	if data.get_value("hero","spirit",false)==true:
		return "Oltre il Velo"
	if preload("res://fondocorvo.gd").within(at):
		return "Fondocorvo"
	if Isola.within(at):
		return "Isola dei Sei"
	if Reame.which(at)>=0:
		return Reame.NAMES[Reame.which(at)]
	if Mare.within(at):
		return ["Mare senza acqua","Secca","Nave di Saverna"][maxi(0,Mare.place(at))]
	if Torre.within(at):
		return "Prima campana" if at.distance_to(Torre.CENTER)<14. else "Soprabruma"
	if Valley.Terra.Cenere.within(at):
		return "Dune di Cenere" if at.x<0. else "Terre Spaccate"
	if Valley.Terra.Sale.within(at) and absf(at.x)>Valley.Terra.Sale.CLIFF:
		return "Saline di Ponente" if at.x<0. else "Calanchi"
	if at.z< -900.:
		return "Archivio delle campane"
	if preload("res://citta_vita.gd").about(at) and absf(at.x)>14.:
		return "Facciavista" if at.x>0. else "Guardaroba del Re"
	for spot in [[-203.,"Corte della Cittadella"],[-155.,"Senzavolto"],[-46.,"Strada delle lapidi"],[-22.,"Abbazia"]]:
		if at.z<spot[0]:
			return spot[1]
	if Valley.Ridge.upon(at):
		return "Osservatorio"
	if absf(at.x)>13.:
		if absf(at.x)>170.:
			if Valley.Terra.Monte.within(at):
				return "Monte Corvo"
			return ("Selva Alta" if at.x<0. else "Piana dei Mietitori") if at.z<Valley.Terra.river(at.x) else ("Delta" if at.x<0. else "Colli dei Cipressi")
		return ("Pineta Vecchia" if at.x<0. else "Campi di Mira") if at.z<Valley.Terra.river(at.x) else ("Acquitrini" if at.x<0. else "Vigne di Valbruma")
	for spot in [[118.,"Passo del sale"],[68.,"Valbruma"],[30.,"Riva del guado"]]:
		if at.z>spot[0]:
			return spot[1]
	return "Valle di Mira"

static func ago(data: ConfigFile) -> String:
	var zone: int = Time.get_time_zone_from_system().bias*60
	var today := int(Time.get_unix_time_from_system()+zone)/86400
	var days := today-int(seen(data)+zone)/86400
	if days<=0:
		return "oggi"
	return "ieri" if days==1 else "%d giorni fa"%days
