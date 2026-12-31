extends "res://hearts/heart.gd"

# Emomante: there is no other purse than his own veins. What he pays does not
# vanish: it hangs in the air as clots, for a few seconds. Called back it is
# life again, thrown it is a wound; forgotten, it is lost for good.
const PAGE := {
	"heart":["Sangue sospeso","Paghi tutto con la vita. Quello che paghi resta sospeso in coaguli per 10 secondi: richiamalo e torna vita, scaglialo e diventa una ferita. Se lo dimentichi è perso."],
	"specs":{"sovrano":"Anche i nemici che feriscono perdono coaguli: il loro sangue vale il doppio, ma dura solo 5 secondi.","martire":"Meno vita hai, più ferisci, fino al 70% in più. Sopra metà vita i coaguli richiamati non ti curano: stai in basso, e lo scegli.","custode":"I coaguli non vengono da te: restano a terra e curano chi ci passa sopra, te o un compagno. Muoviti fra di loro."},
	"world":"Ascolti i cuori: senti i nemici entro 45 metri, anche dietro i muri.",
	"res":["Sangue","water","e03a4a","energia",0.],
	"J":["vena","Vena aperta","water","e85a5a",1,"colpo",7.,0.,0.,1.5,16.,{},[],"Paghi 7 vita: ferisce, e il sangue pagato resta sospeso vicino al nemico.","apri la vena",[]],
	"K":["richiama","Richiama","undo-variant","ff9a8a",1,"cura",0.,2.5,0.,.8,0.,{},[],"Tutti i coaguli tornano da te: ognuno ti rende più di quanto è costato, e ferisce i nemici che attraversa.","riprenditi il sangue",[]],
	"arts":[
		["scaglia","Scaglia","crosshairs","ff4a4a",2,"fine",0.,2.5,0.,1.5,18.,{},[],"Tutti i coaguli volano sul nemico: quel sangue non torna, ma ferisce molto.","ne hai abbastanza: scaglialo",[]],
		["fiume","Fiume rosso","waves","d03040",4,"folla",14.,7.,0.,1.5,14.,{},[],"Paghi 14 vita: una lama di sangue attraversa tutti in linea, e lascia un coagulo per ognuno.","sono in fila",["folla:2"]],
		["crosta","Crosta","shield","b85a50",6,"difesa",0.,16.,0.,0.,0.,{},[],"I coaguli si seccano addosso a te: diventano uno scudo per 10 secondi.","fanne una corazza",["pericolo"]],
		["febbre","Febbre","heart-pulse","ff6a3a",8,"slancio",12.,40.,0.,0.,0.,{},[],"Per 9 secondi ogni ferita che ti apri lascia due coaguli invece di uno, e agisci più in fretta.","apri tutte le vene",[]],
		["pareggio","Pareggio","scale-balance","e8a0a0",5,"cura",0.,24.,0.,1.5,16.,{},[],"Le due vite si avvicinano: se hai meno vita del nemico, in proporzione, gli togli la differenza e la prendi tu, fino a 30.","lui ne ha più di te",[]],
		["laccio","Laccio di sangue","link-variant","c83a5a",10,"controllo",10.,18.,0.,1.5,16.,{},[["radica",4.],["dot","laccio",.2,6,1.,"sangue"]],"Paghi 10 vita: resta bloccato per 4 secondi e sanguina.","tienilo lontano dalle tue vene",[]]],
	"faces":{"laccio":["Dissanguato","water","c83a5a"]}}
var clots := []
var fever := 0.
var called := 0
var thrown := 0
var lost := 0.
var given := 0.

func start(_c):
	clots.clear()
	fever = 0.

func weapon() -> float: return .5
func fed() -> bool: return false
func block(id) -> String:
	if id in ["richiama","scaglia","crosta"] and clots.is_empty(): return "Nessun coagulo sospeso"
	if id=="richiama" and spec=="custode": return ""
	if id=="pareggio":
		var f = g.battle_bar.current()
		if f and Rules.share(g,f)<=g.health/100.: return "Hai più vita tu di lui"
	return ""

func drip(at: Vector3,n: float,foes_:=false):
	if clots.size()>=6: lose(clots[0])
	var z: Dictionary = c.zone("coagulo",spot(at),.7,30.,99.,"sangue")
	clots.append({"z":z,"n":n,"left":5. if spec=="sovrano" else 10.,"full":5. if spec=="sovrano" else 10.,"foe":foes_})

func lose(o):
	clots.erase(o)
	c.zones.erase(o.z)

func pays(n: float,at: Vector3):
	given += c.pay(n)
	drip(at,n*1.3)
	if fever>0.: drip(at+Vector3(1.2,0,.6),n*1.3)

func near_foe(f) -> Vector3:
	return f.actor.position+flat(g.hero.position-f.actor.position).normalized().rotated(Vector3.UP,randf_range(-.9,.9))*1.8

func does(id,k):
	var f = foe(k)
	match id:
		"vena":
			pays(7.,near_foe(f))
			c.fx("beam",g.hero.position+Vector3.UP,"sangue",.5,c.a.at(k)+Vector3.UP)
			hit(k,1.05,"sangue")
			if spec=="sovrano": drip(near_foe(f),6.,true)
		"fiume":
			pays(14.,near_foe(f))
			var way := flat(f.actor.position-g.hero.position).normalized()
			for o in c.line(g.hero.position,g.hero.position+way*14.,1.3,1.5,"sangue"):
				if clots.size()<6: drip(near_foe(foe(o)) if foe(o) else c.a.at(o),6.,spec=="sovrano")
		"laccio": pays(10.,near_foe(f))
		"febbre":
			given += c.pay(12.)
			fever = 9.
			c.buff("haste.febbre",9.,.25)
		"richiama": call_()
		"scaglia":
			var n := 0.
			for o in clots.duplicate():
				n += o.n*(1.6 if o.foe else 1.)
				c.fx("bolt",o.z.pos+Vector3.UP,"sangue",.6,c.a.at(k))
				lose(o)
			thrown += 1
			hit(k,.35+n*.075,"sangue")
		"crosta":
			var n := 0.
			for o in clots.duplicate():
				n += o.n
				lose(o)
			c.ward(8.+n*1.1,10.)
		"pareggio":
			var n := minf(30.,Rules.share(g,f)*100.-g.health)
			c.fx("beam",c.a.at(k)+Vector3.UP,"sangue",1.,g.hero.position+Vector3.UP)
			hit(k,.5+n*.05,"sangue")
			c.a.mend(0,n)

# What the class pays by its own hand hangs in the air as well.
func used(_c,slot,k):
	if slot==0 and foe(k): drip(near_foe(foe(k)),10.)

func call_():
	called += 1
	if spec=="custode":
		# They come near, on the ground: somebody still has to step on them.
		for o in clots: o.z.pos = spot(g.hero.position+g.facing.rotated(Vector3.UP,randf_range(-1.2,1.2))*1.9)
		return
	for o in clots.duplicate():
		c.fx("beam",o.z.pos+Vector3.UP,"sangue",.5,g.hero.position+Vector3.UP)
		for f in fighters(20.):
			var p := Geometry3D.get_closest_point_to_segment(f.actor.position,o.z.pos,g.hero.position)
			if flat(p-f.actor.position).length()<1.7: hit(f.key,.3*(2. if o.foe else 1.),"sangue")
		if spec!="martire" or g.health<50: c.a.mend(0,o.n)
		else: c.ward(o.n*.25,6.)
		lose(o)

func tick(_c,dt):
	d.energy = c.a.life()
	fever = maxf(0.,fever-dt)
	if not d.fighting and d.calm>3. and clots:
		call_()
	for o in clots.duplicate():
		o.left -= dt
		if o.left<=0.:
			lost += o.n
			lose(o)
			continue
		if spec=="custode":
			for who in c.a.mates():
				if flat(c.a.mate_at(who)-o.z.pos).length()<1.5 and c.a.mate_life(who)<97.:
					c.aid(who,o.n*1.5,"sangue")
					lose(o)
					break

func dealt(_f,n,_how) -> int:
	return int(n*(1.+.7*clampf((60.-g.health)/50.,0.,1.))) if spec=="martire" else n

func hurt(_f,n) -> int: return maxi(1,int(n*.82)) if spec=="martire" and g.health<50 else n

func ripe(_f) -> bool: return clots.size()>=3

func worth() -> float:
	var n := 0.
	for o in clots: n += o.n*(1.6 if o.foe else 1.)
	return n

func think(f) -> Array:
	var low := 32. if spec=="martire" else 62.
	var old: bool = clots.any(func(o): return o.left<2.2)
	if can("crosta") and clots.size()>1 and coming(1.4) and grave(coming(1.4)): return ["crosta","fanne una corazza",true]
	if can("pareggio") and Rules.share(g,f)*100.-g.health>22.: return ["pareggio","lui ne ha più di te",true]
	if can("richiama") and clots and g.health<low and (spec!="custode" or clots.any(func(o): return flat(o.z.pos-g.hero.position).length()>4.)): return ["richiama","riprenditi il sangue",true]
	if can("scaglia") and (clots.size()>=4 or old and g.health>=low or Rules.share(g,f)<.12 and clots): return ["scaglia","sta per perdersi: scaglialo" if old else "ne hai abbastanza: scaglialo",true]
	if can("febbre") and g.health>68 and Rules.share(g,f)>.3: return ["febbre","apri tutte le vene",true]
	if g.health<(16 if spec=="martire" else 30): return [null,"Non hai più sangue da dare: aspetta"]
	if can("fiume") and c.near(f.actor.position,4.).size()>1 and g.health>50: return ["fiume","sono in fila",true]
	if can("laccio") and gap(f)>3.5 and Rules.tier(g,f)<Rules.BOSS and Rules.quarry(g,f)==0 and g.health>45: return ["laccio","tienilo lontano dalle tue vene"]
	return ["vena","apri la vena"] if can("vena") else []

func leans() -> bool: return g.health>45

func stand(f) -> Vector3:
	if spec=="custode" and g.health<82:
		for o in clots:
			if flat(o.z.pos-g.hero.position).length()<9.: return o.z.pos
	return Vector3.INF if gap(f)<15. else beside(f,12.)

func moment(id,f) -> String:
	var t: Array = think(f) if f else []
	return t[1] if t and t[0]==id else ""

func panel() -> Array:
	var list := []
	for o in clots: list.append(["water","ff5a5a" if not o.foe else "ff9a4a","%d"%roundi(o.n),o.left/o.full,o.left<2.5])
	return [words("SANGUE ALTRUI E TUO: %d"%roundi(worth()) if spec=="sovrano" else "Sangue sospeso: %d"%roundi(worth()),"ff9a9a"),slots("",list)] if list else [words("Nessun coagulo","8a6a6a")]

# Whoever lives has a heart, and a heart can be heard through a wall.
func roam(_g):
	var seen: Array = g.foes.values().filter(func(f): return f.actor.position.distance_to(g.hero.position)<45.)
	c.pay(3.)
	c.fx("ring",g.hero.position,"sangue",5.)
	if seen.is_empty():
		g.say("Battito • Nessun cuore entro 45 metri, oltre al tuo")
		return
	seen.sort_custom(func(a,b): return gap(a)<gap(b))
	var way: Vector3 = seen[0].actor.position-g.hero.position
	var side := "a "+(("est" if way.x>0. else "ovest") if absf(way.x)>absf(way.z) else ("sud" if way.z>0. else "nord"))
	for f in seen: c.fx("rise",f.actor.position,"sangue",1.)
	g.say("Battito • %d cuori entro 45 metri, il più vicino %s a %d metri"%[seen.size(),side,roundi(gap(seen[0]))])
