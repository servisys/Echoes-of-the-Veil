extends Node3D
const Valley = preload("res://valley.gd")
const Path = preload("res://path.gd")
const Ranks = preload("res://ranks.gd")
const Dice = preload("res://dice.gd")
var land := Valley.new()
var hero: Node3D
var camera := Camera3D.new()
const Relics = preload("res://relics.gd")
const Overture = preload("res://overture.gd")
const Native = preload("res://native.gd")
const Full = preload("res://full.gd")
const CharacterSheet = preload("res://character_sheet.gd")
var satchel := preload("res://satchel.gd").new()
var masters := preload("res://masters.gd").new()
var heft := preload("res://heft.gd").new()
var gore := preload("res://gore.gd").new()
# Metres left of the step that carries a blow to its target, and its way.
var reach_left := 0.
var reach_way := Vector3.ZERO
var loot := preload("res://loot.gd").new()
const Party = preload("res://party.gd")
var party: Party
var impact := preload("res://impact.gd").new()
var descent := preload("res://descent.gd").new()
var riposte := 0.
var resonance := 0.
var combo := 0
var chain_left := 0.
var queued_hit := false
var key_attack := false
var parry_wait := 0.
var counter_target := 0
const BUFFER := .16
const Collector = preload("res://collector.gd")
var lantern := false
const Vesper = preload("res://vesper.gd")
var quest := preload("res://quest_guide.gd").new()
var seeking := 0
var feather := false
var brina := preload("res://brina.gd").new()
const Passage = preload("res://passage.gd")
var passage := Passage.new()
var bane:
	get:
		return land.bane
var rise:
	get:
		return land.rise
var isle:
	get:
		return land.isle
var sea:
	get:
		return land.sea
var alba:
	get:
		return land.alba
var sides:
	get:
		return land.sides
var raid:
	get:
		return land.raid
var lands := preload("res://lande.gd").new()
var viva := preload("res://valbruma_viva.gd").new()
# The other living lands, and the clock they share.
var vite := preload("res://contrade.gd").new()
var onset := preload("res://esordio.gd").new()
var deep := preload("res://fondocorvo.gd").new()
var archive := preload("res://archive.gd").new()
var salt := preload("res://salt_pass.gd").new()
# Horse, cart and boat.
var ride := preload("res://ride.gd").new()
var chorus := preload("res://chorus.gd").new()
var village := preload("res://valbruma.gd").new()
var path := Path.new()
var forms := preload("res://forms.gd").new()
const Heroes = preload("res://heroes.gd")
const Roster = preload("res://roster.gd")
const Cloud = preload("res://cloud.gd")
const Account = preload("res://account.gd")
const Renew = preload("res://renew.gd")
const Rescue = preload("res://rescue.gd")
# Empty: one of the characters of this device, see heroes.gd.
var file := ""
var who := ""
# Whether the character can be changed from the menus.
var rostered := false
# The characters are on screen and the world waits.
var choosing := false
var stage := 0
var health := 100
var discovered := false
var spirit := false
var cloister := preload("res://cloister.gd").new()
var phase := 0
var solved := 0
var fate := 0
var foes := {}
var encounter := preload("res://encounter_bar.gd").new()
var battle_bar := preload("res://battle_bar.gd").new()
var arts := preload("res://arts.gd").new()
# The rules of the class, its path and its evolution.
var craft := preload("res://solo_arena.gd").new()
# The slow fight, only in its own trial.
const Duel = preload("res://duel.gd")
# The tactical combat, or the slow fight it grew from (Opzioni). The trials of
# the slow fight and the groups (party.gd) keep their own.
var duel: Duel = Duel.new() if Duel.classic() else preload("res://war.gd").new()
var atlas := preload("res://atlas.gd").new()
var combat_zoom := 0.0
var remaining := {}
var strike := 0.0
# Until the next blow may start: a class can be slower than the swing itself.
var rest_left := 0.
var echo := 0.0
var dash := 0.0
var guard := 0.0
var overlook := 0.
const Motion = preload("res://movement.gd")
var running := false
var pace := 0.
var jump := 0.
var roll := 0.
var rush := 0.0
const TURN_RATE := PI
# The heading of the character. The camera sits behind it, plus the offset
# left by looking around with the left mouse button.
var travel_yaw := 0.
var orbit_offset := 0.
# Whether the body still has to turn toward the heading.
var align := false
var autorun := false
# Explicit camera changes (travel, touch and Orienta) start a new heading.
var yaw: float:
	get:
		return travel_yaw+orbit_offset
	set(value):
		travel_yaw = value
		orbit_offset = 0.
const LOOK_SENSITIVITY := .006
# Right button steers, left button looks around, both together run forward.
var mouse_look := false
var orbiting := false
var pressed_at := Vector2.ZERO
var dragged := 0.
var swipe := Vector2.ZERO
const DRAG := 5.
const SPIKE := 180.
# Positive pitch places the camera above its target. INF uses automatic framing.
var look_pitch := INF
var zoom := 7.4
var stick := Vector2.ZERO
var finger := -1
var pad := preload("res://thumbstick.gd").new()
var turning := -1
var held_keys := {}
# A second finger on the view changes the distance.
var pinch := -1
var spots := {}
var touched := 0.
# Where and when the thumb of the stick came down: a tap there chooses too.
var thumb_at := Vector2.ZERO
var thumb_when := 0
# In a fight a finger need not be exact.
const SLACK := 58.
var repeat_timer := 0.0
var facing := Vector3.FORWARD
var elapsed := 0.0
var gesture_time := 0.
var hud := CanvasLayer.new()
const HudLine = preload("res://hud_line.gd")
var status := HudLine.new()
var task := HudLine.new()
var note := HudLine.new()
var panel: PanelContainer
var message_time := 0.0
var buttons := {}
var speaker := preload("res://speaker.gd").new()
var score := preload("res://score.gd").new()

func _ready():
	if Full.switch():
		# This start is over: the next one draws with the other renderer.
		process_mode = PROCESS_MODE_DISABLED
		return
	path.teach = Ranks.share.bind(self)
	loot.trade = path.attire
	add_child(land)
	hero = land.figure(Valley.START,"419855","79fff1")
	hero.look = preload("res://champion.gd").attach(hero,"hero")
	gore.setup(land)
	add_child(camera)
	camera.fov = 52
	# Far enough for the citadel. Everything else hides in the fog.
	camera.far = 420
	add_child(hud)
	skin.complete_fonts()
	Foley.ambience(self)
	score.setup(self)
	layout()
	var seat := Party.mode()
	var invitation: Party.PrivateSession
	if get_tree().has_meta("pending_party"):
		invitation = get_tree().get_meta("pending_party")
		get_tree().remove_meta("pending_party")
		seat = invitation.seat
	if seat!=0:
		party = Party.new()
		party.name = "Party"
		add_child(party)
		view()
		party.begin(self,seat,invitation)
		return
	forms.build(land,hero)
	chorus.build(land)
	village.build(land)
	salt.build(land)
	satchel.build(self)
	lands.build(self)
	viva.build(self)
	vite.build(self)
	land.debris = preload("res://breakage.gd").new()
	land.debris.build(self)
	# A separate save lets the owner try a chapter without finishing the story.
	var trial: String = land.road.trial()
	if trial in ["scontro","tattica","banco"]:
		# Always from the start, with nothing to save.
		file = ""
	elif trial:
		file = "user://prova-%s.cfg"%trial
	elif not file:
		rostered = true
		Account.begin(self)
		Renew.begin(self)
		Cloud.begin(self)
		file = Heroes.begin()
	var data := Heroes.read(file) if file else null
	if data:
		who = Heroes.called(data) if rostered else ""
		stage = clampi(data.get_value("hero","stage",0),0,4)
		health = clampi(data.get_value("hero","health",100),1,100)
		hero.position = data.get_value("hero","position",Valley.START)
		discovered = data.get_value("hero","discovered",false)
		phase = clampi(data.get_value("ferry","phase",0),0,4)
		fate = clampi(data.get_value("ferry","fate",0),0,2)
		solved = clampi(data.get_value("ferry","solved",0),0,3)
		path.restore(data,stage)
		var cleared = data.get_value("descent","completed",0)
		if cleared is int:
			descent.completed = clampi(cleared,0,3)
		var mastery = data.get_value("descent","mastery",0)
		if descent.completed and mastery is int and mastery in [1,2,3]:
			path.mastery = mastery
		satchel.restore(data,descent.completed)
		land.ridge.restore(data)
		lands.restore(data)
		viva.restore(data)
		viva.hand_back(self)
		vite.restore(data)
		onset.restore(self,data)
		forms.restore(data,path.curse)
		if phase==4:
			village.restore(data)
			if village.choice:
				salt.restore(data)
		land.road.restore(data)
		remaining = data.get_value("battle","remaining",{})
		lantern = village.choice!=0 and data.get_value("battle","lantern",false)==true
		if not village.choice or lantern:
			remaining.erase(Collector.KEY)
		if stage==1 and remaining.is_empty():
			remaining = wave()
		spawn()
		spirit = data.get_value("hero","spirit",false)
		passage.restore(data,spirit)
		if stage>=3:
			bane.restore(data)
			isle.restore(data)
			sides.restore(data)
			sea.restore(data)
			raid.restore(data)
			for realm in land.realms:
				realm.restore(data)
		archive.restore(self,data)
		feather = archive.choice!=0 and data.get_value("battle","feather",false)==true
		loot.restore(self,data)
		if not satchel.unlocked(self,satchel.ring):
			satchel.ring = -1
		if not satchel.unlocked(self,satchel.ring2):
			satchel.ring2 = -1
		satchel.apply(self)
		if not data.has_section_key("satchel","fragments"):
			for i in satchel.HUNTS.size():
				if satchel.unlocked(self,i):
					satchel.fragments += 1 if i<2 else 3
		if feather:
			brina.restore(data)
		cloister.restore(self)
		ride.restore(data)
		atlas.restore(self,data)
		var search = data.get_value("progress","seeking",0)
		if search is int and search in [1,2,3] and not path.owned[search]:
			seeking = search
	elif trial:
		land.road.rehearse(self,trial)
		atlas.recall(self)
	else:
		atlas.recall(self)
	refresh()
	view()
	Native.setup(self)
	Full.light_up(self)
	if Overture.wanted():
		Overture.new().setup(self)
	else:
		welcome()
	if (rostered or trial) and not duel.on:
		duel.begin(self,data)

# The first thing seen after opening the game are the characters.
func welcome():
	if duel.on:
		duel.welcome(self)
	if raid.trial:
		raid.audition(self)
	Rescue.setup(self)
	# After a loss of the graphics the journey goes on where it was.
	if Rescue.back() and Heroes.exists(Heroes.current):
		Heroes.greeted = true
	if rostered and not Heroes.greeted:
		Roster.open(self)

func save() -> bool:
	# Nobody has been created yet, or the character was just deleted.
	if not file:
		return true
	if not Heroes.write(file,snapshot()):
		say("Salvataggio non riuscito")
		return false
	return true

func snapshot() -> ConfigFile:
	satchel.settle(self)
	var data := ConfigFile.new()
	if who:
		Heroes.christen(data,who)
	satchel.store(data)
	loot.store(data)
	for key in ["stage","health","discovered","spirit"]:
		data.set_value("hero",key,get(key))
	data.set_value("hero","position",raid.anchor(self,land.road.tower.shelter(descent.origin if descent.level else ride.anchor(self,hero.position))))
	data.set_value("descent","completed",descent.completed)
	data.set_value("descent","mastery",path.mastery)
	for key in ["phase","fate","solved"]:
		data.set_value("ferry",key,get(key))
	# Common enemies return on their own and are never saved.
	var standing: Dictionary = (descent.survivors if descent.level else remaining).duplicate()
	for key in standing.keys():
		if key>=land.road.FIRST:
			standing.erase(key)
	data.set_value("battle","remaining",standing)
	data.set_value("battle","feather",feather)
	data.set_value("battle","lantern",lantern)
	brina.store(data)
	passage.store(data)
	bane.store(data)
	isle.store(data)
	sides.store(data)
	sea.store(data)
	raid.store(data)
	for realm in land.realms:
		realm.store(data)
	path.store(data)
	data.set_value("progress","seeking",seeking)
	forms.store(data)
	village.store(data)
	salt.store(data)
	ride.store(data)
	land.road.store(data)
	archive.store(data)
	land.ridge.store(data)
	lands.store(data)
	viva.remember(self)
	viva.store(data)
	vite.store(data)
	onset.store(data)
	atlas.store(data)
	if duel.on and not duel.trial:
		duel.store(data)
	return data

func wave():
	return {-5:55,-16:55,-30:150}

func toggle_collector():
	if not village.choice or lantern or spirit or archive.inside(self):
		return
	if foes.has(Collector.KEY):
		var enemy = foes[Collector.KEY]
		enemy.clear_ground(false)
		enemy.actor.queue_free()
		foes.erase(Collector.KEY)
		remaining.erase(Collector.KEY)
		say("Sfida interrotta • Puoi ricominciare dal Diario.")
	elif not foes.has(Vesper.KEY) and chorus.remaining<=0:
		seeking = 0
		land.ridge.tracked = false
		land.ridge.leaving = land.Ridge.upon(hero.position)
		remaining[Collector.KEY] = Collector.HEALTH
		foes[Collector.KEY] = preload("res://guardian.gd").new(land,Collector.KEY)
		say("L’Esattore reclama i nomi del pozzo. Torna a Valbruma.")
	close()
	save()
	view()

func call_vesper():
	if not archive.choice or spirit or feather or foes.has(Vesper.KEY) or foes.has(Collector.KEY):
		return
	close()
	seeking = 0
	land.ridge.tracked = false
	land.ridge.leaving = land.Ridge.upon(hero.position)
	remaining[Vesper.KEY] = Vesper.HEALTH
	foes[Vesper.KEY] = preload("res://guardian.gd").new(land,Vesper.KEY)
	say("Il Vespro scende sul sentiero a sud della campana.")
	save()
	view()

func spawn():
	for z in remaining:
		foes[z] = preload("res://guardian.gd").new(land,z)

# The guardians rise; whoever already stands nearby keeps its own life.
func rally():
	var fresh: Dictionary = wave()
	for z in fresh:
		remaining[z] = fresh[z]
		foes[z] = preload("res://guardian.gd").new(land,z)

func order():
	return [1,2,0] if stage==4 else [0,2,1]

func refresh():
	satchel.refresh(self)
	craft.sync(self)
	brina.refresh(self)
	if feather:
		Vesper.pin(hero)
	preload("res://wanderer.gd").dress_class(hero,path.job)
	Relics.dress(self)
	satchel.apply(self)
	if spirit:
		forms.reset()
	village.refresh(self)
	salt.refresh(self)
	land.ridge.refresh(land)
	cloister.refresh(self)
	archive.refresh(self)
	land.road.refresh(self)
	passage.refresh(self)
	bane.refresh(self)
	isle.refresh(self)
	sides.refresh(self)
	sea.refresh(self)
	lands.refresh(self)
	viva.refresh(self)
	vite.refresh(self)
	onset.refresh(self)
	for realm in land.realms:
		realm.refresh(self)
	if spirit or archive.inside(self):
		clear_attacks()
		impact.clear()
		resonance = 0
		combo = 0
	land.guide.visible = spirit
	land.lights.visible = spirit
	land.ivo.position = Vector3(-2,0,9) if fate==1 else Valley.PORT
	land.ivo.visible = not spirit
	land.mira.visible = not spirit
	for f in foes.values():
		f.actor.visible = not spirit
		f.clear_ground(not spirit)
	for i in 3:
		land.chests[i].visible = not path.owned[i+1] and [spirit,not spirit,not spirit and phase>=3][i]
		land.fires[i].visible = (order().find(i)<solved)!=(stage==4)

func near(p: Vector3, radius:=4.0):
	return hero.position.distance_to(p)<=radius

func interact(alt:=false):
	if ride.busy(self):
		return
	if descent.level:
		descent.interact(self,alt)
		return
	if raid.on() or raid.verb(self) and not alt:
		raid.interact(self,alt)
		return
	chime()
	var merchant: int = satchel.nearby(self)
	if not alt and merchant>=0:
		if satchel.destination==merchant:
			satchel.destination = -1
		CharacterSheet.open(self,2,merchant)
		return
	if passage.interact(self,alt) or onset.interact(self,alt) or deep.interact(self,alt) or land.realms.any(func(r): return r.interact(self,alt)) or isle.interact(self,alt) or sea.interact(self,alt) or sides.interact(self,alt) or bane.interact(self,alt) or rise.interact(self,alt) or viva.interact(self,alt) or vite.interact(self,alt) or lands.interact(self,alt) or masters.interact(self,alt) or brina.interact(self,alt) or archive.interact(self,alt):
		refresh()
		save()
		return
	if spirit and alt:
		spirit = false
		hero.position = Valley.ABBEY
		cancel_motion()
		refresh()
		save()
		return
	if not alt and ride.interact(self):
		return
	if land.road.interact(self,alt):
		refresh()
		save()
		return
	if land.ridge.decide(self,alt):
		return
	if alt and salt.complete and not spirit and chorus.call_well(hero.position):
		say("Coro di Valbruma • Raggiungi i tre cerchi con Eco")
		return
	if salt.interact(self,alt) or village.interact(self,alt):
		refresh()
		save()
		return
	for i in 3:
		if land.chests[i].visible and near(Valley.CHESTS[i],2.5):
			path.owned[i+1] = true
			if seeking==i+1:
				seeking = 0
			say("Ritrovato • "+Path.ITEMS[i+1][0])
			refresh()
			save()
			return
	if spirit:
		if near(Valley.GUIDE):
			discovered = true
			say("Guida • Il sigillo lunare apre un varco a est. G per tornare.")
		else:
			cloister.interact(self)
	elif near(Valley.MIRA):
		if stage==0:
			stage = 1
			rally()
			say("Mira • Spezza la veglia dei tre custodi a nord.")
		elif stage>=3 and phase==0:
			phase = 1
			say("Mira • Oltre il ponte, tre fuochi tengono prigioniero Ivo.")
		elif phase==3:
			phase = 4
			path.renown += 4
			say("Mira • Il guado è salvo. Fama +4")
		else:
			health = 100
			say(land.road.tower.word("mira") if land.road.tower.ending else "Mira • Riposa un istante.")
	elif near(Valley.ABBEY) or (alt and archive.entrance(self)):
		if stage==2:
			stage = 4 if alt else 3
			say("Il Velo è vincolato. Eco più potente." if alt else "Le anime sono libere. Eco restituisce vita.")
		elif stage>=3:
			if alt:
				spirit = true
			elif remaining.is_empty() and hero.position.z> -41.:
				rally()
	elif phase==1:
		for i in 3:
			if near(Valley.BEACONS[i],2.5):
				solved = solved+1 if order()[solved]==i else 0
				say("Fuochi • %d / 3"%solved if solved else "Ordine errato • Riparti da "+("est" if stage==4 else "ovest"))
				if solved==3:
					phase = 2
	elif phase==2 and near(Valley.PORT):
		fate = 2 if alt else 1
		phase = 3
		say("Ivo • Veglierò sul guado." if alt else "Ivo • Torno a casa.")
	refresh()
	save()

func heal(amount):
	health = mini(100,health+amount)

func echo_radius() -> float:
	return Path.reach(path.job,true)+(1 if path.origin==1 else 0)-(3 if path.secret and path.job==3 else 0)

func melee_radius() -> float:
	return craft.melee(Path.reach(path.job,false))+(1 if forms.beast() else 0)

func echo_available() -> bool:
	return echo<=0 and not forms.beast() and not (path.secret and path.job==5 and health<=6)

func clear_attacks():
	battle_bar.auto = false
	queued_hit = false
	key_attack = false

func parry_target():
	if duel.on or party or spirit or archive.inside(self) or jump>0 or roll>0 or parry_wait>0:
		return null
	var chosen = null
	for foe in foes.values():
		if foe.inner>0 or not near(foe.actor.position,melee_radius()) or not foe.perfect_window(hero.position):
			continue
		if chosen==null or foe.wind<chosen.wind:
			chosen = foe
	return chosen

func parry():
	if duel.on:
		duel.interrupt(self)
		return
	if ride.busy(self):
		return
	if party or spirit or archive.inside(self) or jump>0 or roll>0 or parry_wait>0:
		return
	var foe = parry_target()
	parry_wait = 1.4
	hero.brace = .32
	queued_hit = false
	if impact.interrupt():
		combo = 0
	if not foe:
		say("Parata mancata • Attendi il lampo dorato in mischia")
		return
	strike = 0.
	counter_target = foe.actor.get_instance_id()
	foe.stagger()
	foe.root = maxf(foe.root,.72)
	foe.actor.recoil = .3
	riposte = 1.8
	parry_wait = .64
	if foe.actor.position.distance_squared_to(hero.position)>.001:
		turn_to(foe.actor.position)
	impact.sparks(land,hero.position+facing*.7,Color("ffe09c"))
	Foley.play(land,"parry",0.)
	say("Parata perfetta • 1 per contrattaccare")

func attack(special: bool):
	if ride.busy(self):
		return
	if not special and not spirit and not archive.inside(self) and (strike>0 and strike<=BUFFER or strike<=0. and rest_left>0.):
		queued_hit = true
		return
	if archive.inside(self) or spirit or (special and forms.beast()) or (echo if special else strike)>0:
		return
	var radius := echo_radius() if special else melee_radius()
	var power: int = path.damage(special,stage)+(5 if not special and village.choice==1 else 0)+loot.bonus(self,"eco" if special else "colpo")
	power += arts.fury(self)
	if descent.level==2 and descent.trail.blessing==(-1 if not special else 1):
		power += 12 if special else 5
	if special and path.secret and path.job==5 and health<=6:
		say("Eco richiede più di 6 vita.")
		return
	if forms.beast():
		power += 16
	if special:
		power += resound()
	else:
		strike = 0.4
		rest_left = craft.tempo() if craft.tempo()>.4 else 0.
		queued_hit = false
		hero.brace = 0.
	var target: Node3D
	var closest: float = radius
	var chosen = battle_bar.current()
	for foe in foes.values():
		var distance := hero.position.distance_to(foe.actor.position)
		if not special and riposte>0 and foe.actor.get_instance_id()==counter_target and distance<=radius:
			target = foe.actor
			closest = distance
			break
		if chosen and foe!=chosen:
			continue
		if distance<=closest:
			target = foe.actor
			closest = distance
	if not special:
		if target:
			combo = combo%3+1 if chain_left>0 else 1
			if duel.on:
				# The deliberate blow falls from above, the others alternate.
				combo = 3 if duel.kind=="heavy" else (2 if hero.hand==1 else 1)
			chain_left = .93
			hero.hand = -1 if combo==2 else 1
			if combo==3:
				power += 8
				if path.mastery==2 and path.job==0:
					power += 24
			if closest>.01 and roll<=0:
				align = false
				turn_to(target.position)
		else:
			combo = 0
	if not special:
		hero.overhead = combo==3
		if not target:
			hero.hand = 1
	if not special:
		reach_left = 0.
		if target and not party and roll<=0. and jump<=0.:
			if craft.far():
				craft.loose(target)
			else:
				close_in(target)
	var counter := not special and target!=null and riposte>0. and duel.kind!="auto"
	var counter_bonus := reprisal()
	if counter:
		power += counter_bonus
		riposte = 0.
		counter_target = 0
	if duel.on:
		power = duel.weigh(self,power,counter)
	var charged := special and resonance>0
	if charged:
		power += 12
		resonance = 0.
	var wave = impact.cast(land,hero,path.job,special,radius,charged,path.hybrid)
	# Capture offensive modifiers at launch. A menu change cannot rewrite a cast.
	wave.payload = payload(power,counter,counter_bonus,charged,not special and combo==3,duel.kind)
	if not special:
		hero.look.move = ""
		hero.look.ending = ""
		if target and gore.bleeds(target) and not gore.blunt(self) and not forms.beast():
			for z in foes:
				if foes[z].actor==target and remaining[z]<=power:
					hero.look.ending = gore.choose()
			hero.look.move = {"Head":"Reap","Belly":"Thrust"}.get(hero.look.ending,"Thrust" if counter else "")
	for z in foes:
		var actor = foes[z].actor
		if special and not party and foes[z].apart>0. and foes[z]!=chosen:
			# Whoever has been sent out of the fight is left in peace.
			continue
		if special and duel.on and duel.narrow and foes[z]!=chosen:
			continue
		if (special and near(actor.position,radius)) or (not special and actor==target):
			wave.targets[z] = actor.get_instance_id()
	if special:
		save()

# What a counter adds to the blow.
func reprisal() -> int:
	return (32 if satchel.charm==2 else 14)+(18 if path.bears(3) else 0)+(28 if path.mastery==2 and path.job==2 else 0)

func payload(power: int,counter: bool,counter_bonus: int,charged: bool,finisher: bool,how: String) -> Dictionary:
	return {"mend":path.bears(2),"charm":satchel.charm,"counter":counter,"counter_bonus":counter_bonus,"power":power,"vampire":forms.vampire(),"curse":path.curse,
		"job":path.job,"pair":Relics.active(path),"root":path.worn[0]==1 or path.hybrid and path.job==3 or isle.roots(self),
		"secret":path.secret,"hybrid":path.hybrid,"charged":charged,"finisher":finisher,"duel":how}

# What happens around an Echo, whoever throws it: the world listens, the gifts
# of the hero answer. Returns the strength they add.
func resound() -> int:
	var power := 8 if archive.choice==2 else 0
	if path.secret:
		if path.job==1:
			heal(24)
		elif path.job==5:
			health -= 6
	if forms.vampire():
		power += 24
	brina.listen(self)
	land.road.town.listen(self)
	village.listen(self)
	salt.listen(self)
	land.ridge.listen(self)
	lands.listen(self)
	viva.tales.listen(self)
	onset.listen(self)
	if chorus.answer(hero.position):
		say("Coro di Valbruma • Eco cura 10 per due minuti")
	if chorus.blessing>0:
		heal(10)
	if village.choice==2:
		heal(10)
	echo = (6.0 if path.curse==2 else 4.0)-(1 if fate==2 and phase==4 else 0)
	if craft.active and craft.c.book:
		echo = maxf(echo*.4,echo-craft.c.book.spared("burst"))
	if path.secret and path.job==2:
		echo -= 1.5
	heal((14 if path.job==4 else 0)+(25 if stage==3 else 0))
	if path.mastery==3:
		match path.job:
			0: guard = maxf(guard,.8)
			1: echo -= .7
			4: heal(10)
	if path.hybrid:
		match path.job:
			0: guard = 1.2
			2: dash = 0
			5:
				if health>12:
					health -= 12
					power += 30
	return power

# The blade has to arrive: step in until the target is in its reach, unless
# that leads into a marked blow or away from where the player is walking.
func close_in(target: Node3D):
	var way: Vector3 = (target.position-hero.position).slide(Vector3.UP)
	var gap := way.length()-clampf(1.38*target.scale.x,1.25,1.8)
	if gap<.05:
		return
	way = way.normalized()
	if travel().dot(way)<-.2:
		return
	var place := hero.position+way*gap
	for foe in foes.values():
		if foe.wind>0. and foe.contains(place) and not foe.contains(hero.position):
			return
	reach_left = gap
	reach_way = way*gap/impact.CONTACT

func resolve_contact(wave,z,distance: float):
	var f = foes[z]
	var special: bool = wave.echo
	var payload = wave.payload
	if payload.finisher and not payload.counter and f.wind>0 and f.inner==0 and f.break_wait<=0 and not f.underworld and not duel.on:
		f.stagger()
		f.break_wait = 4.
		say("Guardia spezzata • Attacco interrotto")
	if payload.get("counter",false):
		f.stagger()
		say("Risposta • Colpo pieno" if duel.on else "Risposta • +%d danni • Nemico stordito"%payload.counter_bonus)
	if payload.finisher and payload.get("charm",0)==1:
		heal(4)
		impact.sparks(land,hero.position,Color("75d1b3"))
	if payload.finisher and payload.get("mend",false):
		heal(5)
	f.actor.recoil = .3
	if special and payload.get("charm",0)==3:
		sunburst(f)
	if special and payload.vampire:
		heal(8)
	if special and payload.root:
		f.root = maxf(f.root,2.5 if payload.pair==Relics.FROST else 1.)
	if special and payload.secret and payload.job==5:
		f.root = maxf(f.root,2.)
	if not special and payload.curse==1:
		heal(4)
	var damage: int = payload.power+(16 if payload.hybrid and payload.job==1 and distance<=2 else 0)
	var critical := Dice.critical(self,f,payload)
	if critical:
		damage = int(damage*Dice.double(self))
	if payload.finisher:
		heal(loot.bonus(self,"sangue"))
	if payload.finisher and path.owned[0] and not forms.beast() and (not duel.on or duel.sealing(f)):
		resonance = 5.
		say("Sigillo di bronzo • Eco +12 per 5 s")
	if payload.finisher and payload.pair in [Relics.BASTION,Relics.CURRENT]:
		if payload.pair==Relics.BASTION:
			guard = maxf(guard,.65)
		else:
			dash = 0.
		impact.sparks(land,hero.position,Color("ffb36b" if payload.pair==Relics.BASTION else "5be4dc"))
		say(("Bastione • Guardia 0,65 s" if payload.pair==Relics.BASTION else "Corrente • Schivata pronta")+(" • Eco +12" if resonance>0 else ""))
	if payload.finisher and brina.bond:
		if brina.bond==1:
			heal(6)
		else:
			echo = maxf(0,echo-.75)
		impact.sparks(land,brina.fox.position,Color("ffcb78" if brina.bond==1 else "79fff1"))
	if not payload.has("art"):
		damage = craft.temper(z,damage,special)
	if descent.level==2 and z==-30 and not descent.invoked and not duel.on:
		damage = mini(damage,remaining[z]-descent.HEALTH[z]/2)
	if duel.on:
		damage = duel.struck(self,f,payload.get("duel",""),damage)
	damage = Ranks.deal(self,f,payload,damage)
	# What is lost in the measure of the saves. Who cannot be hurt now, or never
	# falls by a blow, has the last word: nothing may be added after it.
	var loss: int = duel.toll(self,f,damage) if duel.on else damage
	var held: int = raid.struck(self,f,loss) if raid.on() else sides.struck(self,f,sea.struck(self,z,special,payload,loss))
	if held!=loss and loss>0:
		damage = damage*maxi(0,held)/loss
	Dice.told(self,f,payload,held)
	var strong: bool = payload.finisher or payload.charged or payload.counter or critical
	if not (duel.on and duel.tactical and duel.minor(self,payload,strong)):
		impact.number(land,f.actor,damage,strong,critical,duel.on and duel.neat(self))
	remaining[z] -= held
	if duel.on and descent.level==2 and z==-30 and not descent.invoked:
		remaining[z] = maxi(remaining[z],descent.HEALTH[z]/2)
	if z>=isle.FIRST and z<sides.FIRST:
		isle.struck(self,z,special,distance,remaining[z]<=0)
		if not foes.has(z):
			craft.fell(z,f.actor.position if is_instance_valid(f.actor) else hero.position)
			save()
			return
	if not payload.has("art") and remaining[z]>0:
		duel.tell_class(self,z,payload,special)
	heft.contact(self,f.actor,strong,special,Color(impact.COLORS[payload.job] if special else "ffbc67"),remaining[z]<=0)
	if special:
		impact.sigils.burst(land,f.actor.position,payload.job,Color(impact.COLORS[payload.job]),sqrt(f.actor.scale.y),payload.charged)
	if z==-30 and descent.level==2 and not descent.invoked and remaining[z]<=descent.HEALTH[z]/2:
		descent.bind_king(self)
	elif remaining[z]<=0 and bane.slips(self,z):
		f.clear_ground(false)
	elif remaining[z]<=0:
		f.clear_ground(false)
		f.warning.hide()
		craft.fell(z,f.actor.position)
		impact.defeat(f.actor)
		foes.erase(z)
		remaining.erase(z)
		duel.slew(self)
		sides.slain(self,f.actor.position)
		path.feats = mini(path.feats+Ranks.lesson(self,f),Path.THRESHOLDS[-1])
		loot.source = Ranks.shown(self,f)
		if z>=land.road.FIRST:
			land.road.fell(self,z,f)
		elif descent.level==descent.CROSSING:
			descent.crossing.unlock(self,z)
		elif descent.level:
			if foes.is_empty():
				if descent.king:
					descent.break_crown(self)
				else:
					descent.victory(self)
		elif z==Collector.KEY:
			lantern = true
			path.renown += 4
			say("Lanterna dei Nomi • Eco a segno ricarica Schiva di 0,5 s • Fama +4")
		elif z==Vesper.KEY:
			feather = true
			Vesper.pin(hero)
			path.renown += 5
			say("Piuma del Vespro • Schivata perfetta cura 8 • Fama +5")
		else:
			path.renown += 1
		var recovery := 5 if descent.level or z>=land.road.FIRST else 15
		if path.mastery==3 and path.job==5:
			recovery += 12
		recovery += loot.bonus(self,"cura")
		heal(recovery+(5 if path.origin==0 else (3 if path.origin==9 else 0))+(12 if path.job==5 else 0)+(25 if special and payload.hybrid and payload.job==4 else 0))
		if not descent.level and wardens()==0 and stage==1:
			stage = 2
			path.owned[0] = true
			say("Sigillo di bronzo • Tre colpi caricano Eco • L Diario")
		if z<land.road.FIRST:
			satchel.collect(self,z)
			loot.drop(self,z,f.actor.position)
		loot.source = 0
		if not descent.level and stage in [1,2] and z in satchel.KEEPERS and not party:
			var job: Array = satchel.JOBS[satchel.KEEPERS.find(z)]
			say(("Sigillo di bronzo • " if stage==2 else "")+job[0]+" • Porta a "+job[2])
	if not wave.charged:
		if special and lantern:
			dash = maxf(0,dash-.5)
		wave.charged = true
		if not special and payload.secret and payload.job==4:
			echo = maxf(0,echo-.5)
		forms.hit()
	save()

func sunburst(foe):
	foe.root = maxf(foe.root,1.4)
	impact.sparks(land,foe.actor.position+Vector3.UP,Color("ffd074"))

func cancel_motion():
	ride.leave(self)
	clear_attacks()
	arts.clear(self)
	craft.clear()
	counter_target = 0
	hero.brace = 0.
	reach_left = 0.
	rush = 0.
	jump = 0.
	roll = 0.

func evade():
	if ride.busy(self) or dash>0:
		return
	if duel.on:
		if duel.refuse(self,KEY_L):
			return
		duel.judge(self,KEY_L,duel.Lore.moment(self,KEY_L))
		duel.pay(KEY_L,false)
	queued_hit = false
	hero.brace = 0.
	if impact.interrupt():
		combo = 0
		strike = 0
	dash = 0.85 if path.job==2 or path.origin==3 else 1.3
	if path.secret and path.job==0:
		dash += .25
	if land.ridge.choice==2:
		dash -= .25
	if path.mastery==3 and path.job==2:
		dash -= .18
	if satchel.boots:
		dash -= .15
	if duel.on and duel.fighting:
		dash *= duel.DODGE_REST/1.3
	var input := travel()
	if input.length()>.05:
		facing = input.normalized()
	elif stick.length()<=.05 and align:
		facing = Vector3.FORWARD.rotated(Vector3.UP,travel_yaw)
	align = stick.length()<=.05
	if facing.is_zero_approx():
		# A blow at an enemy on the very same spot leaves no direction.
		facing = Vector3.FORWARD.rotated(Vector3.UP,hero.rotation.y)
	turn_to(hero.position+facing)
	jump = 0.
	roll = Motion.ROLL
	rush = 0.26
	craft.dodged()
	for foe in foes.values():
		if not spirit and foe.perfect_window(hero.position):
			echo = 0. if (path.secret and path.job==0) or Relics.active(path)==Relics.REFLUX else maxf(0,echo-2)
			forms.hit()
			if feather:
				heal(8)
			if land.ridge.choice==1:
				heal(5)
			riposte = 2.5
			counter_target = foe.actor.get_instance_id()
			say("Schivata perfetta • 1 per stordire • Eco "+("pronta" if echo<=0 else "−2 s"))
			break
	guard = maxf(guard,0.65 if fate==1 and phase==4 else rush)
	if path.worn[1]==3:
		echo = maxf(0,echo-1)

# The guardians of the story, without the common enemies met on the way.
func wardens() -> int:
	return foes.keys().filter(func(key): return key<land.road.FIRST).size()

func enemies(dt):
	craft.lock(true)
	assail(dt)
	craft.lock(false)

func assail(dt):
	for z in foes:
		var f = foes[z]
		if not f.tick(self,dt):
			continue
		if duel.on and guard>0:
			duel.absorbed(self,f)
		if guard>0 and f.get("sheer")!=true or (f.inner>0 and Motion.over_ring(jump)):
			continue
		if arts.missed(path.origin):
			say("Mancato • Eri già un passo più in là")
			continue
		var damage := (30 if z==Vesper.KEY else (28 if z in [-40,-30,Collector.KEY] else 16))+(6 if path.curse==1 else 0)-int({2:4,8:3,10:2}.get(path.origin,0))-(4 if path.worn[1]==2 else 0)
		if z>=land.road.FIRST:
			damage += f.harm-16
		damage -= 3 if archive.choice==1 else 0
		if path.mastery==3 and path.job==3:
			damage = maxi(1,damage-3)
		var shield := loot.bonus(self,"difesa")
		if shield:
			damage = maxi(mini(damage,ceili(damage*(1.-loot.HOLD))),damage-shield)
		damage = arts.ward(damage)
		if duel.on:
			damage = duel.soak(self,f,damage)
		damage = int(Ranks.take(self,damage,f))
		if damage>0:
			damage = craft.suffer(z,damage)
		if damage<=0:
			continue
		if duel.on:
			damage = duel.most(self,f,damage)
		health -= damage
		if duel.on and f.get("light")==true:
			duel.graze(self)
		else:
			hero.recoil = .3
			ride.fall(self)
			heft.wound(self,f.actor.position)
			skin.wound = 1. if not (duel.tactical and duel.strict(self)) else clampf(damage/25.,0.,1.)
			impact.play(land,1)
			say("−%d vita"%damage)
		if health<=0 and not isle.breath(self) and not arts.spare(self) and not craft.spare():
			if duel.trial:
				duel.lost(self,f.title)
				return
			if raid.on():
				if raid.rescue(self):
					continue
				raid.lost(self,f.verse() if not f.light and f.move else f.title)
				return
			impact.clear()
			resonance = 0
			combo = 0
			cancel_motion()
			forms.reset()
			health = 100
			riposte = 0.
			if descent.level:
				descent.leave(self)
				say("Sconfitto • Riprova dal Diario")
				return
			if z>=land.road.tower.KING and z<bane.HUNTER:
				# The king's hall lets nobody walk away: its fight starts again.
				hero.position = land.road.tower.BELOW
				land.road.clear(self)
				say("Sconfitto • Risali la torre: riprendi da dove eri")
			else:
				var back := Valley.ABBEY if z==-30 or z>=bane.HUNTER else Valley.START
				if z>=land.road.FIRST and z<bane.HUNTER:
					# The road starts again from its gate, with the freed names.
					back = land.road.GATE+Vector3.FORWARD*1.5
					if land.road.town.stones:
						back = land.road.town.WAYS[3][1]+Vector3(2.2,0,-1.2)
				if z>=sides.FIRST and hero.position.z<-47.:
					back = land.road.GATE+Vector3.FORWARD*1.5
				if isle.within(hero.position):
					back = isle.LAND
				if sea.within(hero.position):
					back = sea.landing(hero.position)
				if land.abroad(hero.position):
					back = land.abroad(hero.position).refuge(hero.position)
				if lands.outside(hero.position):
					back = lands.refuge(hero.position)
				if viva.T.within(hero.position) and viva.calm(self):
					back = viva.refuge(self)
				back = vite.refuge(self,back)
				if onset.on(self):
					back = onset.refuge(self)
				passage.begin(self,back)
			refresh()
			save()
			return

func objective():
	if raid.on():
		return raid.guide(self,quest)
	if duel.on and (duel.trial or duel.fighting):
		return duel.guide(self,quest)
	if ride.passive():
		return ride.guide(self,quest)
	if satchel.destination>=0:
		if satchel.can_guide(self):
			var id := satchel.destination
			return quest.step(self,satchel.NAMES[id],satchel.SITES[id],2.6,"Raggiungi "+satchel.NAMES[id].get_slice(" • ",0),"F Commercia • "+satchel.NAMES[id],[KEY_E],"Segui il rombo fino al banco. Per annullare, tocca di nuovo il mercante nella scheda Mercanti.")
		satchel.destination = -1
	if descent.level:
		return descent.guide(self)
	return quest.describe(self)

# Sentences name keys. On a phone they name the controls on the glass.
func words(message: String) -> String:
	return deck.plain(message) if skin.arranged==1 else message

# Long sentences stay longer: about sixteen letters are read in a second.
func say(message):
	note.text = words(message)
	message_time = maxf(3.2,1.6+note.text.length()*.06)

func hud_size() -> Vector2:
	return get_viewport().get_visible_rect().size

func place(control, x,y,w,h,ax,ay):
	hud.add_child(control)
	control.set_anchor(SIDE_LEFT,ax)
	control.set_anchor(SIDE_RIGHT,ax)
	control.set_anchor(SIDE_TOP,ay)
	control.set_anchor(SIDE_BOTTOM,ay)
	control.offset_left = x
	control.offset_right = x+w
	control.offset_top = y
	control.offset_bottom = y+h

func style(color):
	var box := StyleBoxFlat.new()
	box.bg_color = Color(color)
	box.border_color = Color("7a6040")
	box.set_border_width_all(1)
	box.set_corner_radius_all(3)
	box.set_content_margin_all(7)
	return box

func button(title, callback):
	var b := Button.new()
	b.text = title
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size",19)
	b.add_theme_color_override("font_color",Color("ffdfaa"))
	b.add_theme_stylebox_override("normal",style("0f0d10ea"))
	b.add_theme_stylebox_override("hover",style("2f221d"))
	b.add_theme_stylebox_override("pressed",style("6b2a1c"))
	b.custom_minimum_size.y = 54
	b.pressed.connect(callback)
	return b

const Foley = preload("res://foley.gd")
const Trim = preload("res://hud_trim.gd")
var skin := preload("res://hud_skin.gd").new()
var compass: Control
var ornaments := preload("res://ornaments.gd").new()
var quality := preload("res://quality.gd").new()
var gauge := preload("res://gauge.gd").new()
var deck := preload("res://touch_deck.gd").new()
var pool := preload("res://pool_bar.gd").new()
var vitals := Trim.new()
var cooldowns := {}

# Key, caption, offset and anchor of every action button.
const SEATS = [[KEY_P,"P   Patto",14,14,0,0],[KEY_B,"L   Diario",14,75,0,0],[KEY_Z,"Vista",-135,151,1,0],[KEY_N,"Orienta",-135,212,1,0],[KEY_J,"1   Colpo",-132,-88,1,1],[KEY_K,"2   Eco",-256,-88,1,1],[KEY_L,"CTRL  Schiva",-132,-169,1,1],[KEY_SPACE,"Salta",-380,-88,1,1],[KEY_C,"Y  Corri",-380,-169,1,1],[KEY_E,"F   Agisci",-256,-169,1,1],[KEY_F,"G   Scelta",-132,-250,1,1],[KEY_R,"R   Muta",-256,-250,1,1],[KEY_5,"Abilità",-380,-250,1,1],[KEY_6,"Abilità",-504,-250,1,1],[KEY_7,"Origine",-504,-169,1,1],[KEY_8,"Percorso",-752,-250,1,1],[KEY_9,"Evoluzione",-752,-169,1,1],[KEY_5+5,"Magia",-752,-250,1,1],[KEY_5+6,"Magia",-876,-169,1,1],[KEY_O,"C   Equipaggiamento",14,136,0,0],[KEY_U,"T   Arma",-628,-250,1,1],[KEY_H,"H   Tonico",-628,-88,1,1],[KEY_X,"X  Cavallo",-628,-169,1,1],[KEY_M,"M   Mappa",14,197,0,0],[KEY_ESCAPE,"Esc  Menu",14,258,0,0]]

func layout():
	ornaments.lay(self)
	pad.sheet = ornaments
	quest.material = ornaments.veneer()
	compass = preload("res://compass.gd").new()
	compass.game = self
	place(compass,-150,5,140,140,1,0)
	encounter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	place(encounter,-207,8,414,102,.5,0)
	place(speaker,0,0,150,38,0,0)
	hud.add_child(pad)
	pad.release()
	get_viewport().size_changed.connect(reset_touch)
	place(vitals,-HudLine.WIDTH/2,8,HudLine.WIDTH,31,0.5,0)
	for i in 3:
		var label: Label = [status,task,note][i]
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override("font_size",HudLine.MAX_SIZE)
		label.clip_text = true
		label.add_theme_color_override("font_color",Color(["ffda94","ffffff","87f2dc"][i]))
		label.add_theme_constant_override("outline_size",6)
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		place(label,-HudLine.WIDTH/2,4+i*38+(72 if i==2 else 0),HudLine.WIDTH,34,0.5,0)
	var colors := {KEY_J:"f38558",KEY_K:"50ebde",KEY_L:"9cbcff",KEY_V:"ffd780"}
	var block = button("3  Para",action.bind(KEY_V))
	block.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	block.clip_text = true
	block.set_script(preload("res://action_caption.gd"))
	buttons[KEY_V] = block
	var timing := Trim.new()
	timing.attach(block,Color(colors[KEY_V]))
	cooldowns[KEY_V] = timing
	place(block,-380,-250,114,68,1,1)
	for spec in SEATS:
		var b = button(spec[1],action.bind(spec[0]))
		# Context labels must never expand a touch hitbox into the next column.
		b.clip_text = true
		b.set_script(preload("res://action_caption.gd"))
		buttons[spec[0]] = b
		if colors.has(spec[0]):
			var trim := Trim.new()
			trim.attach(b,Color(colors[spec[0]]))
			cooldowns[spec[0]] = trim
			b.add_theme_stylebox_override("disabled",style("171a23e6"))
			b.add_theme_color_override("font_disabled_color",Color("b8bcc3"))
		place(b,spec[2],spec[3],114,68 if spec[5] else 54,spec[4],spec[5])

	hud.add_child(quest)
	battle_bar.setup(self)
	skin.setup(self)
	deck.setup(self)
	pool.setup(self)
	quality.setup(self)
	gauge.setup(self)

func close():
	CharacterSheet.Folio.Emblem.big = 1.
	if panel:
		panel.queue_free()
		panel = null

func change(key, count):
	pick(key,(path.get(key)+1)%count)

func pick(key,index):
	if key=="vocation":
		path.choose(index)
	else:
		path.set(key,index)
	forms.choose(path.curse)
	preload("res://wanderer.gd").dress_class(hero,path.job)
	Relics.dress(self)
	save()
	menu(true)

func specialize(branch: int):
	if not path.mastery or branch not in [2,3] or descent.level or not satchel.safe(self):
		return
	var before := path.mastery
	path.mastery = 1 if before==branch else branch
	if not save():
		path.mastery = before
	menu(true)

func equip(i):
	path.wear(i)
	Relics.dress(self)
	save()
	Relics.open(self)

func track_ridge():
	seeking = 0
	land.ridge.leaving = land.Ridge.upon(hero.position) and not land.ridge.leaving
	land.ridge.tracked = not land.ridge.leaving if land.Ridge.upon(hero.position) else not land.ridge.tracked
	close()
	save()
	view()

func menu(profile):
	CharacterSheet.open(self,5 if profile else 6)

# The keys of the keyboard follow World of Warcraft. Each names here the action
# it asks for: the actions keep the ids of the first version, which the touch
# controls, the quests and the co-op protocol use.
const BOUND := {KEY_F:KEY_E,KEY_G:KEY_F,KEY_T:KEY_U,KEY_CTRL:KEY_L,KEY_HOME:KEY_N,KEY_Y:KEY_C,KEY_KP_DIVIDE:KEY_C}
# Keys that open a page of the menu, see character_sheet.gd.
const LEAVES := {KEY_C:0,KEY_B:0,KEY_N:3,KEY_P:5,KEY_L:6,KEY_M:9}

func pressed(key: int):
	if party:
		# The group stands in for the diary; the class is chosen beside Mira.
		if key in [KEY_L,KEY_O]:
			action(KEY_B)
		elif key==KEY_P:
			action(KEY_P)
		elif LEAVES.has(key):
			leaf(LEAVES[key])
		else:
			action(BOUND.get(key,key))
	elif LEAVES.has(key):
		leaf(LEAVES[key])
	elif key!=KEY_E:
		action(BOUND.get(key,key))

# A page of the menu, from any other one. Its own key again closes it.
func leaf(tab: int):
	if choosing:
		return
	if party:
		if not panel:
			say("Questa pagina si apre nella tua campagna")
		return
	# Conversations and choices are answered first.
	if panel and not panel.has_meta("page"):
		return
	if panel and panel.get_meta("page")==tab:
		close()
		return
	if tab==0:
		CharacterSheet.Calls.leaf[0] = 0
	CharacterSheet.open(self,tab)

func action(key):
	if choosing:
		return
	if key==KEY_V and not party:
		if not panel and encounter.visible:
			parry()
		return
	if key==KEY_N and not panel:
		look_pitch = INF
		var target := next_point()
		var delta := target-hero.position
		delta.y = 0
		if delta.length()>0.05:
			yaw = atan2(-delta.x,-delta.z)
			facing = delta.normalized()
			align = true
		return
	if party and key!=KEY_Z:
		party.action(key)
		return
	if panel:
		if key in [KEY_P,KEY_B,KEY_ESCAPE,KEY_O,KEY_M]:
			close()
		return
	match key:
		KEY_P,KEY_B: menu(key==KEY_P)
		KEY_O: CharacterSheet.open(self)
		KEY_M: atlas.open(self)
		KEY_ESCAPE: CharacterSheet.open(self,7)
		KEY_R:
			if not spirit and path.curse and (forms.left>0 or forms.charge==3):
				forms.toggle()
				chime()
				save()
		KEY_J,KEY_K:
			if duel.on:
				duel.press(self,key)
			else:
				attack(key==KEY_K)
		KEY_U:
			if duel.on:
				duel.arm(self)
		KEY_L: evade()
		KEY_SPACE:
			if jump<=0 and roll<=0 and not ride.active():
				jump = Motion.AIR
		KEY_C: running = not running
		KEY_E,KEY_F: interact(key==KEY_F)
		KEY_I:
			path.wear(0)
			Relics.dress(self)
			save()
		KEY_5,KEY_6,KEY_7: battle_bar.activate(key-KEY_1)
		KEY_8,KEY_9,KEY_5+5,KEY_5+6: battle_bar.activate(key)
		901,902,903,904,905,906:
			if duel.tactical:
				duel.press(self,key)
		KEY_H:
			if not duel.on or duel.known(self,KEY_H):
				satchel.sip(self)
		KEY_X: ride.whistle(self)
		KEY_Z: zoom = 12 if zoom<10 else 7.4

func stop_look():
	mouse_look = false
	orbiting = false
	if Input.mouse_mode==Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

# The heading takes over whatever direction the camera is looking in.
func steer():
	travel_yaw = yaw
	orbit_offset = 0.
	align = true

func keyed() -> Vector2:
	return Motion.keys(mouse_look,autorun or (mouse_look and orbiting))

# The hero turns on the spot and stays upright: whoever stands lower down the
# slope must not tip them over.
func turn_to(point: Vector3):
	var flat := (point-hero.position).slide(Vector3.UP)
	if flat.length()>.001:
		facing = flat.normalized()
	hero.rotation = Vector3(0,atan2(-facing.x,-facing.z),0)

func travel() -> Vector3:
	if stick.length()>.05:
		return Motion.direction(stick,travel_yaw)
	return Motion.direction(keyed(),travel_yaw)

func look_by(delta: Vector2):
	# Browsers can report a jump across the window when the pointer locks.
	if Input.mouse_mode==Input.MOUSE_MODE_CAPTURED and delta.length()>SPIKE:
		return
	var was_click := dragged<DRAG
	dragged += delta.length()
	swipe += delta
	if dragged<DRAG:
		return
	if was_click:
		delta = swipe
	# The pointer vanishes only once a click has turned into a drag.
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	orbit_offset = wrapf(orbit_offset-delta.x*LOOK_SENSITIVITY,-PI,PI)
	if mouse_look:
		steer()
	if delta.y!=0:
		if is_inf(look_pitch):
			look_pitch = -camera.rotation.x
		look_pitch = clampf(look_pitch+delta.y*LOOK_SENSITIVITY,deg_to_rad(-55),deg_to_rad(80))

# A right click without dragging attacks an enemy or talks to a resident.
func use_at(point: Vector2):
	if party or panel or archive.inside(self):
		return
	if not spirit and battle_bar.pick(point,SLACK if skin.arranged==1 and duel.on and duel.fighting else 0.):
		battle_bar.auto = true
		return
	var actor: Node3D = speaker.current
	var merchant: int = satchel.nearby(self)
	if merchant>=0:
		actor = satchel.actors[merchant]
	if actor and actor.is_visible_in_tree():
		var chest := camera.unproject_position(actor.global_position+Vector3.UP*1.1)
		var foot := camera.unproject_position(actor.global_position)
		var reach := maxf(30.,chest.distance_to(foot))
		if absf(point.x-chest.x)<reach*.7 and absf(point.y-chest.y)<reach*1.3:
			action(KEY_E)

func reset_touch():
	clear_attacks()
	stop_look()
	autorun = false
	finger = -1
	turning = -1
	pinch = -1
	held_keys.clear()
	stick = Vector2.ZERO
	pad.release()

func _exit_tree():
	craft.release()

func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST:
		Full.left()
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_WM_CLOSE_REQUEST] and is_node_ready():
		reset_touch()
		if not party:
			save()

func _input(event):
	if (not party or duel.on) and not panel and not spirit and not archive.inside(self) and event is InputEventKey and event.pressed and not event.echo:
		if event.keycode==KEY_TAB:
			battle_bar.cycle(event.shift_pressed)
			get_viewport().set_input_as_handled()
			return
		if event.keycode==KEY_ESCAPE and battle_bar.selected:
			battle_bar.clear()
			clear_attacks()
			stop_look()
			get_viewport().set_input_as_handled()
			return
		if duel.neat(self) and not event.alt_pressed and duel.hud.bars.digit(event):
			get_viewport().set_input_as_handled()
			return
		if duel.tactical and event.shift_pressed and event.physical_keycode>=KEY_1 and event.physical_keycode<=KEY_6:
			# The second row. By place on the keyboard: with Maiusc a digit is a sign.
			action(duel.slot_key(self,event.physical_keycode-KEY_1))
			get_viewport().set_input_as_handled()
			return
		if duel.tactical and event.alt_pressed and event.physical_keycode>=KEY_1 and event.physical_keycode<=KEY_5:
			duel.command(self,duel.ORDERS[event.physical_keycode-KEY_1])
			get_viewport().set_input_as_handled()
			return
		var far_: int = {KEY_8:KEY_8,KEY_9:KEY_9,KEY_0:KEY_5+5,KEY_APOSTROPHE:KEY_5+6,KEY_MINUS:KEY_5+6}.get(event.keycode,0)
		if far_:
			battle_bar.activate(far_)
			get_viewport().set_input_as_handled()
			return
		if event.keycode>=KEY_1 and event.keycode<=KEY_7:
			battle_bar.activate(event.keycode-KEY_1)
			get_viewport().set_input_as_handled()
			return
	if event is InputEventKey and event.keycode==KEY_J and not event.pressed:
		key_attack = false
	var finger_mouse: bool = event is InputEventMouse and event.device==InputEvent.DEVICE_ID_EMULATION
	if event is InputEventMouseButton and not finger_mouse and event.pressed and not panel and not mouse_look:
		if event.button_index==MOUSE_BUTTON_LEFT and duel.tactical and duel.on and duel.hud.touched(event.position):
			get_viewport().set_input_as_handled()
			return
		# The small map has signs to look closer, and takes the wheel over it.
		var wheel: int = {MOUSE_BUTTON_WHEEL_UP:-1,MOUSE_BUTTON_WHEEL_DOWN:1}.get(event.button_index,0)
		if event.button_index==MOUSE_BUTTON_LEFT and compass.press(event.position) or wheel and compass.over(event.position):
			if wheel:
				compass.look(compass.level+wheel)
			get_viewport().set_input_as_handled()
			return
	if event is InputEventMouseButton and not finger_mouse:
		if event.button_index==MOUSE_BUTTON_LEFT and orbiting and (not event.pressed or event.canceled):
			orbiting = false
			if not mouse_look:
				stop_look()
				if dragged<DRAG and not event.canceled and not party and not panel and not spirit and not archive.inside(self):
					battle_bar.pick(pressed_at)
			return
		if event.button_index==MOUSE_BUTTON_RIGHT:
			if not event.pressed or event.canceled:
				var click: bool = mouse_look and dragged<DRAG and not event.canceled
				mouse_look = false
				if not orbiting:
					stop_look()
				if click:
					use_at(pressed_at)
			elif not panel:
				mouse_look = true
				if not orbiting:
					pressed_at = event.position
					dragged = 0.
					swipe = Vector2.ZERO
			if not panel:
				get_viewport().set_input_as_handled()
			return
	if (mouse_look or orbiting) and event is InputEventMouseMotion and not finger_mouse:
		var held: int = MOUSE_BUTTON_MASK_RIGHT if mouse_look else MOUSE_BUTTON_MASK_LEFT
		if panel or not (event.button_mask & held):
			stop_look()
			return
		look_by(event.screen_relative)
		get_viewport().set_input_as_handled()
		return
	if (mouse_look or orbiting) and event is InputEventKey and event.pressed and event.keycode==KEY_ESCAPE:
		stop_look()
		return
	if event is InputEventKey and event.pressed and not event.echo and not panel:
		if event.keycode==KEY_NUMLOCK:
			autorun = not autorun
		elif event.keycode in [KEY_W,KEY_S,KEY_UP,KEY_DOWN]:
			autorun = false
	if event is InputEventScreenTouch:
		skin.fingers()
		var id: int = event.index
		if not event.pressed or event.canceled:
			if id==finger:
				finger = -1
				stick = Vector2.ZERO
				pad.release()
				if skin.arranged==1 and not event.canceled and not party and not panel and not spirit and Time.get_ticks_msec()-thumb_when<280 and event.position.distance_to(thumb_at)<14.:
					battle_bar.pick(event.position,SLACK if duel.on and duel.fighting else 0.)
			if id==turning:
				turning = -1
				# A tap that never became a drag chooses an enemy or a person.
				if skin.arranged==1 and touched<14. and not event.canceled and pinch==-1:
					use_at(event.position)
			if id==pinch:
				pinch = -1
			var pressed: int = held_keys.get(id,0)
			held_keys.erase(id)
			if pressed in deck.LATE and not panel and not event.canceled and skin.arranged==1 and deck.at(event.position)==pressed:
				get_viewport().set_input_as_handled()
				action(pressed)
			return
		if panel:
			return
		if duel.tactical and duel.on and duel.hud.touched(event.position,true):
			get_viewport().set_input_as_handled()
			return
		if compass.press(event.position):
			get_viewport().set_input_as_handled()
			return
		if skin.arranged==1:
			var key: int = deck.at(event.position)
			if key:
				get_viewport().set_input_as_handled()
				held_keys[id] = key
				if key not in deck.LATE and not buttons[key].disabled:
					action(key)
				return
		if battle_bar.visible and battle_bar.get_global_rect().has_point(event.position):
			var local: Vector2 = event.position-battle_bar.global_position
			battle_bar.press(local)
			get_viewport().set_input_as_handled()
			return
		# Route simultaneous actions while another finger owns movement or the camera.
		var direct: bool = not party and (buttons[KEY_J].get_global_rect().has_point(event.position) or buttons[KEY_V].get_global_rect().has_point(event.position))
		if finger!=-1 or turning!=-1 or direct:
			for key in buttons:
				var button_node: Button = buttons[key]
				if button_node.is_visible_in_tree() and button_node.get_global_rect().has_point(event.position):
					get_viewport().set_input_as_handled()
					held_keys[id] = key
					if not button_node.disabled:
						action(key)
					if key==KEY_J:
						repeat_timer = 0.41
					return
	if event is InputEventScreenDrag:
		if event.index==finger:
			pad.move(event.position)
			stick = pad.axis
			if skin.arranged==1:
				running = pad.pushed
		elif event.index==turning or event.index==pinch:
			var apart: float = spots.get(turning,Vector2.ZERO).distance_to(spots.get(pinch,Vector2.ZERO))
			spots[event.index] = event.position
			if pinch!=-1 and turning!=-1:
				zoom = clampf(zoom-(spots[turning].distance_to(spots[pinch])-apart)*.022,4,16)
				return
			touched += event.relative.length()
			yaw -= event.relative.x*0.006
			if skin.arranged==1 and touched>40. and (not is_inf(look_pitch) or absf(event.relative.y)>absf(event.relative.x)*1.6):
				if is_inf(look_pitch):
					look_pitch = -camera.rotation.x
				look_pitch = clampf(look_pitch+event.relative.y*.004,deg_to_rad(-20),deg_to_rad(65))

func _unhandled_input(event):
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed and not event.canceled and event.device!=InputEvent.DEVICE_ID_EMULATION and not panel:
		orbiting = true
		if not mouse_look:
			pressed_at = event.position
			dragged = 0.
			swipe = Vector2.ZERO
		get_viewport().set_input_as_handled()
		return
	if not party and not panel and not spirit and not archive.inside(self):
		if event is InputEventKey and event.keycode==KEY_J and event.pressed and not event.echo:
			key_attack = true
	if event is InputEventJoypadButton and event.is_action_pressed(&"interact"):
		action(KEY_E)
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.is_action(&"camera_left") or event.is_action(&"camera_right") or event.keycode in [KEY_Q,KEY_E]:
			return
		pressed(event.keycode)
		if LEAVES.has(event.keycode):
			get_viewport().set_input_as_handled()
	if panel:
		return
	if event is InputEventScreenTouch and event.pressed and not event.canceled:
		if event.position.x<get_viewport().get_visible_rect().size.x/2:
			if finger==-1:
				finger = event.index
				thumb_at = event.position
				thumb_when = Time.get_ticks_msec()
				pad.engage(event.position)
		elif turning==-1:
			turning = event.index
			touched = 0.
			spots[turning] = event.position
		elif pinch==-1 and skin.arranged==1:
			pinch = event.index
			spots[pinch] = event.position
	if event is InputEventMouseButton and event.pressed:
		if event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			zoom = clampf(zoom+(-1 if event.button_index==MOUSE_BUTTON_WHEEL_UP else 1),4,16)

func view():
	if not party:
		hero.look.outfit(self)
	battle_bar.refresh()
	encounter.update_target(self)
	# Wide while travelling. A close fight and a deciding blow draw nearer.
	var distance := maxf(zoom,combat_zoom)
	if is_inf(look_pitch) and distance>6. and distance<9.:
		distance = lerpf(distance,6.,smoothstep(0.,1.,land.sightline.beside))
	# The ordered fight is seen from afar and from above, and the picture stands
	# still: nothing draws nearer, whoever fights keeps a place in it.
	var order: float = land.sightline.order
	var reach_ := clampf(zoom/7.4,.75,1.7)
	distance = lerpf(distance,minf(distance,3.2),smoothstep(0.,.35,gore.close)*(1.-order))
	distance = lerpf(distance,maxf(distance,9.6*reach_),order)
	distance += 1.7*ride.rise
	var focus := hero.position+Vector3.UP*(.95*ride.rise+lerpf(1.67,1.0,clampf((distance-5)/6,0,1))+.29*Motion.height(jump))
	if is_inf(look_pitch) and not descent.level:
		# Hold both bodies in the picture, not only the hero's back.
		focus += land.sightline.lean
	var pitch: float = land.sightline.tilt(distance)
	var offset := land.sightline.orbit(self,pitch,distance)
	if order>0. and is_inf(look_pitch) and not descent.level:
		var seat_: Array = land.sightline.perch(self,reach_,get_process_delta_time())
		offset = (focus+offset).lerp(seat_[1],order)
		focus = focus.lerp(seat_[0],order)
		offset -= focus
	camera.fov = lerpf(52.,46.,order)
	if descent.level:
		var back := Vector3.BACK.rotated(Vector3.UP,yaw)
		offset = back*10.05+Vector3.UP*(6.4 if zoom>=10. else 3.8)
		# Ease the arena's forward framing back over the player at steep angles.
		var lead := 1. if is_inf(look_pitch) else 1.-smoothstep(.0,.68,absf(look_pitch-atan2(offset.y,10.05)))
		if descent.level in [descent.TRAIL,descent.CROSSING]:
			offset = back*5.+Vector3.UP*10.
		else:
			focus -= back*2.35*lead
	if not is_inf(look_pitch):
		var arm := offset.length()
		var ground := hero.position.y+.55
		if look_pitch<0.:
			# Shorten the boom at the floor, leaving room behind the character.
			arm = minf(arm,maxf(3.35,(focus.y-ground)/-sin(look_pitch)))
		offset = offset.slide(Vector3.UP).normalized()*cos(look_pitch)*arm
		offset.y = maxf(ground-focus.y,sin(look_pitch)*arm)
	# On the edge of a cliff the view rises over the hero's head and looks down.
	overlook = lerpf(overlook,land.terra.drop(hero.position,-offset) if is_inf(look_pitch) else 0.,minf(1.,get_process_delta_time()*2.2))
	if overlook>.01:
		offset += Vector3.UP*2.8*overlook
	camera.position = land.clear_view(focus,focus+offset)
	if raid.on():
		camera.position = raid.scene.frame(camera.position,hero.position,raid.standing)
	if descent.level:
		descent.frame(camera.position)
	if archive.inside(self):
		camera.position = archive.frame_view(camera.position,focus)
	if cloister.inside(self):
		camera.position = cloister.frame_view(camera.position,focus)
	if deep.within(hero.position):
		camera.position = deep.frame(camera.position,focus)
	if sea.place(hero.position)==sea.ABOARD:
		camera.position = sea.ship.scene.frame(camera.position)
	var uphill := 0.0
	if hero.position.x>=10 and hero.position.x<61 and hero.position.z>=38 and hero.position.z<=62:
		uphill = clampf((land.Ridge.elevation(hero.position.x-offset.x)-hero.position.y)*.27,0,.49)
	if hero.position.x< -330. and land.terra.within(hero.position) or land.abroad(hero.position):
		# Look up where the path climbs and down where it falls.
		var ahead := -offset.slide(Vector3.UP).normalized()
		var rise := 0.
		for far in [5.,9.,14.]:
			var p: Vector3 = hero.position+ahead*far
			rise += clampf((land.terra.at(p.x,p.z)-hero.position.y)/far,-.5,.5)/3.
		uphill = rise*2.2
	var aim := focus+Vector3.UP*uphill
	if overlook>.01:
		aim += (-offset.slide(Vector3.UP).normalized()*8.+Vector3.DOWN*2.2)*overlook
	camera.look_at(aim)
	if not is_inf(look_pitch):
		camera.rotation.x = -look_pitch
	heft.frame(camera)
	land.ridge.frame_view(camera.position,focus)
	land.sightline.update(camera.global_position,hero.global_position)
	land.canopy.set_shader_parameter("player_chest",hero.global_position+Vector3.UP*(1.12+Motion.height(jump)))
	land.road.ash.set_shader_parameter("player_chest",hero.global_position+Vector3.UP*(1.12+Motion.height(jump)))
	satchel.frame(self,focus)
	if not party:
		masters.tick(self)
	speaker.follow(self)
	if descent.level:
		buttons[KEY_F].text = "G   Torna"
		buttons[KEY_E].text = "F   Urna" if descent.level==descent.TRAIL and not descent.trail.blessing else "F   Varco"
		if descent.level==descent.TRAIL and not path.mastery and (descent.trail.beyond(hero.position-descent.CENTER) or descent.trail.at_urn(hero.position-descent.CENTER)):
			buttons[KEY_E].text = "F Esamina"
		buttons[KEY_E].visible = foes.is_empty()
	elif not party:
		buttons[KEY_E].visible = true
	if satchel.nearby(self)>=0:
		buttons[KEY_E].text = "F Commercia"
	land.scenery.follow(land,camera.position.z,camera.position.x)
	status.text = "%s     •     Vita %d     •     Eco %s     •     Fama %d"%[path.title(),health,"pronta" if echo_available() else ("%.1f"%echo if echo>0 else "bloccata"),path.renown]
	if not party:
		var text = objective()
		var point := next_point()
		quest.follow(self,point)
		if quest.escape!=Vector2.ZERO and quest.ready_here and not quest.keys.has(KEY_SPACE):
			text = "Segui la freccia turchese per schivare"
		if not quest.ready_here and point!=quest.destination and point.z in [24.,39.]:
			text = "Attraversa il ponte • "+quest.chapter
		task.text = text if quest.ready_here else route()+"   •   "+text
		if encounter.can_parry:
			task.text = "3 • Para ora e rispondi con 1"
	if not party:
		chorus.display(land,salt.complete and not spirit)
		if chorus.blessing>0:
			status.text += "   •   Coro %d s"%ceili(chorus.blessing)
	note.visible = message_time>0
	vitals.health(health)
	cooldowns[KEY_K].cooldown(echo)
	cooldowns[KEY_L].cooldown(dash)
	cooldowns[KEY_J].cooldown(strike)
	cooldowns[KEY_V].cooldown(parry_wait)
	buttons[KEY_V].visible = duel.fighting if party else encounter.visible
	buttons[KEY_V].disabled = parry_wait>0 or jump>0 or roll>0
	var prompt := "3  Ora!" if encounter.can_parry else "3  Para"
	if buttons[KEY_V].text!=prompt:
		buttons[KEY_V].text = prompt
		buttons[KEY_V].add_theme_color_override("font_color",Color("fff794" if encounter.can_parry else "ffdfaa"))
	buttons[KEY_C].text = "Y  Passo" if running else "Y  Corri"
	buttons[KEY_SPACE].disabled = jump>0 or roll>0
	buttons[KEY_L].disabled = dash>0
	buttons[KEY_J].visible = not spirit and not archive.inside(self)
	buttons[KEY_K].visible = not spirit and not archive.inside(self)
	buttons[KEY_K].disabled = echo>0 or forms.beast()
	buttons[KEY_R].visible = not party and path.curse>0 and not spirit
	buttons[KEY_R].disabled = forms.left<=0 and forms.charge<3
	buttons[KEY_R].text = forms.caption()
	for key in deck.ARTS:
		buttons[key].visible = not party and not spirit and not archive.inside(self)
	if party:
		for key in Party.Arena.KEYS:
			var art := party.plan(key)
			buttons[key].visible = not art.is_empty()
			if art:
				var i: int = Party.Arena.KEYS.find(key)
				var me: Dictionary = party.players[party.slot].get("art",{})
				var left: float = me.wait[i] if me and me.window[i]<=0. else 0.
				buttons[key].text = "%.0f s"%ceilf(left) if left>0. else "%s  %s"%[OS.get_keycode_string(key),art.cap]
				buttons[key].disabled = left>0. or me.get("pool",0.)<art.cost
		buttons[KEY_7].visible = duel.on and path.job>=0
	buttons[KEY_O].visible = not party
	buttons[KEY_X].visible = ride.offered(self) and not duel.trial
	buttons[KEY_X].text = "X  "+ride.caption()
	buttons[KEY_M].visible = not party
	buttons[KEY_ESCAPE].visible = not party
	buttons[KEY_H].visible = buttons[KEY_5].visible and (duel.known(self,KEY_H) if duel.on else not party)
	buttons[KEY_U].visible = buttons[KEY_5].visible and duel.on
	if not party:
		for i in [3,4,5,6]:
			buttons[KEY_5+i].visible = buttons[KEY_5].visible and craft.offers(i)
	buttons[KEY_H].text = "H  %.0f s"%satchel.wait if satchel.wait>0. else "H  Tonico ×%d"%satchel.tonics
	if not party:
		buttons[KEY_SPACE].visible = not ride.active()
		buttons[KEY_L].visible = not ride.passive()
		if ride.passive():
			# Hands in the lap: nothing to fight with while carried.
			for key in [KEY_J,KEY_K,KEY_U,KEY_R,KEY_H]+deck.ARTS:
				buttons[key].visible = false
	buttons[KEY_J].disabled = strike>(0. if party else BUFFER) and not duel.on
	if not party:
		buttons[KEY_K].text = "2 Eco +12" if resonance>0 else "2   Eco"
		if resonance>0:
			status.text += "   •   Sigillo %.1f s"%resonance
		buttons[KEY_J].text = "1   Colpo" if chain_left<=0 or combo==0 else "1   %d / 3"%combo

		if riposte>0:
			buttons[KEY_J].text = "1 Risposta"
			status.text += "   •   Risposta %.1f s"%riposte
	skin.refresh(get_process_delta_time())

# Stop the inward component of a step at the guardian's reach. Keep the
# tangential component so circling a winding-up enemy stays possible.
func melee_step(origin: Vector3,step: Vector3) -> Vector3:
	for foe in foes.values():
		var offset: Vector3 = (foe.actor.position-origin).slide(Vector3.UP)
		var gap := offset.length()
		if gap<.001 or gap>2.+step.length():
			continue
		var axis := offset/gap
		var limit := maxf(0.,gap-clampf(1.38*foe.actor.scale.x,1.25,1.8))
		step -= axis*maxf(0.,step.dot(axis)-limit)
	return step

func _physics_process(dt):
	if hero.position.z>=12:
		land.ridge.tick(dt)
	repeat_timer = maxf(0,repeat_timer-dt)
	if party and not duel.on and not panel and repeat_timer<=0 and strike<=0 and held_keys.values().has(KEY_J):
		action(KEY_J)
		repeat_timer = 0.41
	if not panel:
		# Positive yaw turns Godot's forward vector toward the left.
		var turn := 0. if mouse_look else Input.get_axis(&"camera_right",&"camera_left")
		if turn!=0.:
			travel_yaw += turn*TURN_RATE*dt
			align = true
	if skin.arranged==1 and turning==-1 and not panel and stick.y<.35 and absf(stick.x)>.2 and not battle_bar.current():
		# The view swings gently behind a hero steered with the thumb.
		yaw -= stick.x*dt*.85
	var dir := travel()
	var on_keys := stick.length()<=.05
	if dir.length()>.05 and on_keys and not panel:
		if mouse_look:
			if orbit_offset!=0.:
				steer()
				dir = travel()
		elif not orbiting:
			# Walking brings the camera back behind the character.
			orbit_offset *= exp(-dt*3.4)
			if absf(orbit_offset)<.002:
				orbit_offset = 0.
	if party:
		impact.advance(self,dt)
		party.tick(dt,Vector3.ZERO if panel else dir)
		return
	heft.tick(dt)
	gore.tick(self,dt)
	if panel:
		return
	var roll_step := Motion.roll_speed(roll,dt)
	for key in ["rest_left","echo","strike","dash","guard","rush","jump","roll","riposte","resonance","message_time","chain_left"]:
		set(key,maxf(0,get(key)-dt))
	elapsed += dt
	parry_wait = maxf(0.,parry_wait-dt)
	gesture_time = fmod(gesture_time+dt,TAU*100.)
	if descent.level:
		descent.tick(elapsed)
	land.sightline.advance(dt,self)
	chorus.advance(dt)
	var ahead := Vector3.FORWARD.rotated(Vector3.UP,travel_yaw)
	var backward := on_keys and dir.dot(ahead)<-.05
	if roll_step<=0. and not ride.active():
		if not on_keys:
			facing = dir.normalized()
			align = false
			hero.rotation.y = rotate_toward(hero.rotation.y,atan2(-facing.x,-facing.z),dt*16.)
		else:
			if dir.length()>.05:
				align = true
			# A blow keeps the body on its target until the swing is over.
			if align and strike<=0.:
				facing = ahead
				hero.rotation.y = rotate_toward(hero.rotation.y,travel_yaw,dt*16.)
	var sprint := (running or Input.is_key_pressed(KEY_SHIFT)) and not backward and not duel.fighting
	pace = move_toward(pace,1. if sprint and dir.length()>.05 else 0.,dt*5.)
	var speed := lerpf(8.1,10.6,pace) if forms.beast() or passage.walking else 5.4*lerpf(1.,Motion.RUN,pace)
	var velocity := facing*roll_step if roll_step>0. else dir*speed*(Motion.BACKPEDAL if backward else 1.)
	velocity = arts.steer(velocity*(duel.tread()*craft.speed() if roll_step<=0. else 1.),dt)
	var previous := hero.position
	if ride.active():
		ride.carry(self,dt,dir)
	elif archive.inside(self):
		archive.tick(dt)
		hero.position = archive.walk(previous+velocity*dt)
	elif cloister.inside(self):
		cloister.tick(dt)
		hero.position = cloister.CENTER+(previous+velocity*dt-cloister.CENTER).limit_length(16.6)
	elif descent.level==descent.CROSSING:
		hero.position = descent.CENTER+descent.crossing.walk(previous-descent.CENTER,velocity*dt)
	elif descent.level==descent.TRAIL:
		hero.position = descent.CENTER+descent.trail.walk(previous-descent.CENTER,velocity*dt)
		descent.trail.trap(self,previous)
	else:
		var step: Vector3 = velocity*dt
		if reach_left>0. and roll_step<=0.:
			var stride: Vector3 = (reach_way*dt).limit_length(reach_left)
			reach_left -= stride.length()
			# Rounding can leave a remainder too small to walk, which would
			# hold the hero in place until the next blow.
			if reach_left<.001:
				reach_left = 0.
			step = stride
		if not spirit and not descent.level and roll_step<=0. and jump<=0 and not step.is_zero_approx():
			step = melee_step(previous,step)
		hero.position = land.walkable(previous,previous+step)
	ride.tick(self,dt)
	salt.tick(self,dt,previous)
	land.road.tick(self,dt)
	brina.tick(self,dt)
	passage.tick(self,dt)
	bane.tick(self,dt)
	rise.tick(self,dt)
	isle.tick(self,dt)
	sides.tick(self,dt)
	sea.tick(self,dt)
	lands.tick(self,dt)
	vite.tick(self,dt)
	viva.tick(self,dt)
	onset.tick(self,dt)
	deep.tick(self,dt)
	raid.tick(self,dt)
	for realm in land.realms:
		realm.tick(self,dt)
	atlas.tick(self,dt)
	for resident in [land.mira,land.ivo,village.leda]+village.people+satchel.actors+land.road.town.people():
		if not resident.visible or not near(resident.position,16):
			continue
		var delta: Vector3 = hero.position-resident.position
		var gap := delta.length()
		var look := 0.
		if gap<6. and gap>.4:
			var heading := atan2(-delta.x,-delta.z)
			resident.rotation.y = lerp_angle(resident.rotation.y,heading,1.-exp(-dt*3.2))
			look = angle_difference(resident.rotation.y,heading)
		preload("res://resident.gd").greet(resident,gesture_time,gap,look)
		if resident.has_meta("look"):
			resident.get_meta("look").converse(resident,dt,gap)
	preload("res://pilgrim.gd").attend(land.guide,hero.position,dt)
	var previous_phase: float = hero.phase
	hero.threatened = encounter.visible and not spirit
	hero.look.course = (dir if roll_step<=0. else Vector3.ZERO).rotated(Vector3.UP,-hero.rotation.y)
	hero.pose(dt,previous.distance_to(hero.position),strike,echo,rush,jump,roll,pace)
	if cloister.inside(self) and jump<=0:
		cloister.footfall(hero,previous_phase,rush>0)
	if not spirit:
		impact.advance(self,dt)
		battle_bar.tick(dt)
		arts.land_leap(self,previous.distance_to(hero.position),dt)
		arts.tick(self,dt)
		craft.tick(dt)
		land.debris.tick(self,dt)
		loot.tick(self,dt)
		# Start the next swing after resolving the previous frame's contacts.
		if duel.on:
			duel.tick(self,dt)
		elif strike<=.00001 and rest_left<=.00001 and roll<=0. and (queued_hit or key_attack or held_keys.values().has(KEY_J)):
			strike = 0.
			attack(false)
		forms.tick(dt,velocity,self)
		enemies(dt)
		village.tick(self,dt)
	var fighting: bool = encounter.visible and preload("res://combat_guide.gd").focus(self)!=null
	combat_zoom = move_toward(maxf(zoom,combat_zoom),6.2 if fighting and is_inf(look_pitch) and zoom<6.2 else zoom,dt*7)
	# Leaving the page saves too, so a steady rhythm can stay slow.
	if elapsed>=20:
		save()
		elapsed = 0
	view()

func waypoint() -> Vector3:
	if descent.level:
		if descent.level==descent.CROSSING:
			return descent.crossing.target(self)
		if descent.level==descent.TRAIL:
			return descent.CENTER+descent.trail.target(hero.position-descent.CENTER)
		var nearest := descent.GATE
		var distance := INF
		for f in foes.values():
			var d := hero.position.distance_to(f.actor.position)
			if d<distance:
				distance = d
				nearest = f.actor.position
		return nearest
	if passage.walking:
		return passage.target()
	if spirit:
		return cloister.target(self)
	var realm = land.guide_of(self)
	if realm:
		return realm.target(self)
	if raid.guiding(self):
		return raid.target(self)
	if isle.guiding(self):
		return isle.target(self)
	if quest.seaward(self):
		return sea.target(self)
	if sides.guiding(self):
		return sides.target(self)
	if bane.guiding(self):
		return bane.target(self)
	if rise.guiding(self):
		return rise.target(self)
	if viva.tales.guiding(self):
		return viva.tales.target(self)
	if vite.leading(self):
		return vite.leading(self).tales.target(self)
	if lands.guiding(self):
		return lands.target(self)
	return story_point()

# Where the story of the valley goes on, whatever the screen follows.
func story_point() -> Vector3:
	if salt.complete and hero.position.z>118 and not land.ridge.tracked and chorus.remaining<=0:
		return salt.ALTAR
	if land.road.guiding(self) and hero.position.z<-47. and chorus.remaining<=0:
		return land.road.target(self)
	if foes.has(Collector.KEY) and not land.ridge.tracked and chorus.remaining<=0:
		return foes[Collector.KEY].actor.position
	if foes.has(Vesper.KEY) and not land.ridge.tracked and chorus.remaining<=0:
		return foes[Vesper.KEY].actor.position
	if land.road.guiding(self) and not land.ridge.tracked and chorus.remaining<=0:
		return land.road.target(self)
	if salt.complete and archive.choice and not land.ridge.tracked and chorus.remaining<=0:
		return brina.target(self) if feather and not brina.bond else hero.position
	if chorus.remaining>0:
		return chorus.site()
	if onset.on(self):
		return onset.target(self)
	if stage==1:
		var target := Vector3.ZERO
		var distance := INF
		for key in foes:
			var d := hero.position.distance_to(foes[key].actor.position)
			if d<distance and key<land.road.FIRST:
				distance = d
				target = foes[key].actor.position
		return target
	if phase==4:
		return salt.target(self) if village.choice else village.target(self)
	if stage==2:
		return Valley.ABBEY
	if phase==1:
		return Valley.BEACONS[order()[solved]]
	if phase==2:
		return Valley.PORT
	return Valley.MIRA

func next_point() -> Vector3:
	if raid.on():
		return raid.target(self)
	if duel.trial:
		return duel.target(self)
	if ride.passive():
		return ride.STOPS[ride.goal][1] if ride.mode==ride.CART else ride.shore(self)
	if satchel.destination>=0 and satchel.can_guide(self):
		return satchel.waypoint(self)
	if descent.level:
		return waypoint()
	if archive.inside(self):
		return archive.target()
	if deep.within(hero.position):
		return deep.next(self,waypoint())
	if isle.within(hero.position) or sea.within(hero.position) or land.road.tower.within(hero.position):
		var life = vite.here(self)
		return life.lead(self,waypoint()) if life else waypoint()
	if land.abroad(hero.position):
		return land.abroad(hero.position).next(self,waypoint())
	if seeking and Relics.available(self,seeking):
		return Relics.goal(self) if spirit else route_over_land(Relics.goal(self))
	if spirit and path.verses==4 and not passage.walking:
		return hero.position
	var target := waypoint()
	if party:
		target = quest.destination if party.players.has(party.slot) else Party.POINTS[party.rally]
		if hero.position.z< -70 or quest.ready_here:
			return target
	return route_over_land(target)

func route_over_land(target: Vector3,allow_ridge:=true) -> Vector3:
	var here := hero.position
	if lands.outside(here) or lands.outside(target):
		return cross_country(target,allow_ridge)
	if land.Ridge.upon(here):
		if not party and not spirit:
			return land.ridge.target(here)
		if target!=land.ridge.ORRERY:
			return land.ridge.RETURN
	var climbing: bool = target==land.ridge.ORRERY if party else land.ridge.tracked and not spirit and not Relics.available(self,seeking)
	if allow_ridge and climbing and here.x<=13:
		if here.z>=38 and here.z<=60:
			return Vector3(14,land.Ridge.elevation(14),47)
		target = Vector3(0,0,47)
	if (party.chorus.remaining>0 if party else chorus.remaining>0) and here.distance_to(target)<6:
		return target
	if (party.chorus.remaining>0 if party else chorus.remaining>0) and here.z>=73 and target.z>=73 and absf(here.z-target.z)>1.0 and here.z<109:
		if absf(here.x)>2:
			return Vector3(0,0,here.z)
		return Vector3(0,0,target.z)
	if here.z>=109 and here.z<115 and target.z<108:
		var side := 3 if here.x>=0 else -3
		return Vector3(side,0,here.z if absf(here.x)<2.55 else 108)
	if target.z>=38 and here.z<38:
		target = Vector3(0,0,24 if here.z<23 else 39)
	elif target.z<=25 and here.z>25:
		target = Vector3(0,0,39 if here.z>40 else 24)
	elif not party and village.choice and target.z>114 and here.z>=106 and here.z<114:
		var side := 3 if here.x>=0 else -3
		target = Vector3(side,0,here.z if absf(here.x)<2.55 else 115)
	elif not party and village.choice and here.z>=115 and target.z>=115:
		return target
	elif here.z>=73 and target.z>=73 and absf(here.z-target.z)>3 and absf(here.x)>3:
		target = Vector3(0,0,here.z)
	if target.z< -41. or here.z< -41.:
		return land.road.steer(here,target)
	return target

# From the road into the open lands, across them and back.
func cross_country(target: Vector3,allow_ridge: bool) -> Vector3:
	var here := hero.position
	if land.Ridge.upon(here):
		return land.ridge.RETURN
	if allow_ridge and not party and not spirit and land.ridge.tracked or land.Ridge.upon(target):
		target = Vector3(0,0,47)
	if land.terra.Cenere.within(here) or land.terra.Cenere.within(target) and here.z<land.terra.Cenere.MIDDLE:
		return land.terra.way(here,target)
	if land.terra.Sale.within(here) or land.terra.Sale.within(target) and here.z>land.terra.Sale.MIDDLE:
		return land.terra.way(here,target)
	if land.terra.Sale.within(target):
		return route_over_land(Vector3(0,0,124))
	if land.terra.Cenere.within(target):
		# Through the gate of the abbey first.
		return route_over_land(Vector3(0,0,-50))
	if here.z< -41.:
		return land.road.steer(here,Vector3(0,0,-38))
	if here.z>116.:
		return Vector3(0,0,115) if absf(here.x)<2. else Vector3(0,0,here.z)
	target.z = clampf(target.z,-38.,112.)
	return land.terra.way(here,target)

func route():
	var delta := (next_point()-hero.position).rotated(Vector3.UP,-yaw)
	var arrows := ["Avanti","Avanti dx","Destra","Dietro dx","Dietro","Dietro sx","Sinistra","Avanti sx"]
	if delta.length()<2:
		return "Qui"
	return arrows[roundi(atan2(delta.x,-delta.z)*4/PI)%8]+" %d m"%roundi(delta.length())

func chime():
	var sound := AudioStreamWAV.new()
	sound.format = AudioStreamWAV.FORMAT_16_BITS
	sound.mix_rate = 22050
	var samples := PackedByteArray()
	samples.resize(44100)
	for i in 22050:
		var t := i/22050.0
		var wave_value := sin(TAU*440*t)+0.4*sin(TAU*660*t)+0.18*sin(TAU*1190*t)
		samples.encode_s16(i*2,int(5400*wave_value*minf(1,t*120)*exp(-6*t)))
	sound.data = samples
	var bell := AudioStreamPlayer.new()
	bell.stream = sound
	add_child(bell)
	bell.finished.connect(bell.queue_free)
	bell.play()

func choose_sigil(id: int):
	party.command.rpc_id(1,Party.Sigils.KEYS[id-1])
	close()

func menu_party():
	close()
	reset_touch()
	panel = PanelContainer.new()
	panel.add_theme_stylebox_override("panel",style("101522fa"))
	place(panel,-330,-276,660,552,0.5,0.5)
	var scroll := ScrollContainer.new()
	panel.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	list.add_child(button("COMPAGNIA     •     Chiudi   ×",close))
	var hint := Label.new()
	hint.name = "PartyObjective"
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_color_override("font_color",Color("ffdc96"))
	hint.add_theme_font_size_override("font_size",20)
	hint.text = quest.chapter+"   •   "+quest.instruction+"\n"+quest.detail
	list.add_child(hint)
	if not quest.ready_here:
		list.add_child(button("Orienta e chiudi il gruppo",func():
			close()
			action(KEY_N)))
	if party.joined_from_menu:
		list.add_child(button("Torna alla campagna",return_to_campaign))
	for seat in party.players:
		var p = party.players[seat]
		var label := Label.new()
		label.text = "%s    •    %s    •    %s"%[party.called(seat),Party.trade(p),"Pronto" if p.ready else "In attesa"]
		list.add_child(label)
	list.add_child(button("Cambia disponibilità",func():
		party.command.rpc_id(1,KEY_G)
		close()))
	if party.leader==party.slot:
		list.add_child(button("G    Cambia raduno    •    "+Party.PLACES[party.rally],func():
			party.command.rpc_id(1,KEY_F)
			close()))
	var me = party.players[party.slot]
	if me.has("sigil"):
		var heading := Label.new()
		heading.text = "SIGILLI   •   Uno attivo per volta   •   Cambia presso Mira"
		list.add_child(heading)
		for index in range(1,4):
			var item: Button = button(Party.Sigils.title(me,index),choose_sigil.bind(index))
			item.name = "Sigil%d"%index
			item.disabled = not Party.Sigils.can_choose(me,index)
			list.add_child(item)
	list.add_child(button("Classe, percorso ed evoluzione",preload("res://party_calling.gd").open.bind(self)))
	list.get_child(-1).name = "Calling"
	list.add_child(button("Aspetto",preload("res://party_look.gd").open.bind(self)))
	list.get_child(-1).name = "Look"
	if me.vocation:
		list.add_child(button("Come si combatte",func(): duel.explain(self)))
	var guilds = party.guilds
	var id = guilds.membership(party.slot)
	var invite = guilds.invitations.get(party.slot,-1)
	if id<0:
		if invite>=0:
			list.add_child(button("Entra in "+guilds.NAMES[invite],send_guild.bind("accept",invite)))
			list.add_child(button("Rifiuta invito",send_guild.bind("decline",invite)))
		else:
			for i in guilds.NAMES.size():
				if not guilds.charters.has(i):
					list.add_child(button("Fonda   •   "+guilds.NAMES[i],send_guild.bind("found",i)))
	else:
		var guild = guilds.charters[id]
		var title := Label.new()
		title.text = "%s   •   Gloria %d   •   Guida %s"%[guilds.NAMES[id],guild.glory,str(guild.members[0]) if guild.members[0] else "assente"]
		list.add_child(title)
		if guild.members[0]==party.slot:
			for other in party.players:
				if other==party.slot:
					continue
				if other in guild.members:
					list.add_child(button("Trasferisci guida a "+party.called(other),send_guild.bind("promote",other)))
				elif guilds.membership(other)<0:
					list.add_child(button("Invita "+party.called(other),send_guild.bind("invite",other)))
		list.add_child(button("Lascia gilda",confirm_leave.bind(id)))

func confirm_leave(id):
	close()
	panel = PanelContainer.new()
	panel.add_theme_stylebox_override("panel",style("101522fa"))
	place(panel,-315,-115,630,230,0.5,0.5)
	var list := VBoxContainer.new()
	panel.add_child(list)
	var warning := Label.new()
	warning.text = "Se sei l’ultimo membro la gilda perderà tutta la gloria."
	list.add_child(warning)
	list.add_child(button("Resta nella gilda",close))
	list.add_child(button("Conferma uscita",send_guild.bind("leave",id)))

func send_guild(operation,target):
	party.guild_command.rpc_id(1,operation,target)
	close()

func invite_menu():
	close()
	panel = PanelContainer.new()
	panel.add_theme_stylebox_override("panel",style("101522fa"))
	place(panel,-373,-272,746,275,0.5,0.5)
	var list := VBoxContainer.new()
	panel.add_child(list)
	var hint := Label.new()
	hint.text = "Incolla un invito ricevuto da una persona fidata.\nLa campagna verrà salvata prima di entrare."
	list.add_child(hint)
	var field := LineEdit.new()
	field.name = "Invite"
	field.placeholder_text = "Invito privato"
	field.secret = true
	field.max_length = 350
	field.custom_minimum_size.y = 54
	field.add_theme_font_size_override("font_size",19)
	list.add_child(field)
	list.add_child(button("Verifica destinazione",func():
		var request := Party.PrivateSession.new()
		if not request.parse(field.text):
			hint.text = "Invito non valido. Incolla il codice completo ricevuto dal server."
			return
		field.clear()
		confirm_invite(request)))
	list.add_child(button("Annulla",close))

func confirm_invite(request):
	close()
	panel = PanelContainer.new()
	panel.add_theme_stylebox_override("panel",style("101522fa"))
	place(panel,-362,-180,724,360,0.5,0.5)
	var list := VBoxContainer.new()
	panel.add_child(list)
	var hint := Label.new()
	hint.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	hint.text = "Posto %d   •   Controlla il server prima di entrare\n\n%s"%[request.seat,request.endpoint]
	list.add_child(hint)
	list.add_child(button("Entra nella compagnia",enter_party.bind(request)))
	list.add_child(button("Annulla",close))

func enter_party(request):
	if party:
		return
	if not save():
		close()
		return
	get_tree().set_meta("pending_party",request)
	# The character goes in with the face and the trade it has here.
	get_tree().set_meta("pending_look",{"origin":path.origin,"visage":path.visage.duplicate(),"name":who,"vocation":path.vocation})
	if get_tree().reload_current_scene()!=OK:
		get_tree().remove_meta("pending_party")
		get_tree().remove_meta("pending_look")
		close()
		say("Impossibile aprire la compagnia")

func return_to_campaign():
	if party and party.joined_from_menu:
		party.leave()
		get_tree().reload_current_scene()
