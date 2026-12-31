extends "res://hearts/heart.gd"

# Forgiatore: he builds, then works what he has built. A construct is a model
# and a rune; the hammer beside it makes it act at once and heats it. Hot is
# better, too hot bursts: he goes round his machines all the time.
const MODELS := {"torre":["Torre","lighthouse-on","turret"],"baluardo":["Baluardo","castle","turret"],"maglio":["Maglio","anvil","turret"]}
const RUNE := [["Brace","fuoco","ff8a4a"],["Brina","gelo","9adcff"],["Tuono","fulmine","ffe86a"]]
const PAGE := {
	"heart":["Officina","Costruisci scegliendo modello e runa, poi martella accanto alla costruzione: agisce subito e si scalda. Fra 60 e 90 di calore vale il doppio; a 100 scoppia. Falle raffreddare a turno."],
	"specs":{"artificiere":"Tre costruzioni invece di due. A 100 di calore non si perdono: scoppiano sui nemici e puoi ricostruire subito.","runista":"Due costruzioni con rune diverse creano una Reazione a ogni martellata: Brace e Brina accecano, Brace e Tuono esplodono, Brina e Tuono bloccano.","corazza":"La costruzione la indossi: una sola, e te la porti addosso. Il calore è il tuo, e i colpi che prendi ti scaldano."},
	"world":"Ripari arma e armatura: valgono il 6% in più per 2 minuti.",
	"res":["Fiato di mantice","anvil","ffa040","energia",8.],
	"J":["martella","Martella","hammer","ffb060",1,"colpo",8.,0.,0.,1.5,3.6,{},[],"Colpisci il nemico. Se una costruzione è entro 5 metri agisce subito e si scalda di 18.","martella accanto alla costruzione",[]],
	"K":["costruisci","Costruisci","cog","ffc070",1,"slancio",18.,3.,.6,.8,0.,{},[],"Una costruzione accanto a te, col modello e la runa scelti. Al massimo due.","ti manca una costruzione",[]],
	"arts":[
		["modello","Cambia modello","sync","ffd8a0",2,"slancio",0.,.5,0.,0.,0.,{},[],"Torre spara, Baluardo ti copre, Maglio schiaccia chi è vicino. Vale per la prossima costruzione.","scegli il prossimo modello",[]],
		["runa_f","Cambia runa","diamond-stone","ffb8ff",4,"slancio",4.,3.,0.,0.,0.,{},[],"Brace brucia, Brina rallenta, Tuono salta. Cambia la runa della costruzione più vicina e della prossima.","cambia runa",[]],
		["raffredda","Tempra","water","9adcff",6,"difesa",0.,12.,0.,0.,0.,{},[],"Raffreddi tutto di colpo: il calore perso diventa uno scudo, e il vapore acceca chi è vicino.","troppo calde: temprale",["pericolo"]],
		["circuito","Circuito","link-variant","ffe39a",8,"slancio",20.,30.,0.,1.5,0.,{},[],"Per 9 secondi una corrente unisce te e le costruzioni: ferisce chi la attraversa.","chiudi il circuito",[]],
		["piazza","Sposta l’officina","map-marker-path","e0c8a0",3,"controllo",8.,8.,0.,0.,0.,{},[],"Tutte le costruzioni vengono dove sei, e chi si trova in mezzo viene spinto via.","porta qui l’officina",[]],
		["sfiato","Sfiato","flare","ff7040",10,"fine",12.,6.,0.,1.5,0.,{},[],"La costruzione più calda scarica tutto sui nemici intorno: più era calda, più ferisce. Resta in piedi, fredda.","è rovente: scaricala",[]]],
	"faces":{}}
var model := "torre"
var rune := 0
var current := 0.
var beat_ := 0.
var built := 0
var bursts := 0
var worked := 0
var own := {}

func start(_c):
	model = "torre"
	rune = 0
	current = 0.
	own = {}

func weapon() -> float: return .7
func most() -> int: return 3 if spec=="artificiere" else 2
func works() -> Array:
	if spec=="corazza": return [own] if own else []
	# A turret of the class is a machine like the others, and heats as they do.
	for m in c.company("torretta"):
		if not m.has("heat"): m.merge({"heat":0.,"model":"torre","rune":maxi(0,c.trade.rune),"gap":INF})
	return c.company("opera_f")+c.company("torretta")

func block(id) -> String:
	if id in ["circuito","sfiato","raffredda","piazza"] and works().is_empty(): return "Prima costruisci"
	if id=="piazza" and spec=="corazza": return "L’officina è già addosso a te"
	return ""

func close(r:=5.) -> Array: return works().filter(func(m): return spec=="corazza" or flat(m.pos-g.hero.position).length()<r)
func hot(m) -> bool: return m.heat>=60. and m.heat<100.
func hottest():
	var best = null
	for m in works(): if not best or m.heat>best.heat: best = m
	return best

func does(id,k):
	match id:
		"costruisci":
			built += 1
			if spec=="corazza":
				own = {"heat":20.,"model":model,"rune":rune,"pos":g.hero.position,"n":0}
				c.ward(12.,9.)
				return
			while works().size()>=most(): c.minions.erase(works()[0])
			var m: Dictionary = c.summon("opera_f",{"look":"turret","pos":spot(g.hero.position+g.facing.rotated(Vector3.UP,1.5 if built%2 else -1.5)*1.7),"left":9999.,"hp":70.,"still":true,"idle":true,"power":0.,"tag":RUNE[rune][1],"tint":RUNE[rune][2],"size":{"torre":1.,"baluardo":1.15,"maglio":.85}[model]})
			m.heat = 0.
			m.model = model
			m.rune = rune
			m.gap = 1.5
		"martella":
			hit(k,.85,"ferro")
			var list := close()
			for m in list: heat(m,18.,k)
			if spec=="runista" and list.size()>1 and list[0].rune!=list[1].rune: react(list[0].rune+list[1].rune,c.a.at(k))
		"modello":
			model = MODELS.keys()[(MODELS.keys().find(model)+1)%3]
			if spec=="corazza" and own: own.model = model
			say("Modello: "+MODELS[model][0],"ffd8a0")
		"runa_f":
			rune = (rune+1)%3
			var list := close(99.)
			list.sort_custom(func(a,b): return flat(a.pos-g.hero.position).length()<flat(b.pos-g.hero.position).length())
			if list:
				list[0].rune = rune
				list[0].tint = RUNE[rune][2]
			say("Runa di "+RUNE[rune][0],RUNE[rune][2])
		"raffredda":
			var n := 0.
			for m in works():
				n += m.heat
				m.heat = 0.
			c.ward(6.+n*.2,9.)
			c.fx("ring",g.hero.position,"gelo",4.)
			for f in fighters(4.5): d.hold(g,f,"accecato",2.)
		"circuito": current = 9.
		"piazza":
			var i := 0
			for m in works():
				m.pos = spot(g.hero.position+g.facing.rotated(Vector3.UP,1.3-2.6*i)*2.)
				i += 1
			for f in fighters(4.): c.push(f.key,g.hero.position,2.5)
		"sfiato":
			var m: Dictionary = hottest()
			c.blast(m.pos if spec!="corazza" else g.hero.position,5.5,.5+m.heat*.028,RUNE[m.rune][1],.4)
			m.heat = 0.

func react(sum: int,at: Vector3):
	c.fx("burst",at,"arcano",1.8)
	var keys: Array = c.near(at,4.5)
	match sum:
		1: for o in keys:
			hit(o,.4,"gelo")
			d.hold(g,foe(o),"accecato",2.)
			d.hold(g,foe(o),"fiacco_t",4.,.2)
		2: for o in keys: hit(o,.95,"fuoco")
		3: for o in keys:
			hit(o,.6,"fulmine")
			d.hold(g,foe(o),"radicato",1.6)

func heat(m: Dictionary,n: float,k: int):
	worked += 1
	m.heat += n
	act_(m,k,1.)
	if m.heat>=100.: burst(m)

func burst(m: Dictionary):
	bursts += 1
	var at: Vector3 = m.pos if spec!="corazza" else g.hero.position
	c.blast(at,5.,2.6 if spec=="artificiere" else 1.4,"fuoco",.6)
	say("Scoppia!","ff5a2a")
	if spec=="artificiere": g.echo = 0.
	elif spec=="corazza":
		c.pay(14.)
		own = {}
		return
	else: if flat(at-g.hero.position).length()<5.: c.pay(8.)
	c.minions.erase(m)

# What a machine does, by itself or under the hammer.
func act_(m: Dictionary,k: int,part: float):
	var at: Vector3 = m.pos if spec!="corazza" else g.hero.position
	var p := part*(2. if hot(m) else 1.)
	var list: Array = c.near(at,12. if m.model=="torre" else 5.)
	if m.model=="baluardo":
		c.ward(3.2*p,8.)
		for f in fighters(5.): if part>=1.: d.hold(g,f,"fiacco_t",2.5,.12)
	if list.is_empty(): return
	if not k in list: k = list[0]
	match m.model:
		"torre":
			c.fx("bolt",at+Vector3.UP,RUNE[m.rune][1],.8,c.a.at(k))
			mark_(k,.55*p,m.rune)
		"maglio": for o in list.slice(0,5): mark_(o,.5*p,m.rune)
		"baluardo": mark_(k,.22*p,m.rune)

func mark_(k: int,m: float,r: int):
	hit(k,m,RUNE[r][1])
	match r:
		0: c.dot(k,"brace_f",.05+m*.12,4,1.,"fuoco")
		1: if foe(k): d.hold(g,foe(k),"rallentato",2.5,.35)
		2: for o in c.near(c.a.at(k),5.): if o!=k:
			hit(o,m*.6,"fulmine")
			return

func tick(_c,dt):
	var top_ = hottest()
	c.pool = minf(99.,top_.heat) if top_ else 0.
	if spec=="corazza":
		if own:
			own.pos = g.hero.position
			own.heat = maxf(0.,own.heat-(4. if d.fighting else 12.)*dt)
			own.n += dt
			if own.n>=2. and d.fighting:
				own.n = 0.
				act_(own,c.a.chosen(),.6)
	else:
		for m in works():
			m.heat = maxf(0.,m.heat-(5. if d.fighting else 15.)*dt)
			m.gap -= dt
			if flat(m.pos-g.hero.position).length()>28.:
				c.minions.erase(m)
			elif m.gap<=0. and d.fighting:
				m.gap = 2.2
				m.act = .4
				act_(m,c.a.chosen(),.6)
	if current>0.:
		current -= dt
		beat_ -= dt
		if beat_<=0.:
			beat_ = 1.
			var points: Array = [g.hero.position]+works().map(func(m): return m.pos)
			for i in points.size():
				var a: Vector3 = points[i]
				var b: Vector3 = points[(i+1)%points.size()]
				if a.distance_to(b)<.5: continue
				c.fx("beam",a+Vector3.UP,"fulmine",.5,b+Vector3.UP)
				for f in fighters(20.):
					if flat(Geometry3D.get_closest_point_to_segment(f.actor.position,a,b)-f.actor.position).length()<1.9: hit(f.key,.5,"fulmine")
			if spec=="corazza": for f in fighters(4.): hit(f.key,.6,"fulmine")

func hurt(_f,n) -> int:
	if spec=="corazza" and own:
		own.heat += n*.9
		if own.heat>=100.: burst(own)
		return maxi(1,int(n*(.72 if own else 1.)))
	return n

func ripe(_f) -> bool: return works().any(func(m): return hot(m))

func think(f) -> Array:
	var list := works()
	var m = hottest()
	var danger = coming(1.4)
	if m and m.heat>78. and spec!="artificiere":
		if can("sfiato"): return ["sfiato","è rovente: scaricala",true]
		if can("raffredda"): return ["raffredda","troppo calde: temprale",true]
	if can("raffredda") and danger and m and m.heat>45.: return ["raffredda","il calore diventa scudo",true]
	if list.size()<(1 if spec=="corazza" else most()):
		# A tower first, then what is missing.
		var want := "maglio" if spec in ["runista","corazza"] and list.is_empty() else ("torre" if list.is_empty() or list.size()>1 else ("baluardo" if g.health<70 or fighters(8.).size()<2 else "maglio"))
		if model!=want and can("modello"): return ["modello","ti serve: "+MODELS[want][0],true]
		if spec=="runista" and list and list[0].rune==rune and can("runa_f"): return ["runa_f","un’altra runa: fa Reazione",true]
		if can("costruisci") and not danger: return ["costruisci","ti manca una costruzione",true]
	if can("circuito") and list.size()>=(1 if spec=="corazza" else 2): return ["circuito","chiudi il circuito",true]
	if list and close().is_empty() and can("piazza"): return ["piazza","porta qui l’officina",true]
	if can("martella"):
		if m and m.heat>=82. and spec!="artificiere" and close(): return [null,"Lascia che si raffreddi"]
		return ["martella","rovente: vale il doppio" if m and hot(m) else "martella accanto alla costruzione"]
	return []

func moment(id,f) -> String:
	var t: Array = think(f) if f else []
	return t[1] if t and t[0]==id else ""

func panel() -> Array:
	var rows := []
	for m in works(): rows.append(gauge("%s di %s"%[MODELS[m.model][0],RUNE[m.rune][0]],m.heat/100.,"ff5a2a" if m.heat>=60. else RUNE[m.rune][2],"",[[.6,.9,"ffe39a"]]))
	if rows.size()<(1 if spec=="corazza" else most()): rows.append(words("Prossima: %s di %s"%[MODELS[model][0],RUNE[rune][0]],"d8b890"))
	return rows

# The gear is mended where he stands.
func roam(_g):
	c.fx("spark",g.hero.position+g.facing,"fuoco",1.4)
	c.buff("might.affilato",120.,.06)
	c.buff("guard.rattoppo",120.,.06)
	g.say("Forgia da campo • Per 2 minuti arma e armatura valgono il 6% in più")
