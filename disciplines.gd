extends RefCounted

# Secondary disciplines: a small gift, learnt out in the world, that grows with
# use. Two at a time, never of a school the class already masters, each with a
# breath of its own between one effect and the next.
const Base = preload("res://classes/base.gd")
const ACTIVE := 2
# Uses that make the second and the third rank.
const RANKS := [0,40,150]
# name, symbol, colour, school, what it does at the three ranks, seconds between effects
const ALL := {
	"arcana":["Arcana","star-four-points","98b0ff","arcano","Dopo un’abilità il colpo seguente ferisce il %d%% in più.",[15,25,35],4.],
	"sacra":["Sacra","cross-celtic","ffe08a","luce","Il %d%% delle cure in eccesso diventa scudo.",[20,30,40],0.],
	"ombra":["Occulta","domino-mask","a88cff","ombra","Ogni vittoria avvicina di %d secondi l’abilità che manca di più.",[1,2,3],0.],
	"selvatica":["Selvatica","paw","93d78b","natura","Ogni 12 secondi un tuo colpo chiama un morso spettrale (%d%% di un colpo).",[50,80,110],12.],
	"sangue":["del Sangue","water","ff4a5a","sangue","Sotto il 40%% di vita ogni colpo ti ridà %d vita.",[2,3,4],0.],
	"morte":["della Morte","skull","c8e8c0","morte","Chi abbatti si rialza e combatte per %d secondi.",[5,7,9],10.],
	"sogno":["del Sogno","star-crescent","b89aff","sogno","Chi ti ferisce ha il %d%% di possibilità di restare intontito.",[12,18,24],5.],
	"vuoto":["del Vuoto","compass-rose","6ae0ff","vuoto","La Schivata lascia un’esplosione (%d%% di un colpo).",[50,80,110],5.],
	"forgia":["della Forgia","anvil","ffa040","fuoco","Ogni quinto colpo è incandescente (%d%% in più).",[40,60,80],0.],
	"marziale":["Marziale","sword-cross","ffb074","ferro","Dopo un colpo subito il tuo seguente ferisce il %d%% in più.",[20,35,50],3.],
	"tempo":["del Tempo","timer-sand","ffe6a8","anima","La prima abilità di ogni scontro può essere usata due volte entro %d secondi.",[2,4,6],35.],
	"abisso":["dell’Abisso","waves","5ad0c8","gelo","Il colpo pesante trascina i nemici vicini e li ferisce (%d%%).",[25,40,55],6.]}

static func known(id) -> bool:
	return id is String and ALL.has(id)

static func title(id: String) -> String:
	return "Disciplina "+ALL[id][0]

static func rank(uses: float) -> int:
	return 1+int(uses>=RANKS[1])+int(uses>=RANKS[2])

static func tell(id: String,r: int) -> String:
	return ALL[id][4]%ALL[id][5][r-1]

# A class cannot add a school it already lives by.
static func fits(id: String,page: Dictionary) -> bool:
	return not ALL[id][3] in [page.blow.tag,page.arts[0].tag,page.arts[1].tag]

static func make(id,r):
	if not known(id) or not r is int:
		return null
	return Lesson.new(id,clampi(r,1,3))

class Lesson extends "res://classes/base.gd":
	var id: String
	var n: float
	var breath := 0.
	var primed := false
	var blows := 0
	func _init(what: String,r: int):
		id = what
		n = float(ALL[id][5][r-1])
	func ready() -> bool: return breath<=0.
	func done(c):
		breath = ALL[id][6]
		c.deed("disciplina",1.,id)
	func tick(_c,dt): breath = maxf(0.,breath-dt)
	func used(c,slot,_k):
		if id=="arcana" and ready():
			primed = true
		elif id=="tempo" and ready() and slot<3 and c.window[slot]<=0.:
			done(c)
			c.again(slot,n)
	func strike(c,k,heavy):
		match id:
			"arcana","marziale":
				if primed:
					primed = false
					done(c)
					c.hit(k,n*.01,ALL[id][3])
			"selvatica":
				if ready():
					done(c)
					c.fx("slash",c.a.at(k),"natura",1.1)
					c.hit(k,n*.01,"natura")
			"sangue":
				if c.a.life()<40.:
					done(c)
					c.a.mend(c.a.self_id(),n)
			"forgia":
				blows += 1
				if blows%5==0:
					done(c)
					c.hit(k,n*.01,"fuoco")
			"abisso":
				if heavy and ready():
					done(c)
					for f in c.near(c.a.at(k),5.):
						if f!=k:
							c.pull(f,c.a.at(k),2.)
						c.hit(f,n*.01,"gelo")
	func mended(c,_n,over):
		if id=="sacra" and over>1.:
			done(c)
			c.shield = minf(c.SHIELD*.5,c.shield+over*n*.01) if c.shield<c.SHIELD*.5 else c.shield
			c.shield_left = maxf(c.shield_left,6.)
	func slew(c,_k,at):
		if id=="ombra":
			done(c)
			var worst := 0
			for i in 3:
				if c.wait[i]>c.wait[worst]:
					worst = i
			c.hasten(worst,n)
		elif id=="morte" and ready():
			done(c)
			c.summon("risorto",{"look":"bones","pos":at,"left":n,"hp":25.,"power":.3,"tag":"morte","tint":"c8e8c0"})
	func suffer(c,k,hurt_) -> float:
		if id=="marziale" and ready():
			primed = true
		elif id=="sogno" and ready() and c.roll(100)<=int(n):
			done(c)
			c.halt(k,1.2)
		return hurt_
	func dodge(c):
		if id=="vuoto" and ready():
			done(c)
			c.blast(c.a.me(),3.2,n*.01,"vuoto")
