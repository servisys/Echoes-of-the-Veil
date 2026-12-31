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

func joint(g,id: String) -> Vector3:
	var bones: Skeleton3D = g.hero.look.skeleton
	return r_space(g)*(bones.global_transform*bones.get_bone_global_pose(bones.find_bone(id)).origin)

func r_space(g) -> Transform3D:
	return g.ride.steed.global_transform.affine_inverse()

func seated(g):
	var s = g.ride.steed
	assert(joint(g,"pelvis").distance_to(s.place())<.05,str(joint(g,"pelvis")-s.place()))
	for side in ["_l","_r"]:
		var hand := -1. if side=="_l" else 1.
		assert(joint(g,"hand"+side).distance_to(s.rein(hand))<.12,str([side,joint(g,"hand"+side),s.rein(hand)]))
		var foot := joint(g,"foot"+side)
		# Beside the body, not in it, and off the ground.
		var g_: Vector3 = s.spec.girth
		assert(foot.x*hand>.17 and Vector2(foot.x/g_.y,(foot.y-g_.x)/g_.z).length()>1.,str([s.spec.file,g.path.origin,foot]))
		assert(foot.y>.35 and foot.y<s.spec.seat.y-.4 and absf(foot.z)<.4,str([s.spec.file,g.path.origin,foot]))

func run():
	var g = start()
	var r = g.ride
	# An enemy down the slope turns the hero without tipping them over: they
	# stayed tilted, and in the saddle hung over the neck of the horse.
	g.turn_to(g.hero.position+Vector3(1,-.6,-1))
	assert(g.hero.rotation.x==0. and absf(g.hero.rotation.y+PI*.25)<.01 and absf(g.facing.y)<.001)
	# At the very beginning there is nothing to ride.
	assert(not r.able(g) and not r.open(g,0) and not g.deck.offered(KEY_X))
	g.action(KEY_X)
	assert(r.mode==r.FOOT)
	g.land.road.rehearse(g,"mare")
	g.hero.position = Vector3(0,0,10)
	# Bought before: tests/mounts.gd tells how.
	r.owned = 1
	r.mine = 0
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
	seated(g)
	# Walls hold a horse as they hold a walker.
	g.stick = Vector2.RIGHT
	step(g,6.)
	assert(g.hero.position.is_equal_approx(g.land.walkable(g.hero.position,g.hero.position)))
	g.stick = Vector2.ZERO
	step(g,2.)
	assert(r.speed==0.)
	# Every body sits in the saddle, holds the reins and stands in the irons,
	# on a slope too, and the animal does not graze under a rider.
	# So does everybody on every animal.
	r.owned = (1<<r.Mounts.COUNT)-1
	for kind in range(r.Mounts.KINDS.size()-1,-1,-1):
		r.pick(g,kind*4+1)
		assert(r.mode==r.FOOT)
		g.action(KEY_X)
		step(g,3.2)
		assert(r.mode==r.HORSE and r.steed.spec==r.Steed.KINDS[kind])
		for origin in g.path.ORIGINS.size():
			g.path.origin = origin
			g.hero.look.outfit(g)
			for slope in [0.,-.35,.35]:
				r.steed.rotation.x = slope
				g.hero.pose(STEP,0.,0.,0.,0.,0.,0.,0.)
				seated(g)
		r.steed.rotation.x = 0.
	r.owned = 2
	step(g,40.)
	assert(r.steed.graze==0.)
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
	assert(back and back.get_value("ride","owned")==2 and back.get_value("ride","mine")==1)
	assert(back.get_value("hero","position").distance_to(here)<1.)
	g.free()
	g = start()
	r = g.ride
	assert(r.mode==r.FOOT and r.mine==1 and r.able(g) and g.hero.position.distance_to(here)<1.)
	step(g,.2)
	assert(g.hero.position.is_equal_approx(g.land.walkable(g.hero.position,g.hero.position)))
	assert(g.save())
	g.free()
	# A save from before the mounts knows nothing about them and still loads.
	var old := ConfigFile.new()
	assert(old.load(file)==OK)
	old.erase_section("ride")
	old.save(file)
	g = start()
	assert(g.ride.mine<0 and not g.ride.able(g) and g.ride.open(g,0))
	g.free()
	DirAccess.remove_absolute(file)
	await create_timer(1.2).timeout
	print("PASS ride")
	quit()
