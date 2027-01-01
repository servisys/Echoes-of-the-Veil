extends RefCounted

# How the pages of the classes are written. Each class has its own way of
# fighting in hearts/<class>.gd: PAGE is what can be said in a table, the rest
# of that file is what no table can say. war.gd plays it, the page of the
# abilities explains it, the advice and the test bots follow it, so the four
# can never disagree.
#
# "heart": the name and the words of the mechanic only this class has
# "specs": how each of its three ways of living changes that mechanic
# "world": what its first key does when there is nobody to strike
# "res": name, symbol, colour, kind, what it does by itself in a fight a second
#   furia     empty at first: blows given and wounds taken fill it, peace drains it
#   mana      full at first and slow to come back: spending it badly is losing
#   energia   full at first and quick: never let it stand full
#   pool      the resource of the class itself (craft.gd) is the main one
# "J", "K" its two main keys, "arts" the six learnt with the levels, "faces"
#   the names of what it leaves on people that is not an ability.
# An ability: see the columns below. Conditions and steps are listed in war.gd.
enum {ID,NAME,ICON,TINT,LV,KIND,PRICE,REST,CAST,PACE,REACH,MORE,DOES,WHAT,WHY,BEST}
# Kinds, in the order in which a careful player thinks of them (war.gd, advise).
const KINDS := ["difesa","cura","provoca","segno","fortuna","slancio","fine","folla","controllo","colpo"]
const SPOKEN := {"difesa":"Difesa","cura":"Cura","provoca":"Provocazione","segno":"Da mantenere","fortuna":"Occasione","slancio":"Grande ricarica","fine":"Colpo finale","folla":"Contro i gruppi","controllo":"Controllo","colpo":"Situazione"}
const STD := 1.5
const LOW := 1.
const OFF := 0.
# Measured with tests/war_fights.gd: what a class deals and suffers, so that a
# common enemy lasts about 25 seconds for everybody and nobody walks through
# the Champion of the yard untouched. [damage, wounds]
const TUNE := {
	"guerriero":[1.12,1.9],"barbaro":[.66,.7],"paladino":[1.3,1.6],"monaco":[1.4,.72],"ladro":[1.55,.57],"ranger":[1.4,.52],"branco":[.52,1.3],
	"burattinaio":[1.35,.56],"mago":[2.0,.4],"stregone":[.98,.76],"warlock":[1.35,1.],"druido":[1.5,1.5],"bardo":[1.8,1.],"chierico":[2.7,1.],
	"negromante":[.88,1.2],"emomante":[1.1,.85],"tessitore":[2.4,.72],"onironauta":[1.,1.6],"forgiatore":[.66,.72],"architetto":[1.5,1.],"cartografo":[1.65,1.]}
# Who has just begun has two keys out of eight, and some mechanics live on the
# others: [damage, wounds] at level 1, that fade away by level 7. Measured with
# "war_fights --all --rows=0 --level=1" (then 2 and 3): about 20 seconds each.
const YOUNG := {
	"guerriero":[1.65,.6],"mago":[1.85,.8],"ladro":[1.85,1.],"ranger":[1.9,.8],"negromante":[1.15,.9],"stregone":[1.3,.9],"warlock":[1.5,.8],
	"druido":[1.7,1.],"monaco":[1.35,1.],"emomante":[1.25,.75],"branco":[1.95,1.],"onironauta":[1.2,1.],"burattinaio":[1.8,1.],
	"architetto":[1.3,.9],"paladino":[1.05,.9],"forgiatore":[1.1,1.],"chierico":[1.1,1.],"cartografo":[1.1,1.],"bardo":[1.05,1.],"barbaro":[1.05,1.]}

static func tune(g,i: int) -> float:
	var id: String = g.path.vocation
	return TUNE[id][i]*young(g,i)

static func young(g,i: int) -> float:
	return lerpf(1.,YOUNG.get(g.path.vocation,[1.,1.])[i],clampf((7.-g.path.level())/6.,0.,1.))

# In the Foundry somebody else draws the blows, or heals: who lives on being
# struck deals less there, who heals has hands free. Measured with tests/raid.gd.
const FOUNDRY := {"guerriero":1.65,"paladino":1.3,"monaco":1.12,"mago":1.12,"stregone":1.12,"negromante":1.12,"cartografo":1.15,"onironauta":2.1,"bardo":.8,"chierico":.85}
static var faces := {}
static var pages := {}

static func page(id: String) -> Dictionary:
	if not pages.has(id):
		pages[id] = load("res://hearts/%s.gd"%(id if id else "guerriero")).PAGE
	return pages[id]

# The name, symbol and colour of an effect that an ability leaves, for the list
# on the screen (auras.gd). Empty for the effects of the classes themselves.
static func face(id: String) -> Array:
	if faces.is_empty():
		for who in TUNE:
			var p := page(who)
			for row in p.arts+[p.J,p.K]:
				faces[row[ID]] = [row[NAME],row[ICON],row[TINT]]
			faces.merge(p.get("faces",{}))
	return faces.get(id,faces.get(id.get_slice(".",1),[]) if "." in id else [])
