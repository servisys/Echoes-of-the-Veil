extends RefCounted

# The rules of the table under the slow fight: six abilities, a bonus of
# proficiency, armour class, rolls to hit, saving throws and criticals. They
# follow the System Reference Document 5.2.1 (see docs/CLASSES.md for its
# licence) and are measured for this game: half of our level is a level there.
#
# Nothing the player chooses to do can fail for a bad roll. Only the weapon,
# which strikes by itself, may graze; an enemy's light blow may miss; a heavy
# one or a chant that wounds asks for a saving throw. The numbers are kept out
# of the fight and written in its record, where who wants can read them.
# Averages stay where they were without dice: a better sheet moves them.
const Talents = preload("res://talents.gd")
# The words the licence asks for, shown in Opzioni. Do not change them.
const LICENCE := "This work includes material from the System Reference Document 5.2.1 (“SRD 5.2.1”) by Wizards of the Coast LLC, available at https://www.dndbeyond.com/srd. The SRD 5.2.1 is licensed under the Creative Commons Attribution 4.0 International License, available at https://creativecommons.org/licenses/by/4.0/legalcode."
const NAMES := ["Forza","Destrezza","Costituzione","Intelligenza","Saggezza","Carisma"]
const SHORT := ["FOR","DES","COS","INT","SAG","CAR"]
const ICONS := ["sword","run-fast","heart","book-open-variant","eye","drama-masks"]
const FOR := ["Colpi e magie di Guerriero, Barbaro, Paladino, Branco. Tiri salvezza contro chi spinge.","Classe Armatura con vesti leggere, e uscire dalla terra che brucia.","Ogni punto di bonus toglie peso alle ferite.","Magie di chi studia.","Resistere ai canti.","Magie di chi chiede, promette o incanta."]
# What each origin brings, by its place in ORIGINS of path.gd.
const Races = preload("res://races.gd")
# Bought with points, as in the document: a score and its price from 8 up.
const PURSE := 27
const PRICE := {8:0,9:1,10:2,11:3,12:4,13:5,14:7,15:9}
const TOP := 20
# Two points at each of these levels.
const RISES := [7,15,23,31,37]
# Armour: base, share of Destrezza that counts at most.
const ARMOURS := {"pesante":[16,0],"media":[14,2],"leggera":[12,5],"nessuna":[10,5],"furia":[10,5],"monaco":[10,5]}
const WORDS := {"pesante":"armatura pesante","media":"armatura media","leggera":"armatura leggera","nessuna":"senza armatura","furia":"senza armatura: Destrezza e Costituzione","monaco":"senza armatura: Destrezza e Saggezza"}
# A wound against the share of the blows that arrive for the class as it is born.
const TYPICAL := .6
const GRAZE := .5
const CRIT := 5.
const DOUBLE := 1.75
# How much a point of bonus beyond the one of birth is worth.
const MIGHT := .035
const HARDY := .035
const DICE := {6:1.05,8:1.,10:.96,12:.92}
const RECORD := 60
static var record := []
static var serial := 0

# ------------------------------------------------------------ the sheet

static func ruled(p) -> bool:
	return p.vocation!=""

static func rank(level: int) -> int:
	return ceili(level*.5)

static func proficiency(level: int) -> int:
	return 2+(rank(level)-1)/4

static func kin(origin: int) -> Array:
	return Races.scores(origin)

static func suggested(id: String) -> Array:
	return Talents.trade(id).BASE.duplicate()

static func score(p,i: int) -> int:
	return mini(TOP,(p.scores[i] if p.scores else suggested(p.vocation)[i])+kin(p.origin)[i]+p.raised[i])

static func bonus(score_: int) -> int:
	return floori((score_-10)*.5)

static func modifier(p,i: int) -> int:
	return bonus(score(p,i))

# The class as it is born, on the way it is advised: what the balance expects.
static func born(p,i: int) -> int:
	return bonus(suggested(p.vocation)[i]+(1 if i==Talents.trade(p.vocation).KEY else 0))

static func spent(scores: Array) -> int:
	return scores.reduce(func(sum,s): return sum+PRICE[s],0)

static func fair(scores) -> bool:
	return scores is Array and scores.size()==6 and scores.all(func(s): return s is int and PRICE.has(s)) and spent(scores)<=PURSE

static func rises(level: int) -> int:
	return RISES.filter(func(l): return level>=l).size()*2

static func armour(p,extra:=0) -> int:
	return shell(p,func(i): return modifier(p,i))+extra

static func shell(p,of: Callable) -> int:
	var t = Talents.trade(p.vocation)
	var a: Array = ARMOURS[t.ARMOUR]
	var ac: int = a[0]+mini(a[1],maxi(0,of.call(1)))+(2 if t.SHIELD else 0)
	if t.ARMOUR=="furia":
		ac += maxi(0,of.call(2))
	elif t.ARMOUR=="monaco":
		ac += maxi(0,of.call(4))
	# Better steel as one grows, as fast as the enemies learn to strike.
	return ac+rank(p.level())/4

static func attack(p) -> int:
	return modifier(p,Talents.trade(p.vocation).KEY)+proficiency(p.level())

static func save_bonus(p,i: int) -> int:
	return modifier(p,i)+(proficiency(p.level()) if i in Talents.trade(p.vocation).SAVES else 0)

# ------------------------------------------------------------ the enemies

static func level_of(g,f) -> int:
	var n: int = g.Ranks.shown(g,f)
	return n if n else g.path.level()

static func foe_armour(level: int) -> int:
	return 12+rank(level)/3

static func foe_attack(level: int) -> int:
	return 4+rank(level)/3

static func foe_dc(level: int) -> int:
	return 11+rank(level)/3

static func chance(need: int) -> float:
	return clampf((21-need)*.05,.05,.95)

static func d20() -> int:
	return randi_range(1,20)

static func note(line: String):
	serial += 1
	record.append(line)
	if record.size()>RECORD:
		record.pop_front()

static func plus(n: int) -> String:
	return "+%d"%n if n>=0 else "−%d"%-n

# --------------------------------------------------------- wounds dealt

# Whether a wound is critical. Gear, talents and one face in twenty.
static func critical(g,f,payload: Dictionary) -> bool:
	var p = g.path
	var part: float = g.loot.bonus(g,"critico")
	if on(g):
		part += CRIT+g.craft.book.total("crit")
	var hit := randf()*100.<part
	if hit and on(g):
		payload.critical = true
	return hit

static func double(g) -> float:
	return DOUBLE+(g.craft.book.share("critdmg") if on(g) else 0.)

static func on(g) -> bool:
	return not g.party and g.duel.on and g.craft.active and g.craft.book!=null and ruled(g.path)

# What the blow or the art comes from: a key of SKILLS, or auto, or nothing.
static func source(g,payload: Dictionary) -> String:
	var how: String = payload.get("duel","")
	if how:
		return {"heavy":"open","echo":"burst"}.get(how,how)
	if not payload.has("art"):
		return ""
	var c = g.craft.c
	if c.src>=0:
		return Talents.SLOTS[c.src]
	if c.src==c.OPEN:
		return "open"
	if c.src==c.BURST:
		return "burst"
	return g.arts.source if g.craft.native() else ""

# Called once for every wound the hero deals (ranks.gd, deal).
static func deal(g,f,payload: Dictionary,burst: int) -> float:
	if not on(g):
		return 1.
	var p = g.path
	var c = g.craft.c
	var book = g.craft.book
	var what := source(g,payload)
	var key: int = g.arts.key_of(g,f)
	var m: float = 1.+MIGHT*(modifier(p,Talents.trade(p.vocation).KEY)-born(p,Talents.trade(p.vocation).KEY))
	m *= Talents.grade(p,what)*book.force(c,f,key,what,payload.get("art",c.blow().tag))
	var said := ""
	if what=="auto":
		var ac := foe_armour(level_of(g,f))
		var to_hit: int = attack(p)+int(book.total("hit"))
		var d := d20()
		var good: bool = payload.get("critical",false) or d!=1 and d+to_hit>=ac
		var usual := chance(ac-int(born(p,Talents.trade(p.vocation).KEY))-proficiency(p.level()))
		m *= (1. if good else GRAZE)/(usual+(1.-usual)*GRAZE)
		said = "d20 %d%s contro CA %d: %s"%[d,plus(to_hit),ac,"critico" if payload.get("critical",false) else ("a segno" if good else "di striscio")]
	elif payload.get("critical",false):
		said = "critico"
	payload.said = said
	payload.what = what
	# What answers to a blow comes after it, never inside it.
	if payload.get("critical",false):
		g.craft.news.append(["moment","critico",key])
	if burst==3:
		g.craft.news.append(["moment","scoppio",key])
	return m

# Written once the wound has its last measure.
static func told(g,f,payload: Dictionary,damage: int):
	if not on(g) or damage<=0:
		return
	var what: String = payload.get("what","")
	if what=="" and payload.get("said","")=="":
		return
	var name: String = Talents.called(g.path.vocation,what,maxi(0,g.path.page().specs.keys().find(g.path.spec))) if what and what!="rise" else "Colpo"
	if what=="auto":
		name = "Arma"
	note("%s su %s • %d danni%s"%[name,f.title if f.get("title") else "nemico",damage," • "+payload.said if payload.said else ""])

# -------------------------------------------------------- wounds suffered

# Called once for every wound about to reach the hero (ranks.gd, take).
static func take(g,f,damage: float) -> float:
	if not on(g) or damage<=0.:
		return damage
	var p = g.path
	var c = g.craft.c
	var book = g.craft.book
	var lv: int = level_of(g,f) if f else p.level()
	var m: float = DICE[Talents.trade(p.vocation).DIE]*(1.-HARDY*(modifier(p,2)-born(p,2)))*book.soaked(c)
	var key: int = g.arts.key_of(g,f) if f else 0
	var who: String = f.title if f and f.get("title") else "Il nemico"
	if f and f.get("light")==true:
		var ac := armour(p,int(book.total("ac")))
		var hits := foe_attack(lv)
		var d := d20()
		var good := d==20 or d!=1 and d+hits>=ac
		var usual := chance(shell(p,func(i): return born(p,i))-hits)
		var line := "%s: d20 %d%s contro la tua CA %d"%[who,d,plus(hits),ac]
		if not good:
			note(line+" • mancato")
			book.moment(c,"mancato",key)
			return 0.
		m /= (usual+TYPICAL)*.5
		damage *= m
		note(line+" • %d danni"%roundi(damage))
	elif f and f.has_method("sure") and f.sure():
		damage *= m
		note("%s: nessun tiro lo evita • %d danni"%[who,roundi(damage)])
	else:
		# Out of the ground with the legs, through a chant with the mind.
		var with := 4 if f and f.has_method("singing") and f.get("move") and f.move.size()>1 and f.move[1]==1 else 1
		var dc := foe_dc(lv)
		var mine: int = save_bonus(p,with)+int(book.total("save.%d"%with))
		var d := d20()
		var good := d+mine>=dc
		if not good and book.sum.has("again") and book.clock>=book.rests.get("again",0.):
			book.rests.again = book.clock+book.sum.again
			d = d20()
			good = d+mine>=dc
		var usual := chance(dc-born(p,with)-(proficiency(p.level()) if with in Talents.trade(p.vocation).SAVES else 0))
		var evade: bool = with==1 and book.sum.has("evade")
		m *= (0. if evade else .5) if good else (.5 if evade else 1.)
		if not evade:
			m /= 1.-usual*.5
			# The sheet should ease a blow, never make a lost roll a sentence.
			m = minf(m,1.2)
		damage *= m
		note("%s: salvezza su %s, d20 %d%s contro %d • %s, %d danni"%[who,NAMES[with],d,plus(mine),dc,"riuscita" if good else "fallita",roundi(damage)])
		if good:
			book.moment(c,"resisti",key)
	if damage>0. and book.sum.has("halve") and book.clock>=book.rests.get("halve",0.):
		book.rests.halve = book.clock+book.sum.halve
		damage *= .5
	return damage
