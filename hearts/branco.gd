extends "res://hearts/heart.gd"

# Signore del Branco: the beasts think for themselves. Each answers to one
# thing that happens to the prey, and tires doing it. The hero does not order:
# he makes happen what the rested one is waiting for.
const NEEDS := {"lupo":["Lupo","paw","c0c8d8","sanguina","sanguina"],"cinghiale":["Cinghiale","tree","d0a070","vacilla","è rallentato o stordito"],"falco":["Falco","feather","ffe0a0","canta","lancia, o è lontano"]}
const PAGE := {
	"heart":["Istinto","Ogni bestia risponde a una cosa: il Lupo a chi sanguina, il Cinghiale a chi vacilla, il Falco a chi lancia o sta lontano. Provoca tu l’occasione giusta per quella riposata."],
	"specs":{"alfa":"Sei la quarta bestia: dopo ogni assalto del branco il tuo colpo ne è uno anche lui, e se lo alterni non si stanca nessuno.","muta":"La preda cambia: colpire un nemico diverso dall’ultimo fa ripartire tutto il branco più riposato.","custode":"Le bestie prendono i colpi per te. Quando ne fai riposare una ti lascia uno scudo pari alla sua fatica."},
	"world":"Mandi il Falco: conta i nemici entro 90 metri e dice se uno è forte.",
	"res":["Fiato","paw","f0b060","energia",8.],
	"J":["zampata","Colpo di lancia","fencing","f0c080",1,"colpo",0.,0.,0.,1.5,3.4,{},[["hit",.55,"natura"],["energia",8.]],"Un colpo che ti ridà 8 Fiato.","tieni la preda impegnata",[]],
	"K":["fischio","Fischio","bell","ffe0a0",1,"slancio",18.,1.5,0.,0.,18.,{},[],"Chiama all’assalto tutte le bestie che hanno la loro occasione. Le altre si muovono lo stesso, ma mordono piano e si stancano di più.","qualcuna ha la sua occasione",[]],
	"arts":[
		["taglio_b","Fallo sanguinare","water","ff6a5a",2,"segno",14.,0.,0.,1.5,3.4,{},[["hit",.3,"natura"],["dot","taglio_b",.2,6,2.,"sangue"]],"Per 12 secondi sanguina: è l’occasione del Lupo.","il Lupo aspetta il sangue",[]],
		["sgambetto","Sgambetto","waves","d0a070",4,"segno",12.,4.,0.,1.5,6.,{},[["rallenta",.4,6.]],"Per 6 secondi vacilla: è l’occasione del Cinghiale.","il Cinghiale aspetta che vacilli",[]],
		["cerchio","Intorno a me!","circle-double","c8a880",6,"difesa",0.,20.,0.,0.,0.,{},[],"Per 5 secondi le bestie ti fanno da muro: due colpi su tre li prendono loro, e si stancano.","chiamale intorno a te",["pericolo"]],
		["luna","Luna di caccia","star-crescent","ffd8a0",8,"slancio",0.,50.,0.,0.,0.,{},[],"Per 8 secondi nessuna si stanca e ogni occasione vale per tutte.","apri la caccia",[]],
		["accerchia","Accerchiatelo","account-group","ffcf74",5,"controllo",15.,14.,0.,0.,18.,{},[],"Le bestie si mettono intorno alla preda: per 6 secondi non scappa e subisce un quarto in più da tutti.","chiudetelo",[]],
		["riposa","A cuccia","heart-plus","a8e0a0",10,"cura",0.,6.,0.,0.,0.,{},[],"Fa riposare la più stanca: torna fresca dopo 4 secondi, e ti lecca le ferite per 10 vita.","una è sfinita",[]]],
	"faces":{"accerchiato":["Accerchiato","account-group","ffcf74"]}}
var tired := {}
var reacted := {}
var wall := 0.
var moon := 0.
var ring_ := {}
var last_k := 0
var alpha := false
var assaults := 0

func start(_c):
	tired.clear()
	wall = 0.
	moon = 0.
	ring_.clear()

func pack() -> Array: return c.minions.filter(func(m): return m.id in NEEDS)
func weary(id: String) -> float: return tired.get(id,0.)

func ready_(id: String,f) -> bool:
	if not f: return false
	if moon>0.: return NEEDS.keys().any(func(o): return chance(o,f))
	return chance(id,f)

func chance(id: String,f) -> bool:
	match id:
		"lupo": return c.dots.any(func(x): return x.k==f.key and x.tag=="sangue")
		"cinghiale": return Rules.held(f,"rallentato")>0. or f.root>0. or Rules.held(f,"radicato")>0.
		"falco": return f.singing() or f.wind>0. and f.weave!="" or gap(f)>8.
	return false

func assault(m: Dictionary,k: int,good: bool):
	if not c.alive(k): return
	m.prey = k
	m.pos = c.a.at(k)+Vector3.FORWARD.rotated(Vector3.UP,m.n*2.1)*1.5
	m.act = .4
	assaults += 1
	c.by = m.id
	hit(k,(1.35 if good else .35)*(1.-.004*weary(m.id)),"natura")
	c.by = ""
	c.fx("slash",c.a.at(k),"natura",1.2)
	if moon<=0.: tired[m.id] = minf(100.,weary(m.id)+(24. if good else 34.))
	if good and m.id=="falco" and g.foes.has(k) and g.foes[k].singing() and not g.foes[k].firm and Rules.tier(g,g.foes[k])<Rules.BOSS: d.cut(g,g.foes[k])

func does(id,k):
	var f = foe(k)
	if k and spec=="muta" and last_k and k!=last_k:
		for b in tired: tired[b] = maxf(0.,tired[b]-22.)
	if k: last_k = k
	match id:
		"zampata":
			if spec=="alfa" and alpha:
				alpha = false
				hit(k,.9,"natura")
				for b in tired: tired[b] = maxf(0.,tired[b]-10.)
		"fischio":
			var i := 0
			for m in pack():
				if weary(m.id)>=100.: continue
				var good := ready_(m.id,f)
				c.later(.15*i,func(): assault(m,k,good))
				i += 1
			alpha = true
		"cerchio": wall = 5.
		"luna": moon = 8.
		"accerchia":
			ring_ = {"k":k,"left":6.}
			f.held.scoperto = [6.,1.,6.]
			d.hold(g,f,"radicato",3.)
			var i := 0
			for m in pack():
				m.pos = f.actor.position+Vector3.FORWARD.rotated(Vector3.UP,TAU*i/3.)*1.7
				i += 1
		"riposa":
			var who := weariest()
			if who:
				if spec=="custode": c.ward(tired[who]*.35,8.)
				c.later(4.,func(): tired[who] = 0.)
				tired[who] = 100.
				c.heal(10.)

func weariest() -> String:
	var best := ""
	for m in pack():
		if not best or weary(m.id)>weary(best): best = m.id
	return best

func block(id) -> String:
	if id in ["fischio","accerchia","cerchio","riposa","luna"] and pack().is_empty(): return "Nessuna bestia con te • Richiamo"
	return ""

func fooled(f,hurt_) -> bool:
	if pack().is_empty() or not (wall>0. and randf()<.67 or spec=="custode" and randf()<.35): return false
	var m: Dictionary = pack()[randi()%pack().size()]
	tired[m.id] = minf(100.,weary(m.id)+8.+8.*hurt_)
	m.act = .4
	pop(f,NEEDS[m.id][0]+" lo ferma","ffcf74")
	return true

func tick(_c,dt):
	if not d.fighting and pack().size()<(3 if c.level>=4 else 2):
		# On the road the whole pack comes back by itself.
		for id in NEEDS:
			if c.company(id).is_empty():
				if pack().size()<(3 if c.level>=4 else 2): c.trade.call_(c,id)
	wall = maxf(0.,wall-dt)
	moon = maxf(0.,moon-dt)
	if ring_:
		ring_.left -= dt
		if ring_.left<=0. or not g.foes.has(ring_.k): ring_ = {}
	for m in pack():
		tired[m.id] = maxf(0.,weary(m.id)-dt*(3.5 if d.fighting else 20.))
		if weary(m.id)>=99.: reacted[m.id] = 5.
		reacted[m.id] = maxf(0.,reacted.get(m.id,0.)-dt)
		m.idle = reacted[m.id]>0.
		if wall>0.: m.post = g.hero.position+Vector3.FORWARD.rotated(Vector3.UP,m.n*2.1)*1.5
		else: m.erase("post")
		# On its own it takes its chance now and then, without being called.
		if d.fighting and not m.idle and weary(m.id)<40. and wall<=0.:
			m.sense = m.get("sense",2.)-dt
			if m.sense<=0.:
				m.sense = 4.5
				var f = g.battle_bar.current()
				if f and chance(m.id,f): assault(m,f.key,true)

# His beasts stand in front of him: what they give in safety they lose in time.
func dealt(_f,n,_how) -> int: return int(n*1.45) if spec=="custode" else n

func ripe(f) -> bool: return pack().any(func(m): return ready_(m.id,f))

func think(f) -> Array:
	var p := pack()
	if p.is_empty(): return []
	if can("cerchio") and (coming(1.2) or g.health<50): return ["cerchio","chiamale intorno a te",true]
	if can("riposa") and weary(weariest())>75.: return ["riposa",NEEDS[weariest()][0]+" è sfinito",true]
	var fresh := p.filter(func(m): return weary(m.id)<70.)
	var good := fresh.filter(func(m): return ready_(m.id,f))
	if can("luna") and good and Rules.share(g,f)>.4: return ["luna","apri la caccia",true]
	if can("accerchia") and Rules.share(g,f)>.25 and gap(f)<10.: return ["accerchia","chiudetelo"]
	if can("fischio") and good and (good.size()>=2 or good.size()==fresh.size() or d.energy>70.): return ["fischio","%s ha la sua occasione"%NEEDS[good[0].id][0],true]
	for m in fresh:
		if m.id=="lupo" and not chance("lupo",f) and can("taglio_b"): return ["taglio_b","il Lupo aspetta il sangue",true]
		if m.id=="cinghiale" and not chance("cinghiale",f) and can("sgambetto"): return ["sgambetto","il Cinghiale aspetta che vacilli",true]
	return ["zampata","tieni la preda impegnata"] if can("zampata") else []

func moment(id,f) -> String:
	var t: Array = think(f) if f else []
	return t[1] if t and t[0]==id else ""

func panel() -> Array:
	var f = g.battle_bar.current()
	var list := []
	for m in pack():
		list.append([NEEDS[m.id][1],NEEDS[m.id][2],"" if weary(m.id)<99. else "stanco",1.-weary(m.id)/100.,f!=null and ready_(m.id,f)])
	return [slots("Luna %d"%ceili(moon) if moon>0. else "",list)] if list else [words("Il branco è disperso • Richiamo","ffcf74")]

func brand(f) -> Array:
	return [ring_.left/6.,"ffcf74","Accerchiato"] if ring_ and ring_.k==f.key else []

# The hawk goes up and tells what it sees.
func roam(_g):
	var seen: Array = g.foes.values().filter(func(f): return f.actor.position.distance_to(g.hero.position)<90.)
	c.fx("rise",g.hero.position,"natura",1.2)
	if seen.is_empty():
		g.say("Il Falco gira e torna • Nessun nemico entro 90 metri")
		return
	seen.sort_custom(func(a,b): return gap(a)<gap(b))
	var strong: Array = seen.filter(func(f): return Rules.tier(g,f)>Rules.COMMON)
	g.say("Il Falco ha visto %d nemici entro 90 metri%s"%[seen.size(),", uno è forte: %s a %d metri"%[strong[0].title,roundi(gap(strong[0]))] if strong else ""])
