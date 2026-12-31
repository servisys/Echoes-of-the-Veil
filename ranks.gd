extends RefCounted

# How strong an enemy is where it stands, what the hero gains past the seventh
# level, and the champions: common enemies with a name, a light and one or two
# gifts. Every gift is a rule the player can read and answer.
# Lowest and highest level of the enemies of each land. In between they keep
# the level of the hero, so a land can be too hard, right, and then easy.
# The road of the story climbs with them: 9 to 14 on the grave road.
const RANGES := {"valle":[1,10],"alta":[5,14],"isola":[1,20],"cenere":[9,18],"arcipelago":[10,22],"monte":[11,21],"cielo":[13,25],"citta":[13,25],"fondo":[12,23],"sale":[13,24],"mare":[15,27],"largo":[17,29],"lago":[18,31],"nevi":[21,36],"palude":[24,40],"raid":[20,40]}
# Enemies with a life of their own, written by hand: only the number is shown.
const GUARDS := {-5:2,-16:3,-30:5,90:6,-23:6}
const BELOW := {-5:7,-16:7,-30:9,-51:11,-52:11,-40:13}
# By kind of husk.gd: digger, thief, herald, king, shades and the voice.
const ROAD := {2:9,3:10,4:12,5:14,6:12,7:12}
# Each level of difference makes a wound this much heavier or lighter.
const STEP := .035
# From here on every level adds this to all the hero does.
const VETERAN := 7
const GROWTH := .015
# How much more the talents and the ranks of the abilities make a hero of the
# last level wound, in all. The life of the enemies follows it: whoever gives
# the classes more, or less, changes this number and nothing else.
const CRAFT := 2.5
# Level at which an enemy stops being easier than the hero is young.
const GROWN := 11
# What a hero had when the lives written by hand were measured.
const MEASURED := 1.9
# The step of the class (talents.gd, STEPS) that gives the mastery of the role.
const ROLE_STEP := 10
const Dice = preload("res://dice.gd")

# How much a hero of that level wounds, against one of the first.
static func vigour(level_: int) -> float:
	return veteran(level_)*(1.+CRAFT*(level_-1)/39.)

# Life of an enemy of that level: from the eleventh on a fight between equals
# always lasts the same.
static func force(level_: int) -> float:
	return (.95+.05*minf(1.,(level_-1.)/(GROWN-1)))*vigour(level_)

# For the lives written by hand of the road and of the raid.
static func hand(rank: int) -> float:
	return maxf(1.,vigour(rank)/MEASURED)

# The life of an enemy without what its level adds past the eleventh: who is
# big and who is small does not change with the level.
static func plain(f,full: float) -> float:
	return full/maxf(1.,force(f.rank)/force(GROWN))

static func level(g,zone: String) -> int:
	return clampi(g.path.level(),RANGES[zone][0],RANGES[zone][1])

static func edge(g,rank: int) -> float:
	return clampf(1.+STEP*(rank-g.path.level()),.7,1.5)

# For an enemy just made with the life and the wound of its kind.
static func fit(g,foe,zone: String):
	foe.vital = int(foe.vital*force(level(g,zone)))
	weigh_in(g,foe,level(g,zone))
	g.remaining[foe.key] = foe.vital

static func weigh_in(g,foe,rank: int):
	foe.rank = rank
	foe.harm = maxi(1,roundi(foe.harm*edge(g,rank)))

# The number written beside the name, 0 for none.
static func shown(g,foe) -> int:
	if foe.get("folk")!=null and not foe.rank or g.party:
		return 0
	if foe.rank:
		return foe.rank
	if foe.key<g.land.road.FIRST:
		return (BELOW if foe.underworld else GUARDS).get(foe.key,0)
	return ROAD.get(foe.kind,10) if foe.key<g.isle.FIRST else 0

static func tint(g,rank: int) -> Color:
	var gap: int = rank-g.path.level()
	return Color("ff5a48") if gap>=5 else (Color("ff9d4a") if gap>=3 else (Color("ffe08a") if gap>=-2 else (Color("7fd487") if gap>-GREY else Color("a39c92"))))

# ----------------------------------------------------- what an enemy teaches

const LESSON := 10
# From this many levels below the hero an enemy teaches nothing.
const GREY := 8

# Experience for an enemy that falls: ten points between equals, more for the
# big ones, less for the weak. Who was called by somebody else gives nothing,
# or one could live on them.
static func lesson(g,f) -> int:
	if g.party or g.duel.trial or f.has_meta("raised"):
		return 0
	var lv: int = g.path.level()
	var rank: int = shown(g,f)
	if not rank:
		rank = lv
	var gap := lv-rank
	var part := 1.-float(gap)/GREY if gap>0 else 1.+.05*mini(-gap,4)
	if part<=0.:
		return 0
	var full: float = maxf(1.,g.encounter.full(g,f))
	var size := full/(110.*force(rank)) if f.rank else full/170.
	return maxi(1,roundi(LESSON*part*clampf(size,.5,6.)))

# What a great story teaches, told at its end: this part of the way to the next
# level, for a hero between the level that opens it and SPREAD above. A fixed
# number would be nothing at thirty-five and too much at five.
const TALE := .35
const SPREAD := 6

static func tale(g,from: int) -> int:
	var T: Array = g.path.THRESHOLDS
	var lv := clampi(g.path.level(),from,mini(from+SPREAD,T.size()-1))
	return roundi((T[lv]-T[lv-1])*TALE/10.)*10

# The band of each stretch of the map (atlas.gd, ZONES), and of the road of the
# story, which has no enemies of its own in RANGES.
const ROADSIDE := [9,14]
const BANDS := {"La Cittadella":"strada","Strada delle lapidi":"strada","Dune di Cenere":"cenere","Terre Spaccate":"cenere",
	"Valle di Mira":"valle","Pineta Vecchia":"valle","Campi di Mira":"valle","Acquitrini":"valle","Vigne di Valbruma":"valle","Valbruma":"valle","Passo del Sale":"valle",
	"Selva Alta":"alta","Piana dei Mietitori":"alta","Delta":"alta","Colli dei Cipressi":"alta","Saline di Ponente":"sale","Calanchi":"sale","Monte Corvo":"monte",
	"Isola dei Sei":"isola","Mare senza acqua":"mare","Secca":"mare","Nave di Saverna":"mare","Terre dell’Alba":"lago","Nevi Mute":"nevi","Bassa dei Lumi":"palude",
	"Il Largo":"largo","Le Affiorate":"arcipelago","Soprabruma":"cielo"}
# A quest in a land outgrown by GREY levels still leaves this part of its points.
const LEFT := .1
# Up to here above the last level of the land a quest is still worth all.
const EASE := 4

static func band(zone: String) -> Array:
	return ROADSIDE if zone=="strada" else RANGES.get(zone,[1,40])

# The band of the ground underfoot, [1,40] where the land does not count.
static func around(g) -> Array:
	if g.party or g.descent.level or g.spirit or g.archive.inside(g):
		return [1,40]
	if g.raid.on():
		return RANGES.raid
	var life = g.vite.here(g)
	return band(life.zone if life else BANDS.get(g.atlas.ZONES[g.atlas.zone_of(g.hero.position)][0],""))

# Which part of its points a quest gives to a hero of that level: whole up to
# a little above the land, then less and less.
static func part(lv: int,of: Array) -> float:
	return clampf(1.-float(lv-of[1]-EASE)/GREY,LEFT,1.)

static func share(g) -> float:
	return part(g.path.level(),around(g))

# What the diary adds to a task in a land that has become easy.
static func easy(g,zone: String) -> String:
	var p := part(g.path.level(),band(zone))
	return "" if p>=1. or g.party else " Terra facile per te: qui impari %s."%("poco" if p>.5 else "pochissimo")

# ------------------------------------------------------- what the hero gains

const MASTERY := {"Tank":"Maestria del ruolo • I colpi ti feriscono il 12% in meno","Melee":"Maestria del ruolo • Un colpo grande riuscito in pieno ferisce il 20% in più",
	"Ranged":"Maestria del ruolo • Da oltre 7 metri ferisci il 10% in più","Caster":"Maestria del ruolo • Chi è fermo subisce il 15% in più","Healer":"Maestria del ruolo • Le tue cure rendono il 20% in più"}

static func veteran(level_: int) -> float:
	return 1.+GROWTH*maxi(0,level_-VETERAN)

# Every wound the hero deals passes here once, after the rules of the class and
# of the slow fight and before those of who cannot be hurt.
static func deal(g,f,payload: Dictionary,damage: int) -> int:
	if g.party or damage<=0:
		return damage
	var p = g.path
	var burst: int = f.burst
	f.burst = 0
	if f.get("solid")!=null:
		# How a copy of wax was brought to half: see lande.gd, melt.
		f.solid = burst>1 or f.root>.15
	var m := veteran(p.level())
	m *= Dice.deal(g,f,payload,burst)
	if Dice.Talents.step(p.level())>=ROLE_STEP and g.duel.on:
		match g.duel.role(g).role:
			"Melee": m *= 1.2 if burst==3 else 1.
			"Ranged": m *= 1.1 if f.actor.position.distance_to(g.hero.position)>7. else 1.
			"Caster": m *= 1.15 if f.root>.15 else 1.
	damage = int(damage*m)
	if f.has_method("ward"):
		# Shields, companions and bodies of mist: see valbruma_foe.gd.
		damage = int(damage*f.ward(g,payload,burst))
	return maxi(1,int(damage*guarded(g,f,burst)))

# What reaches the hero, after the role and before the shields.
static func take(g,damage: float,f=null) -> float:
	if g.party:
		return damage
	if Dice.Talents.step(g.path.level())>=ROLE_STEP and g.duel.on and g.duel.role(g).role=="Tank":
		damage *= .88
	return Dice.take(g,f,damage)

# ------------------------------------------------------------- the champions

enum {ARMOUR,FURY,BLOOD,SHIELDED,CALLER}
const GIFTS := [["Corazza","aeb8c8","Il segno della tua classe, o un nemico fermo, apre la corazza"],["Furia","ff5a34","Sotto metà vita diventa più veloce"],["Sangue","e0304a","Se il suo colpo pesante ti prende, si cura"],
	["Scorta","f0c860","Finché un compagno gli sta vicino subisce molto meno"],["Richiamo","9d7bff","A metà vita chiama due dei suoi"]]
const BARE := 9.
const ESCORT := 14.

static func crown(g,foe,gifts: Array,title:="",bulk:=2.2):
	foe.gifts = gifts
	foe.vital = int(foe.vital*bulk)
	g.remaining[foe.key] = foe.vital
	foe.title = title if title else foe.title+" campione"
	foe.actor.scale *= 1.22
	var light := OmniLight3D.new()
	foe.actor.add_child(light)
	light.position = Vector3(0,1.3,0)
	light.light_color = Color(GIFTS[gifts[0]][1])
	light.light_energy = 2.2
	light.omni_range = 4.2

static func names(foe) -> String:
	return " • ".join(foe.gifts.map(func(i): return GIFTS[i][0]))

static func has(foe,gift: int) -> bool:
	return gift in foe.gifts

static func escorted(g,f) -> bool:
	for other in g.foes.values():
		if other!=f and other.key/10==f.key/10 and other.actor.position.distance_to(f.actor.position)<ESCORT:
			return true
	return false

static func furious(g,f) -> bool:
	return has(f,FURY) and g.remaining.get(f.key,f.vital)<=f.vital/2

# The share of a wound that a gift, or a pair of wings, lets through.
static func guarded(g,f,burst: int) -> float:
	var part := 1.
	if f.gifts:
		if has(f,ARMOUR) and f.bare<=0. and burst<3 and f.cracks<3 and f.root<=.15:
			part *= .45
		if has(f,SHIELDED) and escorted(g,f):
			part *= .35
	if f.aloft:
		part *= .5
	return part

# A heavy blow of a champion has arrived.
static func landed(g,f):
	if has(f,BLOOD) and g.guard<=0. and not f.light:
		var good: int = mini(f.vital-g.remaining[f.key],f.vital/8)
		if good>0:
			g.remaining[f.key] += good
			g.duel.mended(f,good)

# Once for every step of a champion that fights.
static func tick(g,f,dt: float):
	f.bare = maxf(0.,f.bare-dt)
	f.hurry = furious(g,f)
	if f.cracks==3:
		f.bare = BARE
	if f.alert and not f.greeted:
		f.greeted = true
		g.say("%s • %s"%[f.title,GIFTS[f.gifts[0]][2]])
