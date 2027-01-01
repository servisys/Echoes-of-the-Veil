extends RefCounted

# ?prova=tattica: the yard where the tactical combat is tried. A class and a
# level are chosen, then six fights on the grave road, each teaching one thing,
# up to the Custode della Frattura. Nothing is saved.
const Husk = preload("res://husk.gd")
const Tactics = preload("res://tactics.gd")
const Boss = preload("res://war_boss.gd")
const FIRST := 8100
const HOME := Vector3(0,0,-52)
# place, name, what it teaches, who waits: kind, duty, strength, title.
const ROWS := [
	[Vector3(1,0,-64),"Uno contro uno","Scegli il nemico: l’arma colpisce da sola, le abilità le decidi tu.",[[Husk.HUSK,Tactics.NONE,1.,"Svuotato"]]],
	[Vector3(-1,0,-82),"Il Guaritore","Uno colpisce, l’altro lo cura. Chi batti per primo?",[[Husk.HUSK,Tactics.BRUTE,1.,""],[Husk.MOURNER,Tactics.HEAL,.8,""]]],
	[Vector3(1,0,-101),"Tre mestieri","Interrompi quello che conta: un lancio, un ordine, oppure chi salta alle spalle.",[[Husk.HUSK,Tactics.CAST,.75,""],[Husk.SOLDIER,Tactics.LEAD,.85,""],[Husk.HUSK,Tactics.KNIFE,.7,""]]],
	[Vector3(-1,0,-118),"Il Richiamatore","Se finisce il richiamo ne arriva un altro.",[[Husk.MOURNER,Tactics.CALLER,1.3,""],[Husk.HUSK,Tactics.BRUTE,.9,""]]],
	[Vector3(0,0,-130),"Il Campione","Un colpo grigio non si interrompe: serve una difesa.",[[Husk.CAPTAIN,Tactics.LEAD,1.85,"Il Campione"]]],
	[Vector3(0,0,-137),"Il Custode della Frattura","Tre fasi. Leggi la barra, scegli chi colpire, conserva qualcosa.",[]]]
const LEVELS := [1,5,10,20]
# The duel holds this yard: the yard must not hold it back, or neither would
# ever be freed.
var duel_: WeakRef
var d:
	get: return duel_.get_ref()
var beaten := []
var level := 10
var close_ := 0.
# How much of their blows is felt here.
var bite := 1.
# And by those who fight for the hero.
var wear := 1.
# And of the spell that had to be broken.
var grave := 1.

func setup(g,duel):
	duel_ = weakref(duel)
	d.lessons = 4
	d.welcomed = true
	d.briefed = true
	g.path.renown = 0
	g.path.feats = 0
	g.loot.worn[0] = -1
	g.land.road.refresh(g)
	pick(g,"guerriero",10,false)

func welcome(g):
	offer(g,"PROVA TATTICA","Scegli un nemico con un tocco o con Tab. L’arma lo colpisce da sola, le abilità condividono una pausa di un secondo e mezzo.\n\nCon chi vuoi combattere?")

func offer(g,title: String,story: String):
	var V = d.Lore.Vocations
	var rows := []
	for id in V.GROUPS:
		rows.append([V.GROUPS[id][0]+"\n"+", ".join(V.group(id).map(func(v): return V.page(v).name.trim_prefix("Signore del ").get_slice(" ",0))),group.bind(g,id,title,story)])
	g.land.road.sheet(g,title,story,rows)

func group(g,id: String,title: String,story: String):
	var V = d.Lore.Vocations
	var rows := []
	for who in V.group(id):
		rows.append([V.page(who).name+"\n"+V.page(who).duel.role,levels.bind(g,who)])
	rows.append(["Altri mestieri",offer.bind(g,title,story)])
	g.land.road.sheet(g,V.GROUPS[id][0].to_upper(),"Con chi vuoi combattere?",rows)

func levels(g,who: String):
	var rows := []
	for lv in LEVELS:
		rows.append(["Livello %d"%lv,func(): pick(g,who,lv); mates(g)])
	g.land.road.sheet(g,"A CHE LIVELLO?","Le abilità arrivano un po’ alla volta: a 1 ne hai poche, a 10 le hai tutte.",rows)

func mates(g):
	var go := func(list: Array):
		d.company = list
		g.close()
		g.refresh()
	g.land.road.sheet(g,"DA SOLO O IN COMPAGNIA?","I compagni li muove il gioco, tu dai gli ordini. Con loro i nemici reggono di più.",[
		["Da solo",go.bind([])],["Con Oreste\nTank",go.bind(["oreste"])],["Con Ilde\nHealer",go.bind(["ilde"])],["Oreste e Ilde",go.bind(["oreste","ilde"])],["Con Nerio\nAttaccante",go.bind(["nerio"])]])

func pick(g,who: String,lv: int,again:=true):
	level = lv
	g.path.renown = 0
	g.path.feats = 0
	g.path.grow_to(lv)
	g.path.choose(who)
	g.path.spec = d.Lore.Vocations.page(who).specs.keys()[0] if lv>2 else ""
	g.path.forget()
	g.CharacterSheet.Trade.Talents.plant(g.path)
	g.craft.sync(g)
	if again:
		g.close()
	restart(g,0)

func restart(g,done:=0):
	for key in g.foes.keys():
		g.land.road.remove(g,key)
	g.cancel_motion()
	g.impact.clear()
	g.battle_bar.clear()
	beaten = range(done)
	d.beaten = beaten
	d.hush()
	g.hero.position = HOME if done==0 else ROWS[mini(done,ROWS.size()-1)][0]+Vector3(0,0,13)
	g.yaw = 0.
	g.facing = Vector3.FORWARD
	g.hero.rotation.y = 0.
	g.health = 100
	g.satchel.tonics = 3
	g.satchel.wait = 0.
	for key in ["riposte","echo","dash","parry_wait"]:
		g.set(key,0.)
	g.arts.second = 0.
	g.arts.blood = 0.
	g.battle_bar.cooldown = 0.
	d.rests.clear()
	d.drunk = false
	d.shell = 0.
	d.gcd = 0.
	d.swing = 0.
	d.woes.clear()
	if done==0:
		d.clock = 0.
		d.broken = 0
	d.early = 0
	d.chain = 0
	d.fighting = false
	if g.craft.active:
		g.craft.c.clear(true)
	d.energy = d.rested_amount(g)
	d.price(g)
	for m in d.squad:
		m.leave()
	d.squad = []
	# One at a time: who waits further on would hear the fight and join it.
	place(g,done)

func place(g,p: int):
	var spot: Vector3 = ROWS[p][0]
	if p==ROWS.size()-1:
		var boss := Boss.new(g.land,FIRST+p*10,spot)
		enter(g,boss,p,1.)
		return
	for i in ROWS[p][3].size():
		var plan: Array = ROWS[p][3][i]
		var foe := Husk.new(g.land,FIRST+p*10+i,plan[0],spot+Vector3(2.8*i-1.4*(ROWS[p][3].size()-1),0,-1.8*i),p*3+i)
		foe.enlisted = true
		foe.duty = plan[1]
		if plan[0]==Husk.CAPTAIN:
			foe.gifts = []
			foe.set_meta("mini",true)
		foe.vital = int(foe.vital*plan[2]) if plan[0]!=Husk.MOURNER else int(130*plan[2])
		if foe.duty==Tactics.BRUTE:
			Tactics.bear(foe)
			foe.plate_.hide()
		if plan[3]:
			foe.title = plan[3]
		enter(g,foe,p,1.)

func enter(g,foe,p: int,_part: float):
	foe.set_meta("yard",p)
	foe.rank = level
	foe.vital = int(foe.vital*g.Ranks.force(level))
	foe.leash = 40.
	foe.notice = 10.
	g.foes[foe.key] = foe
	g.remaining[foe.key] = foe.vital

func fell(g,foe):
	var p: int = foe.get_meta("yard",-1)
	if p<0 or g.foes.values().any(func(f): return f.get_meta("yard",-1)==p and not f.get_meta("called",false)):
		return
	beaten.append(p)
	for f in g.foes.values():
		if f.get_meta("called",false):
			g.land.road.remove(g,f.key)
	if p<ROWS.size()-1:
		place(g,next())
		g.say("Vittoria • Riprendi fiato, poi avanza")
		return
	var time := "%d:%02d"%[int(d.clock)/60,int(d.clock)%60]
	g.get_tree().create_timer(3.).timeout.connect(func():
		if not g.panel:
			offer(g,"LA FRATTURA È CHIUSA","Tempo in combattimento %s   •   Cadute %d\n%s\n\nVuoi rifarlo con un’altra classe?"%[time,d.falls,d.report()]))

func tick(_g): pass

func lost(g,by: String):
	d.falls += 1
	var done := next()
	restart(g,done)
	g.land.road.sheet(g,"SEI CADUTO","L’ultimo colpo era di: %s."%by,[["Riprova questo scontro",g.close],["Cambia classe",offer.bind(g,"PROVA TATTICA","Con chi vuoi combattere?")]])

func next() -> int:
	for p in ROWS.size():
		if p not in beaten:
			return p
	return ROWS.size()-1

func target(_g) -> Vector3:
	return ROWS[next()][0]

func guide(g,q) -> String:
	var p := next()
	var tip: String = "Tab o un tocco per cambiare bersaglio" if d.fighting else "Raggiungi il prossimo scontro"
	return q.step(g,"Prova tattica • %d di %d • %s"%[p+1,ROWS.size(),ROWS[p][1]],target(g),60. if d.fighting else 0.,tip,tip,[],ROWS[p][2])
