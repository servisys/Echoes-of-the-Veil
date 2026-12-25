extends SceneTree

# Horse, cart and boat: the hero really crosses the land, nobody is moved in
# an instant, and a pause on the way always resumes on firm ground.
const Heroes = preload("res://heroes.gd")
const STEP := 1./30.
var file := "user://ride-%d.cfg"%Time.get_ticks_usec()

func _initialize():
	run.call_deferred()

func start():
	var g = preload("res://world.tscn").instantiate()
	g.file = file
	root.add_child(g)
	g.set_physics_process(false)
	return g

func step(g,seconds: float):
	for i in ceili(seconds/STEP):
		g._physics_process(STEP)

# Runs until the vehicle stops. Returns the seconds and the longest stride.
func trip(g) -> Array:
	var r = g.ride
	var time := 0.
	var most := 0.
	var last: Vector3 = g.hero.position
	var leg: int = r.legs.size()
	while r.passive() and time<90.:
		var health: int = g.health
		g._physics_process(STEP)
		time += STEP
		assert(g.health>=health)
		# Between river and lake lies the fog: the only cut of the crossing.
		if r.legs.size()==leg and r.passive():
			most = maxf(most,last.distance_to(g.hero.position))
		leg = r.legs.size()
		last = g.hero.position
	assert(not r.passive())
	return [time,most]

func run():
	var g = start()
	var r = g.ride
	# At the very beginning there is nothing to ride.
	assert(not r.able(g) and not r.open(g,0) and not g.deck.offered(KEY_X))
	g.action(KEY_X)
	assert(r.mode==r.FOOT)
	g.land.road.rehearse(g,"mare")
	g.hero.position = Vector3(0,0,10)
	g.refresh()
	step(g,.2)

	# The horse comes when called, faster than any run, and is left at will.
	assert(g.deck.offered(KEY_X))
	g.action(KEY_X)
	assert(r.mode==r.CALLED)
	step(g,3.2)
	assert(r.mode==r.HORSE and r.steed.visible and g.hero.look.saddle.kind=="horse")
	var from: Vector3 = g.hero.position
	g.stick = Vector2.UP
	step(g,5.)
	assert(from.distance_to(g.hero.position)>40. and absf(r.speed-r.CANTER)<.1)
	# Walls hold a horse as they hold a walker.
	g.stick = Vector2.RIGHT
	step(g,6.)
	assert(g.hero.position.is_equal_approx(g.land.walkable(g.hero.position,g.hero.position)))
	g.stick = Vector2.ZERO
	step(g,2.)
	assert(r.speed==0.)
	g.action(KEY_X)
	assert(r.mode==r.FOOT and g.hero.look.saddle.is_empty())
	assert(g.hero.position.is_equal_approx(g.land.walkable(g.hero.position,g.hero.position)))
	# A blow asked for from the saddle first brings the hero down.
	g.action(KEY_X)
	step(g,3.2)
	assert(r.mode==r.HORSE)
	g.action(KEY_J)
	assert(r.mode==r.FOOT)
	g.action(KEY_X)
	step(g,3.2)
	assert(r.mode==r.HORSE)
	r.fall(g)
	assert(r.mode==r.FOOT)
	step(g,1.)

	# The cart between every pair of neighbours, along the road.
	g.hero.position = r.STOPS[0][1]+Vector3(1,0,0)
	g.refresh()
	step(g,.1)
	for to in [2,4,0,1,3,0]:
		assert(r.stop(g)>=0)
		var gap: float = g.hero.position.distance_to(r.STOPS[to][1])
		r.drive(g,r.stop(g),to)
		assert(r.mode==r.CART and g.objective().contains("In viaggio") or "Verso" in g.objective())
		var told := trip(g)
		assert(told[1]<=r.DRIVE*STEP+.25,str(told))
		assert(told[0]>gap/r.DRIVE and told[0]<gap/5.4,str([to,told,gap]))
		assert(r.stop(g)==to and r.cart.visible)
		assert(g.hero.position.is_equal_approx(g.land.walkable(g.hero.position,g.hero.position)))
	# Getting off half way leaves the hero on the road.
	r.drive(g,0,3)
	step(g,8.)
	g.action(KEY_X)
	assert(r.mode==r.FOOT and r.dock<0 and g.hero.position.z<0. and g.hero.position.z>-150.)
	step(g,1.)

	# The boat, there and back, saving in the middle of the river and the lake.
	g.hero.position = r.STOPS[5][1]
	g.refresh()
	for leaving in [true,false]:
		g.isle.sail(g,leaving)
		step(g,3.)
		assert(g.save())
		var kept := Heroes.read(file)
		var spot: Vector3 = kept.get_value("hero","position")
		assert(spot==(r.STOPS[5][1] if leaving else r.STOPS[6][1]))
		var told := trip(g)
		assert(told[0]>8. and told[1]<=r.SAIL*STEP+.1,str(told))
		assert(g.isle.within(g.hero.position)==leaving)

	# A pause on the cart resumes on the road, on foot and in good health.
	g.hero.position = r.STOPS[0][1]
	g.refresh()
	step(g,.1)
	r.drive(g,0,2)
	step(g,6.)
	var here: Vector3 = g.hero.position
	assert(g.save())
	# The file for another device takes the journey along, and believes it.
	var card := Heroes.read(file)
	card.set_value("who","name","Oda")
	var text := Heroes.encode(card)
	var back := Heroes.inspect(text,g.snapshot())
	assert(back and back.get_value("ride","told")==true)
	assert(back.get_value("hero","position").distance_to(here)<1.)
	g.free()
	g = start()
	r = g.ride
	assert(r.mode==r.FOOT and r.told and g.hero.position.distance_to(here)<1.)
	step(g,.2)
	assert(g.hero.position.is_equal_approx(g.land.walkable(g.hero.position,g.hero.position)))
	assert(g.save())
	g.free()
	# A save from before the horse knows nothing about it and still loads.
	var old := ConfigFile.new()
	assert(old.load(file)==OK)
	old.erase_section("ride")
	old.save(file)
	g = start()
	assert(not g.ride.told and g.ride.able(g) and g.ride.open(g,0))
	g.free()
	DirAccess.remove_absolute(file)
	await create_timer(1.2).timeout
	print("PASS ride")
	quit()
