extends SceneTree

# The rules of the tactical combat one by one, in the yard of ?prova=tattica:
# target, weapon, shared pause, casts, resources, hate, control, companions,
# the great boss and what is saved. No bots here: each thing is set up and seen.
const Husk = preload("res://husk.gd")
const Tactics = preload("res://tactics.gd")
const Rules = preload("res://war_rules.gd")
const Kits = preload("res://war_kits.gd")
const STEP := 1./30.
var g
var d
var yard
var bad := 0
var made := 0

func _initialize():
	run.call_deferred()

func check(good: bool,what: String,more=null):
	made += 1
	if not good:
		bad += 1
		print("FAIL ",what,"" if more==null else "  "+str(more))

func pass_(seconds: float):
	for i in ceili(seconds/STEP):
		g._physics_process(STEP)

func section(name: String):
	print("- ",name)

# A class alone in the yard with the enemies asked for: [duty, place].
func scene(id: String,level: int,who: Array,mates:=[]) -> Array:
	g.close()
	yard.pick(g,id,level,false)
	d.company = mates
	yard.restart(g,0)
	for key in g.foes.keys():
		g.land.road.remove(g,key)
	d.beaten = []
	yard.beaten = d.beaten
	g.hero.position = Vector3(0,0,-60)
	var list := []
	for i in who.size():
		var foe := Husk.new(g.land,8100+i,Husk.HUSK,who[i][1],i)
		foe.enlisted = true
		foe.duty = who[i][0]
		if foe.duty==Tactics.BRUTE:
			Tactics.bear(foe)
			foe.plate_.hide()
		foe.set_meta("yard",0)
		foe.leash = 60.
		foe.rank = level
		foe.vital = 4000
		g.foes[foe.key] = foe
		g.remaining[foe.key] = foe.vital
		foe.alert = true
		foe.wait = 60.
		foe.beat = 60.
		list.append(foe)
	g.stick = Vector2.ZERO
	g.health = 100
	pass_(.1)
	if list:
		g.battle_bar.selected = list[0].actor.get_instance_id()
	g.facing = Vector3.FORWARD
	return list

func quiet(list: Array):
	for f in list:
		f.wait = 60.
		f.beat = 60.

func targeting():
	section("bersaglio")
	var l := scene("chierico",10,[[0,Vector3(0,0,-66)],[0,Vector3(3,0,-68)],[0,Vector3(-3,0,-70)]])
	var f = g.battle_bar.current()
	check(f==l[0],"il bersaglio scelto è quello")
	var seen := {}
	for i in 3:
		g.battle_bar.cycle()
		seen[g.battle_bar.current().key] = true
	check(seen.size()==3,"Tab passa da tutti e tre",seen.keys())
	var one: int = g.battle_bar.current().key
	g.battle_bar.cycle()
	g.battle_bar.cycle(true)
	check(g.battle_bar.current().key==one,"Maiusc+Tab torna indietro")
	var was: int = g.battle_bar.selected
	quiet(l)
	pass_(3.)
	check(g.battle_bar.selected==was,"non cambia da solo mentre si combatte")
	g.battle_bar.selected = l[0].actor.get_instance_id()
	l[0].actor.position = Vector3(0,0,-86)
	d.gcd = 0.
	d.casting = {}
	check(d.check(g,KEY_J).begins_with("Troppo lontano"),"oltre la distanza non parte",d.check(g,KEY_J))
	l[0].actor.position = Vector3(0,0,-68)
	check(d.sight(g,Vector3(0,0,-60),Vector3(0,0,-68)),"si vede a campo libero")
	# A pillar in between.
	var walls: Dictionary = g.land.terra.walls
	var cell := Vector2i(floori(0./6.),floori(-64./6.))
	var before: Array = Array(walls.get(cell,[]))
	walls[cell] = before+[Vector3(0,1.6,-64)]
	check(not d.sight(g,Vector3(0,0,-60),Vector3(0,0,-68)),"un ostacolo toglie la vista")
	check(d.check(g,KEY_J).begins_with("Non lo vedi"),"dietro un ostacolo non si lancia",d.check(g,KEY_J))
	if before:
		walls[cell] = before
	else:
		walls.erase(cell)
	g.remaining[l[0].key] = 1
	g.arts.hit(g,l[0].key,50,0.,true,"")
	pass_(.3)
	check(not g.foes.has(l[0].key),"il bersaglio è caduto")
	quiet(l.slice(1))
	pass_(1.)
	check(g.battle_bar.current()!=null and g.battle_bar.current()!=l[0],"caduto uno, il prossimo è scelto")

func weapon():
	section("colpo automatico")
	seed(3)
	var l := scene("guerriero",10,[[0,Vector3(0,0,-61.8)]])
	var hits := 0
	var life: int = g.remaining[l[0].key]
	for i in 30*12:
		g._physics_process(STEP)
		quiet(l)
		if g.remaining[l[0].key]<life:
			hits += 1
			life = g.remaining[l[0].key]
	var hoped: float = 12./d.rhythm(g)
	check(absf(hits-hoped)<=1.6,"colpisce al passo dell’arma",[hits,hoped])
	check(hits>2,"colpisce da solo",hits)
	var slow: float = d.rhythm(g)
	var usual: int = g.loot.worn[0]
	for id in g.loot.FINDS.size():
		if g.loot.FINDS[id][1]==0 and g.loot.FINDS[id][4]=="Dagger":
			g.loot.worn[0] = id
			check(d.rhythm(g)<slow,"un pugnale è più svelto",[d.rhythm(g),slow])
			break
	g.loot.worn[0] = usual
	l[0].actor.position = Vector3(0,0,-75)
	l[0].held.radicato = [30.,1.,30.]
	pass_(1.)
	life = g.remaining[l[0].key]
	pass_(4.)
	check(g.remaining[l[0].key]==life,"lontano non colpisce")
	l = scene("chierico",10,[[0,Vector3(0,0,-66)]])
	quiet(l)
	pass_(.5)
	g.action(KEY_J)
	life = g.remaining[l[0].key]
	check(not d.free_hand(g,l[0]),"mentre lancia l’arma sta ferma")
	# On its own it cannot win: less than half of what a played class does.
	check(d.SHARES.auto<.5*d.SHARES.heavy,"l’arma da sola non basta")

func pause():
	section("pausa globale")
	var l := scene("guerriero",10,[[0,Vector3(0,0,-61.8)]])
	d.energy = 100.
	quiet(l)
	g.strike = 0.
	g.action(KEY_J)
	check(d.gcd>1.3 and d.gcd<=1.5,"parte una pausa di 1,5 secondi",d.gcd)
	var fury: float = d.energy
	d.energy = 60.
	g.action(902)
	check( is_equal_approx(d.energy,60.),"durante la pausa un’altra non parte")
	d.early = 0
	var off: int = d.art_key("provoca",g)
	g.action(off)
	check(d.rests.has("provoca"),"chi è fuori dalla pausa parte lo stesso",d.rests)
	check(d.gcd>1.,"e non la tocca",d.gcd)
	var rest: float = d.rests.provoca
	g.action(off)
	check(is_equal_approx(d.rests.provoca,rest),"premere ancora non fa nulla")
	pass_(1.6)
	quiet(l)
	check(d.gcd<=0.,"la pausa finisce",d.gcd)
	# A press just before the end waits its turn, ten do not pile up.
	d.energy = 90.
	g.action(KEY_J)
	pass_(1.2)
	for i in 10:
		g.action(902)
	var before: float = d.energy
	pass_(.5)
	check(d.energy<before-20.,"il tasto premuto in anticipo parte appena può")
	check(d.gcd>.6,"una volta sola",[d.gcd,before,d.energy,fury])

func casts():
	section("lanci")
	var l := scene("chierico",10,[[0,Vector3(0,0,-68)]])
	pass_(.4)
	d.gcd = 0.
	d.energy = 100.
	g.action(KEY_J)
	check(d.casting.get("key",0)==KEY_J,"il Raggio si lancia",d.casting)
	var time: float = d.casting.get("time",0.)
	check(time>1.,"ci vuole tempo",time)
	check(is_equal_approx(d.energy,100.),"non si paga prima")
	pass_(time+.2)
	quiet(l)
	check(d.casting.is_empty() and d.energy<99.,"alla fine parte e si paga",d.energy)
	pass_(1.)
	d.gcd = 0.
	d.energy = 80.
	g.action(KEY_J)
	pass_(.3)
	g.stick = Vector2(1,0)
	pass_(.2)
	check(d.casting.is_empty(),"camminare lo interrompe")
	check(d.energy>=80.,"e non costa nulla",d.energy)
	# On the move what is instant leaves.
	d.gcd = 0.
	g.action(d.art_key("s_vita",g))
	check(d.heart.has_("s_vita"),"il Sigillo parte anche camminando")
	check(d.check(g,KEY_J).begins_with("Fermati") or d.gcd>0.,"il Raggio no")
	g.stick = Vector2.ZERO
	l = scene("stregone",10,[[0,Vector3(0,0,-68)]])
	pass_(.4)
	quiet(l)
	d.energy = 10.
	d.gcd = 0.
	g.action(d.art_key("radice",g))
	check(d.casting.get("channel",false),"la Radice del potere si mantiene",d.casting)
	pass_(2.1)
	check(d.energy>30.,"e rende poco per volta",d.energy)
	g.stick = Vector2(1,0)
	pass_(.1)
	g.stick = Vector2.ZERO
	check(d.casting.is_empty(),"finché ci si muove")
	# An enemy silences the mage.
	scene("chierico",10,[[0,Vector3(0,0,-68)]])
	d.gcd = 0.
	pass_(.2)
	d.woes.muto_n = {"left":3.,"full":3.,"n":1.,"wait":0.}
	check(d.check(g,KEY_J)=="Sei senza voce","senza voce non si lancia",d.check(g,KEY_J))
	d.woes.clear()

func resources():
	section("risorse")
	var kinds := {}
	for id in Kits.TUNE:
		kinds[Kits.page(id).res[0]] = true
	check(kinds.size()>=9,"le classi non vivono della stessa cosa",kinds.keys())
	var l := scene("guerriero",10,[[0,Vector3(0,0,-61.8)]])
	quiet(l)
	d.energy = 0.
	d.gcd = 0.
	var thrust: int = d.art_key("affondo",g)
	check(d.check(g,thrust).contains("insufficiente"),"senza Furia niente Affondo",d.check(g,thrust))
	g.action(KEY_J)
	pass_(.6)
	check(d.energy>=8.,"la Scudata fa Furia",d.energy)
	pass_(1.2)
	quiet(l)
	d.energy = 50.
	d.gcd = 0.
	g.action(thrust)
	check(d.energy<=22.,"l’Affondo la spende",d.energy)
	d.fill(g,500.)
	check(d.amount(g)<=d.brim(g),"non passa il massimo")
	l = scene("ladro",10,[[0,Vector3(0,0,-61.8)]])
	quiet(l)
	d.energy = 20.
	pass_(2.)
	check(d.energy>30.,"l’Energia torna da sé",d.energy)
	d.gcd = 0.
	d.energy = 100.
	g.echo = 0.
	check(d.check(g,KEY_K).begins_with("Prima apri"),"il Ladro chiude con i punti",d.check(g,KEY_K))

func interrupts():
	section("interruzioni")
	var l := scene("guerriero",10,[[Tactics.CAST,Vector3(0,0,-62.5)]])
	var f = l[0]
	Rules.begin(g,f,"lancia_o")
	check(f.singing() and not f.firm,"il lancio si può interrompere")
	g.parry_wait = 0.
	g.action(KEY_V)
	check(f.wind<=0. and not f.singing(),"Interrompi lo spezza")
	check(f.hoarse>4.,"e gli toglie la voce",f.hoarse)
	check(g.parry_wait>10.,"Interrompi ha la sua ricarica",g.parry_wait)
	check(Rules.held(f,"scoperto")>0.,"ed è scoperto")
	check(not Rules.fits(g,f,"dardo"),"senza voce non rilancia")
	g.parry_wait = 0.
	Rules.begin(g,f,"schianto")
	check(f.firm,"lo Schianto non si interrompe")
	g.action(KEY_V)
	check(f.wind>0. and g.parry_wait>10.,"premere non lo ferma: per le tre classi pilota è sprecato",g.parry_wait)
	l = scene("paladino",10,[[Tactics.CAST,Vector3(0,0,-62.5)]])
	f = l[0]
	g.parry_wait = 0.
	Rules.begin(g,f,"schianto")
	g.action(KEY_V)
	check(f.wind>0. and g.parry_wait<=0.,"alle altre classi non costa nulla, come prima")
	# A mend that is not stopped brings life back, a stopped one does not.
	l = scene("guerriero",10,[[Tactics.HEAL,Vector3(0,0,-63)],[Tactics.BRUTE,Vector3(2,0,-63)]])
	quiet(l)
	g.remaining[l[1].key] = 1000
	Rules.begin(g,l[0],"cura")
	pass_(3.8)
	check(g.remaining[l[1].key]>1500,"il Guaritore cura",g.remaining[l[1].key])
	g.remaining[l[1].key] = 1000
	quiet(l)
	Rules.begin(g,l[0],"cura")
	pass_(1.)
	g.parry_wait = 0.
	g.battle_bar.selected = l[0].actor.get_instance_id()
	g.action(KEY_V)
	pass_(2.2)
	check(g.remaining[l[1].key]<=1000,"interrotto no",g.remaining[l[1].key])

func control():
	section("controlli")
	var l := scene("mago",10,[[0,Vector3(0,0,-66)],[0,Vector3(3,0,-66)]])
	var f = l[0]
	quiet(l)
	var times := []
	for i in 4:
		times.append(snappedf(Rules.hold(g,f,"radicato",8.),.1))
		f.held.clear()
	check(times==[8.,4.,2.,0.],"ogni volta dura meno, poi niente",times)
	f.tired.clear()
	Rules.hold(g,f,"trasformato",8.)
	check(Rules.possessed(g,f,STEP),"trasformato non agisce")
	g.arts.hit(g,f.key,20,0.,true,"")
	check(Rules.held(f,"trasformato")<=0.,"un colpo lo risveglia")
	Rules.hold(g,f,"radicato",5.)
	check(Rules.stride(g,f,4.,8.)==0.,"bloccato non cammina")
	f.held.clear()
	Rules.hold(g,f,"rallentato",5.,.5)
	check(Rules.stride(g,f,4.,2.)<=2.01,"rallentato va a metà")
	f.set("boss",true)
	var boss = preload("res://war_boss.gd").new(g.land,8190,Vector3(0,0,-70))
	g.foes[boss.key] = boss
	g.remaining[boss.key] = boss.vital
	check(Rules.hold(g,boss,"stordito",4.)==0. and Rules.hold(g,boss,"impaurito",4.)==0.,"un grande nemico è immune")
	check(Rules.hold(g,boss,"rallentato",4.,.3)>0.,"ma non a tutto")
	g.land.road.remove(g,boss.key)

func threat():
	section("minaccia")
	var l := scene("chierico",10,[[0,Vector3(0,0,-66)]],["oreste","nerio"])
	var f = l[0]
	pass_(.2)
	check(d.squad.size()==2,"due compagni in campo",d.squad.size())
	f.hate.clear()
	f.quarry = -1
	Rules.anger(g,f,0,100.)
	check(Rules.quarry(g,f)==0,"chi colpisce per primo è guardato")
	Rules.anger(g,f,2,105.)
	check(Rules.quarry(g,f)==0,"un poco di più non basta")
	Rules.anger(g,f,2,60.)
	check(Rules.quarry(g,f)==2,"molto di più sì",f.hate)
	Rules.provoke(g,f,1)
	check(Rules.quarry(g,f)==1,"la provocazione lo porta sul tank")
	check(Rules.hate(f,1)>Rules.hate(f,2),"che poi resta il più odiato",f.hate)
	var was := Rules.hate(f,0)
	Rules.care(g,0,30.)
	check(Rules.hate(f,0)>was,"anche curare si fa notare")
	f.fixed_left = 0.
	Rules.anger(g,f,1,10.)
	check(is_equal_approx(Rules.hate(f,1),f.hate[1]) and Rules.keeper(g,1),"il tank ne genera di più")
	d.squad[0].life = 0.
	check(Rules.quarry(g,f)!=1,"caduto il tank guarda un altro",Rules.quarry(g,f))

func mates():
	section("compagni")
	var l := scene("ladro",10,[[0,Vector3(0,0,-64)],[0,Vector3(3,0,-64)]],["oreste","ilde"])
	for f in l:
		f.wait = 2.
		f.beat = 1.
	d.wake(g,l[0])
	d.wake(g,l[1])
	d.command(g,"attacca")
	pass_(8.)
	check(l.all(func(f): return Rules.quarry(g,f)==1),"il tank li tiene su di sé",l.map(func(f): return [Rules.quarry(g,f),f.hate]))
	var ilde = d.squad[1]
	g.health = 35
	var mana: float = ilde.mana
	var low: float = g.health
	for i in 30*6:
		g._physics_process(STEP)
	check(g.health>low+10,"la guaritrice cura chi sta peggio",g.health)
	check(ilde.mana<mana,"e consuma mana",[mana,ilde.mana])
	d.squad[0].life = 100.
	g.health = 100
	ilde.life = 100.
	ilde.praying = {}
	quiet(l)
	pass_(.2)
	mana = ilde.mana
	for i in 30*3:
		g.health = 100
		d.squad[0].life = 100.
		ilde.life = 100.
		quiet(l)
		g._physics_process(STEP)
	check(ilde.mana>=mana,"se nessuno è ferito non spreca",[mana,ilde.mana])
	l = scene("guerriero",10,[[Tactics.CAST,Vector3(0,0,-66)],[0,Vector3(5,0,-66)]],["nerio"])
	d.wake(g,l[0])
	quiet(l)
	pass_(1.)
	var life: int = g.remaining[l[1].key]
	g.battle_bar.selected = l[1].actor.get_instance_id()
	d.command(g,"concentra")
	pass_(4.)
	check(g.remaining[l[1].key]<life,"Concentra: colpisce chi hai indicato")
	d.command(g,"segui")
	pass_(1.)
	check(d.squad[0].prey==null,"Seguimi: lascia perdere i nemici")
	d.command(g,"tieni")
	var post: Vector3 = d.post_
	g.hero.position += Vector3(0,0,8)
	pass_(3.)
	check(d.squad[0].body.position.distance_to(post)<9.,"Mantieni posizione: resta lì",d.squad[0].body.position.distance_to(post))
	d.command(g,"attacca")
	# In ten spells at least one is broken by the striker.
	var cut := 0
	d.squad[0].cut_rest = 0.
	g.hero.position = Vector3(0,0,-60)
	seed(5)
	for i in 8:
		quiet(l)
		d.squad[0].cut_rest = 0.
		l[0].hoarse = 0.
		Rules.begin(g,l[0],"lancia_o")
		g.parry_wait = 9.
		pass_(2.6)
		cut += int(l[0].hoarse>0.)
		pass_(1.8)
		g.health = 100
	check(cut>=2 and cut<8,"l’attaccante interrompe, non sempre",cut)

func book():
	section("libro delle abilità")
	var plans := {}
	for id in Kits.TUNE:
		var page: Dictionary = Kits.page(id)
		check(page.arts.size()==6,id+": sei abilità")
		var line := ""
		for r in page.arts:
			line += r[Kits.KIND]+str(r[Kits.REST])+str(r[Kits.PRICE])+str(r[Kits.DOES].map(func(s): return s[0]))
			check(preload("res://emblem.gd").piece(r[Kits.ICON]).size.x>0.,id+": simbolo di "+r[Kits.NAME],r[Kits.ICON])
		check(not plans.has(line),id+": non è la copia di un’altra")
		plans[line] = id
		var levels: Array = page.arts.map(func(r): return r[Kits.LV])
		check(levels.count(1)<=1 and levels.max()<=12,id+": si imparano una alla volta",levels)
	scene("guerriero",1,[[0,Vector3(0,0,-66)]])
	check(d.BAR.filter(func(k): return d.known(g,k)).is_empty(),"al livello 1 poche cose")
	check(d.known(g,KEY_J) and d.known(g,KEY_K),"ma si può combattere")
	scene("guerriero",12,[[0,Vector3(0,0,-66)]])
	check(d.BAR.all(func(k): return d.known(g,k)),"al 12 tutte")

func woes():
	section("effetti sull’eroe")
	var l := scene("paladino",10,[[0,Vector3(0,0,-66)]])
	quiet(l)
	d.wake(g,l[0])
	pass_(.2)
	d.afflict(g,"anatema",12.,1.)
	d.afflict(g,"anatema",12.,1.)
	check(d.woes.anatema.n==1.,"non si accumula senza fine")
	var life: int = g.health
	pass_(4.2)
	check(g.health<life,"l’Anatema ferisce",[life,g.health])
	d.cleanse(g)
	check(not d.woes.has("anatema"),"si purifica")
	d.afflict(g,"lento_n",3.,1.)
	check(d.tread()<1.,"rallentato cammina piano")
	pass_(3.2)
	check(not d.woes.has("lento_n"),"e finisce")

func boss():
	section("Custode della Frattura")
	g.close()
	yard.pick(g,"paladino",10,false)
	yard.restart(g,5)
	var b = g.foes.values()[0]
	b.alert = true
	g.hero.position = b.actor.position+Vector3(0,0,2.4)
	d.wake(g,b)
	var spells := {}
	for i in 30*30:
		g.health = 100
		g._physics_process(STEP)
		if b.wind>0.:
			spells[b.chant] = b.firm
	check(b.phase==1 and spells.size()>=3,"prima fase: tre cose diverse",spells)
	check(spells.values().has(true) and spells.values().has(false),"una si interrompe, una no")
	g.remaining[b.key] = int(b.vital*.6)
	pass_(.2)
	check(b.phase==2,"a due terzi cambia fase",b.phase)
	check(b.servants.size()==2,"arrivano in due",b.servants.size())
	pass_(.2)
	check(Rules.held(b,"difeso")>0.,"uno lo protegge")
	for f in b.servants.duplicate():
		if f.duty==Tactics.BRUTE:
			g.arts.hit(g,f.key,99999,0.,true,"")
	pass_(1.)
	check(Rules.held(b,"difeso")<=0.,"caduto lui, la protezione finisce",b.held)
	g.remaining[b.key] = int(b.vital*.28)
	pass_(.2)
	check(b.phase==3,"terza fase",b.phase)
	for i in 30*20:
		g.health = 100
		g._physics_process(STEP)
		if d.woes.has("frattura_n"):
			break
	check(d.woes.has("frattura_n"),"la Frattura si apre sull’eroe")
	pass_(3.)
	g.health = 100
	check(d.woes.get("frattura_n",{}).get("n",0.)>1.5,"e cresce",d.woes)
	check(b.lights.size()==2,"due luci")
	if b.lights:
		g.hero.position = b.lights[0].at
		pass_(.2)
		check(not d.woes.has("frattura_n"),"nella luce si chiude")
	for f in g.foes.values():
		g.arts.hit(g,f.key,999999,0.,true,"")
	pass_(.5)
	check(5 in d.beaten,"caduto il Custode lo scontro è vinto",d.beaten)

func saves():
	section("salvataggi")
	var file := ConfigFile.new()
	d.company = ["ilde"]
	d.grown_to = 7
	d.trial = false
	d.welcomed = true
	d.store(file)
	var two = preload("res://war.gd").new()
	two.g_ = g
	check(file.get_value("duel","compagni")==["ilde"],"i compagni scelti si salvano")
	# An old save has none of this and must be read all the same.
	var old := ConfigFile.new()
	old.set_value("duel","lessons",4)
	check(old.get_value("duel","compagni",[])==[],"un salvataggio vecchio non li ha")
	d.trial = true

func run():
	g = preload("res://world.tscn").instantiate()
	g.file = "user://war-core-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame
	g.land.road.rehearse(g,"tattica")
	g.file = ""
	g.welcome()
	d = g.duel
	yard = d.yard
	seed(5)
	check(d.tactical,"il combattimento tattico è quello di partenza")
	# ?prova=tattica opens the yard before the screen is laid out.
	var early = preload("res://war_bar.gd").new()
	var laid: int = g.skin.arranged
	g.skin.arranged = -1
	early.setup(g)
	early.arrange()
	check(early.get_parent()==g.hud,"i sei pulsanti ci sono anche se lo schermo si dispone dopo")
	g.skin.arranged = laid
	early.free()
	for part in [targeting,weapon,pause,casts,resources,interrupts,control,threat,mates,book,woes,boss,saves]:
		part.call()
	g.free()
	print("%d controlli, %d falliti"%[made,bad])
	if bad:
		push_error("%d controls failed"%bad)
	else:
		print("PASS war_core")
	quit()
