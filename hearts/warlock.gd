extends "res://hearts/heart.gd"

# Warlock: he fights on credit. A pact gives now and asks later, with interest;
# every one has its hour. Paying in the last moments pleases the patron, letting
# it lapse costs life. The skill is in owing much and never too long.
const PACTS := {
	"potere":["Potere","flash","9a6aff",12.,42.,"52 Potere subito"],
	"scudo":["Scudo","shield","8fb0ff",14.,34.,"uno scudo da 34"],
	"forza":["Forza","skull","ff6a8a",13.,46.,"un terzo di danni in più per 10 secondi"]}
const PAGE := {
	"heart":["Patti","Prendi adesso e paga dopo: potere, scudo, forza. Ogni patto ha una scadenza e gli interessi crescono. Pagalo negli ultimi 4 secondi e il patrono ti premia; lascialo scadere e paghi con la vita."],
	"specs":{"abisso":"Un patto scaduto apre un abisso di tentacoli: ti costa vita, ma divora chi ti sta intorno. A volte conviene non pagare.","demone":"Un famiglio fa da garante: più patti hai, più è feroce. Sacrificalo e ne cancella uno intero.","occhio":"Il patrono guarda, e chiede. Fai ciò che vuole in tempo e cancella lui il patto più vecchio."},
	"world":"Firmi un patto in anticipo: uno scudo adesso, il conto nel prossimo scontro.",
	"res":["Potere","flash","9a6aff","energia",5.],
	"J":["folgore","Folgore occulta","flash","b080ff",1,"colpo",14.,0.,1.5,1.5,18.,{},[],"Un secondo e mezzo da fermo. Per ogni patto aperto ferisce il 15% in più.","i patti ti rendono forte",[]],
	"K":["potere","Patto di potere","hand-coin","9a6aff",1,"slancio",0.,2.,0.,0.,0.,{},[],"Subito 52 Potere. Entro 12 secondi ne devi 42, più gli interessi.","ti serve Potere: prendilo a prestito",[]],
	"arts":[
		["paga","Salda","scale-balance","ffe39a",2,"cura",0.,.5,0.,0.,0.,{},[],"Paghi il patto più vicino alla scadenza. Negli ultimi 4 secondi il patrono apprezza: 12 vita e la prossima Folgore è immediata.","saldalo adesso",[]],
		["maledizione","Usura","pentagram","c070ff",4,"segno",8.,0.,0.,1.5,20.,{},[["dot","maledizione",.2,10,1.5,"ombra"]],"Per 15 secondi il nemico si consuma, e ogni morso abbassa di 2 ciò che devi.","fai pagare lui",["fuori:maledizione:3"]],
		["scudo","Patto di scudo","shield","8fb0ff",6,"difesa",0.,12.,0.,0.,0.,{},[],"Subito uno scudo da 34. Entro 14 secondi ne devi 34 di Potere.","prendi uno scudo a prestito",["pericolo"]],
		["forza","Patto di forza","skull","ff6a8a",8,"slancio",0.,18.,0.,0.,0.,{},[],"Per 10 secondi ferisci un terzo in più. Entro 13 secondi devi 46 Potere.","prendi forza a prestito",[]],
		["cedi","Cedi il debito","script-text","ff9ac0",5,"fine",0.,16.,0.,1.5,16.,{},[],"Il patto più caro passa al nemico: lo ferisce per quanto dovevi, e lo spaventa.","lascia che paghi lui",[]],
		["rinnova","Rinnova","sync","a8a0c0",10,"controllo",0.,20.,0.,0.,0.,{},[],"Tutte le scadenze si spostano di 6 secondi. Gli importi crescono di un quarto.","guadagna tempo",[]]],
	"faces":{}}
var loans := []
var pleased := 0
var lapsed := 0
var paid_ := 0
var quick_ := false
var wish := {}
var wish_wait := 6.
var seen_ := Vector3.INF

func start(_c):
	loans.clear()
	quick_ = false
	wish = {}

func weapon() -> float: return .5
func known_blows() -> bool: return false
func cast_time(id,n) -> float: return 0. if id=="folgore" and quick_ else n
func open() -> int: return loans.size()

func soonest():
	var best = null
	for l in loans:
		if not best or l.left<best.left: best = l
	return best

func block(id) -> String:
	if id in PACTS:
		if loans.size()>=3: return "Tre patti sono già troppi"
		if loans.any(func(l): return l.id==id): return "Questo patto è ancora aperto"
	if id=="paga":
		var l = soonest()
		if not l: return "Non devi nulla a nessuno"
		if d.energy<l.due and not (spec=="demone" and c.company("garante")): return "Servono %d Potere"%ceili(l.due)
	if id in ["cedi","rinnova"] and loans.is_empty(): return "Non hai debiti"
	return ""

func borrow(id: String):
	loans.append({"id":id,"left":PACTS[id][3],"full":PACTS[id][3],"due":PACTS[id][4]})
	c.fx("ring",g.hero.position,"ombra",1.6)
	if spec=="demone" and c.company("garante").is_empty(): c.summon("garante",{"look":"imp","left":9999.,"hp":40.,"reach":9.,"power":.2,"every":1.2,"tag":"fuoco","tint":"ff7a5a","size":.6})

func does(id,k):
	match id:
		"folgore":
			quick_ = false
			c.fx("bolt",g.hero.position+Vector3.UP,"ombra",1.1,c.a.at(k))
			hit(k,1.25*(1.+.15*open()),"ombra")
			ask("folgore")
		"potere":
			borrow(id)
			d.energy = minf(100.,d.energy+52.)
		"scudo":
			borrow(id)
			c.ward(34.,12.)
		"forza":
			borrow(id)
			c.buff("might.patto",10.,.33)
		"paga": settle()
		"cedi":
			var l = null
			for o in loans:
				if not l or o.due>l.due: l = o
			loans.erase(l)
			hit(k,.6+l.due*.034,"ombra")
			d.hold(g,foe(k),"impaurito",3.)
		"rinnova":
			for l in loans:
				l.left += 6.
				l.due *= 1.25

func settle():
	var l = soonest()
	var good: bool = l.left<4.
	if spec=="demone" and c.company("garante") and d.energy<l.due:
		var m: Dictionary = c.company("garante")[0]
		c.part(m)
		c.blast(m.pos,4.5,1.5,"fuoco",.4)
	else: d.energy = maxf(0.,d.energy-l.due)
	loans.erase(l)
	paid_ += 1
	c.pool = maxf(0.,c.pool-25.)
	if good:
		pleased += 1
		quick_ = true
		c.heal(12.)
		c.buff("might.favore",6.,.15)
		say("Il patrono apprezza","c0a0ff")
	else: say("Saldato","ffe39a")

func tick(_c,dt):
	# The old debt of the class is written in the same book.
	if not d.fighting:
		for l in loans: l.left = maxf(l.left,3.)
		if d.calm>6.: loans.clear()
		return
	for l in loans.duplicate():
		l.left -= dt
		l.due += dt*.8
		if l.left<=0.:
			loans.erase(l)
			lapsed += 1
			c.pay(l.due*.42)
			say("Scaduto","ff5a6a")
			c.fx("burst",g.hero.position,"ombra",2.)
			if spec=="abisso":
				c.zone("abisso_z",g.hero.position,5.5,6.,1.,"vuoto")
				c.heal(6.)
	for m in c.company("garante"): m.power = .2+.18*open()
	if spec=="occhio": gaze(dt)

func wounded(_c,_k,_n,_tag):
	if c.by=="maledizione":
		for l in loans: l.due = maxf(5.,l.due-2.)

func pulse(_c,z,keys):
	if z.id=="abisso_z":
		for k in keys:
			hit(k,.55,"vuoto")
			c.pull(k,z.pos,1.)

const WISHES := {"fermo":["Vuole che tu resti fermo 3 secondi",3.],"folgore":["Vuole due Folgori",2.],"sangue":["Vuole che tu sia colpito",1.]}
func gaze(dt: float):
	if not wish:
		wish_wait -= dt
		if wish_wait<=0. and loans:
			var id: String = WISHES.keys()[randi()%3]
			wish = {"id":id,"n":WISHES[id][1],"left":10.}
		return
	wish.left -= dt
	if wish.id=="fermo": wish.n = 3. if g.travel().length()>.05 else wish.n-dt
	if wish.n<=0.:
		wish = {}
		wish_wait = 6.
		if loans:
			loans.erase(soonest())
			pleased += 1
			quick_ = true
			say("L’Occhio è sazio","c0a0ff")
	elif wish.left<=0.:
		wish = {}
		wish_wait = 6.
		for l in loans: l.due += 8.
		say("L’Occhio è deluso","ff9a9a")

func ask(what: String):
	if wish and wish.id==what: wish.n -= 1.

func hurt(_f,n) -> int:
	ask("sangue")
	return n

func ripe(_f) -> bool: return open()>=2

func think(f) -> Array:
	if not d.casting.is_empty(): return [null,"Resta fermo finché lanci"]
	var l = soonest()
	if can("scudo") and (coming(1.4) or g.health<50): return ["scudo","prendi uno scudo a prestito",true]
	if l and l.left<4.:
		if can("paga") and not (spec=="abisso" and g.health>70 and fighters(5.).size()>0): return ["paga","saldalo adesso: il patrono apprezza",true]
		if can("cedi") and d.energy<l.due: return ["cedi","lascia che paghi lui",true]
		if can("rinnova") and d.energy<l.due: return ["rinnova","guadagna tempo",true]
	if can("maledizione") and d.left_on(g,f.key,"maledizione")<3.: return ["maledizione","fai pagare lui",true]
	if can("forza") and Rules.share(g,f)>.3: return ["forza","prendi forza a prestito",true]
	if can("potere") and d.energy<45.: return ["potere","ti serve Potere: prendilo a prestito",true]
	if can("cedi") and loans.any(func(o): return o.due>44.) and loans.size()>1: return ["cedi","lascia che paghi lui"]
	# Something must be left to pay with.
	if l and l.left<6.5 and d.energy<l.due+14.: return [null,"Tieni il Potere: tra poco scade un patto"]
	return ["folgore","i patti ti rendono forte" if open() else "colpisci"] if can("folgore") else []

func moment(id,f) -> String:
	var t: Array = think(f) if f else []
	return t[1] if t and t[0]==id else ""

func panel() -> Array:
	var rows := []
	if wish: rows.append(words("%s • %.0f s"%[WISHES[wish.id][0],wish.left],"c0a0ff"))
	var list := []
	for l in loans: list.append([PACTS[l.id][1],PACTS[l.id][2],"%d • %ds"%[ceili(l.due),ceili(l.left)],l.left/l.full,l.left<4.])
	if list: rows.append(slots("",list))
	elif not rows: rows.append(words("Nessun patto","8a80a0"))
	return rows

# A pact signed before the fight.
func roam(_g):
	if loans.size()>=2:
		g.say("Patto anticipato • Ne hai già due")
		return
	d.calm = 0.
	borrow("scudo" if not loans.any(func(l): return l.id=="scudo") else "forza")
	c.ward(34.,60.)
	g.say("Patto anticipato • Uno scudo da 34 adesso, il conto arriva nel prossimo scontro")
