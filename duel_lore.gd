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
# The role of a class, its weapon and its two main blows are on its page, in
# classes/, under "duel": role, far (metres, 0 for who fights near), strength
# of the blows, soak (share of the wounds suffered), ease (energy a second),
# rhythm (seconds between two blows of the weapon) and how it is played. Each
# blow is name, symbol, colour, energy, seconds of casting, what it does, when,
# and its effects, which duel.gd reads. A class that changes body has "bodies".
enum {NAME,SYMBOL,TINT,PRICE,CAST,WHAT,WHEN,FX}
const Vocations = preload("res://vocations.gd")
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
	"Soglia":[0.,SAVE,"Bruci chi è vicino, e un colpo mortale ti lascia in piedi.","La tua vita è sotto un terzo."],
	"Schianto":[0.,HALT,"Ferisce, respinge e stordisce chi è entro 4 metri. Spezza i canti.","Canta e Interrompi non è pronto, o i nemici vicini sono due."],
	"Pece":[0.,FEED,"Esplode, stordisce per un attimo e continua a bruciare.","Non sta già bruciando, o i nemici sono vicini tra loro."],
	"Merenda":[0.,SAVE,"In 8 secondi recuperi 50 vita.","La tua vita è scesa sotto i due terzi."],
	"Marcia":[0.,HALT,"Per 8 secondi corri più veloce e subisci un terzo in meno.","Un colpo pesante sta per arrivare e non hai altro."],
	"Due vite":[0.,SAVE,"Recuperi 20 vita e per 4 secondi corri più veloce.","Sei a metà vita."],
	"Rabbia":[0.,PREPARE,"Per 8 secondi colpisci più forte, e tanto più quanto più sei ferito.","Sei ferito e lo scontro è ancora lungo."],
	"Macigno":[0.,HALT,"Un masso ferisce e stordisce per 2 secondi, fino a 14 metri. Spezza i canti.","Canta e Interrompi non è pronto, o ha tre crepe."]
}
# How each kind of art of a class (classes/base.gd) counts in the slow fight.
# "apre" opens a crack and is good while there is room for one; "colpo" opens
# one too, but only the class knows when; "ferma" breaks a chant and holds;
# "regge" and "salva" keep alive; "muove" changes place; "nutre" prepares a
# long fight; "spende" gives out what the class has gathered.
const KINDS := {"apre":[20.,FEED],"colpo":[20.,FEED],"ferma":[15.,HALT],"regge":[15.,HALT],"salva":[20.,SAVE],"muove":[15.,PREPARE],"nutre":[20.,PREPARE],"spende":[20.,PREPARE]}
# An art that comes back at once costs little, one paid with the resource of
# the class costs no energy at all.
const QUICK := 10.
# The first six classes play these with arts.gd in the journey alone. In a
# group the class plays them, and here is what kind of answer they are.
const ELDER := {"Fermezza":["regge",""],"Carica":["ferma","travolgila"],"Gelo":["ferma","fermala"],"Fuoco":["apre","dalle fuoco"],"Agguato":["muove","prendila alle spalle"],"Lame":["apre","falla sanguinare"],
	"Radici":["ferma","fermala"],"Lupo":["nutre","chiama il lupo"],"Grazia":["salva",""],"Giudizio":["ferma","giudicala"],"Sifone":["salva",""],"Ossa":["nutre","chiama un compagno"]}
# The two spells of the masters: the next codes after KEY_9, keys 0 and ' on
# the keyboard (world.gd).
const NEW0 := KEY_5+5
const NEW1 := KEY_5+6
const CRAFTS := [KEY_5,KEY_6,KEY_7,KEY_8,KEY_9,NEW0,NEW1]
const KEYS := {
	KEY_V:["Interrompi","Spezza un canto e lascia il nemico fermo. Se nessuno canta diventa Isola: toglie dallo scontro per 10 secondi uno di quelli che non stai colpendo. Se lo ferisci, torna.","Una barra diventa d’oro, oppure i nemici sono più di uno."],
	KEY_L:["Schiva","Ti porta fuori in un attimo.","La terra brucia sotto di te e a piedi non fai in tempo."],
	KEY_H:["Tonico","Ti restituisce vita. Ne hai tre.","La tua vita è scesa sotto metà."]
}
# Abilities presented before each fight.
const STEPS := [[KEY_J,KEY_K],[KEY_V,KEY_L],[KEY_5,KEY_H],[KEY_6,KEY_7]]
const TITLES := ["APRIRE E FAR ESPLODERE","FERMARE E SPOSTARSI","IL TUO MESTIERE","TUTTO INSIEME"]

static func page(g) -> Dictionary:
	return g.path.page()

# The way of fighting of this moment: a class may have more than one body.
static func stance(g) -> Dictionary:
	var p := page(g)
	var i: int = g.craft.c.trade.stance(g.craft.c) if p.has("bodies") and g.craft.active else 0
	return p.bodies[i-1] if i else p.duel

# The rules own the art behind this key, and not the table above.
static func own(g,key: int) -> bool:
	return g.craft.owns(key-KEY_5)

# Kind of an art of a class, and why to press it now in a few words.
static func kind(p: Dictionary) -> Array:
	return [p.kind,p.why] if p.kind else ELDER[p.cap]

# What an art of a class costs, and how urgent it is.
static func fee(p: Dictionary) -> Array:
	var row: Array = KINDS[kind(p)[0]]
	return [0. if p.cost>0. else (QUICK if p.wait<=4. else row[0]),row[1]]

# energy, urgency, what it does, when. Empty for a key with nothing behind it.
static func art(g,key: int) -> Array:
	var spec: Array = g.arts.spec(g,key-KEY_5)
	if spec.is_empty():
		return []
	if not own(g,key):
		if spec.size()>7:
			# This class has it in another form: its own words.
			return [ARTS[spec[0]][0],ARTS[spec[0]][1],spec[6],spec[7]]
		return ARTS[spec[0]]
	var p: Dictionary = g.craft.page(key-KEY_5)
	return fee(p)+[p.text,p.when]

static func healer(g) -> bool:
	return page(g).duel.role=="Healer"

# The healer learns to heal early, because the squire needs it.
static func steps(g) -> Array:
	return [[KEY_J,KEY_K],[KEY_5,KEY_V],[KEY_L,KEY_H],[KEY_6,KEY_7]] if healer(g) else STEPS

static func heading(g,step: int) -> String:
	return ["","CURARE E INTERROMPERE","SPOSTARSI E RESISTERE",""][step] if healer(g) and step in [1,2] else TITLES[step]

static func weapon(g) -> String:
	return "sword" if g.path.job<0 else stance(g).weapon

static func main_(g,key: int) -> Array:
	if g.duel.tactical and g.duel.rowed(g,key):
		var r: Array = g.duel.row(g,key)
		var K = g.duel.Kits
		return [r[K.NAME],r[K.ICON],r[K.TINT],r[K.PRICE],r[K.CAST],r[K.WHAT],r[K.WHY],{}]
	return stance(g).open if key==KEY_J else stance(g).burst

# What a class is, over the first page that teaches it.
static func intro(g) -> String:
	return "%s • %s\n%s"%[g.path.trade(),stance(g).role,stance(g).how]

static func title(g,key: int) -> String:
	if g.duel.tactical and key in g.duel.BAR:
		return g.duel.row(g,key)[g.duel.Kits.NAME]
	if key in [KEY_J,KEY_K]:
		return main_(g,key)[0]
	return KEYS[key][0] if KEYS.has(key) else g.arts.spec(g,key-KEY_5)[1]

# The name an ability is taught by: a class that changes body learns it once.
static func shown(g,key: int) -> String:
	return page(g).duel.open[NAME] if key==KEY_J else (page(g).duel.burst[NAME] if key==KEY_K else title(g,key))

static func what(g,key: int) -> String:
	if g.duel.tactical and g.duel.words(g,key):
		return g.duel.words(g,key)[0]
	if key in [KEY_J,KEY_K]:
		return main_(g,key)[5]
	return KEYS[key][1] if KEYS.has(key) else art(g,key)[2]

static func when(g,key: int) -> String:
	if g.duel.tactical and g.duel.words(g,key):
		return g.duel.words(g,key)[1]
	if key in [KEY_J,KEY_K]:
		return main_(g,key)[6]
	return KEYS[key][2] if KEYS.has(key) else art(g,key)[3]

static func price(g,key: int) -> float:
	if g.duel.tactical:
		return g.duel.bill(g,key)
	if key in [KEY_J,KEY_K]:
		return eased(g,main_(g,key)[3],"open" if key==KEY_J else "burst")
	if not key in CRAFTS:
		return 0.
	var row := art(g,key)
	if not row:
		return 0.
	return row[0] if key==KEY_7 else eased(g,row[0],g.craft.Talents.SLOTS[g.craft.PLACE[key-KEY_5]])

# A price after what the talents take off it: never under half.
static func eased(g,full: float,slot: String) -> float:
	return maxf(full*.5,full-g.craft.book.cheaper(slot)) if g.craft.active and g.craft.get("book") and full>0. else full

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
	if g.duel.tactical and key in g.duel.BAR:
		return g.duel.waits(g,key)
	match key:
		KEY_K: return g.echo if g.echo>0. or g.echo_available() else 99.
		KEY_V: return g.parry_wait if g.duel.singer(g) else (0. if g.duel.Tactics.spare(g) else g.parry_wait)
		KEY_L: return g.dash
		KEY_H: return g.satchel.wait if g.satchel.tonics>0 else 99.
		KEY_J: return 0.
	return g.arts.wait(g,key-KEY_5)

# Why this is the moment for an ability, or nothing when it is not.
static func moment(g,key: int) -> String:
	if g.duel.tactical:
		return g.duel.moment(g,key)
	var d = g.duel
	var f = g.battle_bar.current()
	if not f or not d.fighting:
		return ""
	var gap: float = f.actor.position.distance_to(g.hero.position)
	var close: bool = gap<=d.reach(g,f)
	var share: float = float(g.remaining[f.key])/g.encounter.full(g,f)
	match key:
		KEY_V:
			if d.singer(g):
				return "sta cantando" if g.parry_wait<=0. else ""
			var other = d.Tactics.spare(g)
			return "isola "+other.title if other and d.silence>=d.Tactics.LATE else ""
		KEY_L:
			return "via dalla terra che brucia" if threat(g,1.) else ""
		KEY_H:
			return "sei sotto metà vita" if g.health<50 else ""
		KEY_K:
			if gap>d.burst_reach(g) or main_(g,key)[CAST]>0. and threat(g,1.6):
				return ""
			if f.cracks>=3:
				return "tre crepe e nemico fermo" if f.root>.15 else "tre crepe aperte"
			if main_(g,key)[FX].has("execute") and f.cracks==2 and share<.33:
				return "è quasi morto"
			return "basta per finirlo" if f.cracks>0 and d.life(g,f)<d.BURST[f.cracks] else ""
		KEY_J:
			if not close or main_(g,key)[CAST]>0. and threat(g,1.6):
				return ""
			if g.riposte>0.:
				return "la Risposta è pronta"
			if f.cracks<3:
				return "apri la crepa %d di 3"%(f.cracks+1)
			return "è fermo, fa più male" if f.root>.3 else ""
	if own(g,key):
		return craft_moment(g,key,f,gap)
	var id: String = g.arts.spec(g,key-KEY_5)[0]
	var sings = d.singer(g)
	# A chant that nothing else can break any more.
	var loose: bool = sings!=null and g.parry_wait>0.
	var ripe: bool = f.cracks>=3 and rest(g,KEY_K)<1.6 and f.root<=.3
	match id:
		"Fermezza":
			# It holds for a little longer than this: raised as soon as it can cover the blow.
			return "regge il colpo che arriva" if loose and sings.bites() and sings.wind<1.4 or threat(g,1.6) else ""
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
		"Schianto":
			return ("spezza il canto" if loose and gap<=4. else ("stordiscili tutti" if crowd(g,4.)>1 else ""))
		"Macigno":
			if gap>14.:
				return ""
			return "spezza il canto" if loose else ("fermalo, poi "+title(g,KEY_K) if ripe else "")
		"Pece":
			return "dagli fuoco" if not bleeding(g,f) and gap<=14. and share>.3 else ""
		"Merenda":
			return "sei ferito" if g.health<=66 else ""
		"Due vite":
			return "sei a metà vita" if g.health<=50 else ""
		"Rabbia":
			return "la rabbia ti rende più forte" if g.health<=75 and share>.4 and close else ""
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
				return mate.name_+" è ferito"
			return "sei ferito" if g.health<=66 else ""
		"Sifone":
			return "sei ferito e lui è aperto" if g.health<=75 and f.cracks>=2 and gap<=10. else ""
		"Fiato":
			return "sei a metà vita" if g.health<=50 else ""
		"Soglia":
			return "sei in pericolo" if g.health<=33 else ""
		"Luna","Pietra","Marcia":
			return "regge il colpo che arriva" if loose and sings.bites() and sings.wind<1.4 or threat(g,1.2) and g.dash>0. else ""
	return ""

# The same for the arts whose rules are in the class itself, which knows better
# than anybody when to use them. The kind adds what every fighter can see.
static func craft_moment(g,key: int,f,gap: float) -> String:
	var c = g.craft.c
	var slot: int = g.craft.PLACE[key-KEY_5]
	var p: Dictionary = c.plan(slot)
	if not c.ready(slot):
		return ""
	var why: String = kind(p)[1]
	var span: float = p.reach if p.reach>0. else p.span
	var here := span<=0. or gap<=span
	var sings = g.duel.singer(g)
	var loose: bool = sings!=null and g.parry_wait>0.
	match kind(p)[0]:
		"apre":
			return why if here and f.cracks<3 else ""
		"ferma":
			if here and loose:
				return "spezza il canto"
			if here and f.cracks>=3 and rest(g,KEY_K)<1.6 and f.root<=.3:
				return "fermalo, poi "+title(g,KEY_K)
		"regge":
			if threat(g,1.4) or loose and sings.bites() and sings.wind<1.4:
				return "regge il colpo che arriva"
			return ""
		"salva":
			var mate = g.duel.mate
			if mate and mate.up() and mate.life<=66.:
				return mate.name_+" è ferito"
			return "sei ferito" if g.health<=66 else ""
		"muove":
			if p.reach>0. and gap>5. and gap<=p.reach:
				return "raggiungilo"
	if slot>=c.NEW0:
		# Learnt from a master: the class does not count on it.
		return why if here and (kind(p)[0]!="colpo" or f.cracks<3) and g.duel.energy>=45. else ""
	return why if c.advise()==slot and (p.reach<=0. or gap<=p.reach) else ""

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
	if g.duel.tactical:
		return g.duel.advise(g)
	var d = g.duel
	if d.hushed(g):
		return [0,"Non rispondere: resta fermo finché chiama"]
	var order: String = g.raid.order(g)
	if not order:
		order = g.viva.order(g)
	if not order:
		order = g.vite.order(g)
	if order:
		return [0,order]
	var best := 0
	var why := ""
	var rank := 99
	for key in KEYS.keys()+[KEY_J,KEY_K]+CRAFTS:
		if key in CRAFTS and art(g,key).is_empty():
			continue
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
			if not own(g,key) and art(g,key)[1] in [PREPARE,HALT] and d.known(g,key) and rest(g,key)<=0. and rest(g,KEY_K)<1. and moment(g,key).begins_with("fermalo, poi") and not d.afford(key):
				return [0,"Conserva energia: %s, poi %s"%[title(g,key),title(g,KEY_K)]]
		if best!=KEY_K and rest(g,KEY_K)<4. and d.energy<70.:
			return [0,"Conserva energia per "+title(g,KEY_K)]
	return [best,why]
