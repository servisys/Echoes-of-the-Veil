extends RefCounted

# The slow fight: a trial of another rhythm, opened with ?prova=scontro. The
# weapon strikes the chosen enemy by itself, everything else costs energy and
# is a decision: open cracks with Colpo and burst them with Eco, keep enough to
# dodge, save the interruption for the chant that matters. While "on" is false
# nothing here is reached and the game keeps its own fight.
const Foe = preload("res://duelist.gd")
const Hud = preload("res://duel_hud.gd")
const Lore = preload("res://duel_lore.gd")
const Mate = preload("res://duel_mate.gd")
const Foley = preload("res://foley.gd")
const Tactics = preload("res://tactics.gd")
const FIRST := 8000
const FULL := 100.
# Energy a second, in a fight and out of it, and for each blow of the weapon.
const EASE := 26.
const GAIN := 8.
# Blows and arts have the prices of the class, in duel_lore.gd.
const COST := {KEY_J:0.,KEY_K:0.,KEY_L:20.,KEY_V:0.,KEY_5:0.,KEY_6:0.,KEY_7:0.,KEY_8:0.,KEY_9:0.,KEY_5+5:0.,KEY_5+6:0.}
# Pause that every deliberate blow imposes on the next one.
const PACE := 1.4
# After an art the next blow comes sooner, to profit from it.
const BRIEF := .8
const RHYTHM := 2.1
# A key pressed a little early waits for its moment.
const EARLY := .45
const WEIGHT := {"auto":.5,"heavy":1.1,"echo":1.}
# A blow on whoever has just been interrupted or dodged.
const ANSWER := 1.5
const CRACKS := 3
# What Eco adds for no crack, one, two and three. Patience is what pays.
const BURST := [0,20,60,140]
const HOLLOW := .5
# Colpo on an enemy who has no room for another crack.
const WASTE := .6
# Every blow on an enemy who stands still.
const STILL := 1.5
const HELD := 3.
# Good uses after which an ability is no longer explained on screen.
const LEARNT := 3
const FADE := 16.
const ECHO_REST := 10.
const DODGE_REST := 6.
const BREAK_REST := 12.
const BREAK_REACH := 8.
const CALM := 3.
const MENDING := 7.
# Place, who waits there and what the place teaches.
const PACKS := [
	[Vector3(1.5,0,-64),["svuotato"],"Tre volte %s, poi %s"],
	[Vector3(-2,0,-84),["svuotato","prefica"],"La Prefica guarisce il compagno • Chi colpisci per primo?"],
	[Vector3(2,0,-106),["becchino"],"Il Becchino • Conserva Interrompi per il Nome sepolto"],
	[Vector3(0,0,-132),["giurato"],"Il Giurato • Sotto metà vita giura di nuovo: spezza quel canto"]]
# Bars of life, energy and class resource, on a phone and on a computer.
const WIDE := 270.
const NARROW := 224.
const HOME := Vector3(0,0,-52)
var on := false
# The tactical combat of war.gd, which stands on this one.
var tactical := false
# The second blow reaches the chosen enemy only.
var narrow := false
# "classico" keeps the fight of this file in the whole solo game.
static var style := ""
const CHOICE := "user://combattimento.cfg"

static func classic() -> bool:
	var chapter: String = preload("res://lapidi.gd").trial()
	if chapter in ["tattica","banco"]:
		return false
	if not style:
		var data := ConfigFile.new()
		style = "classico" if data.load(CHOICE)==OK and data.get_value("combattimento","stile","")=="classico" else "tattico"
	return style=="classico" or chapter in ["scontro","classi"]

# From the next opening of the world.
static func prefer(id: String):
	style = id
	var data := ConfigFile.new()
	data.set_value("combattimento","stile",id)
	data.save(CHOICE)

# The trial of ?prova=scontro, with its own road and nothing to save.
var trial := false
# ?prova=classi: the same road with a grown character, its path and, if one
# wants, an evolution.
var whole := false
# How many times abilities have been presented to this character, and the
# enemies fallen since the last time.
var lessons := 0
var slain := 0
# The page that explains this way of fighting has been shown.
var welcomed := false
var rested := false
var energy := FULL
var gcd := 0.
var swing := 0.
var calm := 0.
var mending := 0.
var kind := ""
var fighting := false
var early := 0
var patience := 0.
var beaten := []
var clock := 0.
var falls := 0
var broken := 0
# Prices of this class. Abilities already presented, by name.
var prices := {}
var seen := {}
# Good uses in a row, and good uses and all uses for the page at the end.
var skill := {}
var tally := {}
var advised := 0
var reason := ""
# Seconds before the page that presents the next abilities.
var due := 0.
var shielded := 0.
var ambush := false
var scolded := 0.
# Wounds that a shield still takes, and how long it lasts.
var shell := 0.
var lasting := 0.
# A spell being cast: key, seconds left, all of them, whether it was the moment.
var casting := {}
var shots := []
# The squire of the healer, and whether the hero is taking the blows for him.
# In a group it is the member who is worse off, see party_duel.gd.
# Height on the screen from which the list of effects may start.
var below := 0.
var mate
var ahead := false
# The weapon asked for by hand, and something to break within its reach.
var wanted := 0.
var near_ := false
var told := {}
var hud: Hud
# Isola: seconds before it can be asked again, and since the last chant.
var apart_wait := 0.
var silence := 9.
# The page about the duties of the enemies has been read.
var briefed := false

# ------------------------------------------------------------- the trial

func open(g):
	trial = true
	start(g)
	g.path.owned[0] = true
	# No horse in a fight.
	g.ride.told = false
	g.ride.news = true
	# The weapon of the class, not one found on the way.
	g.loot.worn[0] = -1
	# What the trial starts with is not a reward.
	g.battle_bar.last_xp = g.path.xp()
	restart(g)

# From here on the whole solo game fights at this pace. Co-op never does.
func start(g):
	on = true
	g.encounter.modulate.a = 0.
	hud = screen()
	hud.setup(g)

func screen() -> Hud:
	return Hud.new()

# A character out of the roster, or one of the chapters on trial.
func begin(g,data):
	start(g)
	var count = data.get_value("duel","lessons",0) if data else 0
	lessons = clampi(count,0,PACKS.size()) if count is int else 0
	var known_ = data.get_value("duel","skill",{}) if data else {}
	if known_ is Dictionary:
		for id in known_:
			if id is String and known_[id] is int:
				skill[id] = known_[id]
	briefed = data.get_value("duel","briefed",false)==true if data else false
	if lessons:
		welcomed = true
	elif g.path.level()>1 or g.stage>1:
		# Whoever has already come far keeps everything in hand.
		lessons = PACKS.size()

func store(data: ConfigFile):
	# Not before the first page: until then it still has to be shown.
	data.set_value("duel","lessons",lessons if welcomed else 0)
	data.set_value("duel","skill",skill)
	data.set_value("duel","briefed",briefed)

# Once the opening curtain is gone, which closes every page behind it.
func welcome(g):
	if not trial:
		return
	offer(g,"SCONTRO DI PROVA","Tocca un nemico: l’arma lo colpisce da sola. Le abilità le scegli tu, e ognuna ha il suo momento.\n\nArma colpisce da vicino e rompe casse e giare. Con chi vuoi combattere?")

# A page with the groups of classes, and then the classes of one, to begin or
# to begin again.
func offer(g,title: String,story: String):
	var rows := []
	for id in Lore.Vocations.GROUPS:
		rows.append([Lore.Vocations.GROUPS[id][0]+"\n"+", ".join(Lore.Vocations.group(id).map(func(v): return Lore.Vocations.page(v).name.trim_prefix("Signore del ").get_slice(" ",0))),offer_group.bind(g,id,title,story)])
	g.land.road.sheet(g,title,story,rows)

func offer_group(g,group: String,title: String,story: String):
	var rows := []
	for id in Lore.Vocations.group(group):
		var p: Dictionary = Lore.Vocations.page(id)
		rows.append([p.name+"\n"+p.duel.role,(paths if whole else choose).bind(g,id)])
	rows.append(["Altri mestieri",offer.bind(g,title,story)])
	g.land.road.sheet(g,Lore.Vocations.GROUPS[group][0].to_upper(),"Con chi vuoi combattere?",rows)
	# Three in a row: the words need the height.
	var grid: GridContainer = g.panel.find_children("*","GridContainer",true,false)[0]
	grid.columns = 3

func paths(g,id: String):
	var rows := []
	var p: Dictionary = Lore.Vocations.page(id)
	for spec in p.specs:
		rows.append([p.specs[spec].name+"\n"+p.specs[spec].role,evolutions.bind(g,id,spec)])
	g.land.road.sheet(g,p.name.to_upper(),"\n".join(p.specs.values().map(func(s): return "%s: %s"%[s.name,s.text])),rows)

func evolutions(g,id: String,spec: String):
	var rows := [["Nessuna",grown.bind(g,id,spec,"")]]
	for rise in g.Path.Evolutions.ALL:
		rows.append([g.Path.Evolutions.page(rise).name.replace("zagiu","za-\ngiu"),grown.bind(g,id,spec,rise)])
	g.land.road.sheet(g,"UN’EVOLUZIONE?","Nel gioco si scoprono viaggiando. Qui le puoi provare.",rows)
	var grid: GridContainer = g.panel.find_children("*","GridContainer",true,false)[0]
	grid.columns = 4

func grown(g,id: String,spec: String,rise: String):
	g.path.renown = 30
	g.path.choose(id)
	g.path.follow(spec)
	g.path.risen = [rise] if rise else []
	g.path.evolve(rise)
	choose(g,id)

func choose(g,id: String):
	g.path.choose(id)
	g.craft.sync(g)
	g.close()
	tally = {}
	lessons = 0
	restart(g)
	g.refresh()
	lesson(g)

# Again from the pack that won, with what has been learnt.
func retry(g,done: int):
	g.close()
	restart(g,done)

# ------------------------------------------------------------ learning

func label(g,key: int) -> String:
	return Lore.title(g,key)

# The way the class fights now: role, reach, strength, rhythm (duel_lore.gd).
func role(g) -> Dictionary:
	return Lore.stance(g)

# Whether the ordered screen is in use: see war.gd.
func neat(_g) -> bool:
	return false

# Seconds between two blows of the weapon.
func rhythm(g) -> float:
	return role(g).rhythm/(1.+.5*(g.craft.c.worth("haste") if g.craft.active else 0.))

func far(g) -> bool:
	# A body changed by an art may bring a caster near.
	return role(g).far>0. and not g.forms.beast() and not (g.craft.active and g.craft.length>0. and g.craft.length<4.5)

# How near an enemy has to be for the second blow, and for Interrompi.
func burst_reach(g) -> float:
	return role(g).far if far(g) else g.echo_radius()

func reach_far(g) -> float:
	return role(g).far

func voice(g) -> float:
	return role(g).far if far(g) else BREAK_REACH

# Fights still to be won before an ability is taught, 0 for the first enemy met.
func wins(g,key: int) -> int:
	var step := PACKS.size()-2
	for i in PACKS.size():
		if key in Lore.steps(g)[i]:
			step = i
	return step+1-maxi(lessons,1)

func known(g,key: int) -> bool:
	if key in [KEY_8,KEY_9,Lore.NEW0,Lore.NEW1]:
		# The arts of the path, of the evolution and of the masters are explained where they are
		# chosen, and wait only for the beginner's lessons to be over.
		return trial or lessons>=PACKS.size()-1
	if key==KEY_U or not (COST.has(key) or key==KEY_H):
		return true
	if trial:
		return seen.has(Lore.shown(g,key))
	if worldly(g,key):
		return true
	for step in lessons:
		if key in Lore.steps(g)[step]:
			return true
	return false

# What comes into play with the pack that waits.
func lesson(g):
	var fresh := []
	# Changing class changes the names, so what came before is looked at again.
	lessons = mini((beaten.size() if trial else lessons)+1,PACKS.size())
	for step in range(0 if trial else lessons-1,lessons):
		for key in Lore.steps(g)[step]:
			if not trial or not known(g,key):
				fresh.append(key)
				seen[Lore.shown(g,key)] = true
	if not fresh.is_empty():
		hud.teach(Lore.heading(g,lessons-1),fresh,Lore.intro(g) if KEY_J in fresh else "")

func learnt(g,key: int) -> bool:
	return skill.get(label(g,key),0)>=LEARNT

# Counts a use, and says once in a while why it was a poor one.
func judge(g,key: int,apt: String):
	var id := label(g,key)
	if not tally.has(id):
		tally[id] = [0,0]
	tally[id][1] += 1
	if apt:
		tally[id][0] += 1
		skill[id] = skill.get(id,0)+1
		return
	# A poor use brings the explanation back.
	skill[id] = mini(skill.get(id,0),1)
	if scolded>0. or not fighting:
		return
	scolded = 5.
	var f = g.battle_bar.current()
	match key:
		KEY_J: g.say("Le crepe sono già tre • Ora serve "+label(g,KEY_K))
		KEY_K: g.say("%s con %d crepe su 3 • Prima aprile con %s"%[label(g,KEY_K),f.cracks if f else 0,label(g,KEY_J)])
		KEY_L: g.say("Schiva sprecata • Serve quando la terra brucia sotto di te")
		_: g.say("%s • Il suo momento: %s"%[id,Lore.when(g,key)])

func report() -> String:
	var parts := []
	for id in tally:
		parts.append("%s %d su %d"%[id,tally[id][0],tally[id][1]])
	return "Al momento giusto:  "+"   •   ".join(parts) if not parts.is_empty() else ""

func counsel(g):
	advised = 0
	reason = ""
	if fighting and not g.panel:
		var tip := Lore.advise(g)
		advised = tip[0]
		reason = tip[1]
		if advised and learnt(g,advised):
			reason = ""

func restart(g,done:=0):
	lessons = done
	for key in g.foes.keys():
		if key>=FIRST:
			g.land.road.remove(g,key)
	g.cancel_motion()
	g.impact.clear()
	g.battle_bar.clear()
	g.hero.position = HOME if done==0 else Vector3(0,0,PACKS[done][0].z+13.)
	if mate:
		mate.leave()
	mate = Mate.new(g) if Lore.healer(g) else null
	g.yaw = 0.
	g.facing = Vector3.FORWARD
	g.hero.rotation.y = 0.
	g.health = 100
	g.satchel.tonics = 3
	g.satchel.wait = 0.
	g.riposte = 0.
	g.echo = 0.
	g.dash = 0.
	g.parry_wait = 0.
	g.arts.second = 0.
	g.arts.blood = 0.
	g.battle_bar.cooldown = 0.
	energy = FULL
	gcd = 0.
	swing = 0.
	early = 0
	fighting = false
	beaten = range(done)
	due = 0.
	shielded = 0.
	shell = 0.
	hush()
	ambush = false
	price(g)
	if done==0:
		clock = 0.
		broken = 0
	for p in range(done,PACKS.size()):
		var crowd: Array = PACKS[p][1]
		for i in crowd.size():
			var place: Vector3 = PACKS[p][0]+Vector3(2.6*i,0,-2.4*i)
			var foe := Foe.new(g.land,FIRST+p*10+i,crowd[i],place,p*3+i,p)
			g.foes[foe.key] = foe
			g.remaining[foe.key] = foe.vital

func fell(g,foe):
	var left: Array = g.foes.values().filter(func(f): return f.get("pack")==foe.pack)
	if not left.is_empty():
		return
	beaten.append(foe.pack)
	if beaten.size()<PACKS.size():
		g.say("Vittoria • Riprendi fiato")
		due = 2.2
		return
	var time := "%d:%02d"%[int(clock)/60,int(clock)%60]
	g.get_tree().create_timer(3.).timeout.connect(func():
		if beaten.size()==PACKS.size() and not g.panel:
			offer(g,"IL GIURATO È CADUTO","Tempo in combattimento %s   •   Cadute %d\n%s\n\nVuoi rifarlo con un’altra classe?"%[time,falls,report()]))

# The most a single blow may take: the tactical fight has its own rule.
func most(_g,_f,damage: int) -> int: return damage

func lost(g,by: String):
	falls += 1
	var done := beaten.size()
	var words := report()
	restart(g,done)
	g.land.road.sheet(g,"SEI CADUTO",("L’ultimo colpo era di: %s.\n%s"%[by,words]).strip_edges(),[["Riprova questo scontro",retry.bind(g,done)],["Cambia classe",func(): offer(g,"SCONTRO DI PROVA","Con chi vuoi combattere?")]])

func rouse(g,pack: int):
	var fresh := false
	for foe in g.foes.values():
		if foe.get("pack")==pack and not foe.alert:
			foe.alert = true
			fresh = true
	if fresh:
		if not g.battle_bar.current():
			nearest(g)
		Foley.play(g.land,"draw",-4.,.85)
		g.say(PACKS[pack][2]%[label(g,KEY_J),label(g,KEY_K)] if pack==0 else PACKS[pack][2])

func forget(g,pack: int):
	for foe in g.foes.values():
		if foe.get("pack")==pack:
			foe.alert = false
			foe.wind = 0.
			foe.warning.hide()
			foe.actor.look.casting = -1.
			foe.cracks = 0
			foe.sworn = false
			foe.hurried = false
			foe.step_ = 0
			g.remaining[foe.key] = foe.vital
	g.say("Troppo lontano • Il nemico torna al suo posto e guarisce")

func nearest(g):
	var best := INF
	for foe in g.foes.values():
		var gap: float = foe.actor.position.distance_to(g.hero.position)
		if g.battle_bar.valid(foe) and engaged(g,foe) and gap<best:
			best = gap
			g.battle_bar.selected = foe.actor.get_instance_id()

# One heavy blow at a time, except for the mourner: she is the choice to make.
func turn(g,who) -> bool:
	if not on:
		return true
	for foe in g.foes.values():
		if foe!=who and foe.wind>0. and Tactics.together(who,foe):
			continue
		if foe!=who and foe.wind>0. and foe.get("folk")!="prefica" and who.get("folk")!="prefica" and engaged(g,foe):
			return false
	return true

# During a roll call the weapon stays still, like the voice.
func hushed(g) -> bool:
	for foe in g.foes.values():
		if foe.get("calling")==true and foe.wind>0. and g.near(foe.actor.position,16.):
			return true
	return false

# Whether an enemy is in the fight. The guardians of the valley and of the
# rooms below keep no alarm: they count while the hero is near, or once struck.
func engaged(g,foe) -> bool:
	if foe.get("sunk")==true or foe.get("fled")==true:
		return false
	var aware = foe.get("alert")
	return aware if aware is bool else foe.hunted or g.near(foe.actor.position,10.)

# ------------------------------------------- the enemies of the whole game

const TEMPO := .52
# How many blows a common enemy is worth, and how much it hurts. The first
# fights of a new character stay gentle.
const COMMON := 4.
const FIERCE := 2.3
const SUNG := 2.8
const SHARP := 1.3
const GENTLE := .85
# Seconds between two light blows, whoever gives them.
const JAB := 1.25
var jabbed := 0.
# Life in the slow fight of those whose numbers belong to another pace.
const BULK := {-5:520,-16:450,-30:1300,90:1500,-23:1600}
const BELOW := {-5:700,-16:600,-30:2300,-51:950,-52:880,-40:2600}

# How fast an enemy prepares and breathes. One outside the slow fight.
func pace(foe) -> float:
	return TEMPO*(1.4 if foe.hurry or foe.rage>0. else 1.) if on and foe.get("calling")!=true else 1.

# Seconds before the blow, as the player lives them.
func left(foe) -> float:
	return foe.wind if foe.singing() or foe.get("folk")!=null else foe.wind/pace(foe)

# How much of a wound counts. Lives stay as the saves know them.
func share(g,foe) -> float:
	if foe.get("folk")!=null:
		return 1.
	var full: float = g.encounter.full(g,foe)
	if foe.key<g.land.road.FIRST:
		return full/float((BELOW if foe.underworld else BULK).get(foe.key,full*2.))
	if Tactics.common(foe) and foe.get("breed")==null:
		return 1./COMMON
	full = g.Ranks.plain(foe,full)
	return 1./(2.1 if full<=260. else (1.7 if full<=700. else (1.25 if full<=2000. else .75)))

# Life as this fight counts it.
func life(g,foe) -> float:
	return g.remaining[foe.key]/share(g,foe)

func toll(g,foe,damage: int) -> int:
	foe.debt += damage*share(g,foe)
	var whole := int(foe.debt)
	foe.debt -= whole
	return whole

# The next heavy blow of an enemy: on the ground, or sung.
func compose(_g,foe,at: Vector3):
	foe.chant = ""
	foe.spell = 0
	if on and Tactics.compose(_g,foe):
		return
	foe.prepare(at)
	if not on or foe.get("calling")==true:
		return
	foe.swing = 0.
	foe.blows += 1
	var id = foe.kind if foe.get("kind")!=null else foe.key
	var song: Array = foe.song if foe.song else foe.CHANTS.get(id,[])
	if song and foe.blows%song[1]==0:
		foe.sing(song[0])

# A light blow between two heavy ones, never from everybody at once.
func jab(g,foe,gap: float) -> bool:
	if not on or foe.beat>0. or jabbed>0. or foe.get("calling")==true:
		return false
	jabbed = JAB
	foe.beat = 2.6
	if gap>4.5:
		# From afar it is a cold breath, and it does not miss.
		breath(g,foe.actor.position)
		return graze_or_mate(g,foe)
	foe.swing = foe.SWING
	return false

func swinging(g,foe,dt: float) -> bool:
	var had: float = foe.swing
	foe.swing = maxf(0.,had-dt)
	if foe.actor.get("hand")!=null and had==foe.SWING:
		foe.actor.hand = -foe.actor.hand if foe.actor.hand else 1
	if foe.actor.get("look"):
		foe.actor.pose(dt,0.,foe.swing,0.,0.)
	if had>foe.LANDING and foe.swing<=foe.LANDING and foe.actor.position.distance_to(prey(g))<=3.6*maxf(1.,foe.actor.scale.x):
		return graze_or_mate(g,foe)
	return false

func graze_or_mate(g,foe) -> bool:
	foe.light = true
	if guarded():
		mate.wound(g,maxi(1,int(foe.force_()*(foe.get("harm") if foe.get("harm")!=null else 16))))
		return false
	return true

# The end of a heavy blow: a chant reaches everywhere.
func landed(g,foe,hit: bool) -> bool:
	var sung: bool = foe.chant!=""
	if sung and foe.duty and not Tactics.finish(g,foe):
		return false
	if sung:
		g.impact.sparks(g.land,foe.actor.position+Vector3.UP,Color("ffd070"))
	if guarded() and (sung or foe.contains(mate.body.position)):
		mate.wound(g,int(foe.force_()*(foe.get("harm") if foe.get("harm")!=null else 18)))
	return sung or hit

# An art that one class has in another form here, in the columns of arts.gd
# and when to press it. Empty for the usual.
func own_art(_g,_slot: int) -> Array: return []

# Where an enemy goes while it waits its turn: [place, speed], see war.gd.
func post(_g,_foe,_aim: Vector3,_span: float,_arm: float) -> Array: return []

# Called for whoever falls outside the trial.
func slew(_g):
	slain += 1

func target(g) -> Vector3:
	for p in PACKS.size():
		if p not in beaten:
			return PACKS[p][0]
	return PACKS[-1][0]

func guide(g,q) -> String:
	if not trial:
		var foe = g.battle_bar.current()
		var hint := "Tocca un nemico per cambiare bersaglio"
		return q.step(g,"Scontro",foe.actor.position if foe else g.hero.position,60.,hint,hint,[],"Le crepe aperte con %s esplodono con %s. La barra d’oro si interrompe, la terra che brucia si lascia."%[label(g,KEY_J),label(g,KEY_K)])
	var chapter := "Scontro di prova • %d di %d"%[mini(beaten.size()+1,PACKS.size()),PACKS.size()]
	var tip := "Tocca un nemico per cambiare bersaglio" if fighting else "Raggiungi il prossimo nemico"
	return q.step(g,chapter,target(g),60. if fighting else 0.,tip,tip,[],"Un ritmo diverso: meno colpi, più decisioni. Il tuo salvataggio non cambia.")

# -------------------------------------------------------------- the hero

func cost(key: int) -> float:
	return prices.get(key,COST.get(key,0.))

# The class can change from one moment to the next, outside the trial.
func price(g):
	for key in [KEY_J,KEY_K]+Lore.CRAFTS:
		prices[key] = Lore.price(g,key)

func afford(key: int) -> bool:
	return energy>=cost(key)

# For the thumb controls: whether a press would do something.
func ready(g,key: int) -> bool:
	if worldly(g,key):
		return g.echo_available()
	if not afford(key) or not known(g,key):
		return false
	match key:
		KEY_K: return g.echo_available()
		KEY_L: return g.dash<=0.
		KEY_V: return g.parry_wait<=0. and singer(g)!=null or Tactics.spare(g)!=null
	return true

func refuse(g,key: int) -> bool:
	if not known(g,key):
		return true
	if afford(key):
		return false
	if fmod(clock,1.)<.5 or not told.has("energy"):
		told.energy = true
		g.say("Energia insufficiente • Ne servono %d"%int(cost(key)))
	return true

func pay(key: int,pause:=true):
	energy -= cost(key)
	if pause:
		gcd = PACE

# An art has just been used: what it does here besides its own effect.
func craft(g,key: int,apt: String):
	energy -= cost(key)
	gcd = BRIEF
	judge(g,key,apt)
	var f = g.battle_bar.current()
	if Lore.own(g,key):
		if f and g.craft.page(key-KEY_5).kind in ["apre","colpo"]:
			crack(g,f)
		return
	match g.arts.spec(g,key-KEY_5)[0]:
		"Fermezza": shielded = 1.7
		"Gelo":
			if f:
				f.root = maxf(f.root,HELD)
		"Radici":
			for id in g.arts.around(g,g.hero.position,6.):
				g.foes[id].root = maxf(g.foes[id].root,HELD)
		"Agguato": ambush = true
		"Grazia": g.battle_bar.cooldown = 5.
		"Fuoco": crack(g,f)
		"Lame":
			for wound in g.arts.wounds:
				if wound.has("cut"):
					crack(g,g.foes.get(wound.key))
		"Sifone":
			if f:
				g.heal(8*f.cracks)

func crack(_g,f,count:=1):
	if f:
		f.cracks = mini(CRACKS,f.cracks+count)
		f.fading = FADE

# Fermezza held against a heavy blow.
func absorbed(g,f):
	if shielded<=0. or f.get("light")==true:
		return
	shielded = 0.
	energy = minf(FULL,energy+35.)
	g.riposte = 3.
	g.heft.star(g.land,g.hero.position+Vector3.UP*1.3+g.facing*.6,Color("ffb074"),2.4)
	Foley.play(g.land,"parry",0.,.75)
	g.say("Parato • +35 energia, Risposta pronta")

# Colpo and Eco. True when the press has been used or is waiting.
func press(g,key: int):
	if g.ride.busy(g) or g.spirit:
		return
	if gcd>0. or g.strike>0. or g.roll>0.:
		if gcd<=EARLY:
			early = key
			patience = EARLY+.1
		return
	early = 0
	if key==KEY_K and not g.echo_available():
		return
	if worldly(g,key):
		# With nobody to strike it is the Echo the world listens to.
		launch(g,"echo",true)
		gcd = PACE*.5
		return
	if refuse(g,key):
		return
	var apt := Lore.moment(g,key)
	if key==KEY_J:
		var f = g.battle_bar.current()
		if not f:
			f = g.arts.aim(g,maxf(9.,reach_far(g)))
		if not f:
			return
		if not g.near(f.actor.position,reach(g,f)):
			g.say("Troppo lontano • Avvicinati")
			return
	elif far(g):
		var f = g.battle_bar.current()
		if not f:
			f = g.arts.aim(g,burst_reach(g))
		if not f:
			return
		if not g.near(f.actor.position,burst_reach(g)):
			g.say("Troppo lontano • Avvicinati")
			return
	apt = apt if apt or fighting else "inizio"
	var time: float = Lore.main_(g,key)[Lore.CAST]
	if time>0.:
		if g.travel().length()>.05:
			# The spell starts as soon as the feet stop.
			early = key
			patience = .8
			g.say("Fermati per lanciare "+label(g,key))
			return
		casting = {"key":key,"left":time,"time":time,"apt":apt,"foe":g.battle_bar.current().actor.get_instance_id()}
		gcd = time+.1
		g.hero.look.play("Cast",.06,3.)
		return
	release(g,key,apt)

# The chosen enemy stands where the weapon in the hand arrives.
func armed(g) -> bool:
	var f = g.battle_bar.current()
	return f!=null and g.near(f.actor.position,touch(g,f))

func touch(g,f) -> float:
	return maxf(g.melee_radius(),clampf(1.38*f.actor.scale.x,1.25,1.8)+1.2)

# The weapon, whatever the class. On an enemy it keeps the time of the blows
# that come by themselves, so it is never the better way to fight. Without one
# it strikes at once, and breaks what stands in front.
func arm(g):
	if g.ride.busy(g) or g.spirit or g.archive.inside(g) or g.roll>0. or g.strike>0. or not casting.is_empty():
		return
	if not armed(g):
		var close := 3.
		for foe in g.foes.values():
			if g.battle_bar.valid(foe) and foe.actor.position.distance_to(g.hero.position)<=minf(close,touch(g,foe)):
				close = foe.actor.position.distance_to(g.hero.position)
				g.battle_bar.selected = foe.actor.get_instance_id()
	if armed(g):
		wanted = rhythm(g)
		g.battle_bar.auto = true
		return
	var prop := wreck(g,2.6)
	if not prop.is_empty():
		var way: Vector3 = (prop.at-g.hero.position).slide(Vector3.UP)
		if way.length()>.05:
			g.align = false
			g.facing = way.normalized()
			g.turn_to(g.hero.position+g.facing)
	# No enemy is there to be struck, so nothing is chosen for this blow.
	var chosen: int = g.battle_bar.selected
	g.battle_bar.selected = 0
	launch(g,"auto",false)
	g.battle_bar.selected = chosen
	g.battle_bar.auto = chosen!=0

# The nearest thing that can be broken.
func wreck(g,gap: float) -> Dictionary:
	var best := {}
	for prop in g.land.debris.props:
		if prop.broken or absf(prop.at.z-g.hero.position.z)>gap:
			continue
		var far_: float = prop.at.distance_to(g.hero.position)
		if far_<=gap:
			best = prop
			gap = far_
	return best

# With no enemy about, the second blow is again the Echo of the story: it
# costs nothing and keeps the name that people and quests use for it.
func worldly(g,key: int) -> bool:
	return key==KEY_K and not fighting and not within(g,burst_reach(g))

func within(g,gap: float) -> bool:
	for foe in g.foes.values():
		if g.battle_bar.valid(foe) and g.near(foe.actor.position,gap):
			return true
	return false

# The blow leaves: with the weapon from near, through the air from afar.
func release(g,key: int,apt: String):
	var what := "heavy" if key==KEY_J else "echo"
	if far(g):
		shoot(g,g.battle_bar.current(),what)
	else:
		launch(g,what,key==KEY_K)
	if key==KEY_K:
		g.echo = maxf(ECHO_REST*.4,ECHO_REST-g.craft.book.spared("burst")) if g.craft.active and g.craft.book else ECHO_REST
	judge(g,key,apt)
	pay(key)

func cast(g,dt: float):
	if casting.is_empty():
		return
	var f = g.battle_bar.current()
	if g.travel().length()>.05 or g.roll>0. or not f or f.actor.get_instance_id()!=casting.foe:
		casting = {}
		gcd = 0.
		g.hero.look.action = 0.
		g.say("Lancio interrotto")
		return
	g.arts.face(g,f)
	g.hero.look.action = .3
	casting.left -= dt
	if casting.left<=0.:
		var done := casting
		casting = {}
		release(g,done.key,done.apt)
		# The time of the pause has gone into the spell.
		gcd = .15

func hush():
	for shot in shots:
		if is_instance_valid(shot.node):
			shot.node.queue_free()
	shots = []
	casting = {}

# A light that flies to the enemy and wounds when it gets there.
func shoot(g,f,what: String):
	if not f:
		return
	g.arts.face(g,f)
	var main: Array = Lore.main_(g,KEY_K if what=="echo" else KEY_J)
	var special := what=="echo"
	var power: int = g.path.damage(special,g.stage)+g.loot.bonus(g,"eco" if special else "colpo")+g.arts.fury(g)
	var counter: bool = what=="heavy" and g.riposte>0.
	if what=="heavy":
		power += 8
		# A spell that takes time is worth more than one thrown while walking.
		power = int(power*(1.25 if main[Lore.CAST]>0. else 1.))
	if counter:
		power += g.reprisal()
		g.riposte = 0.
	var charged: bool = special and g.resonance>0.
	if charged:
		power += 12
		g.resonance = 0.
	if special:
		# What the world and the gifts of the hero answer to an Echo.
		power += g.resound()
	kind = what
	power = weigh(g,power,counter)
	kind = ""
	var from: Vector3 = g.hero.position+Vector3.UP*1.5+g.facing*.7
	var gap: float = from.distance_to(f.actor.position)
	var wisp: Node3D = g.arts.wisp(g,from,Color(main[2]),{"auto":.45,"heavy":.8,"echo":1.3}[what])
	shots.append({"node":wisp,"from":from,"key":f.key,"left":gap/26.,"time":gap/26.,"what":what,"power":power,"counter":counter,"charged":charged})
	if what!="auto":
		g.hero.look.play("Cast",.06,3.)
		g.hero.look.action = .45
		Foley.play(g.land,"echo",-3. if special else -9.,.8 if special else 1.35)
	else:
		Foley.play(g.land,"echo",-16.,1.8)

func fly(g,dt: float):
	for shot in shots.duplicate():
		var f = g.foes.get(shot.key)
		if not f or not is_instance_valid(shot.node):
			if is_instance_valid(shot.node):
				shot.node.queue_free()
			shots.erase(shot)
			continue
		shot.left -= dt
		var goal: Vector3 = f.actor.position+Vector3.UP*1.3*f.actor.scale.y
		shot.node.position = shot.from.lerp(goal,clampf(1.-shot.left/shot.time,0.,1.))
		if shot.left>0.:
			continue
		shots.erase(shot)
		shot.node.queue_free()
		var caught := [shot.key]
		var wide: float = Lore.main_(g,KEY_K)[Lore.FX].get("splash",0.) if shot.what=="echo" else 0.
		if wide>0.:
			for key in g.arts.around(g,f.actor.position,wide):
				if key!=shot.key and not Tactics.apart(g.foes[key]):
					caught.append(key)
		for key in caught:
			land(g,key,shot)

func land(g,key: int,shot: Dictionary):
	var f = g.foes.get(key)
	if f==null:
		return
	var look = g.hero.look
	var held: float = look.pause
	look.move = ""
	look.ending = ""
	g.resolve_contact({"echo":shot.what=="echo","charged":false,"payload":g.payload(shot.power,shot.counter,0,shot.charged,shot.what=="heavy",shot.what)},key,f.actor.position.distance_to(g.hero.position))
	look.pause = held

# What the shield and the role leave of a wound.
func soak(g,f,damage: int) -> int:
	damage = maxi(1,int(damage*f.force_()*bite(g,f)*role(g).soak))
	if role(g).role=="Tank":
		energy = minf(FULL,energy+(4. if f.get("light")==true else 10.))
	var held := mini(damage,int(shell))
	shell -= held
	return damage-held

# Common enemies hurt more than their numbers say, less at the beginning.
func bite(g,f) -> float:
	if f.get("breed")!=null or not Tactics.common(f):
		return 1.
	return GENTLE if lessons<PACKS.size() and g.path.level()<=2 else (SHARP if f.light else (SUNG if f.chant else FIERCE))

func cover(amount: float):
	shell = minf(45.,shell+amount)
	lasting = 10.

func reach(g,f) -> float:
	if far(g):
		return role(g).far
	return touch(g,f)

func launch(g,what: String,special: bool):
	kind = what
	g.battle_bar.auto = false
	g.attack(special)
	g.battle_bar.auto = g.battle_bar.current()!=null
	kind = ""

# Called by world.attack once the blow has its strength.
func weigh(g,power: int,counter: bool) -> int:
	return int(power*role(g).strength*WEIGHT.get(kind,1.)*(role(g).rhythm/RHYTHM if kind=="auto" else 1.)*(ANSWER if counter else 1.))

# Whoever is struck comes for the hero, from any distance, and calls those who
# are near enough to notice.
func wake(g,f):
	if f.get("folk")!=null:
		if not f.alert:
			rouse(g,f.pack)
	elif f.get("alert")==false:
		f.alert = true
		for other in g.foes.values():
			if other!=f and other.get("alert")==false and other.heeds(g,f.actor.position):
				other.alert = true
	elif f.has_method("provoke"):
		f.provoke()

# Cracks opened and burst. "how" is empty for the arts of the class.
func struck(g,f,how: String,damage: int) -> int:
	wake(g,f)
	if Tactics.apart(f) and how=="auto":
		return 0
	var loose: bool = Tactics.apart(f)
	if f.root>.15 and how!="auto":
		damage = int(damage*STILL)
	if loose:
		Tactics.release(g,f)
	damage = Tactics.strike(g,f,how,damage,f.cracks if how=="echo" else 0)
	match how:
		"auto":
			energy = minf(FULL,energy+GAIN*role(g).rhythm/RHYTHM)
		"heavy":
			if f.cracks==CRACKS and f.root<=.15:
				damage = int(damage*WASTE)
			var fx: Dictionary = Lore.main_(g,KEY_J)[Lore.FX]
			crack(g,f,2 if ambush or f.root>.15 and fx.has("still") else 1)
			ambush = false
			if fx.has("far") and f.actor.position.distance_to(g.hero.position)>7.:
				damage = int(damage*fx.far)
			if fx.has("rot"):
				# One rot at a time: the new one takes the place of the old.
				g.arts.wounds = g.arts.wounds.filter(func(w): return w.key!=f.key or not w.has("rot"))
				g.arts.bleed(f.key,damage*fx.rot,4,1.5,Color(fx.get("tint","cf92ff")),"rot")
				g.arts.wounds.back().rot = true
			reward(g,fx,1)
		"echo":
			if f.cracks==0:
				return maxi(1,int(damage*HOLLOW))
			var fx: Dictionary = Lore.main_(g,KEY_K)[Lore.FX]
			var burst: float = BURST[f.cracks]*(STILL if f.root>.15 else 1.)
			if fx.has("execute") and float(g.remaining[f.key])/g.encounter.full(g,f)<.33:
				burst *= fx.execute
			if fx.has("hold"):
				f.root = maxf(f.root,fx.hold)
			reward(g,fx,f.cracks)
			damage += int(burst)
			f.burst = f.cracks
			g.impact.sparks(g.land,f.actor.position+Vector3.UP*.4,Color("ffb04a"))
			g.heft.star(g.land,f.actor.position+Vector3.UP*1.2,Color("ffb04a"),1.6+.8*f.cracks)
			if f.cracks==CRACKS:
				g.heft.kick(g.camera,.7,g.facing)
			Foley.at(g.land,f.actor.position,"deep",0.,.9)
			f.cracks = 0
	return damage

# What a main blow gives back to the hero, once or for each crack burst.
func reward(g,fx: Dictionary,times: int):
	if fx.has("shell"):
		cover(fx.shell*times)
	if fx.has("mend"):
		g.heal(int(fx.mend*times))
	if fx.has("mate") and mate:
		mate.heal(g,fx.mate*times)
	if fx.has("energy"):
		energy = minf(FULL,energy+fx.energy*times)
	if fx.has("gain") and g.craft.active:
		g.craft.c.gain(fx.gain*times)
	if fx.has("dash"):
		g.dash = 0.

# The chant that Interrompi would break: the target's first, then the nearest.
func singer(g):
	var chosen = g.battle_bar.current()
	if chosen and chosen.singing() and g.near(chosen.actor.position,voice(g)):
		return chosen
	var best = null
	var gap := voice(g)
	for foe in g.foes.values():
		if foe.singing() and foe.actor.position.distance_to(g.hero.position)<=gap:
			best = foe
			gap = foe.actor.position.distance_to(g.hero.position)
	return best

func interrupt(g):
	if g.ride.busy(g) or not known(g,KEY_V) or g.roll>0.:
		return
	var foe = singer(g)
	if not foe:
		send_away(g)
		return
	if g.parry_wait>0.:
		return
	judge(g,KEY_V,"canto")
	foe.open_up()
	Tactics.broken(foe)
	broken += 1
	g.parry_wait = BREAK_REST
	g.hero.brace = .32
	if not g.battle_bar.current():
		g.battle_bar.selected = foe.actor.get_instance_id()
	energy = minf(FULL,energy+15.)
	g.arts.face(g,foe)
	g.impact.sparks(g.land,foe.actor.position+Vector3.UP*.3,Color("ffe09c"))
	g.heft.star(g.land,foe.actor.position+Vector3.UP*1.5,Color("ffe09c"),2.6)
	g.heft.kick(g.camera,.4,g.facing)
	Foley.play(g.land,"parry",0.,.9)
	g.say("Canto spezzato • È fermo: ogni colpo fa più male")

# With nobody singing the same key sends one of the others out of the fight.
func send_away(g):
	if silence<Tactics.LATE:
		return
	var foe = Tactics.spare(g)
	if not foe:
		g.say("Nessun canto da interrompere entro %d metri"%int(voice(g)) if apart_wait<=0. else "Isola torna fra %d secondi"%ceili(apart_wait))
		return
	Tactics.isolate(g,foe)
	judge(g,KEY_V,"isola")
	g.hero.look.play("Cast",.06,3.)
	g.hero.look.action = .45
	g.impact.sparks(g.land,foe.actor.position+Vector3.UP,Color("b8c0ff"))
	g.heft.star(g.land,foe.actor.position+Vector3.UP*1.5,Color("b8c0ff"),2.2)
	Foley.at(g.land,foe.actor.position,"echo",-3.,.6)
	g.say("%s è fuori dallo scontro per %d secondi • Un colpo lo libera"%[foe.title,int(Tactics.APART)])

# What the key says now.
func answer(g) -> String:
	return "Isola" if not g.party and not singer(g) and Tactics.spare(g) else "Interrompi"

func mended(foe,amount: int):
	if hud:
		hud.float_text(foe.actor,"+%d"%amount,Color("8dffb0"))

# Whom an enemy goes for.
func prey(g,_foe=null) -> Vector3:
	return mate.body.position if guarded() else g.hero.position

func guarded(_foe=null) -> bool:
	return mate!=null and mate.up() and not ahead


# Grazia goes to whoever is worse off. False when nobody needs it.
func grace(g) -> bool:
	if mate and mate.up() and mate.life<Mate.FULL and mate.life<=g.health:
		mate.heal(g,g.arts.grown(g,0,35.))
		g.arts.light(mate.body,Vector3.UP*2.1,Vector2(1.7,4.4),Color("ffe08a"),true,1.1)
		return true
	if g.health>=100:
		g.say("Nessuno è ferito")
		return false
	g.heal(roundi(g.arts.grown(g,0,35.)))
	g.arts.light(g.hero,Vector3.UP*2.1,Vector2(1.7,4.4),Color("ffe08a"),true,1.1)
	return true

func breath(g,from: Vector3):
	var wisp: Node3D = g.arts.wisp(g,from+Vector3.UP*1.4,Color("9fc4ff"),.5)
	var tween := wisp.create_tween()
	tween.tween_property(wisp,"position",g.hero.position+Vector3.UP*1.1,.16)
	tween.tween_callback(wisp.queue_free)

# A light wound: no jolt of the camera, or the fight would shake all the time.
func graze(g):
	g.skin.wound = maxf(g.skin.wound,.3)
	Foley.play(g.land,"blow_body",-9.,1.2)

func tick(g,dt: float):
	gcd = maxf(0.,gcd-dt)
	swing = maxf(0.,swing-dt)
	patience = maxf(0.,patience-dt)
	shielded = maxf(0.,shielded-dt)
	scolded = maxf(0.,scolded-dt)
	lasting = maxf(0.,lasting-dt)
	jabbed = maxf(0.,jabbed-dt)
	wanted = maxf(0.,wanted-dt)
	near_ = not fighting and not wreck(g,2.6).is_empty()
	if lasting<=0.:
		shell = 0.
	cast(g,dt)
	fly(g,dt)
	if mate and not g.raid.on():
		mate.tick(g,dt)
	if due>0. and not fighting:
		due -= dt
		if due<=0.:
			lesson(g)
	fighting = false
	apart_wait = maxf(0.,apart_wait-dt)
	silence += dt
	for foe in g.foes.values():
		if not foe.enlisted:
			enroll(g,foe)
		Tactics.age(foe,dt)
		if foe.singing():
			silence = 0.
		fighting = fighting or engaged(g,foe)
	ahead = role(g).role=="Tank"
	price(g)
	if not trial and not g.raid.on():
		story(g)
	if fighting:
		clock += dt
		calm = 0.
	else:
		calm += dt
		if calm>CALM and g.health<100:
			mending += dt*MENDING
			if mending>=1.:
				g.health = mini(100,g.health+int(mending))
				mending = fmod(mending,1.)
	breathe(g,dt)
	if early and patience>0. and gcd<=0. and g.strike<=0. and g.roll<=0.:
		press(g,early)
	elif patience<=0.:
		early = 0
	counsel(g)
	var f = g.battle_bar.current()
	if not f and fighting:
		nearest(g)
		f = g.battle_bar.current()
	if not f:
		return
	var idle: bool = g.travel().length()<=.05
	if engaged(g,f) and idle and g.roll<=0. and g.strike<=0.:
		var way: Vector3 = (f.actor.position-g.hero.position).slide(Vector3.UP)
		if way.length()>.2:
			g.align = false
			g.facing = way.normalized()
			g.hero.rotation.y = rotate_toward(g.hero.rotation.y,atan2(-way.x,-way.z),dt*8.)
	if engaged(g,f):
		follow(g,f,dt)
	if wanted>0. and not armed(g):
		wanted = 0.
	if (engaged(g,f) or g.battle_bar.auto) and not hushed(g) and swing<=0. and g.strike<=0. and g.roll<=0. and g.arts.leap<=0. and free_hand(g,f):
		swing = rhythm(g)
		# From near the staff strikes like any weapon.
		if far(g) and not armed(g):
			shoot(g,f,"auto")
		else:
			launch(g,"auto",false)

# What the feet of the hero are worth now.
func tread() -> float:
	return 1.

func enroll(_g,foe):
	Tactics.enlist(foe)

# How far off the hero is noticed, for what the class is doing.
func quiet() -> float:
	return 1.

# What time gives back.
func breathe(g,dt: float):
	energy = minf(FULL,energy+dt*(role(g).ease if fighting else EASE))

# Whether the weapon may strike by itself at this moment.
func free_hand(g,f) -> bool:
	return gcd<PACE-.55 and casting.is_empty() and g.near(f.actor.position,reach(g,f))

# An art that cannot leave now: arts.gd asks before anything else.
func barred(g,key: int) -> bool:
	return gcd>0. or refuse(g,key)

# A main blow has landed: the class hears of it.
func tell_class(g,key: int,payload: Dictionary,special: bool):
	g.craft.landed(key,payload.finisher,special)

# The third crack loads the bronze seal of the story.
func sealing(f) -> bool:
	return f.cracks==2

# A blow of an art that also stuns.
func daze(_g,f,seconds: float):
	f.stagger()
	f.root = maxf(f.root,seconds)

# What the trial does with its packs, in the open game.
func story(g):
	# Also when the first enemy is already upon the hero.
	if not welcomed and within(g,17.):
		welcomed = true
		g.stick = Vector2.ZERO
		if lessons==0:
			lesson(g)
		else:
			hud.teach("SI COMBATTE IN MODO NUOVO",[KEY_J,KEY_K,KEY_V],Lore.intro(g))
		return
	if not briefed and lessons>=2 and duties(g,17.):
		briefed = true
		g.stick = Vector2.ZERO
		hud.teach("OGNI NEMICO HA UN RUOLO",[KEY_V],"\n".join([Tactics.HEAL,Tactics.CAST,Tactics.SHIELD].map(func(i): return Tactics.DUTY[i][0]+" • "+Tactics.DUTY[i][3])))
		return
	if Lore.healer(g) and not mate:
		mate = Mate.new(g)
		mate.vanish(g)
	elif mate and not Lore.healer(g):
		mate.leave()
		mate = null
	if fighting:
		rested = false
		if mate and not mate.here:
			mate.appear(g)
		return
	if mate and mate.here and calm>5.:
		mate.vanish(g)
	if slain and calm>1.6:
		slain = 0
		tally = {}
		if lessons<PACKS.size():
			lesson(g)
	if calm>6. and not rested:
		# A guardian left alone recovers. The others go back to their post.
		rested = true
		for foe in g.foes.values():
			if foe.get("alert")==null and g.battle_bar.valid(foe):
				g.remaining[foe.key] = g.encounter.full(g,foe)

func duties(g,gap: float) -> bool:
	return g.foes.values().any(func(f): return f.duty and g.battle_bar.valid(f) and g.near(f.actor.position,gap))

# The view turns by itself, slowly, when the chosen enemy leaves its middle.
func follow(g,f,dt: float):
	if g.turning!=-1 or g.skin.arranged!=1:
		return
	var way: Vector3 = f.actor.position-g.hero.position
	if way.slide(Vector3.UP).length()<1.:
		return
	var off := angle_difference(g.yaw,atan2(-way.x,-way.z))
	if absf(off)>.4:
		g.yaw += signf(off)*minf(absf(off)-.4,dt*1.5)
