extends RefCounted

# How the secondary disciplines and the secret evolutions are found, earned
# and changed. The rules in a fight are elsewhere (disciplines.gd,
# evolutions/): this file only knows places, conditions and trials.
#
# An evolution goes through three moments. The first signs make it known by a
# rumour, without its name. When every condition holds its place awakens. The
# one who waits there has to be beaten, and then the hero may take it on, one
# at a time, and leave it again whenever there is peace.
const Husk = preload("res://husk.gd")
const Foley = preload("res://foley.gd")
const Lessons = preload("res://lessons.gd")
const Evolutions = preload("res://evolutions.gd")
const Disciplines = preload("res://disciplines.gd")
const Vocations = preload("res://vocations.gd")
const FIRST := 9000
const TEACHER := 9100
const GHOST := 9200
const KINDS := {"captain":Husk.CAPTAIN,"thief":Husk.THIEF,"digger":Husk.DIGGER,"voice":Husk.VOICE,"shade":Husk.SHADE,"helm":Husk.HELM,
	"statue":Husk.STATUE,"herald":Husk.HERALD,"mourner":Husk.MOURNER,"boatswain":Husk.BOATSWAIN,"other":Husk.OTHER}
const FACTS := {"king":"Decidi la sorte del Re Senza Nome","sea":"Decidi la sorte della nave di Saverna","cloister":"Ascolta le voci del Chiostro sommerso",
	"oath":"Presta giuramento a una compagnia","archive":"Accorda le voci dell’Archivio","depths":"Scendi nelle profondità sotto l’abbazia","letters":"Leggi le lapidi di Senzavolto"}
const DEEDS := {"vittorie":"Nemici abbattuti","uso":"Abilità usate","cura":"Vita curata","sacrificio":"Vita sacrificata","riparo":"Danni parati dagli scudi",
	"ferite":"Danni subiti","evocazioni":"Creature evocate","natura":"Danni di natura","sogno":"Danni di sogno"}
const TOUCH := 2.6
# Half of the window in which a beat counts.
const EASY := .2
# "disc:<id>" or "rise:<id>" while a place is being followed.
var want := ""
# Whether the screen leads there. Another task only puts it aside.
var followed := true
# The trial under way: "", duel, vigil, trace, beat, rite.
var trial := ""
var clock := 0.
var count := 0
var rest := 1.5
var still := Vector3.ZERO
var mark: Node3D
var ring: MeshInstance3D
var glow: OmniLight3D
var here := ""

func id() -> String:
	return want.get_slice(":",1)

func disc() -> bool:
	return want.begins_with("disc:")

func open(g) -> bool:
	return g.stage>=3 and g.path.vocation!="" and not g.party and not g.duel.trial

func outside(g) -> bool:
	return open(g) and not g.spirit and not g.descent.level and not g.archive.inside(g) and g.chorus.remaining<=0 and not g.passage.walking and not g.isle.within(g.hero.position) and not g.sea.within(g.hero.position) and not g.land.abroad(g.hero.position) and not g.raid.on()

# Nobody ready to strike: the moment to change what one is.
func peace(g) -> bool:
	return trial=="" and not g.foes.values().any(func(f): return f.get("alert")==true or f.wind>0.)

# ----------------------------------------------------------- conditions

func fact(g,what: String) -> bool:
	match what:
		"king": return g.land.road.tower.ending>0
		"sea": return g.sea.ending>0
		"cloister": return g.path.verses==4
		"oath": return g.sides.sworn>0
		"archive": return g.archive.choice>0
		"depths": return g.descent.completed>=1
		"letters": return g.land.road.town.read==7
	return false

func met(g,need: Array) -> bool:
	var p = g.path
	match need[0]:
		"any": return need.slice(1).any(func(n): return met(g,n))
		"fact": return fact(g,need[1])
		"level": return p.level()>=need[1]
		"deed": return p.deeds.get(need[1],0.)>=need[2]
		"curse": return p.curse==need[1]
		"known": return p.known[need[1]]
		"master": return p.taught and p.job==need[1]
		"verses": return p.verses==4 and p.job==need[1]
		# A school the class already lives by needs no lesson.
		"lore": return not Disciplines.fits(need[1],p.page()) or p.rank_of(need[1])>=need[2]
	return false

func tell(g,need: Array) -> String:
	var p = g.path
	match need[0]:
		"any": return " oppure ".join(need.slice(1).map(func(n): return tell(g,n)))
		"fact": return FACTS[need[1]]
		"level": return "Livello %d"%need[1]
		"deed": return "%s %d/%d"%[DEEDS[need[1]],mini(need[2],int(p.deeds.get(need[1],0.))),need[2]]
		"curse": return "Vivi con la maledizione: "+p.CURSES[need[1]]
		"known": return "Conosci la maledizione: "+p.CURSES[need[1]]
		"master": return "Impara dal maestro dell’isola come "+p.CLASSES[need[1]]
		"verses": return "Completa il Chiostro come "+p.CLASSES[need[1]]
		"lore": return "%s, grado %d%s"%[Disciplines.title(need[1]),need[2],"" if met(g,need) else " (ora %d)"%p.rank_of(need[1])]
	return ""

func ready(g,evolution: String) -> bool:
	return Evolutions.page(evolution).needs.all(func(n): return met(g,n))

# The first signs: something done, beyond having grown.
func near_to(g,evolution: String) -> bool:
	var real: Array = Evolutions.page(evolution).needs.filter(func(n): return n[0]!="level")
	return real.filter(func(n): return met(g,n)).size()*2>=real.size()

func listen(g):
	if not open(g):
		return
	for e in Evolutions.ALL:
		if not e in g.path.clues and near_to(g,e):
			g.path.clues.append(e)
			if not e in g.path.risen:
				g.say("Una voce dal Velo • Leggila nella pagina Velo")
				Foley.play(g.land,"echo",-10.,.6)
	for e in g.path.clues:
		if not e in g.path.risen and ready(g,e) and not told.has(e):
			told[e] = true
			g.say("Il Velo si apre • "+Evolutions.page(e).name+" • Seguilo dalla pagina Velo")
var told := {}

# What the character sheet lists: known things only.
func clues(g) -> Array:
	return Evolutions.ALL.keys().filter(func(e): return e in g.path.clues or e in g.path.risen)

func lesson_open(g,d: String) -> bool:
	return not Lessons.ALL[d].has("needs") or met(g,Lessons.ALL[d].needs)

# -------------------------------------------------------------- following

func track(g,what: String):
	var stop := want==what and guiding(g)
	end(g)
	if not stop:
		if not can_track(g,what):
			return
		g.quest.quiet(g)
		followed = true
		want = what
		g.say("Cerca • "+spot()[1])
	g.close()
	g.refresh()
	g.view()

func can_track(g,what: String) -> bool:
	var i := what.get_slice(":",1)
	if not open(g) or trial:
		return false
	if what.begins_with("disc:"):
		return Lessons.ALL.has(i) and not g.path.lore.has(i) and Disciplines.fits(i,g.path.page()) and lesson_open(g,i)
	return Evolutions.known(i) and not i in g.path.risen and ready(g,i)

func spot() -> Array:
	if disc():
		return [Lessons.ALL[id()].at,Lessons.ALL[id()].where]
	return Lessons.RITES[Evolutions.page(id()).rite.place]

func end(g):
	sweep(g)
	want = ""
	trial = ""
	count = 0
	if mark:
		mark.hide()

func sweep(g):
	for key in g.foes.keys():
		if key>=FIRST and key<g.alba.FIRST:
			g.foes[key].actor.queue_free()
			g.foes.erase(key)
			g.remaining.erase(key)

# A defeat, a flight or a door: the trial can be tried again.
func fallback(g):
	sweep(g)
	trial = ""
	count = 0

# The nearest place that has something to say, followed or not.
func nearby(g) -> String:
	if not outside(g) or trial:
		return ""
	if want and g.near(spot()[0],TOUCH):
		return want
	# A relic to be taken comes first: its chest answers to the same key.
	for i in 3:
		if g.seeking==i+1 and g.near(g.land.CHESTS[i],2.6):
			return ""
	for d in Lessons.ALL:
		if g.near(Lessons.ALL[d].at,TOUCH) and can_track(g,"disc:"+d):
			return "disc:"+d
	for e in g.path.clues:
		if g.near(Lessons.RITES[Evolutions.page(e).rite.place][0],TOUCH) and can_track(g,"rise:"+e):
			return "rise:"+e
	return ""

func verb(g) -> String:
	if trial=="beat":
		return "Batti"
	if trial or not outside(g):
		return ""
	here = nearby(g)
	return "" if here=="" else ("Ascolta" if here.begins_with("disc:") else "Rito")

func interact(g,alt: bool) -> bool:
	if alt:
		return false
	if trial=="beat":
		beat(g)
		return true
	here = nearby(g)
	if here=="":
		return false
	if not peace(g):
		g.say("C’è un nemico vicino • Prima abbattilo")
		return true
	want = here
	followed = true
	if disc():
		var l: Dictionary = Lessons.ALL[id()]
		var rows := []
		if l.kind=="book":
			for i in l.answers.size():
				rows.append([l.answers[i],answer.bind(g,i)])
		else:
			rows.append([l.act,begin.bind(g)])
		g.land.road.sheet(g,l.who.to_upper(),l.story,rows+[["Non ora",g.close]])
	else:
		var r: Dictionary = Evolutions.page(id()).rite
		g.land.road.sheet(g,Evolutions.page(id()).name.to_upper(),r.text,[["Affronta • "+r.name,begin.bind(g)],["Non ora",g.close]])
	return true

func answer(g,i: int):
	var l: Dictionary = Lessons.ALL[id()]
	if i==l.right:
		learn(g)
	else:
		g.land.road.sheet(g,l.who.to_upper(),l.wrong,[["Chiudi",g.close]])

# --------------------------------------------------------------- the trials

func begin(g):
	g.close()
	if want=="" or trial or not outside(g):
		return
	clock = 0.
	count = 0
	rest = 0.
	still = g.hero.position
	if not disc():
		trial = "rite"
		var r: Dictionary = Evolutions.page(id()).rite
		var foe = raise(g,FIRST,KINDS[r.foe],r.name,r.life,r.harm)
		foe.notice = 40.
		return
	var l: Dictionary = Lessons.ALL[id()]
	match l.kind:
		"duel":
			trial = "duel"
			raise(g,TEACHER,KINDS[l.foe],l.who,l.life,l.harm)
		"offer":
			if g.health<=l.cost+5:
				g.say("Sei troppo debole • Servono più di %d punti vita"%(l.cost+5))
				return
			g.health -= l.cost
			g.gore.spray(g.hero.position+Vector3.UP*1.2,Vector3.DOWN,18,3.,g.hero.position.y)
			Foley.play(g.land,"heart",0.)
			learn(g)
		"relic":
			learn(g)
		_:
			trial = l.kind
	g.refresh()
	g.view()

func raise(g,key: int,kind: int,name: String,life: int,harm: int):
	var away: Vector3 = Vector3.FORWARD.rotated(Vector3.UP,g.hero.rotation.y)*4.6
	var at: Vector3 = g.land.walkable(g.hero.position,g.hero.position+away)
	if at.distance_to(g.hero.position)<3.:
		at = g.land.walkable(g.hero.position,g.hero.position-away)
	var foe = g.land.road.add(g,key,kind,at)
	foe.title = name
	foe.vital = life
	foe.harm = harm
	g.remaining[key] = life
	foe.alert = true
	foe.wait = 1.6
	if kind==Husk.OTHER:
		foe.actor.look.outfit(g)
		ghost(foe,"ffe9b8")
	elif kind==Husk.VOICE:
		foe.actor.look.show()
		ghost(foe,"a8c8ff")
	g.impact.sparks(g.land,at,Color("cfe6ff"))
	Foley.play(g.land,"growl" if kind==Husk.DIGGER else "echo",-3.,.7)
	return foe

func ghost(foe,tint: String):
	var veil := ShaderMaterial.new()
	veil.shader = preload("res://ghost.gdshader")
	veil.set_shader_parameter("tint",Color(tint))
	for mesh: MeshInstance3D in foe.actor.look.find_children("*","MeshInstance3D",true,false):
		mesh.material_overlay = veil

func fell(g,key: int,at: Vector3) -> bool:
	if key<FIRST or key>=g.alba.FIRST:
		return false
	if key==TEACHER and trial=="duel":
		learn(g)
	elif key==FIRST and trial=="rite":
		var e := id()
		trial = ""
		sweep.call_deferred(g)
		g.path.earn(e)
		# Learnt from who one is, not from the place.
		g.path.faded -= roundi(3*g.path.FAME_WORTH*(1.-g.Ranks.share(g)))
		g.path.renown += 3
		g.impact.sigils.burst(g.land,at,g.path.job,Color(Evolutions.page(e).tint),1.6,true)
		g.save()
		offer.call_deferred(g,e)
	return true

func offer(g,e: String):
	var p: Dictionary = Evolutions.page(e)
	g.land.road.sheet(g,p.name.to_upper(),p.line+"\n\nDono • "+p.gift+"\n\nPrezzo • "+p.price+"\n\nResti %s: cambia ciò che porti dentro, e puoi lasciarlo dalla pagina Velo quando non combatti."%g.path.trade(),
		[["Accogli l’evoluzione",take.bind(g,e)],["Non adesso",leave.bind(g)]])

func leave(g):
	g.close()
	end(g)
	g.refresh()
	g.save()
	g.view()

func take(g,e: String):
	leave(g)
	change(g,e)

# Taking one on, or none with "": only what was earned, only in peace.
func change(g,e: String) -> bool:
	if g.party or not peace(g):
		g.say("Non mentre combatti")
		return false
	if not g.path.evolve(e):
		return false
	g.say(Evolutions.page(e).name+" • Il Velo ti riconosce" if e else "Torni a essere soltanto "+g.path.trade())
	g.refresh()
	g.save()
	g.view()
	return true

func learn(g):
	var d := id()
	var l: Dictionary = Lessons.ALL[d]
	g.path.lore[d] = maxf(g.path.lore.get(d,0.),0.)
	var active: bool = g.path.examine(d)
	g.path.renown += 1
	Foley.play(g.land,"echo",0.,.8)
	end(g)
	g.land.road.sheet(g,Disciplines.title(d).to_upper(),l.done+"\n\n"+Disciplines.tell(d,1)+"\n\n"+("È già attiva." if active else "Ne hai già due attive: scegli quali usare nella pagina Velo.")+" Cresce usandola.",[["Chiudi",g.close]])
	g.refresh()
	g.save()

# ----------------------------------------------------------------- in time

func tick(g,dt: float):
	rest -= dt
	if rest<=0. and not trial:
		rest = 1.5
		listen(g)
	show(g)
	if not trial:
		return
	if not outside(g) or (trial!="trace" and not g.near(spot()[0],30.)):
		fallback(g)
		return
	clock += dt
	match trial:
		"vigil":
			vigil(g)
		"trace":
			var l: Dictionary = Lessons.ALL[id()]
			if g.near(l.trail[count],2.):
				count += 1
				g.impact.sparks(g.land,g.hero.position,Color(Disciplines.ALL[id()][2]))
				Foley.play(g.land,"echo",-12.,1.+.12*count)
				if count==l.trail.size():
					learn(g)
			elif clock>l.time:
				fail(g,"I segni sono svaniti • Riprova dal primo")
		"beat":
			if clock>pace()*(count+1)+EASY+.05:
				count = 0
				clock = 0.
				g.say("Troppo tardi • Ricomincia quando il cerchio si chiude")
		"rite":
			rite(g)

func vigil(g):
	var l: Dictionary = Lessons.ALL[id()]
	if g.hero.position.distance_to(still)>.35:
		if clock>.6 and count:
			g.say("Ti sei mosso • La veglia ricomincia")
			sweep(g)
			count = 0
		still = g.hero.position
		clock = 0.
		if not g.near(l.at,TOUCH+1.):
			fail(g,"Hai lasciato il cerchio")
		return
	# Figures walk by to make one flinch: they never strike.
	if count<3 and clock>2.5+count*3.:
		count += 1
		var turn := count*2.2
		g.impact.sparks(g.land,l.at+Vector3(sin(turn),.6,cos(turn))*2.4,Color(Disciplines.ALL[id()][2]))
		g.say(["Qualcuno ti sfiora la spalla • Non muoverti","Senti il tuo nome alle spalle • Non muoverti","Un passo, vicinissimo • Non muoverti"][count-1])
		Foley.play(g.land,["cloth","echo","heart"][count-1],-8.,.7)
	if clock>=l.time:
		learn(g)

func pace() -> float:
	return Lessons.ALL[id()].pace

# The ring closes once every "pace" seconds.
func beat(g):
	var off := absf(clock-pace()*(count+1))
	if off>EASY:
		count = 0
		clock = 0.
		g.say("Fuori tempo • Batti quando il cerchio si chiude")
		return
	count += 1
	Foley.play(g.land,"parry",-6.,.9+.08*count)
	g.impact.sparks(g.land,Lessons.ALL[id()].at+Vector3.UP*.8,Color(Disciplines.ALL[id()][2]))
	if count>=Lessons.ALL[id()].hits:
		learn(g)
	else:
		g.say("%d di %d"%[count,Lessons.ALL[id()].hits])

# At half of its strength whoever waits there calls for help, once.
func rite(g):
	if not g.foes.has(FIRST):
		if not g.panel and clock>2.:
			fallback(g)
		return
	var foe = g.foes[FIRST]
	if not foe.called and g.remaining[FIRST]<=foe.vital/2:
		foe.called = true
		foe.slack = .92
		foe.haste = 1.2
		g.say(foe.title+" • Non è solo")
		for i in 2:
			var at: Vector3 = foe.actor.position+Vector3(-3.2 if i==0 else 3.2,0,1.)
			var help = g.land.road.add(g,GHOST+i,Husk.HUSK,g.land.walkable(foe.actor.position,at))
			help.title = "Ombra del rito"
			help.vital = 90
			g.remaining[GHOST+i] = 90
			help.alert = true
			help.wait = 1.+i*.6

func fail(g,why: String):
	fallback(g)
	g.say(why)

# --------------------------------------------------------------- directions

func guiding(g) -> bool:
	return want!="" and (followed or trial!="") and open(g) and not g.spirit

func target(_g) -> Vector3:
	if trial=="trace":
		return Lessons.ALL[id()].trail[count]
	return spot()[0]

func guide(g,q):
	var stop := " Per smettere, apri il Diario."
	if trial in ["rite","duel"]:
		var foe = g.foes.get(FIRST if trial=="rite" else TEACHER)
		if foe:
			return preload("res://combat_guide.gd").describe(q,g,foe.title,foe.actor.position,"Raggiungi "+foe.title,"Abbatti "+foe.title+"."+stop)
	if disc():
		var l: Dictionary = Lessons.ALL[id()]
		var name := Disciplines.title(id())
		match trial:
			"trace": return q.step(g,name,target(g),1.,"Segno %d/%d • %d s"%[count+1,l.trail.size(),maxi(0,ceili(l.time-clock))],"",[],"Corri da un segno all’altro prima che svaniscano."+stop)
			"vigil": return q.step(g,name,l.at,TOUCH,"Torna nel cerchio","Resta fermo • %d s"%maxi(0,ceili(l.time-clock)),[],"Non muoverti finché la veglia non è finita."+stop)
			"beat": return q.step(g,name,l.at,TOUCH+1.,"Torna alla pietra","F Batti quando il cerchio si chiude • %d/%d"%[count,l.hits],[KEY_E],"Un cerchio si stringe sull’oggetto: premi quando lo tocca."+stop)
		return q.step(g,name,l.at,TOUCH,"Raggiungi "+l.where,"F Ascolta "+l.who,[KEY_E],l.rumor+stop)
	return q.step(g,Evolutions.page(id()).name,spot()[0],TOUCH,"Raggiungi "+spot()[1],"F Comincia il rito",[KEY_E],Evolutions.page(id()).whisper+stop)

# --------------------------------------------------------------- the places

# One light travels to whatever is near or followed: the places themselves
# are plain stones, so that a secret does not shine from afar.
func show(g):
	var what := want if want else (nearby(g) if outside(g) else "")
	if what=="" or g.spirit:
		if mark:
			mark.hide()
		return
	if not mark:
		mark = Node3D.new()
		g.land.add_child(mark)
		ring = MeshInstance3D.new()
		var torus := TorusMesh.new()
		torus.inner_radius = .94
		torus.outer_radius = 1.
		torus.rings = 40
		torus.ring_segments = 4
		ring.mesh = torus
		var paint := StandardMaterial3D.new()
		paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		ring.material_override = paint
		mark.add_child(ring)
		glow = OmniLight3D.new()
		glow.position.y = 1.1
		glow.omni_range = 5.
		mark.add_child(glow)
	var i := what.get_slice(":",1)
	var lesson := what.begins_with("disc:")
	var tint := Color(Disciplines.ALL[i][2] if lesson else Evolutions.page(i).tint)
	var at: Vector3 = Lessons.ALL[i].at if lesson else Lessons.RITES[Evolutions.page(i).rite.place][0]
	var wide := 1.5
	if trial=="trace":
		at = target(g)
		wide = 1.8+.2*sin(clock*7.)
	elif trial=="beat":
		# From wide to the stone, exactly on the beat.
		wide = .55+2.2*clampf((pace()*(count+1)-clock)/pace(),0.,1.)
	elif trial=="vigil":
		wide = 1.+1.6*clampf(clock/Lessons.ALL[i].time,0.,1.)
	mark.visible = trial!="rite" and trial!="duel" and g.hero.position.distance_to(at)<60.
	mark.position = at+Vector3.UP*.12
	ring.scale = Vector3(wide,1.,wide)
	ring.material_override.albedo_color = tint
	glow.light_color = tint
	glow.light_energy = 1.6

func build(land):
	for d in Lessons.ALL:
		var l: Dictionary = Lessons.ALL[d]
		var at: Vector3 = l.at
		# Kept off the spot itself: the hero stands there.
		var back := at+Vector3(1.25 if at.x>=0. else -1.25,0,-.9)
		land.shape(land,back+Vector3.UP*.14,Vector3(1.3,.28,1.),"454256","stone")
		match l.kind:
			"book":
				land.shape(land,back+Vector3.UP*.62,Vector3(.32,1.,.32),"4a3b32")
				land.shape(land,back+Vector3.UP*1.18,Vector3(.8,.1,.56),"8d7a5a").rotation.x = .35
			"beat":
				land.shape(land,back+Vector3.UP*.5,Vector3(.5,.6,.4),"3b3a42")
				land.shape(land,back+Vector3.UP*.86,Vector3(1.,.2,.44),"5d5f6b")
			"vigil":
				land.shape(land,back+Vector3.UP*.6,Vector3(.4,.9,.4),"646072","stone")
				land.shape(land,back+Vector3.UP*1.12,Vector3(.16,.24,.16),Disciplines.ALL[d][2],"sphere")
			"offer":
				land.shape(land,back+Vector3.UP*.42,Vector3(1.1,.6,.8),"5a2f36" if d=="sangue" else "28424a","stone")
			"relic":
				land.shape(land,back+Vector3.UP*.5,Vector3(.46,.44,.5),"cfc7ad","sphere")
			"duel":
				land.shape(land,back+Vector3.UP*.8,Vector3(.14,1.6,.14),"4a3b32")
				land.shape(land,back+Vector3.UP*1.3,Vector3(.9,.12,.12),"6f7480")
			"trace":
				land.shape(land,back+Vector3.UP*.7,Vector3(.6,1.2,.34),"3c3a48","stone")
