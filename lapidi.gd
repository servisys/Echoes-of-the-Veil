extends RefCounted

# The grave road, north of the abbey. First part of "Il Re Senza Nome".
# Scenery is laid out once; enemies exist only near the player.
const Husk = preload("res://husk.gd")
const Open = preload("res://aperto.gd")
const GATE := Vector3(0,0,-47)
const WALLS := Vector3(0,0,-150)
const DOOR := Vector3(0,0,-148.6)
const TREE := Vector3(-8.2,0,-97)
const NEED := 9
const FIRST := 1000
const BOSS := 1900
const HELPER := 1950
# Camp centre and roles. The digger keeps the last stretch.
const CAMPS := [
	[Vector3(4,0,-60),[0,0]],
	[Vector3(-5,0,-76),[0,1]],
	[Vector3(5.5,0,-90),[0,0,0]],
	[Vector3(-3.5,0,-108),[1,0,0]],
	[Vector3(5,0,-122),[0,1,0]]
]
const DEN := Vector3(0,0,-138)
const NEAR := 34.
const FORGET := 48.
const REST := 70.
# The digger leaves the way free for a good while.
const LULL := 900.
var names := 0
var keeper := false
var knocked := false
var tally := 0
var rests := {}
var clock := 0.
var portal: Node3D
var embers: CPUParticles3D
var ash := ShaderMaterial.new()
var town := preload("res://senzavolto.gd").new()
var court := preload("res://corte.gd").new()
var tower := preload("res://torre.gd").new()

func _init():
	town.link = weakref(self)
	court.link = weakref(self)
	tower.link = weakref(self)

func store(data):
	for key in ["names","keeper","knocked","tally"]:
		data.set_value("road",key,get(key))
	town.store(data)
	court.store(data)
	tower.store(data)

func restore(data):
	var n = data.get_value("road","names",0)
	names = clampi(n,0,NEED) if n is int else 0
	keeper = names==NEED and data.get_value("road","keeper",false)==true
	knocked = keeper and data.get_value("road","knocked",false)==true
	var t = data.get_value("road","tally",0)
	tally = clampi(t,0,99) if t is int else 0
	if keeper:
		rests[BOSS] = LULL
	town.restore(data)
	court.restore(data)
	tower.restore(data)

# The public page starts a chapter when its address ends with ?prova=strada
# or ?prova=villaggio, ?prova=corte, ?prova=finale. ?prova=isola
# waits by the black boat, ?prova=mare under the salt arch, ?prova=secca and ?prova=stiva further into the same chapter, ?prova=fazioni near the first of the three sides. ?prova=lande in the fields east of the road, ?prova=monte at the foot of Monte Corvo, ?prova=cenere among the ash dunes, ?prova=raid is the Foundry with a grown character, ?prova=campioni at level eighteen among the ash dunes, ?prova=sale at the first breach of the Passo del Sale, ?prova=alba by the black boat again, with a second place to sail to, and ?prova=quadrante before the last fight there, ?prova=nevi and ?prova=palude where one leaves for those lands, ?prova=evaristo and ?prova=smemora before their last fights, ?prova=scontro is the slow fight of duel.gd on the grave road, ?prova=classi is the same with a path and an evolution, ?prova=origini is a fresh
# start, to try the origins before talking to Mira.
const CHAPTERS := ["marealta","largoalta","albaalta","nevialta","paludealta","morvano","elfo","ferino","umano","nano","orco","goblin","poggiano","ferrigno","mezzelfo","mezzorco","troll","origini","strada","villaggio","corte","finale","isola","fazioni","mare","secca","stiva","neviviva","paludeviva","albaviva","largoviva","largo","arcipelagoviva","arcipelago","archivio","lande","monte","cenere","campioni","sale","raid","quadrante","alba","nevi","evaristo","palude","smemora","scontro","classi","tattica","banco","valbruma","cenereviva","saleviva","monteviva","isolaviva","mareviva","seccaviva","cieloviva","fondoviva","cittaviva","borgoviva","pinetaviva","campiviva","selvaviva","pianaviva","deltaviva","colliviva"]

# A chapter opened from the menus of the game (war_pages.gd), on any device:
# it lasts until one goes back, and saves nothing.
static var chosen := ""

static func trial() -> String:
	if chosen:
		return chosen
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--prova="):
			return asked("?prova="+arg.trim_prefix("--prova="))
	return asked(str(JavaScriptBridge.eval("window.location.search",true))) if OS.has_feature("web") else ""

# The whole word counts: "mareviva" also begins with the name of an older trial.
static func asked(query: String) -> String:
	for part in query.trim_prefix("?").split("&"):
		if part.begins_with("prova="):
			var name := part.trim_prefix("prova=").strip_edges().trim_suffix("/").to_lower()
			return name if name in CHAPTERS else ""
	return ""

# The least level of whoever starts from a chapter: the one its enemies expect.
const READY := {"marealta":26,"largoalta":29,"albaalta":32,"nevialta":35,"paludealta":38,"borgoviva":3,"isolaviva":12,"mareviva":19,"seccaviva":19,"cieloviva":15,"cittaviva":15,"fondoviva":14,"pinetaviva":4,"campiviva":5,"selvaviva":7,"pianaviva":9,"deltaviva":10,"colliviva":12,"strada":9,"villaggio":10,"corte":11,"finale":13,"fazioni":10,"isola":9,"archivio":9,"lande":7,"monte":12,"cenere":11,"campioni":18,"sale":14,"scontro":5,"classi":5,"valbruma":9,
	"mare":15,"secca":17,"stiva":18,"alba":19,"quadrante":23,"nevi":22,"evaristo":26,"neviviva":24,"paludeviva":28,"albaviva":22,"largoviva":21,"largo":20,"arcipelagoviva":14,"arcipelago":13,"palude":25,"smemora":29,"raid":30}

func rehearse(g,chapter:="strada"):
	# What the story would have given on the way is given here, whole.
	var teach: Callable = g.path.teach
	g.path.teach = Callable()
	g.path.grow_to(READY.get(chapter,1))
	stage_of(g,chapter)
	g.path.teach = teach

func stage_of(g,chapter: String):
	if chapter in ["secca","stiva"]:
		stage_of(g,"mare")
		g.sea.rehearse(g,chapter)
		return
	if chapter in ["alba","quadrante"]:
		stage_of(g,"mare")
		g.alba.rehearse(g,chapter)
		return
	if chapter=="arcipelago":
		stage_of(g,"mare")
		g.land.arcipelago.rehearse(g)
		return
	if chapter=="largo":
		stage_of(g,"mare")
		g.sea.step = g.sea.LAMPS
		g.land.largo.rehearse(g)
		return
	if chapter in ["nevi","evaristo","palude","smemora"]:
		stage_of(g,"mare")
		(g.land.nevi if chapter in ["nevi","evaristo"] else g.land.palude).rehearse(g,chapter in ["evaristo","smemora"])
		return
	if g.onset.T.by_trial(chapter)>=0:
		g.onset.rehearse(g,g.onset.T.by_trial(chapter))
		return
	if chapter=="origini":
		g.say("Scegli l’origine nel Patto • Il tuo salvataggio non cambia")
		return
	g.stage = 3
	g.phase = 4
	g.fate = 1
	g.village.started = true
	g.village.found = 7
	g.village.choice = 1
	g.salt.found = 3
	g.salt.complete = true
	g.archive.notes = 3
	g.archive.choice = 1
	g.path.owned[0] = true
	g.path.renown = 24
	# What an average traveller carries by now.
	g.satchel.tonics = 3
	g.satchel.boots = true
	for id in [2,6,11]:
		g.loot.owned[id] = 1
		g.loot.worn[g.loot.FINDS[id][1]] = id
	g.hero.position = Vector3(0,0,-31)
	if chapter=="valbruma":
		names = NEED
		keeper = true
		if not g.duel.on:
			g.duel.begin(g,null)
		g.hero.position = g.viva.scene.at(Vector2(14,98))
		return
	if chapter in ["neviviva","paludeviva","albaviva","largoviva","arcipelagoviva"]:
		# Already there, before the first word of the story of that land.
		stage_of(g,"mare")
		if not g.duel.on:
			g.duel.begin(g,null)
		var life = g.vite.called(chapter.trim_suffix("viva"))
		life.realm(g).step = life.realm(g).DONE if life.realm(g) is Open else life.realm(g).MEET
		life.realm(g).prepare()
		g.path.renown += 12
		g.hero.position = life.at(life.hearth)
		life.tick(g,.05)
		return
	if chapter.ends_with("alta"):
		# ?prova=nevialta: grown up, the stronghold already free, in front of
		# those who give the great stories.
		stage_of(g,chapter.trim_suffix("alta")+"viva")
		g.vite.called(chapter.trim_suffix("alta")).free_camp(g,"prova")
		return
	if chapter in ["isolaviva","mareviva","seccaviva","cieloviva","fondoviva","cittaviva"]:
		# On the ground that comes up when the story of that place is over.
		stage_of(g,{"isolaviva":"lande","cieloviva":"finale","cittaviva":"finale","fondoviva":"lande"}.get(chapter,"mare"))
		if not g.duel.on:
			g.duel.begin(g,null)
		var after = g.vite.called(chapter.trim_suffix("viva"))
		after.rehearse(g)
		after.prepare(g)
		g.path.renown = maxi(g.path.renown,38)
		g.hero.position = after.at(after.hearth)
		return
	if chapter.ends_with("viva"):
		# ?prova=cenereviva: in the village of that living land.
		names = NEED
		keeper = true
		if not g.duel.on:
			g.duel.begin(g,null)
		var living = g.vite.called(chapter.trim_suffix("viva"))
		g.path.renown = 38
		g.hero.position = living.at(living.hearth)
		return
	if chapter in ["tattica","banco"]:
		names = NEED
		keeper = true
		g.duel.bench = chapter=="banco"
		g.duel.open(g)
		return
	if chapter in ["scontro","classi"]:
		names = NEED
		keeper = true
		g.duel.whole = chapter=="classi"
		g.duel.open(g)
		return
	if chapter=="fazioni":
		knocked = true
		town.met = true
		g.hero.position = Vector3(.6,0,1.)
	if chapter in ["villaggio","corte","finale","fazioni","mare","raid"]:
		names = NEED
		keeper = true
		rests[BOSS] = LULL
		g.satchel.coins = 90
		if chapter!="fazioni":
			g.hero.position = Vector3(0,0,-143)
	if chapter in ["corte","finale","mare","raid"]:
		knocked = true
		town.met = true
		town.thanked = true
		town.stones = true
		town.tasks = [3,3,3]
		town.bells = 3
		town.read = 7
		g.satchel.tonics = 5
		g.path.renown += 12
		g.hero.position = Vector3(0,0,-190)
	if chapter in ["finale","mare","raid"]:
		g.village.heard = 7
		court.opened = true
		court.silenced = true
		g.path.renown += 10
		g.satchel.tonics = 7
		g.hero.position = Vector3(0,1.7,-228)
	if chapter=="isola":
		g.isle.tracked = true
		g.hero.position = Vector3(8.6,0,21.4)
	if chapter=="mare":
		court.seen = true
		tower.greeted = true
		tower.fallen = true
		tower.ending = 3
		g.satchel.tonics = 6
		g.satchel.weapon = 1
		g.hero.position = Vector3(0,0,170)
		g.yaw = PI
		g.hero.rotation.y = PI
		g.facing = Vector3.BACK
	if chapter=="raid":
		court.seen = true
		tower.greeted = true
		tower.fallen = true
		tower.ending = 3
		g.path.renown = 38
		g.satchel.tonics = 3
		g.satchel.weapon = 1
		g.raid.trial = true
		g.duel.welcomed = true
		g.hero.position = g.raid.door(g)
	if chapter=="lande":
		g.hero.position = Vector3(38,g.land.terra.at(38,6)+.05,6)
		g.yaw = -PI/2.
		g.hero.rotation.y = -PI/2.
		g.facing = Vector3.RIGHT
	if chapter=="monte":
		g.hero.position = g.land.terra.on(-337.,-.4)
		g.yaw = 1.05
		g.hero.rotation.y = g.yaw
		g.facing = Vector3.FORWARD.rotated(Vector3.UP,g.yaw)
	if chapter=="campioni":
		g.path.renown = 150
		g.satchel.tonics = 6
	if chapter in ["cenere","campioni"]:
		g.hero.position = g.land.terra.on(-26.,-68.)
		g.yaw = PI*.5
		g.hero.rotation.y = g.yaw
		g.facing = Vector3.LEFT
	if chapter=="sale":
		g.hero.position = g.land.terra.on(-16.,138.)
		g.yaw = PI*.5
		g.hero.rotation.y = g.yaw
		g.facing = Vector3.LEFT
	if chapter=="archivio":
		g.archive.notes = 0
		g.archive.choice = 0
		g.hero.position = g.archive.CENTER+Vector3.BACK*10
	g.say("Capitolo di prova • Il tuo salvataggio non cambia")

func open(g) -> bool:
	return g.archive.choice!=0 and not g.party and (not g.spirit or g.passage.walking)

func here(g) -> bool:
	return open(g) and not g.descent.level and ((g.hero.position.z<-41. and g.hero.position.z>-245.) or tower.within(g.hero.position))

# Whether the story points here.
func guiding(g) -> bool:
	# A companion already on its way comes first.
	return open(g) and not tower.ending and (not town.met or g.hero.position.z<-47.) and (not g.feather or g.brina.bond!=0 or g.hero.position.z<-47.)

func refresh(g):
	var way := open(g)
	g.land.north_limit = ((court.LIMIT if court.opened else town.LIMIT) if knocked else WALLS.z+1.2) if way else -39.
	if portal:
		for i in 2:
			portal.get_child(i).rotation.y = (1.72 if i==0 else -1.72) if way else 0.
	town.refresh(g)
	court.refresh(g)
	tower.refresh(g)
	if not way:
		clear(g)

func clear(g):
	tower.clear(g)
	for key in g.foes.keys():
		if key>=FIRST and key<g.bane.HUNTER:
			remove(g,key)
	var lull: float = rests.get(BOSS,0.)
	rests.clear()
	if lull>0.:
		rests[BOSS] = lull

func remove(g,key: int):
	g.foes[key].actor.queue_free()
	g.foes.erase(key)
	g.remaining.erase(key)

func add(g,key: int,kind: int,place: Vector3):
	var foe := Husk.new(g.land,key,kind,place,key%100+int(-place.z))
	if key<g.isle.FIRST:
		foe.vital = int(foe.vital*g.Ranks.hand(g.Ranks.ROAD.get(kind,10)))
	g.foes[key] = foe
	g.remaining[key] = foe.vital
	return foe

func tick(g,dt: float):
	if g.spirit:
		embers.emitting = false
		return
	if tower.tick(g,dt):
		return
	var gone: bool = g.hero.position.z>-41. or not here(g)
	var dusk := smoothstep(-40.,-62.,g.hero.position.z) if not gone else 0.
	if dusk>0. or embers.emitting:
		g.land.atmosphere.fog_light_color = g.land.mist.lerp(Color("30272b"),dusk)
		g.land.atmosphere.ambient_light_color = g.land.fill.lerp(Color("b9a39a"),dusk)
	embers.emitting = dusk>.05
	embers.position = g.hero.position+Vector3(0,2.6,0)
	clock += dt
	for key in rests:
		rests[key] -= dt
	if gone:
		if not g.descent.level and g.hero.position.z>-30.:
			for key in g.foes.keys():
				if key>=FIRST and key<g.bane.HUNTER:
					remove(g,key)
		return
	if g.duel.trial:
		return
	town.tick(g,dt)
	court.tick(g)
	for c in CAMPS.size():
		var gap: float = g.hero.position.distance_to(CAMPS[c][0])
		var base := FIRST+c*10
		for i in CAMPS[c][1].size():
			var key: int = base+i
			if g.foes.has(key):
				if gap>FORGET and not g.foes[key].alert:
					remove(g,key)
			elif gap<NEAR and rests.get(key,0.)<=0. and (gap>15. or not rests.has(key)):
				rests.erase(key)
				var turn: float = i*TAU/CAMPS[c][1].size()+c
				add(g,key,CAMPS[c][1][i],CAMPS[c][0]+Vector3(sin(turn),0,cos(turn))*2.3)
	var far: float = g.hero.position.distance_to(DEN)
	if not g.foes.has(BOSS):
		if names==NEED and far<NEAR and rests.get(BOSS,0.)<=0.:
			add(g,BOSS,Husk.DIGGER,DEN)
	elif far>FORGET:
		remove(g,BOSS)
	else:
		var boss = g.foes[BOSS]
		if not boss.alert:
			boss.called = false
		elif not boss.called and g.remaining[BOSS]<=boss.vital/2:
			boss.called = true
			g.say("Becchino • Alzatevi. Ce n’è un altro da coprire.")
			for i in 2:
				if not g.foes.has(HELPER+i):
					var spot: Vector3 = g.land.walkable(boss.actor.position,boss.actor.position+Vector3(3.2 if i else -3.2,0,1.5))
					var husk = add(g,HELPER+i,Husk.HUSK,spot)
					husk.alert = true
					g.impact.sparks(g.land,spot,Color("cfe4ff"))

# Called once for each fallen enemy of the road.
func fell(g,key: int,foe):
	if foe.has_meta("called"):
		# Called into the fight by another: nobody's name was on it.
		return
	if g.raid.on():
		g.raid.fell(g,key,foe)
		return
	if g.duel.trial:
		g.duel.fell(g,foe)
		return
	var at: Vector3 = foe.actor.position
	fallen = foe.kind
	if g.onset.fell(g,key,foe) or g.viva.fell(g,key,foe) or g.vite.fell(g,key,foe) or g.land.realms.any(func(r): return r.fell(g,key,foe)) or g.rise.fell(g,key,at) or g.lands.fell(g,key,foe) or g.sea.fell(g,key,at) or g.sides.fell(g,key,at) or g.isle.fell(g,key,at) or g.bane.fell(g,key,at):
		return
	if tower.fell(g,key,at):
		return
	rests[key] = REST if key!=BOSS else LULL
	if key==BOSS:
		var first := not keeper
		keeper = true
		g.path.renown += 6 if first else 2
		g.say("Becchino • Tobia. Mi chiamavo Tobia.   Fama +%d"%(6 if first else 2))
		spoils(g,at,2,1.,22)
		return
	if court.fell(g,key,at):
		return
	if key==town.THIEF:
		town.unmask(g,at)
		return
	tally += 1
	if tally>=4:
		tally = 0
		g.path.renown += 1
	if names<NEED:
		names += 1
		g.say(WHISPERS[names-1]+"   •   Nomi liberati %d/%d"%[names,NEED])
	spoils(g,at,0,g.loot.CHANCE,1+randi()%4)

const WHISPERS := ["Un sussurro • Agnese","Un sussurro • Bruno, figlio di Bruno","Un sussurro • Non ricordo","Un sussurro • Caterina del mulino",
	"Un sussurro • Io ero il fornaio","Un sussurro • Ditelo a mia madre",
	"Un sussurro • Ilario, come il nonno","Un sussurro • Avevo una barca","Un sussurro • Grazie"]

# What each family is likely to carry: weapon, helm, armour, gloves, trousers
# and earrings are 0 to 5.
const CARRIES := {Husk.HUSK:[1,2,4],Husk.MOURNER:[1,3,5],Husk.SOLDIER:[0,2,3],Husk.CAPTAIN:[0,1,2],Husk.STATUE:[1,2],Husk.HARPOONER:[0,4],Husk.REFLECTION:[3,5]}
# What each boss can leave, from the likeliest to the least likely thing.
const POOLS := {Husk.DIGGER:[37,30,21,7],Husk.HERALD:[36,31,2,38],Husk.VOICE:[38,36,31,25],Husk.OTHER:[17,2,34,12],
	Husk.CAPTAIN:[21,7,2,31],Husk.BOATSWAIN:[28,21,32,39],Husk.HELM:[35,39,32,12]}
var fallen := -1

func spoils(g,at: Vector3,rank: int,chance: float,coins: int):
	g.loot.spoils(g,rank,at,coins if rank or randf()<.75 else 0,chance,POOLS.get(fallen,[]),CARRIES.get(fallen,[]))

func nearest(g) -> Vector3:
	var best := INF
	var goal := Vector3.ZERO
	for key in g.foes:
		var place: Vector3 = g.foes[key].actor.position
		if key>=FIRST and g.hero.position.distance_to(place)<best:
			best = g.hero.position.distance_to(place)
			goal = place
	if goal!=Vector3.ZERO and best<22.:
		return goal
	# Otherwise the closest camp that still has somebody to free.
	for c in CAMPS.size():
		var ready := false
		for i in CAMPS[c][1].size():
			ready = ready or rests.get(FIRST+c*10+i,0.)<=0.
		var gap: float = g.hero.position.distance_to(CAMPS[c][0])
		if ready and gap>6. and gap<best:
			best = gap
			goal = CAMPS[c][0]
	return goal if goal!=Vector3.ZERO else CAMPS[0][0]

func target(g) -> Vector3:
	if g.hero.position.z>-47.:
		return GATE+Vector3.FORWARD*2.
	if knocked:
		return town.target(g)
	if names<NEED:
		return nearest(g)
	if not keeper:
		return g.foes[BOSS].actor.position if g.foes.has(BOSS) else DEN
	return DOOR

# Keep the road inside the gate posts.
static func steer(here_at: Vector3,goal: Vector3) -> Vector3:
	if here_at.z< -300.:
		return goal
	if (here_at.z>-44.6)!=(goal.z>-44.6) and (absf(here_at.x)>1.5 or absf(goal.x)>3.) and absf(here_at.z+44.6)<12.:
		return Vector3(0,0,-47.5 if here_at.z>-44.6 and absf(here_at.x)<1.4 else (-41.5 if here_at.z>-44.6 else (-47.6 if absf(here_at.x)>1.4 else -41.)))
	return preload("res://senzavolto.gd").steer(here_at,goal)

func describe(g,q):
	var chapter := "La strada delle lapidi"
	if g.hero.position.z>-47.:
		return q.step(g,"Il Re Senza Nome",target(g),0.,"Passa il cancello dietro la campana","",[],"La scelta nell’Archivio ha aperto il cancello a nord dell’abbazia. La strada sale verso la cittadella.")
	if knocked:
		return town.describe(g,q)
	var combat = preload("res://combat_guide.gd")
	if names<NEED:
		return combat.describe(q,g,"%s • %d/%d"%[chapter,names,NEED],target(g),"Cerca gli Svuotati tra le lapidi","Gli Svuotati hanno perso il proprio nome. Abbattili per liberarne nove. Esci dal ventaglio di crepe o passa alle loro spalle. Allontanandoti tornano alla loro tomba e guariscono.")
	if not keeper:
		return combat.describe(q,g,chapter,target(g),"Raggiungi il Becchino davanti alle mura","Il Becchino colpisce a ventaglio, poi in cerchio, poi ad anello. Per l’anello entra al centro o salta. A metà vita chiama due Svuotati.")
	return q.step(g,"Le mura di Senzavolto",DOOR,3.2,"Raggiungi la porta in fondo alla strada","F Bussa alla porta",[KEY_E],"Il Becchino è caduto e la strada è libera. Qualcuno ascolta dietro la porta.")

func interact(g,alt: bool) -> bool:
	if town.interact(g,alt):
		return true
	if alt or knocked or not here(g) or not g.near(DOOR,3.6):
		return false
	if not keeper:
		g.say("La porta è sbarrata. Il Becchino sorveglia la strada.")
		return true
	knocked = true
	g.path.renown += 3
	sheet(g,"SENZAVOLTO","Uno spioncino si apre. Due occhi ti studiano a lungo.\n\n«Tobia ha scavato una fossa per ogni nome che il re si è preso. Le ha lasciate tutte senza scritta, perché non sapeva più che cosa scriverci.»\n\n«Tu un nome ce l’hai. Qui dentro è una cosa pericolosa. Entra, prima che qualcuno lo senta. Chiedi di Oda.»",[["Varca la porta",g.close]])
	return true

# A page of story with its answers. Rows hold a caption and what it does.
func sheet(g,title: String,story: String,rows: Array):
	preload("res://tale.gd").open(g,title,story,rows)

func journal() -> String:
	if knocked:
		return "STRADA DELLE LAPIDI   •   Nove nomi liberati\n"+town.journal()
	return "STRADA DELLE LAPIDI   •   Nomi liberati %d/%d"%[names,NEED]+("   •   Becchino sconfitto" if keeper else "")

# ---------------------------------------------------------------- scenery

func build(land):
	var rng := RandomNumberGenerator.new()
	rng.seed = 5150
	for side in [-1,1]:
		# The wall that joins the abbey to the hillside.
		for i in 5:
			var x: float = side*(7.7+i*1.5)
			land.shape(land,Vector3(x,1.9-.08*i,-45),Vector3(1.55,3.8-.16*i+.3*sin(i*2.6),1.1),"515164")
			land.shape(land,Vector3(x,3.95-.17*i,-45),Vector3(1.6,.24,1.3),"646072")
		for z in [-50.5,-83,-129,-145]:
			land.lamp(Vector3(side*3.1,0,z))
		for i in 15:
			var peak = land.shape(town.crags if i>10 else land,Vector3(side*(rng.randf_range(27,31)+(320. if i<11 else 0.)),3,-52-i*9.),Vector3(26,rng.randf_range(20,44),22),"303146","stone")
			peak.rotation.z = side*.14
			land.peaks.append(peak)
	stones(land,rng)
	ramparts(land)
	town.build(land)
	court.build(land)
	tower.build(land)
	land.shape(land,Vector3(0,-.61,-258.5),Vector3(130,1.2,193),"2c2a2c").name = "AshGround"
	# The level strip of the road, between the ash lands.
	land.shape(land,Vector3(0,-.61,-102),Vector3(28.04,1.2,120.04),"2c2a2c").name = "AshRoad"

func stones(land,rng: RandomNumberGenerator):
	var tones := ["6b6878","5a5868","74707e","625c68"]
	var z := -51.
	while z>-134.:
		for side in [-1,1]:
			for column in 5:
				var at := Vector3(side*(3.7+column*2.05)+rng.randf_range(-.4,.4),0,z+rng.randf_range(-.5,.5))
				var skip := rng.randf()<.3+.07*column
				var tall := rng.randf_range(.75,1.35)
				var wide := rng.randf_range(.56,.82)
				var tone: String = tones[rng.randi()%4]
				var lean := Vector3(rng.randf_range(-.16,.16),rng.randf_range(-.3,.3),rng.randf_range(-.14,.14))
				var style := rng.randi()%7
				if skip or at.distance_to(TREE)<3.2 or marked(at):
					continue
				var turn := Basis.from_euler(lean)
				var put := func(offset: Vector3,size: Vector3,kind,extra:=Basis.IDENTITY):
					var part = land.shape(land,at+turn*offset,size,tone,kind)
					part.basis = turn*extra*Basis.from_scale(size)
				if style==6:
					# A cross, for those who were somebody.
					put.call(Vector3(0,tall*.62,0),Vector3(.17,tall*1.35,.15),"box")
					put.call(Vector3(0,tall*.95,0),Vector3(.72,.16,.15),"box")
				elif style==5:
					# Broken slab, its upper half on the ground.
					put.call(Vector3(0,tall*.22,0),Vector3(wide,tall*.46,.17),"box")
					var half = land.shape(land,at+Vector3(.2,.08,.62),Vector3(wide,.15,tall*.5),tone)
					half.rotation = Vector3(.06,lean.y*3.,.05)
				else:
					put.call(Vector3(0,tall*.4,0),Vector3(wide,tall*.82,.17),"box")
					put.call(Vector3(0,tall*.8,0),Vector3(wide,.17,wide*(.95 if style%2 else .6)),1,Basis(Vector3.RIGHT,PI/2.))
				# The heap of earth in front of it.
				if style<5:
					var heap = land.shape(land,at+Vector3(0,.0,.95),Vector3(.95,.34,1.9),"2f2a2c","sphere")
					heap.rotation.y = lean.y
		z -= 2.7

func marked(at: Vector3) -> bool:
	for grave in town.GRAVES:
		if at.distance_to(grave)<1.9:
			return true
	return false

func ramparts(land):
	for side in [-1,1]:
		for i in 5:
			var x: float = side*(3.9+i*3.4)
			land.shape(land,Vector3(x,3.1,-153),Vector3(3.5,6.2,2.4),"515164")
			land.shape(land,Vector3(x,6.35,-153),Vector3(3.6,.35,2.8),"454256")
			for j in 2:
				land.shape(land,Vector3(x-.85+j*1.7,6.95,-152.2),Vector3(.85,.95,.7),"49576c")
			land.shape(land,Vector3(x+side*.9,1.8,-151.6),Vector3(.7,3.6,.7),"454256",.7)
		land.shape(land,Vector3(side*2.5,4.4,-152.6),Vector3(1.9,8.8,3.2),"454256")
		land.shape(land,Vector3(side*2.5,8.95,-152.6),Vector3(2.4,.4,3.7),"646072")
		land.shape(land,Vector3(side*2.5,10.5,-152.6),Vector3(2.5,2.8,2.5),"393748",0)
		land.lamp(Vector3(side*2.4,0,-149.9))
	land.shape(land,Vector3(0,6.1,-152.8),Vector3(3.4,3.2,2.2),"515164")
	# A faceless king over the door.
	land.shape(land,Vector3(0,5.7,-151.5),Vector3(1.05,1.4,.5),"74707e","sphere")
	for i in 5:
		var spike = land.shape(land,Vector3(-.46+i*.23,6.55+.12*(2-absi(i-2)),-151.5),Vector3(.16,.6,.16),"9a7554",0)
		spike.rotation.z = (2-i)*.12

# Batches that need the shared grain texture. Called at the end of landscaping.
func plant(land,wilds,grass: ArrayMesh,grain: Texture2D):
	var rng := RandomNumberGenerator.new()
	rng.seed = 909
	var bark := ShaderMaterial.new()
	bark.shader = preload("res://charred.gdshader")
	bark.set_shader_parameter("grain",grain)
	bark.set_shader_parameter("player_chest",Vector3.ZERO)
	ash = bark
	var kinds := [snag(wilds,1),snag(wilds,2)]
	var lots := {}
	for i in 230:
		var side := -1. if i%2 else 1.
		var x := side*(rng.randf_range(14.,24.) if i%5 else rng.randf_range(5.6,12.6))
		var at := Vector3(x,-.05,rng.randf_range(-149.,-45.))
		at.y += land.terra.at(at.x,at.z)
		var size := rng.randf_range(.78,1.35)
		if absf(x)>13.5 and land.terra.track(x,at.z)>.02:
			# The ways into the ash lands stay open.
			continue
		if at.distance_to(TREE)<5. or (absf(x)<13.5 and (at.z<-126. or crowded(at))):
			continue
		if absf(x)<13.5:
			land.blockers.append(Vector3(at.x,.55*size,at.z))
		var slot := Vector2i(floori(at.z/24.),i%2)
		if not lots.has(slot):
			lots[slot] = []
		lots[slot].append(Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3.ONE*size),at))
	for slot in lots:
		wilds.batch(land,kinds[slot.y],lots[slot],66,true,0,bark)
	# The tree of small bells, one for every name nobody rings any more.
	land.blockers.append(Vector3(TREE.x,1.5,TREE.z))
	wilds.batch(land,snag(wilds,3),[Transform3D(Basis.from_scale(Vector3(1.75,1.35,1.75)),TREE)],90,true,0,bark)
	var bell := bell_mesh()
	var brass := StandardMaterial3D.new()
	brass.albedo_color = Color("a8713a")
	brass.metallic = .8
	brass.roughness = .42
	brass.emission_enabled = true
	brass.emission = Color("3a1d08")
	var bells := []
	for i in 34:
		var turn := i*2.4
		var out := 1.1+2.7*sqrt((i+.5)/34.)
		bells.append(Transform3D(Basis(Vector3.UP,turn).scaled(Vector3.ONE*rng.randf_range(.7,1.25)),TREE+Vector3(sin(turn)*out,rng.randf_range(2.3,4.7),cos(turn)*out)))
	wilds.batch(land,bell,bells,60,false,0,brass)
	# Thin, dead grass.
	var straw: ShaderMaterial = land.wind.duplicate()
	straw.set_shader_parameter("ash",1.)
	for start in range(-150,-44,12):
		var tufts := []
		for i in 210:
			var x := rng.randf_range(-15.,15.)
			var at := Vector3(x,-.03,start+rng.randf()*12.)
			var edge := absf(x-.62*sin(at.z*.27))
			var size := rng.randf_range(.5,1.35)*minf(1.,edge*.4)
			if edge<1.7 or sin(at.x*.9)*sin(at.z*.7)<-.25:
				continue
			tufts.append(Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3.ONE*size),at))
		wilds.batch(land,grass,tufts,28,false,0,straw,start+6)
	court.hang(land,wilds,grain)
	gates(land)
	keep(land,grain)
	tower.plant(land,wilds,grain)
	land.isle.plant(land,wilds,grain,self)
	land.sea.plant(land,wilds,grain)
	for realm in land.realms:
		realm.plant(land,wilds,grain)
	cinders(land)

func crowded(at: Vector3) -> bool:
	for camp in CAMPS:
		if at.distance_to(camp[0])<4.6:
			return true
	return false

func snag(wilds,seed_value: int) -> ArrayMesh:
	var tree := RandomNumberGenerator.new()
	tree.seed = 60+seed_value
	wilds.st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var top := 6.4+seed_value*.5
	var spine := []
	var girth := []
	for i in 7:
		var t := i/6.
		spine.append(Vector3(.34*sin(t*4.+seed_value)*t,-.1+top*t,.3*cos(t*3.7+seed_value)*t-.3*t))
		girth.append([.55,.36,.3,.25,.18,.1,.012][i])
	wilds.limb(spine,girth,8)
	for i in 13:
		var h := .26+.052*i
		var root: Vector3 = spine[floori(h*6.)].lerp(spine[mini(6,floori(h*6.)+1)],fmod(h*6.,1.))
		var out := Vector3.FORWARD.rotated(Vector3.UP,i*2.4+tree.randf_range(-.4,.4))
		var reach := lerpf(2.7,.8,h)*tree.randf_range(.65,1.15)
		var knee := root+out*reach*.5+Vector3.UP*reach*tree.randf_range(.12,.35)
		var tip := knee+out.rotated(Vector3.UP,tree.randf_range(-.7,.7))*reach*.55+Vector3.UP*reach*tree.randf_range(.1,.6)
		var thick := lerpf(.13,.045,h)
		wilds.limb([root,knee,tip],[thick,thick*.62,.006],4)
		for j in 2:
			var twig := knee.lerp(tip,.25+.4*j)
			wilds.limb([twig,twig+out.rotated(Vector3.UP,1.1 if j else -1.)*reach*.33+Vector3.UP*reach*.2],[thick*.34,.004],3)
	return wilds.st.commit()

func bell_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings := [Vector2(.004,1.6),Vector2(.004,.17),Vector2(.05,.16),Vector2(.075,.07),Vector2(.09,-.04),Vector2(.125,-.1),Vector2(.105,-.1)]
	for i in rings.size()-1:
		for k in 8:
			for corner in [Vector2i(0,0),Vector2i(0,1),Vector2i(1,0),Vector2i(1,0),Vector2i(0,1),Vector2i(1,1)]:
				var a: float = TAU*(k+corner.x)/8.
				var ring: Vector2 = rings[i+corner.y]
				st.set_normal(Vector3(sin(a),.25,cos(a)).normalized())
				st.add_vertex(Vector3(sin(a)*ring.x,ring.y,cos(a)*ring.x))
	return st.commit()

func gates(land):
	portal = leaf_pair(land,Vector3(0,0,-43.85),2.42,4.55)

# Two hinged leaves of nailed planks.
static func leaf_pair(land,at: Vector3,half: float,tall: float) -> Node3D:
	var root := Node3D.new()
	land.add_child(root)
	root.position = at
	var step := half*.14
	for side in [-1,1]:
		var leaf := Node3D.new()
		root.add_child(leaf)
		leaf.position.x = side*half
		var parts := [SurfaceTool.new(),SurfaceTool.new()]
		var block := func(i: int,where: Vector3,size: Vector3):
			var box := BoxMesh.new()
			box.size = size
			parts[i].append_from(box,0,Transform3D(Basis.IDENTITY,where))
		for i in 7:
			block.call(0,Vector3(-side*step*(.53+i),tall*.5,0),Vector3(step*.94,tall,.16))
		for height in [.11,.35,.835]:
			for face in [-1,1]:
				block.call(1,Vector3(-side*step*3.24,tall*height,face*.12),Vector3(half*.89,.12,.1))
		for i in 2:
			var wood := StandardMaterial3D.new()
			wood.albedo_color = Color("7d5f3c")
			wood.metallic = .7*i
			wood.roughness = .85-.35*i
			if i==0:
				wood.albedo_texture = preload("res://assets/characters/staff_color.webp")
				wood.uv1_triplanar = true
				wood.uv1_scale = Vector3(.5,.5,.5)
				wood.albedo_color = Color("b08a80")
			var mesh := MeshInstance3D.new()
			mesh.mesh = parts[i].commit()
			mesh.material_override = wood
			mesh.visibility_range_end = 60.
			leaf.add_child(mesh)
	return root

# The citadel, visible from the whole valley. One mesh without fog.
func keep(land,grain: Texture2D):
	var st := SurfaceTool.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var lights := SurfaceTool.new()
	var block := func(kind,at: Vector3,size: Vector3,turn:=0.):
		var mesh: Mesh
		if kind is String:
			mesh = BoxMesh.new()
		else:
			var c := CylinderMesh.new()
			c.top_radius = float(kind)*.5
			c.radial_segments = 9
			c.rings = 0
			c.height = 1.
			mesh = c
		st.append_from(mesh,0,Transform3D(Basis(Vector3.UP,turn).scaled_local(size),at))
	var crags := []
	for i in 4:
		# Indexed, like the primitives it is merged with.
		var cut := SurfaceTool.new()
		cut.create_from(preload("res://wilds.gd").new().peak_mesh(40+i),0)
		cut.index()
		crags.append(cut.commit())
	for i in 21:
		var a: int = i-10
		var h := 58.-absf(a)*2.6+11.*sin(i*4.1)
		st.append_from(crags[i%4],0,Transform3D(Basis(Vector3.UP,i*1.3).scaled_local(Vector3(46,h,40)),Vector3(a*15.,h*.32-6.,10.*cos(i*2.7))))
	# Towers climb towards the first bell.
	for i in range(-4,5):
		var rise := 30.+15.*exp(-i*i*.22)
		var tall: float = [50.,27.,34.,20.,24.][absi(i)]
		var x := i*9.4+(1.6 if i%2 else 0.)
		block.call(.84,Vector3(x,rise+tall*.5-14.,6.),Vector3(8.,tall,8.))
		block.call(1.06,Vector3(x,rise+tall-14.,6.),Vector3(8.6,2.2,8.6))
		block.call(0,Vector3(x,rise+tall-7.5 if i else rise+tall-2.,6.),Vector3(8.,12. if i else 25.,8.))
		if i<4:
			block.call("box",Vector3(x+4.7,rise+1.,7.),Vector3(10.,20.,3.4))
		for j in 5:
			var pane := BoxMesh.new()
			pane.size = Vector3(.62,1.7,.3)
			lights.append_from(pane,0,Transform3D(Basis.IDENTITY,Vector3(x+rng.randf_range(-2.4,2.4),rise+tall*rng.randf_range(.2,.86)-12.,10.3)))
	# The open belfry of the main tower.
	var glow := SphereMesh.new()
	glow.radius = 1.7
	glow.height = 4.6
	lights.append_from(glow,0,Transform3D(Basis.IDENTITY,Vector3(0,75.,10.2)))
	for part in [st,lights]:
		var node := MeshInstance3D.new()
		node.name = "Keep" if part==st else "KeepLights"
		node.mesh = part.commit()
		var mat := ShaderMaterial.new()
		mat.shader = preload("res://keep.gdshader")
		mat.set_shader_parameter("grain",grain)
		mat.set_shader_parameter("lit",part==lights)
		node.material_override = mat
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.position = Vector3(0,-6,-300)
		node.scale = Vector3.ONE*1.16
		land.add_child(node)

func cinders(land):
	embers = CPUParticles3D.new()
	embers.name = "Cinders"
	embers.emitting = false
	embers.amount = 46
	embers.lifetime = 5.
	embers.preprocess = 3.
	embers.local_coords = false
	embers.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	embers.emission_box_extents = Vector3(11,2.6,11)
	embers.direction = Vector3(.5,1,.2)
	embers.spread = 60.
	embers.gravity = Vector3(.25,.12,.08)
	embers.initial_velocity_min = .1
	embers.initial_velocity_max = .55
	embers.scale_amount_min = .035
	embers.scale_amount_max = .1
	var fade := Gradient.new()
	fade.set_color(0,Color(1.,.62,.25,0.))
	fade.add_point(.2,Color(1.,.55,.2,1.))
	fade.add_point(.7,Color(.95,.3,.1,.9))
	fade.set_color(fade.get_point_count()-1,Color(.35,.3,.3,0.))
	embers.color_ramp = fade
	embers.mesh = preload("res://hearth.gd").mote()
	embers.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	land.add_child(embers)
