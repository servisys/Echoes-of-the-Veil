extends "res://hearts/heart.gd"

# Ranger: the ground between him and the prey. He studies it from the right
# distance, and leads it over the traps he laid. Whoever is upon him has won.
const FROM := 8.
const TO := 15.
const PAGE := {
	"heart":["Caccia","Resta fra 8 e 15 metri: lì ogni tiro studia la preda. Semina trappole sulla sua strada e falla passare di lì. Quando la conosci bene, il Tiro studiato la finisce."],
	"specs":{"cecchino":"Da fermo studi al doppio e vedi fino a 24 metri, ma puoi tenere una trappola sola.","trappolista":"Le trappole sono cinque e di tre tipi, a turno: Laccio, Spine, Scoppio. Una che scatta fa scattare le vicine.","guardaboschi":"Il lupo non ferisce: spinge la preda verso la trappola più vicina. Tu scegli quando."},
	"world":"Leggi le tracce: quanti nemici ci sono entro 60 metri, dove, e chi è il più vicino.",
	"res":["Concentrazione","crosshairs","c0e070","energia",8.],
	"J":["freccia","Freccia","feather","c0e070",1,"colpo",9.,0.,0.,1.5,18.,{"moving":true},[],"Un tiro, anche camminando. Fra 8 e 15 metri ferisce di più e studia la preda; a meno di 5 metri quasi nulla.","sei alla distanza giusta",[]],
	"K":["tagliola","Trappola","link-variant","ffc070",1,"segno",12.,4.,0.,0.,0.,{},[],"La nascondi ai tuoi piedi: chi la calpesta resta bloccato 2 secondi e mezzo, si ferisce e per te è più facile da studiare. Fino a tre.","mettila fra te e lui",[]],
	"arts":[
		["traccia","Segna la preda","paw","ffe39a",2,"segno",8.,0.,0.,1.,26.,{},[],"Da ora studi lei: ogni tiro dalla distanza giusta riempie lo Studio, anche solo guardarla.","scegli la preda",[]],
		["studiato","Tiro studiato","crosshairs","f0ffc0",4,"fine",25.,2.,1.6,1.5,24.,{},[],"Un secondo e mezzo fermo. Spende tutto lo Studio: a cento è il tuo colpo più forte.","la conosci abbastanza",[]],
		["disimpegno","Disimpegno","undo-variant","a8d8ff",6,"difesa",0.,14.,0.,0.,0.,{},[],"Salti indietro di 8 metri e lasci una trappola dove eri.","ti è addosso",["addosso"]],
		["esca","Esca","flower","ffb0a0",8,"controllo",10.,20.,0.,0.,0.,{},[],"Un’esca sulla trappola più vicina alla preda: per 5 secondi i nemici comuni vanno lì invece che da te.","attirali sulla trappola",[]],
		["uncino","Spina uncinata","waves","93d78b",5,"controllo",10.,12.,0.,1.,20.,{},[["rallenta",.5,6.],["hit",.25,"natura"]],"Per 6 secondi la preda cammina a metà velocità.","rallentala prima che arrivi",["lontano:5","di_corsa"]],
		["pioggia","Scatta!","flash","ffe0a0",10,"folla",10.,14.,0.,1.,0.,{},[],"Fai scattare tutte le trappole adesso, dovunque siano: ognuna colpisce entro 4 metri.","sono sulle trappole",[]]],
	"faces":{"braccato":["Braccato","paw","ffe39a"]}}
const SORTS := [["Laccio","93d78b"],["Spine","ff7a6a"],["Scoppio","ffb050"]]
var prey := 0
var study := 0.
var traps := []
var laid := 0
var sprung := 0
var ideal := 0.

func start(_c):
	prey = 0
	study = 0.
	traps.clear()

func weapon() -> float: return .5
func most() -> int: return {"cecchino":1,"trappolista":5}.get(spec,3)
func right(f) -> bool: return gap(f)>=FROM-.8 and gap(f)<=(24. if spec=="cecchino" else TO)
func span(id,n) -> float: return 24. if id=="freccia" and spec=="cecchino" else n

func lay(at: Vector3):
	var sort := laid%3 if spec=="trappolista" else 0
	laid += 1
	traps.append(c.zone("trap",Vector3(at.x,g.hero.position.y,at.z),1.7,60.,99.,"natura",{"sort":sort,"arm":.4}))
	while traps.size()>most(): c.zones.erase(traps.pop_front())

func spring(z,chain:=true):
	if not z in traps: return
	traps.erase(z)
	c.zones.erase(z)
	sprung += 1
	c.fx("burst",z.pos,"natura",1.6)
	var keys: Array = c.near(z.pos,2.4 if z.sort<2 else 4.)
	for k in keys:
		var f = g.foes[k]
		c.mark(k,"braccato",1.,1.,6.)
		match z.sort:
			1:
				hit(k,.6,"natura")
				c.dot(k,"spine",.26,8,1.,"sangue")
			2: hit(k,1.5,"fuoco")
			_:
				hit(k,1.,"natura")
				d.hold(g,f,"radicato",2.5)
	if chain and spec=="trappolista":
		for o in traps.duplicate():
			if flat(o.pos-z.pos).length()<5.: c.later(.25,func(): spring(o,true))

func does(id,k):
	var f = foe(k)
	match id:
		"freccia":
			var near_: float = gap(f)
			var m := .8 if right(f) else ((.35 if knows("disimpegno") else .5) if near_<5. else .6)
			learn(f,9. if right(f) else 2.)
			hit(k,m,"natura")
		"tagliola": lay(g.hero.position)
		"traccia":
			prey = k
			study *= .5
			pop(f,"Preda","ffe39a")
		"studiato":
			var m := .9+study*.034
			study = 0.
			c.fx("beam",g.hero.position,"natura",.8,c.a.at(k))
			hit(k,m,"natura")
			g.heft.kick(g.camera,.4,g.facing)
		"disimpegno":
			lay(g.hero.position)
			c.blink(-8.)
			c.buff("guard.disimpegno",1.5,.4)
		"esca":
			var z = close_trap()
			if z: c.a.lure(z.pos,10.,2.5)
		"pioggia":
			for z in traps.duplicate():
				z.sort = maxi(z.sort,2) if spec!="trappolista" else z.sort
				spring(z,false)

func close_trap():
	var f = g.battle_bar.current()
	if traps.is_empty() or not f: return null
	var list := traps.duplicate()
	list.sort_custom(func(a,b): return flat(a.pos-f.actor.position).length()<flat(b.pos-f.actor.position).length())
	return list[0]

func block(id) -> String:
	if id=="esca" and traps.is_empty(): return "Serve una trappola a terra"
	if id=="pioggia" and traps.is_empty(): return "Nessuna trappola a terra"
	if id=="studiato" and study<20.: return "Non la conosci abbastanza"
	return ""

func learn(f,n: float):
	if not f: return
	if not prey or not g.foes.has(prey): prey = f.key
	if f.key!=prey: return
	if c.marked(prey,"braccato")>0.: n *= 1.6
	if spec=="cecchino" and c.still>.8: n *= 2.
	study = minf(100.,study+n)

func tick(_c,dt):
	for z in traps.duplicate():
		if not z in c.zones:
			traps.erase(z)
			continue
		z.left = 30.
		z.arm -= dt
		if z.arm<=0. and c.near(z.pos,1.5).any(func(k): return d.engaged(g,g.foes[k])): spring(z)
	var f = foe(prey)
	if f and d.fighting and right(f):
		ideal += dt
		learn(f,dt*2.5)
	if prey and not f:
		prey = 0
		study *= .4

func bite(_c,m,k):
	# The wolf of the woodsman herds.
	if spec=="guardaboschi" and m.look=="wolf" and g.foes.has(k):
		var z = close_trap()
		if z: c.pull(k,z.pos,1.8)

func ripe(f) -> bool: return f.key==prey and study>=60.

func think(f) -> Array:
	var near_: float = gap(f)
	var still: bool = Rules.held(f,"radicato")>0. or f.root>0.
	if can("disimpegno") and near_<4. and Rules.quarry(g,f)==0: return ["disimpegno","ti è addosso",true]
	if can("traccia") and f.key!=prey and (prey==0 or study<15.) and Rules.share(g,f)>.3: return ["traccia","scegli la preda",true]
	if can("tagliola") and (traps.size()<most() and near_<11. and not traps.any(func(z): return flat(z.pos-g.hero.position).length()<2.5)): return ["tagliola","mettila fra te e lui",true]
	if can("studiato") and not coming(1.8) and (near_>5. or still) and (study>=95. or study>=35. and Rules.share(g,f)<.2 or study>=60. and still): return ["studiato","la conosci abbastanza",true]
	if can("pioggia") and traps.filter(func(z): return c.near(z.pos,3.5).size()>0).size()>=mini(2,traps.size()) and near_<9.: return ["pioggia","sono sulle trappole"]
	if can("uncino") and near_>5. and near_<13. and not still and d.holds(g,f,"di_corsa"): return ["uncino","rallentala prima che arrivi"]
	if can("esca") and near_<6. and not boss(f): return ["esca","attirala sulla trappola"]
	if can("freccia"): return ["freccia","sei alla distanza giusta" if right(f) else "allontanati: troppo vicino"]
	return []

# Away from who comes, over the traps already laid.
func stand(f) -> Vector3:
	var near_: float = gap(f)
	var still: bool = Rules.held(f,"radicato")>0. or f.root>0. or Rules.held(f,"rallentato")>0.
	if near_<FROM and (still or Rules.quarry(g,f)!=0):
		var out := flat(g.hero.position-f.actor.position).normalized()
		for turn in [0.,.6,-.6,1.2,-1.2,1.8,-1.8]:
			var p: Vector3 = g.hero.position+out.rotated(Vector3.UP,turn)*2.5
			if c.a.stride(g.hero.position,(p-g.hero.position).normalized()*.4).distance_to(g.hero.position)>.25: return p
	return Vector3.INF

func moment(id,f) -> String:
	var t: Array = think(f) if f else []
	return t[1] if t and t[0]==id else ""

func panel() -> Array:
	var f = g.battle_bar.current()
	var list := []
	for i in most():
		if i<traps.size(): list.append(["link-variant",SORTS[traps[i].sort][1],SORTS[traps[i].sort][0] if spec=="trappolista" else "",1.,true])
		else: list.append(["","6a6a58","",1.,false])
	var far_: float = gap(f) if f else 0.
	return [slots("",list),gauge("Studio",study/100.,"f0ffc0","",[[.95,1.,"ffe39a"]]),gauge("Distanza",far_/24.,"9fd070" if f and right(f) else "a06a50","%d m"%roundi(far_),[[FROM/24.,(24. if spec=="cecchino" else TO)/24.,"ffffff"]])]

func brand(f) -> Array: return [study/100.,"ffe39a","La preda"] if f.key==prey else []

# He reads the ground: who passed, and where they are.
func roam(_g):
	var list: Array = g.foes.values().filter(func(f): return g.battle_bar.valid(f) or f.actor.position.distance_to(g.hero.position)<60.)
	list.sort_custom(func(a,b): return gap(a)<gap(b))
	list = list.filter(func(f): return gap(f)<60.)
	if list.is_empty():
		g.say("Tracce • Nessuno è passato di qui da poco")
		return
	var way: Vector3 = list[0].actor.position-g.hero.position
	var word := ("nord" if way.z<0. else "sud") if absf(way.z)>absf(way.x) else ("est" if way.x>0. else "ovest")
	for f in list.slice(0,6): c.fx("beam",g.hero.position,"natura",.3,g.hero.position+(f.actor.position-g.hero.position).limit_length(6.))
	prey = list[0].key
	study = maxf(study,25.)
	g.say("Tracce • %d nemici entro 60 metri, il più vicino a %s, %d metri: %s"%[list.size(),word,roundi(gap(list[0])),list[0].title])
