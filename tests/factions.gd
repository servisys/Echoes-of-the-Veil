extends SceneTree

# Three sides: errands, the oath, its powers and the night of the banners.
func _initialize():
	run.call_deferred()

func start(file):
	var g = preload("res://world.tscn").instantiate()
	g.file = file
	root.add_child(g)
	g.set_physics_process(false)
	return g

func step(g,seconds: float):
	for i in int(seconds*30):
		g.guard = 1.
		g._physics_process(1./30.)

func press(g,label: String):
	for b in g.panel.find_children("*","Button",true,false):
		if b.get_meta("answer","")==label or label in b.text or b.find_children("*","Label",true,false).any(func(l): return label in l.text):
			b.pressed.emit()
			return
	assert(false,label)

func slay(g,key: int,special:=false):
	g.battle_bar.clear()
	g.cancel_motion()
	g.strike = 0.
	g.echo = 0.
	g.remaining[key] = 1
	g.hero.position = g.land.walkable(g.foes[key].actor.position,g.foes[key].actor.position+Vector3(0,0,1.5))
	g.attack(special)
	g.impact.advance(g,.72)

func clean(g):
	while g.foes.size():
		slay(g,g.foes.keys()[0])

func meet(g,i: int):
	g.close()
	g.hero.position = g.sides.PLACES[i]+Vector3(0,0,1.)
	assert(g.sides.verb(g)=="Parla")
	g.interact()

# Wherever a phone offers to listen, a tap must open the words of the closest.
func hearing(g):
	var s = g.sides
	for x in range(-10,11):
		for z in range(-8,7):
			g.hero.position = Vector3(x*.6,0,-143.8+z*.6)
			g.quest.describe(g)
			g.speaker.follow(g)
			var offered: bool = g.deck.offered(KEY_E)
			assert(offered==(s.suspect(g)>=0),str(g.hero.position))
			if offered:
				s.heard = 0
				g.interact()
				assert(s.heard==1<<s.suspect(g))
				g.close()
	# The compass leads from one to the next.
	s.heard = 0
	g.hero.position = s.LINE[1]+Vector3(0,0,1.5)
	g.interact()
	press(g,"Ascolta gli altri")
	assert(s.heard==2 and s.target(g)!=s.LINE[1])
	s.heard = 0

func run():
	var file := "user://factions-test.cfg"
	DirAccess.remove_absolute(file)
	var g = start(file)
	var s = g.sides
	# Nobody is there before the archive has its answer.
	assert(not s.open(g) and s.verb(g)=="" and s.actors.is_empty())
	g.land.road.rehearse(g,"fazioni")
	g.refresh()
	assert(s.open(g) and s.actors.size()==3)
	for i in 3:
		assert(g.land.walkable(s.PLACES[i],s.PLACES[i]).is_equal_approx(s.PLACES[i]),"%d"%i)
		assert(g.land.walkable(s.LINE[i],s.LINE[i]).is_equal_approx(s.LINE[i]))
	for spot in s.WATCH+[s.STASH,s.ARENA]:
		assert(g.land.walkable(spot,spot).is_equal_approx(spot),str(spot))
	# The bell: a vigil. Leaving the light loses it.
	meet(g,s.BELL)
	assert(s.sign_of(s.BELL)=="!" and s.plates[0].text.begins_with("!"))
	assert(s.esteem[s.BELL]==18)
	press(g,"Che cosa")
	press(g,"Accetta")
	assert(s.job==s.BELL and s.tracked and g.next_point().distance_to(s.post())<200.)
	for n in 3:
		if n:
			s.take(g,s.BELL)
		g.hero.position = s.post()+Vector3(1.4,0,0)
		assert(s.verb(g)=="Accendi","%d"%n)
		g.interact()
		assert(s.stage[s.BELL]==1)
		if n==0:
			g.hero.position = s.post()+Vector3(0,0,8.)
			for i in 260:
				s.tick(g,1./30.)
			assert(s.stage[s.BELL]==0 and not s.mine(g))
			g.hero.position = s.post()+Vector3(1.4,0,0)
			g.interact()
		var seen := 0
		for i in 1000:
			s.tick(g,1./30.)
			seen = maxi(seen,s.wave)
			for key in g.foes.keys():
				if key>=s.FIRST:
					g.land.road.remove(g,key)
			if s.stage[s.BELL]==2:
				break
		assert(seen==3 and s.stage[s.BELL]==2)
		meet(g,s.BELL)
		assert(s.done[s.BELL]==n+1 and s.job==-1)
		g.close()
	assert(s.rank(s.BELL)==3,"%d"%s.esteem[s.BELL])
	# The wax: the wrong accusation makes the thief stronger.
	meet(g,s.WAX)
	for n in 3:
		g.close()
		s.take(g,s.WAX)
		assert(s.suspects.all(func(x): return x.visible))
		var thief := 0
		for i in 3:
			g.hero.position = s.LINE[i]+Vector3(0,0,1.)
			assert(s.suspect(g)==i and s.verb(g)=="Ascolta")
			thief = i if s.VOICES[n][i][1] else thief
		assert(s.VOICES[n].filter(func(v): return v[1]).size()==1)
		if n==0:
			hearing(g)
		g.hero.position = s.LINE[thief if n else (thief+1)%3]+Vector3(0,0,1.)
		g.interact()
		press(g,"Smascheralo")
		assert(g.foes.has(s.FIRST+50) and (g.foes[s.FIRST+50].vital>400)==(n==0))
		slay(g,s.FIRST+50)
		assert(s.stage[s.WAX]==2)
		meet(g,s.WAX)
		assert(s.done[s.WAX]==n+1)
	# The shore: bottles break with each wound. The last load is set free.
	meet(g,s.SHORE)
	for n in 3:
		g.close()
		s.take(g,s.SHORE)
		g.hero.position = s.STASH+Vector3(0,0,1.)
		g.interact()
		assert(s.stage[s.SHORE]==1 and s.flasks==3 and s.props.bag.visible)
		if n==0:
			for i in 3:
				g.health -= 10
				s.tick(g,.03)
			assert(s.stage[s.SHORE]==0)
			g.interact()
		g.health -= 10
		s.tick(g,.03)
		assert(s.flasks==2)
		g.hero.position = s.WATCH[2]+Vector3(8.,0,0)
		s.tick(g,.03)
		assert(g.foes.has(s.FIRST+302) and not g.foes[s.FIRST+302].alert)
		var bell: int = s.esteem[s.BELL]
		meet(g,s.SHORE)
		press(g,"Aprile" if n==2 else "Consegna")
		assert(s.done[s.SHORE]==n+1 and not s.mine(g))
		assert((s.esteem[s.BELL]>bell)==(n==2))
	g.close()
	# The oath survives a reload, and the errands do not come back.
	s.esteem = [72,10,-20]
	meet(g,s.BELL)
	press(g,"Giura")
	assert(s.sworn==1 and s.war==1 and s.rank(0)==4)
	g.save()
	g.free()
	g = start(file)
	s = g.sides
	assert(s.sworn==1 and s.war==1 and s.done==[3,3,3] and s.tracked)
	# Its power: a kill stops the blow that is coming.
	var road = g.land.road
	g.hero.position = Vector3(0,0,-100)
	road.clear(g)
	for i in 2:
		road.add(g,1800+i,s.Husk.HUSK,Vector3(i*2.,0,-103))
	g.foes[1801].wind = .5
	slay(g,1800)
	assert(g.foes[1801].wind==0. and s.toll>0.)
	clean(g)
	# Someone comes to settle the account, but never at Mira's door.
	s.prowl = 0.
	g.hero.position = Vector3(1,0,7)
	s.war = 0
	s.ambush(g,.1)
	assert(g.foes.is_empty())
	g.hero.position = Vector3(0,0,-28)
	s.ambush(g,.1)
	assert(g.foes.size()==2 and g.foes.keys().all(func(k): return k>=s.HUNT))
	clean(g)
	# The night of the three banners.
	s.war = 1
	g.hero.position = s.ARENA+Vector3(0,0,1.)
	assert(s.verb(g)=="Pianta")
	g.interact()
	step(g,2.5)
	assert(g.foes.size()==3)
	g.hero.position = Vector3(0,0,10)
	step(g,.1)
	assert(s.war==1 and g.foes.is_empty())
	g.hero.position = s.ARENA+Vector3(0,0,1.)
	g.interact()
	for wave in 4:
		for i in 90:
			step(g,.04)
			if g.foes.size():
				break
		assert(g.foes.size()==(1 if wave%2 else 3),"%d"%wave)
		clean(g)
	step(g,1.6)
	assert(s.war==3 and g.panel)
	press(g,"Tre stendardi")
	assert(s.ending==2 and s.rival(g)==-1 and s.esteem.min()>=45)
	# Wax: a blow from the shadow counts twice, three times under one banner.
	s.sworn = 2
	var f = road.add(g,1802,s.Husk.HUSK,Vector3(0,0,-103))
	assert(s.struck(g,f,10)==20 and f.alert and s.struck(g,f,10)==10)
	f.alert = false
	s.ending = 1
	assert(s.struck(g,f,10)==30 and s.veil()<.5)
	# Shore: every kill pays.
	s.sworn = 3
	var purse: int = g.satchel.coins
	s.slain(g,Vector3.ZERO)
	assert(g.satchel.coins==purse+6)
	g.save()
	var bad := ConfigFile.new()
	bad.load(file)
	bad.set_value("fazioni","esteem","x")
	bad.set_value("fazioni","job",9)
	bad.set_value("fazioni","stage",[7,"x",1])
	bad.set_value("fazioni","sworn",-4)
	bad.save(file)
	g.free()
	g = start(file)
	assert(g.sides.sworn==0 and g.sides.war==0 and g.sides.esteem==[0,0,0])
	g.CharacterSheet.open(g,8)
	assert(g.panel.find_child("Side2",true,false)!=null)
	print("PASS factions")
	g.free()
	quit()
