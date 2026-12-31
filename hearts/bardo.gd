extends "res://hearts/heart.gd"

# Bardo: time. A beat runs under the fight; what is played on it is written,
# and four written notes are a verse that goes on playing by itself. Up to
# three verses sound together, and what they are among them is the harmony.
const NOTES := {"A":["Acuta","feather","ff9ac8"],"B":["Grave","bell","9ab8ff"],"M":["Media","heart","ffe08a"]}
const VERSES := {"A":["Assalto","sword","ff9ac8"],"B":["Guardia","shield","9ab8ff"],"M":["Conforto","heart-plus","ffe08a"]}
const PAGE := {
	"heart":["Battito e armonia","Suona sul battito: quattro note a tempo diventano una Strofa che continua a suonare da sola. Tre Strofe insieme fanno un’Armonia. Fuori tempo, la battuta si perde."],
	"specs":{"guerra":"L’Assalto passa alle armi: ogni Strofa d’Assalto rafforza te e i compagni invece di colpire da sola.","ninnananna":"Ogni Strofa di Conforto è una ninna nanna: logora il nemico, tutti agiscono più piano, e con tre si addormentano.","virtuoso":"Suoni in controtempo, fra un battito e l’altro. La battuta è di tre note e le Strofe durano meno: non smetti mai."},
	"world":"Suoni una marcia: per 30 secondi cammini più in fretta.",
	"res":["Respiro","music-note","ff9ac8","energia",9.],
	"J":["acuta","Nota acuta","feather","ff9ac8",1,"colpo",7.,0.,0.,.95,14.,{"moving":true},[],"Ferisce un poco. A tempo conta per una Strofa d’Assalto, che colpisce a ogni battito.","sul battito: Assalto",[]],
	"K":["grave_n","Nota grave","bell","9ab8ff",1,"colpo",7.,0.,0.,.95,0.,{"moving":true},[],"A tempo conta per una Strofa di Guardia: finché suona subisci di meno.","sul battito: Guardia",[]],
	"arts":[
		["media","Nota media","heart","ffe08a",2,"cura",7.,0.,0.,.95,0.,{"moving":true},[],"A tempo conta per una Strofa di Conforto: cura a ogni battito chi sta peggio.","sul battito: Conforto",[]],
		["crescendo","Crescendo","bell-ring","ffb050",4,"fine",15.,8.,0.,.95,16.,{},[],"Tutte le Strofe suonano insieme, forte: feriscono, proteggono e curano secondo quante sono. La più vecchia si spegne.","falle suonare insieme",[]],
		["fermata","Fermata","timer-sand","c8d8ff",6,"difesa",0.,26.,0.,0.,0.,{},[["buff","guard.fermata",5.,.45]],"Per 5 secondi il tempo si ferma: subisci quasi la metà e le Strofe non invecchiano.","ferma il tempo",["pericolo"]],
		["raddoppio","Doppio tempo","speedometer","ffe39a",8,"slancio",0.,45.,0.,0.,0.,{},[],"Per 7 secondi il battito raddoppia: il doppio delle note, il doppio delle occasioni di sbagliare.","raddoppia il tempo",[]],
		["stonatura","Stonatura","waves","c08aff",5,"controllo",10.,14.,0.,.95,14.,{},[["silenzia",3.],["hit",.6,"anima"]],"Una nota sbagliata apposta: spezza un lancio e toglie la voce per 3 secondi. Costa la battuta in corso.","stona nel suo canto",[]],
		["ritornello","Ritornello","sync","ffc0e0",10,"slancio",12.,22.,0.,.95,0.,{},[],"L’ultima Strofa si ripete: ne nasce un’altra uguale, subito.","ripeti l’ultima Strofa",[]]],
	"faces":{}}
var bar_ := ""
var verses := []
var good := 0
var bad := 0
var beats := 0
var made := 0
var stop_ := 0.

func start(_c):
	bar_ = ""
	verses.clear()

func weapon() -> float: return .5
func known_blows() -> bool: return false
func pace(_id,n) -> float: return minf(n,.5) if c.trade.solo>0. and n>0. else n
func long() -> int: return 3 if spec=="virtuoso" else 4
func life_() -> float: return 11. if spec=="virtuoso" else 18.

# How far from the moment to play, in seconds: zero is perfect.
func off() -> float:
	var b: float = c.trade.beat()
	var p: float = c.trade.phase(c)*b
	if spec=="virtuoso": p = fmod(p+b*.5,b)
	return minf(p,b-p)
func in_time() -> bool: return off()<(.2 if c.trade.solo<=0. else .14)

func note(ch: String):
	if in_time():
		good += 1
		bar_ += ch
		c.trade.notes = mini(5,c.trade.notes+1)
		c.fx("note",g.hero.position,"anima",1.)
		say("♪",NOTES[ch][2])
		if bar_.length()>=long():
			verse()
	else:
		bad += 1
		bar_ = ""
		c.trade.notes = maxi(0,c.trade.notes-1)
		say("Fuori tempo","a09098")
	c.pool = float(c.trade.notes)

func verse(kind_:=""):
	var kind__ := kind_
	if not kind__:
		var most := 0
		for ch in ["A","B","M"]:
			if bar_.count(ch)>most:
				most = bar_.count(ch)
				kind__ = ch
		# A verse of only one note is stronger; a varied one lasts longer.
		var pure: bool = most==bar_.length()
		verses.append({"k":kind__,"left":life_()*(1. if pure else 1.4),"n":1.35 if pure else 1.})
	else: verses.append({"k":kind__,"left":life_(),"n":1.})
	bar_ = ""
	made += 1
	while verses.size()>3: verses.pop_front()
	say("Strofa di "+VERSES[kind__][0],VERSES[kind__][2])

func count(ch: String) -> float:
	var n := 0.
	for v in verses:
		if v.k==ch: n += v.n
	return n

func harmony() -> String:
	if verses.size()<3: return ""
	var kinds := {}
	for v in verses: kinds[v.k] = true
	return ["","Unisono","Contrappunto","Armonia"][kinds.size()]

func block(id) -> String:
	if id=="crescendo" and verses.is_empty(): return "Prima componi una Strofa"
	if id=="ritornello" and verses.is_empty(): return "Nessuna Strofa da ripetere"
	return ""

func does(id,k):
	match id:
		"acuta":
			hit(k,.5 if in_time() else .3,"anima")
			note("A")
		"grave_n": note("B")
		"media":
			c.aid(c.weakest(14.),3.)
			note("M")
		"stonatura":
			bar_ = ""
			c.fx("ring",c.a.at(k),"anima",2.)
		"raddoppio": c.trade.solo = 7.
		"fermata": stop_ = 5.
		"ritornello": verse(verses.back().k)
		"crescendo":
			var h := harmony()
			var m := 1.8 if h=="Armonia" else (1.5 if h=="Unisono" else 1.2)
			c.fx("ring",g.hero.position,"anima",7.)
			hit(k,(.5+.75*count("A")+.2*verses.size())*m,"anima")
			if count("B")>0.: c.ward_all(9.*count("B")*m,8.,10.)
			if count("M")>0.: c.aid_all(8.*count("M")*m,12.)
			verses.pop_front()

func used(_c,slot,_k):
	if slot<2: note("B" if slot==0 else "A")

var phase_ := 0.
func tick(_c,dt):
	stop_ = maxf(0.,stop_-dt)
	if not d.fighting:
		if d.calm>4.:
			verses.clear()
			bar_ = ""
		return
	if stop_<=0.:
		for v in verses.duplicate():
			v.left -= dt
			if v.left<=0.: verses.erase(v)
	var p: float = c.trade.phase(c)
	if p<phase_: pulse_()
	phase_ = p

# Every beat the verses play.
func pulse_():
	beats += 1
	var h := harmony()
	var more := 1.6 if h=="Unisono" else 1.
	var k: int = c.a.chosen()
	if count("A")>0.:
		if spec=="guerra":
			c.rally("might.strofa",1.6,.075*count("A")*more,12.)
		elif k:
			c.fx("bolt",g.hero.position+Vector3.UP,"anima",.35,c.a.at(k))
			hit(k,.27*count("A")*more,"anima")
	if count("B")>0.: c.rally("guard.strofa",1.6,minf(.4,.13*count("B")*more),12.)
	if count("M")>0.:
		c.aid(c.weakest(14.),1.5*count("M")*more)
		if spec=="ninnananna":
			# A lullaby wears out whoever hears it.
			if k: hit(k,.2*count("M")*more,"anima")
			for f in fighters(14.):
				f.wait += .12*count("M")*more
				f.beat += .12*count("M")*more
				if verses.filter(func(v): return v.k=="M").size()==3 and beats%8==0: d.hold(g,f,"stordito",2.2)
	if h=="Contrappunto": c.buff("haste.strofa",1.6,.18)
	if h=="Armonia" and beats%4==0:
		c.fx("ring",g.hero.position,"luce",8.)
		for f in fighters(10.): hit(f.key,.8,"anima")
		c.aid_all(5.,12.)

func ripe(_f) -> bool: return harmony()!=""

# The note that serves now.
func next_() -> String:
	if bar_: return {"A":"A","B":"B","M":"M"}[bar_[0]]
	var have := {}
	for v in verses: if v.left>5.: have[v.k] = true
	if spec=="ninnananna" and knows("media"): return "M"
	# In war everybody plays the same thing: three of a kind sound louder.
	if spec=="guerra" and (g.health>=60 or not knows("media")): return "A"
	if g.health<70 and knows("media") and not have.has("M"): return "M"
	if not have.has("A"): return "A"
	if not have.has("B"): return "B"
	if not have.has("M") and knows("media"): return "M"
	return "A"

func think(f) -> Array:
	if can("fermata") and (coming(1.3) and grave(coming(1.3)) or g.health<40): return ["fermata","ferma il tempo",true]
	if can("stonatura") and f.singing() and not f.firm: return ["stonatura","stona nel suo canto",true]
	if can("raddoppio") and verses.size()==1: return ["raddoppio","raddoppia il tempo",true]
	if can("ritornello") and verses.size()==2: return ["ritornello","ripeti l’ultima Strofa",true]
	if can("crescendo") and bar_=="" and (verses.size()>=3 or Rules.share(g,f)<.15 and verses): return ["crescendo","falle suonare insieme",true]
	var id: String = {"A":"acuta","B":"grave_n","M":"media"}[next_()]
	if not can(id): return []
	if in_time(): return [id,"adesso, sul battito" if spec!="virtuoso" else "adesso, in controtempo",true]
	return [null,"Aspetta il battito" if spec!="virtuoso" else "Aspetta il controtempo"]

func leans() -> bool: return false

func moment(id,f) -> String:
	var t: Array = think(f) if f else []
	return t[1] if t and t[0]==id else ""

func panel() -> Array:
	var list := []
	for i in long():
		var ch: String = bar_[i] if i<bar_.length() else ""
		list.append([NOTES[ch][1],NOTES[ch][2],"",1.,true] if ch else ["","70606a","",1.,false])
	var rows := []
	var strophes := []
	for v in verses: strophes.append([VERSES[v.k][1],VERSES[v.k][2],"",v.left/life_(),true])
	if strophes: rows.append(slots(harmony(),strophes))
	rows.append(slots("",list))
	var b: float = c.trade.beat()
	var ease_ := (.2 if c.trade.solo<=0. else .14)/b
	var p: float = fmod(c.trade.phase(c)+(1. if spec=="virtuoso" else .5),1.)
	rows.append(gauge("Battito",p,"ff9ac8" if not in_time() else "ffffff","",[[.5-ease_,.5+ease_,"ffe39a"]]))
	return rows

# A march for the road.
func roam(_g):
	c.buff("swift.marcia",30.,.3)
	c.fx("note",g.hero.position,"anima",1.4)
	g.say("Marcia • Per 30 secondi cammini più in fretta")
