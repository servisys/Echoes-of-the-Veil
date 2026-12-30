extends RefCounted

# The first raid: the Foundry under the ash dunes and Mastro Ferrante, who cast
# the first bell out of stolen names. Four go in: the player and the three
# companions that make up the roles the class does not have. Everything here
# lives in its own hall (raid_scena.gd) and only while the company is inside.
# The save keeps the door, never the hall. Epic and legendary things fall only
# here, one for each victory.
const Scene = preload("res://raid_scena.gd")
const Foe = preload("res://raid_foe.gd")
const Mate = preload("res://raid_mate.gd")
const Foley = preload("res://foley.gd")
const Hearth = preload("res://hearth.gd")
const C := Scene.C
# The furnace mouth of the old foundry in the Dune di Cenere.
const MOUTH := Vector2(-115.65,-92.05)
const FIRST := 9800
const SCORIA := 9810
enum {OUT,READY,FIGHT,WON}
# Who comes along, by the role of the player.
const COMPANY := {"Tank":["ilde","nerio","ambra"],"Healer":["oreste","nerio","ambra"],"":["oreste","ilde","nerio"]}
# Shares of life at which he changes.
const TURNS := [.66,.33]
# The heavy blows of each phase, in their order.
const ORDER := [["martellata","colata","soffio","colata"],["crogiolo","colata","soffio","martellata","colata"],["soffio","colata","martellata","colata"]]
const BREATH := [4.8,4.4,4.2]
# Seconds between two calls of the slag, and what each piece gives him back.
const SLAG := 34.
const FEED := 800
# Seconds between two strokes of the great bell. A bell on the ground cracks
# every time, so the last phase cannot last for ever.
const TOLL := 27.
# Sparks: every how many seconds, and what they take from everybody.
const SPARKS := 5.
const HEAT := [3,4,5]
const LONG := 360.
const POOL := 1.9
const POOL_TIME := 13.
const HELP := 42
# What he can leave: thing (loot.gd) and how many times in a hundred. The
# other legendary things are kept for the raids to come.
const SPOILS := [[3,14],[4,14],[8,14],[13,14],[22,14],[26,14],[14,8],[18,8]]
const COINS := 90
const FAME := 8
const AGAIN := 2
var step := OUT
var phase := 0
var mates := []
var boss = null
var scene := Scene.new()
var standing := 15
var wins := 0
var tries := 0
var tracked := false
var trial := false
var clock := 0.
var slag := 0.
var toll := 0.
var spark := 0.
var smart := 0.
var blows := 0
var waves := 0
var pools := []
# Ilde raises the player once in each attempt. So does the hand of the player
# with whoever falls, but it needs time.
var saved := false
var hand := 0.
var tonics := 0
var least := 1.
var choice := -1
# Seconds before the page that follows a victory, zero when there is none.
var after := 0.

# ------------------------------------------------------------- conditions

func on() -> bool:
	return step!=OUT

func open(g) -> bool:
	return g.land.road.tower.ending!=0 and not g.party

func door(g) -> Vector3:
	return g.land.terra.on(MOUTH.x,MOUTH.y)

# What the save and the map keep: nobody wakes up in the hall.
func anchor(g,at: Vector3) -> Vector3:
	return door(g) if Scene.within(at) else at

func hold(before: Vector3,target: Vector3) -> Vector3:
	return Scene.hold(before,target,step==FIGHT,standing)

func store(data):
	data.set_value("raid","wins",wins)
	data.set_value("raid","tracked",tracked)

func restore(data):
	var n = data.get_value("raid","wins",0)
	wins = clampi(n,0,999) if n is int else 0
	tracked = data.get_value("raid","tracked",false)==true

func track(g):
	tracked = not tracked
	if tracked:
		g.quest.quiet(g)
		tracked = true
	g.close()
	g.save()
	g.view()

func guiding(g) -> bool:
	return on() or tracked and open(g) and not g.spirit

# ------------------------------------------------------------ in and out

func role(g) -> String:
	return g.duel.Lore.page(g).duel.role

func enter(g):
	if on() or not open(g):
		return
	if not trial and not g.satchel.safe(g):
		g.say("Prima libera la fonderia dai nemici")
		return
	g.close()
	g.cancel_motion()
	g.battle_bar.clear()
	g.impact.clear()
	g.arts.wounds.clear()
	tracked = false
	scene.build(g.land)
	# When the world goes, nobody may keep the others alive.
	scene.stage.tree_exiting.connect(func():
		mates.clear()
		slags.clear()
		boss = null)
	step = READY
	standing = 15
	g.sea.curtain(g)
	gather(g)
	Foley.play(g.land,"bell",-6.,.6)
	g.refresh()
	g.save()
	g.view()
	brief.call_deferred(g)

# The company stands in the room before the hall, whole again.
func gather(g):
	if g.duel.mate and not g.duel.mate in mates:
		g.duel.mate.leave()
	g.duel.mate = null
	for m in mates:
		m.leave()
	mates.clear()
	g.hero.position = C+Scene.START
	g.yaw = 0.
	g.hero.rotation.y = 0.
	g.facing = Vector3.FORWARD
	var list: Array = COMPANY.get(role(g),COMPANY[""])
	for i in list.size():
		var m := Mate.new(g,list[i],C+Scene.START+Vector3([-1.9,1.9,-2.8][i],0,[-1.4,-1.2,.8][i]),i)
		m.hall = self
		mates.append(m)

func leave(g):
	if not on():
		return
	g.close()
	g.cancel_motion()
	sweep(g)
	for i in range(g.loot.ground.size()-1,-1,-1):
		if Scene.within(g.loot.ground[i].at):
			g.loot.take(g,i)
	for m in mates:
		m.leave()
	mates.clear()
	g.duel.mate = null
	g.battle_bar.clear()
	scene.free_()
	step = OUT
	g.hero.position = door(g)
	g.yaw = PI+.15
	g.hero.rotation.y = g.yaw
	g.facing = Vector3.FORWARD.rotated(Vector3.UP,g.yaw)
	var a: Environment = g.land.atmosphere
	a.fog_density = g.land.HAZE
	a.fog_light_color = g.land.mist
	a.ambient_light_color = g.land.fill
	g.sea.curtain(g)
	g.refresh()
	g.save()
	g.view()

func sweep(g):
	for key in g.foes.keys():
		if key>=FIRST and key<FIRST+100:
			g.land.road.remove(g,key)
	boss = null
	slags.clear()
	for pool in pools:
		pool.node.queue_free()
	pools.clear()

func add(g,key: int,who: String,at: Vector3):
	var f := Foe.new(g.land,key,who,at,key)
	f.hall = self
	# Life is written by hand for the raid and grows with the level of the hero,
	# as do the blows of the companions (chip) and what the slag gives back.
	f.rank = g.Ranks.level(g,"raid")
	f.vital = int(f.vital*g.Ranks.hand(f.rank))
	if key!=FIRST:
		f.set_meta("raised",true)
	g.foes[key] = f
	g.remaining[key] = f.vital
	return f

# ------------------------------------------------------------- the pages

func brief(g):
	if step!=READY or not is_instance_valid(g):
		return
	var lines := []
	for m in mates:
		lines.append("%s • %s"%[m.name_,m.ROLES[m.role]])
	var mine: String = {"Tank":"Tu sei il tank: tieni Ferrante girato verso di te.","Healer":"Tu sei l’healer: le tue cure vanno a chi sta peggio."}.get(role(g),"Tu sei un attaccante: colpisci alle spalle e corri sulle scorie.")
	g.land.road.sheet(g,"LA FONDERIA","«Qui ho fuso la prima campana. Il bronzo non bastava, e ci ho messo i nomi.»\n\n%s\n%s\n\nOro: interrompi il mantice. Scorie: fermale prima che arrivino a lui. Rintocco: riparati dietro una campana."%["   •   ".join(lines),mine],
		[["Entrate",start.bind(g)],["Non ancora",g.close]])

func start(g):
	g.close()
	if step!=READY:
		return
	step = FIGHT
	phase = 0
	blows = 0
	waves = 0
	standing = 15
	saved = false
	hand = 0.
	least = 1.
	fought = 0.
	slags.clear()
	spark = SPARKS
	tonics = g.satchel.tonics
	tries += 1
	scene.mend()
	g.health = 100
	g.duel.energy = g.duel.FULL
	g.duel.tally = {}
	g.duel.falls = 0
	g.arts.second = 0.
	g.battle_bar.cooldown = 0.
	g.echo = 0.
	g.hero.position = C+Vector3(0,0,12.4)
	for i in mates.size():
		mates[i].life = mates[i].FULL
		mates[i].body.position = C+Vector3([-2.2,2.2,-4.][i],0,[11.,11.6,12.][i])
		mates[i].goal = Vector3.INF
	boss = add(g,FIRST,"ferrante",C+Vector3(0,0,-8.5))
	boss.wait = 4.
	g.battle_bar.selected = boss.actor.get_instance_id()
	g.say("Mastro Ferrante • «Altri nomi. Il crogiolo ringrazia.»")
	Foley.play(g.land,"slam",0.,.6)
	Foley.play(g.land,"bell",-2.,.45)
	g.refresh()

const LESSONS := ["Nella prima parte conta interrompere il mantice, che ferisce tutti, e lasciare il metallo fuso a terra.",
	"Quando arrivano le scorie, lascia Ferrante e abbattile: ognuna che lo raggiunge gli ridà vita. Se rovescia il crogiolo, corri verso di lui.",
	"Al rintocco corri dietro una campana, nel cerchio azzurro. Ogni rintocco ne rompe una: alla fine conta la velocità."]

func lost(g,by: String):
	var share := ceili(least*100.)
	var part := phase
	sweep(g)
	step = READY
	standing = 15
	scene.mend()
	g.impact.clear()
	g.cancel_motion()
	g.forms.reset()
	g.arts.wounds.clear()
	g.battle_bar.clear()
	g.riposte = 0.
	g.resonance = 0.
	g.combo = 0
	g.health = 100
	g.satchel.tonics = maxi(tonics,g.satchel.tonics)
	gather(g)
	g.sea.curtain(g)
	g.refresh()
	g.save()
	g.land.road.sheet(g,"IL GRUPPO È CADUTO","L’ultimo colpo: %s.   A Ferrante restava il %d%% della vita.\n%s\n\n%s"%[by,share,g.duel.report(),LESSONS[part]],[["Riprovate",start.bind(g)],["Un momento",g.close],["Lascia la Fonderia",leave.bind(g)]])

# The hero has no life left. True when somebody raises him.
func rescue(g) -> bool:
	if saved:
		return false
	for m in mates:
		if m.role==m.HEALER and m.up():
			saved = true
			g.health = 50
			g.guard = maxf(g.guard,1.5)
			g.arts.light(g.hero,Vector3.UP*2.1,Vector2(1.7,4.4),Color("ffe08a"),true,1.2)
			g.say("%s ti rialza • Non potrà farlo un’altra volta"%m.name_)
			return true
	return false

# ---------------------------------------------------------- who and where

func company() -> Array:
	return mates.filter(func(m): return m.up())

func fallen():
	for m in mates:
		if m.down():
			return m
	return null

# Null is the player.
func spot(g,who) -> Vector3:
	return g.hero.position if who==null else who.body.position

func lowest(g) -> float:
	var least_ := float(g.health)
	for m in company():
		least_ = minf(least_,m.life)
	return least_

func weakest(g):
	var found = null
	var least_ := float(g.health)
	for m in company():
		# The one who holds him comes a little before the others.
		var left: float = m.life-(8. if m.role==m.TANK else 0.)
		if left<least_:
			least_ = left
			found = m
	return found

# Whom an enemy goes for.
func prey(g,_foe):
	if role(g)=="Tank":
		return null
	for m in company():
		if m.role==m.TANK:
			return m
	return null

# Somebody at random, the player a little more often.
func lot(_g):
	var list := company()
	var n := randi()%(list.size()+2)
	return null if n>=list.size() else list[n]

# Whom a companion strikes: the slag first, if that is its duty.
func quarry(m):
	if boss==null:
		return null
	if m.role==m.STRIKER:
		var best = null
		var gap := INF
		for key in slags:
			var f = slags[key]
			var far: float = f.actor.position.distance_to(boss.actor.position)
			if far<gap:
				gap = far
				best = f
		if best:
			return best
	return boss
var slags := {}

func sheltered(point: Vector3) -> bool:
	for i in Scene.BELLS.size():
		if standing&(1<<i) and point.distance_to(Scene.refuge(i))<=Scene.COVER+.15:
			return true
	return false

func burning(point: Vector3) -> bool:
	for pool in pools:
		if point.distance_to(pool.at)<POOL:
			return true
	return false

# A mark that has been on the ground for a moment, or metal that still burns.
func danger(point: Vector3,after_: float) -> bool:
	if burning(point):
		return true
	return boss!=null and boss.wind>0. and boss.duration-boss.wind>after_ and boss.contains(point)

func unsafe(point: Vector3) -> bool:
	return burning(point) or boss!=null and boss.wind>0. and boss.contains(point)

# The bell the company hides behind: the nearest to the player.
func haven(m) -> Vector3:
	if choice<0 or not standing&(1<<choice):
		return Vector3.INF
	return Scene.refuge(choice)+Vector3([-.75,.75,0.][m.slot%3],0,[.3,-.3,.75][m.slot%3])

func pick(g):
	var gap := INF
	for i in Scene.BELLS.size():
		var far: float = g.hero.position.distance_to(Scene.refuge(i))
		if standing&(1<<i) and far<gap:
			gap = far
			choice = i

# --------------------------------------------------------------- the fight

func next(_foe) -> String:
	blows += 1
	var list: Array = ORDER[phase]
	return list[(blows-1)%list.size()]

func air(g):
	var a: Environment = g.land.atmosphere
	a.fog_density = .012
	a.fog_light_color = Color("2a1610")
	a.ambient_light_color = Color("b58a74")

func tick(g,dt: float):
	if not on():
		return
	if not Scene.within(g.hero.position):
		# Another door has taken the hero away.
		var there: Vector3 = g.hero.position
		leave(g)
		g.hero.position = there
		return
	clock += dt
	air(g)
	var ringing: bool = boss!=null and boss.ringing()
	scene.tick(clock,dt,[.25,.45,.7,1.][phase+1] if step==FIGHT else (.15 if step==WON else .25),step==FIGHT,(1.-boss.wind/boss.duration) if ringing else 0.,ringing,standing)
	for m in mates:
		m.tick(g,dt)
	g.duel.mate = weakest_mate() if g.duel.Lore.healer(g) else null
	hand = maxf(0.,hand-dt)
	if step==FIGHT:
		fight(g,dt)
	elif step==WON and after>0.:
		after -= dt
		if after<=0.:
			farewell(g)

func weakest_mate():
	var found = null
	for m in company():
		if found==null or m.life<found.life:
			found = m
	return found

func fight(g,dt: float):
	if boss==null:
		return
	var share: float = float(g.remaining[boss.key])/boss.vital
	least = minf(least,share)
	fought += dt
	if phase<2 and share<=TURNS[phase]+.0005:
		turn(g)
	if phase==1:
		slag -= dt
		if slag<=0.:
			call_slag(g)
	for f in slags.values():
		if f.home_again:
			melt(g,f)
	if phase==2:
		toll -= dt
		if toll<=0. and boss.wind<=0. and boss.swing<=0.:
			toll = TOLL
			choice = -1
			pick(g)
			boss.toll(g)
			g.say("Il rintocco sta per suonare • Dietro una campana!" if standing else "Non è rimasta nessuna campana")
			Foley.play(g.land,"bell",-2.,.4)
		if boss.ringing() and boss.wind>1.2:
			pick(g)
	spark -= dt
	if spark<=0.:
		spark = SPARKS
		# The furnace does not wait: past a point the heat grows by itself.
		var heat: int = HEAT[phase]+maxi(0,int((fought-LONG)/20.))
		for m in company():
			m.wound(g,heat)
		singe(g,heat)
	smart -= dt
	for i in range(pools.size()-1,-1,-1):
		pools[i].left -= dt
		pools[i].node.scale = Vector3.ONE*POOL*minf(1.,pools[i].left/1.5)
		if pools[i].left<=0.:
			pools[i].node.queue_free()
			pools.remove_at(i)
	if smart<=0.:
		smart = .5
		if burning(g.hero.position) and g.jump<=0.:
			singe(g,5)
			g.skin.wound = maxf(g.skin.wound,.4)
		for m in company():
			if burning(m.body.position):
				m.wound(g,5)

# Heat takes life from the player too, but never the last of it.
func singe(g,amount: int):
	if g.guard<=0.:
		var held := mini(amount,int(g.duel.shell))
		g.duel.shell -= held
		g.health = maxi(mini(g.health,1),g.health-amount+held)

func turn(g):
	phase += 1
	blows = 0
	boss.stagger()
	boss.wind = 0.
	boss.warning.hide()
	boss.actor.look.casting = -1.
	boss.wait = 3.
	boss.plan = boss.plan.duplicate()
	boss.plan[6] = BREATH[phase]
	boss.hurried = phase==2
	g.impact.play(g.land,3)
	g.heft.kick(g.camera,.8,Vector3.FORWARD)
	g.heft.release(g.land,boss.actor.position,Color("ff8a3a"),2.6)
	if phase==1:
		slag = 1.5
		Foley.play(g.land,"roar",0.,.75)
		g.say("Ferrante • «Le scorie tornano sempre al fuoco.»")
	else:
		toll = 4.
		slag = INF
		Foley.play(g.land,"bell",2.,.35)
		g.say("Ferrante • «Allora la suono io.»")

func call_slag(g):
	slag = SLAG
	waves += 1
	for i in 2:
		var key: int = SCORIA+(waves%10)*2+i
		if g.foes.has(key):
			continue
		var f = add(g,key,"scoria",C+Scene.DOORS[i])
		slags[key] = f
		g.impact.sparks(g.land,f.actor.position+Vector3.UP,Color("ff8a3a"))
	Foley.play(g.land,"growl",-2.,.7)
	g.say("Scorie dalle due bocche • Fermale prima che lo raggiungano")

# A piece of slag has reached him.
func melt(g,f):
	if not g.foes.has(f.key) or boss==null:
		return
	slags.erase(f.key)
	g.land.road.remove(g,f.key)
	var food := int(FEED*g.Ranks.hand(boss.rank))
	g.remaining[boss.key] = mini(int(boss.vital*TURNS[phase-1]) if phase else boss.vital,g.remaining[boss.key]+food)
	g.duel.mended(boss,food)
	g.impact.sparks(g.land,boss.actor.position+Vector3.UP*2.,Color("ffb45e"))
	g.say("Una scoria è tornata nel metallo • Ferrante recupera vita")

func spill(g,at: Vector3):
	var node := Hearth.coals(g.land,at+Vector3.UP*.07,POOL,Hearth.WARM)
	pools.append({"at":Vector3(at.x,0,at.z),"left":POOL_TIME,"node":node})

func rung(g):
	g.impact.play(g.land,3)
	Foley.play(g.land,"bell",5.,.32)
	g.heft.kick(g.camera,1.,Vector3.FORWARD)
	g.heft.release(g.land,C+Vector3.UP*.2,Color("ffd07a"),4.)

# The bell that covered most of them does not survive.
func crack(g):
	var worst := choice
	var most := 0
	for i in Scene.BELLS.size():
		if not standing&(1<<i):
			continue
		var n := int(g.hero.position.distance_to(Scene.refuge(i))<=Scene.COVER+.15)*2
		for m in company():
			n += int(m.body.position.distance_to(Scene.refuge(i))<=Scene.COVER+.15)
		if n>most:
			most = n
			worst = i
	if worst>=0 and standing&(1<<worst):
		standing &= ~(1<<worst)
		scene.shatter(g,worst)
		var left := bits()
		g.say("La campana si spezza • Ne %s"%("resta una" if left==1 else "restano %d"%left) if left else "L’ultima campana si spezza • Finitelo adesso")

func bits() -> int:
	return range(4).filter(func(i): return bool(standing&(1<<i))).size()

# An attacker breaks the chant that the player has let go, once in a while.
func cut(g,f):
	for m in mates:
		if m.role==m.STRIKER and m.up() and m.cut_rest<=0.:
			m.cut_rest = m.BREAK_REST
			m.cast(g,f.actor.position+Vector3.UP*2.4,.7)
			f.open_up()
			Foley.at(g.land,f.actor.position,"parry",-2.,1.1)
			g.say("%s spezza il canto • Il prossimo tocca a te"%m.name_)
			return

# What a wound of the hero, or of a companion, really takes. He does not fall
# from one phase into the next but one.
func struck(g,f,amount: int) -> int:
	if f!=boss or phase>1:
		return amount
	return clampi(amount,0,maxi(0,g.remaining[f.key]-int(f.vital*TURNS[phase])))

func chip(g,f,amount: int):
	if not g.foes.has(f.key):
		return
	amount = struck(g,f,int(amount*g.Ranks.hand(f.rank)))
	if g.remaining[f.key]<=amount:
		# Whoever falls does it the usual way.
		g.arts.hit(g,f.key,amount+9999)
		return
	g.remaining[f.key] -= amount
	f.actor.recoil = maxf(f.actor.recoil,.12)

# Called once for whoever falls in here.
func fell(g,key: int,f):
	slags.erase(key)
	if key!=FIRST:
		return
	var at: Vector3 = f.actor.position
	boss = null
	sweep(g)
	slags.clear()
	step = WON
	wins += 1
	after = 4.5
	for m in mates:
		if m.down():
			m.rise(g,60.)
	g.path.renown += FAME if wins==1 else AGAIN
	g.health = 100
	g.say("Mastro Ferrante • «Il mio nome non c’era.» • Fama +%d"%(FAME if wins==1 else AGAIN))
	Foley.play(g.land,"bell",3.,.8)
	spoils(g,at)

# One thing, always of the raid, and some coins.
static func prize() -> int:
	var roll := randi()%100
	for row in SPOILS:
		roll -= row[1]
		if roll<0:
			return row[0]
	return SPOILS[0][0]

func spoils(g,at: Vector3):
	var mid := C+(at-C).slide(Vector3.UP).limit_length(9.)
	var side := Vector3(1.6,0,1.2)
	g.loot.lay(g,{"id":-1,"coins":COINS,"at":mid-side,"level":0},at)
	g.loot.lay(g,{"id":prize(),"coins":0,"at":mid+side,"level":0},at)

func farewell(g):
	if g.panel or step!=WON:
		return
	var time := "%d:%02d"%[int(fought)/60,int(fought)%60]
	g.land.road.sheet(g,"LA FONDERIA TACE",("Il fuoco si abbassa da solo, come se avesse aspettato il permesso.\n\nSul bordo del crogiolo ci sono incisi centinaia di nomi. In fondo, storto, appena graffiato, ce n’è uno senza bronzo: Ferrante.\n\n" if wins==1 else "")+"Tempo %s   •   Vittorie %d\n%s"%[time,wins,g.duel.report()],[["Resta qui",g.close],["Torna alle dune",leave.bind(g)]])
var fought := 0.

# ------------------------------------------------------- talking and guide

func by_side(g):
	for m in mates:
		if m.down() and g.near(m.body.position,2.6):
			return m
	return null

func verb(g) -> String:
	if not on():
		return "Entra" if open(g) and not g.spirit and not g.descent.level and g.near(door(g),2.6) else ""
	if step==FIGHT:
		return "Rialza" if hand<=0. and by_side(g) else ""
	if g.near(C+Scene.ENTRY,2.4) or step==WON and g.near(C+Vector3(0,0,17.),3.):
		return "Esci"
	if step==READY and g.hero.position.z-C.z<22.8:
		return "Comincia"
	return ""

func interact(g,alt: bool) -> bool:
	if alt or verb(g)=="":
		return on()
	match verb(g):
		"Entra": enter(g)
		"Esci": leave(g)
		"Comincia": brief(g)
		"Rialza":
			var m = by_side(g)
			hand = HELP
			m.rise(g,40.)
			g.say("%s è di nuovo in piedi"%m.name_)
	return true

# What everybody has to do now, before any ability. Empty when nothing.
func order(g) -> String:
	if step!=FIGHT or boss==null:
		return ""
	if boss.ringing() and standing and not sheltered(g.hero.position):
		return "Riparati dietro una campana, nella luce"
	if boss.ringing() and standing:
		return "Resta qui finché non suona"
	if burning(g.hero.position):
		return "Via dal metallo fuso"
	return ""

func target(g) -> Vector3:
	if not on():
		return door(g)
	match step:
		READY: return C+Vector3(0,0,20.6)
		WON:
			for item in g.loot.ground:
				if Scene.within(item.at):
					return item.at
			return C+Scene.ENTRY
	if boss and boss.ringing() and choice>=0:
		return Scene.refuge(choice)
	for key in slags:
		return slags[key].actor.position
	return boss.actor.position if boss else C

func guide(g,q) -> String:
	if not on():
		return q.step(g,"Raid • La Fonderia",door(g),2.6,"Raggiungi la bocca del forno nelle Dune di Cenere","F Entra nella Fonderia",[KEY_E],"Vai con tre compagni guidati dal gioco: tank, healer e attaccanti, secondo la tua classe. Qui cadono oggetti epici e leggendari.")
	if step==READY:
		return q.step(g,"Raid • La Fonderia",target(g),2.4,"Raggiungi la grata quando sei pronto","F Comincia",[KEY_E],"Prepara equipaggiamento e tonici. La scala in fondo riporta alle dune.")
	if step==WON:
		return q.step(g,"Raid • La Fonderia",target(g),2.3,"Raccogli il bottino" if target(g)!=C+Scene.ENTRY else "Torna alla scala","F Esci",[KEY_E],"Puoi tornare quando vuoi: ogni vittoria lascia un oggetto.")
	var title: String = "Fase %d di 3 • "%(phase+1)+["La forgia","Le scorie","Il rintocco"][phase]
	var tip: String = order(g)
	if not tip:
		if slags:
			tip = "Abbatti le scorie prima che lo raggiungano"
		else:
			tip = ["Interrompi il mantice, lascia la terra che brucia","Tieni la vita alta: le scorie torneranno","Campane intere: %d"%bits()][phase]
	return q.step(g,title,target(g),60. if not (boss and boss.ringing()) else Scene.COVER,tip,tip,[],LESSONS[phase])

func journal() -> String:
	return "Vittorie %d. Ogni vittoria lascia un oggetto epico o leggendario."%wins if wins else "Mastro Ferrante, il Fonditore. Un gruppo di quattro: tu e tre compagni."

# ------------------------------------------------------------- the trial

# ?prova=raid: the hall at once, with a grown character of the role one wants.
func audition(g):
	if on():
		return
	g.land.road.sheet(g,"PRIMO RAID","Una prova: il tuo salvataggio non cambia.\n\nChe ruolo vuoi avere nel gruppo? I tre compagni prenderanno gli altri.",[
		["Tank\nGuerriero",cast.bind(g,"guerriero")],["Healer\nChierico",cast.bind(g,"chierico")],["Attaccante da vicino\nLadro",cast.bind(g,"ladro")],["Attaccante da lontano\nMago",cast.bind(g,"mago")]])

func cast(g,id: String):
	g.path.choose(id)
	g.path.follow(g.path.page().specs.keys()[0])
	g.craft.sync(g)
	g.close()
	g.refresh()
	enter(g)
