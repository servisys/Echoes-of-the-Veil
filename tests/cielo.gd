extends SceneTree

# The top of the tower before and after somebody lives there: closed and as
# it always was until the bell has an ending, then open east and west, with
# saves that reopen where they were made, the old ones too, and a wind that
# carries away whoever holds on to nothing.
var g
var bad := 0

func _initialize():
	run.call_deferred()

func check(good: bool,what: String):
	if not good:
		bad += 1
		print("  - ",what)

func steps(time: float):
	for i in int(time*20.):
		g.health = 100
		g._physics_process(.05)

func begin(file: String):
	if g:
		g.free()
		await process_frame
	g = preload("res://world.tscn").instantiate()
	g.file = file
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame

func run():
	var file := "user://cielo-%d.cfg"%Time.get_ticks_usec()
	await begin(file)
	var tower = g.land.road.tower
	var life = g.vite.called("cielo")
	g.land.road.rehearse(g,"finale")
	# The king is still there: a closed terrace, and nobody around it.
	tower.door(g)
	tower.climb(g)
	g.close()
	steps(.5)
	check(tower.inside and not tower.wider and tower.closed.visible and not life.ready,"prima della fine qualcosa è già cambiato")
	check(g.foes.has(tower.KING),"il re non c’è più")
	for side in [-1.,1.]:
		var out: Vector3 = g.land.walkable(tower.CENTER,tower.CENTER+Vector3(side*30.,0,0))
		check(absf(out.x)<tower.ROOM+.1,"il parapetto non tiene")
	check(g.snapshot().get_value("hero","position")==tower.BELOW,"chi salva lassù non riparte dalla porta")
	check(g.atlas.spot(g)==Vector3(0,0,-239),"la mappa non mostra la torre")
	# The end of the story.
	for key in g.foes.keys():
		g.land.road.remove(g,key)
	tower.fallen = true
	tower.depth = 2
	tower.seal(g,tower.BREAK)
	g.close()
	steps(.5)
	check(tower.wider!=null and not tower.closed.visible and life.ready and life.tools.stage.visible,"le terrazze non si aprono")
	check(life.holds("spezzata") and not life.holds("vegliata"),"la fine del re non si ricorda")
	# On foot from the stairs to the town, by the arrow alone.
	g.hero.position = tower.ENTRY
	for i in 400:
		var here: Vector3 = g.hero.position
		if here.distance_to(life.at(life.hearth))<2.:
			break
		g.hero.position = g.land.walkable(here,here+(life.lead(g,life.at(life.hearth))-here).slide(Vector3.UP).limit_length(.4))
	check(g.hero.position.distance_to(life.at(life.hearth))<2.,"dalla torre non si arriva al paese")
	steps(.5)
	check(g.Heroes.where(g.snapshot())=="Soprabruma","il salvataggio non dice Soprabruma")
	check(g.atlas.known(g.hero.position) and g.atlas.title(g.atlas.area_of(g))[0]=="Soprabruma","la mappa non sa dove siamo")
	# The stairs are still there.
	g.hero.position = tower.EXIT+Vector3(0,0,-1.)
	steps(.2)
	check(tower.interact(g) and g.hero.position==tower.BELOW,"non si scende più")
	steps(.3)
	check(not tower.inside and not life.inside,"giù si vede ancora il cielo")
	# A save made in the town reopens in the town.
	var home: Vector3 = life.at(life.hearth)
	g.hero.position = home
	steps(.5)
	g.save()
	await begin(file)
	tower = g.land.road.tower
	life = g.vite.called("cielo")
	check(g.hero.position.distance_to(home)<.5,"il salvataggio riapre altrove")
	steps(.5)
	check(life.ready and g.hero.position.distance_to(home)<.5 and tower.ending==tower.BREAK,"il paese non riapre")
	# The wind: at the post one stays, elsewhere one is carried, never over the edge.
	for key in g.foes.keys():
		g.land.road.remove(g,key)
	life.next_event = 999.
	for held in [true,false]:
		life.start_event(g,"vento")
		life.pause_ = 0.
		var was: int = life.esteem
		var gusts := 0
		for turn in 700:
			steps(.05)
			if life.event!="vento":
				break
			if life.post_>=0 and life.gather>=life.GATHER:
				gusts += 1
				if held:
					var post: Vector3 = life.at(life.POSTS[life.post_])
					g.hero.position = g.land.walkable(post,post+Vector3(1.,0,0))
				elif gusts>3:
					break
		check(life.has("vento") if held else life.held_==0,"il vento non fa quello che dice (%s)"%held)
		if held:
			check(life.esteem>was and gusts==life.HELD_ON,"tenersi non paga")
		check(life.fits(g.hero.position),"il vento porta fuori dalla terrazza")
		life.event = ""
	print("PASS cielo" if not bad else "FAILED cielo %d"%bad)
	DirAccess.remove_absolute(file)
	g.free()
	quit(mini(bad,1))
