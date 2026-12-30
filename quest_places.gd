extends RefCounted

# Where every task in hand takes place, for the map: the list is that of the
# diary, the points are those of the diamond, asked as if each of them led.
# The diamond may point at a boat or a gate; here it is the place itself.
const Quests = preload("res://quests.gd")

static func all(g) -> Array:
	var out := []
	for entry in Quests.list(g):
		var at := where(g,entry.id)
		if at==Vector3.INF or not at.is_finite():
			continue
		out.append({"id":entry.id,"title":entry.title,"line":entry.line,"icon":entry.icon,"tint":entry.tint,"ready":entry.get("badge","")=="!","followed":entry.followed,"off":entry.off,"act":entry.get("act",Callable()),"at":g.atlas.surface(g,at)})
	return out

static func where(g,id: String) -> Vector3:
	var far = g.land.realm_of(id)
	if far:
		return far.aim(g,-1 if id.ends_with("Story") else id.trim_prefix(far.tag).to_int())
	if id.begins_with("Lande"):
		return g.lands.aim(g,id.trim_prefix("Lande").to_int())
	if id.begins_with("Viva"):
		return g.viva.tales.aim(g,id.trim_prefix("Viva"))
	for life in g.vite.lands:
		if id.begins_with(life.tales.prefix):
			return life.tales.aim(g,id.trim_prefix(life.tales.prefix))
	if id=="Banners" or id.begins_with("Task"):
		var kept: int = g.sides.job
		g.sides.job = -1 if id=="Banners" else id.trim_prefix("Task").to_int()
		var at: Vector3 = g.sides.target(g)
		g.sides.job = kept
		return at
	var ridge = g.land.ridge
	match id:
		"RidgeQuest":
			return ridge.ORRERY if ridge.found==3 else ridge.LENSES[int(ridge.found==1)]
		"IsleQuest":
			return g.isle.aim(g)
		"SeaQuest":
			return g.sea.aim(g)
		"RaidQuest":
			return g.raid.door(g)
		"Rite":
			return g.bane.target(g)
		"Voice":
			return g.rise.target(g)
		"Relic":
			return g.Relics.goal(g)
		"Story":
			# A climb to the observatory silences parts of the story.
			var kept: bool = ridge.tracked
			ridge.tracked = false
			var at: Vector3 = g.story_point()
			ridge.tracked = kept
			# Nothing to reach: the story says so with the hero's own place.
			return Vector3.INF if at==g.hero.position else at
	return Vector3.INF
