extends RefCounted

# What each ability of the slow fight is for: what it does, when it is worth
# its energy, and how to see on the field that the moment has come. The page
# that teaches an ability, the sentence over the bars and the count of the good
# choices all read from here, so they can never disagree.
#
# One rule holds them together, whatever the class calls its two main blows.
# The first opens cracks, three cracks make the second great, and an enemy who
# stands still suffers half as much again. The role changes how one gets there:
# the tank stands and takes it, the thief stays close, the warden shoots while
# walking, and who casts has to stand still until the spell is ready.
enum {NEED,HALT,LEAVE,SAVE,PREPARE,BURST,FEED,OPEN_}
# name of the role, whether it fights from afar, how far, strength of its
# blows, share of the wounds it suffers, energy a second, how it is played
const ROLES := [
	["Tank",false,0.,.9,.75,9.,"Combatti addosso al nemico e reggi più di tutti: ogni ferita che subisci ti dà energia."],
	["Caster",true,14.,1.,1.,8.,"Colpisci da lontano, ma il Dardo si lancia da fermo: se cammini si interrompe. Scegli quando fermarti."],
	["Melee",false,0.,1.1,1.,9.5,"Combatti addosso al nemico, veloce e fragile. Rendi al massimo quando lui è fermo."],
	["Ranged",true,14.,.92,1.,8.,"Colpisci da lontano anche mentre cammini. Più sei distante, più fai male."],
	["Healer",true,12.,.75,.9,8.5,"Con te combatte Oreste, lo scudiero. Lui tiene i nemici su di sé, tu lo tieni in vita. Se cade, vengono da te."],
	["Caster",true,13.,1.,1.,8.,"Maledici il nemico anche in cammino, e lasci che marcisca. Poi ti fermi a mietere."]
]
# The two main blows of each class: name, symbol, colour, energy, seconds of
# casting, what it does, when.
const MAIN := [
	[["Scudata","shield","eb984b",25.,0.,"Apre una crepa nel nemico, fino a tre. Costa poco, e le ferite ti ridanno energia.","Ha meno di tre crepe. Le vedi sotto il suo nome."],
	 ["Terremoto","hammer","ff8a5a",40.,0.,"Fa esplodere le crepe di chi ti sta intorno. Ogni crepa ti dà uno scudo che assorbe 6 danni.","Le tre crepe sono accese."]],
	[["Dardo","creation","9fb6ff",30.,1.3,"Si lancia da fermo in poco più di un secondo. Fa molto male e apre una crepa, fino a tre.","Ha meno di tre crepe e la terra sotto di te è sicura."],
	 ["Nova","flare","50d2ef",40.,0.,"Fa esplodere le crepe da lontano, e investe chi è vicino al bersaglio.","Le tre crepe sono accese. È immediata: puoi usarla anche in corsa."]],
	[["Stoccata","fencing","d5c2ff",25.,0.,"Apre una crepa nel nemico, fino a tre. Se è fermo ne apre due.","Ha meno di tre crepe. Le vedi sotto il suo nome."],
	 ["Esecuzione","skull","ff6f8a",40.,0.,"Fa esplodere le crepe. Su chi ha meno di un terzo di vita vale molto di più.","Le tre crepe sono accese, oppure sono due e lui è quasi morto."]],
	[["Spina","leaf","9be8b0",28.,0.,"Una spina scagliata da lontano, anche in cammino. Apre una crepa, e oltre 7 metri fa più male.","Ha meno di tre crepe. Meglio se resti distante."],
	 ["Rovo","flower","ffb0c8",40.,0.,"Fa esplodere le crepe da lontano. Ogni crepa ti restituisce 8 energia.","Le tre crepe sono accese."]],
	[["Raggio","star-four-points","ffe08a",30.,1.1,"Si lancia da fermo in un secondo. Apre una crepa, fino a tre, e ridà 3 vita a Oreste.","Ha meno di tre crepe e la terra sotto di te è sicura."],
	 ["Alba","candelabra","ffd45a",40.,0.,"Fa esplodere le crepe da lontano. Ogni crepa ridà 7 vita a te e a Oreste.","Le tre crepe sono accese."]],
	[["Maledizione","pentagram","cf92ff",30.,0.,"Apre una crepa, fino a tre, e il nemico marcisce per 6 secondi. Si lancia anche in cammino.","Ha meno di tre crepe. Le vedi sotto il suo nome."],
	 ["Mietitura","coffin","8fffc0",40.,1.,"Si lancia da fermo in un secondo. Fa esplodere le crepe, e ogni crepa ti dà 4 vita.","Le tre crepe sono accese e la terra sotto di te è sicura."]]
]
# energy, urgency, what it does, when
const ARTS := {
	"Fermezza":[15.,HALT,"Un colpo pesante o un canto si infrange su di te: recuperi 35 energia e la Risposta è pronta.","La barra del nemico è quasi piena e non puoi spostarti."],
	"Carica":[20.,HALT,"Gli piombi addosso, spezzi il canto e lo lasci fermo.","Canta e Interrompi non è pronto, oppure è lontano."],
	"Gelo":[10.,PREPARE,"Il nemico resta fermo per 3 secondi.","Ha tre crepe e Nova è pronta: prima Gelo, poi Nova."],
	"Fuoco":[25.,FEED,"Brucia per alcuni secondi e apre una crepa, anche da lontano.","Non sta già bruciando e ha meno di tre crepe."],
	"Agguato":[15.,PREPARE,"Sei alle sue spalle: la prossima Stoccata è una Risposta e apre due crepe.","Ha una crepa o nessuna, oppure la terra brucia sotto di te."],
	"Lame":[25.,FEED,"Chi è colpito sanguina e si apre di una crepa.","Hai davanti due nemici, o uno che non sanguina."],
	"Radici":[10.,PREPARE,"Chi è vicino resta fermo per 3 secondi.","Ha tre crepe e Rovo è pronto: prima Radici, poi Rovo."],
	"Lupo":[30.,FEED,"Un lupo combatte con te per 14 secondi.","All’inizio di uno scontro lungo."],
	"Grazia":[25.,SAVE,"Ridà 35 vita a chi sta peggio, tu o Oreste. Torna pronta in 5 secondi.","Uno dei due è sceso sotto i due terzi."],
	"Giudizio":[25.,HALT,"Una colonna di luce spezza il canto e lascia il nemico fermo.","Canta e Interrompi non è pronto, o ha tre crepe e Alba è pronta."],
	"Sifone":[20.,SAVE,"Gli togli vita: 20 per te, più 8 per ogni crepa.","Sei ferito e lui ha due o tre crepe."],
	"Ossa":[30.,FEED,"Un morto combatte per te 14 secondi e ti cura.","All’inizio di uno scontro lungo."],
	"Fiato":[0.,SAVE,"Recuperi 30 vita, e tutto torna subito pronto.","Sei a metà vita, con le altre abilità già spese."],
	"Luna":[0.,HALT,"Per 3 secondi nessun colpo ti tocca.","Un colpo pesante sta per arrivare e non hai altro."],
	"Pietra":[0.,HALT,"Per 7 secondi subisci meno della metà.","Un colpo pesante sta per arrivare e non hai altro."],
	"Ululato":[0.,HALT,"Spezza i canti e ferma tutti i nemici vicini.","Canta e Interrompi non è pronto, o i nemici sono due."],
	"Soglia":[0.,SAVE,"Bruci chi è vicino, e un colpo mortale ti lascia in piedi.","La tua vita è sotto un terzo."]
}
# The weapon in the hand of each class, which every one of them can swing.
const WEAPONS := ["sword","gesture-tap","knife","axe","hammer","skull"]
const KEYS := {
	KEY_V:["Interrompi","Spezza un canto e lascia il nemico fermo: ogni colpo gli fa metà danno in più.","La sua barra diventa d’oro."],
	KEY_L:["Schiva","Ti porta fuori in un attimo.","La terra brucia sotto di te e a piedi non fai in tempo."],
	KEY_H:["Tonico","Ti restituisce vita. Ne hai tre.","La tua vita è scesa sotto metà."]
}
# Abilities presented before each fight.
const STEPS := [[KEY_J,KEY_K],[KEY_V,KEY_L],[KEY_5,KEY_H],[KEY_6,KEY_7]]
const TITLES := ["APRIRE E FAR ESPLODERE","FERMARE E SPOSTARSI","IL TUO MESTIERE","TUTTO INSIEME"]

static func art(g,key: int) -> Array:
	return ARTS[g.arts.spec(g,key-KEY_5)[0]]

# The healer learns to heal early, because the squire needs it.
static func steps(g) -> Array:
	return [[KEY_J,KEY_K],[KEY_5,KEY_V],[KEY_L,KEY_H],[KEY_6,KEY_7]] if g.path.job==4 else STEPS

static func heading(g,step: int) -> String:
	return ["","CURARE E INTERROMPERE","SPOSTARSI E RESISTERE",""][step] if g.path.job==4 and step in [1,2] else TITLES[step]

static func role(g) -> Array:
	return ROLES[g.path.job]

static func weapon(g) -> String:
	return "sword" if g.path.job<0 else WEAPONS[g.path.job]

static func main_(g,key: int) -> Array:
	return MAIN[g.path.job][0 if key==KEY_J else 1]

static func title(g,key: int) -> String:
	if key in [KEY_J,KEY_K]:
		return main_(g,key)[0]
	return KEYS[key][0] if KEYS.has(key) else g.arts.spec(g,key-KEY_5)[1]

static func what(g,key: int) -> String:
	if key in [KEY_J,KEY_K]:
		return main_(g,key)[5]
	return KEYS[key][1] if KEYS.has(key) else art(g,key)[2]

static func when(g,key: int) -> String:
	if key in [KEY_J,KEY_K]:
		return main_(g,key)[6]
	return KEYS[key][2] if KEYS.has(key) else art(g,key)[3]

static func price(g,key: int) -> float:
	if key in [KEY_J,KEY_K]:
		return main_(g,key)[3]
	return art(g,key)[0] if key in [KEY_5,KEY_6,KEY_7] else 0.

static func urgency(g,key: int) -> int:
	match key:
		KEY_V: return NEED
		KEY_L: return LEAVE
		KEY_H: return SAVE
		KEY_K: return BURST
		KEY_J: return OPEN_
	return art(g,key)[1]

# Seconds before an ability can be used again.
static func rest(g,key: int) -> float:
	match key:
		KEY_K: return g.echo if g.echo>0. or g.echo_available() else 99.
		KEY_V: return g.parry_wait
		KEY_L: return g.dash
		KEY_H: return g.satchel.wait if g.satchel.tonics>0 else 99.
		KEY_J: return 0.
	return g.arts.wait(g,key-KEY_5)

# Why this is the moment for an ability, or nothing when it is not.
static func moment(g,key: int) -> String:
	var d = g.duel
	var f = g.battle_bar.current()
	if not f or not d.fighting:
		return ""
	var gap: float = f.actor.position.distance_to(g.hero.position)
	var close: bool = gap<=d.reach(g,f)
	var share: float = float(g.remaining[f.key])/g.encounter.full(g,f)
	match key:
		KEY_V:
			return "sta cantando" if d.singer(g) else ""
		KEY_L:
			return "via dalla terra che brucia" if threat(g,1.) else ""
		KEY_H:
			return "sei sotto metà vita" if g.health<50 else ""
		KEY_K:
			if gap>d.burst_reach(g) or main_(g,key)[4]>0. and threat(g,1.6):
				return ""
			if f.cracks>=3:
				return "tre crepe e nemico fermo" if f.root>.15 else "tre crepe aperte"
			if g.path.job==2 and f.cracks==2 and share<.33:
				return "è quasi morto"
			return "basta per finirlo" if f.cracks>0 and d.life(g,f)<d.BURST[f.cracks] else ""
		KEY_J:
			if not close or main_(g,key)[4]>0. and threat(g,1.6):
				return ""
			if g.riposte>0.:
				return "la Risposta è pronta"
			if f.cracks<3:
				return "apri la crepa %d di 3"%(f.cracks+1)
			return "è fermo, fa più male" if f.root>.3 else ""
	var id: String = g.arts.spec(g,key-KEY_5)[0]
	var sings = d.singer(g)
	# A chant that nothing else can break any more.
	var loose: bool = sings!=null and g.parry_wait>0.
	var ripe: bool = f.cracks>=3 and rest(g,KEY_K)<1.6 and f.root<=.3
	match id:
		"Fermezza":
			return "regge il colpo che arriva" if loose and sings.bites() and sings.wind<1.4 or threat(g,1.4) else ""
		"Carica":
			if loose:
				return "spezza il canto"
			return "raggiungilo" if gap>5. and gap<=12. else ""
		"Gelo","Radici":
			return "fermalo, poi "+title(g,KEY_K) if ripe and gap<=(12. if id=="Gelo" else 6.) else ""
		"Giudizio":
			if loose:
				return "spezza il canto"
			return "fermalo, poi "+title(g,KEY_K) if ripe else ""
		"Ululato":
			return "spezza il canto" if loose else ("fermali tutti" if crowd(g,8.)>1 else "")
		"Fuoco":
			return "dagli fuoco" if f.cracks<3 and not bleeding(g,f) and gap<=18. else ""
		"Lame":
			if gap>9.:
				return ""
			return "colpiscili tutti" if crowd(g,9.)>1 else ("fallo sanguinare" if f.cracks<3 and not bleeding(g,f) else "")
		"Agguato":
			if threat(g,1.4):
				return "via dalla terra che brucia"
			return "due crepe in un colpo" if f.cracks<2 and g.riposte<=0. and gap<=10. else ""
		"Lupo","Ossa":
			return "chiama un compagno" if g.arts.ally.is_empty() and share>.45 else ""
		"Grazia":
			var mate = d.mate
			if mate and mate.up() and mate.life<=66. and mate.life<=g.health:
				return mate.NAME+" è ferito"
			return "sei ferito" if g.health<=66 else ""
		"Sifone":
			return "sei ferito e lui è aperto" if g.health<=75 and f.cracks>=2 and gap<=10. else ""
		"Fiato":
			return "sei a metà vita" if g.health<=50 else ""
		"Soglia":
			return "sei in pericolo" if g.health<=33 else ""
		"Luna","Pietra":
			return "regge il colpo che arriva" if loose and sings.bites() and sings.wind<1.4 or threat(g,1.2) and g.dash>0. else ""
	return ""

# A blow about to fall where the hero stands.
static func threat(g,seconds: float) -> bool:
	for foe in g.foes.values():
		if foe.wind>0. and g.duel.left(foe)<seconds and foe.contains(g.hero.position):
			return true
	return false

static func crowd(g,reach: float) -> int:
	var count := 0
	for foe in g.foes.values():
		if g.duel.engaged(g,foe) and g.near(foe.actor.position,reach):
			count += 1
	return count

static func bleeding(g,f) -> bool:
	for wound in g.arts.wounds:
		if wound.key==f.key:
			return true
	return false

# The one thing to do now: key, reason. Key 0 is a reason to wait.
static func advise(g) -> Array:
	var d = g.duel
	if d.hushed(g):
		return [0,"Non rispondere: resta fermo finché chiama"]
	var best := 0
	var why := ""
	var rank := 99
	for key in KEYS.keys()+[KEY_J,KEY_K,KEY_5,KEY_6,KEY_7]:
		if not d.known(g,key) or rest(g,key)>0. or not d.afford(key):
			continue
		var level := urgency(g,key)
		if level>=rank:
			continue
		var reason := moment(g,key)
		if reason:
			best = key
			why = reason
			rank = level
	var f = g.battle_bar.current()
	if rank>=BURST and f and f.cracks>=3 and d.fighting:
		# Three cracks are worth a short wait.
		for key in [KEY_5,KEY_6]:
			if art(g,key)[1] in [PREPARE,HALT] and d.known(g,key) and rest(g,key)<=0. and rest(g,KEY_K)<1. and moment(g,key).begins_with("fermalo, poi") and not d.afford(key):
				return [0,"Conserva energia: %s, poi %s"%[title(g,key),title(g,KEY_K)]]
		if best!=KEY_K and rest(g,KEY_K)<4. and d.energy<70.:
			return [0,"Conserva energia per "+title(g,KEY_K)]
	return [best,why]
