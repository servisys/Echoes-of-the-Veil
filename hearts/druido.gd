extends "res://hearts/heart.gd"

# Druido: three bodies, none of which lasts. Each has its own two hands and its
# own strength, which goes while it is worn and comes back while it is not. So
# he is a wall, then a striker, then a healer, because he has to be.
const FORMS := [["Umano","human-male","b8e08a"],["Orso","paw","d0a070"],["Corvo","feather","a8b8e8"]]
const HANDS := [
	[["mano_1","Rovo","leaf","b8e08a",1,"colpo",6.,0.,0.,1.5,16.,{"moving":true},[["hit",.55,"natura"],["cura",3.]],"Umano: un rovo da lontano, che cura di 3 chi sta peggio.","da Umano: colpisci e cura",[]],
	 ["mano_2","Rinascita","flower","ffe0a0",1,"cura",14.,2.,1.5,1.5,0.,{"amico":true},[["cura",24.]],"Umano: un secondo e mezzo di canto, 24 vita a chi sta peggio.","qualcuno è ferito",[]]],
	[["mano_1","Zampata","paw","d0a070",1,"colpo",6.,0.,0.,1.5,3.4,{},[["cone",3.4,.1,.85,"natura"]],"Orso: colpisce chi hai davanti e ti rende più duro.","da Orso: reggi e colpisci",[]],
	 ["mano_2","Stretta","link-variant","e0b080",1,"controllo",12.,6.,0.,1.5,3.4,{},[["hit",1.1,"natura"],["stordisci",1.5]],"Orso: lo afferri. Lo stordisce per un secondo e mezzo.","tienilo fermo",[]]],
	[["mano_1","Piume taglienti","feather","a8b8e8",1,"colpo",7.,0.,0.,1.,14.,{"moving":true},[["hit",.72,"natura"]],"Corvo: svelto, da lontano, anche volando via.","da Corvo: colpisci in volo",[]],
	 ["mano_2","Picchiata","run-fast","c0d0ff",1,"colpo",14.,4.,0.,1.,16.,{},[["behind"],["hit",1.5,"natura"]],"Corvo: cadi alle sue spalle e lo ferisci.","piomba su di lui",[]]]]
const PAGE := {
	"heart":["Le tre pelli","Umano cura, Orso regge, Corvo ferisce. Ogni pelle si stanca mentre la porti e riposa quando non la usi: una pelle stanca vale metà. Cambia prima, e ogni arrivo ha il suo effetto."],
	"specs":{"orso":"L’Orso stanco non si indebolisce: s’infuria. Ferisce la metà in più, ma non puoi cambiare finché non è riposato a metà.","tempesta":"Il Corvo lascia nuvole dove passa: tuonano su chi ci sta sotto. Muoviti e semina il cielo.","radici":"Ogni pelle che lasci pianta un seme. Quando sono a terra tutti e tre, il bosco fiorisce: cura te e ferisce loro."},
	"world":"Voli basso da Corvo: più svelto, e notato meno.",
	"res":["Linfa viva","leaf","8fd05a","mana",4.4],
	"J":["mano_1","Prima mano","leaf","b8e08a",1,"colpo",6.,0.,0.,1.5,16.,{},[],"Cambia con la pelle: Rovo, Zampata o Piume.","usa la pelle che porti",[]],
	"K":["mano_2","Seconda mano","flower","ffe0a0",1,"cura",14.,2.,1.5,1.5,0.,{},[],"Cambia con la pelle: Rinascita, Stretta o Picchiata.","usa la pelle che porti",[]],
	"arts":[
		["f_orso","Pelle d’Orso","paw","d0a070",2,"difesa",0.,2.5,0.,0.,0.,{},[],"Diventi Orso: arrivi con uno scudo da 14 e tutti guardano te. Subisci meno.","diventa Orso: arriva un colpo",[]],
		["f_corvo","Pelle di Corvo","feather","a8b8e8",4,"slancio",0.,2.5,0.,0.,0.,{},[],"Diventi Corvo: arrivi con un balzo indietro e una raffica su chi era vicino.","diventa Corvo: è il momento di ferire",[]],
		["corteccia_d","Corteccia","shield","a8c878",6,"difesa",0.,30.,0.,0.,0.,{},[["buff","guard.corteccia_d",7.,.35]],"In qualunque pelle: per 7 secondi subisci un terzo in meno.","copriti di corteccia",["pericolo"]],
		["ciclo","Ruota delle stagioni","sync","ffe39a",8,"slancio",0.,45.,0.,0.,0.,{},[],"Per 10 secondi le pelli non si stancano e si cambiano senza attesa.","gira la ruota",[]],
		["f_umano","Pelle d’Uomo","human-male","b8e08a",3,"cura",0.,2.5,0.,0.,0.,{},[],"Torni Umano: arrivi curando di 12 chi sta peggio.","torna Umano: qualcuno è ferito",[]],
		["doppia_p","Due pelli","creation","d8f0a0",10,"slancio",12.,20.,0.,0.,0.,{},[],"Per 6 secondi tieni anche il dono della pelle di prima: durezza, rapidità o cura.","porta due pelli insieme",[]]],
	"faces":{}}
var vigour := [100.,100.,100.]
var changes := 0
var wheel := 0.
var both := {}
var clouds := 0.
var seeds := {}
var locked_ := false

func start(_c):
	vigour = [100.,100.,100.]
	wheel = 0.
	seeds.clear()
	locked_ = false

func shape() -> int: return c.trade.shape
func guise(r) -> Array: return HANDS[shape()][0] if r[0]=="mano_1" else (HANDS[shape()][1] if r[0]=="mano_2" else r)
func weapon() -> float: return [.4,1.,.6][shape()]
func known_blows() -> bool: return false
func rest(id,n) -> float: return .3 if wheel>0. and id.begins_with("f_") else n
func worn() -> bool: return vigour[shape()]<25.

func block(id) -> String:
	if id.begins_with("f_"):
		if {"f_umano":0,"f_orso":1,"f_corvo":2}[id]==shape(): return "È già la tua pelle"
		if locked_: return "L’Orso è furioso • Aspetta che si calmi"
	return ""

func become(n: int):
	var was := shape()
	changes += 1
	c.trade.become(c,n)
	d.gcd = minf(d.gcd,.4)
	if spec=="radici": plant(was)
	match n:
		0:
			var who: int = c.weakest(16.)
			c.aid(who,12.,"natura")
		1:
			c.ward(14.,8.)
			for f in fighters(8.): Rules.provoke(g,f,0)
			c.fx("ring",g.hero.position,"natura",5.)
		2:
			c.blast(g.hero.position,4.,.6,"natura")
			c.blink(-5.)

func plant(was: int):
	if seeds.has(was): c.zones.erase(seeds[was])
	seeds[was] = c.zone("seme",g.hero.position,1.4,20.,99.,"natura")
	if seeds.size()==3:
		for s in seeds.values():
			c.fx("column",s.pos,"natura",1.6)
			c.blast(s.pos,5.,1.3,"natura",.8)
			c.zones.erase(s)
		c.aid_all(18.,14.,"natura")
		say("Il bosco fiorisce","b8e08a")
		seeds.clear()

func does(id,k):
	match id:
		"f_umano": become(0)
		"f_orso": become(1)
		"f_corvo": become(2)
		"ciclo":
			wheel = 10.
			for x in ["f_umano","f_orso","f_corvo"]: d.rests.erase(x)
		"doppia_p": both = {"left":6.,"n":before_}
		"mano_1","mano_2":
			if wheel<=0.: vigour[shape()] = maxf(0.,vigour[shape()]-(9. if id=="mano_1" else 13.))
			if shape()==1 and id=="mano_1": d.cover(4.)

var before_ := 0
var last_ := 0
func tick(_c,dt):
	wheel = maxf(0.,wheel-dt)
	if shape()!=last_:
		before_ = last_
		last_ = shape()
	for i in 3:
		if i==shape() and d.fighting: vigour[i] = maxf(0.,vigour[i]-(2.2*dt if wheel<=0. else 0.)) if knows("f_corvo") else 100.
		else: vigour[i] = minf(100.,vigour[i]+(7. if d.fighting else 25.)*dt)
	if spec=="orso" and shape()==1:
		if vigour[1]<=1. and not locked_:
			locked_ = true
			say("L’ORSO SI INFURIA","ff9a5a")
	if locked_:
		vigour[1] = minf(100.,vigour[1]+9.*dt)
		if vigour[1]>=50.: locked_ = false
	if both:
		both.left -= dt
		match both.n:
			1: c.buff("guard.due",.3,.25)
			2: c.buff("haste.due",.3,.25)
			0: c.a.mend(0,3.*dt)
		if both.left<=0.: both = {}
	if spec=="tempesta" and shape()==2 and d.fighting:
		clouds -= dt*(1.+minf(1.5,g.travel().length()))
		if clouds<=0.:
			clouds = 2.6
			c.zone("nube",g.hero.position-g.facing*1.,3.6,7.,1.4,"fulmine")

func pulse(_c,z,keys):
	if z.id=="nube" and keys:
		c.fx("column",c.a.at(keys[0]),"fulmine",.8)
		hit(keys[0],.42,"fulmine")

func dealt(_f,n,_how) -> int:
	# With one skin only, before level 2, it must be enough to fight.
	if not knows("f_orso"): return int(n*2.3)
	if locked_: return int(n*1.5)
	return int(n*(.55 if worn() else (1.15 if shape()==2 else (.9 if shape()==1 else .85))))

func care(_c,n,_tag) -> float: return n*(.6 if worn() and shape()==0 else 1.)
func ripe(_f) -> bool: return wheel>0.

func think(f) -> Array:
	var worst: float = c.a.mate_life(c.weakest(16.))
	var fresh := func(i): return vigour[i]>45. or wheel>0.
	if can("corteccia_d") and (coming(1.2) and shape()!=1 or g.health<35): return ["corteccia_d","copriti di corteccia",true]
	if not locked_:
		if can("f_orso") and fresh.call(1) and (coming(1.6) or fighters(4.).size()>1 and g.health<75): return ["f_orso","diventa Orso: arriva un colpo",true]
		if can("f_umano") and fresh.call(0) and worst<62. and shape()!=0 and not coming(2.): return ["f_umano","torna Umano: qualcuno è ferito",true]
		if can("f_corvo") and fresh.call(2) and worst>=70. and (shape()!=2) and (worn() or shape()==0 or vigour[shape()]<55.) and not coming(1.2): return ["f_corvo","diventa Corvo: è il momento di ferire",true]
		if worn():
			for i in 3:
				var id: String = ["f_umano","f_orso","f_corvo"][i]
				if i!=shape() and fresh.call(i) and can(id): return [id,"questa pelle è stanca: cambia",true]
	if can("ciclo") and vigour.min()<40.: return ["ciclo","gira la ruota",true]
	if can("doppia_p") and before_!=shape(): return ["doppia_p","porta due pelli insieme"]
	if can("mano_2") and (shape()==0 and worst<70. or shape()==1 and (f.wind>0. or Rules.tier(g,f)<Rules.BOSS) or shape()==2 and gap(f)<15.): return ["mano_2",HANDS[shape()][1][14],true]
	return ["mano_1",HANDS[shape()][0][14]] if can("mano_1") else []

func shy(key) -> bool: return key==KEY_5

func moment(id,f) -> String:
	var t: Array = think(f) if f else []
	return t[1] if t and t[0]==id else ""

func panel() -> Array:
	var list := []
	for i in 3: list.append([FORMS[i][1],FORMS[i][2] if vigour[i]>=25. else "ff7a5a",FORMS[i][0],vigour[i]/100.,i==shape()])
	var rows := []
	if locked_: rows.append(words("L’ORSO È FURIOSO","ff9a5a"))
	elif spec=="radici": rows.append(dots("Semi",seeds.size(),3,"b8e08a"))
	rows.append(slots("Ruota %d"%ceili(wheel) if wheel>0. else "",list))
	return rows

func quiet() -> float: return .55 if shape()==2 else 1.

# The road on wings: quicker, and noticed later.
func roam(_g):
	if not knows("f_corvo") and g.path.level()<2:
		g.say("Pelle di Corvo • La impari al livello 4")
		return
	c.trade.become(c,0 if shape()==2 else 2)
	g.say("Volo basso • Vai più in fretta e i nemici ti notano da più vicino" if shape()==2 else "Torni con i piedi per terra")
