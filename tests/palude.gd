extends "res://tests/reame.gd"

# The Bassa dei Lumi: true light, braziers, ring, the ropes, the Smemora.
func land():
	return g.land.palude

func leave():
	g.hero.position = g.isle.BOAT
	g.view()
	assert(g.isle.verb(g)=="Salpa")
	g.interact()
	press(s.T.BOARD_NEW)

func story():
	# The true light, then a false one.
	empty()
	stand(s.Land.WISPS[0])
	step(1.)
	var false_one: int = (s.true_one+1)%3
	stand(s.seats[false_one])
	g.health = 100
	g.guard = 0.
	act("Segui")
	assert(s.stretch==0 and g.health<100 and g.foes.size()>=2)
	for i in 4:
		empty()
		stand(s.Land.WISPS[i])
		step(.3)
		stand(s.seats[s.true_one])
		act("Segui")
	assert(s.nails==1)
	# The flame: a blow puts it out, time does too, the road can be done.
	empty()
	stand(s.Land.FLAMES[0]+Vector2(0,1.6))
	step(.1)
	act("Prendi")
	assert(s.torch>14.)
	g.health -= 5
	step(.1)
	assert(s.torch==0.)
	act("Prendi")
	step(15.2)
	assert(s.torch==0. and s.burning==0)
	for i in 4:
		empty()
		stand(s.Land.FLAMES[i]+Vector2(0,1.6))
		act("Prendi")
		empty()
		var from: float = s.torch
		assert(walk(s.spot(s.Land.FLAMES[i+1]),7.),"brazier %d"%i)
		g.view()
		assert(s.torch==from and s.Land.FLAMES[i].distance_to(s.Land.FLAMES[i+1])/6.<s.BURN-5.)
		act("Accendi")
	assert(s.nails==3)
	# The ring: every beginning has an end.
	empty()
	stand(s.Land.RING)
	step(.1)
	assert(s.alight>0 and s.alight<31)
	var way := []
	for n in 32:
		var state: int = s.alight
		for k in 5:
			if n&(1<<k):
				for d in [-1,0,1]:
					state ^= 1<<((k+d+5)%5)
		if state==31:
			way = range(5).filter(func(k): return n&(1<<k))
			break
	assert(not way.is_empty())
	for k in way:
		g.hero.position = s.spot(s.scene.cap_at(k).move_toward(s.Land.RING,1.4))
		act("Tocca")
	assert(s.nails==7 and s.step==s.DUEL)
	# Two on a rope: one alone comes back, both do not.
	empty()
	s.rests.clear()
	stand(s.camps[0][0]+Vector2(16,0))
	step(.4)
	var a: int = s.first
	assert(g.foes.has(a) and g.foes.has(a+1) and g.foes[a].mate==a+1 and g.foes[a+1].mate==a)
	slay(a)
	assert(not g.foes.has(a) and s.sunk.size()==1)
	step(.2)
	assert(s.scene.embers.any(func(n): return n.visible))
	step(6.2)
	assert(g.foes.has(a) and s.sunk.is_empty() and g.foes[a].hauled==1)
	slay(a)
	slay(a+1)
	step(.1)
	assert(s.sunk.is_empty() and s.rests.get(a,0.)>300. and s.rests.get(a+1,0.)>300.)
	empty()
	# The Smemora.
	stand(s.arena+Vector2(-11,0))
	step(.2)
	assert(g.panel)
	press("Preparati")
	step(.3)
	var boss: int = s.first+s.BOSS
	assert(g.foes.has(boss) and s.lamps==15)
	s.breath = .01
	s.fight(g,.05,g.foes[boss],s.from_middle(g))
	assert(s.bits(s.lamps)==3)
	s.lamps = 0
	g.health = 4
	for i in 200:
		s.fight(g,.03,g.foes[boss],s.arena)
	assert(g.health==1)
	g.health = 100
	for i in 4:
		g.hero.position = s.spot(s.scene.lamp_at(i).move_toward(s.arena,1.8))
		act("Accendi")
	assert(s.lamps==15)
	g.remaining[boss] = g.foes[boss].vital/3
	step(1.)
	assert(g.foes[boss].called)
	g.health = 100
	slay(boss)
