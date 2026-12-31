extends "res://hearts/heart.gd"

# Tessitore d'Anime: he gathers, keeps, combines. What the enemy is doing when
# he pulls decides which soul comes away. Kept, a soul gives its gift all the
# time; woven, it is spent for one great effect that depends on the order.
const SOULS := {"ira":["Ira","flare","ff7a5a"],"quiete":["Quiete","snowflake","9ad0ff"],"fame":["Fame","skull","b8e08a"]}
const PAGE := {
	"heart":["Anime","Strappi al nemico l’anima di ciò che sta facendo: Ira se attacca o canta, Quiete se è bloccato, Fame altrimenti. Ognuna ti dà un dono finché la tieni. Tesserle insieme è più forte, ma le perdi."],
	"specs":{"collezionista":"Porti cinque anime e i doni valgono il doppio. Tessi solo quando le hai tutte e tre: allora la prima resta.","posseduto":"Tre anime uguali ti possiedono: per 10 secondi cambi natura, e non puoi più strappare né tessere.","echi":"Le anime tessute non svaniscono: camminano come Echi per 10 secondi, e chi sopravvive torna da te."},
	"world":"Ascolti i resti: un’anima ti segue nel prossimo scontro.",
	"res":["Filo d’anima","ghost","a8f0d0","energia",8.],
	"J":["strappo","Strappo","ghost","a8f0d0",1,"colpo",15.,0.,0.,1.5,16.,{},[],"Ferisce e strappa un’anima: quale, dipende da cosa sta facendo il nemico in quel momento.","strappagli un’anima",[]],
	"K":["intreccio","Intreccio","creation","ffe0a0",1,"fine",10.,2.,1.2,1.5,18.,{},[],"Tessi le anime che porti. La prima decide l’effetto: Ira esplode, Quiete gela e protegge, Fame divora. Le altre lo rafforzano.","tessi le tue anime",[]],
	"arts":[
		["quieta","Mano quieta","snowflake","9ad0ff",2,"controllo",12.,10.,0.,1.5,16.,{},[["rallenta",.55,4.],["hit",.45,"gelo"]],"Rallenta il nemico per 4 secondi: ogni Strappo su di lui dà un’anima di Quiete.","ti serve Quiete",[]],
		["fondi","Fondi","link-variant","ffd070",4,"slancio",0.,6.,0.,0.,0.,{},[],"Due anime uguali diventano una Grande anima: vale quanto tre, in un posto solo.","hai due anime uguali",[]],
		["libera","Lascia andare","feather","d0ffe8",6,"difesa",0.,8.,0.,0.,0.,{},[],"Liberi l’ultima anima, e ti ringrazia: Ira stordisce chi hai davanti, Quiete ti copre, Fame ti cura.","una può salvarti",["pericolo"]],
		["marea","Marea d’anime","waves","88e0c0",8,"folla",22.,24.,0.,1.5,0.,{},[],"Strappi un’anima a ogni nemico entro 9 metri.","sono in tanti",["folla:2"]],
		["aizza","Aizza","bell-ring","ff7a5a",3,"provoca",0.,9.,0.,0.,16.,{},[],"Il nemico si infuria per 3 secondi: colpisce più forte, ma ogni Strappo dà un’anima d’Ira.","ti serve Ira",[]],
		["riavvolgi","Riavvolgi","sync","e8c8ff",10,"slancio",0.,28.,0.,0.,0.,{},[],"Le ultime anime che hai tessuto tornano tue.","riprendi le anime tessute",[]]],
	"faces":{}}
var souls := []
var angry := {}
var last_ := []
var woven := 0
var taken := {}
var owner_ := ""
var owned := 0.

func start(_c):
	souls.clear()
	last_.clear()
	owner_ = ""

func top() -> int: return 5 if spec=="collezionista" else 3
func weapon() -> float: return .5
func fed() -> bool: return false
func known_blows() -> bool: return false

func kind(k: int) -> String:
	var f = foe(k)
	if not f: return "fame"
	if angry.get(k,0.)>0. or f.singing() or f.wind>0.: return "ira"
	if f.root>0. or Rules.held(f,"radicato")>0. or Rules.held(f,"rallentato")>0.: return "quiete"
	return "fame"

func take(k: int):
	var s := kind(k)
	c.fx("beam",c.a.at(k)+Vector3.UP,"anima",.5,g.hero.position+Vector3.UP)
	add({"k":s,"n":1.})
	taken[s] = taken.get(s,0)+1
	say(SOULS[s][0],SOULS[s][2])

func add(s: Dictionary):
	souls.append(s)
	while souls.size()>top(): souls.pop_front()
	if spec=="posseduto" and souls.size()==3 and souls.all(func(o): return o.k==souls[0].k):
		owner_ = souls[0].k
		owned = 10.
		souls.clear()
		say("POSSEDUTO: "+SOULS[owner_][0].to_upper(),SOULS[owner_][2])
		c.fx("rise",g.hero.position,"anima",2.)

func count(id: String) -> float:
	var n := 0.
	for s in souls:
		if s.k==id: n += s.n
	return n*(2. if spec=="collezionista" else 1.)

func pair() -> String:
	for id in SOULS:
		if souls.filter(func(s): return s.k==id and s.n<2.).size()>1: return id
	return ""

func block(id) -> String:
	if owner_ and id in ["strappo","intreccio","marea"] and not (id=="strappo"): return "Sei posseduto • Lasciala sfogare"
	if id=="intreccio":
		if souls.is_empty(): return "Non porti nessuna anima"
		if spec=="collezionista" and not SOULS.keys().all(func(x): return count(x)>0.): return "Ti serve un’anima di ogni tipo"
	if id=="fondi" and not pair(): return "Servono due anime uguali"
	if id=="libera" and souls.is_empty(): return "Non porti nessuna anima"
	if id=="riavvolgi" and last_.is_empty(): return "Non hai ancora tessuto"
	return ""

func does(id,k):
	match id:
		"strappo":
			if owner_:
				# Not his hand any more.
				match owner_:
					"ira": c.blast(c.a.at(k),3.5,1.3,"fuoco")
					"quiete":
						hit(k,.8,"gelo")
						d.hold(g,foe(k),"rallentato",3.,.5)
						c.ward(5.,6.)
					"fame":
						hit(k,1.,"morte")
						c.a.mend(0,5.)
				return
			hit(k,.75,"anima")
			take(k)
		"aizza":
			angry[k] = 3.2
			var f = foe(k)
			f.held.feroce_t = [3.,.15,3.]
			f.wait = minf(f.wait,2.)
		"quieta": pass
		"fondi":
			var id_ := pair()
			var n := 0
			for s in souls.duplicate():
				if s.k==id_ and s.n<2. and n<2:
					souls.erase(s)
					n += 1
			souls.append({"k":id_,"n":3.})
			c.fx("burst",g.hero.position,"anima",1.3)
		"marea":
			for o in c.near(g.hero.position,9.).slice(0,top()):
				hit(o,.6,"anima")
				take(o)
		"libera":
			var s: Dictionary = souls.pop_back()
			match s.k:
				"ira": for o in c.ahead(6.,.1): d.hold(g,foe(o),"stordito",1.6)
				"quiete": c.ward(16.*s.n,9.)
				"fame": c.a.mend(0,15.*s.n)
		"riavvolgi":
			for s in last_: add(s.duplicate())
			last_.clear()
		"intreccio": weave(k)

func weave(k: int):
	woven += 1
	last_ = souls.duplicate(true)
	var kinds := {}
	var n := 0.
	for s in souls:
		kinds[s.k] = true
		n += s.n
	var m := (.55+.5*n)*(1.3 if kinds.size()==3 else 1.)
	var first: String = souls[0].k
	var at: Vector3 = c.a.at(k)
	if spec=="echi":
		for s in souls:
			var plan := {"look":"spirit","left":10.,"hp":30.*s.n,"tag":"anima","tint":SOULS[s.k][2],"soul":s.k,"n_":s.n,"power":.22*s.n}
			plan.merge({"ira":{"power":.34*s.n,"every":1.},"quiete":{"guard":.3,"hp":60.*s.n},"fame":{"reach":8.,"every":1.3}}[s.k],true)
			c.summon("eco_h",plan)
		m *= .35
	match first:
		"ira": c.blast(at,4.5,1.15*m,"fuoco")
		"quiete":
			for o in c.blast(at,4.5,.8*m,"gelo"): d.hold(g,foe(o),"radicato",2.5)
			c.ward(9.*m,9.)
		"fame":
			c.fx("beam",at+Vector3.UP,"morte",1.,g.hero.position+Vector3.UP)
			hit(k,1.*m,"morte")
			c.a.mend(0,7.*m)
	for s in souls.slice(1):
		match s.k:
			"ira": c.dot(k,"ira_t",.16*s.n,5,1.,"fuoco")
			"quiete": c.ward(5.*s.n,8.)
			"fame": c.a.mend(0,4.*s.n)
	var stays = souls[0] if spec=="collezionista" else null
	souls.clear()
	if stays: souls.append(stays)

func parted(_c,m):
	if m.id=="eco_h" and m.left<=.05:
		add({"k":m.soul,"n":m.n_})

var seen_ := []
func tick(_c,dt):
	if c.trade.souls!=seen_ and not owner_:
		# The class took or wove some by itself.
		var had := souls.duplicate()
		var now: Array = c.trade.souls.duplicate()
		souls.clear()
		for i in now.size(): add(had[i] if i<had.size() and had[i].k==now[i] else {"k":now[i],"n":1.})
	for k in angry.keys():
		angry[k] -= dt
		if angry[k]<=0.: angry.erase(k)
	if owner_:
		owned -= dt
		match owner_:
			"ira": c.buff("haste.poss",.3,.25)
			"quiete": c.buff("guard.poss",.3,.35)
		if owned<=0.: owner_ = ""
	if d.fighting: c.a.mend(0,.55*count("fame")*dt)
	c.trade.souls = souls.map(func(s): return s.k)
	seen_ = c.trade.souls.duplicate()
	c.trade.blows = 0

func dealt(_f,n,_how) -> int: return int(n*(1.+.08*count("ira")))
func hurt(_f,n) -> int: return maxi(1,int(n*(1.-minf(.4,.09*count("quiete")))))
func ripe(_f) -> bool: return souls.size()>=top()

func ready_to_weave() -> bool:
	if spec=="collezionista": return SOULS.keys().all(func(x): return count(x)>0.) and souls.size()>=4
	return souls.size()>=top()

func think(f) -> Array:
	if owner_: return ["strappo","sei posseduto: sfogala"] if can("strappo") else []
	if can("libera") and souls and (g.health<40 or coming(1.2) and grave(coming(1.2)) and souls.back().k!="fame"): return ["libera","una può salvarti",true]
	if can("riavvolgi") and souls.size()<=1 and last_.size()>2: return ["riavvolgi","riprendi le anime tessute",true]
	if can("intreccio") and (ready_to_weave() or Rules.share(g,f)<.12 and souls) and spec!="posseduto": return ["intreccio","tessi le tue anime",true]
	if can("marea") and c.near(g.hero.position,9.).size()>1 and souls.size()<2: return ["marea","sono in tanti",true]
	if can("fondi") and pair() and spec!="posseduto": return ["fondi","hai due anime uguali",true]
	if spec=="posseduto":
		if souls and can("strappo"):
			var need: String = souls[0].k
			if kind(f.key)==need: return ["strappo","la stessa: ancora",true]
			if need=="quiete" and can("quieta"): return ["quieta","ti serve Quiete",true]
			if need=="ira" and can("aizza"): return ["aizza","ti serve Ira",true]
	else:
		if count("ira")<=0. and can("aizza") and g.health>60 and kind(f.key)=="fame": return ["aizza","ti serve Ira",true]
		if count("quiete")<=0. and can("quieta") and kind(f.key)=="fame": return ["quieta","ti serve Quiete",true]
	return ["strappo","adesso dà: "+SOULS[kind(f.key)][0]] if can("strappo") else []

func moment(id,f) -> String:
	var t: Array = think(f) if f else []
	return t[1] if t and t[0]==id else ""

func panel() -> Array:
	if owner_: return [gauge("Posseduto: "+SOULS[owner_][0],owned/10.,SOULS[owner_][2])]
	var list := []
	for i in top():
		if i<souls.size():
			var s: Dictionary = souls[i]
			list.append([SOULS[s.k][1],SOULS[s.k][2],"Grande" if s.n>2. else SOULS[s.k][0],1.,i==0])
		else: list.append(["","4a5a58","",1.,false])
	return [slots("",list)]

func brand(f) -> Array:
	var s: Array = SOULS[kind(f.key)]
	return [1.,s[2],"Adesso dà: "+s[0]]

# The dead still say what happened to them.
func roam(_g):
	var said := ["Qui qualcuno ha aspettato a lungo.","Qui si è combattuto, e chi ha vinto non è tornato.","Qui passa gente che non lascia ombra.","Qui una campana si sentiva ancora."]
	c.fx("ring",g.hero.position,"anima",4.)
	if souls.is_empty():
		add({"k":SOULS.keys()[randi()%3],"n":1.})
		g.say("Ascolto • %s Un’anima di %s ti segue"%[said[int(absf(g.hero.position.x+g.hero.position.z))%4],SOULS[souls[0].k][0]])
	else: g.say("Ascolto • "+said[int(absf(g.hero.position.x+g.hero.position.z))%4])
