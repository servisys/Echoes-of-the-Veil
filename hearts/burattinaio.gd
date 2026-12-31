extends "res://hearts/heart.gd"

# Burattinaio: he fights where he is not. The puppet stands on the field and
# threads go from it to the enemies; the farther they are, the tighter the
# thread. A tight thread pulled drags, a thread cut snaps.
const FAR := 11.
const PAGE := {
	"heart":["Fili e tensione","I fili uniscono la marionetta ai nemici. Mandala lontano: più il filo è lungo, più è teso. Tiralo per trascinarli, recidilo per ferirli. Oltre 11 metri si spezza da solo."],
	"specs":{"marionettista":"Le marionette sono due e colpiscono forte: ogni filo si tende dalla più lontana. Mandale ai lati opposti del nemico.","ragnatela":"I fili restano a terra dove li tendi: chi li attraversa si impiglia. Disegna la tela prima che arrivino.","regista":"Il primo legato è il Protagonista: ogni ferita agli altri la sente anche lui per un terzo. Scegli bene il primo filo."},
	"world":"Mandi avanti la marionetta: chi è vicino guarda lei per 5 secondi.",
	"res":["Attenzione","gesture-tap","f0c8a0","energia",8.],
	"J":["filo_j","Lega","link-variant","f0c8a0",1,"colpo",9.,0.,0.,1.5,16.,{"moving":true},[],"Un filo fra la marionetta e il nemico. Se c’è già, lo pizzichi: ferisce secondo la tensione.","legalo alla marionetta",[]],
	"K":["manda","Manda la marionetta","map-marker-path","ffe0b0",1,"slancio",6.,2.,0.,.8,18.,{"moving":true},[],"La marionetta corre dalla parte opposta del nemico, a 8 metri da lui: i fili si tendono.","tendi i fili: mandala lontano",[]],
	"arts":[
		["tira","Tira i fili","gesture-pinch","e8a870",2,"controllo",16.,7.,0.,1.5,0.,{},[],"Tutti i legati vengono trascinati verso la marionetta: feriti secondo la tensione, e chi stava lanciando perde il lancio.","i fili sono tesi: tira",[]],
		["recidi","Recidi","sword","ff9a7a",4,"fine",14.,4.,0.,1.5,0.,{},[],"Tagli tutti i fili: scattano addosso ai legati. Più erano tesi, più feriscono, ma i fili sono persi.","tesi al massimo: recidi",[]],
		["comparsa","Controfigura","drama-masks","d8c0a8",6,"difesa",0.,20.,0.,0.,0.,{},[],"La marionetta torna da te, e per 5 secondi prende lei i colpi diretti a te.","fai colpire lei",["pericolo"]],
		["danza","Danza macabra","music-note","ffb060",8,"slancio",16.,40.,0.,1.5,0.,{},[],"Per 8 secondi i legati si colpiscono fra loro, o da soli, seguendo i fili.","falli ballare",[]],
		["appendi","Appendi","gesture-swipe-horizontal","c8a0e0",3,"controllo",14.,18.,0.,1.5,16.,{},[],"Un legato resta appeso per 3 secondi. I più grandi vengono solo rallentati.","tienilo appeso",[]],
		["ricuci","Ricuci","anvil","f8e0c0",10,"cura",10.,24.,0.,1.5,0.,{},[],"La marionetta torna intera, e i fili di tutti i vicini si riallacciano a lei.","la marionetta cade a pezzi",[]]],
	"faces":{}}
var ties := []
var shield_ := 0.
var dance := 0.
var step_ := 0.
var web := []
var pulls := 0
var snaps := 0
var sent := 0

func start(_c):
	ties.clear()
	web.clear()

func weapon() -> float: return .4
func fed() -> bool: return true
func dolls() -> Array: return c.minions.filter(func(m): return m.id in ["marionetta","gigante","marionetta2"])
func most() -> int: return 4

# The end of the thread: the doll farthest from who is tied.
func knot(k: int) -> Vector3:
	var best := Vector3.INF
	for m in dolls():
		if best==Vector3.INF or spec=="marionettista" and flat(m.pos-c.a.at(k)).length()>flat(best-c.a.at(k)).length(): best = m.pos
	return best

func strain(k: int) -> float:
	var at := knot(k)
	return clampf(flat(at-c.a.at(k)).length()/FAR,0.,1.) if at!=Vector3.INF else 0.

func block(id) -> String:
	if id in ["filo_j","manda","comparsa"] and dolls().is_empty(): return "La marionetta si sta ricucendo"
	if id in ["tira","recidi","danza"] and ties.is_empty(): return "Nessuno è legato"
	if id=="appendi":
		var f = g.battle_bar.current()
		if f and not f.key in ties: return "Prima legalo"
	return ""

func tie(k: int):
	if k in ties or not c.alive(k): return
	if ties.size()>=most(): ties.pop_front()
	ties.append(k)
	if spec!="ragnatela": c.mark(k,"filo",1.,1.,60.)

func snap(k: int,m: float):
	c.fx("beam",knot(k)+Vector3.UP,"ombra",.7,c.a.at(k)+Vector3.UP)
	hit(k,m,"ombra")

func does(id,k):
	var f = foe(k)
	match id:
		"filo_j":
			var fresh: bool = not k in ties
			tie(k)
			hit(k,.55 if fresh else .55+.95*strain(k),"ombra")
			c.fx("beam",knot(k)+Vector3.UP,"ombra",.4,c.a.at(k)+Vector3.UP)
		"manda":
			sent += 1
			var list := dolls()
			var m: Dictionary = list[sent%list.size()]
			var way := flat(f.actor.position-g.hero.position).normalized()
			if spec=="marionettista" and list.size()>1: way = way.rotated(Vector3.UP,1.35 if sent%2 else -1.35)
			if spec=="ragnatela": web.append([m.pos,f.actor.position+way*8.,14.])
			if web.size()>3: web.pop_front()
			m.post = spot(f.actor.position+way*8.)
			m.speed = 11.
		"tira":
			pulls += 1
			for o in ties.duplicate():
				var n := strain(o)
				if foe(o) and foe(o).singing() and not foe(o).firm: d.cut(g,foe(o))
				c.pull(o,knot(o),6.*n)
				snap(o,.6+1.5*n)
		"recidi":
			snaps += 1
			for o in ties.duplicate():
				var n := strain(o)
				snap(o,.4+3.*n*n)
				if n>.6: d.hold(g,foe(o),"rallentato",3.,.4)
				c.unmark(o,"filo")
			ties.clear()
		"comparsa":
			shield_ = 5.
			for m in dolls(): m.post = spot(g.hero.position+g.facing*1.3)
		"danza": dance = 8.
		"appendi":
			if boss(f): d.hold(g,f,"rallentato",5.,.5)
			else: d.hold(g,f,"stordito",3.)
			c.fx("rise",c.a.at(k),"ombra",1.4)
		"ricuci":
			for m in dolls(): m.hp = m.max
			if dolls().is_empty(): c.trade.puppet(c)
			for o in c.near(g.hero.position,14.).slice(0,most()): tie(o)

func tick(_c,dt):
	shield_ = maxf(0.,shield_-dt)
	ties = ties.filter(func(k): return c.alive(k))
	for k in c.bearing("filo"): tie(k)
	for k in ties: if spec!="ragnatela": c.mark(k,"filo",1.,1.,3.)
	var list := dolls()
	if spec=="marionettista" and list.size()==1 and list[0].id=="marionetta":
		c.summon("marionetta2",{"look":"puppet","left":9999.,"hp":45.,"power":.55,"every":1.2,"speed":6.,"tag":"ferro","tint":"e0a878","size":.8,"guard":.1})
		c.minions.back().power = .42
	for m in list:
		if not d.fighting: m.erase("post")
		elif flat(m.pos-g.hero.position).length()>22.: m.post = spot(g.hero.position)
	for k in ties.duplicate():
		var at := knot(k)
		if at!=Vector3.INF and flat(at-c.a.at(k)).length()>FAR+1.5:
			ties.erase(k)
			c.unmark(k,"filo")
			snap(k,1.)
			pop(foe(k),"Il filo si spezza","ff9a7a")
	if dance>0.:
		dance -= dt
		step_ -= dt
		if step_<=0.:
			step_ = 1.1
			for i in ties.size():
				var o: int = ties[(i+1)%ties.size()]
				if ties.size()>1: snap(o,.6)
				else: snap(o,.75)
	for w in web.duplicate():
		w[2] -= dt
		if w[2]<=0. or not d.fighting:
			web.erase(w)
			continue
		for f in fighters(20.):
			var p := Geometry3D.get_closest_point_to_segment(f.actor.position,w[0],w[1])
			if flat(p-f.actor.position).length()<1.3:
				tie(f.key)
				f.held.rallentato = [.5,.45,.5]
				if c.marked(f.key,"impigliato")<=0.:
					c.mark(f.key,"impigliato",1.,1.,2.5)
					hit(f.key,.55,"ombra")

func wounded(_c,k,n,tag):
	# The first one tied is the leading man: he feels what the others feel.
	if spec=="regista" and ties.size()>1 and k in ties.slice(1): c.a.wound(ties[0],n*.38,tag)

func fooled(f,hurt_) -> bool:
	if shield_<=0. or dolls().is_empty(): return false
	var m: Dictionary = dolls()[0]
	c.fx("spark",m.pos,"ferro",1.2)
	c.hurt(m,float(Rules.harm(f))*hurt_*.5)
	return true

func ripe(f) -> bool: return f.key in ties and strain(f.key)>.6

func think(f) -> Array:
	var tied: bool = f.key in ties
	var n := strain(f.key)
	if can("comparsa") and (coming(1.2) or g.health<45): return ["comparsa","fai colpire lei",true]
	if can("ricuci") and (dolls().is_empty() or dolls()[0].hp<dolls()[0].max*.3): return ["ricuci","la marionetta cade a pezzi",true]
	if can("filo_j") and not tied: return ["filo_j","legalo alla marionetta",true]
	if can("tira") and tied and f.singing(): return ["tira","tira: perde il lancio",true]
	if can("danza") and ties.size()>=mini(2,fighters(12.).size()): return ["danza","falli ballare",true]
	if tied and n>.68:
		if can("recidi"): return ["recidi","tesi al massimo: recidi",true]
		if can("tira"): return ["tira","i fili sono tesi: tira",true]
	if can("manda") and n<.55: return ["manda","tendi i fili: mandala lontano",true]
	if can("appendi") and tied and Rules.quarry(g,f)==0 and not boss(f) and gap(f)<5.: return ["appendi","tienilo appeso"]
	return ["filo_j","pizzica il filo" if tied else "legalo alla marionetta"] if can("filo_j") else []

func moment(id,f) -> String:
	var t: Array = think(f) if f else []
	return t[1] if t and t[0]==id else ""

func panel() -> Array:
	var f = g.battle_bar.current()
	var n: float = strain(f.key) if f and f.key in ties else 0.
	return [dots("Legati",ties.size(),most(),"f0c8a0"),gauge("Tensione",n,"ff9a5a" if n>.68 else "f0c8a0","",[[.68,1.,"ffffff"]])]

func brand(f) -> Array:
	return [strain(f.key),"f0c8a0","Protagonista" if spec=="regista" and ties and ties[0]==f.key else "Legato"] if f.key in ties else []

# Sent ahead, it draws the eyes of whoever is there.
func roam(_g):
	if dolls().is_empty():
		g.say("Richiamo di legno • La marionetta si sta ricucendo")
		return
	var m: Dictionary = dolls()[0]
	m.pos = spot(g.hero.position+g.facing*9.)
	c.fx("note",m.pos,"ombra",1.4)
	var n := 0
	for f in g.foes.values():
		if f.actor.position.distance_to(m.pos)<14. and gap(f)>5.:
			f.actor.rotation.y = atan2(-(m.pos.x-f.actor.position.x),-(m.pos.z-f.actor.position.z))
			f.root = maxf(f.root,5.)
			n += 1
	g.say("Richiamo di legno • %s"%("%d nemici guardano la marionetta per 5 secondi"%n if n else "Nessuno la guarda"))
