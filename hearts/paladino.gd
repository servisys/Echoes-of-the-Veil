extends "res://hearts/heart.gd"

# Paladino: his word. He swears something that can be kept or broken in a few
# seconds, and for that time he fights by its rule. A vow kept is holy power, a
# vow broken is guilt, which weighs until it is paid for.
const VOWS := {
	"punire":["Punire","white-balance-sunny","ffb84a",10.,"Colpisci solo lui: togli %d%% della sua vita"],
	"proteggere":["Proteggere","shield-sun","ffe8a0",10.,"Reggi %d colpi senza scendere sotto metà vita"],
	"pieta":["Misericordia","heart-plus","fff0a8",7.,"Non attaccare: arriva a %d vita"]}
const PAGE := {
	"heart":["Giuramenti","Giura qualcosa e mantienilo entro pochi secondi. Un voto mantenuto dà Potere sacro, uno spezzato lascia una Colpa che indebolisce."],
	"specs":{"protettore":"Il voto di Proteggere vale anche per i compagni e dà due Poteri, ma chiede un colpo in più.","vendicatore":"I voti di Punire si incatenano: ognuno mantenuto rende il prossimo più breve e più forte. Il primo spezzato azzera tutto.","luminare":"Misericordia consacra la terra dove giuri: finché ci resti dentro, i nemici bruciano al posto dei tuoi colpi."},
	"world":"Giuri di camminare senza combattere: arrivi al prossimo scontro con due Poteri sacri.",
	"res":["Fervore","candelabra","ffd86a","mana",4.],
	"J":["martellata","Martellata","hammer","ffd98a",1,"colpo",4.,0.,0.,1.5,3.2,{},[],"Un colpo sacro. Cambia con il voto: a chi hai giurato di punire fa più male, se proteggi ti dà uno scudo.","tieni fede al voto",[]],
	"K":["punire","Giuro di punire","white-balance-sunny","ffb84a",1,"segno",0.,1.,0.,0.,18.,{},[],"Per 10 secondi: togli al nemico scelto una parte della sua vita, colpendo solo lui.","giura di punirlo",[]],
	"arts":[
		["proteggere","Giuro di proteggere","shield-sun","ffe8a0",2,"segno",0.,1.,0.,0.,0.,{},[],"Per 10 secondi: reggi tre colpi senza scendere sotto metà vita. Intanto subisci un quinto in meno.","ti stanno per colpire: prometti di reggere",[]],
		["giudizio","Giudizio","candelabra","ffcf6a",4,"fine",6.,2.,0.,1.5,14.,{},[],"Spende tutto il Potere sacro, da 1 a 3: ferisce, poi ferisce e cura, poi colpisce anche tutti gli altri.","hai Potere sacro da spendere",[]],
		["scudo_d","Scudo divino","castle","fff4c8",6,"difesa",8.,30.,0.,0.,0.,{},[["buff","guard.scudo_d",5.,.55]],"Per 5 secondi subisci meno della metà. Con una Colpa addosso non risponde.","sta per arrivare un colpo grave",["pericolo"]],
		["espia","Espiazione","candle","ff9a7a",8,"cura",0.,10.,0.,1.5,0.,{},[],"Paghi 10 vita per ogni Colpa e la cancelli: la luce che ne esce ferisce chi ti sta intorno.","liberati della Colpa",[]],
		["pieta","Giuro misericordia","heart-plus","fff0a8",3,"cura",0.,6.,0.,0.,0.,{},[],"Per 7 secondi: non attaccare e torna almeno a 85 vita. Intanto recuperi 5 vita al secondo.","abbassa l’arma e guarisci",[]],
		["solenne","Voto solenne","crown","ffe39a",10,"slancio",0.,30.,0.,0.,0.,{},[],"Il prossimo voto vale doppio: due Poteri se lo mantieni, due Colpe se lo spezzi.","il prossimo voto vale doppio",[]]],
	"faces":{}}
var vow := ""
var left := 0.
var whom := 0
var done := 0.
var goal := 1.
var power := 0
var guilt := 0
var chain := 0
var solemn := false
var kept := 0
var broken := 0
var way := 0.
var last_at := Vector3.INF

func start(_c):
	vow = ""
	guilt = 0
	power = 0
	chain = 0

func weapon() -> float: return .75 if vow!="pieta" else 0.
func known_blows() -> bool: return true

func block(id) -> String:
	if id in VOWS and vow: return "Hai già un voto da mantenere"
	if id=="giudizio" and power<1: return "Serve Potere sacro • Mantieni un voto"
	if id=="espia" and guilt<1: return "Non hai Colpe"
	if id=="scudo_d" and guilt>0: return "La Colpa ti pesa • Prima espia"
	if vow=="pieta" and id in ["martellata","giudizio"]: return "Hai giurato di non attaccare"
	return ""

func swear(id: String,k:=0):
	vow = id
	left = VOWS[id][3]*(maxf(.6,1.-.12*chain) if id=="punire" and spec=="vendicatore" else 1.)
	done = 0.
	whom = k
	match id:
		"punire": goal = .2 if not boss(foe(k)) else .07
		"proteggere": goal = 4. if spec=="protettore" else 3.
		"pieta": goal = 85.
	if id=="pieta" and spec=="luminare": c.zone("pieta_z",g.hero.position,5.,7.5,1.,"luce")
	c.fx("column",g.hero.position,"luce",1.)
	say(VOWS[id][0],VOWS[id][2])

func close(good: bool):
	var id := vow
	vow = ""
	var n := 2 if solemn else 1
	solemn = false
	if good:
		kept += 1
		power = mini(3,power+n+(1 if id=="proteggere" and spec=="protettore" else 0))
		say("Voto mantenuto","ffe39a")
		match id:
			"punire":
				chain += 1
				hit(whom,.9*(1.+.18*mini(5,chain) if spec=="vendicatore" else 1.),"luce")
			"proteggere": c.ward_all(15.,8.,10.)
			"pieta": c.heal(14.,"luce")
	else:
		broken += 1
		chain = 0
		guilt = mini(3,guilt+n)
		say("Voto spezzato","ff9a7a")

func does(id,k):
	match id:
		"martellata":
			hit(k,.8*(1.35 if vow=="punire" and k==whom else 1.),"luce")
			if vow=="proteggere": d.cover(5.)
			if vow=="punire" and k!=whom: close(false)
		"punire": swear(id,k)
		"proteggere","pieta": swear(id)
		"giudizio":
			var n := power
			power = 0
			c.fx("column",c.a.at(k),"luce",1.+.4*n)
			hit(k,.9+.75*n,"luce")
			if n>=2: c.aid_all(7.*n,10.,"luce")
			if n>=3:
				for o in c.near(c.a.at(k),7.) if c.alive(k) else c.near(g.hero.position,8.):
					if o!=k: hit(o,1.2,"luce")
		"espia":
			var n := guilt
			c.pay(10.*n)
			guilt = 0
			c.blast(g.hero.position,5.,.8*n,"luce",.6)
		"solenne": solemn = true

func dealt(f,n,_how) -> int:
	if guilt: n = int(n*(1.-.13*guilt))
	return n

func hurt(_f,n) -> int:
	if vow=="proteggere":
		done += 1.
		n = int(n*.8)
	return n

var seen := 0.
func tick(_c,dt):
	if not d.fighting:
		if vow: vow = ""
		var here: Vector3 = g.hero.position
		if way>0. and last_at!=Vector3.INF:
			way -= minf(1.,flat(here-last_at).length())
			if way<=0.:
				power = mini(3,power+2)
				g.say("Voto del cammino mantenuto • Due Poteri sacri per il prossimo scontro")
		last_at = here
		seen = 0.
		return
	if way>0.:
		way = 0.
		g.say("Voto del cammino • Spezzato: hai combattuto")
	if not vow: return
	left -= dt
	match vow:
		"punire":
			var f = foe(whom)
			var now: float = Rules.share(g,f) if f else 0.
			if seen>0.: done += maxf(0.,seen-now)
			seen = now if f else 0.
			if not f or done>=goal:
				seen = 0.
				close(true)
			elif left<=0.: close(false)
		"proteggere":
			if g.health<50: close(false)
			elif done>=goal: close(true)
			elif left<=0.: close(done>=1. and spec!="protettore")
		"pieta":
			c.a.mend(0,dt*5.)
			if left<=0. or g.health>=int(goal) and left<VOWS.pieta[3]-3.: close(g.health>=int(goal))
	if not vow: seen = 0.

func pulse(_c,z,keys):
	if z.id=="pieta_z" and c.flat(g.hero.position-z.pos).length()<=z.r:
		for k in keys: hit(k,.55,"luce")

func ripe(f) -> bool: return vow=="punire" and f.key==whom

func think(f) -> Array:
	if can("scudo_d") and (coming(1.3) and grave(coming(1.3)) or g.health<40): return ["scudo_d","sta per arrivare un colpo grave",true]
	if can("espia") and (guilt>=2 or guilt and power==0) and g.health>50: return ["espia","liberati della Colpa",true]
	if vow=="pieta": return [null,"Hai giurato: non attaccare"]
	if not vow:
		if can("solenne") and guilt==0: return ["solenne","il prossimo voto vale doppio",true]
		# Each way of living swears by its own word first.
		if spec=="luminare" and can("pieta") and g.health<92 and gap(f)<5.: return ["pieta","consacra la terra: bruceranno loro",true]
		if spec=="protettore" and can("proteggere") and g.health>58: return ["proteggere","il tuo voto: reggere",true]
		if spec=="vendicatore" and can("punire") and Rules.share(g,f)>.06 and g.health>40: return ["punire","incatena un altro voto",true]
		if can("pieta") and g.health<72 and g.health>45 and not coming(2.): return ["pieta","abbassa l’arma e guarisci",true]
		if can("proteggere") and g.health>75 and (fighters(6.).size()>1 or c.a.menaced() or f.wind>0.): return ["proteggere","prometti di reggere",true]
		if can("punire") and Rules.share(g,f)>.06: return ["punire","giura di punirlo",true]
	if can("giudizio") and (power>=3 or power and Rules.share(g,f)<.2 or power and vow=="punire" and left<3.): return ["giudizio","hai Potere sacro da spendere",true]
	return ["martellata","tieni fede al voto"] if can("martellata") else []

func leans() -> bool: return vow!="pieta"

func moment(id,f) -> String:
	var t: Array = think(f) if f else []
	return t[1] if t and t[0]==id else ""

func panel() -> Array:
	var rows := [dots("Potere sacro",power,3,"ffe08a")]
	if guilt: rows.append(words("COLPA %d • colpisci più piano"%guilt,"ff9a7a"))
	if vow:
		var part: float = done/goal if vow!="pieta" else g.health/goal
		var text: String = VOWS[vow][4]%[roundi(goal*100.) if vow=="punire" else int(goal)]
		rows.append(words(("SOLENNE • " if solemn else "")+text,VOWS[vow][2]))
		rows.append(gauge(VOWS[vow][0],part,VOWS[vow][2],"%.0f s"%ceilf(left)))
	return rows

func brand(f) -> Array:
	return [1.-done/goal,"ffb84a","Hai giurato di punirlo"] if vow=="punire" and f.key==whom else []

# A vow for the road.
func roam(_g):
	if way>0.:
		g.say("Voto del cammino • Ancora %d metri senza combattere"%ceili(way))
		return
	way = 80.
	last_at = g.hero.position
	c.fx("column",g.hero.position,"luce",1.)
	g.say("Voto del cammino • 80 metri senza combattere: arrivi al prossimo scontro con due Poteri sacri")
