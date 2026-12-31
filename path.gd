extends RefCounted

const ORIGINS = ["Umano","Elfo crepuscolare","Nano","Ferino","Morvano","Orco","Goblin","Poggiano","Orco ferrigno","Mezzelfo","Mezzorco","Troll"]
const CLASSES = ["Guerriero","Mago","Ladro","Ranger","Chierico","Negromante"]
const CURSES = ["Mortale","Vampiro","Licantropo"]
const HYBRIDS = ["Cavaliere della Morte","Lama Arcana","Predatore del Velo","Druido della Putrefazione","Pastore delle Anime","Emomante"]
const SECRETS = ["Cavaliere Runico","Teurgo","Ombra del lago","Astromante","Cantore del Velo","Signore delle Ossa"]
const COSTS = ["Schivata perfetta azzera Eco • Schiva +0,25 s","Eco cura 24 • Potenza Eco −18","Eco −1,5 s • Potenza Eco −18","Eco +28 • Raggio Eco −3 m","Colpo ricarica Eco di 0,5 s • Colpo −6","Eco blocca per 2 s • Costa 6 vita"]
const GIFTS = ["Colpo +8","Eco +18","Schivata rapida","Eco estesa","Eco curativa","Cura a ogni vittoria"]
const ROOTS = ["Cura +5 a ogni vittoria","Eco estesa","Danni subiti −4","Schivata rapida","Eco +6","Colpo +5","Vende a un quarto in più","Un colpo su dodici lo manca","Danni subiti −3","Cura +3 a ogni vittoria, Eco +3","Colpo +3, danni subiti −2","Recupera 1 vita ogni 3 secondi"]
const PRICES = ["Nessuna maledizione","Colpo cura 4, danni subiti +6","Colpo +12, Eco più lenta"]
const ARTS = ["Guardia dopo Eco","Colpo vicino più forte","Eco ricarica lo scatto","Eco immobilizza","Eco cura alla sconfitta di un nemico","Eco spende vita per potenza"]
const ITEMS = [
	["Sigillo di bronzo","Colpo +12","Sconfiggi i tre custodi della campana."],
	["Sigillo lunare","Eco immobilizza per un secondo.","Cerca a est dell’abbazia oltre il Velo."],
	["Mantello di cenere","Riduce i danni di 4.","Esplora la sponda ovest a nord del ponte."],
	["Mantello di marea","Schiva riduce la ricarica di Eco.","Torna alle colonne orientali dopo il guado."]
]
# 0 locked, 1 discovered, 2 offensive branch, 3 utility branch.
const MASTERIES = [
	["Spaccaterra • Crepe +24 danni","Baluardo • Eco concede 0,8 s di guardia"],
	["Supernova • Eco +15","Flusso • Eco si ricarica 0,7 s prima"],
	["Agguato • Risposta +28","Passo lieve • Schiva si ricarica 0,18 s prima"],
	["Rovo • Colpo +6","Corteccia • Danni subiti −3"],
	["Giudizio • Eco +14","Grazia • Eco cura 10 vita in più"],
	["Raccolto • Colpo +7","Ossario • Ogni vittoria cura 12 vita in più"]
]
const Vocations = preload("res://vocations.gd")
const Evolutions = preload("res://evolutions.gd")
const Disciplines = preload("res://disciplines.gd")
const Visage = preload("res://visage.gd")
var mastery := 0
var origin := 0
# What was chosen when the character was created, see visage.gd.
var visage := Visage.plain()
var job := 0
var weapon := 0
var ring := -1
var ring2 := -1
var curse := 0
# Curses whose rite has been completed.
var known := [true,false,false]
var renown := 0:
	set(value):
		if value>renown and teach.is_valid():
			faded += roundi((value-renown)*FAME_WORTH*(1.-teach.call()))
		renown = value
var hybrid := false
# The master on the island has passed the trade on.
var taught := false
var verses := 0
var secret := false
var owned := [false,false,false,false]
var worn := [-1,-1]
# The class by its lasting name, see vocations.gd. "job" stays its trunk: the
# old tables of the story are written for those six. Empty only where nobody
# has been created, as in a test: the rules of the classes then sleep.
var vocation := ""
# One of the three paths of the class, the evolution at work and all those
# earned, the clues already met.
var spec := ""
var rise := ""
var risen := []
var clues := []
# What has been practised (craft.gd), the uses of each discipline learnt and
# the ones being studied.
var deeds := {}
var lore := {}
var study := []

func page() -> Dictionary:
	return Vocations.page(vocation if vocation else Vocations.TRUNKS[clampi(job,0,5)])

# Which clothes: the place of the class in the registry, the trunk without one.
func attire() -> int:
	return Vocations.ALL.keys().find(vocation) if vocation else job

func trade() -> String:
	return page().name if vocation else CLASSES[job]

func choose(id: String):
	if not Vocations.known(id):
		return
	if vocation!=id:
		spec = ""
		forget()
		scores = []
		skills = {}
	vocation = id
	job = Vocations.page(id).trunk
	study = study.filter(func(d): return Disciplines.fits(d,page()))

func follow(id: String) -> bool:
	if vocation=="" or level()<Vocations.PATH_LEVEL or not Vocations.has_spec(vocation,id):
		return false
	spec = id
	return true

# Only one evolution at a time, and the older ways of the story count as one.
func evolve(id: String) -> bool:
	if id and not id in risen:
		return false
	rise = id
	hybrid = taught and job<Evolutions.HYBRID.size() and Evolutions.HYBRID[job]==id
	secret = id=="teurgo" and job==1 and verses==4
	return true

# The island and the cloister gave some of the evolutions before they had a
# name of their own: whoever was taught there already knows them.
func remember():
	if hybrid and job<Evolutions.HYBRID.size():
		earn(Evolutions.HYBRID[job])
		rise = Evolutions.HYBRID[job]
	elif secret and job==1:
		earn("teurgo")
		rise = "teurgo"
	elif hybrid or secret:
		rise = ""

# After one of those older ways was taken up or left by hand.
func align():
	rise = ""
	remember()

func earn(id: String):
	if Evolutions.known(id) and not id in risen:
		risen.append(id)

func learnt() -> Dictionary:
	var ranks_ := {}
	for id in study:
		ranks_[id] = Disciplines.rank(lore.get(id,0.))
	return ranks_

func rank_of(id: String) -> int:
	return Disciplines.rank(lore[id]) if lore.has(id) else 0

func examine(id: String) -> bool:
	if id in study:
		study.erase(id)
		return true
	if not lore.has(id) or study.size()>=Disciplines.ACTIVE or not Disciplines.fits(id,page()):
		return false
	study.append(id)
	return true

# Experience is the permanent fame, fifty points each, and what was learnt from
# fallen enemies (ranks.gd, lesson). This is the only table of the levels. With
# k levels already made the next takes 100+35k+2.6k² points: minutes at first,
# an hour at the twentieth, some three at the last. About fifty hours in all.
const THRESHOLDS := [0,100,240,420,650,930,1270,1675,2145,2690,3315,4025,4825,5720,6715,7815,9025,10350,11795,13365,
	15070,16910,18890,21020,23300,25740,28340,31110,34050,37170,40470,43960,47645,51525,55610,59905,64415,69145,74100,79285]
const TOP := 40
const FAME_WORTH := 50
# Saves from before the enemies taught anything get what they would have by now.
const LEARNT_BEFORE := .4
const BEFORE := [0,100,250,500,850,1300,1900,2700,3600,4700,6000,7500]
var feats := 0
# Points that fame was not worth, because it came from a land too easy for the
# hero (ranks.gd, share). The fame itself is always whole: doors and people
# look at it. Without `teach`, as in the trials, every point counts.
var faded := 0
var teach := Callable()
# What the character has made of the class: points in its three trees (the key
# is "tree.place"), the six abilities as chosen when it was created and the
# points of growth put on them, and the rank of each blow and art as taught by
# a master. The lists themselves are in trades/ and talents.gd.
const Talents = preload("res://talents.gd")
const Dice = preload("res://dice.gd")
var talents := {}
var scores := []
var raised := [0,0,0,0,0,0]
var skills := {}
# A character of before these rules: its points are back, and it is told so.
var renewed := false

func talent(tree: int,n: int) -> int:
	return talents.get("%d.%d"%[tree,n],0)

func planted(tree: int) -> int:
	return range(Talents.RANKS.size()).reduce(func(sum,n): return sum+talent(tree,n),0)

func spent() -> int:
	return talents.values().reduce(func(sum,r): return sum+r,0)

func rank(slot: String) -> int:
	return skills.get(slot,0 if slot.begins_with("new") else 1)

# Everything the rules of the fight read, to know when it has changed.
func sheet() -> int:
	return hash([talents,scores,raised,skills,origin])

func forget():
	talents = {}
	raised = [0,0,0,0,0,0]

func rises() -> int:
	return Dice.rises(level())-raised.reduce(func(sum,n): return sum+n,0)

func raise(i: int) -> bool:
	if i not in range(6) or rises()<=0 or Dice.score(self,i)>=Dice.TOP:
		return false
	raised[i] += 1
	return true

func xp() -> int:
	return clampi(renown*FAME_WORTH+feats-faded,0,THRESHOLDS[-1])

func level() -> int:
	return THRESHOLDS.bsearch(xp(),false)

# For the trial chapters and the checks: at least this level.
func grow_to(lv: int):
	feats = maxi(feats,THRESHOLDS[clampi(lv,1,TOP)-1]-renown*FAME_WORTH+faded)

func available() -> int:
	return level()-1-spent()

func progress() -> String:
	var lv := level()
	if lv==THRESHOLDS.size():
		return "Liv. %d  •  MAX"%lv
	return "Liv. %d  •  %d / %d PE"%[lv,xp()-THRESHOLDS[lv-1],THRESHOLDS[lv]-THRESHOLDS[lv-1]]

# Why a talent cannot take another point, or nothing.
func barred(tree: int,n: int) -> String:
	if talent(tree,n)>=Talents.RANKS[n]:
		return "Lo conosci fino in fondo."
	if planted(tree)<Talents.NEED[n]:
		return "Servono %d punti spesi in questo albero: ne hai %d."%[Talents.NEED[n],planted(tree)]
	return "" if available()>0 else "Serve un punto: arriva con il prossimo livello."

func learn(tree: int,n: int) -> bool:
	if vocation=="" or tree not in range(3) or n not in range(Talents.RANKS.size()) or barred(tree,n):
		return false
	talents["%d.%d"%[tree,n]] = talent(tree,n)+1
	return true

func title():
	if rise:
		return Evolutions.page(rise).name
	if secret:
		return SECRETS[job]
	return HYBRIDS[job] if hybrid else trade()

static func base_damage(discipline: int, special: bool, ending: int) -> int:
	if special:
		return (75 if ending==4 else 42)+(18 if discipline==1 else 0)
	return 28 if discipline==0 else 20

static func reach(discipline: int, special: bool) -> float:
	if not special:
		return 2.8
	return 7.5 if discipline==3 else 5.5

func bears(id: int) -> bool:
	return id in [ring,ring2]

func damage(special,ending):
	var base := base_damage(job,special,ending)
	if special:
		base += (5 if bears(1) else 0)+(10 if bears(4) else 0)+(6 if bears(5) else 0)
	else:
		base += (2 if bears(0) else 0)+(3 if bears(5) else 0)
	base += (6 if special and weapon==2 else 0)+(4 if not special and weapon==1 else 0)
	if mastery==2:
		base += [0,15,0,0,14,0][job] if special else [0,0,0,6,0,7][job]
	if secret:
		if special and job in [1,2]:
			base -= 18
		elif special and job==3:
			base += 28
		elif not special and job==4:
			base -= 6
	if special:
		return base+(6 if origin==4 else (3 if origin==9 else 0))+(10 if hybrid else 0)
	return base+(5 if origin==5 else (3 if origin==10 else 0))+(12 if worn[0]==0 else 0)+(12 if curse==2 else 0)-(6 if hybrid else 0)

func wear(item: int):
	if item>=0 and item<4 and owned[item]:
		var slot := item/2
		worn[slot] = -1 if worn[slot]==item else item

func store(data: ConfigFile):
	for key in ["origin","job","curse","renown","feats","faded","hybrid","taught","verses","secret"]:
		data.set_value("path",key,get(key))
	data.set_value("path","known",known)
	data.set_value("path","visage",visage.duplicate())
	for key in ["vocation","spec","rise","risen","clues","deeds","lore","study","talents","scores","raised","skills"]:
		data.set_value("calling",key,get(key).duplicate() if get(key) is Array or get(key) is Dictionary else get(key))
	for key in ["owned","worn"]:
		data.set_value("progress",key,get(key))
	data.set_value("hero","equipped",worn[0]==0)

# Every entry is checked against what exists: a save may come from elsewhere.
func recall(data: ConfigFile):
	var id = data.get_value("calling","vocation","")
	vocation = id if Vocations.known(id) else Vocations.TRUNKS[job]
	job = Vocations.page(vocation).trunk
	spec = ""
	var way = data.get_value("calling","spec","")
	if way is String and way:
		follow(way)
	risen = names(data.get_value("calling","risen",[]),Evolutions.ALL)
	clues = names(data.get_value("calling","clues",[]),Evolutions.ALL)
	deeds = tally(data.get_value("calling","deeds",{}),[])
	lore = tally(data.get_value("calling","lore",{}),Disciplines.ALL.keys())
	study = []
	for d in names(data.get_value("calling","study",[]),Disciplines.ALL):
		examine(d)
	learned(data)
	rise = ""
	remember()
	var now = data.get_value("calling","rise","")
	if now is String and now in risen:
		evolve(now)

# Points are planted one by one with the same rules of the page, so a save that
# asks for more than its level allows keeps only what it could have had.
func learned(data: ConfigFile):
	forget()
	scores = []
	skills = {}
	var had = data.get_value("calling","talents",0) if data.has_section_key("calling","talents") else null
	var list = data.get_value("calling","scores",[])
	if list is Array and list.size()==6 and list.all(func(n): return n is int or n is float):
		list = list.map(func(n): return int(n))
		if Dice.fair(list):
			scores = list
	list = data.get_value("calling","raised",[])
	if list is Array and list.size()==6:
		for i in 6:
			for n in clampi(int(list[i]),0,Dice.TOP) if list[i] is int or list[i] is float else 0:
				raise(i)
	if had is Dictionary:
		for n in Talents.RANKS.size():
			for tree in 3:
				var r = had.get("%d.%d"%[tree,n],0)
				for i in clampi(int(r),0,3) if r is int or r is float else 0:
					learn(tree,n)
	var taught_ = data.get_value("calling","skills",{})
	if taught_ is Dictionary:
		for slot in Talents.SKILLS:
			var r = taught_.get(slot,0)
			if (r is int or r is float) and r>0:
				skills[slot] = clampi(int(r),1,Talents.highest(slot,level()))
				if skills[slot]<1:
					skills.erase(slot)
	if had==null and level()>1:
		# What was practised with the older rules is not forgotten.
		renewed = true
		for slot in Talents.SKILLS:
			if not slot.begins_with("new"):
				skills[slot] = Talents.highest(slot,level())

static func names(list,known_: Dictionary) -> Array:
	var good := []
	if list is Array:
		for id in list:
			if id is String and known_.has(id) and not id in good:
				good.append(id)
	return good

static func tally(list,allowed: Array) -> Dictionary:
	var good := {}
	if list is Dictionary:
		for id in list:
			if id is String and id.length()<32 and good.size()<90 and (allowed.is_empty() or id in allowed) and (list[id] is float or list[id] is int):
				good[id] = clampf(float(list[id]),0.,99999.)
	return good

func restore(data: ConfigFile,stage: int):
	origin = clampi(data.get_value("path","origin",0),0,ORIGINS.size()-1)
	visage = Visage.tidy(data.get_value("path","visage",[]),origin)
	job = clampi(data.get_value("path","job",0),0,5)
	curse = clampi(data.get_value("path","curse",0),0,2)
	var rites = data.get_value("path","known",[])
	if rites is Array and rites.size()==3:
		for i in [1,2]:
			known[i] = rites[i]==true
	known[curse] = true
	renown = maxi(0,data.get_value("path","renown",0))
	var lost = data.get_value("path","faded",0)
	faded = clampi(lost,0,renown*FAME_WORTH) if lost is int else 0
	var lessons = data.get_value("path","feats",-1)
	if lessons is int and lessons>=0:
		feats = clampi(lessons,0,THRESHOLDS[-1])
	else:
		# And nobody wakes up with fewer levels than the evening before.
		feats = mini(int(renown*FAME_WORTH*LEARNT_BEFORE),THRESHOLDS[-1])
		grow_to(BEFORE.bsearch(renown*FAME_WORTH,false))
	hybrid = renown>=3 and data.get_value("path","hybrid",false)==true
	# Whoever learned the path before the island existed keeps it.
	taught = hybrid or data.get_value("path","taught",false)==true
	var memory = data.get_value("path","verses",0)
	verses = memory if memory is int and memory in range(5) and stage>0 else 0
	secret = verses==4 and stage>=3 and renown>=3 and not hybrid and data.get_value("path","secret",false)==true
	recall(data)
	owned[0] = stage>=2
	var bag = data.get_value("progress","owned",[])
	if bag is Array:
		for i in range(1,mini(4,bag.size())):
			owned[i] = bag[i] is bool and bag[i]
	var slots = data.get_value("progress","worn",[])
	if slots is Array and slots.size()==2:
		for i in 2:
			if slots[i] is int and slots[i]>=0 and slots[i]<4 and slots[i]/2==i:
				wear(slots[i])
	elif data.get_value("hero","equipped",false):
		wear(0)
