extends "res://hearts/heart.gd"

# Chierico: he answers before the question. A seal is laid on somebody and
# waits for what it is meant for; if it comes, heaven is pleased, if it does
# not, it was for nothing. With favour he asks for something greater.
const SEALS := {
	"s_scudo":["Scudo","shield","a8c8ff","se arriva un colpo"],
	"s_vita":["Vita","heart-plus","a8f0b0","se scende sotto 75"],
	"s_ira":["Ira","flash","ffb060","se il nemico prepara qualcosa"]}
const PAGE := {
	"heart":["Sigilli","Poni un sigillo prima che serva: Scudo aspetta un colpo, Vita aspetta una ferita, Ira aspetta un lancio. Se scatta, guadagni Favore. Con il Favore chiedi un intervento."],
	"specs":{"guaritore":"Un sigillo che scatta passa subito, più debole, a chi sta peggio in quel momento.","esorcista":"Il sigillo d’Ira si pone sul nemico e scatta a ogni cosa che fa, fino a tre volte. Gli altri durano meno.","oracolo":"Chi indovina il momento vince doppio: un sigillo che scatta entro 3 secondi vale due Favori, gli altri nessuno."},
	"world":"Benedici il viaggio: i sigilli aspettano per un minuto e mezzo.",
	"res":["Devozione","candle","fff0b0","mana",3.6],
	"J":["raggio","Raggio","white-balance-sunny","ffe39a",1,"colpo",7.,0.,1.5,1.5,16.,{},[["hit",1.05,"luce"]],"Un secondo e mezzo di preghiera, da fermo.","non c’è niente da prevenire",[]],
	"K":["s_scudo","Sigillo di Scudo","shield","a8c8ff",1,"difesa",9.,3.,0.,.8,0.,{"amico":true},[],"Per 9 secondi aspetta un colpo su chi hai scelto: ne toglie più di metà e ferisce chi l’ha dato.","tra poco arriva un colpo",[]],
	"arts":[
		["s_vita","Sigillo di Vita","heart-plus","a8f0b0",2,"cura",11.,5.,0.,.8,0.,{"amico":true},[],"Per 9 secondi aspetta che la sua vita scenda sotto 75: allora cura di 24.","tra poco sarà ferito",[]],
		["castigo","Intervento: Castigo","candelabra","ffb84a",4,"fine",0.,1.,0.,1.5,18.,{},[],"Spende tutto il Favore, da 1 a 3: una colonna di luce sul nemico, sempre più forte.","chiedi il Castigo",[]],
		["rifugio","Intervento: Rifugio","church","c8e8ff",6,"difesa",0.,8.,0.,0.,0.,{},[],"Spende tutto il Favore: per 3 secondi a Favore speso, tu e i compagni subite la metà e guarite.","chiedi il Rifugio",["pericolo"]],
		["miracolo","Miracolo","creation","fff4d0",8,"slancio",0.,40.,0.,1.5,0.,{},[],"Chiede tre Favori: cura tutti di 30, restituisce la Devozione e ferisce chi vi sta intorno.","chiedi un miracolo",[]],
		["s_ira","Sigillo d’Ira","flash","ffb060",3,"controllo",9.,5.,0.,.8,0.,{},[],"Per 9 secondi aspetta che un nemico prepari un colpo o un canto: lo ferisce, e se si può lo interrompe.","sta per preparare qualcosa",[]],
		["veglia","Veglia","church","ffe8c0",10,"slancio",14.,26.,0.,.8,0.,{},[],"Poni tutti e tre i sigilli insieme.","veglia su tutto",[]]],
	"faces":{}}
var seals := []
var favour := 0
var hits := 0
var wasted := 0
var hands := 0.

func start(_c):
	seals.clear()
	favour = 0

func weapon() -> float: return .5
func known_blows() -> bool: return false
func lasts() -> float: return 6. if spec=="esorcista" else 9.

func has_(id: String) -> bool: return seals.any(func(s): return s.id==id)
func block(id) -> String:
	if id in SEALS and has_(id): return "Questo sigillo sta già aspettando"
	if id in ["castigo","rifugio"] and favour<1: return "Serve Favore • Un sigillo deve scattare"
	if id=="miracolo" and favour<3: return "Servono tre Favori"
	return ""

func lay(id: String,weak:=false,who:=-1):
	seals.append({"id":id,"left":lasts() if not (id=="s_ira" and spec=="esorcista") else 12.,"full":lasts(),"age":0.,"who":d.helped(g) if who<0 else who,"weak":weak,"n":3 if id=="s_ira" and spec=="esorcista" else 1})
	var at: Vector3 = c.a.mate_at(seals.back().who)
	c.fx("column",at,"luce",.6)

func trigger(s: Dictionary,f=null):
	hits += 1
	var m := .5 if s.weak else 1.
	if spec=="oracolo": favour = mini(3,favour+(2 if s.age<=3. else 0))
	elif not s.weak: favour = mini(3,favour+1)
	say("Sigillo di "+SEALS[s.id][0],SEALS[s.id][2])
	s.n -= 1
	if s.n<=0: seals.erase(s)
	match s.id:
		"s_scudo": if f: hit(f.key,.75*m,"luce")
		"s_vita": c.aid(s.who,24.*m,"luce")
		"s_ira":
			if f:
				c.fx("column",f.actor.position,"luce",1.2)
				hit(f.key,(.95 if spec!="esorcista" else .8)*m,"luce")
				if g.foes.has(f.key) and f.singing() and not f.firm: d.cut(g,f)
	if spec=="guaritore" and not s.weak and s.id!="s_ira": lay(s.id,true,c.weakest(16.))

func does(id,k):
	match id:
		"s_scudo","s_vita","s_ira": lay(id)
		"castigo":
			var n := favour
			favour = 0
			c.fx("column",c.a.at(k),"luce",1.+.5*n)
			hit(k,.5+1.*n,"luce")
		"rifugio":
			c.rally("guard.rifugio",3.*favour,.5,12.)
			c.rally("regen.rifugio",3.*favour,3.,12.)
			favour = 0
		"miracolo":
			favour = 0
			c.aid_all(30.,20.,"luce")
			d.fill(g,45.)
			c.blast(g.hero.position,8.,1.8,"luce",1.)
		"veglia":
			for s in SEALS: if not has_(s): lay(s)

func hurt(f,n) -> int:
	for s in seals.duplicate():
		if s.id=="s_scudo" and s.who==0 and (n>=5 or f.get("light")!=true):
			trigger(s,f)
			return maxi(1,int(n*(.4 if not s.weak else .7)))
	return n

var known_ := {}
func tick(_c,dt):
	for s in seals.duplicate():
		s.left -= dt
		s.age += dt
		if s.left<=0.:
			seals.erase(s)
			wasted += 1
			continue
		if s.id=="s_vita" and c.a.mate_life(s.who if Rules.standing(g,s.who) else 0)<75.: trigger(s)
	for f in fighters(20.):
		var on_: bool = f.wind>.15 and f.wind<f.duration*.8
		if on_ and not known_.get(f.key,false):
			known_[f.key] = true
			for s in seals.duplicate():
				if s.id=="s_ira":
					trigger(s,f)
					break
		elif f.wind<=0.: known_[f.key] = false

func ripe(_f) -> bool: return favour>=3

func think(f) -> Array:
	if not d.casting.is_empty(): return [null,"Resta fermo finché preghi"]
	var worst: float = c.a.mate_life(c.weakest(16.))
	if can("rifugio") and (coming(1.2) and grave(coming(1.2)) or worst<42.): return ["rifugio","chiedi il Rifugio",true]
	if can("miracolo") and (worst<72. or d.energy<45. or fighters(8.).size()>1): return ["miracolo","chiedi un miracolo",true]
	if can("castigo") and (favour>=3 or favour and Rules.share(g,f)<.2): return ["castigo","chiedi il Castigo",true]
	if can("veglia") and seals.is_empty(): return ["veglia","veglia su tutto",true]
	if spec=="oracolo":
		# He waits: a seal laid too early is worth nothing.
		if can("s_scudo") and (Rules.quarry(g,f)==0 and gap(f)<6. and f.beat<1.6 or coming(2.4)): return ["s_scudo","adesso: il colpo sta arrivando",true]
		if can("s_ira") and f.wind<=0. and f.wait<2.2: return ["s_ira","adesso: sta per cominciare",true]
		if can("s_vita") and worst<83. and worst>30.: return ["s_vita","adesso: scenderà presto",true]
		return ["raggio","aspetta il momento giusto"] if can("raggio") else []
	if can("s_ira") and f.wind<=0. and (f.wait<3.5 or spec=="esorcista" or f.wait>50.): return ["s_ira","sta per preparare qualcosa",true]
	if can("s_scudo") and (Rules.quarry(g,f)==0 and gap(f)<6. and f.beat<2. or c.a.menaced() or coming(4.)): return ["s_scudo","tra poco arriva un colpo",true]
	if can("s_vita") and worst<92. and worst>30.: return ["s_vita","tra poco sarà ferito",true]
	return ["raggio","non c’è niente da prevenire"] if can("raggio") else []

# Healing afterwards is for when the seals were not enough.
func shy(key) -> bool: return key==KEY_5 and c.a.mate_life(c.weakest(14.))>48.

func moment(id,f) -> String:
	var t: Array = think(f) if f else []
	return t[1] if t and t[0]==id else ""

func panel() -> Array:
	var list := []
	for id in SEALS:
		if not knows(id): continue
		var s: Array = seals.filter(func(x): return x.id==id)
		list.append([SEALS[id][1],SEALS[id][2],SEALS[id][0],s[0].left/s[0].full if s else 1.,not s.is_empty()])
	return [dots("Favore",favour,3,"ffe39a"),slots("",list)]

# A blessing that waits for the next danger.
func roam(_g):
	c.ward(18.,90.)
	for id in SEALS: if knows(id) and not has_(id):
		lay(id)
		seals.back().left = 90.
		seals.back().full = 90.
	g.say("Benedizione del viaggio • I tuoi sigilli aspettano il prossimo scontro, per un minuto e mezzo")
