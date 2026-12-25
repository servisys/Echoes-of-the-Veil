extends RefCounted

# What a class, an evolution or a discipline may answer to. The craft calls
# these moments; whoever does not care about one leaves it as it is.
# "c" is always the craft (craft.gd), "k" the key of an enemy.
var page := {}

func data() -> Dictionary: return page

# caption on the button, title, symbol, colour, reach of the target (0 none),
# seconds to come back, price in resource, school, what it does, when to use it.
# For the slow fight (duel_lore.gd): what kind of answer it is, why to press it
# now in a few words, and from how far it is of use when it needs no target.
static func art(cap: String,title: String,icon: String,tint: String,reach: float,wait: float,cost: float,tag: String,text: String,when: String,kind:="",why:="",span:=0.) -> Dictionary:
	return {"cap":cap,"title":title,"icon":icon,"tint":tint,"reach":reach,"wait":wait,"cost":cost,"tag":tag,"text":text,"when":when,"kind":kind,"why":why,"span":span}

# Which of its bodies a class fights in: 0 is the one of its page.
func stance(_c) -> int: return 0
func start(_c): pass
# An art was pressed. False when nothing could happen: nothing is spent.
func act(_c,_slot: int,_k: int) -> bool: return false
# An art, of whoever, has been used.
func used(_c,_slot: int,_k: int): pass
# A main blow has landed. Heavy is the last of a chain, or the deliberate one.
func strike(_c,_k: int,_heavy: bool): pass
func echo(_c,_k: int): pass
# Strength of a wound about to be dealt, and the wound once dealt.
func tune(_c,_k: int,m: float,_tag: String) -> float: return m
func wounded(_c,_k: int,_n: float,_tag: String): pass
func suffer(_c,_k: int,n: float) -> float: return n
func slew(_c,_k: int,_at: Vector3): pass
func mended(_c,_n: float,_over: float): pass
# Care about to be given, to whoever.
func care(_c,n: float,_tag: String) -> float: return n
func dodge(_c): pass
func tick(_c,_dt: float): pass
func pulse(_c,_z: Dictionary,_keys: Array): pass
func bite(_c,_m: Dictionary,_k: int): pass
func parted(_c,_m: Dictionary): pass
# True keeps the hero alive once.
func spare(_c) -> bool: return false
# A few words for the resource bar, the art worth pressing now (-1 none).
func status(_c) -> String: return ""
func advise(_c) -> int: return -1
