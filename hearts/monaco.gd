extends "res://hearts/heart.gd"

# Monaco: grammar. Punch, kick and palm are letters, three of them are a word,
# and the word depends on the order. The same letter twice spoils it, the same
# word twice breaks the discipline. Every letter also moves him around the foe.
const LETTERS := {"P":["Pugno","gesture-tap","ffd098"],"C":["Calcio","feather","c8f0ff"],"M":["Palmo","gesture-pinch","8fe0d0"]}
const FORMS := {
	"PCP":["Tigre","ferisce forte","ff9a5a"],"CPC":["Gru","ferisce e ti porta alle spalle","c8f0ff"],"PMC":["Drago","colpisce tutti davanti","ffb050"],
	"MPC":["Serpente","avvelena e indebolisce","9be070"],"PCM":["Montagna","lo atterra","d8c0a0"],"CMP":["Onda","ti cura","8fd0ff"],
	"MCP":["Fulmine","ti ridà energia","fff08a"],"CPM":["Specchio","il prossimo colpo non ti tocca","e0e8ff"],"PMP":["Toro","rompe la difesa","ffb0a0"],
	"MPM":["Nebbia","sei più difficile da colpire","d0d8e0"],"CMC":["Vento","sei più veloce","b0ffe0"],"MCM":["Radice","lo blocca sul posto","93d78b"]}
const PAGE := {
	"heart":["Forme","Pugno, Calcio e Palmo: tre mosse in fila fanno una Forma, e l’ordine decide quale. Mai la stessa mossa due volte, mai la stessa Forma due volte: la Disciplina cresce solo se cambi."],
	"specs":{"millemani":"Le Forme sono di quattro mosse e valgono il doppio: la quarta ripete l’effetto della prima Forma che contiene.","acqua":"I danni che subisci scorrono in un bacino e ti feriscono dopo. Ogni Forma ne lava via una parte.","palmo":"Ogni Forma diversa lascia una vibrazione nel nemico. Il Tocco dei meridiani le fa suonare tutte."},
	"world":"Mediti: recuperi 12 vita e parti con la Disciplina già alta.",
	"res":["Energia","flash","ffe070","energia",11.],
	"J":["pugno","Pugno","gesture-tap","ffd098",1,"colpo",18.,0.,0.,1.,3.2,{},[],"Una mossa: Pugno. Avanzi di un passo.","continua la Forma",[]],
	"K":["calcio","Calcio","feather","c8f0ff",1,"colpo",18.,0.,0.,1.,3.4,{},[],"Una mossa: Calcio. Giri attorno al nemico di un quarto.","continua la Forma",[]],
	"arts":[
		["palmo_m","Palmo","gesture-pinch","8fe0d0",2,"colpo",18.,0.,0.,1.,3.2,{},[],"Una mossa: Palmo. Respinge il nemico di un passo.","continua la Forma",[]],
		["meridiani","Tocco dei meridiani","sync","ffe39a",4,"fine",10.,3.,0.,1.,3.2,{},[],"Spende tutta la Disciplina, da 1 a 5: più ne hai, più ferisce.","la Disciplina è piena",[]],
		["quiete","Respiro profondo","candle","a8e0ff",6,"cura",0.,30.,0.,1.5,0.,{"channel":3.,"every":.5},[["cura_me",6.],["energia",6.]],"Tre secondi fermo: recuperi 36 vita e 36 energia. La Forma in corso non si perde.","fermati a respirare",[]],
		["vuoto","Mente vuota","circle-double","fff0c0",8,"slancio",0.,45.,0.,0.,0.,{},[],"Le prossime sei mosse non costano nulla e sono istantanee.","la mente è libera",[]],
		["spazzata_m","Spazzata","waves","ffb080",7,"controllo",15.,18.,0.,1.,0.,{"span":4.},[["stordisci_tutti",4.,1.6]],"Stordisce chi è vicino. Vale come la mossa che manca alla Forma.","completa la Forma e fermali",[]],
		["passo","Passo del loto","flower","ffc0e0",10,"difesa",0.,9.,0.,0.,10.,{},[],"Scivoli alle spalle del nemico e per un secondo e mezzo subisci la metà. La Forma non si perde.","spostati",[]]],
	"faces":{}}
var word := ""
var before := ""
var discipline := 0
var free := 0
var idle := 0.
var made := {}
var tones := {}
var basin := 0.
var mirror := 0.

func start(_c):
	word = ""
	before = ""
	discipline = 0
	tones.clear()
	basin = 0.

func known_blows() -> bool: return false
func weapon() -> float: return .6
func price(id,n) -> float: return 0. if free>0 and id in ["pugno","calcio","palmo_m"] else n
func pace(id,n) -> float: return .55 if free>0 and id in ["pugno","calcio","palmo_m"] else n

func block(id) -> String:
	return "Prima completa una Forma" if id=="meridiani" and discipline<1 else ""

func letter(ch: String,k: int):
	idle = 0.
	free = maxi(0,free-1)
	if word.ends_with(ch):
		# The same twice: the word is lost.
		say("Forma spezzata","c0a0a0")
		word = ch
		discipline = maxi(0,discipline-1)
		return
	word += ch
	if word.length()<(4 if spec=="millemani" and c.level>=3 else 3): return
	var form: String = word.left(3)
	complete(form,k)
	if word.length()==4: complete(word.right(3),k,false)
	word = ""

func complete(id: String,k: int,counts:=true):
	var f = foe(k)
	var t: Array = FORMS.get(id,FORMS.PCP)
	if counts:
		discipline = mini(5,discipline+1) if id!=before else 0
		before = id
		made[id] = made.get(id,0)+1
		say("Forma: "+t[0],t[2])
		basin *= .55
		if spec=="palmo": tones.get_or_add(k,{})[id] = 14.
	var m := 1.+.12*discipline
	match id:
		"PCP": hit(k,1.5*m,"ferro")
		"CPC":
			hit(k,1.1*m,"ferro")
			c.behind(k)
			g.dash = 0.
		"PMC":
			for o in c.cone(5.,.2,1.05*m,"fuoco"): c.push(o,g.hero.position,1.)
		"MPC":
			c.dot(k,"serpe",.2*m,8,1.,"natura")
			d.hold(g,f,"fiacco_t",8.,.2)
		"PCM":
			hit(k,.7*m,"ferro")
			d.hold(g,f,"stordito",1.6)
		"CMP": c.heal(13.*m)
		"MCP":
			hit(k,.6*m,"fulmine")
			d.fill(g,38.)
		"CPM": mirror = 6.
		"PMP":
			hit(k,.8*m,"ferro")
			c.mark(k,"esposto",14.,14.,8.)
		"MPM": c.buff("guard.nebbia",5.,.35)
		"CMC":
			c.buff("haste.vento",6.,.25)
			c.buff("swift.vento",6.,.25)
		"MCM": d.hold(g,f,"radicato",3.)
	c.fx("slash",c.a.at(k),"ferro",1.2)

func does(id,k):
	match id:
		"pugno":
			hit(k,.62,"ferro")
			letter("P",k)
		"calcio":
			hit(k,.66,"ferro")
			if g.foes.has(k): c.a.go(beside(g.foes[k],1.7,PI*.5))
			letter("C",k)
		"palmo_m":
			hit(k,.58,"ferro")
			c.push(k,g.hero.position,1.)
			letter("M",k)
		"meridiani":
			var m := .5+.55*discipline
			if spec=="palmo" and tones.has(k):
				m += .4*tones[k].size()*(1.+.15*tones[k].size())
				tones.erase(k)
				c.fx("burst",c.a.at(k),"anima",1.8)
			discipline = 0
			hit(k,m,"anima")
		"vuoto": free = 6
		"spazzata_m":
			var k_: int = c.a.chosen()
			if k_: letter(joker(),k_)
		"passo":
			c.behind(k)
			c.buff("guard.passo",1.5,.5)

func used(_c,slot,k):
	# The two arts of the class are letters too.
	c.trade.steps = []
	c.pool = 0.
	if slot<2 and c.alive(k if k else c.a.chosen()): letter(["C","M"][slot],k if k else c.a.chosen())

# What is still missing for a form that is not the last one.
func wanted() -> String:
	var letters_: Array = ["P","C"]+(["M"] if knows("palmo_m") else [])
	var best := ""
	var most := -INF
	for id in FORMS:
		if not id.begins_with(word.left(3)) or not Array(id.split("")).all(func(x): return x in letters_): continue
		var v: float = {"PCP":3.,"CPC":2.6,"PMC":2.2+fighters(5.).size(),"MPC":2.9 if d.left_on(g,c.a.chosen(),"serpe")<3. else .5,"PCM":2.,"CMP":(100-g.health)*.09,"MCP":(70.-d.energy)*.09,"CPM":3.4 if coming(5.) else 1.2,"PMP":2.8 if c.marked(c.a.chosen(),"esposto")<=0. else 1.,"MPM":1.3 if g.health>60 else 2.5,"CMC":2.1,"MCM":.4}.get(id,1.)
		v -= 1.6*made.get(id,0)/maxf(1.,made.size())
		if spec=="palmo" and tones.get(c.a.chosen(),{}).has(id): v -= 2.
		if id==before: v -= 9.
		if v>most:
			most = v
			best = id
	return best

func joker() -> String:
	var w := wanted()
	if word.length()==3: return "C" if word.ends_with("P") else "P"
	return w[word.length()] if w else ("P" if not word.ends_with("P") else "C")

func hurt(_f,n) -> int:
	if mirror>0.:
		mirror = 0.
		say("Specchio","e0e8ff")
		return 0
	if spec=="acqua":
		basin += n*.6
		return maxi(1,int(n*.4))
	return n

func tick(_c,dt):
	mirror = maxf(0.,mirror-dt)
	idle += dt
	if idle>6. and d.casting.is_empty():
		word = ""
		if idle>12.: discipline = 0
	if basin>0.:
		var n := minf(basin,dt*(1.5+basin*.06))
		basin -= n
		c.a.bleed(n)
	for k in tones.keys():
		if not g.foes.has(k): tones.erase(k)
	c.trade.steps = []

# Whoever carries his wounds in a basin strikes heavier.
func dealt(_f,n,_how) -> int: return int(n*1.3) if spec=="acqua" else n

func ripe(_f) -> bool: return discipline>=4

func think(f) -> Array:
	if can("quiete") and g.health<48 and not coming(2.5): return ["quiete","fermati a respirare",true]
	if can("passo") and (coming(1.) or d.Lore.threat(g,.8)): return ["passo","spostati",true]
	if can("meridiani") and (discipline>=5 or discipline>=2 and Rules.share(g,f)<.15): return ["meridiani","la Disciplina è piena",true]
	if can("vuoto") and Rules.share(g,f)>.4: return ["vuoto","la mente è libera",true]
	if can("spazzata_m") and word.length()==2 and fighters(4.).size()>1: return ["spazzata_m","completa la Forma e fermali",true]
	var ch := joker()
	var id: String = {"P":"pugno","C":"calcio","M":"palmo_m"}[ch]
	var goal := wanted()
	if can(id): return [id,"verso la Forma: "+FORMS[goal][0] if goal else "chiudi la Forma",word.length()>0]
	return [null,"Aspetta l’energia: la Forma ti aspetta"] if d.energy<18. and free==0 else []

func leans() -> bool: return word==""
# Its own first two arts are letters: the player chooses them, the advice does not.
func shy(key) -> bool: return key in [KEY_5,KEY_6]

func moment(id,f) -> String:
	var t: Array = think(f) if f else []
	return t[1] if t and t[0]==id else ""

func panel() -> Array:
	var top := 4 if spec=="millemani" and c.level>=3 else 3
	var list := []
	for i in top:
		var ch: String = word[i] if i<word.length() else ""
		list.append([LETTERS[ch][1],LETTERS[ch][2],LETTERS[ch][0],1.,true] if ch else ["","6a6470","",1.,false])
	var rows := [dots("Disciplina",discipline,5,"ffe39a"),slots("",list)]
	if spec=="acqua" and basin>=1.: rows.append(gauge("Bacino",basin/60.,"8fd0ff","%d"%basin))
	elif mirror>0.: rows.append(words("SPECCHIO","e0e8ff"))
	return rows

func brand(f) -> Array:
	return [tones[f.key].size()/8.,"b8e4ff","%d vibrazioni"%tones[f.key].size()] if tones.has(f.key) else []

# To breathe where one stands, before the next fight.
func roam(_g):
	c.fx("ring",g.hero.position,"anima",2.)
	c.heal(12.)
	discipline = mini(3,discipline+1)
	idle = -20.
	d.gcd = 1.5
	g.say("Meditazione • Disciplina %d per il prossimo scontro"%discipline)
