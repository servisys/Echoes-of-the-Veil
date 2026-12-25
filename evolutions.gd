extends RefCounted

# The fifteen secret evolutions. A file in evolutions/ holds the page and the
# rules of each; how one is found and taken is in rise.gd.
const ALL := {"predatore":preload("res://evolutions/predatore.gd"),"cronofranto":preload("res://evolutions/cronofranto.gd"),"abisso":preload("res://evolutions/abisso.gd"),
	"divoratore":preload("res://evolutions/divoratore.gd"),"silenzio":preload("res://evolutions/silenzio.gd"),"spezza":preload("res://evolutions/spezza.gd"),
	"echi":preload("res://evolutions/echi.gd"),"morte":preload("res://evolutions/morte.gd"),"putrefazione":preload("res://evolutions/putrefazione.gd"),
	"lama":preload("res://evolutions/lama.gd"),"ascendente":preload("res://evolutions/ascendente.gd"),"sepolcri":preload("res://evolutions/sepolcri.gd"),
	"teurgo":preload("res://evolutions/teurgo.gd"),"primordiale":preload("res://evolutions/primordiale.gd"),"incubi":preload("res://evolutions/incubi.gd")}
# The trades of the island that already were one of these, by trunk.
const HYBRID := ["morte","lama","predatore","putrefazione"]
static var pages := {}

static func known(id) -> bool:
	return id is String and ALL.has(id)

static func make(id: String):
	return ALL[id].new()

static func page(id: String) -> Dictionary:
	if not pages.has(id):
		pages[id] = ALL[id].new().data()
	return pages[id]
