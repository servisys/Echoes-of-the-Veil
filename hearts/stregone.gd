extends "res://hearts/heart.gd"

# Stregone: one wild spell, bent while it is still in his hands. What he does
# during the cast decides what leaves; the nearer to the end, the less it
# shakes him. Instability gives strength, then takes it back all at once.
const MODS := {"potenzia":["Potente","flare","ff8a4a",22.],"gemina":["Gemello","sync","9ad0ff",18.],"affretta":["Rapido","run-fast","ffe07a",12.],"distorci":["Distorto","waves","c08aff",16.]}
const LATE := .4
const PAGE := {
	"heart":["Metamagia","Un incanto solo, che pieghi mentre lo lanci: più forte, gemello, rapido, distorto. Chi lo piega nell’ultimo tratto della barra si agita la metà. A 100 di Instabilità esplode qualcosa, forse tu."],
	"specs":{"drago":"L’incanto è un soffio: colpisce tutti davanti a te fino a 8 metri, e ogni modifica ti copre di scaglie. Devi andare vicino.","tempesta":"Lanci camminando, e l’incanto salta su un nemico in più per ogni modifica.","selvaggia":"Ogni lancio nasce già piegato a caso. L’Ondata arriva a 70 e tira due dadi: tieni il migliore."},
	"world":"Ti sposti di 8 metri in un lampo, ma l’Instabilità sale.",
	"res":["Magia innata","creation","ff7ad0","energia",9.],
	"J":["onda","Magia selvaggia","creation","ff7ad0",1,"colpo",14.,0.,1.9,1.,18.,{},[],"Il tuo unico incanto. Da solo è modesto: piegalo mentre la barra si riempie, fino a tre volte.","lancia, poi piega",[]],
	"K":["potenzia","Potenzia","flare","ff8a4a",1,"colpo",6.,0.,0.,0.,0.,{},[],"Mentre lanci: l’incanto ferisce la metà in più.","adesso: rendilo più forte",[]],
	"arts":[
		["gemina","Gemina","sync","9ad0ff",2,"colpo",6.,0.,0.,0.,0.,{},[],"Mentre lanci: ne parte un secondo, su un altro nemico o sullo stesso, al 60%.","adesso: ne partono due",[]],
		["affretta","Affretta","run-fast","ffe07a",4,"colpo",4.,0.,0.,0.,0.,{},[],"Mentre lanci: quel che manca alla barra si dimezza.","adesso: chiudi prima",[]],
		["assorbi","Riassorbi","shield","b8a8ff",6,"difesa",0.,9.,0.,0.,0.,{},[],"Mentre lanci: rinunci all’incanto e diventa uno scudo, tanto più spesso quanto più eri avanti.","tienilo per te: arriva un colpo",[]],
		["ondata","Lasciati andare","flash","ff5ab0",8,"slancio",0.,20.,0.,1.,0.,{},[],"Scarichi tutta l’Instabilità adesso, invece di aspettare che scoppi: ferisce chi ti sta intorno in proporzione.","scaricala prima che scoppi",[]],
		["distorci","Distorci","waves","c08aff",3,"controllo",6.,0.,0.,0.,0.,{},[],"Mentre lanci: l’incanto spezza il lancio del nemico e lo stordisce per un secondo.","adesso: fermalo con questo",[]],
		["radice","Radice del potere","tree","ffb0e0",10,"cura",0.,22.,0.,1.5,0.,{"channel":2.4,"every":.6},[["energia",9.],["cura_me",4.]],"Due secondi fermo: recuperi 36 Magia e 16 vita, e l’Instabilità cala di 30.","calmati",[]]],
	"faces":{}}
var bent := []
var surges := 0
var late := 0
var early_ := 0
var scales := 0.

func start(_c): bent.clear()

func weapon() -> float: return .5
func known_blows() -> bool: return false
func walks(id) -> bool: return id=="onda" and spec=="tempesta"
func span(id,n) -> float: return 8. if id=="onda" and spec=="drago" else n
func limit() -> float: return 70. if spec=="selvaggia" else 100.

func casting() -> bool: return not d.casting.is_empty() and d.casting.key==KEY_J

func block(id) -> String:
	if (id in MODS or id=="assorbi") and not casting(): return "Solo mentre lanci"
	if id=="ondata" and c.pool<25.: return "Non sei abbastanza instabile"
	return ""

func bend(id) -> bool:
	if not casting(): return false
	if id=="assorbi":
		if resting(id)>0.: return true
		var part: float = 1.-d.casting.left/d.casting.time
		c.ward((14.+24.*part)*(1.+.2*bent.size()),7.)
		d.rests[id] = 9.
		d.fulls[id] = 9.
		bent.clear()
		d.stop(g,"")
		say("Riassorbito","b8a8ff")
		return true
	if not id in MODS: return false
	if id in bent or bent.size()>=3 or not knows(id): return true
	var fee: float = d.bill(g,d.art_key(id,g))
	if d.energy<fee: return true
	d.energy -= fee
	add(id)
	return true

func add(id: String,free:=false):
	bent.append(id)
	var good: bool = d.casting.left/d.casting.time<LATE
	if not free:
		if good: late += 1
		else: early_ += 1
		c.pool = minf(c.cap,c.pool+MODS[id][3]*(.5 if good else 1.))
	say(MODS[id][0]+("!" if good else ""),MODS[id][2])
	if id=="affretta": d.casting.left *= .5

func tick(_c,dt):
	scales = maxf(0.,scales-dt)
	if not casting():
		if bent and d.casting.is_empty(): bent.clear()
	elif spec=="selvaggia" and bent.is_empty() and not d.casting.has("wild"):
		d.casting.wild = true
		var list := MODS.keys().filter(func(id): return knows(id))
		add(list[randi()%list.size()],true)

func does(id,k):
	match id:
		"onda":
			var m: float = 1.15*(1.+c.pool*.004)
			if "potenzia" in bent: m *= 1.5
			var tag: String = ["fuoco","gelo","fulmine"][randi()%3]
			throw(k,m,tag)
			if "gemina" in bent:
				var other: int = k
				for o in fighters(18.):
					if o.key!=k: other = o.key
				c.later(.2,func(): throw(other,m*.6,tag))
			if spec=="drago" and bent: c.buff("guard.scaglie_h",4.,minf(.45,.15*bent.size()))
			c.pool = minf(c.cap,c.pool+5.)
			bent.clear()
			if c.pool>=limit()-.5: surge()
		"ondata":
			var n: float = c.pool
			c.pool = 0.
			c.blast(g.hero.position,7.,.5+n*.022,"arcano",.4)
			d.fill(g,n*.25)
		"radice": c.pool = maxf(0.,c.pool-7.5)

func surge():
	surges += 1
	if spec=="selvaggia":
		# Two dice: the better one counts.
		c.pool = 0.
		var n := maxi(randi_range(1,6),randi_range(1,6))
		say("Ondata: %d"%n,"ff5ab0")
		c.blast(g.hero.position,8.,.5+.35*n,"arcano",.2*n)
		if n>4: c.heal(12.)
		return
	c.trade.surge(c)
	c.pay(9.)

func throw(k: int,m: float,tag: String):
	if not c.alive(k): return
	var f = foe(k)
	if spec=="drago":
		c.fx("fan",g.hero.position,"fuoco",8.,g.hero.position+g.facing*8.)
		for o in c.ahead(8.,.5):
			hit(o,m*1.05,"fuoco")
			twist(foe(o))
		return
	c.fx("bolt",g.hero.position+Vector3.UP,tag,1.1,c.a.at(k))
	twist(f)
	hit(k,m,tag)
	if spec=="tempesta":
		var at: Vector3 = c.a.at(k)
		for o in c.near(at,8.).filter(func(o): return o!=k).slice(0,1+bent.size()):
			c.fx("beam",at,"fulmine",.6,c.a.at(o))
			hit(o,m*.75,"fulmine")
			twist(foe(o))

func twist(f):
	if "distorci" in bent and f:
		if f.singing() and not f.firm: d.cut(g,f)
		d.hold(g,f,"stordito",1.1)

func ripe(_f) -> bool: return c.pool>=60.

func think(f) -> Array:
	if casting():
		var part: float = d.casting.left/d.casting.time
		var blow = coming(d.casting.left+.4)
		if blow and grave(blow) and resting("assorbi")<=0. and knows("assorbi"): return ["assorbi","tienilo per te: arriva un colpo",true]
		if part<LATE and bent.size()<3 and c.pool<limit()-12.:
			for id in ["potenzia","gemina","distorci","affretta"]:
				if knows(id) and not id in bent and d.energy>=6. and (id!="distorci" or f.wind>0. or bent.is_empty()): return [id,"adesso, nell’ultimo tratto",true]
		return [null,"Aspetta l’ultimo tratto" if part>=LATE else "Lascialo partire"]
	if can("ondata") and c.pool>=68. and gap(f)<7.: return ["ondata","scaricala prima che scoppi",true]
	if can("radice") and (d.energy<16. or c.pool>75.) and not coming(2.6): return ["radice","calmati",true]
	return ["onda","lancia, poi piega"] if can("onda") else []

func leans() -> bool: return not casting() and c.pool<limit()-25.
func stand(f) -> Vector3: return beside(f,5.5) if spec=="drago" and gap(f)>7. else Vector3.INF

func moment(id,f) -> String:
	var t: Array = think(f) if f else []
	return t[1] if t and t[0]==id else ""

func panel() -> Array:
	var rows := [gauge("Instabilità",c.pool/limit(),"ff5ab0","",[[.75,1.,"ff3030"]])]
	if casting():
		var list := []
		for id in MODS:
			if knows(id): list.append([MODS[id][1],MODS[id][2],MODS[id][0],1.,id in bent])
		rows.append(slots("",list))
		rows.append(words("PIEGALO ADESSO" if d.casting.left/d.casting.time<LATE else "Aspetta…","ffe39a" if d.casting.left/d.casting.time<LATE else "a89cb0"))
	return rows

# Magic that is born with him takes him where he looks.
func roam(_g):
	if d.gcd>0.: return
	d.gcd = 1.2
	c.pool = minf(c.cap,c.pool+12.)
	if not c.blink(8.) and not c.blink(4.): g.say("Lampo • Non c’è spazio davanti a te")
	if c.pool>=99.:
		c.pool = 0.
		c.a.bleed(8.)
		g.say("Troppo in fretta • La magia ti scotta")
