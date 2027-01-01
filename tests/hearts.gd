extends "res://tests/war_fights.gd"

# The mechanic only each class has, one by one, with the real keys: it can be
# used, it does what its page says, and it stops where the page says it stops.
# Then what each class does outside the fights.
#   -- --only=guerriero,mago   some of them     -- --part=1/3
var bad := 0
var d
var h
var c
var f

func check(ok,what: String,more=""):
	if not ok:
		bad += 1
		print("FAIL ",what,"  ",more)

func steps(seconds: float):
	for i in int(seconds/STEP): g._physics_process(STEP)

# Rested, not in a cast, at that distance from an enemy that does nothing.
func calm(metres:=0.):
	d.gcd = 0.
	g.strike = 0.
	g.roll = 0.
	if g.panel: g.close()
	d.casting = {}
	d.rests.clear()
	g.echo = 0.
	d.energy = d.heart.brim()
	g.health = 100
	g.stick = Vector2.ZERO
	for o in g.foes.values():
		o.wait = 99.
		o.beat = 99.
		if o.wind>0. or o.swing>0.: o.stagger()
		o.root = 0.
	if f and metres>0.:
		var way: Vector3 = h.flat(g.hero.position-f.actor.position).normalized()
		g.hero.position = f.actor.position+way*metres
		g.facing = -way

func use(id: String,metres:=2.4,wait:=true):
	calm(metres)
	press(d.art_key(id,g))
	g._physics_process(STEP)
	if wait and not d.casting.is_empty(): steps(d.casting.time+.1)

# The enemy strikes the hero, now.
const Rules = preload("res://war_rules.gd")
func blow(hurt_:=1.) -> int:
	var was: int = g.health
	if Rules.strike(g,f,0,hurt_):
		g.health -= d.soak(g,f,20)
	return was-g.health



func begin(id: String,row:=4,spec:=-1):
	forced["spec"] = str(spec) if spec>=0 else ""
	ready_(id,10,row,[])
	d.grown_to = 99
	if spec<0:
		# The mechanic by itself, before any way of living bends it.
		g.path.spec = ""
		g.path.forget()
		g.craft.sync(g)
	g.hero.position = yard.ROWS[row][0]
	var n := 0
	while not d.fighting and n<300:
		if g.battle_bar.current()==null: d.nearest(g)
		var o = g.battle_bar.current()
		if o:
			g.hero.position = o.actor.position+Vector3(0,0,2.4)
			press(KEY_J)
		g._physics_process(STEP)
		n += 1
	h = d.heart
	c = g.craft.c
	f = g.battle_bar.current()
	check(d.fighting and h and f,id+": lo scontro comincia",[d.fighting,h,f])
	# Enough life to be looked at for a while.
	if f:
		g.remaining[f.key] = g.encounter.full(g,f)
	calm(2.4)
	steps(1.)
	h.start(c)

func run():
	g = preload("res://world.tscn").instantiate()
	g.file = "user://hearts-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame
	g.land.road.rehearse(g,"tattica")
	g.file = ""
	g.welcome()
	d = g.duel
	yard = d.yard
	var ids: Array = Array(option("only").split(",",false))
	if ids.is_empty(): ids = Vocations.ALL.keys()
	var part := option("part")
	if part: ids = ids.filter(func(id): return ids.find(id)%int(part.get_slice("/",1))==int(part.get_slice("/",0))-1)
	seed(7)
	for id in ids:
		page(id)
		begin(id)
		call(id)
		world(id)
	h = null
	c = null
	f = null
	d = null
	g.free()
	if bad: push_error("%d checks failed"%bad)
	else: print("PASS hearts")
	quit()

# What the player reads is all there.
func page(id: String):
	var p: Dictionary = d.Kits.page(id)
	check(p.heart.size()==2 and p.heart[1].length()>60,id+": la meccanica è spiegata")
	check(p.get("world","").length()>20,id+": e quello che fa fuori dai combattimenti")
	check(p.specs.keys()==Vocations.page(id).specs.keys(),id+": spiegata per tutte e tre le specializzazioni",[p.specs.keys(),Vocations.page(id).specs.keys()])
	var names := {}
	for r in p.arts+[p.J,p.K]:
		check(r.size()==16,id+": colonne di "+r[1],r.size())
		check(not names.has(r[0]),id+": due volte "+r[0])
		names[r[0]] = true

func world(id: String):
	for o in g.foes.keys(): g.foes[o].wait = 99.
	d.fighting = false
	d.calm = 20.
	d.casting = {}
	if id=="druido": c.trade.become(c,0)
	h.roam(g)
	g.close()
	match id:
		"cartografo": check(h.home!=Vector3.INF,"cartografo: segna un punto a cui tornare")
		"ladro": check(h.quiet()<1.,"ladro: si fa notare meno")
		"bardo": check(c.has("swift.marcia"),"bardo: la marcia accelera")
		"druido": check(c.trade.shape==2 and h.quiet()<1.,"druido: vola basso")
		"mago": check(h.kept!="","mago: una formula pronta")
		"warlock": check(h.loans.size()>0 and c.shield>0.,"warlock: patto anticipato")
		"chierico": check(h.seals.size()>1,"chierico: i sigilli aspettano")
		"forgiatore": check(c.has("might.affilato"),"forgiatore: arma affilata")

func guerriero():
	press(KEY_K)
	g._physics_process(STEP)
	check(h.window>0.,"guerriero: la Parata si apre")
	check(blow()==0 and h.parried==1,"guerriero: il colpo parato non ferisce",h.parried)
	check(d.procs.has("contrattacco"),"guerriero: e accende il Contrattacco")
	for i in 14: if not h.broken.has(f.key): use("scudata")
	check(h.broken.has(f.key),"guerriero: l’Equilibrio si rompe",h.poise)
	calm()
	steps(1.2)
	check(blow()>0,"guerriero: senza Parata il colpo ferisce")

func negromante():
	# Tactical Combat 4.0: a small company that lasts, and nobody takes Essenza
	# by standing.
	use("lama")
	use("guardiano")
	check(h.servants().size()==2,"negromante: il Guardiano e chi ferisce",h.servants().size())
	use("spettro")
	check(h.servants().size()==2 and h.servants("lama").is_empty(),"negromante: lo Spettro prende il posto della Lama",h.servants().size())
	check(h.brim()>=99.5,"negromante: non trattengono Essenza",h.brim())
	var m: Dictionary = h.servants("guardiano")[0]
	var id: int = Rules.SERVANT+m.n
	use("guardiano")
	check(f.fixed_on==id and Rules.quarry(g,f)==id,"negromante: Provoca lo gira sul Guardiano",Rules.quarry(g,f))
	check(h.servants("guardiano").size()==1 and d.rests.has("provoca_g"),"negromante: e non ne evoca un altro",d.rests.keys())
	var had: float = m.hp
	f.light = false
	Rules.strike(g,f,Rules.quarry(g,f),1.)
	check(m.hp<had and g.health==100,"negromante: il colpo lo prende lui",m.hp-had)
	use("cerchia")
	check(blow()==0,"negromante: nella Cerchia il colpo prende un servitore")
	use("sacrificio")
	check(h.servants().size()==1,"negromante: uno si sacrifica",h.servants().size())

func cartografo():
	use("varco",10.)
	use("lontano",10.)
	check(h.doors.size()==2 and h.reach_()>7.,"cartografo: due varchi lontani",h.reach_())
	var was: Vector3 = g.hero.position
	use("attraversa",0.)
	check(was.distance_to(g.hero.position)>5.,"cartografo: attraversa",was.distance_to(g.hero.position))
	g._physics_process(STEP)
	use("collasso",0.)
	check(h.doors.is_empty(),"cartografo: il Collasso li chiude")

func barbaro():
	c.pool = 90.
	press(KEY_K)
	g._physics_process(STEP)
	check(h.on,"barbaro: entra nel Furore")
	check(h.block("pelle")!="","barbaro: nel Furore non ci si difende")
	steps(2.)
	press(KEY_K)
	g._physics_process(STEP)
	check(not h.on and h.spent<=0.,"barbaro: ne esce in tempo")
	c.pool = 45.
	calm()
	press(KEY_K)
	for i in 900:
		if h.spent<=0.:
			press(KEY_J)
			g._physics_process(STEP)
	check(h.spent>0. and h.fell_out==1,"barbaro: chi lo lascia spegnere è sfinito",h.spent)

func ladro():
	check(h.block("mortale")!="","ladro: senza punti niente Colpo mortale")
	use("finta")
	check(blow()==0,"ladro: dopo la Finta il colpo va a vuoto")
	for id in ["gola","tendine"]:
		h.turned[f.key] = 2.
		use(id)
	h.turned.clear()
	calm(2.4)
	f.actor.look_at(Vector3(g.hero.position.x,f.actor.position.y,g.hero.position.z))
	use("fianco")
	check(h.opened(f.key).size()==3,"ladro: tre punti aperti",h.opened(f.key))
	use("mortale")
	check(h.opened(f.key).is_empty(),"ladro: il Colpo mortale li chiude")

func monaco():
	for id in ["pugno","calcio","pugno"]: use(id)
	check(h.made.get("PCP",0)==1 and h.discipline==1,"monaco: la Tigre",[h.made,h.word])
	use("palmo_m")
	use("palmo_m")
	check(h.word=="M" and h.discipline==0,"monaco: due volte la stessa mossa spezza",[h.word,h.discipline])

func paladino():
	use("punire")
	check(h.vow=="punire","paladino: giura")
	for i in 40: if h.vow: use("martellata")
	check(h.kept==1 and h.power>0,"paladino: giuramento mantenuto",[h.kept,h.power])
	use("proteggere")
	h.close(false)
	check(h.guilt>0,"paladino: infrangerlo lascia una Colpa",h.guilt)

func ranger():
	calm(11.)
	check(h.right(f),"ranger: la distanza giusta")
	h.study = 0.
	h.prey = f.key
	press(KEY_J)
	steps(.2)
	var far_: float = h.study
	check(far_>5.,"ranger: da lì studia la preda",far_)
	use("tagliola",9.)
	check(h.traps.size()==1,"ranger: una trappola")
	steps(.6)
	f.actor.position = h.traps[0].pos
	steps(.2)
	check(h.sprung==1,"ranger: la preda la calpesta",h.sprung)

func branco():
	check(h.pack().size()==3,"branco: tre bestie",h.pack().size())
	press(KEY_K)
	steps(1.)
	check(h.pack().any(func(m): return h.weary(m.id)>5.),"branco: l’assalto le stanca",h.tired)
	for m in h.pack(): h.tired[m.id] = 90.
	use("riposa")
	steps(4.3)
	check(h.pack().any(func(m): return h.weary(m.id)<20.),"branco: a cuccia riposa",h.tired)

func mago():
	for id in ["g_fuoco","g_fuoco","g_arcano"]: use(id,8.)
	check(h.formula(h.page_)=="AFF","mago: la pagina dice Meteora",h.page_)
	check(h.block("g_gelo")!="","mago: tre glifi al massimo")
	use("memoria",8.)
	check(h.kept!="" and h.page_=="","mago: la formula è da parte")
	for id in ["g_gelo","g_gelo","g_gelo"]: use(id,8.)
	use("lancia",8.)
	check(h.cast_.get("GGG",0)==1 and h.page_=="","mago: la Tomba di ghiaccio",h.cast_)
	d.rests.clear()
	press(d.art_key("memoria",g))
	g._physics_process(STEP)
	check(h.cast_.get("AFF",0)==1,"mago: la pagina segreta parte subito",h.cast_)

func stregone():
	calm(8.)
	check(h.block("potenzia")!="","stregone: si piega solo mentre si lancia")
	press(KEY_J)
	g._physics_process(STEP)
	check(h.casting(),"stregone: lancia")
	var left: float = d.casting.left
	press(d.art_key("affretta",g))
	check(d.casting.left<left*.6,"stregone: Affretta dimezza la barra",[left,d.casting.left])
	press(KEY_K)
	check(h.bent.size()==2 and h.casting(),"stregone: due modifiche insieme",h.bent)
	var was: float = c.pool
	check(was>10.,"stregone: chi piega presto si agita",was)
	press(d.art_key("assorbi",g))
	check(not h.casting() and c.shield>5.,"stregone: riassorbito diventa scudo",c.shield)

func warlock():
	press(KEY_K)
	g._physics_process(STEP)
	check(h.loans.size()==1,"warlock: un patto")
	d.energy = 100.
	h.loans[0].left = 2.
	g.health = 60
	press(d.art_key("paga",g))
	check(h.loans.is_empty() and h.pleased==1 and g.health>65,"warlock: pagato all’ultimo, il patrono apprezza",[h.pleased,g.health])
	use("scudo",8.)
	h.loans[0].left = .05
	var was: int = g.health
	steps(.2)
	check(h.lapsed==1 and g.health<was,"warlock: scaduto, paga la vita",[was,g.health])

func druido():
	var j: String = d.row(g,KEY_J)[d.Kits.NAME]
	use("f_orso")
	check(d.row(g,KEY_J)[d.Kits.NAME]!=j and h.shape()==1,"druido: l’Orso ha altre mani")
	check(c.shield>5.,"druido: e arriva con uno scudo")
	for i in 9: use("mano_1")
	check(h.vigour[1]<40.,"druido: la pelle si stanca",h.vigour)
	use("f_corvo")
	steps(3.)
	check(h.shape()==2 and h.vigour[1]>15.,"druido: e riposa quando non la porta",h.vigour)

func bardo():
	for i in 4:
		calm(6.)
		for n in 200:
			if h.off()<.05: break
			g._physics_process(STEP)
		d.gcd = 0.
		d.energy = 100.
		press(KEY_J)
		g._physics_process(STEP)
	check(h.verses.size()==1 and h.verses[0].k=="A","bardo: quattro note a tempo, una Strofa",[h.bar_,h.verses,h.good,h.bad])
	for n in 200:
		if h.off()>.4: break
		g._physics_process(STEP)
	h.bar_ = "AA"
	d.gcd = 0.
	press(KEY_K)
	check(h.bar_=="","bardo: fuori tempo la battuta si perde",h.bar_)

func chierico():
	use("s_scudo")
	check(h.has_("s_scudo"),"chierico: un sigillo aspetta")
	var hurt_ := blow()
	check(h.favour==1 and not h.has_("s_scudo"),"chierico: il colpo lo fa scattare",[h.favour,hurt_])
	use("s_vita")
	steps(9.3)
	check(h.wasted>=1 and h.favour==1,"chierico: quello che non serve è sprecato",[h.wasted,h.favour])
	use("castigo",8.)
	check(h.favour==0,"chierico: il Castigo spende il Favore")

func emomante():
	calm(8.)
	press(KEY_J)
	g._physics_process(STEP)
	check(g.health<=94 and h.clots.size()==1,"emomante: paga con la vita, resta un coagulo",[g.health,h.clots.size()])
	g.health = 60
	d.gcd = 0.
	press(KEY_K)
	g._physics_process(STEP)
	check(g.health>66 and h.clots.is_empty(),"emomante: richiamato torna vita",g.health)
	use("vena",8.)
	steps(10.3)
	check(h.clots.is_empty() and h.lost>5.,"emomante: dimenticato è perso",h.lost)

func tessitore():
	calm(8.)
	check(h.kind(f.key)=="fame","tessitore: chi non fa nulla ha Fame")
	use("strappo",8.)
	use("quieta",8.)
	use("strappo",8.)
	use("aizza",8.)
	use("strappo",8.)
	check(h.souls.map(func(s): return s.k)==["fame","quiete","ira"],"tessitore: tre anime diverse",h.souls)
	check(h.dealt(f,100,"")>100 and h.hurt(f,100)<100,"tessitore: ognuna dà un dono finché la porta")
	use("intreccio",8.)
	check(h.souls.is_empty() and h.woven==1,"tessitore: tessute, svaniscono",h.souls)

func onironauta():
	use("fantasma",9.)
	check(h.phantoms().size()==1,"onironauta: un fantasma",h.phantoms().size())
	var was: float = h.lucid(f)
	h.fog = 1.
	check(blow()==0 and h.lucid(f)<was,"onironauta: il colpo a vuoto toglie Lucidità",h.lucid(f))
	h.fog = 0.
	h.mind[f.key] = 3.
	h.confuse(f,20.)
	check(h.night.get(f.key,0.)>0.,"onironauta: a zero entra nell’Incubo")
	var life_: float = g.remaining[f.key]
	check(blow()==0 and g.remaining[f.key]<life_,"onironauta: e colpisce se stesso",[life_,g.remaining[f.key]])

func burattinaio():
	use("filo_j",7.)
	check(f.key in h.ties,"burattinaio: legato",h.ties)
	use("manda",7.)
	steps(1.2)
	check(h.strain(f.key)>.55,"burattinaio: la marionetta lontana tende il filo",h.strain(f.key))
	use("recidi",0.)
	check(h.ties.is_empty(),"burattinaio: recisi",h.ties)
	use("comparsa",0.)
	check(blow()==0,"burattinaio: la controfigura prende il colpo")

func forgiatore():
	use("costruisci")
	check(h.works().size()==1,"forgiatore: una costruzione",h.works().size())
	for i in 3: use("martella")
	check(h.works()[0].heat>40.,"forgiatore: martellare la scalda",h.works()[0].heat)
	h.works()[0].heat = 95.
	use("martella")
	check(h.works().is_empty() and h.bursts==1,"forgiatore: a cento scoppia",h.bursts)
	use("costruisci")
	h.works()[0].heat = 60.
	use("raffredda",0.)
	check(c.shield>8. and h.works()[0].heat<1.,"forgiatore: temprata diventa scudo",c.shield)

func architetto():
	c.pool = 10.
	use("innesta")
	use("disegna")
	use("innesta")
	check(h.parts()==["artigli","costole"],"architetto: i pezzi scelti, in ordine",h.parts())
	check(not h.beast().is_empty(),"architetto: una creatura")
	use("stacca",8.)
	check(h.parts()==["artigli"] and c.shield>5.,"architetto: le Costole staccate diventano scudo",[h.parts(),c.shield])
	use("smonta",0.)
	check(h.parts().is_empty() and h.beast().is_empty(),"architetto: smontata",h.parts())
