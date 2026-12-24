extends Node3D
const Valley = preload("res://valley.gd")
const Path = preload("res://path.gd")
var land := Valley.new()
var hero: Node3D
var camera := Camera3D.new()
const Relics = preload("res://relics.gd")
const Overture = preload("res://overture.gd")
const CharacterSheet = preload("res://character_sheet.gd")
var satchel := preload("res://satchel.gd").new()
var heft := preload("res://heft.gd").new()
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
var archive := preload("res://archive.gd").new()
var salt := preload("res://salt_pass.gd").new()
var chorus := preload("res://chorus.gd").new()
var village := preload("res://valbruma.gd").new()
var path := Path.new()
var forms := preload("res://forms.gd").new()
var file := "user://bell.cfg"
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
var combat_zoom := 0.0
var remaining := {}
var strike := 0.0
var echo := 0.0
var dash := 0.0
var guard := 0.0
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
var zoom := 5.55
var stick := Vector2.ZERO
var finger := -1
var pad := preload("res://thumbstick.gd").new()
var turning := -1
var held_keys := {}
# A second finger on the view changes the distance.
var pinch := -1
var spots := {}
var touched := 0.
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

func _ready():
	add_child(land)
	hero = land.figure(Valley.START,"419855","79fff1")
	hero.look = preload("res://champion.gd").attach(hero,"hero")
	add_child(camera)
	camera.fov = 49
	# Far enough for the citadel. Everything else hides in the fog.
	camera.far = 420
	add_child(hud)
	skin.complete_fonts()
	Foley.ambience(self)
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
	land.debris = preload("res://breakage.gd").new()
	land.debris.build(self)
	# A separate save lets the owner try a chapter without finishing the story.
	var trial: String = land.road.trial()
	if trial:
		file = "user://prova-%s.cfg"%trial
	var data := ConfigFile.new()
	if data.load(file)==OK:
		stage = clampi(data.get_value("hero","stage",0),0,4)
		health = clampi(data.get_value("hero","health",100),1,100)
		hero.position = data.get_value("hero","position",Valley.START)
		discovered = data.get_value("hero","discovered",false)
		phase = clampi(data.get_value("ferry","phase",0),0,4)
		fate = data.get_value("ferry","fate",0)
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
		archive.restore(self,data)
		feather = archive.choice!=0 and data.get_value("battle","feather",false)==true
		loot.restore(self,data)
		if not satchel.unlocked(self,satchel.ring):
			satchel.ring = -1
		satchel.apply(self)
		if not data.has_section_key("satchel","fragments"):
			for i in satchel.HUNTS.size():
				if satchel.unlocked(self,i):
					satchel.fragments += 1 if i<2 else 3
		if feather:
			brina.restore(data)
		cloister.restore(self)
		var search = data.get_value("progress","seeking",0)
		if search is int and search in [1,2,3] and not path.owned[search]:
			seeking = search
	elif trial:
		land.road.rehearse(self,trial)
	refresh()
	view()
	if Overture.wanted():
		Overture.new().setup(self)

func save():
	satchel.settle(self)
	var data := ConfigFile.new()
	satchel.store(data)
	loot.store(data)
	for key in ["stage","health","discovered","spirit"]:
		data.set_value("hero",key,get(key))
	data.set_value("hero","position",land.road.tower.shelter(descent.origin if descent.level else hero.position))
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
	path.store(data)
	data.set_value("progress","seeking",seeking)
	forms.store(data)
	village.store(data)
	salt.store(data)
	land.road.store(data)
	archive.store(data)
	land.ridge.store(data)
	if data.save(file+".tmp")!=OK or DirAccess.rename_absolute(file+".tmp",file)!=OK:
		say("Salvataggio non riuscito")
		return false
	return true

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
		land.ridge.leaving = hero.position.x>13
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
	land.ridge.leaving = hero.position.x>13
	remaining[Vesper.KEY] = Vesper.HEALTH
	foes[Vesper.KEY] = preload("res://guardian.gd").new(land,Vesper.KEY)
	say("Il Vespro scende sul sentiero a sud della campana.")
	save()
	view()

func spawn():
	for z in remaining:
		foes[z] = preload("res://guardian.gd").new(land,z)

func order():
	return [1,2,0] if stage==4 else [0,2,1]

func refresh():
	satchel.refresh(self)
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
	if descent.level:
		descent.interact(self,alt)
		return
	chime()
	var merchant: int = satchel.nearby(self)
	if not alt and merchant>=0:
		if satchel.destination==merchant:
			satchel.destination = -1
		CharacterSheet.open(self,2,merchant)
		return
	if brina.interact(self,alt) or archive.interact(self,alt):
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
			say("Guida • Il sigillo lunare apre un varco a est. F per tornare.")
		else:
			cloister.interact(self)
	elif near(Valley.MIRA):
		if stage==0:
			stage = 1
			remaining = wave()
			spawn()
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
				remaining = wave()
				spawn()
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
	return Path.reach(path.job,true)+(1 if path.origin==1 else 0)-(3 if path.secret and path.job==3 else 0)+(1 if path.branches[1]>=2 else 0)

func melee_radius() -> float:
	return Path.reach(path.job,false)+(1 if forms.beast() else 0)

func echo_available() -> bool:
	return echo<=0 and not forms.beast() and not (path.secret and path.job==5 and health<=6)

func clear_attacks():
	battle_bar.auto = false
	queued_hit = false
	key_attack = false

func parry_target():
	if party or spirit or archive.inside(self) or jump>0 or roll>0 or parry_wait>0:
		return null
	var chosen = null
	for foe in foes.values():
		if foe.inner>0 or not near(foe.actor.position,melee_radius()) or not foe.perfect_window(hero.position):
			continue
		if chosen==null or foe.wind<chosen.wind:
			chosen = foe
	return chosen

func parry():
	if party or spirit or archive.inside(self) or jump>0 or roll>0 or parry_wait>0:
		return
	var foe = parry_target()
	parry_wait = 1.1 if path.branches[2]>=2 else 1.4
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
	parry_wait = .34 if path.branches[2]>=2 else .64
	if foe.actor.position.distance_squared_to(hero.position)>.001:
		facing = hero.position.direction_to(foe.actor.position)
		hero.look_at(foe.actor.position)
	impact.sparks(land,hero.position+facing*.7,Color("ffe09c"))
	impact.play(land,1,1.42)
	Foley.play(land,"parry",-3.,1.1)
	say("Parata perfetta • J per contrattaccare")

func attack(special: bool):
	if not special and not spirit and not archive.inside(self) and strike>0 and strike<=BUFFER:
		queued_hit = true
		return
	if archive.inside(self) or spirit or (special and forms.beast()) or (echo if special else strike)>0:
		return
	var radius := echo_radius() if special else melee_radius()
	var power: int = path.damage(special,stage)+(5 if not special and village.choice==1 else 0)+loot.bonus(self,"eco" if special else "colpo")
	if descent.level==2 and descent.trail.blessing==(-1 if not special else 1):
		power += 12 if special else 5
	if archive.choice==2 and special:
		power += 8
	if path.secret and special:
		if path.job==1:
			heal(24)
		elif path.job==5:
			if health<=6:
				say("Eco richiede più di 6 vita.")
				return
			health -= 6
	if forms.beast():
		power += 16
	if special:
		if forms.vampire():
			power += 24
		brina.listen(self)
		land.road.town.listen(self)
		village.listen(self)
		salt.listen(self)
		land.ridge.listen(self)
		if chorus.answer(hero.position):
			say("Coro di Valbruma • Eco cura 10 per due minuti")
		if chorus.blessing>0:
			heal(10)
		if village.choice==2:
			heal(10)
		echo = (6.0 if path.curse==2 else 4.0)-(1 if fate==2 and phase==4 else 0)
		if path.branches[1]==3:
			echo -= .5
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
	else:
		strike = 0.4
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
			chain_left = .93
			hero.hand = -1 if combo==2 else 1
			if combo==3:
				power += 8
				if path.branches[0]>=2:
					power += 12
				if path.mastery==2 and path.job==0:
					power += 24
			if closest>.01 and roll<=0:
				align = false
				facing = hero.position.direction_to(target.position)
				hero.look_at(target.position)
		else:
			combo = 0
	if not special:
		hero.overhead = combo==3
		if not target:
			hero.hand = 1
	var counter := not special and target!=null and riposte>0.
	var counter_bonus := 32 if satchel.charm==2 else 14
	if path.ring==3:
		counter_bonus += 18
	if path.branches[0]==3:
		counter_bonus += 20
	if path.mastery==2 and path.job==2:
		counter_bonus += 28
	if counter:
		power += counter_bonus
		riposte = 0.
		counter_target = 0
	var charged := special and resonance>0
	if charged:
		power += 12
		resonance = 0.
	var wave = impact.cast(land,hero,path.job,special,radius,charged,path.hybrid)
	# Capture offensive modifiers at launch. A menu change cannot rewrite a cast.
	wave.payload = {"ring":path.ring,"charm":satchel.charm,"counter":counter,"counter_bonus":counter_bonus,"power":power,"vampire":forms.vampire(),"curse":path.curse,
		"job":path.job,"pair":Relics.active(path),"root":path.worn[0]==1 or path.hybrid and path.job==3,
		"secret":path.secret,"hybrid":path.hybrid,"charged":charged,"finisher":not special and combo==3}
	for z in foes:
		var actor = foes[z].actor
		if (special and near(actor.position,radius)) or (not special and actor==target):
			wave.targets[z] = actor.get_instance_id()
	if special:
		save()

func resolve_contact(wave,z,distance: float):
	var f = foes[z]
	var special: bool = wave.echo
	var payload = wave.payload
	if payload.finisher and not payload.counter and f.wind>0 and f.inner==0 and f.break_wait<=0 and not f.underworld:
		f.stagger()
		f.break_wait = 4.
		say("Guardia spezzata • Attacco interrotto")
	if payload.get("counter",false):
		f.stagger()
		say("Risposta • +%d danni • Nemico stordito"%payload.counter_bonus)
	if payload.finisher and payload.get("charm",0)==1:
		heal(4)
		impact.sparks(land,hero.position,Color("75d1b3"))
	if payload.finisher and payload.get("ring",-1)==2:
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
	var critical := randf()*100.<loot.bonus(self,"critico")
	if critical:
		damage = int(damage*1.75)
	heal(loot.bonus(self,"sangue"))
	if payload.finisher and path.owned[0] and not forms.beast():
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
	if descent.level==2 and z==-30 and not descent.invoked:
		damage = mini(damage,remaining[z]-descent.HEALTH[z]/2)
	var strong: bool = payload.finisher or payload.charged or payload.counter or critical
	impact.number(land,f.actor,damage,strong,critical)
	remaining[z] -= damage
	heft.contact(self,f.actor,strong,special,Color(impact.COLORS[payload.job] if special else "ffbc67"),remaining[z]<=0)
	if z==-30 and descent.level==2 and not descent.invoked and remaining[z]<=descent.HEALTH[z]/2:
		descent.bind_king(self)
	elif remaining[z]<=0:
		f.clear_ground(false)
		f.warning.hide()
		impact.defeat(f.actor)
		foes.erase(z)
		remaining.erase(z)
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
		if path.branches[2]:
			recovery += 6
		recovery += loot.bonus(self,"cura")
		heal(recovery+(5 if path.origin==0 else 0)+(12 if path.job==5 else 0)+path.ranks[2]*5+(25 if special and payload.hybrid and payload.job==4 else 0))
		if not descent.level and foes.is_empty() and stage==1:
			stage = 2
			path.owned[0] = true
			say("Sigillo di bronzo • Tre colpi caricano Eco • B Diario")
		if z<land.road.FIRST:
			satchel.collect(self,z)
			loot.drop(self,z,f.actor.position)
		if not descent.level and stage in [1,2] and z in satchel.KEEPERS and not party:
			var job: Array = satchel.JOBS[satchel.KEEPERS.find(z)]
			say(("Sigillo di bronzo • " if stage==2 else "")+job[0]+" • Porta a "+job[2])
	if not wave.charged:
		if special and lantern:
			dash = maxf(0,dash-.5)
		wave.charged = true
		impact.play(land,1,.72 if payload.finisher or payload.counter else 1.)
		if not special and payload.secret and payload.job==4:
			echo = maxf(0,echo-.5)
		forms.hit()
	save()

func sunburst(foe):
	foe.root = maxf(foe.root,1.4)
	impact.sparks(land,foe.actor.position+Vector3.UP,Color("ffd074"))

func cancel_motion():
	clear_attacks()
	counter_target = 0
	hero.brace = 0.
	rush = 0.
	jump = 0.
	roll = 0.

func evade():
	if dash>0:
		return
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
	var input := travel()
	if input.length()>.05:
		facing = input.normalized()
	elif stick.length()<=.05 and align:
		facing = Vector3.FORWARD.rotated(Vector3.UP,travel_yaw)
	align = stick.length()<=.05
	hero.look_at(hero.position+facing)
	jump = 0.
	roll = Motion.ROLL
	rush = 0.26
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
			say("Schivata perfetta • J per stordire • Eco "+("pronta" if echo<=0 else "−2 s"))
			break
	guard = maxf(guard,0.65 if fate==1 and phase==4 else rush)
	if path.worn[1]==3:
		echo = maxf(0,echo-1)

func enemies(dt):
	for z in foes:
		var f = foes[z]
		if not f.tick(self,dt):
			continue
		if guard>0 or (f.inner>0 and Motion.over_ring(jump)):
			continue
		var damage := (30 if z==Vesper.KEY else (28 if z in [-40,-30,Collector.KEY] else 16))+(6 if path.curse==1 else 0)-(4 if path.origin==2 else 0)-(4 if path.worn[1]==2 else 0)
		if z>=land.road.FIRST:
			damage += f.harm-16
		damage -= 3 if archive.choice==1 else 0
		if path.mastery==3 and path.job==3:
			damage = maxi(1,damage-3)
		var shield := loot.bonus(self,"difesa")
		if shield:
			damage = maxi(mini(damage,4),damage-shield)
		health -= damage
		hero.recoil = .3
		impact.sparks(land,hero.position,Color("ff715b"))
		heft.wound(self,f.actor.position)
		skin.wound = 1.
		impact.play(land,1)
		say("−%d vita"%damage)
		if health<=0:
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
			spirit = z==-30
			hero.position = Valley.ABBEY if spirit else Valley.START
			if z>=land.road.FIRST:
				# The road starts again from its gate, with the freed names.
				hero.position = land.road.GATE+Vector3.FORWARD*1.5
				if land.road.town.stones:
					hero.position = land.road.town.WAYS[3][1]+Vector3(2.2,0,-1.2)
				if z>=land.road.tower.KING:
					hero.position = land.road.tower.BELOW
				land.road.clear(self)
				say("Sconfitto • Risali la torre: riprendi da dove eri" if z>=land.road.tower.KING else ("Sconfitto • Riparti da Senzavolto" if land.road.town.stones else "Sconfitto • Riparti dal cancello"))
			refresh()
			save()
			return

func objective():
	if satchel.destination>=0:
		if satchel.can_guide(self):
			var id := satchel.destination
			return quest.step(self,satchel.NAMES[id],satchel.SITES[id],2.6,"Raggiungi "+satchel.NAMES[id].get_slice(" • ",0),"T Commercia • "+satchel.NAMES[id],[KEY_E],"Segui il rombo fino al banco. Per annullare, tocca di nuovo il mercante nella scheda Mercanti.")
		satchel.destination = -1
	if descent.level:
		return descent.guide(self)
	return quest.describe(self)

# Sentences name keys. On a phone they name the controls on the glass.
func words(message: String) -> String:
	return deck.plain(message) if skin.arranged==1 else message

func say(message):
	note.text = words(message)
	message_time = 3.2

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
var vitals := Trim.new()
var cooldowns := {}

# Key, caption, offset and anchor of every action button.
const SEATS = [[KEY_P,"P   Patto",14,14,0,0],[KEY_B,"B   Diario",14,75,0,0],[KEY_Z,"Vista",-135,151,1,0],[KEY_N,"Orienta",-135,212,1,0],[KEY_J,"J   Colpo",-132,-88,1,1],[KEY_K,"K   Eco",-256,-88,1,1],[KEY_L,"L  Schiva",-132,-169,1,1],[KEY_SPACE,"Salta",-380,-88,1,1],[KEY_C,"C  Corri",-380,-169,1,1],[KEY_E,"T   Agisci",-256,-169,1,1],[KEY_F,"F   Scelta",-132,-250,1,1],[KEY_R,"R   Muta",-256,-250,1,1],[KEY_5,"Tecnica",-380,-250,1,1],[KEY_O,"Zaino",14,136,0,0]]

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
	var block = button("V  Para",action.bind(KEY_V))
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
	quality.setup(self)
	gauge.setup(self)

func close():
	if panel:
		panel.queue_free()
		panel = null

func change(key, count):
	path.set(key,(path.get(key)+1)%count)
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

func spend(i):
	if i<0:
		path.ranks = [0,0,0]
	else:
		path.train(i)
	save()
	menu(false)

func equip(i):
	path.wear(i)
	Relics.dress(self)
	save()
	Relics.open(self)

func track_ridge():
	seeking = 0
	land.ridge.leaving = hero.position.x>13 and not land.ridge.leaving
	land.ridge.tracked = not land.ridge.leaving if hero.position.x>13 else not land.ridge.tracked
	close()
	save()
	view()

func menu(profile):
	close()
	reset_touch()
	panel = PanelContainer.new()
	panel.add_theme_stylebox_override("panel",style("0d0b0efa"))
	place(panel,-415,-287,830,574,0.5,0.5)
	var scroll := ScrollContainer.new()
	panel.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	list.add_child(button("PATTO     •     "+path.title()+"                         Chiudi   ×" if profile else "DIARIO     •     Fama %d                         Chiudi   ×"%path.renown,close))
	var character_button = button("Equipaggiamento • Zaino • Talenti • Mercanti",CharacterSheet.open.bind(self))
	character_button.name = "Character"
	list.add_child(character_button)
	if descent.level:
		list.add_child(button("Torna in valle • Abbandona la sala",descent.leave.bind(self)))
		list.add_child(CharacterSheet.text(descent.NAMES[descent.level-1]+" • "+words(objective())+"\n"+words(quest.detail)))
		return
	if not profile and not spirit and not archive.inside(self):
		var ready := satchel.safe(self) and chorus.remaining<=0
		for i in mini(3,descent.completed+1):
			var entry = button("Discesa %d • "%(i+1)+descent.NAMES[i]+("  •  Superata" if descent.completed>i else ""),descent.enter.bind(self,i+1))
			entry.name = "Descent%d"%(i+1)
			entry.disabled = not ready
			list.add_child(entry)
		if descent.completed:
			var trail = button("Via delle urne • Benedizione per il Trono",descent.enter.bind(self,descent.TRAIL))
			trail.name = "Urns"
			trail.disabled = not ready
			list.add_child(trail)
		if not ready:
			list.add_child(CharacterSheet.text("Per scendere, lascia lo scontro e termina il Coro.",18))
	if profile:
		list.add_child(button("Entra in una compagnia privata",invite_menu))
		if path.mastery:
			list.add_child(CharacterSheet.text("Maestria del sole • "+Path.CLASSES[path.job]+" • Una via attiva alla volta",19))
			for branch in [2,3]:
				var chosen = path.mastery==branch
				var choice = button(("• " if chosen else "")+Path.MASTERIES[path.job][branch-2],specialize.bind(branch))
				choice.name = "Mastery%d"%branch
				choice.disabled = not satchel.safe(self)
				list.add_child(choice)
		var editable = stage==0
		var altar = stage>=3 and near(Valley.ABBEY) and not spirit
		for row in [["origin",Path.ORIGINS,Path.ROOTS,editable],["job",Path.CLASSES,Path.GIFTS,editable],["curse",Path.CURSES,Path.PRICES,editable or altar]]:
			var index = path.get(row[0])
			var b = button(row[1][index]+"    •    "+row[2][index],change.bind(row[0],row[1].size()))
			b.disabled = not row[3]
			list.add_child(b)
		var hybrid = button(Path.HYBRIDS[path.job]+"    •    "+Path.ARTS[path.job],func():
			path.hybrid = not path.hybrid
			path.secret = false
			save()
			menu(true))
		hybrid.disabled = not (altar and discovered and path.renown>=3)
		list.add_child(hybrid)
		if path.verses==4:
			var secret = button(("Disattiva " if path.secret else "")+Path.SECRETS[path.job]+" • "+Path.COSTS[path.job],func():
				path.secret = not path.secret
				path.hybrid = false
				save()
				menu(true))
			secret.name = "Secret"
			secret.disabled = not (altar and discovered and path.renown>=3)
			list.add_child(secret)
		var power := Label.new()
		power.name = "EchoPower"
		power.add_theme_color_override("font_color",Color(impact.COLORS[path.job]))
		power.add_theme_font_size_override("font_size",20)
		power.text = "Eco   •   %d danni base   •   Raggio %.1f m"%[path.damage(true,stage)+(8 if archive.choice==2 else 0),echo_radius()]
		if path.owned[0]:
			power.text += "\nSigillo di bronzo   •   Dopo il terzo colpo a segno usa Eco entro 5 s per +12 danni."
		list.add_child(power)
		var hint := Label.new()
		hint.text = "Scegli origine e classe prima di parlare a Mira.\nPer il cammino ibrido incontra la guida oltre il Velo e torna alla campana.\n\nW/S avanti e indietro, A/D girano, Q/E passo laterale. T interagisce.\nMouse destro premuto: guidi il personaggio. Sinistro premuto: ti guardi attorno. Insieme: corri avanti.\nClic sinistro seleziona un nemico, clic destro lo attacca o parla con chi hai vicino.\nSu telefono trascina a sinistra per muoverti e a destra per la visuale.\nC alterna corsa e passo. Spazio salta. L esegue una capriola. N orienta la visuale verso la meta."
		if skin.arranged==1:
			hint.text = "Scegli origine e classe prima di parlare a Mira.\nPer il cammino ibrido incontra la guida oltre il Velo e torna alla campana.\n\nPollice sinistro: cammini. Oltre il bordo del cerchio corri.\nPollice destro: trascini per guardarti attorno. Due dita avvicinano o allontanano.\nUn tocco su un nemico lo sceglie. Un tocco sulla bussola orienta la visuale verso la meta.\nI pulsanti per parlare, aprire e viaggiare compaiono solo quando servono."
		if path.curse:
			hint.text = forms.GIFTS[path.curse]+"\n\n"+hint.text
		hint.text = words(hint.text)
		list.add_child(hint)
	else:
		var info := Label.new()
		var step_text = objective()
		var help := Label.new()
		help.name = "CurrentQuest"
		help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		help.add_theme_font_size_override("font_size",21)
		help.add_theme_color_override("font_color",Color("ffdc96"))
		help.text = quest.chapter+"   •   "+words(step_text)+"\n"+words(quest.detail)
		list.add_child(help)
		if not quest.ready_here:
			help.text += "\nTocca Orienta, poi spingi la levetta in alto. All’arrivo tocca il pulsante con il bordo dorato." if skin.arranged==1 else "\nPremi Orienta, poi spingi la levetta in alto o usa W. All’arrivo premi il tasto con il bordo dorato."
			var orient = button("Orienta verso il rombo dorato e chiudi il Diario",func():
				close()
				action(KEY_N)
				view())
			orient.name = "QuestOrient"
			list.add_child(orient)
		info.text = "ALTRE ATTIVITÀ E PROGRESSI\nPunti allenamento   %d   •   Un punto ogni 3 fama"%path.points()
		if stage>=3:
			info.text += "\nCHIOSTRO   •   " + (Path.SECRETS[path.job] if path.verses==4 else "F alla campana, poi cerca la Guida e il sigillo lunare. Voci %d/3"%path.verses)
		info.text += "\n"+land.ridge.journal()
		if village.started:
			info.text += "\n"+village.journal(self)
		if salt.complete:
			info.text += "\n"+archive.journal()
		if village.choice:
			info.text += "\n"+salt.journal(self)
		if salt.complete:
			info.text += "\nCORO   •   Usa F al pozzo, poi Eco al mulino, alla scuola e al forno."
		if archive.choice:
			info.text += "\n"+land.road.journal()
		if feather:
			info.text += "\nPIUMA DEL VESPRO   •   Ogni schivata perfetta restituisce 8 vita."
		if brina.bond:
			info.text += "\nBRINA   •   "+brina.GIFTS[brina.bond]
		if lantern:
			info.text += "\nLANTERNA DEI NOMI   •   Eco a segno riduce di 0,5 s la ricarica di Schiva."
		elif village.choice and not spirit and not archive.inside(self) and not foes.has(Vesper.KEY):
			var active := foes.has(Collector.KEY)
			var summon = button("Abbandona la sfida • L’Esattore recupererà tutta la vita" if active else "Valbruma   •   Sfida l’Esattore dei Nomi",toggle_collector)
			summon.name = "Collector"
			summon.disabled = not active and chorus.remaining>0
			list.add_child(summon)
		if archive.choice and not feather and not spirit and not foes.has(Vesper.KEY) and not foes.has(Collector.KEY):
			var challenge = button("Invoca la Serafide del Vespro",call_vesper)
			challenge.name = "Vesper"
			list.add_child(challenge)
		var gear = button("Equipaggiamento   •   "+Relics.NAMES[Relics.active(path)],Relics.open.bind(self))
		gear.name = "Equipment"
		list.add_child(gear)
		var picture = button("Grafica   •   "+quality.NAMES[quality.choice],quality.cycle)
		picture.name = "Quality"
		picture.pressed.connect(func(): picture.text = "Grafica   •   "+quality.NAMES[quality.choice])
		list.add_child(picture)
		var readout = button("Diagnosi   •   "+("Accesa" if gauge.visible else "Spenta"),func(): gauge.turn(not gauge.visible))
		readout.name = "Gauge"
		readout.pressed.connect(func(): readout.text = "Diagnosi   •   "+("Accesa" if gauge.visible else "Spenta"))
		list.add_child(readout)
		info.text = words(info.text)
		list.add_child(info)
		if archive.inside(self):
			var exit_room = button("Esci dall’Archivio e conserva le voci",func():
				close()
				archive.leave(self)
				refresh()
				save()
				view())
			exit_room.name = "LeaveArchive"
			list.add_child(exit_room)
		elif not land.ridge.choice and not spirit:
			var track = button("Riprendi la storia" if land.ridge.tracked or (hero.position.x>13 and not land.ridge.leaving) else "Segui le luci dell’Osservatorio",track_ridge)
			track.name = "TrackRidge"
			list.add_child(track)
		for i in 3:
			list.add_child(button(Path.TALENTS[i]+"     %d / 3"%path.ranks[i],spend.bind(i)))
		list.add_child(button("Riassegna punti",spend.bind(-1)))

func action(key):
	if key==KEY_V:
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
		if key in [KEY_P,KEY_B,KEY_ESCAPE,KEY_O]:
			close()
		return
	match key:
		KEY_P,KEY_B: menu(key==KEY_P)
		KEY_O: CharacterSheet.open(self)
		KEY_R:
			if not spirit and path.curse and (forms.left>0 or forms.charge==3):
				forms.toggle()
				chime()
				save()
		KEY_J: attack(false)
		KEY_K: attack(true)
		KEY_L: evade()
		KEY_SPACE:
			if jump<=0 and roll<=0:
				jump = Motion.AIR
		KEY_C: running = not running
		KEY_E,KEY_F: interact(key==KEY_F)
		KEY_I:
			path.wear(0)
			Relics.dress(self)
			save()
		KEY_5: battle_bar.activate(4)
		KEY_Z: zoom = 12 if zoom<10 else 5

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
	if not spirit and battle_bar.pick(point):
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

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready():
		reset_touch()
		if not party:
			save()

func _input(event):
	if not party and not panel and not spirit and not archive.inside(self) and event is InputEventKey and event.pressed and not event.echo:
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
		if event.keycode>=KEY_1 and event.keycode<=KEY_6:
			battle_bar.activate(event.keycode-KEY_1)
			get_viewport().set_input_as_handled()
			return
	if event is InputEventKey and event.keycode==KEY_J and not event.pressed:
		key_attack = false
	var finger_mouse: bool = event is InputEventMouse and event.device==InputEvent.DEVICE_ID_EMULATION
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
	if event.is_action_pressed(&"interact"):
		# Preserve the existing touch button and party protocol action ID.
		action(KEY_E)
	elif event is InputEventKey and event.pressed and not event.echo:
		# KEY_E is also the internal id of the interact action, on T.
		if event.is_action(&"camera_left") or event.is_action(&"camera_right") or event.keycode in [KEY_Q,KEY_E]:
			return
		action(event.keycode)
	if panel:
		return
	if event is InputEventScreenTouch and event.pressed and not event.canceled:
		if event.position.x<get_viewport().get_visible_rect().size.x/2:
			if finger==-1:
				finger = event.index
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
	var distance := maxf(zoom,combat_zoom)
	var focus := hero.position+Vector3.UP*(lerpf(1.67,1.0,clampf((distance-5)/6,0,1))+.29*Motion.height(jump))
	var pitch := 0.089+maxf(0,distance-5)*0.082
	var offset := land.sightline.orbit(self,pitch,distance)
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
	camera.position = land.clear_view(focus,focus+offset)
	if descent.level:
		descent.frame(camera.position)
	if archive.inside(self):
		camera.position = archive.frame_view(camera.position,focus)
	if cloister.inside(self):
		camera.position = cloister.frame_view(camera.position,focus)
	var uphill := 0.0
	if hero.position.x>=10 and hero.position.z>=38 and hero.position.z<=62:
		uphill = clampf((land.Ridge.elevation(hero.position.x-offset.x)-hero.position.y)*.27,0,.49)
	camera.look_at(focus+Vector3.UP*uphill)
	if not is_inf(look_pitch):
		camera.rotation.x = -look_pitch
	heft.frame(camera)
	land.ridge.frame_view(camera.position,focus)
	land.sightline.update(camera.global_position,hero.global_position)
	land.canopy.set_shader_parameter("player_chest",hero.global_position+Vector3.UP*(1.12+Motion.height(jump)))
	land.road.ash.set_shader_parameter("player_chest",hero.global_position+Vector3.UP*(1.12+Motion.height(jump)))
	satchel.frame(self,focus)
	speaker.follow(self)
	if descent.level:
		buttons[KEY_F].text = "F   Torna"
		buttons[KEY_E].text = "T   Urna" if descent.level==descent.TRAIL and not descent.trail.blessing else "T   Varco"
		if descent.level==descent.TRAIL and not path.mastery and (descent.trail.beyond(hero.position-descent.CENTER) or descent.trail.at_urn(hero.position-descent.CENTER)):
			buttons[KEY_E].text = "T Esamina"
		buttons[KEY_E].visible = foes.is_empty()
	elif not party:
		buttons[KEY_E].visible = true
	if satchel.nearby(self)>=0:
		buttons[KEY_E].text = "T Commercia"
	land.scenery.follow(land,camera.position.z)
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
			task.text = "V • Para ora e rispondi con J"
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
	buttons[KEY_V].visible = not party and encounter.visible
	buttons[KEY_V].disabled = parry_wait>0 or jump>0 or roll>0
	var prompt := "V  Ora!" if encounter.can_parry else "V  Para"
	if buttons[KEY_V].text!=prompt:
		buttons[KEY_V].text = prompt
		buttons[KEY_V].add_theme_color_override("font_color",Color("fff794" if encounter.can_parry else "ffdfaa"))
	buttons[KEY_C].text = "C  Passo" if running else "C  Corri"
	buttons[KEY_SPACE].disabled = jump>0 or roll>0
	buttons[KEY_L].disabled = dash>0
	buttons[KEY_J].visible = not spirit and not archive.inside(self)
	buttons[KEY_K].visible = not spirit and not archive.inside(self)
	buttons[KEY_K].disabled = echo>0 or forms.beast()
	buttons[KEY_R].visible = not party and path.curse>0 and not spirit
	buttons[KEY_R].disabled = forms.left<=0 and forms.charge<3
	buttons[KEY_R].text = forms.caption()
	buttons[KEY_5].visible = not party and not spirit and not archive.inside(self)
	buttons[KEY_O].visible = not party
	buttons[KEY_J].disabled = strike>(0. if party else BUFFER)
	if not party:
		buttons[KEY_K].text = "K Eco +12" if resonance>0 else "K   Eco"
		if resonance>0:
			status.text += "   •   Sigillo %.1f s"%resonance
		buttons[KEY_J].text = "J   Colpo" if chain_left<=0 or combo==0 else "J   %d / 3"%combo

		if riposte>0:
			buttons[KEY_J].text = "J Risposta"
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
	if party and not panel and repeat_timer<=0 and strike<=0 and held_keys.values().has(KEY_J):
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
	if panel:
		return
	var roll_step := Motion.roll_speed(roll,dt)
	for key in ["echo","strike","dash","guard","rush","jump","roll","riposte","resonance","message_time","chain_left"]:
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
	if roll_step<=0.:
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
	var sprint := (running or Input.is_key_pressed(KEY_SHIFT)) and not backward
	pace = move_toward(pace,1. if sprint and dir.length()>.05 else 0.,dt*5.)
	var speed := lerpf(8.1,10.6,pace) if forms.beast() else 5.4*lerpf(1.,Motion.RUN,pace)
	var velocity := facing*roll_step if roll_step>0. else dir*speed*(Motion.BACKPEDAL if backward else 1.)
	var previous := hero.position
	if archive.inside(self):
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
		if not spirit and not descent.level and roll_step<=0. and jump<=0 and not step.is_zero_approx():
			step = melee_step(previous,step)
		hero.position = land.walkable(previous,previous+step)
	salt.tick(self,dt,previous)
	land.road.tick(self,dt)
	brina.tick(self,dt)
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
	var previous_phase: float = hero.phase
	hero.threatened = encounter.visible and not spirit
	hero.look.course = (dir if roll_step<=0. else Vector3.ZERO).rotated(Vector3.UP,-hero.rotation.y)
	hero.pose(dt,previous.distance_to(hero.position),strike,echo,rush,jump,roll,pace)
	if cloister.inside(self) and jump<=0:
		cloister.footfall(hero,previous_phase,rush>0)
	if not spirit:
		impact.advance(self,dt)
		battle_bar.tick(dt)
		land.debris.tick(self,dt)
		loot.tick(self,dt)
		# Start the next swing after resolving the previous frame's contacts.
		if strike<=.00001 and roll<=0. and (queued_hit or key_attack or held_keys.values().has(KEY_J)):
			strike = 0.
			attack(false)
		forms.tick(dt,velocity,self)
		enemies(dt)
		village.tick(self,dt)
	var fighting: bool = encounter.visible and preload("res://combat_guide.gd").focus(self)!=null
	combat_zoom = move_toward(maxf(zoom,combat_zoom),9.2 if fighting and is_inf(look_pitch) and zoom<9.2 else zoom,dt*7)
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
	if spirit:
		return cloister.target(self)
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
	if stage==1:
		var target := Vector3.ZERO
		var distance := INF
		for enemy in foes.values():
			var d := hero.position.distance_to(enemy.actor.position)
			if d<distance:
				distance = d
				target = enemy.actor.position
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
	if satchel.destination>=0 and satchel.can_guide(self):
		return satchel.waypoint(self)
	if descent.level:
		return waypoint()
	if archive.inside(self):
		return archive.target()
	if seeking and Relics.available(self,seeking):
		return Relics.goal(self) if spirit else route_over_land(Relics.goal(self))
	if spirit and path.verses==4:
		return hero.position
	var target := waypoint()
	if party:
		target = quest.destination if party.players.has(party.slot) else Party.POINTS[party.rally]
		if hero.position.z< -70 or quest.ready_here:
			return target
	return route_over_land(target)

func route_over_land(target: Vector3,allow_ridge:=true) -> Vector3:
	var here := hero.position
	if here.x>13:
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
		label.text = "Viandante %d    •    %s    •    %s"%[seat,Path.CLASSES[p.job] if p.job>=0 else "Senza classe","Pronto" if p.ready else "In attesa"]
		list.add_child(label)
	list.add_child(button("Cambia disponibilità",func():
		party.command.rpc_id(1,KEY_G)
		close()))
	if party.leader==party.slot:
		list.add_child(button("F    Cambia raduno    •    "+Party.PLACES[party.rally],func():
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
					list.add_child(button("Trasferisci guida al Viandante %d"%other,send_guild.bind("promote",other)))
				elif guilds.membership(other)<0:
					list.add_child(button("Invita Viandante %d"%other,send_guild.bind("invite",other)))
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
	if get_tree().reload_current_scene()!=OK:
		get_tree().remove_meta("pending_party")
		close()
		say("Impossibile aprire la compagnia")

func return_to_campaign():
	if party and party.joined_from_menu:
		party.leave()
		get_tree().reload_current_scene()
