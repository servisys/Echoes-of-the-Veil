extends "res://duel.gd"

# The tactical combat: the target chosen with Tab, a click or a finger, the
# weapon that strikes by itself, one pause shared by all the abilities, a
# resource of its own for each class, spells that take time, enemies who hate
# the one who hurts them most. It stands on the slow fight of duel.gd, which
# still rules the old trials and the groups, and changes what that decided.
#
#   war_kits.gd   what each class lives on and its six abilities (data)
#   war_rules.gd  the enemies: hate, spells, what holds them
#   war_mate.gd   the companions and their orders
#   war_hud.gd    what is seen of all this
#   hearts/       what only one class can do: its mechanic, and its eight keys
#
# Conditions of an ability ("holds"): fuori:id[:s] not on the target, or for
# less than s seconds; su:id[:n] on it; me:id, senza:id[:s] on the hero; pool:n,
# pool<:n class resource; ris:n, basso:n main resource; vita:n vita<:n vita>:n;
# feriti:n the friend worse off; maledetto; pericolo; fine; lungo; folla:n
# around the hero, folla_lui:n around the target; altrui; addosso; lontano:n;
# di_corsa; calmo; canta; zona:id, fuori_zona:id.
const Kits = preload("res://war_kits.gd")
const Rules = preload("res://war_rules.gd")
const Squad = preload("res://war_mate.gd")
const WarHud = preload("res://war_hud.gd")
const Husk = preload("res://husk.gd")
const Spells = preload("res://spells.gd")
const Ledger = preload("res://war_ledger.gd")
const Director = preload("res://combat_director.gd")
# Keys of the six abilities: codes no keyboard sends.
const BAR := [901,902,903,904,905,906]
# The pause can be changed here for the whole game. Haste never takes it
# under SHORTEST.
const PAUSE := 1.5
const SHORTEST := 1.
# How much of the numbers of an enemy reaches the hero.
const SCALE := 1.
# How much longer an enemy stands than in the slow fight: common, strong, great.
const HARDY := [1.5,1.3,1.2]
# The same for the pilot classes: one 15-25 seconds, three 35-55.
const FIRM := [.78,1.05,1.2]
# How a main blow and the weapon compare with each other.
const SHARES := {"auto":.42,"heavy":1.12,"echo":1.45}
const PRIMED := 1.75
const INTERRUPT := 12.
const LOCK := 5.
const EASY := .7
const DRY := 2.3
const EXPOSED := 4.
const REACH_LOS := 1.
# The classes on which the stricter rules are tried (strict): the other
# eighteen fight as before until the owner has approved these.
const PILOTS := ["guerriero","mago","negromante"]
# Their arts that need the feet still, with the seconds they take. The rest of
# their arts leave on the move.
const STILL_ARTS := {
	"mago":{"Fuoco":1.5,"Meteora":1.5,"Cuspide":1.5,"Ripeti":1.5},
	"negromante":{"Sifone":1.2,"Ossa":1.5,"Schiera":1.5}}
# What an art of the class asks of mana and essence: they used to be free, and
# a resource always full is not a limit.
const ART_PRICE := {"mago":18.,"negromante":15.}
# How fast an enemy goes after a pilot, from near and from further off: a
# little more than a hero runs (5.4), so distance is won by slowing or holding
# it, not by walking in circles.
const HUNT := 6.4
# A Mage used to feel a fifth of what a Warrior feels, so standing among the
# enemies cost him next to nothing.
const FLESH := {"mago":1.25}
const CHASE := 7.4
# What is worth an interruption when there is only one every twelve seconds.
const WORTH := ["lancia_o","cura","richiamo","ordine"]
# Slower weapons strike harder, quicker ones more often: by their figure.
const PACES := {"Axe":1.1,"Mace":1.12,"Hammer":1.2,"Scimitar":.9,"Astral":1.05,"Thorn":.88,"Spear":1.05,"Dagger":.78}
const ORDERS := ["attacca","difendi","segui","tieni","concentra"]
const ORDER_NAMES := {"attacca":"Attacca","difendi":"Difendi","segui":"Seguimi","tieni":"Mantieni posizione","concentra":"Concentra il bersaglio"}
var g_
# Seconds before each ability can be used again, by its name, and all of them.
var rests := {}
var fulls := {}
# Strokes of luck still open, by the ability they make free.
var procs := {}
# What an enemy has left on the hero, see war_rules.gd.
var woes := {}
# Main blows since the last great one: what primes it before level two.
var chain := 0
# The companions, the order they follow and whom the hero helps (0 himself).
var squad := []
var company := []
var order_ := "attacca"
var post_ := Vector3.ZERO
var focus := 0
var friend_ := -1
# Whose blow is being counted: 0 the hero, one and more a companion.
var crediting := 0
var grown_to := 0
var slowed := 0
var refused_ := ""
var refused_wait := 0.
var pulse := 0.
# What rounding a wound left out, for the next one.
var crumbs := 0.
var lent := {}
# An art that has been cast to its end is leaving now.
var arting := false
# The tonic of this fight has been drunk (strict).
var drunk := false
var yard
# The bench of the three pilot classes instead of the yard (war_bench.gd).
var bench := false
# What this fight has cost so far, for the bench and the bots.
var ledger := Ledger.new()
# Who may press now, in the fights of the pilot classes.
var director := Director.new()
# What only this class can do (hearts/heart.gd), and whose it is.
var heart
var heart_of := ""
# Where each ability stands in the second row, by class: the player's order.
var slots := {}
# What each player has put in the slots of the ordered screen: by class, for
# the computer and for the phone apart. See spell_bars.gd.
var bars := {}
# What the player has chosen not to see, or to see besides: numbers in the air,
# the list of what happened, the lesser effects.
const SHOWN := {"numeri":true,"diario":true,"effetti":false}
var shown_ := {}
func shows(id: String) -> bool: return shown_.get(id,SHOWN[id])

func screen() -> Hud:
	return preload("res://fight_frames.gd").new()

# The ordered screen (fight_frames.gd): everything has one place, and the
# slots are filled by the player.
func neat(g) -> bool:
	return strict(g) and sparse!=1 and not g.forms.beast()

func start(g):
	g_ = g
	tactical = true
	g.CharacterSheet.Trade.Talents.war = true
	super.start(g)
	narrow = true

func begin(g,data):
	super.begin(g,data)
	var list = data.get_value("duel","compagni",[]) if data else []
	company = list.filter(func(id): return id is String and Squad.CAST.has(id)).slice(0,2) if list is Array else []
	var had = data.get_value("duel","guerra",0) if data else 0
	grown_to = clampi(had,0,99) if had is int else 0
	welcomed = welcomed and grown_to>0
	var rows = data.get_value("duel","fila",{}) if data else {}
	slots = {}
	if rows is Dictionary:
		for id in rows:
			if rows[id] is Array and rows[id].size()==6 and range(6).all(func(i): return i in rows[id]):
				slots[id] = rows[id]
	rows = data.get_value("duel","barre",{}) if data else {}
	bars = preload("res://spell_bars.gd").sane(rows)
	rows = data.get_value("duel","mostra",{}) if data else {}
	shown_ = {}
	if rows is Dictionary:
		for id in SHOWN:
			if rows.get(id) is bool: shown_[id] = rows[id]

func store(data: ConfigFile):
	super.store(data)
	# The page of the new fight may still be due: what was learnt before stays.
	data.set_value("duel","lessons",lessons)
	data.set_value("duel","compagni",company)
	data.set_value("duel","guerra",grown_to)
	data.set_value("duel","fila",slots)
	# Nothing is written for who never moved a spell.
	if bars: data.set_value("duel","barre",bars)
	elif data.has_section_key("duel","barre"): data.erase_section_key("duel","barre")
	if shown_: data.set_value("duel","mostra",shown_)
	elif data.has_section_key("duel","mostra"): data.erase_section_key("duel","mostra")

func slot_key(g,i: int) -> int:
	return BAR[slots.get(g.path.vocation,range(6))[i]]

func swap(g,a: int,b: int):
	var row_: Array = slots.get(g.path.vocation,range(6)).duplicate()
	var kept = row_[a]
	row_[a] = row_[b]
	row_[b] = kept
	slots[g.path.vocation] = row_
	if not trial:
		g.save()

# ------------------------------------------------------- the stricter rules

# Running and pressing everything must not win: what is thrown at an enemy
# asks to look at it, great spells ask to stand, Interrompi is for the chosen
# enemy and is spent even on nothing, enemies keep up with who runs.
func strict(g) -> bool:
	return tactical and on and not g.party and not g.raid.on() and g.craft.active and g.path.vocation in PILOTS

# Enemies strike and prepare more slowly, and rest longer in between: there is
# time to read a bar, find the key and press it (docs/COMBATTIMENTO.md, WoW).
const SLOW := 1.3
# Fewer prepared blows, each worth more: the danger is in what can be read and
# answered, not in the light ones nobody can avoid.
const HEAVY := 1.5
# Only great enemies still use it: the others have times of their own (PILOT).
func slow(g) -> float:
	return SLOW if strict(g) else 1.

# A hand with four keys of the class only. It was the phone's way until the
# ordered screen: now only the bots of tests/anti_spam.gd still play it.
const FEW := {"guerriero":["scudata","parata","affondo","guardia"],"mago":["g_fuoco","g_gelo","lancia","specchio"],"negromante":["assalto","lama","tributo","cerchia"]}
# 1 for those bots.
var sparse := -1

# What the weapon and the servants do by themselves needs no number in the air.
func minor(g,payload: Dictionary,strong: bool) -> bool:
	return strict(g) and (not shows("numeri") or crediting>0 or not strong and payload.get("duel","")=="auto" or g.craft.c.by.begins_with("s_"))

# One word for a key.
func short(g,key: int) -> String:
	var name_ := label(g,key)
	return name_.get_slice(" ",name_.get_slice_count(" ")-1) if name_.begins_with("Glifo") else name_.get_slice(" ",0)

func few(g) -> bool:
	return strict(g) and not g.forms.beast() and sparse==1

func folded(g,key: int) -> bool:
	return few(g) and (key in Lore.CRAFTS or key in BAR and not kit(g).arts[BAR.find(key)][Kits.ID] in FEW[g.path.vocation])

# The two keys of the row below the first ones, 0 while still to be learnt.
func few_key(g,i: int) -> int:
	var key := art_key(FEW[g.path.vocation][2+i],g)
	return key if known(g,key) else 0

# Nothing but the fight on the screen.
func close_up(g) -> bool:
	return few(g) and (fighting or bench) and not g.panel

func moving(g) -> bool:
	return g.travel().length()>.05

# Walking away from the enemy: nothing can be aimed over the shoulder.
func turned(g,f) -> bool:
	if not moving(g):
		return false
	var way: Vector3 = g.travel() if g.stick.length()>.05 else Vector3.FORWARD.rotated(Vector3.UP,g.travel_yaw)
	var to: Vector3 = (f.actor.position-g.hero.position).slide(Vector3.UP)
	return to.length()>.6 and way.normalized().dot(to.normalized())<-.1

func art_time(g,key: int) -> float:
	var spec: Array = g.arts.spec(g,key-KEY_5)
	return STILL_ARTS.get(g.path.vocation,{}).get(spec[0],0.)/quick(g) if spec else 0.

# Why an art of the class or of the origin cannot leave now.
func art_check(g,key: int) -> String:
	var spec: Array = g.arts.spec(g,key-KEY_5)
	if spec and spec[4]>0.:
		var f = g.battle_bar.current()
		if not f:
			f = g.arts.aim(g,spec[4])
		if not f:
			return "Scegli un bersaglio"
		var gap: float = f.actor.position.distance_to(g.hero.position)
		if gap>spec[4]:
			return "Troppo lontano • Avvicinati"
		if gap>4.5 and not sight(g,g.hero.position,f.actor.position):
			return "Non lo vedi • Qualcosa è in mezzo"
		if turned(g,f):
			return "Girati verso il bersaglio"
	if energy<ART_PRICE.get(g.path.vocation,0.):
		return "%s insufficiente • Ne serve %d"%[res(g)[0],ART_PRICE[g.path.vocation]]
	if art_time(g,key)>0. and moving(g):
		return "Fermati per lanciare "+label(g,key)
	return ""

func craft(g,key: int,apt: String):
	super.craft(g,key,apt)
	if strict(g):
		energy -= ART_PRICE.get(g.path.vocation,0.)
		# A blow of the class takes the whole pause, like the others.
		gcd = maxf(0.,PAUSE/quick(g)-art_time(g,key)) if key!=KEY_7 and Lore.art(g,key)[1]!=Lore.HALT else 0.

# --------------------------------------------------------- the class at war

func kit(g) -> Dictionary:
	return Kits.page(g.path.vocation)

func res(g) -> Array:
	return kit(g).res if g.craft.active else ["Energia","flash","f0b13c","energia",9.]

func pooled(g) -> bool:
	return res(g)[3]=="pool"

func amount(g) -> float:
	return g.craft.c.pool if pooled(g) else energy

func brim(g) -> float:
	return g.craft.c.cap if pooled(g) else FULL

func fill(g,n: float):
	if n>0. and fighting:
		ledger.add("spilled",maxf(0.,amount(g)+n-brim(g)))
	if pooled(g):
		g.craft.c.pool = clampf(g.craft.c.pool+n,0.,g.craft.c.cap)
	else:
		energy = clampf(energy+n,0.,heart.brim() if heart else FULL)

func path_of(g) -> String: return g.path.vocation

func rested_amount(g) -> float:
	return 0. if res(g)[3] in ["furia","pool"] else FULL

func row(g,key: int) -> Array:
	var r: Array = kit(g).J if key==KEY_J else (kit(g).K if key==KEY_K else kit(g).arts[BAR.find(key)])
	return heart.guise(r) if heart and heart_of==g.path.vocation else r

# A key whose ability is written in the page of the class.
func rowed(g,key: int) -> bool:
	return key in BAR or key in [KEY_J,KEY_K] and g.craft.active

# The mechanic of the class. It listens to the rules of the craft like the
# class itself, and is born again with another character.
func attend(g):
	var who: String = g.path.vocation if g.craft.active else ""
	if who!=heart_of:
		heart_of = who
		if heart and g.craft.c:
			g.craft.c.rules.erase(heart)
		heart = load("res://hearts/%s.gd"%who).new() if who else null
		if heart:
			heart.duel_ = weakref(self)
			heart.start(g.craft.c)
	if heart and not heart in g.craft.c.rules:
		g.craft.c.rules.append(heart)

func art_key(id: String,g) -> int:
	for key in [KEY_J,KEY_K]:
		if rowed(g,key) and row(g,key)[Kits.ID]==id:
			return key
	var arts: Array = kit(g).arts
	for i in arts.size():
		if arts[i][Kits.ID]==id:
			return BAR[i]
	return 0

func known(g,key: int) -> bool:
	if key in BAR or rowed(g,key):
		return g.craft.active and (g.path.level()>=row(g,key)[Kits.LV])
	return trial or super.known(g,key)

func worth(g,id: String) -> float:
	return g.craft.c.worth(id) if g.craft.active else 0.

func quick(g) -> float:
	return 1.+.6*worth(g,"haste")

func far(g) -> bool:
	return super.far(g)

# Seconds the shared pause lasts after an ability.
func pause_of(g,key: int) -> float:
	var usual: float = row(g,key)[Kits.PACE] if rowed(g,key) else PAUSE
	if heart and rowed(g,key):
		usual = heart.pace(row(g,key)[Kits.ID],usual)
	if usual<=0.:
		return 0.
	if strict(g) and rowed(g,key) and (few(g) or not row(g,key)[Kits.ID].begins_with("g_")):
		# One act, then a breath, always the same: this is the beat of the fight.
		# A glyph is a third of an act, and takes the short breath.
		return (SHORTEST if row(g,key)[Kits.ID].begins_with("g_") else PAUSE)/quick(g)
	return maxf(minf(usual,SHORTEST),usual*(PAUSE/1.5)/quick(g))

# Price in the main resource.
func bill(g,key: int) -> float:
	if rowed(g,key):
		if not g.craft.active or free_(g,key):
			return 0.
		var asked: float = row(g,key)[Kits.PRICE]
		if heart:
			asked = heart.price(row(g,key)[Kits.ID],asked)
		return asked if key in BAR or asked<=0. else Lore.eased(g,asked,"open" if key==KEY_J else "burst")
	if key in [KEY_J,KEY_K]:
		return 0. if key==KEY_J else 25.
	if key in Lore.CRAFTS:
		var plan: Array = Lore.art(g,key)
		if plan.is_empty() or pooled(g) or key==KEY_7:
			return 0.
		return roundf(plan[0]*{"mana":.45,"energia":.8,"furia":.5}.get(res(g)[3],1.))
	return 0.

# What it asks of the resource of the class besides.
func pips(g,key: int) -> float:
	if not g.craft.active:
		return 0.
	return float(row(g,key)[Kits.MORE].get("pool",0.)) if rowed(g,key) and not free_(g,key) else 0.

func free_(g,key: int) -> bool:
	return rowed(g,key) and procs.has(row(g,key)[Kits.ID])

func price(g):
	attend(g)
	for key in [KEY_J,KEY_K]+Lore.CRAFTS+BAR:
		prices[key] = bill(g,key)

func cost(key: int) -> float:
	return prices.get(key,0.)

func afford(key: int) -> bool:
	return g_==null or amount(g_)>=cost(key)-.01

func rhythm(g) -> float:
	return role(g).rhythm*weapon_pace(g)/quick(g)

func weapon_pace(g) -> float:
	var id: int = g.loot.worn[0]
	return PACES.get(g.loot.FINDS[id][4],1.) if id>=0 and id<g.loot.FINDS.size() and g.loot.FINDS[id][1]==0 else 1.

# Seconds an ability takes to leave.
func casting_time(g,key: int) -> float:
	if rowed(g,key):
		if free_(g,key):
			return 0.
		var usual: float = row(g,key)[Kits.CAST]
		return (heart.cast_time(row(g,key)[Kits.ID],usual) if heart else usual)/quick(g)
	return Lore.main_(g,key)[Lore.CAST]/quick(g)

func moving_ok(g,key: int) -> bool:
	return rowed(g,key) and (row(g,key)[Kits.MORE].get("moving",false) or heart!=null and heart.walks(row(g,key)[Kits.ID]))

func waits(g,key: int) -> float:
	if key==KEY_K:
		return g.echo if g.echo>0. or g.echo_available() else 99.
	if key==KEY_J and not rowed(g,key):
		return 0.
	if not rowed(g,key):
		return Lore.rest(g,key)
	if not g.craft.active:
		return 99.
	return rests.get(row(g,key)[Kits.ID],0.)

func full_wait(g,key: int) -> float:
	return maxf(1.,fulls.get(row(g,key)[Kits.ID],row(g,key)[Kits.REST]))

func reach_of(g,key: int) -> float:
	if not rowed(g,key):
		return 0. if key==KEY_J else burst_reach(g)
	var usual: float = row(g,key)[Kits.REACH]
	return heart.span(row(g,key)[Kits.ID],usual) if heart else usual

# ------------------------------------------------------- may it be used now

# Why an ability cannot leave now, empty when it can. "soon" leaves out the
# shared pause and what is being cast: the advice looks a moment ahead.
func check(g,key: int,soon:=false) -> String:
	if not known(g,key):
		return "Non la conosci ancora"
	if woes.has("stordito_n") or woes.has("paura_n"):
		return "Non puoi agire"
	if not soon and (gcd>0. and pause_of(g,key)>0. or not casting.is_empty()):
		return "Non ancora"
	if waits(g,key)>0.:
		return "%s torna fra %d secondi"%[label(g,key),ceili(waits(g,key))] if waits(g,key)<99. else "Non adesso"
	var more: Dictionary = row(g,key)[Kits.MORE] if rowed(g,key) else {}
	if heart and rowed(g,key):
		var why: String = heart.block(row(g,key)[Kits.ID])
		if why:
			return why
	if more.has("only") and not free_(g,key):
		return "%s • Aspetta che si accenda"%label(g,key)
	if not afford(key):
		return "%s insufficiente • Ne serve %d"%[res(g)[0],ceili(cost(key))]
	if pips(g,key)>0. and g.craft.c.pool<pips(g,key):
		return "Serve %d %s"%[int(pips(g,key)),g.craft.c.trade.data().pool.name]
	if more.has("vita") and g.health<=more.vita:
		return "Troppo ferito per pagare"
	var time := casting_time(g,key)
	if woes.has("muto_n") and (time>0. or more.has("channel") or far(g) and key in [KEY_J,KEY_K]):
		return "Sei senza voce"
	var gap: float = reach_of(g,key)
	if key in [KEY_J,KEY_K] and not rowed(g,key) or gap>0.:
		var f = object(g,key)
		if not f:
			return "Serve un secondo nemico entro %d metri"%int(gap) if more.has("altro") else "Scegli un bersaglio"
		var span: float = f.actor.position.distance_to(g.hero.position)
		var arm_: float = reach(g,f) if not rowed(g,key) else maxf(gap,touch(g,f) if gap<4.5 else 0.)
		if span>arm_:
			return "Troppo lontano • Avvicinati"
		if span>4.5 and not sight(g,g.hero.position,f.actor.position):
			return "Non lo vedi • Qualcosa è in mezzo"
		if strict(g) and turned(g,f):
			return "Girati verso il bersaglio"
		if more.has("fine") and Rules.share(g,f)>more.fine:
			return "Solo su chi ha meno del %d%% di vita"%roundi(more.fine*100.)
	if (time>0. or more.has("channel")) and not moving_ok(g,key) and g.travel().length()>.05:
		return "Fermati per lanciare "+label(g,key)
	return ""

# Whom an ability is for: the chosen enemy, or the best of the others.
func object(g,key: int):
	var f = g.battle_bar.current()
	if rowed(g,key) and row(g,key)[Kits.MORE].has("altro"):
		var best = null
		var most := -INF
		for o in g.foes.values():
			var gap: float = o.actor.position.distance_to(g.hero.position)
			if o==f or not g.battle_bar.valid(o) or not engaged(g,o) or gap>reach_of(g,key) or Rules.tier(g,o)==Rules.BOSS or Rules.held(o,"trasformato")>0. or not sight(g,g.hero.position,o.actor.position):
				continue
			var value: float = {Tactics.HEAL:5.,Tactics.CAST:4.,Tactics.CALLER:4.,Tactics.LEAD:3.,Tactics.KNIFE:3.}.get(o.duty,1.)-gap*.02
			if value>most:
				most = value
				best = o
		return best
	return f

# Nothing solid between two points: rocks, walls and pillars, not a sapling.
func sight(g,from: Vector3,to: Vector3) -> bool:
	if g.descent.level or g.archive.inside(g) or g.raid.on() or from.distance_squared_to(to)<9.:
		return true
	var a := Vector2(from.x,from.z)
	var b := Vector2(to.x,to.z)
	var steps := ceili(a.distance_to(b)/3.)
	for i in range(0,steps+1):
		var p := from.lerp(to,float(i)/steps)
		var near__: Array = g.land.close_by(p) if not g.land.terra.within(p) else []
		var cell := Vector2i(floori(p.x/6.),floori(p.z/6.))
		for dx in [-1,0,1]:
			for dz in [-1,0,1]:
				near__ = near__+Array(g.land.terra.walls.get(cell+Vector2i(dx,dz),[]))
		for one in near__:
			if one.y<REACH_LOS*.9:
				continue
			var c := Vector2(one.x,one.z)
			# Who leans on a rock is not hidden by it.
			if c.distance_to(a)<one.y+.6 or c.distance_to(b)<one.y+.6:
				continue
			if Geometry2D.get_closest_point_to_segment(c,a,b).distance_to(c)<one.y*.8:
				return false
	return true

func deny(g,why: String):
	if fighting:
		ledger.refuse(why)
	if why=="Non ancora" or refused_==why and refused_wait>0.:
		return
	refused_ = why
	refused_wait = 1.6
	if not few(g):
		g.say(why)

# A press while something else is still going on waits for its moment.
func later_(g,key: int) -> bool:
	var left := maxf(gcd if key in Lore.CRAFTS or pause_of(g,key)>0. else 0.,casting.get("left",0.))
	if casting.get("channel",false) and gcd<=0.:
		# Another ability breaks what is being channelled.
		left = 0.
	if key in [KEY_J,KEY_K] and not far(g):
		left = maxf(left,g.strike)
	left = maxf(left,g.roll)
	if left<=0.:
		return false
	if left<=EARLY:
		early = key
		patience = EARLY+.15
	return true

func press(g,key: int):
	if g.ride.busy(g) or g.spirit:
		return
	if key in Lore.CRAFTS:
		g.battle_bar.activate(key-KEY_1 if key<KEY_8 else key)
		return
	if key==KEY_K and worldly(g,key):
		super.press(g,key)
		return
	if key==KEY_J and heart and not fighting and not g.battle_bar.current() and not within(g,maxf(9.,reach_far(g))):
		# With nobody to strike, the class does what it does with the world.
		heart.roam(g)
		return
	if key in [KEY_J,KEY_K] and not g.battle_bar.current() and not (rowed(g,key) and reach_of(g,key)<=0.):
		g.arts.aim(g,maxf(9.,reach_far(g)))
		if not g.battle_bar.current():
			return
	if heart and not casting.is_empty() and rowed(g,key) and heart.bend(row(g,key)[Kits.ID]):
		return
	if later_(g,key):
		return
	early = 0
	if casting.get("channel",false):
		stop(g,"")
	var why := check(g,key)
	if why:
		if why.begins_with("Fermati"):
			early = key
			patience = .8
		deny(g,why)
		return
	go(g,key)

# arts.gd asks before an art of the class or of the origin.
func barred(g,key: int) -> bool:
	if arting:
		return false
	if later_(g,key):
		return true
	if refuse(g,key):
		return true
	if not strict(g):
		return false
	var why := art_check(g,key)
	if why:
		if why.begins_with("Fermati"):
			early = key
			patience = .8
		deny(g,why)
		return true
	var time := art_time(g,key)
	if time<=0.:
		return false
	var f = g.battle_bar.current() if g.arts.spec(g,key-KEY_5)[4]>0. else null
	gcd = maxf(gcd,PAUSE/quick(g))
	casting = {"key":key,"left":time,"time":time,"apt":"","foe":f.actor.get_instance_id() if f else 0,"at":f.key if f else 0,"art":true}
	g.hero.look.play("Cast",.06,3.)
	return true

func refuse(g,key: int) -> bool:
	if not known(g,key):
		return true
	if woes.has("stordito_n") or woes.has("paura_n"):
		deny(g,"Non puoi agire")
		return true
	if not afford(key):
		deny(g,"%s insufficiente • Ne serve %d"%[res(g)[0],ceili(cost(key))])
		return true
	return false

func ready(g,key: int) -> bool:
	if worldly(g,key):
		return g.echo_available()
	match key:
		KEY_L: return g.dash<=0. and not woes.has("stordito_n")
		KEY_V: return g.parry_wait<=0. and singer(g)!=null
	if key in Lore.CRAFTS:
		return known(g,key) and afford(key) and not (strict(g) and energy<ART_PRICE.get(g.path.vocation,0.))
	return check(g,key,true)==""

func answer(_g) -> String:
	return "Interrompi"

# -------------------------------------------------------- an ability leaves

func go(g,key: int):
	var f = object(g,key)
	var time := casting_time(g,key)
	var apt := moment(g,key)
	gcd = maxf(gcd,pause_of(g,key))
	slowed = 0
	if f:
		g.arts.face(g,f)
	var more: Dictionary = row(g,key)[Kits.MORE] if rowed(g,key) else {}
	if more.has("channel"):
		charge(g,key)
		casting = {"key":key,"left":more.channel,"time":more.channel,"apt":apt,"foe":f.actor.get_instance_id() if f else 0,"at":f.key if f else 0,"channel":true,"every":more.every,"next":more.every}
		g.hero.look.play("Cast",.06,3.)
		judge(g,key,apt)
		return
	if time>0.:
		casting = {"key":key,"left":time,"time":time,"apt":apt,"foe":f.actor.get_instance_id() if f else 0,"at":f.key if f else 0}
		g.hero.look.play("Cast",.06,3.)
		return
	fire(g,key,f.key if f else 0,apt)

# What is paid, and the rest that begins.
func charge(g,key: int):
	var free := free_(g,key)
	fill(g,-bill(g,key))
	if pips(g,key)>0.:
		g.craft.c.pool = maxf(0.,g.craft.c.pool-pips(g,key))
	if rowed(g,key):
		var r := row(g,key)
		if r[Kits.MORE].has("vita"):
			g.craft.c.pay(r[Kits.MORE].vita)
		procs.erase(r[Kits.ID])
		if r[Kits.REST]>0. and not (free and not r[Kits.MORE].has("only")):
			var rest: float = maxf(r[Kits.REST]*.6,r[Kits.REST]-.5*g.craft.book.spared("path")) if g.craft.book else r[Kits.REST]
			if heart:
				rest = heart.rest(r[Kits.ID],rest)
			rests[r[Kits.ID]] = rest
			fulls[r[Kits.ID]] = rest
			if key==KEY_K:
				g.echo = rest
				fulls.eco = rest

func fire(g,key: int,k: int,apt: String):
	if fighting: ledger.add("used")
	if not rowed(g,key):
		release(g,key,apt)
		return
	charge(g,key)
	judge(g,key,apt)
	var r := row(g,key)
	flourish(g,r,k)
	perform(g,r,k)
	if key in [KEY_J,KEY_K] and k and (not heart or heart.known_blows()):
		# Talents and evolutions know these two as the first and the second blow.
		if key==KEY_J:
			g.craft.news.append(["blow",k,false])
			g.craft.news.append(["moment","open",k])
		else:
			g.craft.news.append(["echo",k,true])

func flourish(g,r: Array,k: int):
	var close: bool = k!=0 and r[Kits.REACH]>0. and r[Kits.REACH]<4.5
	if close:
		g.hero.overhead = r[Kits.KIND] in ["fine","fortuna"]
		g.hero.hand = -g.hero.hand if g.hero.hand else 1
		g.strike = maxf(g.strike,.4)
		Foley.play(g.land,"blow_metal" if not g.gore.blunt(g) else "blow_body",-6.,.9)
	else:
		g.hero.look.play("Cast",.06,3.)
		g.hero.look.action = .45
		Foley.play(g.land,"echo",-8.,1.2)
	if k and g.foes.has(k) and not close:
		var wisp: Node3D = g.arts.wisp(g,g.hero.position+Vector3.UP*1.4+g.facing*.6,Color(r[Kits.TINT]),.8)
		var tween := wisp.create_tween()
		tween.tween_property(wisp,"position",g.foes[k].actor.position+Vector3.UP*1.2,.14)
		tween.tween_callback(wisp.queue_free)
	elif not k:
		if not strict(g): g.arts.shine(g,Color(r[Kits.TINT]))

func perform(g,r: Array,k: int):
	var c = g.craft.c
	var was: int = c.src
	c.src = c.BURST if r==row(g,KEY_K) else c.OPEN
	for step in r[Kits.DOES]:
		play(g,step,k,r[Kits.ID])
	if heart:
		heart.does(r[Kits.ID],k)
	c.src = was
	c.calm = 0.

func cast(g,dt: float):
	if casting.is_empty():
		return
	var key: int = casting.key
	var f = g.foes.get(casting.at)
	if casting.at and (not f or not g.battle_bar.valid(f)):
		stop(g,"Il bersaglio non c’è più")
		return
	if g.roll>0. or g.travel().length()>.05 and not moving_ok(g,key):
		stop(g,"Lancio interrotto • Ti sei mosso")
		return
	if woes.has("stordito_n") or woes.has("paura_n") or woes.has("muto_n") and not moving_ok(g,key):
		stop(g,"Lancio interrotto")
		return
	if f:
		g.arts.face(g,f)
	g.hero.look.action = .3
	casting.left -= dt
	if casting.get("channel",false):
		casting.next -= dt
		if casting.next<=.0001:
			casting.next += casting.every
			if f and f.actor.position.distance_to(g.hero.position)>reach_of(g,key)+3.:
				stop(g,"Troppo lontano")
				return
			perform(g,row(g,key),casting.at)
		if casting.get("left",0.)<=0.:
			var ended := row(g,key)
			casting = {}
			if heart:
				heart.ended(ended[Kits.ID])
		return
	if casting.left>0.:
		return
	var done := casting
	casting = {}
	if done.get("art",false):
		var why := art_check(g,key)
		if why:
			deny(g,why)
			return
		arting = true
		g.arts.use(g,key-KEY_5)
		arting = false
		return
	if f:
		if f.actor.position.distance_to(g.hero.position)>maxf(reach_of(g,key),reach(g,f))+4.:
			deny(g,"Troppo lontano")
			return
		if not sight(g,g.hero.position,f.actor.position):
			deny(g,"Non lo vedi • Qualcosa è in mezzo")
			return
	if amount(g)<bill(g,key)-.01 or pips(g,key)>g.craft.c.pool:
		return
	fire(g,key,done.at,done.apt)

# What was being cast is lost, and nothing has been paid for it.
func stop(g,why: String):
	if casting.is_empty():
		return
	if not casting.get("channel",false):
		gcd = minf(gcd,.3)
	casting = {}
	if fighting:
		ledger.add("broken")
	g.hero.look.action = 0.
	if why:
		g.say(why)

# The two main blows of who has no class yet.
func release(g,key: int,apt: String):
	var f = g.battle_bar.current()
	var what := "heavy" if key==KEY_J else "echo"
	if key==KEY_K:
		lent = {"primed":chain>=3,"main":f.key if f else 0}
	fill(g,-bill(g,key))
	narrow = key==KEY_K
	if far(g):
		shoot(g,f,what)
	else:
		g.strike = 0.
		launch(g,what,key==KEY_K)
	if key==KEY_K:
		g.echo = 6.
		fulls.eco = g.echo
	judge(g,key,apt)
	chain = mini(3,chain+1) if key==KEY_J else 0

func weigh(g,power: int,counter: bool) -> int:
	var part: float = SHARES.get(kind,1.)*(rhythm(g)*quick(g)/RHYTHM if kind=="auto" else 1.)
	if kind=="auto" and far(g):
		# A caster lives on spells, not on the staff.
		part *= .75
	if kind=="auto" and heart:
		part *= heart.weapon()
	return int(power*role(g).strength*part*(ANSWER if counter else 1.))

# --------------------------------------------------------------- the steps

func play(g,s: Array,k: int,id: String):
	var c = g.craft.c
	var f = g.foes.get(k)
	match s[0]:
		"segno":
			if k: c.mark(k,s[1],s[2],s[3],s[4])
		"energia": fill(g,s[1])
		"carica": c.pool = minf(c.cap,c.pool+s[1])
		"scarica": c.pool = maxf(0.,c.pool-s[1])
		"shell": cover(s[1])
		"paga": c.pay(s[1])
		"togli": c.drop(s[1])
		"togli_segno": c.unmark(k,s[1])
		"filo":
			if k and g.path.vocation=="burattinaio": c.trade.tie(c,k)
		"anima":
			if g.path.vocation=="tessitore": c.trade.take(c,c.trade.kind_of(c,k) if k else "fame")
		"cura": aid(g,s[1])
		"cura_me": c.aid(0,s[1])
		"cura_poi":
			var who := helped(g)
			for i in 4:
				c.later(s[2]*(i+1)/4.,func(): if Rules.standing(g,who): c.aid(who,s[1]/4.))
		"copri":
			var who := helped(g)
			c.a.shelter(who,s[1],s[2])
			shine_on(g,who)
		"purifica": cleanse(g)
		"provoca":
			if f:
				Rules.provoke(g,f,0)
				g.heft.star(g.land,f.actor.position+Vector3.UP*1.8,Color("ffb074"),2.)
				hud.float_text(f.actor,"Guarda te",Color("ffb074"))
		"rallenta": hold(g,f,"rallentato",s[2],s[1])
		"radica": hold(g,f,"radicato",s[1])
		"stordisci": hold(g,f,"stordito",s[1])
		"paura": hold(g,f,"impaurito",s[1])
		"acceca": hold(g,other_or(g,f,id),"accecato",s[1])
		"trasforma": hold(g,f,"trasformato",s[1])
		"silenzia":
			if f:
				if f.singing() and not f.firm:
					cut(g,f)
				hold(g,f,"muto",s[1])
		"fiacca": hold(g,f,"fiacco_t",s[2],s[1])
		"rallenta_tutti","stordisci_tutti","paura_tutti":
			c.fx("ring",g.hero.position,"",s[1])
			for key in c.near(g.hero.position,s[1]):
				if engaged(g,g.foes[key]):
					hold(g,g.foes[key],{"rallenta_tutti":"rallentato","stordisci_tutti":"stordito","paura_tutti":"impaurito"}[s[0]],s[3] if s[0]=="rallenta_tutti" else s[2],s[2] if s[0]=="rallenta_tutti" else 1.)
		_:
			if k and not c.alive(k):
				return
			Spells.play(c,s,k)

func other_or(g,f,id: String):
	for o in g.foes.values():
		if o!=f and engaged(g,o) and o.actor.position.distance_to(g.hero.position)<12. and Rules.tier(g,o)<Rules.BOSS:
			return o
	return f if id else null

func hold(g,f,id: String,seconds: float,value:=1.):
	if not f or not g.foes.has(f.key):
		return
	var s: float = Rules.hold(g,f,id,seconds*(1.+g.craft.book.share("hold") if g.craft.active and g.craft.book and id!="rallentato" else 1.),value)
	if s>0.:
		wake(g,f)
		Rules.anger(g,f,0,20.)
		hud.float_text(f.actor,Rules.HOLDS[id][0],Color(Rules.HOLDS[id][2]))

# The friend an ability of care goes to: the one chosen, or who is worse off.
func helped(g) -> int:
	# The mouse over a companion counts more than the one chosen.
	if hud.over>=0 and Rules.standing(g,hud.over):
		return hud.over
	if friend_>=0 and Rules.standing(g,friend_):
		return friend_
	return g.craft.c.weakest(24.)

func aid(g,n: float):
	var who := helped(g)
	var c = g.craft.c
	c.fx("column",c.a.mate_at(who),"luce",.9)
	c.aid(who,n,"luce")
	shine_on(g,who)
	Rules.care(g,0,n)

func shine_on(g,who: int):
	g.arts.light(g.hero if who==0 else band()[who-1].body,Vector3.UP*2.1,Vector2(1.5,4.2),Color("ffe08a"),true,.9)

func cleanse(g):
	for id in woes.keys():
		if Rules.WOES[id][3]:
			woes.erase(id)
			hud.float_text(g.hero,"Purificato",Color("a8f0e8"))
			return
	for m in band():
		if m.cursed>0.:
			m.cursed = 0.
			hud.float_text(m.body,"Purificato",Color("a8f0e8"))
			return
	g.craft.c.drop("frail")

func grace(g) -> bool:
	if not band().any(func(m): return m.up() and m.life<m.FULL) and g.health>=100:
		g.say("Nessuno è ferito")
		return false
	aid(g,g.arts.grown(g,0,35.))
	return true

func cover(amount_: float):
	shell = minf(45.,shell+amount_)
	lasting = 10.

# ----------------------------------------------------------- the conditions

func holds(g,f,token: String) -> bool:
	var part := token.split(":")
	var id: String = part[1] if part.size()>1 else ""
	var n := float(part[-1]) if part.size()>1 else 0.
	var c = g.craft.c
	var k: int = f.key if f else 0
	match part[0]:
		"fuori":
			if not f:
				return false
			var least := float(part[2]) if part.size()>2 else .1
			var top := 1.
			for r in kit(g).arts+[kit(g).J,kit(g).K]:
				if r[Kits.ID]==id:
					for s in r[Kits.DOES]:
						if s[0]=="segno" and s[1]==id:
							top = s[3]
			return left_on(g,k,id)<least or c.marked(k,id)>0. and c.marked(k,id)<top
		"su":
			if not f:
				return false
			var least := float(part[2]) if part.size()>2 else 1.
			return c.marked(k,id)>=least or left_on(g,k,id)>0. and least<=1.
		"me": return c.has(id)
		"senza": return not c.has(id) or c.buffs[id].left<(float(part[2]) if part.size()>2 else .1)
		"pool": return c.pool>=n
		"pool<": return c.pool<=n
		"ris": return amount(g)>=n
		"basso": return amount(g)<=n
		"vita","vita<","ferito": return g.health<=n
		"vita>": return g.health>=n
		"feriti": return c.a.mate_life(c.weakest(24.))<=n
		"maledetto": return woes.keys().any(func(w): return Rules.WOES[w][3]) or band().any(func(m): return m.cursed>0.)
		"pericolo": return danger(g)
		"fine": return f and Rules.share(g,f)<=.28
		"lungo": return f and (Rules.share(g,f)>.5 or crowd(g,14.)>1 or Rules.tier(g,f)==Rules.BOSS and Rules.share(g,f)>.12)
		"folla": return crowd(g,8. if n<3. else 6.)>=n
		"folla_lui": return f and c.near(f.actor.position,5.).filter(func(o): return engaged(g,g.foes[o])).size()>=n
		"altrui": return f and band().size()>0 and role(g).role=="Tank" and Rules.quarry(g,f)!=0
		"addosso": return f and f.actor.position.distance_to(g.hero.position)<4. and Rules.quarry(g,f)==0
		"lontano": return f and f.actor.position.distance_to(g.hero.position)>=n
		"di_corsa": return f and f.wind<=0. and Rules.quarry(g,f)==0 and not Tactics.afar(f) and Rules.tier(g,f)<Rules.BOSS and Rules.held(f,"radicato")<=0. and Rules.held(f,"rallentato")<=0. and f.actor.position.distance_to(g.hero.position)>3.5
		"calmo": return f and not danger(g) and not Lore.threat(g,2.4)
		"canta": return singer(g)!=null and g.parry_wait>0.
		"zona": return c.within(id,g.hero.position)
		"fuori_zona": return not c.within(id,g.hero.position) and f and f.actor.position.distance_to(g.hero.position)<5.
	return false

# Seconds an effect still has on an enemy.
func left_on(g,k: int,id: String) -> float:
	var c = g.craft.c
	var left := 0.
	if c.marks.has(k) and c.marks[k].has(id):
		left = c.marks[k][id].left
	for d in c.dots:
		if d.k==k and d.id==id:
			left = maxf(left,d.wait+(d.times-1)*d.every)
	for w in g.arts.wounds:
		if w.key==k and w.get("id","")==id:
			left = maxf(left,w.wait+(w.times-1)*w.every)
	return left

func crowd(g,gap: float) -> int:
	return Lore.crowd(g,gap)

# A grave blow is on its way to the hero, or too many of them are at once.
func danger(g) -> bool:
	for f in g.foes.values():
		if f.weave and f.on==0 and f.wind>0. and f.wind<1.5 and f.plan_[Rules.HURT]>=1.2 and engaged(g,f):
			return true
	return g.health<42 and fighting

# ------------------------------------------------------------------ advice

func moment(g,key: int) -> String:
	var f = g.battle_bar.current()
	if not f or not fighting:
		return ""
	match key:
		KEY_V: return ("%s lancia %s"%[singer(g).title,singer(g).chant] if few(g) else "sta lanciando "+singer(g).chant) if g.parry_wait<=0. and singer(g) else ""
		KEY_L: return "via dalla terra che brucia" if Lore.threat(g,1.) else ""
		KEY_H: return "sei sotto metà vita" if g.health<45 and not drunk else ""
	if key in [KEY_J,KEY_K] and not rowed(g,key):
		return "tieni il ritmo" if key==KEY_J else ("adesso rende al massimo" if chain>=3 else "")
	if rowed(g,key):
		var r := row(g,key)
		if heart and not r[Kits.MORE].has("only") and not free_(g,key):
			return heart.moment(r[Kits.ID],f)
		if r[Kits.MORE].has("only") or free_(g,key):
			return r[Kits.WHY]
		return r[Kits.WHY] if r[Kits.BEST].all(func(t): return holds(g,f,t)) else ""
	return art_moment(g,key,f)

func art_moment(g,key: int,f) -> String:
	if own_art(g,key-KEY_5):
		return heart.art_moment()
	var plan: Array = Lore.art(g,key)
	if plan.is_empty():
		return ""
	var gap: float = f.actor.position.distance_to(g.hero.position)
	var spec: Array = g.arts.spec(g,key-KEY_5)
	if spec[4]>0. and gap>spec[4]:
		return ""
	var sort := ""
	var why := ""
	if key==KEY_5 and g.craft.active and g.craft.c.trade.page.has("bodies"):
		# To change body is a choice, not a blow.
		return "cambia corpo" if g.craft.c.advise()==g.craft.PLACE[0] else ""
	if Lore.own(g,key):
		var p: Dictionary = g.craft.page(key-KEY_5)
		sort = Lore.kind(p)[0]
		why = Lore.kind(p)[1]
		if not g.craft.c.ready(g.craft.PLACE[key-KEY_5]):
			return ""
		if p.span>0. and gap>p.span:
			return ""
	elif Lore.ELDER.has(spec[0]):
		sort = Lore.ELDER[spec[0]][0]
		why = Lore.ELDER[spec[0]][1]
	else:
		sort = {Lore.HALT:"regge",Lore.SAVE:"salva"}.get(plan[1],"nutre")
	var song = singer(g)
	match sort:
		"regge": return "regge il colpo che arriva" if danger(g) else ""
		"salva": return "qualcuno è ferito" if g.craft.active and g.craft.c.a.mate_life(g.craft.c.weakest(24.))<=60. else ""
		"ferma":
			if song and g.parry_wait>0.:
				return "spezza il lancio"
			return (why if why else "fermalo") if Rules.tier(g,f)<Rules.BOSS and gap>5. else ""
		"muove": return "raggiungilo" if spec[4]>0. and gap>5. and not far(g) else (why if why and g.craft.active and Lore.own(g,key) and g.craft.c.advise()==g.craft.PLACE[key-KEY_5] else "")
		"nutre","spende": return why if why else "lo scontro è lungo" if holds(g,f,"lungo") else ""
	return why if why else "ferisce più del colpo di base"

# Order of thought of a careful player. Key 0 is a reason to wait.
func advise(g) -> Array:
	if hushed(g):
		return [0,"Non rispondere: resta fermo finché chiama"]
	for place in [g.raid,g.viva,g.vite]:
		var text: String = place.order(g)
		if text:
			return [0,text]
	if not fighting:
		return [0,""]
	var f = g.battle_bar.current()
	var rank := 99
	var best := 0
	var why := ""
	if g.parry_wait<=0. and known(g,KEY_V) and singer(g) and (not strict(g) or singer(g).weave in WORTH or crowd(g,20.)<2):
		return [KEY_V,moment(g,KEY_V)]
	if strict(g) and not few(g) and g.parry_wait<=0. and known(g,KEY_V):
		var other = caster(g)
		if other:
			return [0,"%s lancia %s: sceglilo e interrompi"%[other.title,other.chant]]
	if Lore.threat(g,1.) and g.dash<=0. and known(g,KEY_L):
		return [KEY_L,"via dalla terra che brucia"]
	if g.health<45 and not drunk and known(g,KEY_H) and g.satchel.tonics>0 and g.satchel.wait<=0.:
		return [KEY_H,"sei sotto metà vita"]
	if not casting.is_empty() and casting.get("channel",false):
		return [0,"Resta fermo finché dura"]
	if not f:
		return [0,"Scegli un bersaglio"]
	var thought: Array = heart.think(f) if heart else []
	if few(g):
		if (not thought or thought.size()<3 or not thought[2] or thought[0] in FEW[g.path.vocation].slice(0,2) and thought[0]!="parata") and mender(g,f):
			return [0,"Tocca il %s: cura gli altri"%mender(g,f).title]
		if not thought:
			return [0,"%s torna da sé"%res(g)[0] if res(g)[3]!="furia" else "Aspetta un momento"]
	if thought and (thought.size()>2 and thought[2]):
		return [art_key(thought[0],g) if thought[0] else 0,thought[1]]
	if not heart or heart.leans():
		for key in Lore.CRAFTS:
			if folded(g,key) or heart and heart.shy(key) or Lore.art(g,key).is_empty() or not known(g,key) or Lore.rest(g,key)>0. or not ready(g,key):
				continue
			var reason := art_moment(g,key,f)
			if reason:
				var level := 1 if reason in ["regge il colpo che arriva","qualcuno è ferito","spezza il lancio"] else 7
				if level<rank:
					best = key
					why = reason
					rank = level
	if best:
		return [best,why]
	if thought:
		return [art_key(thought[0],g) if thought[0] else 0,thought[1]]
	if check(g,KEY_K,true)=="" and moment(g,KEY_K):
		return [KEY_K,moment(g,KEY_K)]
	if check(g,KEY_J,true)=="":
		return [KEY_J,moment(g,KEY_J)]
	if check(g,KEY_K,true)=="" and not far(g):
		return [KEY_K,"lo tieni sotto pressione"]
	var no := check(g,KEY_J,true)
	return [0,"Aspetta: %s torna da sé"%res(g)[0] if "insufficiente" in no else no]

# Who mends the others and is not the one being struck, for the first seconds
# in which he could be chosen: after that the choice has been made.
var healer_known := 0.
func mender(g,chosen):
	if healer_known>7.:
		return null
	for f in g.foes.values():
		if f!=chosen and f.duty==Tactics.HEAL and engaged(g,f) and g.near(f.actor.position,voice(g)):
			return f
	return null

# The line that explains the light never goes away where there is no other.
func learnt(g,key: int) -> bool:
	return not few(g) and super.learnt(g,key)

func judge(g,key: int,apt: String):
	var id := label(g,key)
	if not tally.has(id):
		tally[id] = [0,0]
	tally[id][1] += 1
	if apt:
		tally[id][0] += 1
		skill[id] = skill.get(id,0)+1
	else:
		skill[id] = mini(skill.get(id,0),1)

# What a page says of the main blows.
func words(g,key: int) -> Array:
	if rowed(g,key):
		var r := row(g,key)
		if r[Kits.ID]=="parata" and strict(g):
			return ["Per un secondo fermi il prossimo colpo, di qualunque forza: 20 Furia, e il nemico perde molto Equilibrio. Troppo presto non perdi nulla, ma torna pronta dopo 5 secondi.","%s: %s."%[Kits.SPOKEN[r[Kits.KIND]],r[Kits.WHY]]]
		return [r[Kits.WHAT],"%s: %s."%[Kits.SPOKEN[r[Kits.KIND]],r[Kits.WHY]]]
	if key==KEY_V:
		return ["Spezza ciò che il nemico sta lanciando. Per 5 secondi non lancia altro e per 4 subisce un quarto in più; tu recuperi 15 %s."%res(g)[0],"Una barra gialla si riempie. Quelle grigie con il lucchetto non si interrompono."]
	return []

# ------------------------------------------------------------- blows landed

func tell_class(g,key: int,payload: Dictionary,special: bool):
	var a = g.craft
	if not a.active:
		return
	a.rouse(key)
	match payload.get("duel",""):
		"auto":
			# The weapon by itself does not fill what is counted in points.
			if a.c.trade.data().pool.max>12.:
				a.news.append(["blow",key,false])

func sealing(_f) -> bool:
	return chain==2

func daze(g,f,seconds: float):
	if not on:
		super.daze(g,f,seconds)
		return
	hold(g,f,"stordito",minf(seconds,3.))

func crack(g,_f,_count:=1):
	if g:
		fill(g,6.)

func struck(g,f,how: String,damage: int) -> int:
	f.pressed = 8.
	attend(g)
	wake(g,f)
	if how!="auto" and Rules.held(f,"trasformato")>0.:
		Rules.loosen(f,"trasformato")
	if heart and crediting==0:
		damage = heart.dealt(f,damage,how)
	if how and crediting==0:
		match how:
			"auto": if not heart or not heart.fed(): fill(g,{"furia":7.*weapon_pace(g),"pool":0.}.get(res(g)[3],0.))
			"echo":
				if lent.get("primed",false):
					damage = int(damage*PRIMED+20.)
					f.burst = 3
					g.heft.star(g.land,f.actor.position+Vector3.UP*1.2,Color("ffb04a"),3.4)
					g.heft.kick(g.camera,.6,g.facing)
					Foley.at(g.land,f.actor.position,"deep",0.,.9)
				var fx: Dictionary = Lore.main_(g,KEY_K)[Lore.FX]
				if fx.has("execute") and Rules.share(g,f)<.33:
					damage = int(damage*1.4)
				if fx.has("hold") and Rules.tier(g,f)<Rules.BOSS:
					hold(g,f,"stordito",fx.hold)
	if crediting==0 and strict(g): damage = maxi(1,int(damage*(Director.power(g) if led(g,f) else Director.GREAT.get(g.path.vocation,1.))))
	f.cracks = 3 if marked(g,f) else 0
	f.fading = 2.
	return maxi(1,int(Rules.suffer(g,f,damage*(Kits.tune(g,0)*(Kits.FOUNDRY.get(g.path.vocation,1.) if g.raid.on() else 1.) if g.craft.active and crediting==0 else 1.),how)))

func marked(g,f) -> bool:
	return heart.ripe(f) if heart else chain>=2

# The wound in the measure of the saves, and the hate it earns.
func toll(g,foe,damage: int) -> int:
	Rules.anger(g,foe,doer(g),damage*share(g,foe)/maxf(1.,g.encounter.full(g,foe))*Rules.LIFE_WORTH)
	hud.dealt(foe,damage,crediting)
	return super.toll(g,foe,damage)

# Whose blow this is: the hero, a companion, or one of the servants.
func doer(g) -> int:
	if crediting==0 and strict(g) and g.craft.c.by_n: return Rules.SERVANT+g.craft.c.by_n
	return crediting

func share(g,foe) -> float:
	var n := 0
	if not g.raid.on():
		n = band().size()
	return super.share(g,foe)/(1.+.08*n)/(1. if novice(g) or g.raid.on() else (FIRM if strict(g) else HARDY)[Rules.tier(g,foe)])

# The chapter where a character wakes has its own pace, waves by the clock
# and lone heroes with four abilities: there nobody stands longer or calls.
func novice(g) -> bool:
	return g.path.level()<=3 and g.onset.on(g) and not g.onset.back()

# One mistake hurts, it does not end the fight: no single blow of these takes
# more than this part of a whole life. Two do. Great enemies keep their own.
const MOST := 60
func most(g,f,damage: int) -> int:
	return mini(damage,MOST) if strict(g) and (yard or Rules.tier(g,f)<Rules.BOSS) else damage

func soak(g,f,damage: int) -> int:
	attend(g)
	var part: float = f.strain if f.strain>0. else f.force_()*Rules.force(g,f)
	var skin: float = Kits.tune(g,1) if g.craft.active else 1.
	if strict(g): skin *= FLESH.get(g.path.vocation,1.)
	# Whoever leads a fight already strikes hard enough, and now stands longer.
	if strict(g) and not yard: skin *= HEAVY if not f.light and Rules.tier(g,f)==Rules.COMMON else .85
	if yard: skin *= yard.bite*(yard.grave if not f.light and f.chant==Rules.SPELLS.lancia_o[Rules.NAME] else 1.)
	if g.raid.on() and f==g.raid.boss and f.move and f.move[0]==f.BLOWS.stormo[0]:
		# The stroke of the bell spares nobody: it is there to be run from.
		skin = maxf(1.,skin)
	# What is worn and what one is born with take away at most a third.
	var young: float = EASY if novice(g) else GENTLE if g.path.level()<=2 and lessons<PACKS.size() else 1.
	var whole: float = director.pain(g,f,damage)*role(g).soak*Kits.young(g,1)*young+crumbs if led(g,f) else maxf(damage,Rules.harm(f)*.67)*part*SCALE*role(g).soak*skin*young+crumbs
	damage = maxi(1,int(whole))
	crumbs = clampf(whole-damage,-1.,1.)
	var kind_: String = res(g)[3]
	if kind_=="furia":
		fill(g,3.+damage*.7)
	var whole_ := damage
	if heart:
		damage = heart.hurt(f,damage)
		if damage<=0:
			ledger.add("avoided",whole_)
			return 0
	damage = most(g,f,damage)
	if not casting.is_empty() and shell<1. and not (g.craft.active and g.craft.c.shield>=1.) and slowed<2:
		slowed += 1
		if casting.get("channel",false):
			casting.left = maxf(.05,casting.left-.3)
		else:
			casting.left = minf(casting.time,casting.left+.25)
	var held := mini(damage,int(shell))
	shell -= held
	if damage>held and neat(g) and shows("numeri"): g.impact.number(g.land,g.hero,damage-held,not f.light,false,true,Color("ff6a58"))
	hud.taken_(f,damage-held)
	ledger.add("avoided",maxi(0,whole_-damage+held))
	ledger.add("light" if f.light else "prepared",damage-held)
	ledger.blow("Colpi leggeri" if f.light else (f.chant if f.chant else f.cue().get_slice(" • ",0)),damage-held)
	return damage-held

# ----------------------------------------------------------- interruptions

func singer(g):
	var chosen = g.battle_bar.current()
	if chosen and chosen.singing() and not chosen.firm and g.near(chosen.actor.position,voice(g)):
		return chosen
	if few(g):
		# One key and one tap: what is worth breaking is found by itself. When to
		# press is still to be seen, and a press on nothing is lost.
		return caster(g)
	if strict(g):
		# Breaking a spell is a choice: first one looks at who is casting it.
		return null
	var best = null
	var gap := voice(g)
	for foe in g.foes.values():
		if foe.singing() and not foe.firm and foe.get("calling")!=true and foe.actor.position.distance_to(g.hero.position)<=gap:
			best = foe
			gap = foe.actor.position.distance_to(g.hero.position)
	return best

# Somebody else who is casting what should not end.
func caster(g):
	for foe in g.foes.values():
		if foe!=g.battle_bar.current() and foe.singing() and not foe.firm and foe.weave in WORTH and engaged(g,foe) and g.near(foe.actor.position,voice(g)):
			return foe
	return null

# Whoever breaks it: the spell is lost, the voice too for a while.
func cut(g,foe) -> bool:
	if foe.wind<=0. or foe.firm or not foe.singing():
		return false
	foe.stone = false
	foe.stagger()
	foe.hoarse = LOCK
	foe.held.scoperto = [EXPOSED,1.,EXPOSED]
	foe.wait = maxf(foe.wait,1.)
	hud.float_text(foe.actor,"Interrotto",Color("ffe09c"))
	return true

func interrupt(g):
	if g.ride.busy(g) or not known(g,KEY_V) or g.roll>0.:
		return
	if woes.has("stordito_n") or woes.has("paura_n"):
		return
	if g.parry_wait>0.:
		return
	var foe = singer(g)
	if not foe and strict(g) and fighting and (g.battle_bar.current() or caster(g)):
		# A bad moment costs nothing but the press: what is lost is the time of
		# who was not looking.
		var f = g.battle_bar.current()
		var other = caster(g)
		if other:
			# The first press looks at who is casting, the next one breaks it.
			g.battle_bar.selected = other.actor.get_instance_id()
			g.say("%s • Premi ancora per interrompere"%other.title)
			return
		ledger.refuse("Interrompi a vuoto")
		g.say("Questo colpo non si interrompe • Usa una difesa" if f.singing() else "Il bersaglio non sta lanciando")
		return
	if not foe:
		var f = g.battle_bar.current()
		deny(g,"Questo colpo non si interrompe • Usa una difesa" if f and f.singing() and f.firm else "Nessun lancio da interrompere entro %d metri"%int(voice(g)))
		return
	judge(g,KEY_V,"lancio")
	var name_: String = foe.chant
	cut(g,foe)
	broken += 1
	ledger.add("cuts")
	g.parry_wait = INTERRUPT
	g.hero.brace = .32
	fill(g,15.)
	if g.craft.active:
		g.craft.news.append(["moment","spezza",foe.key])
	Rules.anger(g,foe,0,40.)
	g.arts.face(g,foe)
	g.impact.sparks(g.land,foe.actor.position+Vector3.UP*.3,Color("ffe09c"))
	g.heft.star(g.land,foe.actor.position+Vector3.UP*1.5,Color("ffe09c"),2.6)
	Foley.play(g.land,"parry",0.,.9)
	if not few(g): g.say("%s interrotto • Per %d secondi non lancia, ed è scoperto"%[name_,int(LOCK)])

# -------------------------------------------------------------- the enemies

func band() -> Array:
	return g_.raid.mates if g_ and g_.raid.on() else (squad if squad.all(func(m): return m.here) else [])

func prey(g,foe=null) -> Vector3:
	return g.hero.position if foe==null or not on or g.raid.on() else Rules.spot(g,Rules.quarry(g,foe))

func guarded(foe=null) -> bool:
	return on and foe!=null and g_!=null and not g_.raid.on() and Rules.quarry(g_,foe)>0

func enroll(g,foe):
	Rules.enlist(g,foe)
	foe.stone = Rules.tier(g,foe)==Rules.BOSS

# Those who keep the habits written for them, and only learn to hate.
func old_way(g,foe) -> bool:
	return not on or g.raid.on() or foe.get("breed")!=null or foe.get("folk")!=null or foe.get("bird")!=null or foe.get("calling")==true

func compose(g,foe,at: Vector3):
	foe.weave = ""
	foe.firm = false
	if old_way(g,foe):
		super.compose(g,foe,at)
		return
	var great := Rules.tier(g,foe)
	if not foe.has_method("war_book") and (great==Rules.BOSS or not foe is Husk or great==Rules.STRONG and foe.kind in [Husk.DIGGER,Husk.THIEF]):
		# The great ones of the story keep their own blow on the ground, one time
		# in three. The others are read on the bar over their head.
		match foe.blows%3:
			0: Rules.begin(g,foe,"schianto" if foe.blows%2 else "colpo")
			1:
				var id = foe.kind if foe.get("kind")!=null else foe.key
				var song: Array = foe.song if foe.song else foe.CHANTS.get(id,[])
				Rules.begin(g,foe,"canto",[song[0] if song else "Grido del Velo",2.8,true,1.6,0.,"Interrompi",0])
			2:
				foe.blows += 1
				foe.chant = ""
				foe.spell = 0
				foe.prepare(at)
				if foe.get("calling")!=true:
					foe.swing = 0.
		return
	var id := Rules.choose(g,foe)
	if id:
		Rules.begin(g,foe,id)
	else:
		foe.wait = .5

# Its blows wait for their turn, and their numbers come from combat_director.gd.
# Great enemies keep those written for them.
func led(g,f) -> bool:
	return strict(g) and Rules.tier(g,f)<Rules.BOSS

func own_art(g,slot: int) -> Array:
	return heart.own_art(slot) if heart and strict(g) and heart_of==g.path.vocation else []

func post(g,f,aim: Vector3,span: float,arm: float) -> Array:
	return director.post(g,f,aim,span,arm) if led(g,f) else []

# How many may prepare something at the same time.
func turn(g,who) -> bool:
	if led(g,who):
		return director.may_prepare(g,who)
	if old_way(g,who):
		return super.turn(g,who)
	var busy := 0
	for foe in g.foes.values():
		if foe!=who and foe.wind>0. and engaged(g,foe):
			busy += 1
	return busy<2 or Rules.tier(g,who)==Rules.BOSS

var aside := false
func jab(g,foe,gap: float) -> bool:
	if foe.beat>0. or foe.get("calling")==true:
		return false
	if gap>4.5 and not old_way(g,foe) and not sight(g,foe.actor.position,prey(g,foe)):
		return false
	if led(g,foe) and not director.may_strike(g,foe):
		return false
	if old_way(g,foe):
		return super.jab(g,foe,gap)
	foe.beat = (2.1 if gap<=4.5 else 2.6)*slow(g)
	if gap>4.5:
		if led(g,foe) and foe.duty==Tactics.CAST and foe.fixed_left<=0. and Rules.quarry(g,foe)>0:
			# One bolt in two of a caster looks for the hero behind who is in front.
			aside = not aside
			if aside:
				bolt(g,foe.actor.position,g.hero.position,Color("9fc4ff"))
				foe.light = true
				return Rules.strike(g,foe,0,foe.LIGHT)
		bolt(g,foe.actor.position,prey(g,foe),Color("9fc4ff"))
		return graze_or_mate(g,foe)
	foe.swing = foe.SWING
	return false

func swinging(g,foe,dt: float) -> bool:
	var had: float = foe.swing
	foe.swing = maxf(0.,had-dt)
	if strict(g) and not old_way(g,foe):
		# The arm falls while the feet go on: who runs is not left behind.
		var aim := prey(g,foe)
		var way: Vector3 = (aim-foe.actor.position).slide(Vector3.UP)
		if way.length()>1.6:
			foe.actor.position = g.land.walkable(foe.actor.position,foe.actor.position+way.limit_length(gait(g,foe,HUNT,way.length())*dt))
	if foe.actor.get("hand")!=null and had==foe.SWING:
		foe.actor.hand = -foe.actor.hand if foe.actor.hand else 1
	if foe.actor.get("look"):
		foe.actor.pose(dt,0.,foe.swing,0.,0.)
	if had>foe.LANDING and foe.swing<=foe.LANDING and foe.actor.position.distance_to(prey(g,foe))<=3.6*maxf(1.,foe.actor.scale.x):
		return graze_or_mate(g,foe)
	return false

func graze_or_mate(g,foe) -> bool:
	foe.light = true
	if not on or g.raid.on():
		return true
	return Rules.strike(g,foe,Rules.quarry(g,foe),foe.LIGHT)

func landed(g,foe,hit: bool) -> bool:
	if foe.weave:
		if not foe.firm:
			ledger.add("through")
		return Rules.finish(g,foe)
	if not on or g.raid.on():
		return super.landed(g,foe,hit)
	var sung: bool = foe.chant!=""
	var who := Rules.quarry(g,foe)
	if sung:
		if foe.duty and not Tactics.finish(g,foe):
			return false
		g.impact.sparks(g.land,foe.actor.position+Vector3.UP,Color("ffd070"))
		return Rules.strike(g,foe,who,1.4)
	for i in band().size():
		if band()[i].up() and foe.contains(band()[i].body.position):
			Rules.strike(g,foe,i+1,1.2)
	foe.strain = 1.35*Rules.force(g,foe) if hit else 0.
	return hit

func bolt(g,from: Vector3,to: Vector3,tint: Color):
	var wisp: Node3D = g.arts.wisp(g,from+Vector3.UP*1.4,tint,.55)
	var tween := wisp.create_tween()
	tween.tween_property(wisp,"position",to+Vector3.UP*1.1,.16)
	tween.tween_callback(wisp.queue_free)

# True while an enemy is not its own master.
func mind(g,foe,dt: float) -> bool:
	return Rules.possessed(g,foe,dt)

func gait(g,foe,usual: float,gap: float) -> float:
	if strict(g) and gap>1.6 and not (gap<4. and foe.duty in [Tactics.HEAL,Tactics.CAST,Tactics.CALLER]):
		usual = maxf(usual,CHASE if gap>5. else HUNT)
	return Rules.stride(g,foe,usual,gap)

# Whoever strikes from afar comes closer when something is in the way.
func arm_of(g,foe,usual: float,aim: Vector3) -> float:
	var arm: float = Tactics.FAR+1.5 if foe.duty in [Tactics.HEAL,Tactics.CAST,Tactics.CALLER] and not Rules.silent(foe) else usual
	return arm if arm<4.5 or sight(g,foe.actor.position,aim) else 2.4

# Far from the numbers that the lands give to their own.
const CALLED := 990000

func can_call(g,_f) -> bool:
	return not novice(g) and range(CALLED,CALLED+6).any(func(k): return not g.foes.has(k))

# One more of them, weaker, out of the shadow.
func call_in(g,f,kind_:=0,part:=.45,name_:=""):
	for key in range(CALLED,CALLED+6):
		if g.foes.has(key):
			continue
		var spot: Vector3 = g.land.walkable(f.actor.position,f.actor.position+Vector3.RIGHT.rotated(Vector3.UP,clock+key)*2.6)
		var foe = Husk.new(g.land,key,kind_,spot,key)
		foe.set_meta("called",true)
		foe.set_meta("raised",true)
		foe.vital = maxi(20,int(g.encounter.full(g,f)*part/maxf(1.,share(g,f)/share_of(g,foe))))
		foe.harm = maxi(5,int(Rules.harm(f)*.7))
		foe.rank = f.rank
		# It follows the fight of who called it, wherever that goes.
		foe.leash = maxf(30.,f.get("leash") if f.get("leash") else 0.)
		if name_:
			foe.title = name_
		g.foes[key] = foe
		g.remaining[key] = foe.vital
		foe.alert = true
		if f.get_meta("yard",-1)>=0:
			foe.set_meta("yard",f.get_meta("yard"))
		g.heft.release(g.land,spot,Color("9d7bff"),1.1)
		return foe
	return null

func share_of(g,foe) -> float:
	g.foes[foe.key] = foe
	var s := share(g,foe)
	g.foes.erase(foe.key)
	return s

func nearest(g):
	var best := INF
	for foe in g.foes.values():
		var gap: float = foe.actor.position.distance_to(g.hero.position)
		if g.battle_bar.valid(foe) and engaged(g,foe) and Rules.held(foe,"trasformato")<=0. and gap<best:
			best = gap
			g.battle_bar.selected = foe.actor.get_instance_id()

# ------------------------------------------------------------ on the hero

func afflict(g,id: String,seconds: float,n: float):
	if g.guard>0. and id!="frattura_n":
		return
	var had: float = woes.get(id,{}).get("n",0.)
	woes[id] = {"left":seconds,"full":seconds,"n":had+n if id=="frattura_n" else 1.,"wait":Rules.WOES[id][4]}
	hud.float_text(g.hero,Rules.WOES[id][0],Color(Rules.WOES[id][2]))

func tread() -> float:
	if woes.has("stordito_n"):
		return 0.
	return .5 if woes.has("lento_n") else 1.

func suffer_woes(g,dt: float):
	for id in woes.keys():
		var w: Dictionary = woes[id]
		var plan: Array = Rules.WOES[id]
		w.left -= dt
		if plan[4]>0.:
			w.wait -= dt
			if w.wait<=0.:
				w.wait += plan[4]
				var bite_ := int(plan[5]*w.n)
				if g.craft.active and g.craft.c.shield>0.:
					var held := minf(g.craft.c.shield,bite_)
					g.craft.c.shield -= held
					bite_ -= int(held)
				g.health = maxi(1,g.health-bite_)
				ledger.add("steady",bite_)
				graze(g)
		if w.left<=0.:
			woes.erase(id)

# ----------------------------------------------------------------- the time

func quiet() -> float:
	return heart.quiet() if heart and on else 1.

func breathe(g,dt: float):
	var plan := res(g)
	var n: float = plan[4]
	match plan[3]:
		"furia":
			if not fighting and calm>4.:
				energy = maxf(0.,energy-dt*4.)
			return
		"pool": return
		# The bottom of the well fills quicker: whoever is dry is slow, not idle.
		"mana": n = n*(DRY if energy<30. else 1.) if fighting else 14.
		"energia": n = n*quick(g) if fighting else 26.
	var gain: float = dt*(heart.breath_(n) if heart else n)
	var top: float = heart.brim() if heart else FULL
	if fighting:
		ledger.add("spilled",maxf(0.,energy+gain-top))
	energy = minf(top,energy+gain)

func free_hand(g,f) -> bool:
	if not casting.is_empty() and not moving_ok(g,casting.key):
		return false
	if woes.has("stordito_n") or woes.has("paura_n") or Rules.held(f,"trasformato")>0.:
		return false
	if strict(g) and (turned(g,f) or far(g) and not armed(g) and moving(g)):
		return false
	return g.near(f.actor.position,reach(g,f)) and (armed(g) or sight(g,g.hero.position,f.actor.position))

func tick(g,dt: float):
	g_ = g
	attend(g)
	refused_wait = maxf(0.,refused_wait-dt)
	for id in rests.keys():
		rests[id] -= dt
		if rests[id]<=0.:
			rests.erase(id)
	for id in procs.keys():
		procs[id].left -= dt
		if procs[id].left<=0.:
			procs.erase(id)
	for f in g.foes.values():
		if f.enlisted:
			Rules.age(g,f,dt)
			f.stone = Rules.tier(g,f)==Rules.BOSS
			if f.get("alert")==false and f.hate:
				f.hate.clear()
				f.quarry = -1
	if yard:
		yard.tick(g)
	company_tick(g,dt)
	super.tick(g,dt)
	if strict(g): director.tick(g,dt)
	healer_known = healer_known+dt if fighting and mender(g,g.battle_bar.current()) else (0. if not fighting else healer_known)
	ledger.tick(g,dt)
	if woes:
		suffer_woes(g,dt)
	ahead = true
	if not fighting:
		if calm>3.:
			drunk = false
		if woes and calm>1.:
			woes.clear()
		if calm>8.:
			procs.clear()
			chain = 0
		if calm>5.:
			for key in range(CALLED,CALLED+6):
				if g.foes.has(key) and not trial:
					g.land.road.remove(g,key)
	pulse -= dt
	if pulse<=0.:
		pulse = .5
		if not trial and not fighting and calm>1.5 and not g.panel and welcomed and g.craft.active:
			learn(g)

# New abilities with the levels.
func learn(g):
	var lv: int = g.path.level()
	if grown_to==0:
		grown_to = 1
	if lv<=grown_to:
		grown_to = lv
		return
	var fresh := BAR.filter(func(key): return row(g,key)[Kits.LV]>grown_to and row(g,key)[Kits.LV]<=lv)
	grown_to = lv
	if fresh:
		hud.teach("NUOVE ABILITÀ" if fresh.size()>1 else "NUOVA ABILITÀ",fresh)

func story(g):
	if not welcomed and within(g,17.) and not g.panel:
		welcomed = true
		g.stick = Vector2.ZERO
		lessons = maxi(lessons,1)
		grown_to = maxi(1,g.path.level())
		var keys := [KEY_J,KEY_K,KEY_V]+(BAR.filter(func(key): return known(g,key)) if g.craft.active else [])
		hud.teach("UN COMBATTIMENTO PIÙ TATTICO",keys,g.path.trade()+" • "+role(g).role+("\n%s: %s"%[kit(g).heart[0],kit(g).heart[1]] if g.craft.active else "")+"\nScegli un nemico: l’arma colpisce da sola. Conta quale abilità scegli, non quanto premi. Interrompi le barre gialle, tieni una difesa per quelle grigie.")
		return
	if not briefed and lessons>=2 and duties(g,17.):
		briefed = true
		g.stick = Vector2.ZERO
		hud.teach("OGNI NEMICO HA UN RUOLO",[KEY_V],"\n".join([Tactics.HEAL,Tactics.CAST,Tactics.BRUTE,Tactics.LEAD,Tactics.KNIFE,Tactics.CALLER].map(func(i): return Tactics.DUTY[i][0]+" • "+Tactics.DUTY[i][3])))
		return
	if fighting:
		rested = false
		return
	if slain and calm>1.6:
		slain = 0
		tally = {}
		if lessons<PACKS.size():
			lesson(g)
	if calm>6. and not rested:
		rested = true
		for foe in g.foes.values():
			if foe.get("alert")==null and g.battle_bar.valid(foe):
				g.remaining[foe.key] = g.encounter.full(g,foe)
				foe.hate.clear()

func hush():
	super.hush()
	woes.clear()
	procs.clear()

# ----------------------------------------------------------- the companions

# Who goes with the hero now. A healer alone is never sent out alone.
func wished(g) -> Array:
	if g.raid.on() or g.party or g.spirit or g.archive.inside(g) or not g.craft.active or g.sea.place(g.hero.position)==g.sea.ABOARD and not fighting:
		return []
	if company.is_empty() and Lore.healer(g) and fighting and not trial:
		return ["oreste"]
	return company

func company_tick(g,dt: float):
	var now := wished(g)
	if squad.map(func(m): return m.id)!=now and not (fighting and now.is_empty() and squad):
		if not (company.is_empty() and squad and calm<5. and not g.raid.on()):
			for m in squad:
				m.leave()
			squad = []
			for i in now.size():
				squad.append(Squad.new(g,now[i],g.land.walkable(g.hero.position,g.hero.position+Vector3([-1.7,1.7][i],0,1.2).rotated(Vector3.UP,g.hero.rotation.y)),i))
				g.heft.release(g.land,squad[i].body.position,Color("ffe08a"),1.)
	for m in squad:
		m.tick(g,dt)

func recruit(g,id: String):
	if fighting:
		g.say("Non durante uno scontro")
		return
	if id in company:
		company.erase(id)
	elif company.size()<2:
		company.append(id)
	else:
		company = [company[1],id]
	g.save()

func command(g,id: String):
	order_ = id
	match id:
		"tieni": post_ = g.hero.position
		"concentra":
			var f = g.battle_bar.current()
			focus = f.key if f else 0
	if squad.is_empty():
		g.say("Nessun compagno con te • Scegline uno da Compagnia")
	else:
		g.say("Compagni • "+ORDER_NAMES[id])

# ---------------------------------------------------------------- the trial

func open(g):
	yard = (load("res://war_bench.gd") if bench else preload("res://war_yard.gd")).new()
	trial = true
	start(g)
	g.path.owned[0] = true
	g.ride.told = false
	g.ride.news = true
	g.battle_bar.last_xp = g.path.xp()
	yard.setup(g,self)

func welcome(g):
	if trial:
		yard.welcome(g)

func restart(g,done:=0):
	if yard:
		yard.restart(g,done)

func fell(g,foe):
	yard.fell(g,foe)

func lost(g,by: String):
	ledger.fall(g)
	yard.lost(g,by)

func target(g) -> Vector3:
	return yard.target(g)

func guide(g,q) -> String:
	if trial:
		return yard.guide(g,q)
	var foe = g.battle_bar.current()
	var hint := "Tocca un nemico o premi Tab per cambiare bersaglio"
	return q.step(g,"Scontro",foe.actor.position if foe else g.hero.position,60.,hint,hint,[],"Le barre gialle si interrompono. Per quelle grigie tieni pronta una difesa. Il tuo colpo grande rende di più quando le condizioni ci sono tutte.")
