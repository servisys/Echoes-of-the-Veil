extends RefCounted

# The slow fight: a trial of another rhythm, opened with ?prova=scontro. The
# weapon strikes the chosen enemy by itself, everything else costs energy and
# is a decision: open cracks with Colpo and burst them with Eco, keep enough to
# dodge, save the interruption for the chant that matters. While "on" is false
# nothing here is reached and the game keeps its own fight.
const Foe = preload("res://duelist.gd")
const Hud = preload("res://duel_hud.gd")
const Foley = preload("res://foley.gd")
const FIRST := 8000
const FULL := 100.
# Energy a second, in a fight and out of it, and for each blow of the weapon.
const FLOW := 8.
const EASE := 26.
const GAIN := 8.
const COST := {KEY_J:30.,KEY_K:40.,KEY_L:20.,KEY_V:0.,KEY_5:25.,KEY_6:30.,KEY_7:0.}
# Pause that every deliberate blow imposes on the next one.
const PACE := 1.4
const RHYTHM := 2.1
# A key pressed a little early waits for its moment.
const EARLY := .45
const WEIGHT := {"auto":.5,"heavy":1.1,"echo":1.}
# A blow on whoever has just been interrupted or dodged.
const ANSWER := 1.5
const CRACKS := 3
const BURST := 30
const FADE := 16.
const ECHO_REST := 10.
const DODGE_REST := 3.
const BREAK_REST := 9.
const BREAK_REACH := 8.
const CALM := 3.
const MENDING := 7.
# Place, who waits there and what the place teaches.
const PACKS := [
	[Vector3(1.5,0,-64),["svuotato"],"Uno solo • Impara il ritmo"],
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
var told := {}
var hud: Hud

# ------------------------------------------------------------- the trial

func open(g):
	on = true
	g.path.owned[0] = true
	# The weapon of the class, not one found on the way.
	g.loot.worn[0] = -1
	g.encounter.modulate.a = 0.
	# What the trial starts with is not a reward.
	g.battle_bar.last_xp = g.path.xp()
	hud = Hud.new()
	hud.setup(g)
	restart(g)
	offer.call_deferred(g,"SCONTRO DI PROVA","L’arma colpisce da sola il nemico che scegli toccandolo. Il resto lo decidi tu, e costa energia.\n\nColpo apre crepe nel nemico, fino a tre. Eco le fa esplodere.\nBarra d’oro: è un canto, premi Interrompi.\nTerra che brucia: spostati.")

# A page with the six classes, to begin or to begin again.
func offer(g,title: String,story: String):
	g.land.road.sheet(g,title,story+"\n\nScegli con chi combattere:",[])
	g.panel.name = "Duel"
	g.panel.offset_top = -240.
	g.panel.offset_bottom = 240.
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation",8)
	grid.add_theme_constant_override("v_separation",8)
	g.panel.get_child(0).add_child(grid)
	for i in 6:
		var b: Button = g.button(g.Path.CLASSES[i],choose.bind(g,i))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_color_override("font_color",Color(g.arts.CLASS[i][1][3]).lerp(Color.WHITE,.35))
		grid.add_child(b)

func choose(g,job: int):
	g.path.job = job
	g.close()
	restart(g)
	g.refresh()

func restart(g):
	for key in g.foes.keys():
		if key>=FIRST:
			g.land.road.remove(g,key)
	g.cancel_motion()
	g.impact.clear()
	g.battle_bar.clear()
	g.hero.position = HOME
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
	beaten = []
	clock = 0.
	broken = 0
	for p in PACKS.size():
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
		g.say("Vittoria • Riprendi fiato, poi prosegui sulla strada")
		return
	var time := "%d:%02d"%[int(clock)/60,int(clock)%60]
	g.get_tree().create_timer(3.).timeout.connect(func():
		if beaten.size()==PACKS.size() and not g.panel:
			offer(g,"IL GIURATO È CADUTO","Tempo in combattimento %s   •   Canti interrotti %d   •   Cadute %d\n\nÈ questo il ritmo che cercavi?"%[time,broken,falls]))

func lost(g,by: String):
	falls += 1
	restart(g)
	offer(g,"SEI CADUTO","L’ultimo colpo era di: %s.\n\nTieni sempre un po’ di energia per Schiva, e Interrompi per il canto più pericoloso."%by)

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
		g.say(PACKS[pack][2])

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
	return COST.get(key,0.)

func afford(key: int) -> bool:
	return energy>=cost(key)

# For the thumb controls: whether a press would do something.
func ready(g,key: int) -> bool:
	if not afford(key):
		return false
	match key:
		KEY_K: return g.echo_available()
		KEY_L: return g.dash<=0.
		KEY_V: return g.parry_wait<=0. and singer(g)!=null
	return true

func refuse(g,key: int) -> bool:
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
	if key==KEY_J:
		var f = g.battle_bar.current()
		if not f:
			f = g.arts.aim(g,9.)
		if not f:
			return
		if not g.near(f.actor.position,reach(g,f)):
			g.say("Troppo lontano • Avvicinati")
			return
		launch(g,"heavy",false)
	else:
		launch(g,"echo",true)
		g.echo *= ECHO_REST/4.
	pay(key)

func reach(g,f) -> float:
	return maxf(g.melee_radius(),clampf(1.38*f.actor.scale.x,1.25,1.8)+1.2)

func launch(g,what: String,special: bool):
	kind = what
	g.battle_bar.auto = false
	g.attack(special)
	g.battle_bar.auto = g.battle_bar.current()!=null
	kind = ""

# Called by world.attack once the blow has its strength.
func weigh(power: int,counter: bool) -> int:
	return int(power*WEIGHT.get(kind,1.)*(ANSWER if counter else 1.))

# Cracks opened and burst. "how" is empty for the arts of the class.
func struck(g,f,how: String,damage: int) -> int:
	if f.get("folk")==null:
		return damage
	if not f.alert:
		rouse(g,f.pack)
	if how=="auto":
		energy = minf(FULL,energy+GAIN)
	elif how=="heavy":
		f.cracks = mini(CRACKS,f.cracks+1)
		f.fading = FADE
		if f.cracks==CRACKS and once("cracks",3):
			g.say("Tre crepe aperte • Usa Eco per farle esplodere")
	elif how=="echo" and f.cracks>0:
		damage += f.cracks*BURST
		g.impact.sparks(g.land,f.actor.position+Vector3.UP*.4,Color("ffb04a"))
		g.heft.star(g.land,f.actor.position+Vector3.UP*1.2,Color("ffb04a"),1.6+.8*f.cracks)
		Foley.at(g.land,f.actor.position,"fall",1.,1.3)
		f.cracks = 0
	return damage

func once(id: String,times:=1) -> bool:
	told[id] = told.get(id,0)+1
	return told[id]<=times

# The chant that Interrompi would break: the target's first, then the nearest.
func singer(g):
	var chosen = g.battle_bar.current()
	if chosen and chosen.get("folk")!=null and chosen.singing() and g.near(chosen.actor.position,BREAK_REACH):
		return chosen
	var best = null
	var gap := BREAK_REACH
	for foe in g.foes.values():
		if foe.get("folk")!=null and foe.singing() and foe.actor.position.distance_to(g.hero.position)<=gap:
			best = foe
			gap = foe.actor.position.distance_to(g.hero.position)
	return best

func interrupt(g):
	if g.ride.busy(g) or g.parry_wait>0. or g.roll>0.:
		return
	var foe = singer(g)
	if not foe:
		g.say("Nessun canto da interrompere entro 8 metri")
		return
	foe.open_up()
	broken += 1
	g.parry_wait = BREAK_REST
	g.hero.brace = .32
	g.riposte = foe.OPEN
	g.counter_target = foe.actor.get_instance_id()
	if not g.battle_bar.current():
		g.battle_bar.selected = g.counter_target
	energy = minf(FULL,energy+15.)
	g.arts.face(g,foe)
	g.impact.sparks(g.land,foe.actor.position+Vector3.UP*.3,Color("ffe09c"))
	g.heft.star(g.land,foe.actor.position+Vector3.UP*1.5,Color("ffe09c"),2.6)
	g.heft.kick(g.camera,.4,g.facing)
	Foley.play(g.land,"parry",0.,.9)
	g.say("Canto spezzato • Colpo ora fa più male")

func mended(foe,amount: int):
	if hud:
		hud.float_text(foe.actor,"+%d"%amount,Color("8dffb0"))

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
	energy = minf(FULL,energy+dt*(FLOW if fighting else EASE))
	if early and patience>0. and gcd<=0. and g.strike<=0. and g.roll<=0.:
		press(g,early)
	elif patience<=0.:
		early = 0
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
	if (f.alert or g.battle_bar.auto) and swing<=0. and g.strike<=0. and g.roll<=0. and g.arts.leap<=0. and gcd<PACE-.55 and g.near(f.actor.position,reach(g,f)):
		swing = RHYTHM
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
