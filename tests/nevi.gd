extends "res://tests/reame.gd"

# The Nevi Mute: pipes, lake, gully, Maestro Evaristo, sleepers in the ice.
func land():
	return g.land.nevi

func leave():
	g.hero.position = Vector3(s.GATE.x,g.land.terra.at(s.GATE.x,s.GATE.z),s.GATE.z)
	step(.1)
	assert(s.sledge.position.distance_to(g.hero.position)<4.)
	# On foot from the refuge.
	assert(g.land.walkable(g.hero.position,g.hero.position+Vector3(.4,0,-.4)).distance_to(g.hero.position)>.3)
	act("In slitta")
	press(s.T.BOARD_YES)

func story():
	# The pipes: a wrong note wakes somebody, three right phrases free a voice.
	empty()
	stand(s.Land.PIPES)
	act("Ascolta")
	step(.9+3*.75+.2)
	assert(s.given==0 and s.phrase.size()==3)
	stand(s.scene.pipe_at((s.phrase[0]+1)%4)+Vector2(0,1.9))
	act("Suona")
	assert(s.given<0 and g.foes.size()>=2)
	for n in 3:
		empty()
		stand(s.Land.PIPES)
		act("Ascolta")
		step(.9+(3+n)*.75+.2)
		for note in s.phrase.duplicate():
			var p: Vector2 = s.scene.pipe_at(note)
			g.hero.position = s.spot(p.move_toward(s.Land.PIPES,1.9))
			act("Suona")
	assert(s.nails==1)
	# The lake carries who walks and throws back who stands.
	empty()
	stand(s.Land.LAKE+Vector2(12,0))
	g.health = 100
	g.guard = 0.
	for i in 90:
		s.trial_tick(g,1./30.)
		if s.Land.lake(s.from_middle(g).x,s.from_middle(g).y)>1.:
			break
	assert(g.health<100 and s.Land.lake(s.from_middle(g).x,s.from_middle(g).y)>1.)
	g.health = 100
	s.bruise = 0.
	var from: Vector2 = s.Land.LAKE+Vector2(0,33)
	for i in 184:
		g.hero.position = s.spot(from.move_toward(s.Land.LAKE,i*.18))
		s.trial_tick(g,1./30.)
	assert(g.health==100)
	act("Prendi")
	assert(s.nails==3)
	# The gully: in the open the snow takes you, behind a boulder it does not.
	empty()
	var rock: Vector2 = s.scene.SHELTERS[2]
	for safe in [true,false]:
		g.health = 100
		s.bruise = 0.
		s.snow = s.PAUSE-.2
		var at: Vector2 = rock+Vector2(0,2.6) if safe else Vector2(s.Land.gully(-84.),-84.)
		stand(at)
		for i in 110:
			g.guard = 0.
			s.trial_tick(g,1./30.)
		assert((g.health==100)==safe,"shelter %s"%safe)
	# Every boulder can be reached from the one before within one pause.
	for i in s.scene.SHELTERS.size():
		var a: Vector2 = s.scene.SHELTERS[i]+Vector2(0,2.6)
		var b: Vector2 = s.scene.SHELTERS[i+1]+Vector2(0,2.6) if i<s.scene.SHELTERS.size()-1 else s.Land.WHISTLE
		assert(a.distance_to(b)/7.<s.PAUSE-1.)
		g.hero.position = s.spot(a)
		assert(walk(s.spot(b),9.),"boulder %d"%i)
	stand(s.Land.WHISTLE+Vector2(0,1.5))
	act("Prendi")
	assert(s.nails==7 and s.step==s.DUEL)
	# Who sleeps in the ice hears the Echo, not a slow step.
	empty()
	s.rests.clear()
	stand(s.camps[0][0]+Vector2(9,0))
	step(.4)
	var key: int = s.first
	assert(g.foes.has(key) and g.foes[key].asleep and not g.foes[key].alert)
	s.echoed = 0.
	g.echo = 4.
	step(.1)
	assert(g.foes[key].alert)
	empty()
	# Maestro Evaristo.
	stand(s.arena+Vector2(-11,0))
	step(.2)
	assert(g.panel)
	press("Preparati")
	step(.3)
	var boss: int = s.first+s.BOSS
	assert(g.foes.has(boss))
	s.beat = .01
	g.foes[boss].wind = 0.
	s.fight(g,.05,g.foes[boss],s.from_middle(g))
	assert(s.marks_.size()==3)
	g.health = 5
	s.bruise = 0.
	for i in 60:
		g.guard = 0.
		s.fight(g,.03,g.foes[boss],s.marks_[0][2] if s.marks_ else Vector2.ZERO)
	assert(g.health==1 and s.marks_.is_empty())
	g.remaining[boss] = g.foes[boss].vital/3
	g.health = 100
	step(8.)
	assert(s.storm<12.1 and s.ringed.visible)
	g.health = 100
	slay(boss)
	assert(not s.ringed.visible and s.marks_.is_empty())
