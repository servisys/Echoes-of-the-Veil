extends RefCounted

const ORIGINS = ["Umano","Elfo crepuscolare","Nano","Ferino","Morvano"]
const CLASSES = ["Guerriero","Mago","Ladro","Custode","Chierico","Negromante"]
const CURSES = ["Mortale","Vampiro","Licantropo"]
const HYBRIDS = ["Cavaliere della Morte","Lama Arcana","Predatore del Velo","Druido della Putrefazione","Pastore delle Anime","Emomante"]
const SECRETS = ["Cavaliere Runico","Teurgo","Ombra del lago","Astromante","Cantore del Velo","Signore delle Ossa"]
const COSTS = ["Schivata perfetta azzera Eco • Schiva +0,25 s","Eco cura 24 • Potenza Eco −18","Eco −1,5 s • Potenza Eco −18","Eco +28 • Raggio Eco −3 m","Colpo ricarica Eco di 0,5 s • Colpo −6","Eco blocca per 2 s • Costa 6 vita"]
const GIFTS = ["Colpo +8","Eco +18","Schivata rapida","Eco estesa","Eco curativa","Cura a ogni vittoria"]
const ROOTS = ["Cura +5 a ogni vittoria","Eco estesa","Danni subiti −4","Schivata rapida","Eco +6"]
const PRICES = ["Nessuna maledizione","Colpo cura 4, danni subiti +6","Colpo +12, Eco più lenta"]
const ARTS = ["Guardia dopo Eco","Colpo vicino più forte","Eco ricarica lo scatto","Eco immobilizza","Eco cura alla sconfitta di un nemico","Eco spende vita per potenza"]
const ITEMS = [
	["Sigillo di bronzo","Colpo +12","Sconfiggi i tre custodi della campana."],
	["Sigillo lunare","Eco immobilizza per un secondo.","Cerca a est dell’abbazia oltre il Velo."],
	["Mantello di cenere","Riduce i danni di 4.","Esplora la sponda ovest a nord del ponte."],
	["Mantello di marea","Schiva riduce la ricarica di Eco.","Torna alle colonne orientali dopo il guado."]
]
const TALENTS = ["Vigore   +3 al colpo","Risonanza   +5 a Eco","Sollievo   +5 vita per vittoria"]
# 0 locked, 1 discovered, 2 offensive branch, 3 utility branch.
const MASTERIES = [
	["Spaccaterra • Crepe +24 danni","Baluardo • Eco concede 0,8 s di guardia"],
	["Supernova • Eco +15","Flusso • Eco si ricarica 0,7 s prima"],
	["Agguato • Risposta +28","Passo lieve • Schiva si ricarica 0,18 s prima"],
	["Rovo • Colpo +6","Corteccia • Danni subiti −3"],
	["Giudizio • Eco +14","Grazia • Eco cura 10 vita in più"],
	["Raccolto • Colpo +7","Ossario • Ogni vittoria cura 12 vita in più"]
]
var mastery := 0
var origin := 0
var job := 0
var weapon := 0
var ring := -1
var ring2 := -1
var curse := 0
# Curses whose rite has been completed.
var known := [true,false,false]
var renown := 0
var hybrid := false
# The master on the island has passed the trade on.
var taught := false
var verses := 0
var secret := false
var owned := [false,false,false,false]
var worn := [-1,-1]
var ranks := [0,0,0]

# Permanent fame is the XP ledger, including rewards in pre-level saves.
const THRESHOLDS := [0,100,250,500,850,1300,1900]
const BRANCHES := ["Lama","Velo","Guardia"]
const NODES := [
	["Affondo\nColpo +3","Fendente\nCrepe +12 danni","Duello\nRisposta +20"],
	["Impulso\nEco +6","Onde\nRaggio Eco +1 m","Riflusso\nEco torna 0,5 s prima"],
	["Respiro\nVittoria +6 vita","Sentinella\nInterrompi torna 1 s prima","Prontezza\nAbilità tornano 3 s prima"]
]
var branches := [0,0,0]

func xp() -> int:
	return mini(renown,38)*50

func level() -> int:
	return THRESHOLDS.bsearch(xp(),false)

func available() -> int:
	return level()-1-branches[0]-branches[1]-branches[2]

func progress() -> String:
	var lv := level()
	if lv==THRESHOLDS.size():
		return "Liv. %d  •  MAX"%lv
	return "Liv. %d  •  %d / %d PE"%[lv,xp()-THRESHOLDS[lv-1],THRESHOLDS[lv]-THRESHOLDS[lv-1]]

func learn(branch: int,tier: int) -> bool:
	if branch not in range(3) or tier not in range(3) or branches[branch]!=tier or available()<=0:
		return false
	branches[branch] += 1
	return true

func title():
	if secret:
		return SECRETS[job]
	return HYBRIDS[job] if hybrid else CLASSES[job]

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
	base += (6 if branches[1] else 0) if special else (3 if branches[0] else 0)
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
		return base+(6 if origin==4 else 0)+(10 if hybrid else 0)+ranks[1]*5
	return base+(12 if worn[0]==0 else 0)+(12 if curse==2 else 0)-(6 if hybrid else 0)+ranks[0]*3

func points() -> int:
	return mini(6,renown/3)-ranks[0]-ranks[1]-ranks[2]

func train(index: int):
	if index>=0 and index<3 and ranks[index]<3 and points()>0:
		ranks[index] += 1

func wear(item: int):
	if item>=0 and item<4 and owned[item]:
		var slot := item/2
		worn[slot] = -1 if worn[slot]==item else item

func store(data: ConfigFile):
	for key in ["origin","job","curse","renown","hybrid","taught","verses","secret"]:
		data.set_value("path",key,get(key))
	data.set_value("path","known",known)
	for key in ["owned","worn","ranks","branches"]:
		data.set_value("progress",key,get(key))
	data.set_value("hero","equipped",worn[0]==0)

func restore(data: ConfigFile,stage: int):
	origin = clampi(data.get_value("path","origin",0),0,4)
	job = clampi(data.get_value("path","job",0),0,5)
	curse = clampi(data.get_value("path","curse",0),0,2)
	var rites = data.get_value("path","known",[])
	if rites is Array and rites.size()==3:
		for i in [1,2]:
			known[i] = rites[i]==true
	known[curse] = true
	renown = maxi(0,data.get_value("path","renown",0))
	branches = [0,0,0]
	var learned = data.get_value("progress","branches",[])
	if learned is Array and learned.size()==3:
		for i in 3:
			if learned[i] is int:
				branches[i] = clampi(learned[i],0,mini(3,available()))
	hybrid = renown>=3 and data.get_value("path","hybrid",false)==true
	# Whoever learned the path before the island existed keeps it.
	taught = hybrid or data.get_value("path","taught",false)==true
	var memory = data.get_value("path","verses",0)
	verses = memory if memory is int and memory in range(5) and stage>0 else 0
	secret = verses==4 and stage>=3 and renown>=3 and not hybrid and data.get_value("path","secret",false)==true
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
	var talents = data.get_value("progress","ranks",[])
	if talents is Array:
		for i in mini(3,talents.size()):
			if talents[i] is int:
				ranks[i] = clampi(talents[i],0,mini(3,points()))
