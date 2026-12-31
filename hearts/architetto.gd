extends "res://hearts/heart.gd"

# Architetto d'Ossa: one creature, and he decides what it is. Every piece is
# an organ with its own work; a piece can be put on, taken off and used, and
# the creature is worse without it. The order is his: he draws, it does.
const PIECES := {"artigli":["Artigli","knife","ff9a7a"],"costole":["Costole","shield","e8e0c8"],"ali":["Ali","feather","a8d8ff"],"cranio":["Cranio","skull","c8a0ff"]}
const PAGE := {
	"heart":["Cantiere d’ossa","Costruisci una creatura sola, pezzo per pezzo: Artigli feriscono, Costole attirano i colpi, Ali la rendono svelta, Cranio lancia. Ogni pezzo si può staccare e usare: lei ne resta senza."],
	"specs":{"costruttore":"Sette pezzi. Ogni disegno completo ha un effetto: due pezzi per tipo la rendono Perfetta, cinque uguali la rendono Estrema.","colosso":"La creatura consuma se stessa: è molto più forte, ma perde un pezzo ogni 7 secondi. Continua a costruire o cadrà.","osteomante":"I pezzi li porti tu. Artigli, Costole, Ali e Cranio cambiano il tuo corpo, e combatti da vicino."},
	"world":"Raccogli ossa, e con abbastanza ossa costruisci la creatura prima di combattere.",
	"res":["Midollo","bone","e8e0c8","energia",7.],
	"J":["scheggia","Scheggia","bone","e8e0c8",1,"colpo",9.,0.,0.,1.5,16.,{"moving":true},[],"Ferisce e raccoglie un osso. La creatura attacca lo stesso nemico.","raccogli ossa",[]],
	"K":["innesta","Innesta","anvil","fff0d0",1,"slancio",0.,1.,0.,1.,0.,{},[],"Spende 2 ossa: aggiunge alla creatura il pezzo disegnato. Senza creatura, la costruisce.","hai le ossa: aggiungi un pezzo",[]],
	"arts":[
		["disegna","Disegna","script-text","d8d0b8",2,"slancio",0.,.4,0.,0.,0.,{},[],"Scegli il prossimo pezzo: Artigli, Costole, Ali, Cranio.","cambia il prossimo pezzo",[]],
		["stacca","Stacca e scaglia","crosshairs","ffb090",4,"fine",10.,5.,0.,1.5,18.,{},[],"L’ultimo pezzo vola via: Artigli feriscono molto, Costole ti coprono, Ali ti portano lontano, Cranio spaventa e spezza il lancio.","usa l’ultimo pezzo",[]],
		["gabbia","Gabbia toracica","castle","f0e8d0",6,"difesa",8.,22.,0.,0.,0.,{},[],"La creatura si chiude intorno a te: per 5 secondi prende lei i colpi. Con le Costole ne sente la metà.","chiuditi nelle sue costole",["pericolo"]],
		["ossario","Ossario","grave-stone","c8b8a0",8,"slancio",0.,40.,0.,1.5,0.,{},[],"Dal terreno salgono 6 ossa, subito, e per 10 secondi innestare non ha attesa.","raccogli tutto",[]],
		["carica","Carica!","run-fast","ffd0a0",3,"controllo",12.,10.,0.,1.5,18.,{},[],"La creatura si getta sul nemico. Artigli: ferisce di più. Costole: lo provoca. Ali: colpisce tutti intorno. Cranio: lo stordisce.","lanciala su di lui",[]],
		["smonta","Smonta","undo-variant","b0a890",10,"cura",0.,30.,0.,1.5,0.,{},[],"Smonti tutta la creatura: ogni pezzo ti rende 9 vita e un osso.","riprenditi tutto",[]]],
	"faces":{}}
var draw := "artigli"
var ribs := 0.
var bones_ := 0.
var free_ := 0.
var grafts := 0
var broke := 0
var charges := 0
var decay := 7.
var breath := 3.
var worn := []

func start(_c):
	draw = "artigli"
	ribs = 0.
	free_ = 0.
	decay = 7.
	worn = []

func beast() -> Dictionary: return c.trade.body(c)
func parts() -> Array: return worn if spec=="osteomante" else c.trade.parts
func n(id: String) -> int: return parts().count(id)
func top() -> int: return 7 if spec=="costruttore" else 5
func alive_() -> bool: return spec=="osteomante" and not worn.is_empty() or not beast().is_empty()
func weapon() -> float: return .5 if spec!="osteomante" else .9+.2*n("artigli")
func span(id,s) -> float: return 3.6 if id=="scheggia" and spec=="osteomante" else s
func rest(id,s) -> float: return .1 if id=="innesta" and free_>0. else s

func shape() -> String:
	if spec!="costruttore": return ""
	var l := PIECES.keys().map(func(id): return n(id))
	if l.max()>=5: return "Estrema"
	return "Perfetta" if l.filter(func(x): return x>=1).size()==4 and parts().size()>=6 else ""

func block(id) -> String:
	if id=="innesta":
		if c.pool<2.: return "Servono 2 ossa"
		if parts().size()>=top() and alive_(): return "La creatura è completa"
	if id in ["stacca","smonta"] and parts().is_empty(): return "Non c’è nessun pezzo"
	if id in ["carica","gabbia"] and not alive_(): return "Prima costruisci"
	return ""

func does(id,k):
	var f = foe(k)
	match id:
		"scheggia":
			c.fx("bolt",g.hero.position+Vector3.UP,"morte",.7,c.a.at(k))
			hit(k,(.62 if spec!="osteomante" else .8+.32*n("artigli")),"morte")
			c.gain(1.)
			if beast(): beast().prey = k
			if spec=="osteomante" and n("cranio") and randf()<.25*n("cranio"): d.hold(g,f,"impaurito",1.5)
		"innesta": graft()
		"disegna":
			var l := PIECES.keys()
			draw = l[(l.find(draw)+1)%4]
			say("Prossimo: "+PIECES[draw][0],PIECES[draw][2])
		"stacca": throw(k)
		"gabbia":
			ribs = 5.
			c.fx("shield",g.hero.position,"morte",1.6)
		"ossario":
			c.gain(6.)
			free_ = 10.
			c.fx("rise",g.hero.position,"morte",2.)
		"smonta":
			var many := parts().size()
			c.a.mend(0,9.*many)
			if spec=="osteomante": worn = []
			else:
				c.minions.erase(beast())
				c.trade.parts = []
			c.gain(float(many))
		"carica":
			charges += 1
			var at: Vector3 = c.a.at(k)
			if spec=="osteomante": c.leap(k)
			else:
				beast().pos = spot(at+Vector3(1.3,0,0))
				beast().act = .4
				beast().prey = k
			c.fx("burst",at,"morte",1.4)
			if n("ali"): c.blast(at,2.5+.5*n("ali"),.5+.4*n("artigli")+.2*parts().size(),"morte")
			else: hit(k,.6+.45*n("artigli")+.2*parts().size(),"morte")
			if n("costole") and spec!="osteomante": d.hold(g,f,"fiacco_t",5.,.1*n("costole"))
			if n("cranio"): d.hold(g,f,"stordito",.8+.5*n("cranio"))

func graft():
	grafts += 1
	c.gain(-2.)
	if spec=="osteomante":
		worn.append(draw)
		c.fx("burst",g.hero.position,"morte",1.)
		return
	if beast().is_empty(): c.trade.parts = []
	c.trade.parts.append(draw)
	c.trade.build(c)
	fit()

func fit():
	var b := beast()
	if b.is_empty(): return
	b.power *= 1.25 if spec=="costruttore" else (1.7 if spec=="colosso" else 1.)
	if spec=="colosso": b.size *= 1.4
	match shape():
		"Perfetta": b.power *= 1.35
		"Estrema": b.power *= 1.6

func drop_():
	var p: String = parts().pop_back()
	if spec!="osteomante":
		if c.trade.parts.is_empty(): c.minions.erase(beast())
		else:
			c.trade.build(c)
			fit()
	return p

func throw(k: int):
	var p: String = drop_()
	c.fx("bolt",(g.hero.position if beast().is_empty() else beast().pos)+Vector3.UP,"morte",1.3,c.a.at(k))
	match p:
		"artigli": hit(k,2.4,"morte")
		"costole":
			hit(k,.6,"morte")
			c.ward(24.,9.)
		"ali":
			hit(k,1.1,"morte")
			c.blink(-7.)
			c.buff("swift.ali_o",4.,.4)
		"cranio":
			hit(k,1.2,"morte")
			if foe(k) and foe(k).singing() and not foe(k).firm: d.cut(g,foe(k))
			d.hold(g,foe(k),"impaurito",2.6)

func tick(_c,dt):
	ribs = maxf(0.,ribs-dt)
	free_ = maxf(0.,free_-dt)
	if spec=="osteomante":
		# The bones are on him: no creature walks, and the art of this way of
		# living makes the same bones stronger for a while.
		if c.trade.armed.is_empty(): c.trade.parts = worn.duplicate()
		if beast(): c.minions.erase(beast())
	if spec=="osteomante" and worn:
		c.buff("guard.ossa_h",.4,minf(.45,.13*n("costole")))
		c.buff("haste.ossa_h",.4,.1*n("ali"))
		c.buff("swift.ossa_h",.4,.07*n("ali"))
	if spec=="colosso" and beast() and d.fighting:
		decay -= dt
		if decay<=0.:
			decay = 7.
			drop_()
			say("Perde un pezzo","c8b8a0")
	if beast() and n("cranio") and d.fighting:
		breath -= dt*n("cranio")
		if breath<=0.:
			breath = 5.
			var k: int = c.a.chosen()
			if k:
				c.fx("bolt",beast().pos+Vector3.UP*2.,"morte",1.2,c.a.at(k))
				c.blast(c.a.at(k),3.,.9,"morte")

func parted(_c,m):
	if m.id=="creatura": broke += 1

func fooled(f,hurt_) -> bool:
	var b := beast()
	if b.is_empty(): return false
	var takes: bool = ribs>0. or n("costole")>0 and randf()<.22*n("costole") and flat(b.pos-f.actor.position).length()<6.
	if not takes: return false
	c.fx("spark",b.pos,"morte",1.3)
	c.hurt(b,float(Rules.harm(f))*hurt_*(.35 if n("costole") else .7))
	return true

# Worn bones take their part of every blow.
func hurt(_f,m) -> int:
	if spec!="osteomante": return m
	return maxi(1,int(m*(.45 if ribs>0. else 1.-.06*worn.size())))
func ripe(_f) -> bool: return parts().size()>=top() or shape()!=""

func want(f) -> String:
	if parts().is_empty(): return "artigli"
	if n("costole")<1 and (g.health<80 or spec=="osteomante"): return "costole"
	if spec=="osteomante" and n("costole")<2 and g.health<85: return "costole"
	if knows("disegna") and n("cranio")<1: return "cranio"
	if fighters(8.).size()>1 and n("ali")<1: return "ali"
	if spec=="costruttore" and n("ali")<1: return "ali"
	return "costole" if n("costole")<1 else "artigli"

func think(f) -> Array:
	var blow = coming(1.4)
	if can("gabbia") and (blow and grave(blow) or g.health<42): return ["gabbia","chiuditi nelle sue costole",true]
	if can("smonta") and g.health<30 and parts().size()>2: return ["smonta","riprenditi tutto",true]
	if can("stacca") and f.singing() and not f.firm and parts() and parts().back()=="cranio": return ["stacca","il Cranio gli spezza il canto",true]
	if can("carica") and (parts().size()>=2): return ["carica","lanciala su di lui",true]
	if can("ossario") and c.pool<3. and parts().size()<top()-1: return ["ossario","raccogli tutto",true]
	if c.pool>=2. and (parts().size()<top() or not alive_()):
		if draw!=want(f) and can("disegna"): return ["disegna","ti serve: "+PIECES[want(f)][0],true]
		if can("innesta"): return ["innesta","aggiungi: "+PIECES[draw][0],true]
	if can("stacca") and (parts().size()>=top() and c.pool>=4. or Rules.share(g,f)<.12 and parts() or parts() and parts().back()=="costole" and g.health<50): return ["stacca","usa l’ultimo pezzo",true]
	return ["scheggia","raccogli ossa"] if can("scheggia") else []

# The first key of the class grafts by an old plan: he now chooses himself.
func shy(key) -> bool: return key==KEY_5

func moment(id,f) -> String:
	var t: Array = think(f) if f else []
	return t[1] if t and t[0]==id else ""

func panel() -> Array:
	var list := []
	var all := parts()
	for i in top():
		if i<all.size(): list.append([PIECES[all[i]][1],PIECES[all[i]][2],"",1.,i==all.size()-1])
		else: list.append(["","5a5448","",1.,false])
	var b := beast()
	var rows := [slots(shape(),list)]
	if b: rows.append(gauge("Creatura",b.hp/b.max,"e8e0c8"))
	rows.append(words("Prossimo pezzo: "+PIECES[draw][0],PIECES[draw][2]))
	return rows

# Every road has its bones.
func roam(_g):
	if c.pool>=c.cap-.5:
		if beast().is_empty() and spec!="osteomante":
			c.trade.parts = []
			for id in ["artigli","costole","ali"]:
				draw = id
				graft()
			g.say("Raccolta • La creatura ti accompagna, con tre pezzi")
		else: g.say("Raccolta • Ne porti già quante puoi")
		return
	c.gain(4.)
	c.fx("rise",g.hero.position,"morte",1.)
	g.say("Raccolta • Hai trovato quattro ossa")
