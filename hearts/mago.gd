extends "res://hearts/heart.gd"

# Mago: he writes before he speaks. Fire, frost and arcane are glyphs; up to
# three of them are a formula, and the mixture decides which spell comes out.
# The time is in the writing, the choice in what to write for this enemy.
const GLYPHS := {"F":["Fuoco","flare","ff8a4a"],"G":["Gelo","snowflake","9adcff"],"A":["Arcano","star-four-points","b8a0ff"]}
# Mixture in the order A F G: name, seconds, what it is for.
const FORMULAS := {
	"F":["Vampa",.5,""],"G":["Brina",.5,""],"A":["Dardo arcano",.5,""],
	"FF":["Fiammata",1.,"ferisce"],"GG":["Morsa",.8,"rallenta"],"AA":["Lampo",.8,"ferisce"],"FG":["Vapore lieve",.8,"indebolisce"],"AF":["Scintille",1.,"ferisce i vicini"],"AG":["Velo di brina",.6,"ti copre"],
	"FFF":["Globo di fuoco",1.9,"ferisce e brucia"],"GGG":["Tomba di ghiaccio",1.3,"lo blocca"],"AAA":["Raggio arcano",1.4,"ferisce e ridà mana"],
	"FFG":["Vapore",1.3,"acceca chi è vicino a lui"],"FGG":["Frantumazione",1.5,"fa a pezzi chi è bloccato"],"AFF":["Meteora",1.9,"cade su tutti"],
	"AGG":["Barriera",.9,"ti protegge e ti cura un poco"],"AAF":["Catena di fuoco",1.5,"salta su cinque"],"AAG":["Tempo sospeso",1.1,"accelera te"],"AFG":["Prisma",1.7,"lo scopre a tutto"]}
const PAGE := {
	"heart":["Formule","Scrivi fino a tre glifi di Fuoco, Gelo o Arcano, poi lancia: la combinazione decide l’incanto. Dieci formule complete, ognuna per un momento diverso. Una puoi tenerla da parte."],
	"specs":{"piromante":"Dopo ogni incanto un glifo di Fuoco resta acceso sulla pagina: scrivi prima, ma devi farci i conti.","criomante":"Chi è bloccato resta di ghiaccio più a lungo, e la Frantumazione rimbalza sui vicini: prepara, poi rompi.","arcanista":"La pagina ha quattro glifi. Il quarto non cambia l’incanto: lo rende più forte della metà."},
	"world":"Studi: prepari una formula per il prossimo scontro.",
	"res":["Mana","star-four-points","5aa8ff","mana",3.4],
	"J":["g_fuoco","Glifo di Fuoco","flare","ff8a4a",1,"colpo",5.,0.,0.,.65,0.,{"moving":true},[],"Scrivi un glifo di Fuoco. Anche camminando.","ti serve il Fuoco",[]],
	"K":["g_gelo","Glifo di Gelo","snowflake","9adcff",1,"colpo",5.,0.,0.,.65,0.,{"moving":true},[],"Scrivi un glifo di Gelo. Anche camminando.","ti serve il Gelo",[]],
	"arts":[
		["lancia","Lancia la formula","book-open-variant","ffe39a",1,"fine",0.,0.,1.5,1.,20.,{},[],"Lancia ciò che hai scritto. Da fermo: più è complesso, più tempo ci vuole.","la formula è pronta",[]],
		["g_arcano","Glifo d’Arcano","star-four-points","b8a0ff",4,"colpo",5.,0.,0.,.65,0.,{"moving":true},[],"Scrivi un glifo d’Arcano. Anche camminando.","ti serve l’Arcano",[]],
		["specchio","Specchio di mana","shield-sun","a8c8ff",6,"difesa",0.,30.,0.,0.,0.,{},[],"Per 6 secondi metà delle ferite la paga il mana.","paga con il mana",["pericolo"]],
		["memoria","Pagina segreta","script-text","ffd8a0",8,"slancio",0.,16.,0.,0.,0.,{},[],"Metti da parte la formula scritta. Premi ancora quando vuoi: parte all’istante, anche camminando.","tieni una formula per dopo",[]],
		["agnello","Forma d’agnello","paw","f0f0ff",5,"controllo",10.,20.,1.6,1.5,20.,{"altro":true},[["trasforma",8.]],"Un nemico che non stai colpendo diventa un agnello per 8 secondi, finché nessuno lo tocca.","togline uno di mezzo",["folla:2"]],
		["doppia","Doppia lettura","sync","d0b8ff",10,"slancio",10.,24.,0.,0.,0.,{},[],"Il prossimo incanto parte due volte, la seconda più debole.","il prossimo vale doppio",[]]],
	"faces":{"globo":["Brucia","flare","ff8a4a"]}}
var page_ := ""
var kept := ""
var mirror := 0.
var twice := false
var cast_ := {}

func start(_c):
	page_ = ""
	mirror = 0.
	twice = false

func weapon() -> float: return .5
func known_blows() -> bool: return false
func top() -> int: return 4 if spec=="arcanista" else 3

static func sorted(w: String) -> String:
	var l := Array(w.split("",false))
	l.sort()
	return "".join(l)

func formula(w: String) -> String: return sorted(w.left(3))
func cast_time(id,n) -> float: return FORMULAS[formula(page_)][1] if id=="lancia" and page_ else n

func block(id) -> String:
	if id.begins_with("g_") and page_.length()>=top(): return "La pagina è piena • Lancia"
	if id=="lancia" and not page_: return "Prima scrivi un glifo"
	if id=="memoria" and not kept and page_.length()<3: return "Serve una formula intera"
	return ""

func write(ch: String):
	page_ += ch
	c.fx("spark",g.hero.position+Vector3.UP*1.2,{"F":"fuoco","G":"gelo","A":"arcano"}[ch],.8)

func does(id,k):
	match id:
		"g_fuoco": write("F")
		"g_gelo": write("G")
		"g_arcano": write("A")
		"lancia":
			var w := page_
			page_ = "F" if spec=="piromante" and w.length()>=3 else ""
			speak(w,k,1.)
		"specchio": mirror = 6.
		"doppia": twice = true
		"memoria":
			if kept:
				var w := kept
				kept = ""
				d.rests.memoria = 10.
				var k_: int = c.a.chosen()
				if k_ or w in ["AGG","AAG"]: speak(w,k_,1.)
			else:
				kept = page_
				page_ = ""
				d.rests.erase("memoria")
				say("Tieni: "+FORMULAS[formula(kept)][0],"ffd8a0")

func speak(w: String,k: int,part: float):
	# The page may have been put aside while the spell was on its way.
	if not w: return
	if not c.alive(k) and not formula(w) in ["AG","AGG","AAG"]: return
	var id := formula(w)
	cast_[id] = cast_.get(id,0)+1
	var m := part*(1.5 if w.length()>3 else 1.)
	var f = foe(k)
	var at: Vector3 = c.a.at(k) if k else g.hero.position
	if k and not id in ["AGG","AAG","AG"]: c.fx("bolt",g.hero.position+Vector3.UP,{"F":"fuoco","G":"gelo","A":"arcano"}[id[-1]],1.,at)
	match id:
		"F","G","A": hit(k,.55*m,{"F":"fuoco","G":"gelo","A":"arcano"}[id])
		"FF":
			hit(k,1.35*m,"fuoco")
			c.dot(k,"globo",.12,4,1.,"fuoco")
		"GG":
			hit(k,.9*m,"gelo")
			d.hold(g,f,"rallentato",6.,.5)
		"AA": hit(k,1.4*m,"arcano")
		"FG":
			hit(k,1.*m,"arcano")
			d.hold(g,f,"fiacco_t",6.,.2)
		"AF": c.blast(at,3.6,1.*m,"fuoco")
		"AG": c.ward(12.*m,8.)
		"FFF":
			hit(k,2.5*m,"fuoco")
			c.dot(k,"globo",.22,8,1.,"fuoco")
		"GGG":
			hit(k,1.1*m,"gelo")
			d.hold(g,f,"radicato",7. if spec=="criomante" else 5.)
			c.mark(k,"gelato",1.,1.,10. if spec=="criomante" else 7.)
			if spec=="criomante": c.ward(12.,8.)
		"AAA":
			for i in 3: c.later(.15*i,func(): hit(k,.8*m,"arcano"))
			d.fill(g,16.)
		"FFG":
			for o in c.blast(at,5.,1.*m,"gelo"): d.hold(g,foe(o),"accecato",3.)
			for o in c.near(at,5.): d.hold(g,foe(o),"fiacco_t",7.,.25)
		"FGG":
			var ice: bool = c.marked(k,"gelato")>0. or f.root>0. or Rules.held(f,"radicato")>0.
			hit(k,(3.7 if ice else 1.6)*m,"gelo")
			if ice:
				c.unmark(k,"gelato")
				f.held.erase("radicato")
				c.fx("shatter",at,"gelo",1.8)
				if spec=="criomante":
					for o in c.near(at,6.):
						if o!=k: hit(o,1.4*m,"gelo")
		"AFF":
			c.zone("presagio",at,4.6,1.,9.,"fuoco")
			c.later(.9,func():
				c.fx("column",at,"fuoco",2.2)
				c.blast(at,4.6,2.1*m,"fuoco",.8))
		"AGG":
			# The only thing that gives him back what he has lost.
			c.ward(38.*m,12.)
			c.a.mend(0,10.*m)
		"AAF":
			var last := at
			var p := 1.7*m
			for o in c.near(at,9.).slice(0,5):
				c.fx("beam",last,"fuoco",.6,c.a.at(o))
				last = c.a.at(o)
				hit(o,p,"fuoco")
				p *= .85
		"AAG":
			c.buff("haste.sospeso",9.,.3)
			for id_ in d.rests: d.rests[id_] = maxf(0.,d.rests[id_]-5.)
		"AFG":
			hit(k,2.*m,"arcano")
			c.mark(k,"esposto",18.,18.,10.)
	c.gain(8.)
	if twice and part>=1.:
		twice = false
		c.later(.45,func(): speak(w,k,.6))

func hurt(_f,n) -> int:
	if mirror>0. and d.energy>n*.6:
		d.energy -= n*.6
		return maxi(1,int(n*.45))
	return n

# Frost and Fire of the class are written on the page as well.
func used(_c,slot,_k):
	if slot<2 and page_.length()<top(): write("G" if slot==0 else "F")

func tick(_c,dt): mirror = maxf(0.,mirror-dt)
func ripe(f) -> bool: return c.marked(f.key,"gelato")>0.

# What is worth writing now.
func wish(f) -> String:
	var a := knows("g_arcano")
	var many: int = c.near(f.actor.position,5.).size()
	var ice: bool = c.marked(f.key,"gelato")>1.5
	var out := "FFF"
	var most := -INF
	for id in FORMULAS:
		if id.length()<3 or "A" in id and not a: continue
		var v: float = {"FFF":3.2,"GGG":2.4 if not ice and Rules.tier(g,f)<Rules.BOSS and not Rules.immune(g,f,"radicato") and Rules.share(g,f)>.2 else 0.,"AAA":2.5+(45.-d.energy)*.05,"FFG":1.5+.7*(many-1),"FGG":5. if ice else 1.4,"AFF":2.+.9*many,"AGG":(88.-g.health)*.1 if c.shield<8. else 0.,"AAF":1.7+1.1*(many-1),"AAG":2.9 if not c.has("haste.sospeso") and Rules.share(g,f)>.4 else 0.,"AFG":3.6 if c.marked(f.key,"esposto")<=0. and Rules.share(g,f)>.3 else 1.6}.get(id,0.)
		if spec=="criomante" and id.count("G")>1: v += 1.
		if spec=="arcanista" and "A" in id: v += .7
		if spec=="piromante" and "F" in id: v += .5
		# What is already on the page must fit.
		var left_: String = id
		var fits := true
		for ch in page_.left(3):
			if ch in left_: left_ = left_.erase(left_.find(ch))
			else: fits = false
		if fits and v>most:
			most = v
			out = id
	return out

func think(f) -> Array:
	if can("specchio") and (coming(1.3) or g.health<45) and d.energy>35.: return ["specchio","metà ferita la paga il mana" if d.few(g) else "paga con il mana",true]
	if not d.casting.is_empty(): return [null,"Resta fermo finché lanci"]
	if kept and can("memoria") and (g.travel().length()>.05 or Rules.share(g,f)<.2 or coming(1.5)): return ["memoria","è il momento della formula segreta",true]
	if can("agnello") and fighters(14.).size()>1 and d.object(g,d.art_key("agnello",g)) and page_=="": return ["agnello","togline uno di mezzo",true]
	if page_.length()>=mini(top(),3) or page_ and d.energy<5.:
		if page_.length()<top() and d.energy>12.: return [{"F":"g_fuoco","G":"g_gelo","A":"g_arcano"}["A" if knows("g_arcano") else "F"],"un quarto glifo la rafforza",true]
		if can("memoria") and not kept and not formula(page_) in ["FGG","AGG"]: return ["memoria","tieni questa per dopo",true]
		if can("doppia") and formula(page_) in ["FFF","FGG","AFF"]: return ["doppia","questa vale doppio",true]
		if can("lancia"): return ["lancia",FORMULAS[formula(page_)][0]+": "+FORMULAS[formula(page_)][2],true]
		return []
	var goal := wish(f)
	var rest_ := goal
	for ch in page_:
		if ch in rest_: rest_ = rest_.erase(rest_.find(ch))
	if rest_:
		var id: String = {"F":"g_fuoco","G":"g_gelo","A":"g_arcano"}[rest_[0]]
		if can(id): return [id,("%d di 3 per %s"%[page_.length()+1,FORMULAS[goal][0]]) if d.few(g) else "verso "+FORMULAS[goal][0],true]
	return [null,"Il mana torna da sé"]

func leans() -> bool: return page_==""

func moment(id,f) -> String:
	var t: Array = think(f) if f else []
	return t[1] if t and t[0]==id else ""

func panel() -> Array:
	var list := []
	for i in top():
		var ch: String = page_[i] if i<page_.length() else ""
		list.append([GLYPHS[ch][1],GLYPHS[ch][2],"",1.,true] if ch else ["","5a5a70","",1.,false])
	if kept: list.append(["script-text","ffd8a0",FORMULAS[formula(kept)][0].get_slice(" ",0),1.,true])
	var name_: String = FORMULAS[formula(page_)][0]+(" ×2" if twice else "") if page_ else ""
	return [words(name_,"ffe39a"),slots("",list)] if page_ else [slots("",list)]

func brand(f) -> Array: return [c.marks[f.key].gelato.left/10.,"9adcff","Di ghiaccio: Frantumalo"] if c.marked(f.key,"gelato")>0. else []

# A formula written in peace waits for the fight.
func roam(_g):
	if kept:
		g.say("Pagina segreta • Hai già pronta: "+FORMULAS[formula(kept)][0])
		return
	kept = ["FFF","AFG","AGG"][randi()%3] if knows("g_arcano") else "FFF"
	c.fx("ring",g.hero.position,"arcano",1.4)
	g.say("Studio • Tieni pronta %s per il prossimo scontro"%FORMULAS[formula(kept)][0] if knows("memoria") else "Studio • Imparerai a tenere da parte una formula al livello 8")
	if not knows("memoria"):
		kept = ""
		page_ = "FF"
