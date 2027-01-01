extends RefCounted

# Enemies of the tactical combat (war.gd): whom they hate, what they prepare,
# what holds them and what they leave on the hero. Everything is asked with
# the world "g" and an enemy "f"; what an enemy remembers stays on it (foe.gd).
const Tactics = preload("res://tactics.gd")
const Husk = preload("res://husk.gd")
const Craft = preload("res://craft.gd")

# ------------------------------------------------------------------ threat
# One hundredth of the life of an enemy is worth ten points of its hate. Zero
# is the hero, one and more the companions in their order.
const LIFE_WORTH := 1000.
const CARE_WORTH := 4.
const KEEPER := 3.2
# To take an enemy from another one it is not enough to pass it: who is near
# needs a tenth more, who is far a third more.
const CLOSE := 1.1
const AFAR := 1.3
const FIXED := 4.

static func hate(f,who: int) -> float:
	return f.hate.get(who,0.)

static func anger(g,f,who: int,points: float):
	if points<=0. or not standing(g,who):
		return
	f.hate[who] = f.hate.get(who,0.)+points*(KEEPER if keeper(g,who) else (GUARD if guardian(g,who) else 1.))
	if f.quarry<0:
		f.quarry = who

static func keeper(g,who: int) -> bool:
	return g.duel.role(g).role=="Tank" if who==0 else who<SERVANT and g.duel.band()[who-1].role==0

# The dead raised by a Necromancer are hated like anybody else: SERVANT and
# more is the number of one of them (craft.gd, minions).
const SERVANT := 1000
# The armoured one draws more hate than it earns: that is its trade.
const GUARD := 2.5

static func servant(g,who: int):
	if who<SERVANT or not g.craft.active: return null
	for m in g.craft.c.minions:
		if m.n==who-SERVANT: return m
	return null

static func guardian(g,who: int) -> bool:
	var m = servant(g,who)
	return m!=null and m.id=="s_guardiano"

# What is said of whoever an enemy looks at.
static func called(g,who: int) -> String:
	var m = servant(g,who)
	if m!=null: return g.duel.heart.KINDS[m.id.trim_prefix("s_")][0]
	return "te" if who==0 else (g.duel.band()[who-1].name_ if standing(g,who) else "")

static func standing(g,who: int) -> bool:
	if who==0:
		return true
	if who>=SERVANT:
		return servant(g,who)!=null
	var band: Array = g.duel.band()
	return who<=band.size() and band[who-1].up()

static func spot(g,who: int) -> Vector3:
	if who>=SERVANT:
		var m = servant(g,who)
		return m.pos if m!=null else g.hero.position
	return g.hero.position if who<=0 else g.duel.band()[who-1].body.position

# Whom this enemy goes for.
static func quarry(g,f) -> int:
	if f.fixed_left>0. and standing(g,f.fixed_on):
		return f.fixed_on
	if f.quarry>=0 and not standing(g,f.quarry):
		f.hate.erase(f.quarry)
		f.quarry = -1
	var now: int = f.quarry
	var best := now
	var most: float = hate(f,now) if now>=0 else -1.
	for who in f.hate:
		if who==now or not standing(g,who):
			continue
		var need: float = 1. if now<0 else (CLOSE if spot(g,who).distance_to(f.actor.position)<5. else AFAR)
		if f.hate[who]>most*need and f.hate[who]>(f.hate.get(best,0.) if best!=now else 0.):
			best = who
	f.quarry = maxi(0,best)
	return f.quarry

# Who cares for somebody is noticed by everybody.
static func care(g,who: int,life: float):
	for f in g.foes.values():
		if g.duel.engaged(g,f):
			anger(g,f,who,life*CARE_WORTH*(1./KEEPER if keeper(g,who) else 1.))

static func provoke(g,f,who: int):
	var most := 0.
	for id in f.hate:
		most = maxf(most,f.hate[id])
	f.hate[who] = most*1.15+30.
	f.quarry = who
	f.fixed_on = who
	f.fixed_left = FIXED if tier(g,f)<BOSS else FIXED*.75
	g.duel.wake(g,f)

# 0 safe, 1 close to being noticed, 2 it looks at you.
static func worry(g,f,who:=0) -> int:
	if quarry(g,f)==who:
		return 2
	return 1 if hate(f,who)>hate(f,f.quarry)*.8 and hate(f,who)>0. else 0

# ----------------------------------------------------------------- control
# What can hold an enemy, for how long, and how it gets used to it: full, a
# half, a quarter, then nothing until it has been free for a while.
enum {COMMON,STRONG,BOSS}
const TIRED := [1.,.5,.25,0.]
const RECOVER := 15.
# name on the screen, symbol, colour, family that tires together
const HOLDS := {
	"stordito":["Stordito","flash","ffe07a","stordito"],
	"radicato":["Bloccato sul posto","tree","93d78b","radicato"],
	"rallentato":["Rallentato","timer-sand","9ad8ff",""],
	"impaurito":["Impaurito","ghost","c08aff","mente"],
	"accecato":["Disorientato","domino-mask","d8d0c0","mente"],
	"trasformato":["Fuori dallo scontro","star-crescent","b8c0ff","mente"],
	"muto":["Senza voce","music-note","d0d0ff","muto"],
	"fiacco_t":["Indebolito","undo-variant","d08aff",""],
	"marcio":["Cure ridotte","mushroom","a8c060",""],
	"scoperto":["Scoperto","crosshairs","ffe09c",""],
	"feroce_t":["Ordine di guerra","bell-ring","ff7a4a",""],
	"scudo_t":["Dietro lo scudo","shield","f0c860",""],
	"difeso":["Protetto","shield-sun","ffe08a",""]}

static func tier(g,f) -> int:
	if f.key in [-5,-16,-51,-52]:
		# The first guardians of the valley and of the crypt can be held, a little.
		return STRONG
	if f.get("boss")==true or f.key<g.land.road.FIRST or f.get("folk") in ["giurato","ferrante"]:
		return BOSS
	if f is Husk and f.kind in [Husk.HERALD,Husk.KING,Husk.VOICE,Husk.OTHER,Husk.HELM,Husk.TWIN,Husk.BOATSWAIN,Husk.MASTER] or f.get("breed")==4 and g.encounter.full(g,f)>1200:
		return BOSS
	return STRONG if f.gifts or Tactics.chosen(f) or f.get("elite")==true or f is Husk and f.kind in [Husk.DIGGER,Husk.THIEF,Husk.CAPTAIN,Husk.SHADE] else COMMON

static func held(f,id: String) -> float:
	return f.held.get(id,[0.])[0]

static func strength(f,id: String) -> float:
	return f.held[id][1] if f.held.has(id) else 0.

# What a great enemy does not suffer at all.
static func immune(g,f,id: String) -> bool:
	return tier(g,f)==BOSS and id in ["stordito","radicato","impaurito","accecato","trasformato","muto"] and not id in f.weak

# Seconds it really holds, zero when nothing happens.
static func hold(g,f,id: String,seconds: float,value:=1.,by_hero:=true) -> float:
	if seconds<=0.:
		return 0.
	if immune(g,f,id):
		if by_hero:
			g.duel.hud.float_text(f.actor,"Immune",Color("c8c0b0"))
		return 0.
	var family: String = HOLDS[id][3]
	if family:
		var row: Array = f.tired.get_or_add(family,[0,0.])
		seconds *= TIRED[mini(3,row[0])]*(.6 if tier(g,f)==STRONG else 1.)
		row[0] += 1
		row[1] = RECOVER+seconds
		if seconds<.15:
			if by_hero:
				g.duel.hud.float_text(f.actor,"Resiste",Color("c8c0b0"))
			return 0.
	if id=="stordito":
		f.stagger()
		f.root = maxf(f.root,seconds)
		f.known_root = f.root
		return seconds
	var now: Array = f.held.get(id,[0.,0.,seconds])
	f.held[id] = [maxf(now[0],seconds),maxf(now[1],value),seconds]
	if id in ["impaurito","accecato","trasformato"] or id=="muto" and f.singing():
		f.stagger()
		f.root = 0.
	if id=="trasformato":
		f.turn_off()
	return seconds

static func loosen(f,id: String):
	f.held.erase(id)

# The arts of old write "still for so long" straight on the enemy: here they
# learn what gets used to being held.
static func settle(g,f):
	if f.root>f.known_root+.02 and f.apart<=0.:
		var asked: float = f.root
		var before: float = f.known_root
		if asked-before>.5:
			f.root = before
			f.root = maxf(before,hold(g,f,"stordito",asked,1.,false))
		elif tier(g,f)==BOSS:
			f.root = before
	f.known_root = f.root

static func age(g,f,dt: float):
	f.fixed_left = maxf(0.,f.fixed_left-dt)
	f.hoarse = maxf(0.,f.hoarse-dt)
	f.pressed = maxf(0.,f.pressed-dt)
	for id in f.held.keys():
		f.held[id][0] -= dt
		if f.held[id][0]<=0.:
			f.held.erase(id)
	for id in f.tired.keys():
		f.tired[id][1] -= dt
		if f.tired[id][1]<=0.:
			f.tired.erase(id)
	for id in f.rests.keys():
		f.rests[id] -= dt
		if f.rests[id]<=0.:
			f.rests.erase(id)
	settle(g,f)
	f.known_root = maxf(0.,f.known_root-dt)
	if held(f,"scudo_t")<=0. and f.plate_ and f.duty==Tactics.BRUTE and is_instance_valid(f.plate_):
		f.plate_.hide()

# How fast it may walk.
static func stride(g,f,usual: float,gap: float) -> float:
	if held(f,"radicato")>0.:
		return 0.
	# Running away is not a way to win: whoever hunts is faster.
	var speed := maxf(usual,6.1) if gap>5. else usual
	return speed*(1.-strength(f,"rallentato"))

# Fear and blindness move it. True while it is not its own master.
static func possessed(g,f,dt: float) -> bool:
	var id := ""
	for one in ["trasformato","impaurito","accecato"]:
		if held(f,one)>0.:
			id = one
			break
	if not id:
		return false
	f.wind = 0.
	f.swing = 0.
	f.warning.hide()
	var before: Vector3 = f.actor.position
	if id!="trasformato":
		var way: Vector3 = (before-g.hero.position).slide(Vector3.UP).normalized() if id=="impaurito" else Vector3.FORWARD.rotated(Vector3.UP,g.duel.clock*1.3+f.key)
		if id=="impaurito":
			way = way.rotated(Vector3.UP,.5*sin(g.duel.clock*2.+f.key))
		var goal: Vector3 = before+way*dt*(3.4 if id=="impaurito" else 1.4)
		if goal.distance_to(g.hero.position)<14.:
			f.actor.position = g.land.walkable(before,goal)
			f.actor.position.y = g.land.terra.at(f.actor.position.x,f.actor.position.z) if f is Husk and not g.descent.level and not g.land.abroad(before) else before.y
		f.actor.rotation.y = rotate_toward(f.actor.rotation.y,atan2(-way.x,-way.z),dt*8.)
	f.actor.pose(dt,before.distance_to(f.actor.position),0.,0.,0.)
	return true

# ------------------------------------------------------------- their spells
# name, seconds, can be interrupted, how much it hurts, how far it reaches
# (0 everywhere it sees), what to do about it, how grave: 0 no, 1 yes.
enum {NAME,TIME,OPEN,HURT,SPAN,CURE,GRAVE}
const SPELLS := {
	"colpo":["Colpo pesante",2.,false,1.25,4.6,"Usa una difesa",0],
	"schianto":["Schianto",2.6,false,2.,5.,"Usa una difesa adesso",1],
	"scudo":["Alza lo scudo",.8,false,0.,0.,"Aspetta, o fermalo",0],
	"dardo":["Dardo del Velo",2.3,true,1.3,0.,"Interrompi, se puoi",0],
	"lancia_o":["Lancia d’ombra",3.2,true,2.4,0.,"Interrompi: fa molto male",1],
	"cura":["Canto che ricuce",2.8,true,0.,0.,"Interrompi, o guarisce",0],
	"anatema":["Anatema",2.2,true,.3,0.,"Interrompi, o purificati",0],
	"ordine":["Ordine di guerra",2.6,true,0.,0.,"Interrompi, o si scatenano",0],
	"assalto":["Alle spalle",1.1,false,.9,0.,"Usa una difesa",0],
	"richiamo":["Richiamo",3.2,true,0.,0.,"Interrompi, o arriva un altro",1],
	"ululato":["Ululato",2.6,true,0.,0.,"Interrompi, o il branco si scatena",0]}
# Which spells each duty has, in the order of preference, with their rest.
const BOOKS := {
	Tactics.NONE:[["colpo",7.]],
	Tactics.HEAL:[["cura",6.],["dardo",3.]],
	Tactics.CAST:[["lancia_o",16.],["anatema",18.],["dardo",3.]],
	Tactics.SHIELD:[["scudo",15.],["colpo",8.]],
	Tactics.HOWL:[["ululato",16.],["colpo",8.]],
	Tactics.BRUTE:[["scudo",15.],["schianto",13.],["colpo",7.]],
	Tactics.LEAD:[["ordine",15.],["schianto",12.],["colpo",7.]],
	Tactics.KNIFE:[["assalto",10.],["colpo",9.]],
	Tactics.CALLER:[["richiamo",22.],["dardo",3.]]}
const RAGE := 8.
const MEND := .22

# Duties beyond those of tactics.gd: who fights in a group of three or more.
static func enlist(g,f):
	Tactics.enlist(f)
	f.enlisted = true
	if not Tactics.common(f) or f.get("breed")!=null or f.crust or f.get_meta("raised",false) or f.get("folk")!=null:
		return
	if f.duty==Tactics.NONE and not f.get("wolf") and not f.get("bird"):
		var place: int = f.key%10
		var turn: int = f.key/10
		if place==0:
			f.duty = Tactics.BRUTE if turn%2 else Tactics.NONE
		elif place==3:
			f.duty = [Tactics.KNIFE,Tactics.LEAD,Tactics.CALLER][turn%3]
		elif place>4:
			f.duty = Tactics.NONE
	if f.duty==Tactics.SHIELD:
		# The shield is raised, not worn: until then the way is open.
		f.duty = Tactics.BRUTE
	if f.duty==Tactics.BRUTE and not f.plate_:
		Tactics.bear(f)
	if f.plate_ and f.duty==Tactics.BRUTE:
		f.plate_.hide()

# The pilot classes meet fewer spells, with times of their own: each asks for
# one answer that can be told apart from the others (docs/COMBATTIMENTO.md).
const PILOT := {
	"colpo":["Colpo pesante",2.3,false,1.25,4.6,"Usa una difesa, o incassalo",0],
	"schianto":["Schianto",3.,false,2.1,5.,"Usa una difesa",1],
	"dardo":["Dardo del Velo",2.5,true,1.,0.,"Puoi interromperlo",0],
	"lancia_o":["Lancia d’ombra",3.5,true,3.2,0.,"Interrompi, o usa una difesa",1],
	"cura":["Rituale di guarigione",3.5,true,0.,0.,"Interrompi, o guarisce",1],
	"egida":["Scudo spirituale",1.6,false,0.,0.,"Cambia bersaglio, o aspetta",0],
	"ordine":["Ordine di guerra",3.,true,0.,0.,"Interrompi, o si scatenano",0],
	"assalto":["Alle spalle",1.8,false,.9,0.,"Usa una difesa",0],
	"richiamo":["Richiamo",3.5,true,0.,0.,"Interrompi, o arriva un altro",1],
	"ululato":["Ululato",3.,true,0.,0.,"Interrompi, o il branco si scatena",0]}
const PILOT_BOOKS := {
	Tactics.NONE:[["colpo",9.]],
	Tactics.HEAL:[["cura",16.],["egida",24.],["dardo",7.]],
	Tactics.CAST:[["lancia_o",17.],["dardo",6.]],
	Tactics.SHIELD:[["schianto",16.],["colpo",9.]],
	Tactics.HOWL:[["ululato",22.],["colpo",9.]],
	Tactics.BRUTE:[["schianto",16.],["colpo",8.]],
	Tactics.LEAD:[["ordine",22.],["schianto",18.],["colpo",9.]],
	Tactics.KNIFE:[["assalto",14.],["colpo",9.]],
	Tactics.CALLER:[["richiamo",26.],["dardo",6.]]}
const AEGIS := .6
const AEGIS_TIME := 8.
const RITE := .25

static func spell(g,f,id: String) -> Array:
	return PILOT.get(id,SPELLS.get(id,[])) if g.duel.led(g,f) else SPELLS[id]

# Something to prepare now, empty when it is better to wait.
static func choose(g,f) -> String:
	if f.has_method("war_book"):
		return f.war_book(g)
	var row := next_row(g,f)
	if row.is_empty():
		return ""
	f.rests[row[0]] = row[1]*g.duel.slow(g)
	return row[0]

static func next_spell(g,f) -> String:
	var row := next_row(g,f)
	return row[0] if row else ""

static func next_row(g,f) -> Array:
	var led: bool = g.duel.led(g,f)
	var books: Dictionary = PILOT_BOOKS if led else BOOKS
	for row in books.get(f.duty,books[Tactics.NONE]):
		if f.rests.has(row[0]) or not fits(g,f,row[0]):
			continue
		# Who has no turn to press may still help the others.
		if led and spell(g,f,row[0])[HURT]>0. and not g.duel.director.has(f):
			continue
		return row
	return []

# Whom the healer covers: the one the hero is striking, or who is worse off.
static func to_cover(g,f):
	var best = null
	for o in g.foes.values():
		if not g.duel.engaged(g,o) or held(o,"difeso")>0. or share(g,o)>.85 or o.actor.position.distance_to(f.actor.position)>16. or tier(g,o)==BOSS:
			continue
		if o==g.battle_bar.current() and o!=f: return o
		if best==null or share(g,o)<share(g,best): best = o
	return best

static func silent(f) -> bool:
	return f.hoarse>0. or held(f,"muto")>0.

static func fits(g,f,id: String) -> bool:
	var plan: Array = spell(g,f,id)
	if plan[OPEN] and silent(f):
		return false
	var gap: float = spot(g,quarry(g,f)).distance_to(f.actor.position)
	if plan[SPAN]>0. and gap>plan[SPAN]:
		return false
	match id:
		"cura": return Tactics.wounded(g,f)!=null
		"egida": return to_cover(g,f)!=null
		"scudo": return share(g,f)<.85
		"ordine","ululato": return g.foes.values().filter(func(o): return o!=f and g.duel.engaged(g,o)).size()>0
		"richiamo": return g.foes.values().filter(func(o): return o.get_meta("raised",false)).size()<2 and f.has_meta("nest")==false and g.duel.can_call(g,f)
		"assalto": return true
	return true

static func share(g,f) -> float:
	return float(g.remaining.get(f.key,1))/maxf(1.,g.encounter.full(g,f))

static func begin(g,f,id: String,plan:=[]):
	var row: Array = plan if plan else spell(g,f,id)
	f.blows += 1
	f.swing = 0.
	f.sing(row[NAME])
	f.chant = row[NAME]
	f.weave = id
	f.plan_ = row
	f.firm = not row[OPEN]
	f.duration = row[TIME]*(1. if g.duel.led(g,f) else g.duel.slow(g))
	f.wind = f.duration
	f.on = quarry(g,f)
	# A caster looks for the hero over the heads of the others, and the screen
	# says so: his spells can be seen coming and broken.
	if g.duel.led(g,f) and (id=="lancia_o" or id=="dardo" and f.duty==Tactics.CAST): f.on = 0
	if id=="assalto":
		# The knife looks for the weakest of them.
		var least := INF
		for who in range(1 if g.duel.led(g,f) else g.duel.band().size()+1):
			var left: float = float(g.health) if who==0 else (g.duel.band()[who-1].life if standing(g,who) else INF)
			if left<least:
				least = left
				f.on = who

# The end of it. True when the hero is struck: how much, war.gd knows from
# "strain".
static func finish(g,f) -> bool:
	var id: String = f.weave
	var row: Array = f.plan_
	f.weave = ""
	f.firm = false
	var who: int = f.on if standing(g,f.on) else quarry(g,f)
	var at := spot(g,who)
	match id:
		"scudo":
			f.held.scudo_t = [6.,1.,6.]
			if is_instance_valid(f.plate_):
				f.plate_.show()
			return false
		"cura":
			var whom = Tactics.wounded(g,f)
			if whom:
				mend(g,whom,RITE if g.duel.led(g,f) else MEND)
			return false
		"egida":
			var whom = to_cover(g,f)
			if whom:
				whom.held.difeso = [AEGIS_TIME,AEGIS,AEGIS_TIME]
				g.heft.release(g.land,whom.actor.position,Color("ffe08a"),.9)
			return false
		"ordine","ululato":
			for o in g.foes.values():
				if g.duel.engaged(g,o) and o.actor.position.distance_to(f.actor.position)<16.:
					o.held.feroce_t = [RAGE,1.,RAGE]
			g.say("%s • Per %d secondi colpiscono più forte e più in fretta"%[row[NAME],int(RAGE)])
			return false
		"richiamo":
			g.duel.call_in(g,f)
			return false
		"assalto":
			var back: Vector3 = at+(at-f.actor.position).slide(Vector3.UP).normalized()*1.6
			var there: Vector3 = g.land.walkable(at,back)
			if f.actor.position.distance_to(at)<16.:
				g.heft.release(g.land,f.actor.position,Color("b58cff"),.8)
				f.actor.position = Vector3(there.x,f.actor.position.y,there.z)
			if who==0:
				g.duel.afflict(g,"taglio_n",8.,1.)
	if row[SPAN]>0.:
		if at.distance_to(f.actor.position)>row[SPAN]+1.6*maxf(1.,f.actor.scale.x):
			g.duel.hud.float_text(f.actor,"A vuoto",Color("c8c0b0"))
			return false
	elif id in ["dardo","lancia_o","anatema"] or row[OPEN] and row[HURT]>0. and f.get("boss")!=true:
		if not g.duel.sight(g,f.actor.position,at):
			g.duel.hud.float_text(f.actor,"Non ti vede",Color("c8c0b0"))
			return false
		g.duel.bolt(g,f.actor.position,at,Color("c08aff"))
	if id=="anatema" and who==0:
		g.duel.afflict(g,"anatema",12.,1.)
	if row[HURT]<=0.:
		return false
	return strike(g,f,who,row[HURT])

# A wound to whoever it is meant for. True when that is the hero.
static func strike(g,f,who: int,hurt: float) -> bool:
	f.strain = hurt*force(g,f)
	if who==0:
		# A class may have put something else where the blow falls.
		return g.duel.heart==null or not g.duel.heart.fooled(f,hurt)
	if who>=SERVANT:
		g.duel.heart.struck_servant(f,servant(g,who),hurt)
		return false
	g.duel.band()[who-1].wound(g,maxi(1,int(float(harm(f))*f.strain*g.duel.SCALE)))
	return false

static func harm(f) -> int:
	return f.get("harm") if f.get("harm")!=null else 18

# Rage makes it hurt more, weakness less.
static func force(_g,f) -> float:
	return (1.35 if held(f,"feroce_t")>0. or f.rage>0. else 1.)*(1.-strength(f,"fiacco_t"))

static func mend(g,f,part: float):
	var full: int = g.encounter.full(g,f)
	var good := mini(full-g.remaining[f.key],int(full*part*(.5 if held(f,"marcio")>0. else 1.)))
	if good>0:
		g.remaining[f.key] += good
		g.duel.mended(f,good)
		g.impact.sparks(g.land,f.actor.position+Vector3.UP,Color("8dffb0"))

# How a wound of the hero, or of a companion, changes on its way.
static func suffer(g,f,damage: float,how: String) -> float:
	if held(f,"scudo_t")>0. and f.root<=.15:
		if how!="spezza":
			damage *= .3
	if held(f,"difeso")>0.:
		damage *= 1.-strength(f,"difeso")
	if held(f,"scoperto")>0.:
		damage *= 1.25
	return damage

# ------------------------------------------------------ on the hero himself
# name, symbol, colour, whether it can be cleansed, seconds between two bites,
# wound of a bite, what it does in words
const WOES := {
	"anatema":["Anatema","eye","b07aff",true,2.,4.,"Ferisce ogni 2 secondi • Si può purificare"],
	"taglio_n":["Taglio profondo","water","ff5a4a",false,2.,3.,"Perdi sangue"],
	"stanchezza":["Fiacchezza","undo-variant","c0a0ff",true,0.,0.,"Colpisci un quarto più piano"],
	"lento_n":["Rallentato","timer-sand","9ad8ff",true,0.,0.,"Cammini a metà velocità"],
	"muto_n":["Senza voce","music-note","d0d0ff",false,0.,0.,"Non puoi lanciare"],
	"stordito_n":["Stordito","flash","ffe07a",false,0.,0.,"Non puoi agire"],
	"paura_n":["Impaurito","ghost","c08aff",false,0.,0.,"Non puoi agire"],
	"frattura_n":["Frattura","diamond-stone","ff7ad8",true,1.,3.,"Cresce a ogni secondo • Entra nella luce per chiuderla"]}
