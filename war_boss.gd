extends "res://husk.gd"

# Il Custode della Frattura, the first tactical boss. Three phases, and none is
# won by running:
#  1  a grave blow on whoever keeps him (a defence, or a companion who takes
#     it) and a spell that has to be broken;
#  2  two servants: one shields him, the other mends him. Which first?
#  3  the Frattura opens on the hero and grows until it is closed in the
#     light that he leaves on the ground, and his blows come closer.
const Rules = preload("res://war_rules.gd")
const Tactics = preload("res://tactics.gd")
const Passage = preload("res://passage.gd")
const PHASES := [.66,.3]
const RIFT := 12.
var boss := true
var phase := 1
var step := 0
var lights := []
var servants := []
var fury := 0.

func _init(land,id: int,place: Vector3):
	super(land,id,HERALD,place,3)
	title = "Custode della Frattura"
	vital = 3300
	harm = 15
	enlisted = true
	actor.scale *= 1.12

func war_book(g) -> String:
	step += 1
	if phase==1:
		match step%3:
			1: return "colpo"
			2: return own(g,["Voce della Frattura",2.6,true,1.8,0.,"Interrompi: fa molto male",1],"canto")
			0: return own(g,["Schianto del Custode",2.8,false,2.3,6.,"Usa una difesa adesso",1],"schianto")
	elif phase==2:
		return "colpo" if step%2 else own(g,["Lamento della Frattura",3.,true,1.3,0.,"Interrompi, se puoi",0],"canto")
	else:
		match step%4:
			1: return own(g,["Apre la Frattura",2.4,false,.2,0.,"Poi entra nella luce",1],"frattura")
			2: return "colpo"
			3: return own(g,["Voce della Frattura",2.3,true,2.,0.,"Interrompi: fa molto male",1],"canto")
			0: return own(g,["Schianto del Custode",2.5,false,2.5,6.,"Usa una difesa adesso",1],"schianto")
	return "colpo"

# A spell with numbers of its own: war_rules.gd plays it as the one called id.
func own(g,plan: Array,id: String) -> String:
	Rules.begin(g,self,id,plan)
	return ""

func tick(g,dt: float) -> bool:
	if not alert:
		if phase>1 or not servants.is_empty():
			reset(g)
	elif phase<3 and float(g.remaining[key])/vital<=PHASES[phase-1]:
		turn_page(g)
	servants = servants.filter(func(f): return g.foes.has(f.key))
	if phase==2:
		if servants.any(func(f): return f.duty==Tactics.BRUTE):
			held.difeso = [.5,.75,.5]
		elif servants.is_empty() and float(g.remaining[key])/vital>PHASES[1]:
			pass
	shine(g,dt)
	var was := weave
	var hit: bool = super.tick(g,dt)
	if was=="frattura" and weave=="" and wind<=0.:
		open_rift(g)
	return hit

func turn_page(g):
	phase += 1
	step = 0
	stone = false
	stagger()
	stone = true
	Foley_.at(g.land,actor.global_position,"bell",2.,.55)
	g.heft.release(g.land,actor.position,Color("ff7ad8"),2.)
	if phase==2:
		g.say("La Frattura si apre • Uno lo protegge, uno lo cura: scegli chi fermare")
		var a = g.duel.call_in(g,self,HUSK,.13,"Scudo della Frattura")
		var b = g.duel.call_in(g,self,MOURNER,.1,"Eco della Frattura")
		if a:
			a.duty = Tactics.BRUTE
			Tactics.bear(a)
			a.plate_.hide()
			a.enlisted = true
			servants.append(a)
		if b:
			b.duty = Tactics.HEAL
			b.enlisted = true
			servants.append(b)
	else:
		g.say("Ultima fase • Quando la Frattura si apre su di te, entra nella luce")

const Foley_ = preload("res://foley.gd")

func open_rift(g):
	g.duel.afflict(g,"frattura_n",40.,1.)
	for l in lights:
		l.node.queue_free()
	lights.clear()
	for i in 2:
		var at: Vector3 = g.land.walkable(actor.position,actor.position+Vector3(4.6 if i else -4.6,0,2.2))
		var node: MeshInstance3D = Passage.light(g.land,at+Vector3.UP*.12,Vector2(2.6,5.),Color("ffe9a8"),true)
		lights.append({"node":node,"at":at})
	g.say("Frattura su di te • Entra in una delle due luci")

# The light closes the rift of whoever stands in it.
func shine(g,_dt: float):
	if lights.is_empty():
		return
	var woe: Dictionary = g.duel.woes.get("frattura_n",{})
	if woe.is_empty():
		for l in lights:
			l.node.queue_free()
		lights.clear()
		return
	fury += _dt
	if fury>=1.:
		fury = 0.
		woe.n = minf(6.,woe.n+.5)
	if lights.any(func(l): return l.at.distance_to(g.hero.position)<1.7):
		g.duel.woes.erase("frattura_n")
		g.duel.fill(g,20.)
		g.say("La Frattura si chiude • La luce ti ridà forza")

func dark():
	for l in lights:
		l.node.queue_free()
	lights.clear()

func reset(g):
	phase = 1
	step = 0
	dark()
	for f in servants:
		if g.foes.has(f.key):
			g.land.road.remove(g,f.key)
	servants.clear()
	g.duel.woes.erase("frattura_n")
