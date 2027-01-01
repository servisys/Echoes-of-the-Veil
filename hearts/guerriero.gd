extends "res://hearts/heart.gd"

# Guerriero: posture. It waits for the blow of the enemy and answers it. A
# parry is a moment, not a shield: well timed it breaks the balance of whoever
# strikes and opens the riposte, thrown at random it leaves him uncovered.
#   poise    what an enemy has lost of its balance, 0 to 100
#   broken   seconds in which it has none: everything hurts, and the Affondo ends it
const WINDOW := .75
const PAGE := {
	"heart":["Equilibrio","Aspetta il colpo del nemico e paralo all’ultimo istante. Ogni parata gli toglie Equilibrio: quando cade, è tuo."],
	"specs":{"bastione":"Le parate mettono da parte il Peso dei colpi fermati, fino a 60. L’Affondo lo libera tutto in un’onda.","maestro":"Il nemico scopre un lato alla volta. La mossa giusta su quel lato gli toglie il doppio dell’Equilibrio.","condottiero":"Più nemici guardano te, più colpisci forte. L’Equilibrio che togli a uno passa per metà agli altri che ti guardano."},
	"world":"Sfidi un nemico che non ti ha visto: accetta, e viene da solo.",
	"res":["Furia","flare","e8503a","furia",0.],
	"J":["scudata","Scudata","shield","eb984b",1,"colpo",0.,0.,0.,1.5,3.2,{},[["hit",.75,"ferro"],["energia",10.]],"Un colpo di scudo: 10 Furia, e toglie Equilibrio al nemico.","consuma il suo Equilibrio",[]],
	"K":["parata","Parata","shield-sun","ffe08a",1,"difesa",0.,2.6,0.,0.,0.,{},[],"Per tre quarti di secondo fermi il prossimo colpo, di qualunque forza: 20 Furia, e il nemico perde molto Equilibrio. A vuoto perdi 15 Furia e resti scoperto.","sta per colpire",[]],
	"arts":[
		["contrattacco","Contrattacco","sword-cross","ffce5a",2,"fortuna",0.,0.,0.,1.,3.6,{"only":true},[["hit",1.9,"ferro"]],"Solo subito dopo una parata riuscita: rispondi gratis e gli togli altro Equilibrio.","hai parato: rispondi",[]],
		["affondo","Affondo","fencing","ff8a5a",4,"fine",30.,0.,0.,1.5,3.4,{},[],"Spende 30 Furia. Su chi ha perso l’Equilibrio è un’esecuzione: tre volte più forte, e lo fa rialzare.","ha perso l’Equilibrio",[]],
		["guardia","Guardia alta","castle","c8d0dc",6,"difesa",0.,22.,0.,0.,0.,{"channel":4.,"every":1.,"moving":true},[],"Per 4 secondi, anche camminando, subisci il 65% in meno e ogni colpo fermato toglie Equilibrio. Intanto non attacchi.","troppi colpi per pararli",["pericolo"]],
		["grido","Grido di sfida","bell-ring","ff7a4a",8,"provoca",0.,30.,0.,0.,0.,{},[],"Tutti entro 10 metri guardano te per 4 secondi: 12 Furia per ognuno, e nessuno può più ignorarti.","chiamali su di te",["folla:2"]],
		["provoca","Provocazione","drama-masks","ffb074",3,"provoca",0.,9.,0.,0.,20.,{},[["provoca"]],"Il nemico guarda solo te per 4 secondi e perde un quinto dell’Equilibrio.","sta andando addosso a un compagno",["altrui"]],
		["spazzata","Spazzata di scudo","sync","e8c090",10,"folla",20.,10.,0.,1.5,0.,{"span":4.},[["cone",4.,-.2,.8,"ferro"]],"Colpisce chi hai davanti e toglie Equilibrio a tutti.","sono in due o più davanti a te",["folla:2"]]],
	"faces":{"sbilanciato":["Sbilanciato","flash","ffe07a"]}}
# With few keys the blow under the thumb is the answer, as long as it is open,
# and the parry forgives a slower hand.
func guise(r: Array) -> Array:
	return PAGE.arts[0] if r[0]=="scudata" and d.procs.has("contrattacco") and d.few(g) else r
const EASY_WINDOW := 1.1
const EMPTY := 5.
func wide() -> float: return EASY_WINDOW if d.strict(g) else WINDOW
# Only the blows one can see being prepared are worth a light.
func blow_in() -> float:
	if not d.few(g): return super.blow_in()
	var f = coming(3.)
	return f.wind if f else INF
const SIDES := [["alto","scudata"],["basso","spazzata"],["al petto","affondo"]]
var poise := {}
var broken := {}
var window := 0.
var weight := 0.
var parried := 0
var missed := 0
var side := 0
var turn := 0.

func start(_c):
	poise.clear()
	broken.clear()
	window = 0.
	weight = 0.

func weapon() -> float: return .8

func tick(_c,dt):
	for k in poise.keys():
		if not g.foes.has(k):
			poise.erase(k)
		elif not broken.has(k):
			poise[k] = maxf(0.,poise[k]-dt*1.6)
	for k in broken.keys():
		broken[k] -= dt
		if broken[k]<=0. or not g.foes.has(k):
			broken.erase(k)
			poise.erase(k)
	turn += dt
	if turn>5.:
		turn = 0.
		side = (side+1)%3
	if window>0.:
		window -= dt
		if window<=0.:
			# Nothing came: the guard was opened for nobody.
			missed += 1
			if d.strict(g):
				# Too early: the next one has to wait a little, and that is all.
				d.rests.parata = EMPTY
				d.fulls.parata = EMPTY
				g.echo = EMPTY
				d.refused_ = "Parata troppo presto"
				d.refused_wait = 1.6
				return
			d.fill(g,-15.)
			c.buff("frail.scoperto_g",2.,.25)
			say("A vuoto","ff9a7a")
			if d.few(g):
				d.refused_ = "Parata a vuoto: premila quando si accende"
				d.refused_wait = 2.

func unbalance(f,n: float,first:=true):
	if not f or broken.has(f.key) or not g.foes.has(f.key):
		return
	if spec=="condottiero" and first:
		for o in fighters(12.):
			if o!=f and Rules.quarry(g,o)==0:
				unbalance(o,n*.5,false)
	poise[f.key] = minf(100.,poise.get(f.key,0.)+n*(.6 if boss(f) else 1.))
	if poise[f.key]>=100.:
		broken[f.key] = 6. if not boss(f) else 5.
		f.held.scoperto = [broken[f.key],1.,broken[f.key]]
		if not boss(f):
			d.hold(g,f,"stordito",2.5)
		elif f.wind>0. and not grave(f):
			f.stagger()
		g.heft.star(g.land,f.actor.position+Vector3.UP*1.4,Color("ffe07a"),3.2)
		pop(f,"Sbilanciato!","ffe07a")

func right(id: String) -> float:
	return 2. if spec=="maestro" and SIDES[side][1]==id else 1.

func does(id,k):
	var f = foe(k)
	match id:
		"scudata": unbalance(f,11.*right(id))
		"parata": window = wide()+(.25 if spec=="bastione" else 0.)
		"contrattacco": unbalance(f,16.)
		"affondo":
			var open: bool = broken.has(k)
			hit(k,1.25*(3. if open else 1.),"ferro")
			if open:
				g.heft.kick(g.camera,.6,g.facing)
				broken.erase(k)
				poise.erase(k)
				if f:
					f.held.erase("scoperto")
			else:
				unbalance(f,14.*right(id))
			if weight>0.:
				c.blast(g.hero.position,5.,weight*.035,"ferro")
				weight = 0.
		"grido":
			for o in fighters(10.):
				Rules.provoke(g,o,0)
				d.fill(g,12.)
				pop(o,"Sfidato","ffb074")
			c.fx("ring",g.hero.position,"ferro",10.)
		"provoca": unbalance(f,20.)
		"spazzata":
			for o in c.ahead(4.,-.2):
				unbalance(foe(o),18.*right(id))

func hurt(f,n) -> int:
	if window>0.:
		window = 0.
		parried += 1
		d.fill(g,20.)
		d.rests.parata = 0.4
		g.echo = .4
		d.procs["contrattacco"] = {"left":4.,"full":4.}
		if spec=="bastione":
			weight = minf(60.,weight+n)
		g.impact.sparks(g.land,g.hero.position+Vector3.UP*1.2+g.facing*.6,Color("ffe08a"))
		g.hero.brace = .32
		d.Foley.play(g.land,"parry",0.,1.1)
		say("Parata!","ffe08a")
		unbalance(f,26. if f.get("light")==true else 46.)
		return 0
	if d.casting.get("channel",false):
		unbalance(f,14.)
		if spec=="bastione":
			weight = minf(60.,weight+n*.4)
		return maxi(1,int(n*.35))
	return n

func dealt(_f,n,_how) -> int:
	return int(n*(1.+.1*(fighters().filter(func(o): return Rules.quarry(g,o)==0).size()-1))) if spec=="condottiero" and fighters() else n

func ripe(f) -> bool: return broken.has(f.key)

func think(f) -> Array:
	if can("contrattacco"):
		return ["contrattacco","hai parato: rispondi",true]
	if window<=0. and blow_in()<wide()*(.75 if not d.few(g) else .9) and can("parata"):
		return ["parata","adesso: sta per colpire",true]
	if broken.has(f.key):
		if can("affondo"):
			return ["affondo","ha perso l’Equilibrio",true]
	elif can("guardia") and fighters(8.).filter(func(o): return o.wind>0. or o.swing>0.).size()>1 and g.health<60:
		return ["guardia","troppi colpi per pararli"]
	if spec=="bastione" and can("guardia") and weight<40. and (coming(1.6) or blow_in()<1.2):
		return ["guardia","arriva un colpo: reggilo" if d.few(g) else "lascia che colpiscano: metti da parte il Peso",true]
	if spec=="maestro" and not broken.has(f.key) and SIDES[side][1]!="scudata" and can(SIDES[side][1]):
		return [SIDES[side][1],"è scoperto "+SIDES[side][0]+": la mossa giusta",true]
	if can("provoca") and d.holds(g,f,"altrui"):
		return ["provoca","sta andando addosso a un compagno",true]
	if can("grido") and fighters(10.).size()>1:
		return ["grido","chiamali su di te"]
	if can("spazzata") and c.ahead(4.,-.2).size()>1:
		return ["spazzata","colpiscili insieme"]
	if can("affondo") and not broken.has(f.key) and (d.energy>=85. or weight>=40. or spec=="maestro" and side==2):
		return ["affondo","libera il Peso" if weight>=40. else "hai Furia da spendere"]
	return ["scudata","consuma il suo Equilibrio"] if can("scudata") else []

func leans() -> bool: return broken.is_empty() and window<=0.

func moment(id,f) -> String:
	match id:
		"parata": return "adesso" if blow_in()<wide() else ""
		"affondo": return "ha perso l’Equilibrio" if f and broken.has(f.key) else ("libera il Peso" if weight>=40. else ("hai Furia da spendere" if d.energy>=85. else ""))
		"scudata": return "consuma il suo Equilibrio"
	return super.moment(id,f)

func panel() -> Array:
	var list := []
	if d.few(g): return list
	var soon := blow_in()
	# The blow that comes, in the last second and a half: the light band is the
	# moment to parry.
	list.append(gauge("Parata",1.-clampf(soon/1.5,0.,1.) if soon<1.5 else 0.,"ffe08a","IN GUARDIA" if window>0. else "",[[1.-WINDOW/1.5,1.,"ffffff"]]))
	if spec=="bastione":
		list.append(gauge("Peso",weight/60.,"c8d0dc"))
	return list

func brand(f) -> Array:
	if broken.has(f.key):
		return [broken[f.key]/6.,"ffe07a","SBILANCIATO %.0f"%ceilf(broken[f.key])]
	return [1.-poise.get(f.key,0.)/100.,"e8c060","Scoperto "+SIDES[side][0] if spec=="maestro" else "Equilibrio"]

# A challenge: the nearest one comes alone, the others do not notice.
func roam(_g):
	var best = null
	for f in g.foes.values():
		if f.get("alert")==false and g.battle_bar.valid(f) and gap(f)<24. and (not best or gap(f)<gap(best)):
			best = f
	if not best:
		g.say("Sfida • Nessun nemico abbastanza vicino da sentirti")
		return
	best.alert = true
	g.battle_bar.selected = best.actor.get_instance_id()
	Rules.provoke(g,best,0)
	g.say("Sfida • %s accetta, e viene da solo"%best.title)
