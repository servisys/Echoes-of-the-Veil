extends SceneTree

# Every story of every living land made of data, played from the first word to
# the last through the button and the pages a player has: once for each answer
# a page offers. Then the stronghold by each of its ways, its return, what
# happens by chance, the save, and a journey of before.
# "-- --land=cenere" for one land only, "--part=n" of 0 to 3 to run them side by
# side: the first answers and all that follows, the second, the third, classes.
var g
var bad := []
var life
var tales

func _initialize():
	run.call_deferred()

func check(ok: bool,text: String):
	if not ok:
		bad.append(text)
		print("  - ",life.id if life else "",": ",text)

# Somebody whom no story of the land is reserved for.
func begin(id: String,trade:="",keep:=""):
	if trade=="":
		trade = "guerriero" if id=="monte" else "mago"
	if g:
		g.file = ""
		await process_frame
		g.free()
	g = preload("res://world.tscn").instantiate()
	g.file = keep if keep else "user://contrade-storie-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame
	if keep=="":
		g.path.choose(trade)
		g.land.road.rehearse(g,id+"viva")
	g.duel.welcomed = true
	g.duel.briefed = true
	g.refresh()
	g.close()
	life = g.vite.called(id)
	tales = life.tales
	steps(.5)

func steps(time: float):
	for i in int(time*20.):
		g.health = 100
		g.duel.grown_to = 99
		g._physics_process(.05)

# The road is walked by somebody else: here only the stories matter.
func go(p: Vector2):
	for key in g.foes.keys():
		if key<life.first+400 or (key>=life.first+600 and key<life.first+700) or key>=life.first+900:
			g.land.road.remove(g,key)
	for one in life.ROLL:
		if one[0]<600:
			life.clock.rests[life.first+one[0]] = maxf(life.clock.rests.get(life.first+one[0],0.),900.)
	if life.has_method("realm"):
		for c in life.realm(g).camps.size():
			for i in 6:
				life.realm(g).rests[life.realm(g).first+c*10+i] = 900.
	for c in g.lands.CAMPS.size()+g.lands.LAIRS.size():
		for i in 6:
			g.lands.rests[g.lands.base(c)+i] = 900.
	life.next_event = 999.
	g.health = 100
	g.hero.position = life.at(p)
	steps(.6)

func answers() -> Array:
	return g.panel.find_children("*","Button",true,false) if g.panel else []

func kill(from: int,to: int):
	for i in 60:
		var keys: Array = g.foes.keys().filter(func(k): return k>=from and k<to)
		if keys.is_empty():
			return
		var foe = g.foes[keys[0]]
		g.foes.erase(keys[0])
		g.remaining.erase(keys[0])
		g.land.road.fell(g,keys[0],foe)
		steps(.2)

func meet(id: String,title: String):
	g.close()
	steps(.3)
	go(life.folk.spot(id)+Vector2(.8,.8))
	go(life.folk.spot(id)+Vector2(.6,.6))
	if life.folk.at_hand(g)!=id:
		# Whoever was walking may have moved on.
		steps(6.)
		go(life.folk.spot(id)+Vector2(.5,.5))
	check(life.folk.at_hand(g)==id,"%s non è dove dice la guida (%s, %s)"%[id,life.folk.at_hand(g),life.folk.state[id].place])
	life.folk.talk(g,id)
	for row in tales.speech(g,id).rows:
		if row[0]==title:
			row[1].call()
			return
	check(false,"%s non parla di «%s»"%[id,title])

# One story, always the same answer number. How many answers there were.
func play(id: String,choice: int,way:=0) -> int:
	var one: Dictionary = tales.TALES[id]
	var most := 1
	if one.giver:
		check(tales.news(g,one.giver)=="!" or tales.offered(g,id,one.giver),"%s non offre «%s»"%[one.giver,one.title])
		meet(one.giver,one.title)
		tales.begin(g,id)
	check(tales.at(id)>0 and tales.tracked==id,"«%s» non comincia"%one.title)
	var was := -1
	for turn in 60:
		if tales.at(id)==tales.DONE:
			break
		var s: Dictionary = tales.step(id)
		was = tales.at(id)
		if s.get("if",""):
			for h in [22.,12.]:
				# The hours belong to the world, the land only reads them.
				g.viva.clock.hour = h
				life.clock.hour = h
				if life.holds(s["if"]):
					break
		var p: Dictionary = tales.plan(g,id)
		check(p.help!="" and (p.has("who") or p.travel!=""),"«%s» %d non dice che cosa fare"%[one.title,was])
		var told = tales.guide(g,g.quest)
		check(told!=null,"«%s» %d non guida"%[one.title,was])
		if s.has("who") or s.has("talk"):
			var who: String = p.who
			meet(who,one.title)
			most = maxi(most,reply(id,choice))
		elif s.has("read"):
			touch(s.read)
			most = maxi(most,reply(id,choice))
		elif s.has("seek"):
			for i in 3:
				touch(s.seek[i])
		elif s.has("puzzle"):
			if s.order[0]!=0:
				touch(s.puzzle[0])
				check(tales.at(id)==was and tales.done_.get(id,0)==0,"«%s»: l’ordine sbagliato passa"%one.title)
			for i in s.order:
				touch(s.puzzle[i])
		elif s.has("quiet"):
			touch(s.quiet)
		elif s.has("race") or s.has("stand") or s.has("follow"):
			trial(id,s)
		elif s.has("fight"):
			touch([s.at,s.verb])
			var base: int = life.first+tales.keys(id)
			check(tales.engaged(g,id),"«%s»: non viene nessuno"%one.title)
			for w in s.fight.size():
				if s.has("boss") and w==s.fight.size()-1:
					lead(one,s,base)
				kill(base,base+16)
				steps(5.5)
		elif s.has("ways"):
			if way<=0 or s.ways.is_empty():
				take_by_force()
			elif way==1:
				for q in life.FORT.stores:
					touch([q,life.FORT.verb],3.)
				check(life.camp==life.WEAK,"le tre scorte non indeboliscono")
				take_by_force()
			else:
				for w in 6:
					var spots: Array = tales.places(g,id)
					if spots.is_empty() or tales.at(id)!=was:
						break
					touch(spots[0])
					g.close()
				check(life.camp==life.FREED,"la terza strada non libera")
		g.close()
		if s.get("if",""):
			g.viva.clock.hour = 12.
		steps(.3)
		if tales.at(id)==was:
			check(false,"«%s» si ferma al passo %d"%[one.title,was])
			return most
	check(tales.at(id)==tales.DONE,"«%s» non finisce"%one.title)
	return most

# Who leads a great story has blows, words and a level of its own.
func lead(one: Dictionary,s: Dictionary,base: int):
	var boss = null
	for key in range(base,base+16):
		if g.foes.has(key) and g.foes[key].breed==life.Foe.OFFICER:
			boss = g.foes[key]
	check(boss!=null and boss.rules==s.boss,"«%s»: manca chi comanda"%one.title)
	if boss==null:
		return
	check(boss.rank>=one.level,"%s è di livello %d"%[boss.name_,boss.rank])
	check(s.boss.blows.any(func(b): return b[5]),"%s non resta mai scoperto"%boss.name_)
	for b in s.boss.blows+s.boss.second.get("blows",[]):
		check(b.size()>=7 and b[6]!="" and b[4]>=.9,"%s ha un colpo senza parole"%boss.name_)

# Against time, holding a place, in company: first losing, then as asked.
func trial(id: String,s: Dictionary):
	var kind: String = "race" if s.has("race") else ("stand" if s.has("stand") else "follow")
	var title: String = tales.TALES[id].title
	var base: int = life.first+tales.keys(id)
	var was: int = tales.at(id)
	touch(s[kind])
	check(tales.trial.get("id","")==id,"«%s»: la prova non comincia"%title)
	if kind=="race":
		steps(s.time+1.)
	else:
		g.hero.position = life.at(s[kind][0]+Vector2(50,0) if s[kind][0].x<0. else s[kind][0]-Vector2(50,0))
		steps(1.)
	check(tales.at(id)==was and tales.trial.is_empty(),"«%s»: la prova persa non si ferma"%title)
	touch(s[kind])
	var clock := 0.
	match kind:
		"race":
			# Along the ground, no faster than somebody on foot in a hurry.
			for p in s.gates:
				while clock<s.time+2. and life.flat(g.hero.position).distance_to(p)>s.get("reach",3.2)-.3:
					var here: Vector3 = g.hero.position
					var next: Vector3 = g.land.walkable(here,here+(life.at(p)-here).normalized()*5.4*1.2*.05)
					g.hero.position = next
					clock += .05
					steps(.05)
			check(tales.at(id)!=was,"«%s»: non si arriva in tempo (%.0f s su %.0f)"%[title,clock,s.time])
		"stand":
			while tales.at(id)==was and clock<150.:
				g.hero.position = life.at(s.stand[0]+Vector2(.6,.6))
				steps(.5)
				clock += .5
				if int(clock*2.)%12==0:
					kill(base,base+16)
			check(clock>=s.time*.6,"«%s»: la difesa finisce subito"%title)
		"follow":
			while tales.at(id)==was and clock<200.:
				var to: Vector2 = tales.trial.get("at",s.follow[0])
				var there: Vector3 = life.at(to+Vector2(.8,.8))
				check(g.land.walkable(there,there).distance_to(there)<2.5,"«%s»: non si cammina a %s"%[title,to])
				g.hero.position = g.land.walkable(there,there)
				steps(.5)
				clock += .5
				if int(clock*2.)%6==0:
					kill(base,base+16)
	check(tales.at(id)!=was,"«%s»: la prova non si supera (%.0f s)"%[title,clock])

# In front of the stronghold, where one is when they are seen standing there.
func before_fort():
	for i in 16:
		var p: Vector2 = life.FORT.at+Vector2.RIGHT.rotated(i*TAU/16.)*26.
		var a: Vector3 = life.at(p)
		if g.land.walkable(a,a).distance_to(a)<.3 and life.within(a):
			go(p)
			return

func take_by_force():
	before_fort()
	life.clock.forget(life.first,life.first+99)
	for i in 30:
		life.landing = 1.5
		life.last = g.hero.position
		steps(.2)
		if g.foes.has(life.first):
			break
	check(g.foes.has(life.first),"chi comanda la fortezza non c’è")
	kill(life.first,life.first+1)
	steps(.5)
	check(life.camp==life.FREED,"battuto il capo, la fortezza non è libera")

func touch(spot: Array,_reach:=2.):
	g.close()
	var word := ""
	for away in [Vector2(.3,.3),Vector2(1.1,0),Vector2(-1.1,0),Vector2(0,1.3),Vector2(0,-1.3),Vector2(1.9,0),Vector2(0,2.1),Vector2(-1.9,0),Vector2(0,-2.1)]:
		go(spot[0]+away)
		word = life.verb(g)
		if word==spot[1]:
			break
	check(word==spot[1],"a %s il pulsante dice «%s», non «%s»"%[spot[0],word,spot[1]])
	life.interact(g,false)

# Presses the answer with that number, or the last there is.
func reply(id: String,choice: int) -> int:
	var list := answers()
	if list.is_empty():
		check(false,"nessuna pagina per "+id)
		return 1
	var rows := list.filter(func(b): return not b.text.begins_with("Chiudi"))
	rows[mini(choice,rows.size()-1)].pressed.emit()
	return rows.size()

# The great stories: heard of before their level, given from there on, worth a
# good part of a level each.
func grown(list: Array,k: int):
	for id in list:
		var one: Dictionary = tales.TALES[id]
		check(one.has("soon") and one.level<=40,"«%s» non dice quando"%one.title)
		if g.path.level()<one.level:
			check(not tales.offered(g,id,one.giver),"«%s» comincia prima del livello %d"%[one.title,one.level])
			if tales.ready_for(g,id):
				var rows: Array = tales.speech(g,one.giver).rows.filter(func(r): return r[0].begins_with(one.title))
				check(rows.size()==1 and "livello" in rows[0][0],"nessuno parla di «%s» a chi è troppo giovane"%one.title)
	for id in list:
		var one: Dictionary = tales.TALES[id]
		g.path.grow_to(one.level)
		check(tales.ready_for(g,id),"non si arriva a «%s»"%one.title)
		if id=="palude_ospite" and k==2:
			# Whoever followed the thread through every land has one answer more.
			for one_ in [["mare","passeggero"],["largo","numero_sette"],["alba","compleanno"],["nevi","voce_sola"]]:
				g.vite.called(one_[0]).mark(one_[1])
		var had: int = g.path.xp()
		var full: int = g.path.THRESHOLDS[one.level]-g.path.THRESHOLDS[one.level-1]
		play(id,k)
		var gain: int = g.path.xp()-had
		check(id!="palude_ospite" or k!=2 or life.has("ospite_tavola"),"nessuno chiama tutti a tavola")
		check(gain>full*.35 and gain<full*1.1,"«%s» vale %d su %d"%[one.title,gain,full])

func chances():
	for id in life.EVENTS:
		var e: Dictionary = life.EVENTS[id]
		if e.kind!="air":
			go(e.at[0]+Vector2(0,1.))
			# From where one could have heard it.
			var far: Vector2 = life.hearth if e.at[0].distance_to(life.hearth)>50. else life.FORT.at
			g.hero.position = life.at(far)
			steps(.3)
		var word: String = e.get("if","")
		if e.kind=="lost" and word.begins_with("-") and life.has(word.substr(1)):
			# Whoever gets lost here has grown since: as it was before that.
			life.flags.erase(word.substr(1))
			life.folk.refresh(g)
		life.start_event(g,id)
		check(life.event==id,"%s non comincia"%id)
		match e.kind:
			"foes":
				kill(life.first+300,life.first+400)
				steps(.3)
				check(life.event=="","%s non finisce"%id)
			"lost":
				var from := Vector2(life.event_at)
				g.hero.position = life.at(from+Vector2(.8,.8))
				steps(1.2)
				check(life.verb(g)=="Accompagna","chi si è perso non si trova: "+life.verb(g))
				life.interact(g,false)
				g.close()
				for i in 200:
					var way: Vector2 = e.home-life.flat(g.hero.position)
					if way.length()<4. or life.event=="":
						break
					if life.id=="arcipelago" and way.length()>12.:
						# Among islands one goes home where the arrow says, not across the sea.
						var home: Vector3 = life.at(e.home)
						way = life.flat(life.realm(g).terra.way(g.hero.position,home))-life.flat(g.hero.position)
					if life.has_method("lead"):
						# Nor through the dunes, where new ground lies round the old.
						way = life.flat(life.lead(g,life.at(e.home)))-life.flat(g.hero.position)
					g.hero.position = life.at(life.flat(g.hero.position)+way.limit_length(1.5))
					steps(.4)
				check(life.event=="" and life.holds("+"+e.good.mark[0]),"chi si è perso non torna a casa")
			"air":
				if id=="minuti":
					# Every one of them can be reached, and all give the reward.
					var had: int = g.satchel.coins
					for one in life.loose.duplicate():
						g.hero.position = life.at(one[0])
						steps(.1)
					check(life.event=="" and g.satchel.coins>had,"i minuti non si raccolgono tutti")
					continue
				if id=="lume":
					var led: float = 0.
					while life.event==id and led<120.:
						g.hero.position = life.at(life.event_at)
						steps(.5)
						led += .5
					check(life.event=="" and led<120.,"la luce non arriva da nessuna parte")
					continue
				life.event_left = .1
				steps(.4)
				check(life.event=="","%s non passa"%id)

func run():
	var only := ""
	var part := -1
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--land="):
			only = a.get_slice("=",1)
		if a.begins_with("--part="):
			part = a.get_slice("=",1).to_int()
	for script in preload("res://contrade.gd").LANDS:
		var name_: String = script.new().id
		if only and name_!=only:
			continue
		await begin(name_)
		var by_trade := {}
		for id in tales.TALES:
			var one: Dictionary = tales.TALES[id]
			if one.has("trade"):
				by_trade[one.trade] = id
				check(not tales.offered(g,id,one.giver),"«%s» è offerta a tutti"%one.title)
		var usual: Array = tales.TALES.keys().filter(func(t): return not tales.TALES[t].has("trade") and tales.TALES[t].giver!="" and not tales.TALES[t].has("level"))
		var great: Array = tales.TALES.keys().filter(func(t): return tales.TALES[t].has("level"))
		var most := 1
		var k := 0
		while k<maxi(3,most):
			if part>=0 and k!=part:
				k += 1
				continue
			if k:
				await begin(name_)
			var left := usual.duplicate()
			for turn in 12:
				for id in left.duplicate():
					if tales.ready_for(g,id):
						left.erase(id)
						most = maxi(most,play(id,k,k))
			check(left.is_empty(),"non si arriva a %s"%[left])
			if great:
				grown(great,k)
				for id in great:
					most = maxi(most,2)
			if k==0:
				# It is built again, then they come back; beaten, all is well.
				g.hero.position = life.at(life.hearth)
				life.since = life.FORT.build+1.
				steps(1.2)
				check(life.camp==life.REBUILT,"non si ricostruisce")
				life.since = life.lasting+1.
				steps(2.4)
				check(life.camp==life.THREATENED and tales.at(life.FORT.again)==1,"nessuno minaccia più la fortezza")
				g.save()
				var file: String = g.file
				await begin(name_,"",file)
				check(life.camp==life.THREATENED and tales.at(usual[0])==tales.DONE,"la regione non ricorda")
				before_fort()
				for i in 60:
					life.landing = 1.5
					life.last = g.hero.position
					steps(.2)
					kill(life.first+600,life.first+700)
					if life.camp==life.REBUILT:
						break
				steps(1.2)
				check(life.camp==life.REBUILT and life.defended==1 and tales.at(life.FORT.again)==0,"la difesa non finisce (%s, %d, %d, %s, %s, %s, %s)"%[life.camp,life.defended,tales.at(life.FORT.again),g.foes.keys(),life.clock.rests.keys(),life.inside,life.calm(g)])
				chances()
				# Hidden places, herbs, whoever sells and lets one sleep.
				for one in life.HIDDEN:
					touch([one[1],one[2]])
				check(life.found==(1<<life.HIDDEN.size())-1,"non tutti i luoghi si trovano")
				touch([life.HERBS[0],"Raccogli"])
				check(life.herbs>0,"le erbe non si raccolgono")
				for who in life.folk.words.SERVICES:
					life.folk.services(g,who)
				for who in life.folk.PEOPLE:
					for n in 14:
						life.clock.days = n
						check(life.folk.line(g,who)!="",who+" non dice niente")
				# Out to a file and back: nothing that the roster would refuse.
				var out: ConfigFile = g.snapshot()
				out.set_value("who","name","Prova")
				var back = preload("res://heroes.gd").inspect(preload("res://heroes.gd").encode(out),g.snapshot())
				check(back is ConfigFile and str(back.get_value("vita_"+name_,"tales",{}))==str(out.get_value("vita_"+name_,"tales",{})),"l’esportazione perde la regione")
			k += 1
		if part>=0 and part!=3:
			continue
		for trade in by_trade:
			var n := 1
			var i := 0
			while i<n:
				await begin(name_,trade)
				n = maxi(n,play(by_trade[trade],i))
				i += 1
		# A journey of before has nothing of this, and starts from the beginning.
		await begin(name_)
		var old: ConfigFile = g.snapshot()
		old.erase_section("vita_"+name_)
		life.camp = life.REBUILT
		life.restore(old)
		check(life.camp==life.HELD and life.flags.is_empty() and life.esteem==0,"un viaggio di prima non comincia da capo")
		for wrong in ["x",12,{"a":1},[1,2]]:
			for key in ["camp","flags","tales","clock","since","esteem"]:
				old.set_value("vita_"+name_,key,wrong)
			life.restore(old)
			steps(.2)
	g.file = ""
	await process_frame
	g.free()
	for i in 3:
		await process_frame
	print("PASS contrade_storie" if bad.is_empty() else "FAILED contrade_storie %d"%bad.size())
	quit(0 if bad.is_empty() else 1)
