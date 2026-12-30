extends RefCounted

# The classes a character may be born with. Each one is a file in classes/ that
# holds its page and its rules: a new class is a new file and a line here.
# The id is what a save keeps, so it never changes; the order is only shown.
const ALL := {
	"guerriero":preload("res://classes/guerriero.gd"),"mago":preload("res://classes/mago.gd"),"ladro":preload("res://classes/ladro.gd"),
	"ranger":preload("res://classes/ranger.gd"),"chierico":preload("res://classes/chierico.gd"),"negromante":preload("res://classes/negromante.gd"),
	"barbaro":preload("res://classes/barbaro.gd"),"paladino":preload("res://classes/paladino.gd"),"monaco":preload("res://classes/monaco.gd"),
	"stregone":preload("res://classes/stregone.gd"),"warlock":preload("res://classes/warlock.gd"),"druido":preload("res://classes/druido.gd"),"bardo":preload("res://classes/bardo.gd"),
	"emomante":preload("res://classes/emomante.gd"),"tessitore":preload("res://classes/tessitore.gd"),"branco":preload("res://classes/branco.gd"),
	"onironauta":preload("res://classes/onironauta.gd"),"burattinaio":preload("res://classes/burattinaio.gd"),"forgiatore":preload("res://classes/forgiatore.gd"),
	"architetto":preload("res://classes/architetto.gd"),"cartografo":preload("res://classes/cartografo.gd")}
# Characters older than the classes only had a number: this is what it means.
const TRUNKS := ["guerriero","mago","ladro","ranger","chierico","negromante"]
const GROUPS := {"acciaio":["Acciaio","sword"],"natura":["Natura e fede","leaf"],"arcano":["Arcano","star-four-points"],"morte":["Mestieri proibiti","skull"]}
# From this level a character may follow one of the three paths of its class.
const PATH_LEVEL := 3
const Ranks = preload("res://ranks.gd")
static var pages := {}

static func known(id) -> bool:
	return id is String and ALL.has(id)

static func make(id: String):
	return ALL[id].new()

static func page(id: String) -> Dictionary:
	if not pages.has(id):
		pages[id] = ALL[id].new().data()
	return pages[id]

static func has_spec(id: String,path) -> bool:
	return known(id) and path is String and page(id).specs.has(path)

static func group(id: String) -> Array:
	return ALL.keys().filter(func(v): return page(v).group==id)

# The first six keep in the solo game the arts they always had (arts.gd).
static func native(id: String) -> bool:
	return id in TRUNKS

# What each level brings, in order from the first.
static func growth(id: String,path:="") -> Array:
	var p := page(id)
	var s: Dictionary = p.specs.get(path,{})
	return ["%s, %s e %s"%[p.arts[0].title,p.arts[1].title,p["trait"].name],p.growth[0],("Percorso: %s • %s"%[s.name,s.art.title]) if s else "Scegli uno dei tre percorsi",p.growth[1],
		s.apex if s else "Il dono più alto del percorso scelto",("%s: capienza più grande di un quarto"%p.pool.name) if p.pool.max>12. else "Ogni vittoria avvicina di 4 secondi tutte le abilità di classe","Tutte le abilità di classe tornano pronte prima del 15%",
		"Veterano • Danni +1,5%, a questo livello e a ognuno dei seguenti",(s.art.title if s else "L’abilità del percorso")+" torna pronta un quarto prima",Ranks.MASTERY[p.duel.role],p.pool.name+": ne guadagni il 20% in più",(s.art.title if s else "L’abilità del percorso")+" dimezza l’attesa delle altre due abilità di classe"]
