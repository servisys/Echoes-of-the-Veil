extends "res://hearts/heart.gd"

# Onironauta: he does not wound, he deceives. Phantoms stand where the enemy
# believes he is; every blow given to a phantom comes back as doubt. With no
# Lucidity left the enemy lives his own nightmare, and strikes himself.
const PAGE := {
	"heart":["Lucidità","Ogni nemico ha una Lucidità. Metti fantasmi accanto a lui: colpisce loro, e ogni colpo a vuoto gliene toglie. A zero entra nell’Incubo: colpisce se stesso e i suoi."],
	"specs":{"illusioni":"Il fantasma colpito si sdoppia una volta, e tu puoi confonderti fra loro: finché ne hai due, nemmeno i colpi a te ti trovano sempre.","incubo":"Non portarlo a zero: fra 1 e 40 di Lucidità il terrore lo consuma sempre di più. A zero si sveglia, e devi ricominciare.","lucido":"Combatti tu, da dentro il sogno: ogni scambio con un fantasma rende il prossimo Sussurro un colpo alle spalle da vicino."},
	"world":"Addormenti per 9 secondi un nemico che non ti ha visto.",
	"res":["Sonno","star-crescent","b89aff","energia",8.],
	"J":["sussurro","Sussurro","star-crescent","b89aff",1,"colpo",9.,0.,0.,1.5,16.,{"moving":true},[],"Ferisce poco e toglie 9 di Lucidità. Più è confuso, più ferisce.","sussurragli",[]],
	"K":["fantasma","Fantasma","domino-mask","d8c8ff",1,"controllo",12.,2.5,0.,1.,18.,{"moving":true},[],"Un fantasma di te accanto al nemico: lo colpirà al posto tuo. Al massimo tre.","mettigli davanti un fantasma",[]],
	"arts":[
		["scambio_o","Scambio di sogno","sync","c8b0ff",2,"difesa",0.,6.,0.,0.,0.,{},[],"Prendi il posto del fantasma più lontano e lui il tuo. Il colpo in arrivo trova lui.","scambiati: arriva un colpo",[]],
		["risveglio","Risveglio brusco","flash","ffb0f0",4,"fine",20.,8.,0.,1.5,18.,{},[],"Lo svegli di colpo: ferisce per tutta la Lucidità che ha perso, e gliela restituisce.","è abbastanza confuso: sveglialo",[]],
		["nebbia_o","Banco di nebbia","waves","c0c0e0",6,"difesa",14.,30.,0.,0.,0.,{},[],"Per 4 secondi nessuno sa dove sei: ogni colpo diretto a te va a vuoto e toglie Lucidità a chi lo dà.","sparisci",["pericolo"]],
		["sonnambuli","Teatro d’ombre","creation","a080ff",8,"slancio",10.,40.,0.,1.,0.,{},[],"Tre fantasmi insieme, uno accanto a ogni nemico vicino.","riempi il campo di te",[]],
		["ninna","Sonno profondo","bell","9ab0ff",3,"controllo",12.,22.,1.4,1.5,18.,{"altro":true},[["trasforma",8.]],"Un nemico che non stai colpendo si addormenta per 8 secondi, finché nessuno lo tocca.","addormentane uno",["folla:2"]],
		["risveglio_falso","Falso risveglio","eye","e0a0ff",10,"segno",16.,24.,0.,1.5,16.,{},[],"Crede di essersi svegliato: per 10 secondi ogni cosa gli toglie il doppio di Lucidità.","fagli credere che è finita",[]]],
	"faces":{}}
var mind := {}
var night := {}
var double_ := {}
var fog := 0.
var inside := 0.
var fooled_ := 0
var nightmares := 0
var dread := 0.

func start(_c):
	mind.clear()
	night.clear()
	fog = 0.

func phantoms() -> Array: return c.company("sogno")+c.company("copia")
func weapon() -> float: return .4
func known_blows() -> bool: return false
func lucid(f) -> float: return mind.get(f.key,100.)
func most() -> int: return 4 if spec=="illusioni" else 3

func confuse(f,n: float):
	if not f or not g.foes.has(f.key) or night.get(f.key,0.)>0.: return
	if double_.get(f.key,0.)>0.: n *= 2.
	if boss(f): n *= .7
	mind[f.key] = maxf(0.,lucid(f)-n)
	if mind[f.key]<=0.:
		if spec=="incubo":
			mind[f.key] = 100.
			pop(f,"Si è svegliato","d0d0d0")
			return
		night[f.key] = 7. if not boss(f) else 5.
		nightmares += 1
		pop(f,"INCUBO","e080ff")
		c.fx("sleep",f.actor.position,"sogno",2.)
		if f.singing() and not f.firm: d.cut(g,f)
		f.wait = minf(f.wait,.8)
		f.beat = minf(f.beat,.5)

func block(id) -> String:
	if id=="scambio_o" and phantoms().is_empty(): return "Non hai fantasmi"
	if id=="risveglio":
		var f = g.battle_bar.current()
		if f and lucid(f)>70. and night.get(f.key,0.)<=0.: return "È ancora troppo lucido"
	return ""

func place(at: Vector3,split:=true):
	while phantoms().size()>=most(): c.minions.erase(phantoms()[0])
	return c.summon("sogno",{"look":"double","pos":spot(at),"left":12.,"hp":1.,"power":.12,"every":2.,"still":true,"reach":3.,"tag":"sogno","tint":"b89aff","split":split})

func does(id,k):
	var f = foe(k)
	match id:
		"sussurro":
			var m := .7+.7*(1.-lucid(f)/100.)
			c.fx("bolt",g.hero.position+Vector3.UP,"sogno",.8,c.a.at(k))
			if spec=="lucido" and inside>0.:
				inside = 0.
				m += 1.5
				if gap(f)>4.: c.behind(k)
			hit(k,m,"sogno")
			confuse(f,9.)
		"fantasma": place(f.actor.position+flat(g.hero.position-f.actor.position).normalized().rotated(Vector3.UP,randf_range(-1.2,1.2))*1.9)
		"scambio_o":
			var far: Dictionary = phantoms()[0]
			for m in phantoms(): if flat(m.pos-g.hero.position).length()>flat(far.pos-g.hero.position).length(): far = m
			var here: Vector3 = g.hero.position
			if c.a.go(far.pos): far.pos = here
			inside = 6.
			if spec=="lucido": d.rests.scambio_o = 2.5
			c.buff("guard.sogno",1.,.6)
		"risveglio":
			var n := 100.-lucid(f)
			if night.get(k,0.)>0.: n = 100.
			night.erase(k)
			mind[k] = 100.
			c.fx("burst",c.a.at(k),"sogno",2.2)
			hit(k,.4+n*.034,"sogno")
		"nebbia_o":
			fog = 4.
			c.fx("ring",g.hero.position,"sogno",4.)
		"sonnambuli":
			var close: Array = c.near(g.hero.position,14.)
			for i in 3:
				if close: place(c.a.at(close[i%close.size()])+Vector3.FORWARD.rotated(Vector3.UP,TAU*i/3.)*1.9)
		"risveglio_falso": double_[k] = 10.

func used(_c,slot,_k):
	if slot==0:
		for k in c.ahead(8.,.35): confuse(foe(k),12.)

func fooled(f,hurt_) -> bool:
	if night.get(f.key,0.)>0.:
		# In the nightmare the enemy is the one beside him, or himself.
		var others: Array = c.near(f.actor.position,7.).filter(func(k): return k!=f.key)
		var k: int = others[0] if others else f.key
		c.fx("fan",f.actor.position,"sogno",3.,c.a.at(k))
		hit(k,1.5+hurt_*.7,"sogno")
		if others: confuse(foe(k),20.)
		return true
	if fog>0.:
		confuse(f,24.)
		fooled_ += 1
		return true
	var close: Array = phantoms().filter(func(m): return flat(m.pos-f.actor.position).length()<5.5)
	if close.is_empty(): return false
	# He believes in the phantom most times, not always.
	if randf()<(.8 if spec=="illusioni" else .62):
		var m: Dictionary = close[0]
		fooled_ += 1
		c.fx("ring",m.pos,"sogno",2.2)
		confuse(f,26.)
		var at: Vector3 = m.pos
		var split: bool = m.get("split",false) and spec=="illusioni"
		c.part(m)
		if split:
			for i in 2: place(at+Vector3.RIGHT.rotated(Vector3.UP,TAU*randf())*1.6,false)
		return true
	return false

func tick(_c,dt):
	fog = maxf(0.,fog-dt)
	inside = maxf(0.,inside-dt)
	for list in [night,double_]:
		for k in list.keys():
			list[k] -= dt
			if list[k]<=0. or not g.foes.has(k):
				list.erase(k)
				if list==night: mind[k] = 100.
	for k in mind.keys():
		if not g.foes.has(k): mind.erase(k)
		elif night.get(k,0.)<=0.: mind[k] = minf(100.,mind[k]+1.2*dt)
	for f in fighters(20.):
		if night.get(f.key,0.)>0.: f.beat = minf(f.beat,1.)
	if spec=="incubo":
		dread -= dt
		if dread<=0.:
			dread = 1.
			for f in fighters(20.):
				var l := lucid(f)
				if l<=40. and l>0.: hit(f.key,.28+.5*(1.-l/40.),"sogno")

func ripe(f) -> bool: return lucid(f)<35. or night.get(f.key,0.)>0.

func think(f) -> Array:
	var l := lucid(f)
	var blow = coming(1.3)
	var asleep: bool = night.get(f.key,0.)>0.
	if can("nebbia_o") and (blow and grave(blow) or g.health<40): return ["nebbia_o","sparisci",true]
	if can("scambio_o") and (blow or spec=="lucido" and inside<=0. and gap(f)<9.) and phantoms(): return ["scambio_o","scambiati: arriva un colpo" if blow else "prendi il posto di un fantasma",true]
	if can("ninna") and fighters(14.).size()>1 and d.object(g,d.art_key("ninna",g)): return ["ninna","addormentane uno",true]
	if spec=="incubo":
		if l<11. and l>0.: return ["fantasma","tienilo sull’orlo"] if can("fantasma") and phantoms().is_empty() and l>27. else [null,"Non svegliarlo: lascialo consumare"]
	if can("risveglio") and (asleep and night[f.key]<1.5 or Rules.share(g,f)<.1 and l<60. or l<45. and l>18. and phantoms().is_empty() and spec!="incubo" and not can("fantasma")): return ["risveglio","sveglialo di colpo",true]
	if can("sonnambuli") and phantoms().is_empty(): return ["sonnambuli","riempi il campo di te",true]
	if can("risveglio_falso") and l<85. and not asleep and spec!="incubo": return ["risveglio_falso","fagli credere che è finita",true]
	if can("fantasma") and phantoms().filter(func(m): return flat(m.pos-f.actor.position).length()<5.).size()<(2 if not asleep else 1) and (spec!="incubo" or l>38.): return ["fantasma","mettigli davanti un fantasma",true]
	return ["sussurro","è nell’Incubo: ferisci" if asleep else "sussurragli"] if can("sussurro") else []

func moment(id,f) -> String:
	var t: Array = think(f) if f else []
	return t[1] if t and t[0]==id else ""

func panel() -> Array:
	var rows := [dots("Fantasmi",phantoms().size(),most(),"b89aff")]
	if fog>0.: rows.append(words("NON TI VEDONO","c0c0e0"))
	elif inside>0. and spec=="lucido": rows.append(words("Sei alle sue spalle: Sussurro","ffb0f0"))
	return rows

func brand(f) -> Array:
	if night.get(f.key,0.)>0.: return [night[f.key]/7.,"e080ff","INCUBO"]
	var l := lucid(f)
	return [l/100.,"b89aff","Lucidità"+(" • si consuma" if spec=="incubo" and l<=40. else "")]

# Whoever has not seen him yet can be put to sleep.
func roam(_g):
	var best = null
	for f in g.foes.values():
		if gap(f)<16. and (not best or gap(f)<gap(best)): best = f
	if not best or Rules.tier(g,best)==Rules.BOSS:
		g.say("Ninna nanna • Nessuno da addormentare entro 16 metri")
		return
	best.root = maxf(best.root,9.)
	c.fx("sleep",best.actor.position,"sogno",1.6)
	g.say("Ninna nanna • %s dorme per 9 secondi: passa oltre, o comincia tu"%best.title)
