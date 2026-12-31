extends RefCounted

# What the page of the game brings only when somebody needs it. stores.json
# gives each store a name and its files; scripts/stores.py takes them out of the
# packs of the page. The installed games have everything on the disk: there a
# store is always ready, and nothing here ever waits.
# Whoever asks shows something plain meanwhile. No file of a store may stand in
# a preload(), and nothing else of the game may need it without asking.
const PLACE := "/tmp/veil-store-%s.pck"
# After a download that failed, how long before it is tried again.
const AGAIN := 20000
static var lists: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://stores.json"))
static var waiting := {}
static var refused := {}
static var heard = null

static func ready(name: String) -> bool:
	return not lists.has(name) or ResourceLoader.exists("res://"+lists[name][0])

# Asks for a store, and calls "then" when it is there.
static func want(name: String,then:=Callable()):
	if ready(name):
		if then:
			then.call()
		return
	if waiting.has(name):
		if then:
			waiting[name].append(then)
		return
	if not OS.has_feature("web") or Time.get_ticks_msec()<refused.get(name,0):
		return
	waiting[name] = [then] if then else []
	if heard==null:
		heard = JavaScriptBridge.create_callback(func(said): arrived(str(said[0]),said[1]==true))
	JavaScriptBridge.get_interface("window").veilStore(name,PLACE%name,heard)

static func arrived(name: String,whole: bool):
	var who: Array = waiting.get(name,[])
	waiting.erase(name)
	if not whole or not mount(PLACE%name) or not ready(name):
		refused[name] = Time.get_ticks_msec()+AGAIN
		return
	for one: Callable in who:
		if one.is_valid():
			one.call()

static func mount(file: String) -> bool:
	return ProjectSettings.load_resource_pack(file,false)
