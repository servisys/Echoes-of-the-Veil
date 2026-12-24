extends SceneTree

func _initialize():
	run.call_deferred()

func gone(part) -> bool:
	return part.pose.basis.get_scale().length()<.001

func run():
	var g = preload("res://world.tscn").instantiate()
	g.file = "user://breakage-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame
	var ruin = g.land.debris
	assert(ruin.props.size()>50)
	for prop in ruin.props:
		# The road stays open, and nothing stands inside a tree or a house.
		assert(absf(prop.at.x)>3.4)
		for block in g.land.blockers:
			assert(Vector2(prop.at.x-block.x,prop.at.z-block.z).length()>block.y+.6)
	# A whole crate stops the hero, a broken one does not.
	var prop = ruin.props.filter(func(p): return p.kind==ruin.CRATE and p.at.z>-20.)[0]
	var step: Vector3 = g.land.walkable(prop.at+Vector3(1,0,0),prop.at)
	assert(step.distance_to(prop.at)>.6)
	# A blow in its direction breaks it, one facing away does not.
	g.hero.position = prop.at+Vector3(-signf(prop.at.x)*1.3,0,0)
	g.facing = -g.hero.position.direction_to(prop.at)
	g.strike = 0.
	g.attack(false)
	for i in 24:
		g.impact.advance(g,1./60)
		ruin.tick(g,1./60)
	assert(not prop.broken)
	g.impact.clear()
	g.facing = g.hero.position.direction_to(prop.at)
	g.impact.cast(g.land,g.hero,0,false,2.6)
	for i in 14:
		g.impact.advance(g,1./60)
		ruin.tick(g,1./60)
	assert(prop.broken and ruin.moving.size()>=1)
	assert(g.land.walkable(prop.at+Vector3(1,0,0),prop.at).distance_to(prop.at)<.01)
	for i in 60*9:
		g.impact.advance(g,1./60)
		ruin.tick(g,1./60)
	assert(ruin.moving.is_empty() and prop.parts.all(gone))
	# The Echo clears everything around, and the wreckage in motion is limited.
	for other in ruin.props:
		ruin.shatter(g,other,Vector3.FORWARD) if not other.broken else null
	assert(ruin.moving.size()<=5)
	# Broken things return only out of sight, without a second prize.
	var before: int = g.loot.ground.size()
	g.hero.position = Vector3(0,0,-190)
	for i in 130:
		ruin.tick(g,2.)
	assert(not prop.broken and prop.spent and not gone(prop.parts[0]))
	ruin.shatter(g,prop,Vector3.FORWARD)
	assert(g.loot.ground.size()==before)
	# A drop of life heals and is never saved.
	for item in g.loot.ground:
		item.node.free()
	g.loot.ground.clear()
	g.health = 50
	g.loot.lay(g,{"id":g.loot.DROP,"coins":0,"at":g.hero.position,"level":0},g.hero.position)
	assert(g.save())
	var data := ConfigFile.new()
	data.load(g.file)
	assert(data.get_value("loot","ground").is_empty())
	for i in 70:
		g.loot.tick(g,1./60)
	assert(g.health==50+g.loot.SIP and g.loot.ground.is_empty())
	DirAccess.remove_absolute(g.file)
	await create_timer(.6).timeout
	g.free()
	await create_timer(.3).timeout
	print("PASS breakage")
	quit()
