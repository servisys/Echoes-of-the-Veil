extends RefCounted

enum { NONE, BASTION, PRISM, CURRENT }
const KEYS = [KEY_1,KEY_2,KEY_3]
const NAMES = ["Nessuno","Baluardo","Risonanza","Corrente"]
const GIFTS = ["","Onde −5 danni","Eco pronta in 3 s","Corsa +15%"]
const TASKS = ["","Sconfiggi la Sentinella","Conquista il Prisma","Consegna una luce e completa il guado"]

static func unlocked(p: Dictionary, id: int) -> bool:
	match id:
		BASTION: return p.wins>0
		PRISM: return p.relic
		CURRENT: return p.get("ferry",false)
	return false

static func restore(p: Dictionary,profile: ConfigFile,key: String):
	p.ferry = profile.get_value(key,"ferry",false)==true
	var selected = profile.get_value(key,"sigil",NONE)
	p.sigil = selected if selected is int and unlocked(p,selected) else NONE

static func can_choose(p: Dictionary,id: int) -> bool:
	return p.job>=0 and p.pos.distance_to(preload("res://valley.gd").MIRA)<=4 and unlocked(p,id) and p.get("sigil",NONE)!=id

static func title(p: Dictionary,id: int) -> String:
	var active: bool = p.get("sigil",NONE)==id
	var detail = GIFTS[id] if unlocked(p,id) else TASKS[id]
	return ("•   " if active else "")+NAMES[id]+"   •   "+detail
