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
const FIRST := 8000
const FULL := 100.
# Energy a second, in a fight and out of it, and for each blow of the weapon.
const EASE := 26.
const GAIN := 8.
# Blows and arts have the prices of the class, in duel_lore.gd.
const COST := {KEY_J:0.,KEY_K:0.,KEY_L:20.,KEY_V:0.,KEY_5:0.,KEY_6:0.,KEY_7:0.}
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
const DODGE_REST := 3.
const BREAK_REST := 9.
const BREAK_REACH := 8.
const CALM := 3.
const MENDING := 7.
# Place, who waits there and what the place teaches.
const PACKS := [
	[Vector3(1.5,0,-64),["svuotato"],"Tre volte %s, poi %s"],
	[Vector3(-2,0,-84),["svuotato","prefica"],"La Prefica guarisce il compagno • Chi colpisci per primo?"],
	[Vector3(2,0,-106),["becchino"],"Il Becchino • Conserva Interrompi per il Nome sepolto"],
	[Vector3(0,0,-132),["giurato"],"Il Giurato • Sotto metà vita giura di nuovo: spezza quel canto"]]
const HOME := Vector3(0,0,-52)
var on := false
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
# The squire of the healer.
var mate: Mate
# The weapon asked for by hand, and something to break within its reach.
var wanted := 0.
var near_ := false
var told := {}
var hud: Hud

# ------------------------------------------------------------- the trial

func open(g):
	on = true
	g.path.owned[0] = true
	# No horse in a fight.
	g.ride.told = true
	# The weapon of the class, not one found on the way.
	g.loot.worn[0] = -1
	g.encounter.modulate.a = 0.
	# What the trial starts with is not a reward.
	g.battle_bar.last_xp = g.path.xp()
	hud = Hud.new()
	hud.setup(g)
	restart(g)

# Once the opening curtain is gone, which closes every page behind it.
func welcome(g):
	offer(g,"SCONTRO DI PROVA","Tocca un nemico: l’arma lo colpisce da sola. Le abilità le scegli tu, e ognuna ha il suo momento.\n\nArma colpisce da vicino e rompe casse e giare. Con chi vuoi combattere?")

# A page with the six classes, to begin or to begin again.
func offer(g,title: String,story: String):
	var rows := []
	for i in 6:
		rows.append([g.Path.CLASSES[i]+"\n"+Lore.ROLES[i][0],choose.bind(g,i)])
	g.land.road.sheet(g,title,story,rows)
	# Three in a row: the words need the height.
	var grid: GridContainer = g.panel.find_children("*","GridContainer",true,false)[0]
	grid.columns = 3

func choose(g,job: int):
	g.path.job = job
	g.close()
	tally = {}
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

func role(g) -> Array:
	return Lore.role(g)

func far(g) -> bool:
	return role(g)[1]

# How near an enemy has to be for the second blow, and for Interrompi.
func burst_reach(g) -> float:
	return role(g)[2] if far(g) else g.echo_radius()

func reach_far(g) -> float:
	return role(g)[2]

func voice(g) -> float:
	return role(g)[2] if far(g) else BREAK_REACH

func known(g,key: int) -> bool:
	return seen.has(label(g,key)) if COST.has(key) or key==KEY_H else true

# What comes into play with the pack that waits.
func lesson(g):
	var fresh := []
	for step in mini(beaten.size()+1,PACKS.size()):
		for key in Lore.steps(g)[step]:
			if not known(g,key):
				fresh.append(key)
				seen[label(g,key)] = true
	if not fresh.is_empty():
		hud.teach(Lore.heading(g,mini(beaten.size(),PACKS.size()-1)),fresh,"%s • %s\n%s"%[g.Path.CLASSES[g.path.job],role(g)[0],role(g)[6]] if KEY_J in fresh else "")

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
		KEY_K: g.say("%s con %d crepe su 3 • Prima aprile con %s"%[label(g,KEY_K),f.cracks if f and f.get("folk")!=null else 0,label(g,KEY_J)])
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
	for key in g.foes.keys():
		if key>=FIRST:
			g.land.road.remove(g,key)
	g.cancel_motion()
	g.impact.clear()
	g.battle_bar.clear()
	g.hero.position = HOME if done==0 else Vector3(0,0,PACKS[done][0].z+13.)
	if mate:
		mate.leave()
	mate = Mate.new(g) if g.path.job==4 else null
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
	for key in [KEY_J,KEY_K,KEY_5,KEY_6,KEY_7]:
		prices[key] = Lore.price(g,key)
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
		if g.battle_bar.valid(foe) and foe.alert and gap<best:
			best = gap
			g.battle_bar.selected = foe.actor.get_instance_id()

# One heavy blow at a time, except for the mourner: she is the choice to make.
func turn(g,who) -> bool:
	for foe in g.foes.values():
		if foe!=who and foe.wind>0. and foe.get("folk")!="prefica" and who.folk!="prefica":
			return false
	return true

func target(g) -> Vector3:
	for p in PACKS.size():
		if p not in beaten:
			return PACKS[p][0]
	return PACKS[-1][0]

func guide(g,q) -> String:
	var chapter := "Scontro di prova • %d di %d"%[mini(beaten.size()+1,PACKS.size()),PACKS.size()]
	var tip := "Tocca un nemico per cambiare bersaglio" if fighting else "Raggiungi il prossimo nemico"
	return q.step(g,chapter,target(g),60. if fighting else 0.,tip,tip,[],"Un ritmo diverso: meno colpi, più decisioni. Il tuo salvataggio non cambia.")

# -------------------------------------------------------------- the hero

func cost(key: int) -> float:
	return prices.get(key,COST.get(key,0.))

func afford(key: int) -> bool:
	return energy>=cost(key)

# For the thumb controls: whether a press would do something.
func ready(g,key: int) -> bool:
	if not afford(key) or not known(g,key):
		return false
	match key:
		KEY_K: return g.echo_available()
		KEY_L: return g.dash<=0.
		KEY_V: return g.parry_wait<=0. and singer(g)!=null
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
			if f and f.get("folk")!=null:
				g.heal(8*f.cracks)

func crack(_g,f,count:=1):
	if f and f.get("folk")!=null:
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
	if key==KEY_K and not g.echo_available() or refuse(g,key):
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
	var time: float = Lore.main_(g,key)[4]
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
			if foe.get("folk")!=null and foe.actor.position.distance_to(g.hero.position)<=minf(close,touch(g,foe)):
				close = foe.actor.position.distance_to(g.hero.position)
				g.battle_bar.selected = foe.actor.get_instance_id()
	if armed(g):
		wanted = RHYTHM
		g.battle_bar.auto = true
		return
	var prop := wreck(g,2.6)
	if not prop.is_empty():
		var way: Vector3 = (prop.at-g.hero.position).slide(Vector3.UP)
		if way.length()>.05:
			g.align = false
			g.facing = way.normalized()
			g.hero.look_at(g.hero.position+g.facing)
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

# The blow leaves: with the weapon from near, through the air from afar.
func release(g,key: int,apt: String):
	var what := "heavy" if key==KEY_J else "echo"
	if far(g):
		shoot(g,g.battle_bar.current(),what)
	else:
		launch(g,what,key==KEY_K)
	if key==KEY_K:
		g.echo = ECHO_REST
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
		power = int(power*(1.25 if main[4]>0. else 1.))
	if counter:
		power += 14
		g.riposte = 0.
	kind = what
	power = weigh(g,power,counter)
	kind = ""
	var from: Vector3 = g.hero.position+Vector3.UP*1.5+g.facing*.7
	var gap: float = from.distance_to(f.actor.position)
	var wisp: Node3D = g.arts.wisp(g,from,Color(main[2]),{"auto":.45,"heavy":.8,"echo":1.3}[what])
	shots.append({"node":wisp,"from":from,"key":f.key,"left":gap/26.,"time":gap/26.,"what":what,"power":power,"counter":counter})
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
		if shot.what=="echo" and g.path.job==1:
			for key in g.arts.around(g,f.actor.position,5.):
				if key!=shot.key:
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
	g.resolve_contact({"echo":shot.what=="echo","charged":true,"payload":{"ring":-1,"charm":0,"counter":shot.counter,"counter_bonus":0,"power":shot.power,"vampire":false,"curse":0,
		"job":g.path.job,"pair":-1,"root":false,"secret":false,"hybrid":false,"charged":false,"finisher":shot.what=="heavy","duel":shot.what}},key,f.actor.position.distance_to(g.hero.position))
	look.pause = held

# What the shield and the role leave of a wound.
func soak(g,f,damage: int) -> int:
	damage = maxi(1,int(damage*role(g)[4]))
	if g.path.job==0:
		energy = minf(FULL,energy+(4. if f.get("light")==true else 10.))
	var held := mini(damage,int(shell))
	shell -= held
	return damage-held

func cover(amount: float):
	shell = minf(45.,shell+amount)
	lasting = 10.

func reach(g,f) -> float:
	if far(g):
		return role(g)[2]
	return touch(g,f)

func launch(g,what: String,special: bool):
	kind = what
	g.battle_bar.auto = false
	g.attack(special)
	g.battle_bar.auto = g.battle_bar.current()!=null
	kind = ""

# Called by world.attack once the blow has its strength.
func weigh(g,power: int,counter: bool) -> int:
	return int(power*role(g)[3]*WEIGHT.get(kind,1.)*(ANSWER if counter else 1.))

# Cracks opened and burst. "how" is empty for the arts of the class.
func struck(g,f,how: String,damage: int) -> int:
	if f.get("folk")==null:
		return damage
	if not f.alert:
		rouse(g,f.pack)
	if f.root>.15 and how!="auto":
		damage = int(damage*STILL)
	match how:
		"auto":
			energy = minf(FULL,energy+GAIN)
		"heavy":
			if f.cracks==CRACKS and f.root<=.15:
				damage = int(damage*WASTE)
			crack(g,f,2 if ambush or g.path.job==2 and f.root>.15 else 1)
			ambush = false
			match g.path.job:
				3:
					if f.actor.position.distance_to(g.hero.position)>7.:
						damage = int(damage*1.2)
				4: mate.heal(g,3.)
				5:
					# One rot at a time: the new one takes the place of the old.
					g.arts.wounds = g.arts.wounds.filter(func(w): return w.key!=f.key or not w.has("rot"))
					g.arts.bleed(f.key,damage*.22,4,1.5,Color("cf92ff"))
					g.arts.wounds.back().rot = true
		"echo":
			if f.cracks==0:
				return maxi(1,int(damage*HOLLOW))
			var burst: float = BURST[f.cracks]*(STILL if f.root>.15 else 1.)
			match g.path.job:
				0: cover(6.*f.cracks)
				2:
					if float(g.remaining[f.key])/f.vital<.33:
						burst *= 1.6
				3: energy = minf(FULL,energy+8.*f.cracks)
				4:
					g.heal(7*f.cracks)
					mate.heal(g,7.*f.cracks)
				5: g.heal(4*f.cracks)
			damage += int(burst)
			g.impact.sparks(g.land,f.actor.position+Vector3.UP*.4,Color("ffb04a"))
			g.heft.star(g.land,f.actor.position+Vector3.UP*1.2,Color("ffb04a"),1.6+.8*f.cracks)
			if f.cracks==CRACKS:
				g.heft.kick(g.camera,.7,g.facing)
			Foley.at(g.land,f.actor.position,"deep",0.,.9)
			f.cracks = 0
	return damage

# The chant that Interrompi would break: the target's first, then the nearest.
func singer(g):
	var chosen = g.battle_bar.current()
	if chosen and chosen.get("folk")!=null and chosen.singing() and g.near(chosen.actor.position,voice(g)):
		return chosen
	var best = null
	var gap := voice(g)
	for foe in g.foes.values():
		if foe.get("folk")!=null and foe.singing() and foe.actor.position.distance_to(g.hero.position)<=gap:
			best = foe
			gap = foe.actor.position.distance_to(g.hero.position)
	return best

func interrupt(g):
	if g.ride.busy(g) or not known(g,KEY_V) or g.parry_wait>0. or g.roll>0.:
		return
	var foe = singer(g)
	if not foe:
		g.say("Nessun canto da interrompere entro %d metri"%int(voice(g)))
		return
	judge(g,KEY_V,"canto")
	foe.open_up()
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

func mended(foe,amount: int):
	if hud:
		hud.float_text(foe.actor,"+%d"%amount,Color("8dffb0"))

# Whom an enemy goes for.
func prey(g) -> Vector3:
	return mate.body.position if mate and mate.up() else g.hero.position

func guarded() -> bool:
	return mate!=null and mate.up()

# Grazia goes to whoever is worse off. False when nobody needs it.
func grace(g) -> bool:
	if guarded() and mate.life<Mate.FULL and mate.life<=g.health:
		mate.heal(g,35.)
		g.arts.light(mate.body,Vector3.UP*2.1,Vector2(1.7,4.4),Color("ffe08a"),true,1.1)
		return true
	if g.health>=100:
		g.say("Nessuno è ferito")
		return false
	g.heal(35)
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
	wanted = maxf(0.,wanted-dt)
	near_ = not fighting and not wreck(g,2.6).is_empty()
	if lasting<=0.:
		shell = 0.
	cast(g,dt)
	fly(g,dt)
	if mate:
		mate.tick(g,dt)
	if due>0. and not fighting:
		due -= dt
		if due<=0.:
			lesson(g)
	fighting = false
	for foe in g.foes.values():
		fighting = fighting or foe.alert and foe.key>=FIRST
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
	energy = minf(FULL,energy+dt*(role(g)[5] if fighting else EASE))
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
	if f.alert and idle and g.roll<=0. and g.strike<=0.:
		var way: Vector3 = (f.actor.position-g.hero.position).slide(Vector3.UP)
		if way.length()>.2:
			g.align = false
			g.facing = way.normalized()
			g.hero.rotation.y = rotate_toward(g.hero.rotation.y,atan2(-way.x,-way.z),dt*8.)
	if f.alert:
		follow(g,f,dt)
	if wanted>0. and not armed(g):
		wanted = 0.
	if (f.alert or g.battle_bar.auto) and swing<=0. and g.strike<=0. and g.roll<=0. and g.arts.leap<=0. and gcd<PACE-.55 and casting.is_empty() and g.near(f.actor.position,reach(g,f)):
		swing = RHYTHM
		# From near the staff strikes like any weapon.
		if far(g) and not armed(g):
			shoot(g,f,"auto")
		else:
			launch(g,"auto",false)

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
