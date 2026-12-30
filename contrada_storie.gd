extends "res://storie.gd"

# Stories written as data. A story of STORIES is a title, who gives it (giver,
# offer, yes, "if" it waits for something, "trade" for one class only) and its
# "steps", in order. What a step asks is said by the word it contains:
#
# who      talk to somebody: say, choices (or yes). "talk" instead of it when
#          two people can answer: {who: {say, choices}}.
# seek     three things to look at, in any order: [place, button, words]. The
#          last one says "won".
# read     one place with a page: [place, button], say, choices.
# puzzle   things to touch in the order of "order": [place, button]. "lost"
#          when wrong, "hint" after two mistakes.
# fight    waves of enemies called at "at" (button "verb"), coming from
#          "from": each wave as contrada.gd company(). "hold": they come for
#          the place, not for the hero. "again" between waves, "won" after.
# ways     the stronghold must become free, by strength or by one of these
#          places: [place, button, condition, effects, words].
# quiet    [place, button] to reach unseen while the guards go round
#          ("rounds": who, places, seconds). Being caught is a walk back.
#
# Every step has "help" (what the screen explains) and "travel". A choice is
# {row, fx, then, to, end, if}: fx as contrada.gd apply(), then the answer,
# "to" the step it leads to, "end" what one is given: coins, fame, love and
# whether something is found. "skip": a condition that jumps the step.
const SPAN := 16
const FROM := 400
var order_ := []
var meet := {}
# Of the moment: waves already called, seconds to the next one, things touched.
var wave := {}
var lull := {}
var done_ := {}
var wrong := {}
var suspicion := 0.
var caught := 0.
var wake := 0.

func read(words,id: String,first: int):
	TALES = words.STORIES
	meet = words.MEET
	order_ = TALES.keys()
	prefix = "Vita"+id.capitalize()
	from_key = first
	to_key = first+999

func fresh():
	wave = {}
	lull = {}
	done_ = {}
	wrong = {}
	suspicion = 0.

func place(p: Vector2) -> Vector3:
	return viva.at(p)

func flat(p: Vector3) -> Vector2:
	return viva.flat(p)

func middle() -> Vector2:
	return viva.hearth

func step(id: String) -> Dictionary:
	var n := at(id)
	return TALES[id].steps[n-1] if n>0 and n<=TALES[id].steps.size() else {}

func go(g,id: String,to: int):
	wave.erase(id)
	lull.erase(id)
	done_.erase(id)
	var steps: Array = TALES[id].steps
	while to<=steps.size() and steps[to-1].has("skip") and viva.holds(steps[to-1].skip):
		to += 1
	super(g,id,DONE if to>steps.size() else to)

func keys(id: String) -> int:
	return FROM+order_.find(id)*SPAN

func engaged(g,id: String) -> bool:
	return lull.get(id,0.)>0. or viva.standing_from(g,keys(id),keys(id)+SPAN)

func plan(g,id: String) -> Dictionary:
	var s := step(id)
	if s.is_empty():
		return {}
	var p := {"help":viva.choose(s.help),"travel":viva.choose(s.get("travel","")),"spots":[]}
	var open_: bool = viva.holds(s.get("if",""))
	if s.has("who"):
		p.who = viva.choose(s.who)
	elif s.has("talk"):
		p.who = s.talk.keys()[0]
		if s.talk.size()>1:
			p.also = s.talk.keys()[1]
	elif s.has("seek"):
		p.tally = true
		for i in s.seek.size():
			p.spots.append([s.seek[i][0],s.seek[i][1],look.bind(g,id,i),i,2.8])
	elif s.has("read"):
		p.spots = [[s.read[0],s.read[1],show_page.bind(g,id),-1,s.get("reach",3.2)]]
	elif s.has("puzzle"):
		var lit: int = done_.get(id,0)
		for i in s.puzzle.size():
			if not lit&(1<<i):
				p.spots.append([s.puzzle[i][0],s.puzzle[i][1],touch.bind(g,id,i),-1,2.2])
		p.count = "%d/%d"%[bits(lit),s.puzzle.size()]
		p.goal = s.puzzle[0][0]
		p.any = true
		if wrong.get(id,0)>1:
			p.help += " "+s.hint
	elif s.has("fight"):
		p.fight = true
		p.goal = s.at
		if s.fight.size()>1:
			p.count = "ondata %d di %d"%[maxi(1,wave.get(id,0)),s.fight.size()]
		if not engaged(g,id):
			p.spots = [[s.at,s.verb,call_wave.bind(g,id,0),-1,4.]]
	elif s.has("ways"):
		p.fight = true
		p.free = true
		p.goal = viva.FORT.at
		for one in s.ways:
			if viva.holds(one[2]):
				p.spots.append([one[0],one[1],take_way.bind(g,id,one),-1,3.])
		if viva.burnt and viva.camp==viva.HELD:
			p.count = "%s %d/3"%[viva.FORT.count,bits(viva.burnt)]
	elif s.has("quiet"):
		p.goal = s.quiet[0]
		p.spots = [[s.quiet[0],s.quiet[1],taken.bind(g,id),-1,1.9]]
		if suspicion>0.:
			p.count = "sospetto %d%%"%int(suspicion*100.)
	if s.has("goal"):
		p.goal = s.goal
	if not open_:
		p.goal = p.get("goal",p.spots[0][0] if p.spots else middle())
		p.spots = []
		p.travel = s.get("wait","Aspetta")
	return p

func grabs(word: String) -> bool:
	for id in order_:
		if active(id):
			for one in step(id).get("ways",[]):
				if one[1]==word:
					return true
	return false

func ready_for(_g,id: String) -> bool:
	return viva.holds(TALES[id].get("if",""))

# ----------------------------------------------------------- talking to people

func summons(_g,who: String) -> String:
	for id in order_:
		if active(id) and step(id).has("quiet") and viva.holds(step(id).get("if","")):
			for one in step(id).rounds:
				if one[0]==who:
					return one[1][int(viva.folk.clock/one[2])%one[1].size()]
	# Who is needed waits outside at any hour, so that no story stops at night.
	if viva.clock.between(20.5,7.5) and meet.has(who):
		for id in order_:
			if active(id) and waits(_g,id,who):
				return meet[who]
	return ""

func offer(g,id: String):
	var one: Dictionary = TALES[id]
	page(g,viva.folk.head(one.giver),viva.choose(one.offer),[[one.get("yes","Ci penso io"),begin.bind(g,id)],["Non ora",g.close]])

func answer(g,id: String,who: String):
	var s := step(id)
	turn_page(g,id,viva.folk.head(who),s.talk[who] if s.has("talk") else s)

func show_page(g,id: String):
	turn_page(g,id,step(id).get("head",TALES[id].title).to_upper(),step(id))

func turn_page(g,id: String,head: String,s: Dictionary):
	var rows := []
	for c in s.get("choices",[]):
		if viva.holds(c.get("if","")):
			rows.append([c.row,take.bind(g,id,head,c)])
	if rows.is_empty():
		rows.append([s.get("yes","Va bene"),take.bind(g,id,head,s)])
	page(g,head,viva.choose(s.say),rows)

func take(g,id: String,head: String,c: Dictionary):
	g.close()
	if c.get("stay",false):
		return
	var gain: String = viva.apply(g,c.get("fx",{}))
	if c.has("end"):
		var paid := reward(g,c.end[0],c.end[1],c.end[2],c.end[3])
		gain = paid+(" • "+gain if gain else "")
	go(g,id,c.get("to",at(id)+1))
	if c.has("then"):
		page(g,head,viva.choose(c.then)+("\n\n"+gain if gain else ""),[[c.get("bye","Vado"),g.close]])
	elif gain:
		g.say(gain)

# ------------------------------------------------------ things done on the way

func look(g,id: String,i: int):
	var s := step(id)
	viva.apply(g,s.get("each",{}))
	if see(g,id,i,s.seek[i][2]):
		viva.apply(g,s.get("fx",{}))
		go(g,id,at(id)+1)
		g.say(s.seek[i][2]+"   "+s.won)

func touch(g,id: String,i: int):
	var s := step(id)
	var lit: int = done_.get(id,0)
	if s.order[bits(lit)]!=i:
		done_[id] = 0
		wrong[id] = wrong.get(id,0)+1
		g.health = maxi(1,g.health-6)
		Foley.play(g.land,"echo",-2.,.4)
		g.say(s.lost)
		return
	done_[id] = lit|1<<i
	Foley.play(g.land,s.get("sound","bell"),-4.,.8+.15*bits(done_[id]))
	if bits(done_[id])==s.puzzle.size():
		viva.apply(g,s.get("fx",{}))
		g.say(s.won)
		go(g,id,at(id)+1)
	else:
		g.say(s.puzzle[i][2] if s.puzzle[i].size()>2 else "%d di %d"%[bits(done_[id]),s.puzzle.size()])

func call_wave(g,id: String,n: int):
	var s := step(id)
	wave[id] = n+1
	g.say(s.call if n==0 else s.again)
	Foley.play(g.land,s.get("sound","bell"),-3.,s.get("pitch",.6))
	viva.company(g,keys(id),s.fight[n],s.get("from",s.at),true)
	if s.get("hold",false):
		for i in s.fight[n].size():
			var foe = g.foes[viva.first+keys(id)+i]
			foe.post = viva.at(s.at+Vector2(i%2*2.-1.,i*1.2))
			foe.leash = 80.

func take_way(g,id: String,one: Array):
	var gain: String = viva.apply(g,one[3])
	Foley.play(g.land,"cloth",-3.,.8)
	if one[3].has("free"):
		page(g,viva.FORT.name.to_upper(),one[4],[["Ce l’hai fatta",g.close]])
	else:
		g.say(one[4]+("   "+gain if gain else ""))
	g.save.call_deferred()

# Whichever way the stronghold became free, seen by the stories.
func freed(g):
	for id in order_:
		if active(id) and step(id).has("ways"):
			g.say(step(id).won)
			go(g,id,at(id)+1)

func taken(g,id: String):
	var s := step(id)
	suspicion = 0.
	g.path.renown += 1
	Foley.play(g.land,"cloth",-6.,1.2)
	viva.apply(g,s.get("fx",{}))
	g.say(s.won)
	go(g,id,at(id)+1)

func fell(g,n: int,_foe):
	for id in order_:
		if n<keys(id) or n>=keys(id)+SPAN or not active(id) or not step(id).has("fight") or engaged(g,id):
			continue
		var s := step(id)
		if wave.get(id,1)<s.fight.size():
			lull[id] = 5.
			g.say("Un momento di respiro • Ne arrivano altri")
		else:
			g.say(s.won)
			viva.apply(g,s.get("fx",{}))
			go(g,id,at(id)+1)

# --------------------------------------------------------------- every frame

func tick(g,dt: float):
	wake -= dt
	if wake<=0.:
		wake = 1.
		# The defence of the stronghold enters the diary by itself.
		var id: String = viva.FORT.again
		var wanted: bool = viva.camp==viva.THREATENED
		if wanted!=active(id):
			stage[id] = 1 if wanted else 0
			if not wanted and tracked==id:
				tracked = ""
	var sneaking := false
	for id in order_:
		if not active(id):
			continue
		var s := step(id)
		if lull.get(id,0.)>0.:
			lull[id] -= dt
			if lull[id]<=0.:
				call_wave(g,id,wave[id])
		elif wave.has(id) and s.has("fight") and not engaged(g,id):
			# Left halfway, or beaten: it waits, nothing is lost.
			wave.erase(id)
		if s.has("quiet") and viva.holds(s.get("if","")):
			sneaking = true
			sneak(g,dt,s)
	if not sneaking:
		suspicion = 0.

# How much the guards have noticed. Standing still, the dark, the mist and
# their backs help; nobody ever fights: whoever is seen is sent away.
func sneak(g,dt: float,s: Dictionary):
	caught = maxf(0.,caught-dt)
	var here := flat(g.hero.position)
	var most := 0.
	if here.distance_to(s.quiet[0])<s.get("wide",16.):
		for one in s.rounds:
			if not viva.folk.shown(one[0]):
				continue
			var way: Vector2 = here-viva.folk.spot(one[0])
			var gap := way.length()
			if gap>9.5:
				continue
			var ahead: Vector3 = -viva.folk.actors[one[0]].global_basis.z
			if Vector2(ahead.x,ahead.z).normalized().dot(way.normalized())>.2 or gap<2.2:
				most = maxf(most,(1.-gap/11.)*g.viva.cover(g))
	suspicion = clampf(suspicion+(most*.62*dt if most>0. else -.22*dt),0.,1.)
	if suspicion>=1. and caught<=0.:
		caught = 6.
		suspicion = 0.
		viva.praise(-1)
		g.hero.position = viva.at(s.out)
		g.say(s.lost)
