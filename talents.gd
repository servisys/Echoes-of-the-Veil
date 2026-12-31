extends "res://classes/base.gd"

# The trade of a class beyond its arts: its three trees of talents, the
# privileges of its levels and the two spells its masters teach. All of them
# are lists of effects written in trades/<class>.gd, so what a talent says on
# its page and what it does in a fight come from the same line and can never
# disagree. This object is one more rule beside the class (craft.gd); what
# multiplies a wound is asked for by dice.gd, the only door to world.gd.
#
# Effects that hold always, "v" for each point:
#   ["dmg",what,v]     open burst auto arts blows spells art0 art1 path new0 new1 company
#   ["school",tag,v]   ["vs",state of the enemy,v]   ["when",state of the hero,v]
#   ["soak",v] ["guard",state,v]   ["care",v] ["wait",slot,s] ["price",slot,n]
#   ["pool",n] ["gain",v] ["crit",v] ["critdmg",v] ["hit",n] ["ac",n]
#   ["save",ability,n] ["company",hp|power|left,v] ["zone",v] ["dot",v]
#   ["swift",v] ["energy",n] ["hold",v] ["evade"] ["halve",s] ["again",s]
# and those that answer to a moment, with the seconds before they can again:
#   ["on",moment,seconds,what,v,more...]
# Shares are written in hundredths, as they are read.
const Vocations = preload("res://vocations.gd")
const Auras = preload("res://auras.gd")
const Spells = preload("res://spells.gd")
const TRADES := {
	"guerriero":preload("res://trades/guerriero.gd"),"mago":preload("res://trades/mago.gd"),"ladro":preload("res://trades/ladro.gd"),
	"ranger":preload("res://trades/ranger.gd"),"chierico":preload("res://trades/chierico.gd"),"negromante":preload("res://trades/negromante.gd"),
	"barbaro":preload("res://trades/barbaro.gd"),"paladino":preload("res://trades/paladino.gd"),"monaco":preload("res://trades/monaco.gd"),
	"stregone":preload("res://trades/stregone.gd"),"warlock":preload("res://trades/warlock.gd"),"druido":preload("res://trades/druido.gd"),"bardo":preload("res://trades/bardo.gd"),
	"emomante":preload("res://trades/emomante.gd"),"tessitore":preload("res://trades/tessitore.gd"),"branco":preload("res://trades/branco.gd"),
	"onironauta":preload("res://trades/onironauta.gd"),"burattinaio":preload("res://trades/burattinaio.gd"),"forgiatore":preload("res://trades/forgiatore.gd"),
	"architetto":preload("res://trades/architetto.gd"),"cartografo":preload("res://trades/cartografo.gd")}
# Points to have spent in a tree before a talent opens, by its place, and how
# many points each takes. Two stand side by side, so there is always a choice.
const NEED := [0,0,3,3,7,9,9,15]
const RANKS := [3,3,3,3,1,3,3,1]
const TREE := 20
# The six kinds of blow a master makes better, and the level each rank asks.
const SKILLS := ["open","burst","art0","art1","path","new0","new1"]
const GRADES := [1,6,12,20,28,36]
const GRADE := .07
# Levels of the privileges of a class and of its two new spells.
const DEEDS := [1,9,17,25,33]
const SPELLS := [10,18]
# At which level come the twelve steps of craft.gd (Vocations.growth).
const STEPS := [1,2,3,4,5,6,7,8,11,12,14,15]
const SLOTS := ["art0","art1","path","rise","new0","new1"]
# Nobody goes beyond these, whatever they mix.
const MOST := .9
const LEAST := .7
const WEAK := .35
var g
var path
var trade_
# Totals of the effects that hold always, and the others one by one.
var sum := {}
var vs := []
var whens := []
var guards := []
var moments := []
var rests := {}
var clock := 0.
var fought := false
var full := false
var low := false
var broken := 0
var signature := []

static func step(level: int) -> int:
	return STEPS.bsearch(level,false)

# The highest rank of a blow or art that a level allows, 0 for none.
static func highest(slot: String,level: int) -> int:
	if slot.begins_with("new") and level<SPELLS[int(slot[3])]:
		return 0
	return GRADES.filter(func(l): return level>=l).size()

static func trade(id: String) -> GDScript:
	return TRADES[id]

static func node(id: String,tree: int,n: int) -> Array:
	return TRADES[id].TREES[tree][n]

# ------------------------------------------------------------- gathering

func gather(game,p):
	g = game
	path = p
	trade_ = TRADES[p.vocation]
	sum = {}
	vs = []
	whens = []
	guards = []
	moments = []
	var lv: int = p.level()
	for i in DEEDS.size():
		if lv>=DEEDS[i]:
			for e in trade_.DEEDS[i][1]:
				take(e,1,"d%d"%i)
	for tree in 3:
		var spec: String = Vocations.page(p.vocation).specs.keys()[tree]
		for n in RANKS.size():
			var r: int = p.talent(tree,n)
			if r:
				for e in node(p.vocation,tree,n)[2]:
					# What a path alone can do sleeps while another is followed.
					if not bound(e) or p.spec==spec:
						take(e,r,"%d.%d.%s"%[tree,n,e])

# The next point for whoever would rather not choose: down the tree of the
# path, then the others.
static func advice(p) -> Array:
	var first := maxi(0,Vocations.page(p.vocation).specs.keys().find(p.spec))
	for i in 3:
		for n in RANKS.size():
			if p.barred((first+i)%3,n)=="":
				return [(first+i)%3,n]
	return []

static func plant(p):
	while true:
		var next := advice(p)
		if next.is_empty() or not p.learn(next[0],next[1]):
			return

static func bound(e: Array) -> bool:
	return "path" in e

func take(e: Array,r: int,id: String):
	match e[0]:
		"vs": vs.append([e[1],e[2]*r*.01])
		"when": whens.append([e[1],e[2]*r*.01])
		"guard": guards.append([e[1],e[2]*r*.01])
		"on": moments.append([e,r,id])
		"halve","again":
			# The shortest of the clocks.
			sum[e[0]] = minf(sum.get(e[0],INF),e[1])
		"evade": sum.evade = 1.
		"dmg","school","wait","price","save","company": add(e[0]+"."+str(e[1]),e[2]*r)
		_: add(e[0],e[1]*r)

func add(key: String,v: float):
	sum[key] = sum.get(key,0.)+v

func total(key: String) -> float:
	return sum.get(key,0.)

func share(key: String) -> float:
	return sum.get(key,0.)*.01

# ----------------------------------------------------- what others ask for

# Seconds taken off an art, energy or resource taken off its price.
func spared(slot: String) -> float:
	return total("wait."+slot)+shared("wait.",slot)

func cheaper(slot: String) -> float:
	return total("price."+slot)+shared("price.",slot)

func shared(what: String,slot: String) -> float:
	return total(what+("arts" if slot in ["art0","art1","path","new0","new1"] else ("blows" if slot in ["open","burst"] else "none")))

static func grade(p,slot: String) -> float:
	return 1.+GRADE*(p.rank(slot)-1) if slot in SKILLS else 1.

# How much greater a wound is. "what" is the blow or art it comes from.
func force(c,f,k: int,what: String,tag: String) -> float:
	var v := share("dmg."+what)+share("school."+tag)
	if what in ["open","burst"]:
		v += share("dmg.blows")
	elif what in SLOTS:
		v += share("dmg.arts")
		if what in ["new0","new1"]:
			v += share("dmg.spells")
	if c.by and c.company(c.by):
		v += share("dmg.company")
	if c.by and c.by==c.dotting:
		v += share("dot")
	for e in vs:
		if state(c,f,k,e[0]):
			v += e[1]
	for e in whens:
		if mood(c,e[0]):
			v += e[1]
	return 1.+minf(MOST,v)

func state(c,f,k: int,id: String) -> bool:
	match id:
		"fermo": return f.root>.15
		"ferito": return float(g.remaining.get(k,0))<g.encounter.full(g,f)*WEAK
		"intatto": return float(g.remaining.get(k,0))>g.encounter.full(g,f)*.8
		"crepe": return f.cracks>=2 or f.burst>=2
		"lontano": return f.actor.position.distance_to(g.hero.position)>7.
		"vicino": return f.actor.position.distance_to(g.hero.position)<4.
		"solo": return c.near(f.actor.position,9.).size()<=1
		"gruppo": return c.near(f.actor.position,7.).size()>=3
		"capo": return c.a.boss(k)
		"prepara": return f.wind>0.
		"dietro": return c.a.back(k)
		"piaga": return c.festering(k) or g.arts.wounds.any(func(w): return w.key==k)
	if id.begins_with("piaga."):
		return c.festering(k,id.get_slice(".",1))
	return c.marked(k,id.trim_prefix("segno."))>0.

func mood(c,id: String) -> bool:
	match id:
		"pieno": return c.pool>=c.cap*.7
		"vuoto": return c.pool<=c.cap*.3
		"ferito": return c.a.life()<50.
		"sano": return c.a.life()>75.
		"immobile": return c.still>1.
		"compagnia": return not c.minions.is_empty() or not g.arts.ally.is_empty()
		"scudo": return c.shield>0. or g.duel.shell>0.
		"zona": return c.zones.any(func(z): return c.flat(z.pos-c.a.me()).length()<=z.r)
		"folla": return c.near(c.a.me(),8.).size()>=2
		"orso": return c.trade.get("shape")==1
		"corvo": return c.trade.get("shape")==2
	return c.buffs.keys().any(func(b): return b==id or b.begins_with(id+".") or b.ends_with("."+id))

func soaked(c) -> float:
	var v := share("soak")
	for e in guards:
		if mood(c,e[0]):
			v += e[1]
	return maxf(LEAST,1.-v)

# ------------------------------------------------------- moments of a fight

func moment(c,id: String,k:=0):
	for m in moments:
		if m[0][1]==id and clock>=rests.get(m[2],0.):
			if answer(c,m[0],m[1],k):
				rests[m[2]] = clock+maxf(.3,m[0][2])

func answer(c,e: Array,r: int,k: int) -> bool:
	var v: float = e[4]*r
	if not c.alive(k):
		k = c.a.chosen()
	var was: int = c.src
	c.src = -1
	var done := true
	match e[3]:
		"cura": c.heal(v)
		"cura_tutti": c.aid_all(v,12.)
		"scudo": c.ward(v,e[5] if e.size()>5 else 8.)
		"risorsa": c.gain(v/c.rate)
		"energia": g.duel.energy = minf(g.duel.FULL,g.duel.energy+v)
		"affretta":
			for i in range(c.wait.size()) if e[5]=="arts" else [SLOTS.find(e[5])]:
				c.hasten(i,v)
			if e[5] in ["arts","burst"]:
				g.echo = maxf(0.,g.echo-v)
		"forza","riparo","fretta","passo","ristoro":
			c.buff({"forza":"might","riparo":"guard","fretta":"haste","passo":"swift","ristoro":"regen"}[e[3]]+".talento",e[5],v if e[3]=="ristoro" else v*.01)
		"colpisci": done = c.alive(k)
		"scoppio": c.blast(c.a.at(k) if k and id_far(e) else c.a.me(),e[6],v*.01,e[5])
		"piaga":
			done = c.alive(k)
			c.dot(k,"talento."+e[5],v*.01,3,1.2,e[5])
		"esponi":
			done = c.alive(k)
			c.mark(k,"esposto",v,maxf(v,c.marked(k,"esposto")),e[5])
		"ferma":
			done = c.alive(k)
			c.halt(k,v)
		"crepa":
			done = c.alive(k)
			if done:
				g.duel.crack(g,g.foes[k])
		"schivata": g.dash = maxf(0.,g.dash-v)
	if done and e[3]=="colpisci":
		c.fx("slash",c.a.at(k),e[5],1.)
		c.hit(k,v*.01,e[5])
	c.src = was
	return done

func id_far(e: Array) -> bool:
	return e.size()>7

func used(c,slot,k):
	moment(c,SLOTS[slot],k)
	if slot!=3:
		moment(c,"arts",k)

func strike(c,k,heavy):
	if heavy:
		moment(c,"open",k)

func echo(c,k): moment(c,"burst",k)
func slew(c,_k,_at): moment(c,"uccidi")
func dodge(c): moment(c,"schiva")
func parted(c,_m): moment(c,"perdi")
func bite(c,_m,k): moment(c,"morde",k)
func suffer(c,k,n) -> float:
	moment(c,"ferito",k)
	return n

func care(_c,n,_tag) -> float:
	return n*(1.+share("care"))

func mended(c,_n,_over):
	moment(c,"cura")

# A blow that would kill: the only moment that keeps the hero alive.
func spare(c) -> bool:
	for m in moments:
		if m[0][1]=="mortale" and clock>=rests.get(m[2],0.):
			rests[m[2]] = clock+m[0][2]
			c.a.revive(m[0][4]*m[1])
			c.a.tell("%s • Resti in piedi"%path.trade())
			return true
	return false

func tick(c,dt):
	clock += dt
	if total("energy") and c.fighting():
		g.duel.energy = minf(g.duel.FULL,g.duel.energy+total("energy")*dt)
	if total("swift"):
		c.buff("swift.talenti",.3,share("swift"))
	if c.fighting()!=fought:
		fought = not fought
		if fought:
			moment(c,"inizio")
	var brim: bool = c.pool>=c.cap-.5
	if brim and not full and c.fighting():
		moment(c,"pieno")
	full = brim
	var weak: bool = c.a.life()<=40.
	if weak and not low:
		moment(c,"sfinito")
	low = weak
	if g.duel.broken!=broken:
		if g.duel.broken>broken:
			moment(c,"spezza")
		broken = g.duel.broken

# ------------------------------------------------- the two spells learnt

func spell(i: int) -> Dictionary:
	if path.rank("new%d"%i)<1:
		return {}
	return Spells.plan(path.vocation,i)

func act(c,slot,k) -> bool:
	return Spells.cast(c,path.vocation,slot-4,k)

func pulse(c,z,keys):
	if z.has("does"):
		for k in keys:
			Spells.each(c,z.does,k)
		for v in z.get("gives",[]):
			if c.flat(z.pos-c.a.me()).length()<=z.r:
				Spells.each(c,[v],0)

# --------------------------------------------------- the words of an effect

const SCHOOLS := {"ferro":"da arma","fuoco":"di fuoco","gelo":"di gelo","fulmine":"di fulmine","arcano":"arcani","luce":"sacri","natura":"di natura","ombra":"d’ombra","sangue":"di sangue","morte":"di morte","sogno":"di sogno","vuoto":"del vuoto","anima":"dell’anima"}
# Whether the tactical fight is the one in use: a few words change with it.
static var war := false
const STATES := {"fermo":"chi è fermo","ferito":"chi è sotto un terzo di vita","intatto":"chi è quasi illeso","crepe":"chi ha due crepe, o il segno della tua classe","lontano":"chi è oltre 7 metri","vicino":"chi ti è addosso","solo":"un nemico isolato","gruppo":"tre o più nemici raccolti","capo":"i nemici più forti","prepara":"chi sta preparando un colpo","dietro":"chi non ti guarda","piaga":"chi ha una ferita aperta"}
const MOODS := {"ferito":"sotto metà vita","sano":"sopra tre quarti di vita","immobile":"stando fermo","compagnia":"con un alleato accanto","scudo":"mentre uno scudo ti copre","zona":"dentro un tuo cerchio","folla":"con due o più nemici vicini","orso":"da Orso","corvo":"da Corvo"}
const TIMES := {"uccidi":"Abbattere un nemico","schiva":"Schivare","ferito":"Subire un colpo","perdi":"Perdere un alleato evocato","morde":"Un colpo dei tuoi alleati","cura":"Curare","inizio":"L’inizio di uno scontro","sfinito":"Scendere sotto il 40% di vita","spezza":"Interrompere un canto","critico":"Un colpo critico","scoppio":"Un colpo grande riuscito in pieno","mancato":"Un colpo nemico che non ti trova","resisti":"Superare un tiro salvezza","arts":"Usare un’abilità di classe"}
const ABILITIES := ["Forza","Destrezza","Costituzione","Intelligenza","Saggezza","Carisma"]

static func called(id: String,what: String,tree:=0) -> String:
	var p := Vocations.page(id)
	match what:
		"open": return p.duel.open[0]
		"burst": return p.duel.burst[0]
		"art0": return p.arts[0].title
		"art1": return p.arts[1].title
		"path": return p.specs.values()[tree].art.title
		"new0","new1": return Spells.plan(id,int(what[3])).title
		"auto": return "Colpi dell’arma"
		"arts": return "Abilità di classe"
		"blows": return "%s e %s"%[p.duel.open[0],p.duel.burst[0]]
		"spells": return "Magie del maestro"
		"company": return "Alleati evocati"
	return what

static func num(v: float) -> String:
	return str(int(v)) if is_equal_approx(v,roundf(v)) else ("%.1f"%v).replace(".",",")

static func mark_name(id: String) -> String:
	for table in [Auras.MARKS,Auras.WOUNDS,Auras.GIFTS]:
		if table.has(id):
			return table[id][0]
	return id

static func whom(id: String) -> String:
	if STATES.has(id):
		return STATES[id]
	return "chi ha addosso «%s»"%mark_name(id.trim_prefix("segno.").trim_prefix("piaga."))

static func how(id: String,mind: String) -> String:
	if mind=="pieno":
		return "con %s sopra il 70%%"%Vocations.page(id).pool.name
	if mind=="vuoto":
		return "con %s sotto il 30%%"%Vocations.page(id).pool.name
	return MOODS[mind] if MOODS.has(mind) else "durante «%s»"%Auras.gift(mind)[0]

# One effect at "r" points, in words.
static func say(id: String,tree: int,e: Array,r: int) -> String:
	var pool: String = Vocations.page(id).pool.name
	match e[0]:
		"dmg": return "%s: +%s%% danni"%[called(id,e[1],tree),num(e[2]*r)]
		"school": return "Danni %s +%s%%"%[SCHOOLS[e[1]],num(e[2]*r)]
		"vs": return "+%s%% danni contro %s"%[num(e[2]*r),whom(e[1])]
		"when": return "+%s%% danni %s"%[num(e[2]*r),how(id,e[1])]
		"soak": return "Subisci il %s%% di danni in meno"%num(e[1]*r)
		"guard": return "Subisci il %s%% di danni in meno %s"%[num(e[2]*r),how(id,e[1])]
		"care": return "Le tue cure rendono il %s%% in più"%num(e[1]*r)
		"wait": return "%s: pronta %s s prima"%[called(id,e[1],tree),num(e[2]*r)]
		"price": return "%s: costa %s in meno"%[called(id,e[1],tree),num(e[2]*r)]
		"pool": return "%s: massimo +%s"%[pool,num(e[1]*r)]
		"gain": return "%s: ne guadagni il %s%% in più"%[pool,num(e[1]*r)]
		"crit": return "+%s%% probabilità di critico"%num(e[1]*r)
		"critdmg": return "I critici fanno il %s%% di danni in più"%num(e[1]*r)
		"hit": return "+%s ai tiri per colpire"%num(e[1]*r)
		"ac": return "+%s alla Classe Armatura"%num(e[1]*r)
		"save": return "+%s ai tiri salvezza su %s"%[num(e[2]*r),ABILITIES[e[1]]]
		"company": return "Alleati evocati: +%s%% %s"%[num(e[2]*r),{"hp":"vita","power":"forza","left":"durata"}[e[1]]]
		"zone": return "I tuoi cerchi durano il %s%% in più"%num(e[1]*r)
		"dot": return "Le ferite nel tempo fanno il %s%% di danni in più"%num(e[1]*r)
		"swift": return "Ti muovi il %s%% più in fretta"%num(e[1]*r)
		"energy": return "+%s energia al secondo in combattimento"%num(e[1]*r)
		"hold": return "Fermi i nemici il %s%% più a lungo"%num(e[1]*r)
		"evade": return "Superare un tiro salvezza su Destrezza annulla il danno; fallirlo lo dimezza"
		"halve": return "Ogni %s s il primo colpo che ti ferisce è dimezzato"%num(e[1])
		"again": return "Ogni %s s ritiri un tiro salvezza fallito"%num(e[1])
		"on":
			if e[1]=="mortale":
				return "Un colpo mortale ti lascia in piedi con %s vita (ogni %s s)"%[num(e[4]*r),num(e[2])]
			var when_: String = TIMES[e[1]] if TIMES.has(e[1]) else (pool+" al massimo" if e[1]=="pieno" else called(id,e[1],tree))
			var pause: String = " (ogni %s s)"%num(e[2]) if e[2]>=2. else ""
			return "%s: %s%s"%[when_,gift_words(id,tree,e,r),pause]
	return ""

static func gift_words(id: String,tree: int,e: Array,r: int) -> String:
	var v := num(e[4]*r)
	match e[3]:
		"cura": return "recuperi %s vita"%v
		"cura_tutti": return "tu e i compagni recuperate %s vita"%v
		"scudo": return "uno scudo assorbe %s danni"%v
		"risorsa": return "+%s %s"%[v,Vocations.page(id).pool.name]
		"energia": return "+%s energia"%v
		"affretta": return "%s %s s prima"%["le abilità di classe tornano" if e[5]=="arts" else "«%s» torna"%called(id,e[5],tree),v]
		"forza": return "+%s%% danni per %s s"%[v,num(e[5])]
		"riparo": return "%s%% di danni in meno per %s s"%[v,num(e[5])]
		"fretta": return "le attese scorrono il %s%% più in fretta per %s s"%[v,num(e[5])]
		"passo": return "corri il %s%% più in fretta per %s s"%[v,num(e[5])]
		"ristoro": return "recuperi %s vita al secondo per %s s"%[v,num(e[5])]
		"colpisci": return "un colpo in più, %s%% danni %s"%[v,SCHOOLS[e[5]]]
		"scoppio": return "%s%% danni %s entro %s metri%s"%[v,SCHOOLS[e[5]],num(e[6])," dal nemico" if e.size()>7 else ""]
		"piaga": return "%s%% danni %s, tre volte in pochi secondi"%[v,SCHOOLS[e[5]]]
		"esponi": return "il nemico subisce il %s%% in più per %s s"%[v,num(e[5])]
		"ferma": return "il nemico resta fermo %s s"%v
		"crepa": return "ridà 6 della tua risorsa" if war else "apre una crepa in più"
		"schivata": return "Schiva torna %s s prima"%v
	return ""

static func tell(id: String,tree: int,effects: Array,r:=1) -> String:
	return ". ".join(effects.map(func(e): return say(id,tree,e,r)))+"."
