extends RefCounted

# Why the order in which one strikes matters. Common enemies who stand together
# have duties that can be read before the fight begins: one mends the others,
# one strikes from afar with a chant, one hides behind a shield, one howls and
# makes the pack faster. Each has an answer, and there are fewer answers ready
# than chants to stop: that is the choice. duel.gd and husk.gd ask here;
# living Valbruma has habits of its own (valbruma_foe.gd) and only shares
# "Isola". Groups with other players do not come here.
enum {NONE,HEAL,CAST,SHIELD,HOWL,BRUTE,LEAD,KNIFE,CALLER}
# name over the head, symbol, colour, what to do about it
const DUTY := [["","","",""],
	["Guaritore","heart-plus","8dffb0","Cura i compagni: battilo per primo, o interrompi il suo canto."],
	["Evocatore","creation","c08aff","Colpisce da lontano col canto: interrompilo, o isolalo."],
	["Scudiero","shield","f0c860","Lo scudo ferma i colpi: fai esplodere almeno due crepe, fermalo, o colpisci mentre prepara il suo colpo."],
	["Ululante","bell-ring","ff8a5a","Il suo ululato rende feroce il branco: interrompilo."],
	# The tactical combat (war_rules.gd) has four more.
	["Guerriero","sword","f0c860","Alza lo scudo e prepara colpi pesanti che non si interrompono: tieni pronta una difesa."],
	["Comandante","bell-ring","ff7a4a","I suoi ordini scatenano gli altri: interrompili."],
	["Assassino","knife","ff5a8a","Salta alle spalle del più debole e lo fa sanguinare: abbattilo in fretta."],
	["Richiamatore","account-group","9d7bff","Chiama altri nemici: interrompilo, o battilo per primo."]]
# Whoever fights from behind keeps this far.
const FAR := 7.5
const NEAR_ := 4.
# After a broken chant the voice takes this long to come back.
const HOARSE := 4.
# Share of the life of the wounded given back by a chant.
const MEND := .3
const HURT := .85
const RAGE := 8.
# What goes through a shield, and how long it stays broken.
const HELD := .35
const SPLIT := 8.
# Isola: how long, how long before it can be asked again, and from how far.
const APART := 10.
const APART_REST := 22.
const APART_REACH := 18.
# A key pressed just after a chant has ended wanted to break it.
const LATE := .7
# Bigger than this and nobody is sent away.
const MIGHTY := 600
const Husk = preload("res://husk.gd")

# Common enemies: they fall in one fight, stand in numbers, have no name.
static func common(foe) -> bool:
	return foe is Husk and foe.get("folk")==null and foe.kind in [Husk.HUSK,Husk.MOURNER,Husk.SOLDIER,Husk.HARPOONER,Husk.STATUE] \
		and foe.gifts.is_empty() and not chosen(foe)

# Who leads the others, by the names each land gives them.
static func chosen(foe) -> bool:
	if foe.get("breed")!=null:
		return foe.breed==4
	if foe.has_method("chief"):
		return foe.chief()
	if foe.get("wolf")!=null or foe.get("bird")!=null or foe.get("purse")!=null:
		return foe.NAMES[foe.family] in ["Il capobranco","Il Ricevitore","Il Barcaiolo","Prefica dei filari","Il Fonditore","La Voltata","La madre delle strigi","Il Calco"]
	return false

# The duty of an enemy follows from its place in the group, so it is the same
# whenever one comes back. The first of a group has none: alone, one fights.
static func enlist(foe):
	foe.enlisted = true
	if not common(foe) or foe.get("breed")!=null or foe.crust or foe.get_meta("raised",false):
		return
	if foe.kind==Husk.MOURNER:
		foe.duty = HEAL
	elif foe.kind in [Husk.HUSK,Husk.SOLDIER]:
		var place: int = foe.key%10
		if foe.get("bird") or foe.get("solid")!=null and foe.NAMES[foe.family]=="Copia di cera":
			# The strige flies and the wax divides: that is enough.
			return
		if place==0 or place>=5:
			return
		if foe.get("wolf"):
			foe.duty = HOWL if place==1 else NONE
			return
		var turn: int = foe.key/10
		match place:
			1: foe.duty = [HEAL,CAST,SHIELD][turn%3]
			2: foe.duty = [CAST,SHIELD,HEAL][turn%3]
			3: foe.duty = NONE
			4: foe.duty = SHIELD
	if foe.duty==SHIELD:
		bear(foe)

static var round_: CylinderMesh
static var iron: StandardMaterial3D

# A round shield before the chest.
static func bear(foe):
	if not round_:
		round_ = CylinderMesh.new()
		round_.top_radius = .46
		round_.bottom_radius = .42
		round_.height = .08
		round_.radial_segments = 14
		round_.rings = 0
		iron = StandardMaterial3D.new()
		iron.albedo_color = Color("6a5a48")
		iron.metallic = .35
		iron.roughness = .5
	foe.plate_ = MeshInstance3D.new()
	foe.plate_.mesh = round_
	foe.plate_.material_override = iron
	foe.actor.add_child(foe.plate_)
	foe.plate_.set_meta("shown",true)
	foe.plate_.position = Vector3(-.05,1.2,-.52)
	foe.plate_.rotation = Vector3(PI*.5,0,0)

static func afar(foe) -> bool:
	return foe.duty in [HEAL,CAST]

# How near one of them comes before it does something.
static func arm(foe,usual: float) -> float:
	return FAR if afar(foe) else usual

# ------------------------------------------------------------ their chants

# The companion who has lost most, or itself.
static func wounded(g,foe):
	var found = null
	var least := HURT
	for other in g.foes.values():
		if not g.remaining.has(other.key) or other.actor.position.distance_to(foe.actor.position)>16. or not g.duel.engaged(g,other):
			continue
		var share: float = float(g.remaining[other.key])/maxf(1.,g.encounter.full(g,other))
		if share<least and common(other):
			least = share
			found = other
	return found

# Whether the next heavy blow of a common enemy will be sung.
static func sings(foe) -> bool:
	return afar(foe) or foe.duty==HOWL and foe.blows%2==0

# In place of a blow. True when it has chosen a chant.
static func compose(g,foe) -> bool:
	if not foe.duty or not sings(foe):
		return false
	foe.blows += 1
	foe.swing = 0.
	foe.spell = NONE
	if foe.duty==HOWL:
		foe.sing("Ululato")
		foe.spell = HOWL
	elif foe.duty==HEAL and wounded(g,foe):
		foe.sing("Canto che ricuce")
		foe.chant = "Canto che ricuce"
		foe.spell = HEAL
	else:
		foe.sing("Dardo del Velo")
		foe.chant = "Dardo del Velo"
		foe.spell = CAST
	return true

# A chant has come to its end. True when it hurts the hero.
static func finish(g,foe) -> bool:
	var spell: int = foe.spell
	foe.spell = NONE
	match spell:
		HEAL:
			var whom = wounded(g,foe)
			if whom:
				var full: int = g.encounter.full(g,whom)
				var good := mini(full-g.remaining[whom.key],int(full*MEND))
				g.remaining[whom.key] += good
				g.duel.mended(whom,good)
				g.impact.sparks(g.land,whom.actor.position+Vector3.UP,Color("8dffb0"))
			return false
		HOWL:
			for other in g.foes.values():
				if other.actor.position.distance_to(foe.actor.position)<16. and common(other):
					other.rage = RAGE
			g.say("Il branco è feroce per %d secondi • La prossima volta interrompi l’ululato"%int(RAGE))
			return false
		CAST:
			g.duel.breath(g,foe.actor.position)
	return true

# Whether two of them may prepare something at the same time: one on the
# ground and one that sings, never two of the same kind.
static func together(who,other) -> bool:
	return (who.duty!=NONE or other.duty!=NONE) and sings(who)!=other.singing()

static func broken(foe):
	foe.spell = NONE
	if foe.duty:
		foe.wait = maxf(foe.wait,HOARSE)

# ------------------------------------------------------------- the shield

static func covered(foe) -> bool:
	return foe.duty==SHIELD and foe.split<=0. and foe.root<=.15 and foe.wind<=0.

static func strike(g,foe,how: String,damage: int,burst: int) -> int:
	if foe.duty!=SHIELD or not covered(foe):
		return damage
	if burst>=2:
		foe.split = SPLIT
		foe.plate_.hide()
		g.say("Lo scudo si spezza • Colpisci ora")
		return damage
	if how=="heavy" and foe.warned<=0.:
		foe.warned = 6.
		g.say("Lo scudo tiene • Fai esplodere due crepe, o colpisci mentre prepara il suo colpo")
	return maxi(1,int(damage*HELD))

# ---------------------------------------------------------------- Isola

static func apart(foe) -> bool:
	return foe.apart>0.

static func movable(g,foe) -> bool:
	return not apart(foe) and not g.raid.on() and foe.gifts.is_empty() and foe is Husk and foe.get("folk") not in ["becchino","giurato"] \
		and not chosen(foe) and foe.kind not in [Husk.THIEF,Husk.DIGGER,Husk.HERALD,Husk.KING,Husk.VOICE,Husk.HELM,Husk.TWIN,Husk.BOATSWAIN,Husk.CAPTAIN,Husk.MASTER,Husk.OTHER] \
		and not foe.sunk and not foe.crust and g.encounter.full(g,foe)<MIGHTY*(2 if foe.vital>MIGHTY and common(foe) else 1)

static func worth(foe) -> float:
	var breed = foe.get("breed")
	if breed!=null:
		return 3. if breed==2 else 0.
	return [0.,4.,3.,1.,1.,0.,2.,3.,4.][foe.duty]+(2. if foe.get("folk")=="prefica" else 0.)

# Whom Isola would send away: the most troublesome of those not being struck.
static func spare(g):
	if g.duel.tactical or g.party or g.duel.apart_wait>0.:
		return null
	var chosen_ = g.battle_bar.current()
	var best = null
	var most := -INF
	var count := 0
	for foe in g.foes.values():
		if not g.duel.engaged(g,foe):
			continue
		count += 1
		if apart(foe):
			return null
		var gap: float = foe.actor.position.distance_to(g.hero.position)
		if foe==chosen_ or gap>APART_REACH or not movable(g,foe):
			continue
		var value := worth(foe)-gap*.02
		if value>most:
			most = value
			best = foe
	return best if count>1 else null

static func isolate(g,foe):
	foe.stagger()
	foe.apart = APART
	foe.root = APART
	foe.turn_off()
	# What already burns on it would set it free at once.
	g.arts.wounds = g.arts.wounds.filter(func(w): return w.key!=foe.key)
	if g.craft.active:
		g.craft.c.dots = g.craft.c.dots.filter(func(d): return d.k!=foe.key)
	g.duel.apart_wait = APART_REST

# A wound sets it free.
static func release(g,foe):
	if not apart(foe):
		return
	foe.apart = 0.
	foe.root = 0.
	g.say(foe.title+" è di nuovo libero")

static func age(foe,dt: float):
	foe.rage = maxf(0.,foe.rage-dt)
	foe.warned = maxf(0.,foe.warned-dt)
	if foe.split>0.:
		foe.split = maxf(0.,foe.split-dt)
		if foe.split<=0. and is_instance_valid(foe.plate_):
			foe.plate_.show()
	if foe.apart>0.:
		foe.apart = maxf(0.,foe.apart-dt)
		foe.root = maxf(foe.root,foe.apart)

# Whom a careful player strikes first.
static func first(g):
	var best = null
	var most := 0.
	for foe in g.foes.values():
		if g.duel.engaged(g,foe) and not apart(foe) and worth(foe)>most and worth(foe)>=3.:
			most = worth(foe)
			best = foe
	return best
