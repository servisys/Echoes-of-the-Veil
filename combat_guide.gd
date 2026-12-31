extends RefCounted

# Prioritize the first incoming hit, even when a nearer caster misses.
static func focus(game):
	var chosen = null
	var best := 10.
	for f in game.foes.values():
		var score: float = game.hero.position.distance_to(f.actor.position)
		if f.wind>0:
			score = f.wind+maxf(0,f.root)-(10 if f.contains(game.hero.position) else 5)
		if score<best:
			best = score
			chosen = f
	return chosen

static func exposed(game,point: Vector3):
	return struck(threats(game),point)

# What may hurt now: blows on their way and places that burn. Looked for once,
# since the way out asks about hundreds of points.
static func threats(game) -> Array:
	var blows := []
	for f in game.foes.values():
		if f.wind>0:
			blows.append(f)
	var fires := [] if game.party else [game.raid,game.viva].filter(func(place): return not place.pools.is_empty())
	if not game.party:
		for land in game.vite.lands:
			if land.pools:
				fires.append(land)
	return [blows,fires]

static func struck(all: Array,point: Vector3) -> bool:
	for place in all[1]:
		if place.burning(point):
			return true
	for f in all[0]:
		if f.contains(point):
			return true
	return false

# Sample short, walkable rays. Prefer continuing the player's movement
# when multiple exits are equally close. Leave space past the edge.
static func exit_vector(game) -> Vector3:
	var here: Vector3 = game.hero.position
	var best := INF
	var exit := Vector3.ZERO
	var all := threats(game)
	# A large enemy in the way is a wall: better a longer step beside them.
	# Along anyone of common size one slides without losing the moment.
	var bodies := []
	for f in game.foes.values():
		var gap: Vector3 = (f.actor.position-here).slide(Vector3.UP)
		if gap.length()<9. and f.actor.scale.x>1.1:
			bodies.append([gap,clampf(1.38*f.actor.scale.x,1.25,1.8)-.1])
	for i in 16:
		var dir := Vector3.FORWARD.rotated(Vector3.UP,i*TAU/16.)
		var shut := INF
		for b in bodies:
			var along: float = b[0].dot(dir)
			if along>.05 and (b[0]-dir*along).length()<b[1]:
				shut = minf(shut,maxf(0.,along-b[1]))
		for j in range(1,21):
			var distance := j*.4
			if distance>best:
				break
			var point := here+dir*distance
			if struck(all,point) or struck(all,point-dir*.23):
				continue
			var cost: float = distance+.12*(1.-dir.dot(game.facing))+(6. if distance>shut else 0.)
			if cost<best and clear_path(game,here,dir,j):
				best = cost
				exit = point-here
			break
	return exit

static func clear_path(game,here: Vector3,dir: Vector3,steps: int) -> bool:
	var prev := here
	for j in range(1,steps+1):
		var point := here+dir*(j*.4)
		if game.descent.level==game.descent.CROSSING:
			if not game.descent.crossing.inside(point-game.descent.CENTER):
				return false
		else:
			# On a slope the ground gives back its own height: only the way counts.
			var got: Vector3 = game.land.walkable(prev,point)
			if Vector2(got.x-point.x,got.z-point.z).length()>.01:
				return false
		prev = point
	return true

static func describe(q,g,chapter,goal,travel,story):
	var f = focus(g)
	if not f:
		return q.step(g,chapter,goal,0,travel,travel,[],story)
	var here: Vector3 = g.hero.position
	var p: Vector3 = f.actor.position
	var actions := []
	var tip := "Avvicinati per colpire"
	if f.wind>0:
		if f.get("calling"):
			tip = f.cue()
		elif f.contains(here):
			tip = f.cue()
			if g.dash<=0:
				actions = [KEY_L]
			var until_hit: float = f.wind+maxf(0.,f.root)
			if f.inner>0 and until_hit>=.16 and until_hit<=.49 and g.jump<=0 and g.roll<=0:
				tip = "Salta ora o segui la freccia"
				actions.append(KEY_SPACE)
		else:
			tip = "Al sicuro • Resta fuori dalle crepe"
	else:
		var melee: bool = g.near(p,g.melee_radius())
		var echo: bool = g.echo_available() and g.near(p,g.echo_radius())
		if melee:
			tip = "Tieni premuto Colpo"
			actions.append(KEY_J)
		if echo:
			tip = tip+" • Usa Eco" if melee else "Usa Eco a distanza"
			actions.append(KEY_K)
		elif g.forms.beast():
			tip = "Forma bestiale • "+tip
		elif not melee and g.echo>0 and g.near(p,g.echo_radius()):
			tip = "Avvicinati per colpire • Eco tra %.1f s"%(ceilf(g.echo*10)/10)
		elif not melee and not g.echo_available() and g.echo<=0:
			tip = "Eco richiede più di 6 vita • Avvicinati"
	return q.step(g,chapter,p,10. if f.wind<=0 else maxf(10.,here.distance_to(p)),travel,tip,actions,story)
