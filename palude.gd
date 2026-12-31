extends "res://reame.gd"

# The Bassa dei Lumi, where the river leaves the lake. The village asked the
# fog to take a memory away, and the fog keeps it. Three lights, in any order:
# the true will-o'-wisp among the false ones, a flame to carry from brazier to
# brazier, a ring of mushrooms that change three at a time. Then the Smemora,
# who puts the lanterns out, and three endings. The black boat goes there.
const Texts = preload("res://palude_testi.gd")
const Land = preload("res://palude_terra.gd")
const Stand = preload("res://palude_scena.gd")
const Foe = preload("res://palude_foe.gd")
const LAND := Vector3(Land.PIER.x-1.,.32,Land.PIER.y-3900.)
enum {WISP,FLAME,RING}
# How long a flame lives in the hand, how soon the drowned are pulled up.
const BURN := 15.
const HAUL := 6.
const PULLS := 2
const GLOW := 6.2
# The lights that lead: how far, which one is true.
var stretch := 0
var true_one := 0
var seats := []
# The flame in the hand, and how many braziers burn.
var torch := 0.
var burning := 0
var health := 0
var hand: Node3D
# The five of the ring, one bit each.
var alight := 0
# Who fell with the other still standing: key, sort, place, seconds.
var sunk := []
var told := false
# The last fight: lanterns, one bit each, and seconds to the next breath.
var lamps := 15
var breath := 0.
var drain := 0.

func _init():
	T = Texts
	index = 2
	id = "palude"
	zone = "palude"
	first = 9650
	C = Ground.MIDDLES[2]
	landing = LAND
	inward = [Vector3(-168,0,115.2),Vector3(-178,0,116),Vector3(-190,0,121),Vector3(-203,0,130),Vector3(-216,0,142)]
	sites = [Land.WISPS[0],Land.FLAMES[0],Land.RING]
	arena = Land.STAGE
	camps = [
		[Vector2(-48,-20),[Foe.TIED,Foe.TIED]],
		[Vector2(18,10),[Foe.TIED,Foe.TIED,Foe.LAMPER]],
		[Vector2(116,-46),[Foe.TIED,Foe.TIED,Foe.REEDS]],
		[Vector2(-146,-34),[Foe.LAMPER,Foe.LAMPER]],
		[Vector2(150,-116),[Foe.TOLLMAN,Foe.TIED,Foe.TIED]],
		[Vector2(158,126),[Foe.BRIDE,Foe.TIED,Foe.TIED]],
		[Vector2(-34,-136),[Foe.PILOT,Foe.TIED,Foe.TIED]],
		[Vector2(34,118),[Foe.LAMPER,Foe.REEDS,Foe.LAMPER]],
		[Vector2(-82,138),[Foe.TIED,Foe.TIED]],
		[Vector2(86,26),[Foe.REEDS,Foe.TIED,Foe.TIED]],
		[Vector2(-20,-96),[Foe.TIED,Foe.TIED,Foe.LAMPER]],
	]
	empty_lists()

func make_scene():
	var s := Stand.new()
	s.T = T
	return s

func make_foe(land,key: int,sort: int,at: Vector3):
	return Foe.new(land,key,sort,at,land.terra)

func boss_sort() -> int:
	return Foe.SMEMORA

# -------------------------------------------------------------- the ropes

# Two of the drowned that come together are tied: first with second.
func add(g,key: int,sort: int,at: Vector3,awake:=false):
	var foe = super.add(g,key,sort,at,awake)
	if sort==Foe.TIED:
		for other in g.foes.values():
			if other!=foe and other.key>=first and other.key<first+BOSS and other.key/10==key/10 and other.family==Foe.TIED and other.mate<0:
				other.mate = key
				foe.mate = other.key
				break
	return foe

func fell_common(g,key: int,foe,at: Vector3) -> bool:
	if foe.family!=Foe.TIED or foe.mate<0:
		return false
	if g.foes.has(foe.mate):
		if foe.hauled<PULLS:
			sunk.append([key,at,HAUL,foe.mate,foe.hauled])
			if not told:
				told = true
				g.say("La corda si tende • Se non fai cadere anche l’altro, lo ritira su")
			return true
	else:
		# The one who fell before stays down too.
		for s in sunk.duplicate():
			if s[0]==foe.mate:
				sunk.erase(s)
				rests[s[0]] = RESTS[1]
	return false

func haul(g,dt: float):
	for s in sunk.duplicate():
		if not g.foes.has(s[3]):
			sunk.erase(s)
			rests[s[0]] = RESTS[1]
			continue
		s[2] -= dt
		if s[2]>0.:
			continue
		sunk.erase(s)
		var foe = add(g,s[0],Foe.TIED,s[1],true)
		foe.hauled = s[4]+1
		foe.mate = s[3]
		g.foes[s[3]].mate = s[0]
		g.remaining[s[0]] = foe.vital/2
		Foley.at(g.land,s[1],"gush",-3.,.7)
		g.say("Annegato alla corda • Il compagno lo ha ritirato su")

func ropes(g):
	var free: Array = scene.embers.duplicate()
	for key in g.foes:
		var foe = g.foes[key]
		if key<first or key>first+LAST or foe.family!=Foe.TIED or foe.mate<0 or not free:
			continue
		var from: Vector3 = foe.actor.position+Vector3.UP*.95
		if g.foes.has(foe.mate) and foe.mate>key:
			scene.lay(free.pop_back(),from,g.foes[foe.mate].actor.position+Vector3.UP*.95)
		for s in sunk:
			if s[3]==key and free:
				scene.lay(free.pop_back(),from,s[1]+Vector3.UP*.1)
	for node in free:
		node.hide()

func moments(g,dt: float):
	haul(g,dt)
	ropes(g)

func weather(g,_dt: float):
	if scene and scene.flies:
		scene.flies.visible = inside
		scene.flies.emitting = inside
		scene.flies.position = g.hero.position+Vector3(0,1.6,0)

# ------------------------------------------------------ the true light

func shuffle():
	var turn := randf()*TAU
	seats = range(3).map(func(k): return Land.WISPS[stretch]+Vector2.from_angle(turn+k*TAU/3.+randf_range(-.3,.3))*7.)
	true_one = randi()%3

func wisp(g) -> int:
	for k in seats.size():
		if g.near(spot(seats[k]),2.5):
			return k
	return -1

func flicker(g,dt: float):
	if seats.is_empty():
		shuffle()
	var near_: bool = from_middle(g).distance_to(Land.WISPS[stretch])<50.
	for k in 3:
		var o: Node3D = scene.wisps[k]
		o.visible = near_
		if not near_:
			continue
		var beat: float
		if k==true_one:
			# Steady as a heart.
			beat = pow(.5+.5*sin(clock*4.2),2.)
		else:
			beat = clampf(.5+.5*sin(clock*(6.3+k*1.7))*sin(clock*2.9+k*2.)+.4*sin(clock*13.+k),0.,1.)
		o.position = o.position.lerp(spot(seats[k])+Vector3(0,1.3+.15*sin(clock*1.3+k*2.),0),1.-exp(-dt*3.)) if o.position.distance_to(spot(seats[k]))<60. else spot(seats[k])
		o.scale = Vector3.ONE*(.55+.75*beat)

func follow(g,k: int):
	if k==true_one:
		stretch += 1
		Foley.play(g.land,"bell",-6.,.9+.12*stretch)
		if stretch>=Land.WISPS.size():
			stretch = 0
			nail(g,WISP)
			return
		shuffle()
		g.say("Il fuoco vero va avanti   •   %d di %d"%[stretch,Land.WISPS.size()])
		refresh(g)
		return
	Foley.play(g.land,"gush",-2.,.6)
	bruise = 0.
	hurt(g,8,spot(seats[k]),"Era un fuoco falso • Quello vero batte regolare, come un cuore")
	if not g.foes.has(first+WAVES):
		ring_of(g,2,WAVES,[Foe.TIED],Land.WISPS[stretch],7.,randf()*TAU)
	shuffle()

# ------------------------------------------------------ the flame in hand

func ember(g) -> int:
	for i in Land.FLAMES.size():
		if g.near(spot(Land.FLAMES[i]),2.9):
			return i
	return -1

func carry(g,dt: float):
	if torch<=0.:
		return
	torch -= dt
	var lost: bool = g.health<health
	health = g.health
	if not hand:
		hand = scene.orb("ffb45a",.13,3.)
	hand.visible = torch>0.
	hand.position = g.hero.position+Vector3(0,2.15,0)
	hand.scale = Vector3.ONE*(.5+.9*torch/BURN)
	if torch<=0. or lost:
		torch = 0.
		hand.hide()
		Foley.play(g.land,"cloth",-2.,.6)
		g.say("Il colpo spegne la fiamma • Riprendila dall’ultimo braciere" if lost else "La fiamma si è spenta • Riprendila dall’ultimo braciere")

func pass_on(g,i: int):
	if i==burning+1 and torch>0.:
		burning += 1
		torch = 0.
		if hand:
			hand.hide()
		Foley.play(g.land,"gush",-2.,.8)
		if burning==Land.FLAMES.size()-1:
			nail(g,FLAME)
			return
		g.say("Braciere acceso   •   %d di %d"%[burning,Land.FLAMES.size()-1])
		ring_of(g,2,WAVES+5,[Foe.LAMPER,Foe.TIED] if burning%2 else [Foe.TIED,Foe.TIED],Land.FLAMES[i].lerp(Land.FLAMES[i+1],.5),4.,burning)
		dress(g)
	else:
		torch = BURN
		health = g.health
		Foley.play(g.land,"gush",-7.,1.5)
		g.say("Hai la fiamma in mano • Portala al braciere dopo, e non farti colpire")

# ------------------------------------------------------ the five mushrooms

func scramble():
	alight = 31
	while alight==31 or alight==0:
		for k in 5:
			if randf()<.5:
				toggle(k)

func toggle(k: int):
	for d in [-1,0,1]:
		alight ^= 1<<((k+d+5)%5)

func cap(g) -> int:
	for i in 5:
		if g.near(spot(scene.cap_at(i)),2.1):
			return i
	return -1

func touch(g,i: int):
	toggle(i)
	Foley.play(g.land,"bell",-7.,.8+.12*bits(alight))
	if alight==31:
		nail(g,RING)
	else:
		g.say("%d funghi accesi su 5"%bits(alight))
		dress(g)

# ---------------------------------------------------------- the trials

func trial_verb(g) -> String:
	if step==DUEL:
		var i := lantern(g)
		return "Accendi" if i>=0 and not lamps&(1<<i) else ""
	if not nails&(1<<WISP) and scene.wisps[0].visible and wisp(g)>=0:
		return "Segui"
	if not nails&(1<<FLAME):
		var i := ember(g)
		if i>=0 and (i==burning and torch<=0. or i==burning+1 and torch>0.):
			return "Prendi" if i==burning else "Accendi"
	if not nails&(1<<RING) and cap(g)>=0:
		return "Tocca"
	return ""

func trial_act(g):
	if step==DUEL:
		var i := lantern(g)
		lamps |= 1<<i
		Foley.play(g.land,"gush",-3.,.9)
		dress(g)
	elif not nails&(1<<WISP) and scene.wisps[0].visible and wisp(g)>=0:
		follow(g,wisp(g))
	elif not nails&(1<<FLAME) and ember(g)>=0:
		pass_on(g,ember(g))
	else:
		touch(g,cap(g))

func trial_tick(g,dt: float):
	if step==TRIALS and not nails&(1<<WISP):
		flicker(g,dt)
	elif scene.wisps[0].visible:
		for o in scene.wisps:
			o.hide()
	if step==TRIALS and not nails&(1<<FLAME):
		carry(g,dt)
	if step==TRIALS and not nails&(1<<RING) and not alight:
		scramble()
		dress(g)

func trial_reset(g):
	stretch = 0
	seats = []
	torch = 0.
	burning = 0
	if hand:
		hand.hide()
	sunk.clear()
	if scene:
		for o in scene.wisps:
			o.hide()
	started(g)

func trial_dress():
	for i in scene.fires_.size():
		scene.fires_[i].visible = nails&(1<<FLAME)!=0 or i<=burning and step>=TRIALS
	for i in scene.cap_paint.size():
		var on: bool = nails&(1<<RING)!=0 or alight&(1<<i)!=0
		scene.cap_paint[i].set_shader_parameter("force",1.5 if on else .07)
		scene.cap_light[i].visible = on
	for i in 4:
		scene.lamps_[i].visible = step!=DUEL or lamps&(1<<i)!=0
	var row: Dictionary = T.AIR[ending]
	scene.water.set_shader_parameter("low",Color(row.low))
	scene.water.set_shader_parameter("high",Color(row.mid))
	scene.water.set_shader_parameter("glow",vec(row.light)*(.5 if row.get("sun",0.) else .12))
	scene.lume.set_shader_parameter("force",[1.,.6,.85,1.2][ending])

func trial_target(g,goal: Vector3) -> Vector3:
	if step==DUEL:
		if lamps!=15 and g.foes.has(first+BOSS) and dark(from_middle(g)):
			return nearest(g,range(4).map(func(i): return spot(scene.lamp_at(i))),lamps)
		return goal
	var p := from_middle(g)
	if not nails&(1<<WISP) and p.distance_to(Land.WISPS[stretch])<48. and (stretch or p.distance_to(Land.WISPS[0])<T.SITE_REACH[WISP]):
		return spot(Land.WISPS[stretch])
	if not nails&(1<<FLAME) and (torch>0. or burning):
		return spot(Land.FLAMES[burning+int(torch>0.)])
	return goal

func trial(g,q,goal: Vector3) -> String:
	if torch>0.:
		return q.step(g,"Via dei bracieri • %d s"%ceili(torch),goal,2.9,"Porta la fiamma al braciere dopo","F Accendi",[KEY_E],"La fiamma vive quindici secondi e un colpo la spegne. Schiva, non combattere.")
	if stretch and not nails&(1<<WISP) and not Combat.focus(g):
		return trial_guide(g,q,WISP,goal)
	if burning and not nails&(1<<FLAME) and not Combat.focus(g):
		return trial_guide(g,q,FLAME,goal)
	return super.trial(g,q,goal)

func trial_guide(g,q,which: int,goal: Vector3) -> String:
	match which:
		WISP:
			return q.step(g,"Fuochi fatui • %d/%d"%[stretch,Land.WISPS.size()],goal,8.5,"Raggiungi le tre luci","F Segui la luce" if wisp(g)>=0 else "Avvicinati a quella che batte regolare",[KEY_E] if wisp(g)>=0 else [],"Tre luci: una sola è vera. Quella vera pulsa sempre uguale, come un cuore. Le altre tremano a caso.")
		FLAME:
			return q.step(g,"Via dei bracieri • %d/%d"%[burning,Land.FLAMES.size()-1],goal,2.9,"Raggiungi il braciere acceso","F Prendi la fiamma",[KEY_E],"Porta la fiamma da un braciere all’altro. Se ti colpiscono si spegne, ma i bracieri accesi restano accesi.")
	return q.step(g,"Cerchio dei funghi • %d/5"%bits(alight),goal,9.,"Raggiungi il cerchio","F Tocca il fungo" if cap(g)>=0 else "Accendi tutti e cinque i funghi",[KEY_E] if cap(g)>=0 else [],"Ogni fungo che tocchi cambia anche i suoi due vicini. Falli brillare tutti insieme.")

# --------------------------------------------------------- the last fight

func lantern(g) -> int:
	for i in 4:
		if g.near(spot(scene.lamp_at(i)),2.9):
			return i
	return -1

func dark(p: Vector2) -> bool:
	return not range(4).any(func(i): return lamps&(1<<i) and p.distance_to(scene.lamp_at(i))<GLOW)

func started(g):
	lamps = 15
	breath = 7.
	drain = 0.
	if g.foes.has(first+BOSS):
		g.foes[first+BOSS].slack = 1.05
	if scene and built():
		trial_dress()

func fight(g,dt: float,foe,here: Vector2):
	var half: bool = g.remaining[first+BOSS]<=foe.vital/2
	if half and not foe.called:
		foe.called = true
		foe.slack = .96
		Foley.play(g.land,"moan",0.,.6)
		g.say("La Smemora • «Spegnetele. Spegnetele tutte.»   Ora ne soffia due per volta")
	breath -= dt
	if breath<=0.:
		breath = 8.5 if half else 10.
		var out := 0
		for k in 2 if half else 1:
			var lit_ := range(4).filter(func(i): return lamps&(1<<i))
			if lit_.is_empty():
				break
			var i: int = lit_.pick_random()
			lamps ^= 1<<i
			out += 1
			g.impact.sparks(g.land,spot(scene.lamp_at(i))+Vector3.UP*1.6,Color("a56bff"))
		if out:
			Foley.play(g.land,"cloth",0.,.5)
			g.say("La Smemora soffia • Riaccendi la lanterna" if out==1 else "La Smemora soffia • Riaccendi le lanterne")
			trial_dress()
	# Without a lantern life goes away quietly, but never all of it.
	if here.distance_to(arena)<26. and dark(here):
		drain += dt
		if drain>.55:
			drain = 0.
			g.health = maxi(1,g.health-1)
	else:
		drain = 0.
