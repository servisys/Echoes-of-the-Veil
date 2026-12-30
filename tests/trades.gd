extends SceneTree

# The talents, privileges and spells of the twenty-one classes: every line is
# read, said in words and played on dummies, so a name written wrong in one of
# the lists of trades/ stops here and not in the hands of a player.
const Path = preload("res://path.gd")
const Dice = preload("res://dice.gd")
const Talents = preload("res://talents.gd")
const Spells = preload("res://spells.gd")
const Vocations = preload("res://vocations.gd")
const Auras = preload("res://auras.gd")
const Names = preload("res://emblem_names.gd")

# A character of any level, whatever the ledger allows today.
class Grown extends "res://path.gd":
	var forced := 40
	func level() -> int: return forced

func _init():
	seed(7)
	need(Talents.TRADES.keys()==Vocations.ALL.keys())
	need(Talents.RANKS.reduce(func(a,b): return a+b,0)==Talents.TREE)
	var names := {}
	var lines := {}
	for id in Vocations.ALL:
		var t = Talents.trade(id)
		var page := Vocations.page(id)
		need(Dice.fair(t.BASE) and t.DEEDS.size()==5 and t.TREES.size()==3 and t.SPELLS.size()==2 and t.SAVES.size()==2,id)
		need(Dice.spent(t.BASE)==Dice.PURSE,"%s %d"%[id,Dice.spent(t.BASE)])
		var signature := []
		for tree in 3:
			need(t.TREES[tree].size()==8)
			for n in 8:
				var node: Array = t.TREES[tree][n]
				need(node[0] is String and node[1] is String and node[2] is Array,str(node))
				# No two classes share the name of a talent.
				need(not names.has(node[0]),"%s: %s"%[id,node[0]])
				names[node[0]] = id
				need(node[1] in Names.NAMES,id+" no symbol "+node[1])
				for r in range(1,Talents.RANKS[n]+1):
					var said := Talents.tell(id,tree,node[2],r)
					need(said.length()>8 and not "%" in said.replace("%% ","").replace("% ","").replace("%.","").replace("%,","") and not "{" in said and not "_" in said,id+" "+node[0]+": "+said)
				signature.append(node[2])
				check(id,node[2])
		need(not signature in lines.values())
		lines[id] = signature
		for deed in t.DEEDS:
			need(Talents.tell(id,0,deed[1]).length()>8,id+str(deed))
			check(id,deed[1])
		for i in 2:
			var s := Spells.plan(id,i)
			need(s.title and s.text.length()>20 and s.when and (s.why or s.kind in ["salva","regge"]) and not names.has(s.title),id+s.title)
			names[s.title] = id
			need(s.icon in Names.NAMES,id+" no symbol "+s.icon)
			steps(id,s.does)
	# The rules of growth.
	var p := Grown.new()
	p.choose("mago")
	need(p.available()==39 and not p.learn(0,2) and p.learn(0,0) and p.learn(0,0) and p.learn(0,0) and not p.learn(0,0) and p.learn(0,2))
	for i in 40:
		for n in 8:
			p.learn(0,n)
	need(p.planted(0)==20 and p.available()==19)
	need(p.rises()==10 and p.raise(3) and p.rises()==9)
	p.skills = {"open":6,"new0":6}
	p.scores = [8,14,14,15,10,10]
	var file := ConfigFile.new()
	p.store(file)
	# As the file of a character travels: numbers may come back with a comma.
	var again := Grown.new()
	again.restore(file,0)
	need(again.talents==p.talents and again.scores==p.scores and again.raised==p.raised and again.skills==p.skills and not again.renewed)
	var low := Grown.new()
	low.forced = 6
	low.restore(file,0)
	need(low.spent()==5 and low.rank("open")==2 and low.rank("new0")==0 and low.raised==[0,0,0,0,0,0])
	# An older character: all points back, abilities as practised.
	file.erase_section_key("calling","talents")
	file.erase_section_key("calling","skills")
	file.erase_section_key("calling","raised")
	file.set_value("progress","branches",[5,3,2])
	var old := Grown.new()
	old.restore(file,0)
	need(old.renewed and old.available()==39 and old.rank("art0")==6 and old.rank("new0")==0)
	old.choose("ladro")
	need(old.talents.is_empty() and old.scores.is_empty())
	# A wrong sheet is not believed.
	file.set_value("calling","scores",[15,15,15,15,15,15])
	old.restore(file,0)
	need(old.scores.is_empty())
	if not wrong:
		print("PASS trades")
	quit()

# All that is wrong is told at once, not only the first.
var wrong := 0
func need(good: bool,what:=""):
	if not good:
		wrong += 1
		push_error(what if what else str(get_stack()[1].line))

func check(id: String,effects: Array):
	var specs: Dictionary = Vocations.page(id).specs
	for e in effects:
		match e[0]:
			"dmg": need(e[1] in Talents.SKILLS+["auto","arts","blows","spells","company","rise"],id+str(e))
			"school": need(Talents.SCHOOLS.has(e[1]),id+str(e))
			"vs": need(Talents.STATES.has(e[1]) or Talents.mark_name(e[1].trim_prefix("segno.").trim_prefix("piaga."))!=e[1].trim_prefix("segno.").trim_prefix("piaga."),id+str(e))
			"when","guard": need(e[1] in ["pieno","vuoto"] or Talents.MOODS.has(e[1]) or Auras.gift(e[1]).size()>0,id+str(e))
			"wait","price": need(e[1] in Talents.SKILLS+["arts","blows","rise"],id+str(e))
			"save": need(e[1] in range(6))
			"company": need(e[1] in ["hp","power","left"])
			"on":
				need(e.size()>=5 and (Talents.TIMES.has(e[1]) or e[1] in Talents.SKILLS or e[1] in ["pieno","mortale"]),id+str(e))
				need(e[1]=="mortale" or e[3] in ["cura","cura_tutti","scudo","risorsa","energia","affretta","forza","riparo","fretta","passo","ristoro","colpisci","scoppio","piaga","esponi","ferma","crepa","schivata"],id+str(e))
				if e[3] in ["forza","riparo","fretta","passo","ristoro","esponi"]:
					need(e.size()==6,id+str(e))
				if e[3] in ["colpisci","piaga"]:
					need(Talents.SCHOOLS.has(e[5]),id+str(e))
				if e[3]=="scoppio":
					need(Talents.SCHOOLS.has(e[5]) and e.size()>=7,id+str(e))
			_: need(e[0] in ["soak","care","pool","gain","crit","critdmg","hit","ac","zone","dot","swift","energy","hold","evade","halve","again"],id+str(e))

const VERBS := ["hit","blast","cone","line","chain","dot","mark","halt","halt_all","break","heal","heal_all","mend","ward","ward_all","buff","gain","leap","behind","blink","pull","push","summon","zone","later","cleanse"]
func steps(id: String,list: Array):
	need(list.size()>0)
	for s in list:
		need(s[0] in VERBS,id+str(s))
		if s[0]=="later":
			steps(id,s[2])
		if s[0]=="zone":
			for more in s.slice(6):
				if more:
					steps(id,more)
