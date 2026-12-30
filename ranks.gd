extends RefCounted

# How strong an enemy is where it stands, what the hero gains past the seventh
# level, and the champions: common enemies with a name, a light and one or two
# gifts. Every gift is a rule the player can read and answer.
# Lowest and highest level of the enemies of each land. In between they keep
# the level of the hero, so a land can be too hard, right, and then easy.
const RANGES := {"valle":[1,6],"alta":[3,8],"cenere":[4,9],"monte":[5,10],"sale":[6,11],"isola":[1,9],"mare":[6,12],"lago":[8,11],"nevi":[7,12],"palude":[9,12],"raid":[12,12]}
# Enemies with a life of their own, written by hand: only the number is shown.
const GUARDS := {-5:1,-16:2,-30:3,90:4,-23:4}
const BELOW := {-5:4,-16:4,-30:5,-51:6,-52:6,-40:7}
# By kind of husk.gd: digger, thief, herald, king, shades and the voice.
const ROAD := {2:6,3:6,4:7,5:8,6:7,7:7}
# Each level of difference makes a wound this much heavier or lighter.
const STEP := .06
# From here on every level adds this to all the hero does.
const VETERAN := 7
const GROWTH := .05
const ROLE_LEVEL := 10

static func force(level: int) -> float:
	return .82+.13*level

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
	return ROAD.get(foe.kind,5) if foe.key<g.isle.FIRST else 0

static func tint(g,rank: int) -> Color:
	var gap: int = rank-g.path.level()
	return Color("ff5a48") if gap>=3 else (Color("ff9d4a") if gap>=1 else (Color("ffe08a") if gap>=-2 else (Color("7fd487") if gap>=-4 else Color("a39c92"))))

# ------------------------------------------------------- what the hero gains

const MASTERY := {"Tank":"Maestria del ruolo • I colpi ti feriscono il 12% in meno","Melee":"Maestria del ruolo • Far scoppiare tre crepe ferisce il 20% in più",
	"Ranged":"Maestria del ruolo • Da oltre 7 metri ferisci il 10% in più","Caster":"Maestria del ruolo • Chi è fermo subisce il 15% in più","Healer":"Maestria del ruolo • Le tue cure rendono il 20% in più"}

static func veteran(level_: int) -> float:
	return 1.+GROWTH*maxi(0,level_-VETERAN)

# Every wound the hero deals passes here once, after the rules of the class and
# of the slow fight and before those of who cannot be hurt.
static func deal(g,f,payload: Dictionary,damage: int) -> int:
	if g.party or damage<=0:
		return damage
	var p = g.path
	var full: float = maxf(1.,g.encounter.full(g,f))
	var burst: int = f.burst
	f.burst = 0
	if f.get("solid")!=null:
		# How a copy of wax was brought to half: see lande.gd, melt.
		f.solid = burst>1 or f.root>.15
	var m := veteran(p.level())
	if p.branches[0]>=4 and g.remaining[f.key]<full/3.:
		m *= 1.12
	if p.branches[1]>=5 and payload.has("art"):
		m *= 1.12
	var more := 0
	if burst==3:
		if p.branches[0]>=5:
			more = 45
		if p.branches[1]>=4:
			g.duel.energy = minf(g.duel.FULL,g.duel.energy+18.)
	if p.level()>=ROLE_LEVEL and g.duel.on:
		match g.duel.role(g).role:
			"Melee": m *= 1.2 if burst==3 else 1.
			"Ranged": m *= 1.1 if f.actor.position.distance_to(g.hero.position)>7. else 1.
			"Caster": m *= 1.15 if f.root>.15 else 1.
	damage = int((damage+more)*m)
	if f.has_method("ward"):
		# Shields, companions and bodies of mist: see valbruma_foe.gd.
		damage = int(damage*f.ward(g,payload,burst))
	return maxi(1,int(damage*guarded(g,f,burst)))

# What reaches the hero, after the role and before the shields.
static func take(g,damage: float) -> float:
	if g.party:
		return damage
	if g.path.branches[2]>=4:
		damage *= .92
	if g.path.level()>=ROLE_LEVEL and g.duel.on and g.duel.role(g).role=="Tank":
		damage *= .88
	return damage

# ------------------------------------------------------------- the champions

enum {ARMOUR,FURY,BLOOD,SHIELDED,CALLER}
const GIFTS := [["Corazza","aeb8c8","Tre crepe, o un nemico fermo, aprono la corazza"],["Furia","ff5a34","Sotto metà vita diventa più veloce"],["Sangue","e0304a","Se il suo colpo pesante ti prende, si cura"],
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
