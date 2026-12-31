extends RefCounted

# All the living lands together: one clock for the whole world, the land one
# stands in, and the older camps of every open land, which come back slowly
# and are kept with the character. Valbruma (valbruma_viva.gd) is the first of
# them and holds the hour; the others are made of contrada.gd and of data.
const Living = preload("res://living.gd")
const Beast = preload("res://branco.gd")
# In the order in which one meets them. A new land is one more line here and
# one in lande_scena.gd.
const LANDS := [preload("res://borgo_vita.gd"),preload("res://pineta_vita.gd"),preload("res://campi_vita.gd"),preload("res://selva_vita.gd"),preload("res://piana_vita.gd"),preload("res://delta_vita.gd"),preload("res://colli_vita.gd"),preload("res://cenere_vita.gd"),preload("res://sale_vita.gd"),preload("res://monte_vita.gd"),preload("res://nevi_vita.gd"),preload("res://palude_vita.gd"),preload("res://alba_vita.gd"),preload("res://largo_vita.gd"),preload("res://arcipelago_vita.gd"),preload("res://isola_vita.gd"),preload("res://mare_vita.gd"),preload("res://secca_vita.gd"),preload("res://cielo_vita.gd"),preload("res://fondo_vita.gd"),preload("res://citta_vita.gd")]
# How long a camp of the open lands stays empty, by who lives there.
const KINDS := {
	Beast.WOLF:"predatore",Beast.ALPHA:"predatore",Beast.STRIGE:"predatore",Beast.MOTHER:"predatore",
	Beast.TOLL:"banditi",Beast.CHIEF:"banditi",Beast.BURNER:"velo",Beast.FOUNDER:"velo",
	Beast.SALT:"velo",Beast.TURNED:"velo",Beast.WAX:"velo",Beast.MOULD:"velo"
}
# The chief an errand asks for: camp, errand. While it is asked for it is
# there at once; when it is done nobody takes that name again.
const ASKED := {0:0,8:3,23:9,30:13,42:17}
var lands := []

func _init():
	for one in LANDS:
		lands.append(one.new())

func build(g):
	for land in lands:
		land.build(g)

func store(data):
	for land in lands:
		land.store(data)

func restore(data):
	for land in lands:
		land.restore(data)

func refresh(g):
	for land in lands:
		land.refresh(g)

# The land around the hero, or null.
func here(g):
	for land in lands:
		if land.within(g.hero.position):
			return land
	return null

func called(id: String):
	for land in lands:
		if land.id==id:
			return land
	return null

# The first morning waits for whoever comes to see it, not for a first chapter
# that happens to be told in one of these lands.
func begun(g) -> bool:
	return g.viva.clock.days>0 or g.viva.clock.hour!=8. or g.viva.T.within(g.hero.position) or here(g)!=null and not g.onset.fresh() and (here(g).id!="borgo" or here(g).daylight(g.hero.position)>0.)

func tick(g,dt: float):
	if g.party:
		return
	if begun(g):
		g.viva.clock.tick(dt)
		for land in lands:
			land.age(g.viva.clock,dt)
	for land in lands:
		land.tick(g,dt)

# Somebody slept until that hour: everybody waited as long.
func sleep(g,to: float):
	var gap: float = fposmod(to-g.viva.clock.hour,Living.DAY)*Living.HOUR
	g.viva.clock.tick(gap)
	g.viva.since += gap
	for land in lands:
		land.age(g.viva.clock,gap)
	for key in g.lands.rests:
		g.lands.rests[key] -= gap
	for realm in g.land.realms:
		for key in realm.rests:
			realm.rests[key] -= gap

# ------------------------------------------------------------ the light

# How much the hour of the day is seen at a point: 0 where the story alone
# chooses the light.
func daylight(at: Vector3) -> float:
	for land in lands:
		if land.within(at):
			return land.daylight(at)
	return 0.

func misty(g) -> float:
	var land = here(g)
	return land.mist() if land else 0.

# ------------------------------------------------- what everybody asks them

func burning(point: Vector3) -> bool:
	return lands.any(func(land): return land.burning(point))

func order(g) -> String:
	for land in lands:
		var word: String = land.order(g)
		if word:
			return word
	return ""

func verb(g) -> String:
	var land = here(g)
	return land.verb(g) if land and not g.masters.first(g) else ""

func interact(g,alt: bool) -> bool:
	var land = here(g)
	return land.interact(g,alt) if land and not g.masters.first(g) else false

func fell(g,key: int,foe) -> bool:
	return lands.any(func(land): return land.fell(g,key,foe))

# Where one wakes up, or the place that was already chosen.
func refuge(g,usual: Vector3) -> Vector3:
	var land = here(g)
	return land.refuge(g,usual) if land and land.calm(g) else usual

func journals(g) -> Array:
	return lands.filter(func(land): return land.known).map(func(land): return land.journal(g))

# The great stories that wait for a hero of this level, the latest first: who
# has walked far would not know that somebody in an old village has grown a
# need for them. [land, story]
func calls(g) -> Array:
	var out := []
	for land in lands:
		if not land.open(g):
			continue
		for id in land.tales.TALES:
			if land.tales.TALES[id].has("level") and land.tales.offered(g,id,land.tales.TALES[id].giver):
				out.append([land,id])
	out.sort_custom(func(a,b): return a[0].tales.TALES[a[1]].level>b[0].tales.TALES[b[1]].level)
	return out

func errands(g) -> Array:
	var out := []
	for land in lands:
		for entry in land.tales.errands(g):
			var easy: String = g.Ranks.easy(g,land.zone)
			if easy:
				entry.line += easy
				entry.tint = "8a857c"
			out.append(entry)
	return out

# The land whose story leads on the screen.
func leading(g):
	for land in lands:
		if land.tales.guiding(g):
			return land
	return null

func quiet():
	for land in lands:
		land.tales.tracked = ""

func follow(g,id: String):
	for land in lands:
		if id.begins_with(land.tales.prefix):
			land.tales.follow(g,id.trim_prefix(land.tales.prefix))

# ------------------------------------------------- the camps of before

static func camp_of(g,key: int) -> int:
	return g.lands.camp_of(key)

static func plan(g,c: int) -> Array:
	return g.lands.CAMPS[c] if c<g.lands.PLAIN else g.lands.LAIRS[c-g.lands.PLAIN]

# The wait of a camp, or nothing for what is not a camp.
func kind(g,c: int) -> String:
	if c<0 or c>=g.lands.CAMPS.size()+g.lands.LAIRS.size():
		return ""
	return KINDS.get(plan(g,c)[1][0],"comune")

# Whether a camp follows the slow rule on the field: nobody appears in sight.
# Whoever hides in the mud rises under one's feet, that is its way.
func slow(g,c: int) -> bool:
	# The home valley keeps its old ways until its turn comes.
	var p: Vector2 = plan(g,c)[0]
	if g.lands.zone(Vector3(p.x,0,p.y))=="valle" and p.y<50.:
		return false
	return not g.party and not plan(g,c)[2] and not (ASKED.has(c) and g.lands.tasks[ASKED[c]]==1)

# Whether nobody lives there now: a land took the place for itself, or whoever
# holds it keeps the roads clear.
func empty(g,c: int) -> bool:
	return not g.party and lands.any(func(land): return land.clears(g,c))

# Who has fallen for good.
func gone(g,c: int,i: int) -> bool:
	return i==0 and not g.party and ASKED.has(c) and g.lands.tasks[ASKED[c]]>1
