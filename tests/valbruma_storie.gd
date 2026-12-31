extends SceneTree

# The six chains and the three class quests of living Valbruma, played from
# the first word to the last through the same button the player has: whoever
# is near is spoken to, whatever is marked is touched, whoever is to be faced
# falls. Each run is a new character with a region of its own.
const T = preload("res://valbruma_terra.gd")
var g
var bad := []

func _initialize():
	run.call_deferred()

func check(ok: bool,text: String):
	if not ok:
		bad.append(text)
		print("  - ",text)

func begin(who: String):
	if g:
		g.file = ""
		await process_frame
		g.free()
	g = preload("res://world.tscn").instantiate()
	g.file = "user://viva-storie-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame
	g.path.choose(who)
	g.land.road.rehearse(g,"valbruma")
	g.duel.welcomed = true
	g.viva.clock.hour = 9.
	g.refresh()
	g.close()
	steps(2.)

func steps(time: float):
	for i in int(time*20.):
		g._physics_process(.05)

# The road is walked by somebody else: here only the stories matter.
func go(p: Vector2):
	for key in g.foes.keys():
		if key<10300 or key>=11000:
			g.land.road.remove(g,key)
	for one in g.viva.ROLL:
		if one[0]<10600:
			g.viva.clock.rests[one[0]] = maxf(g.viva.clock.rests.get(one[0],0.),900.)
	for c in range(5,11):
		for i in 6:
			g.lands.rests[7000+c*10+i] = 900.
	g.health = 100
	g.hero.position = g.viva.scene.at(p)
	steps(.8)

# The words on the button must be there, then it is pressed.
func touch(p: Vector2,word:=""):
	go(p)
	check(word=="" or g.viva.verb(g)==word,"a %s il pulsante dice «%s», non «%s»"%[p,g.viva.verb(g),word])
	g.viva.interact(g,false)

func answer(i: int) -> bool:
	if not g.panel:
		check(false,"nessuna pagina aperta")
		return false
	var buttons: Array = g.panel.find_children("*","Button",true,false)
	if i>=buttons.size():
		check(false,"manca la risposta %d"%i)
		return false
	buttons[i].pressed.emit()
	return true

func talk(id: String,tale: String):
	var v = g.viva
	g.close()
	v.next_event = 999.
	steps(.6)
	go(v.folk.spot(id)+Vector2(.9,.9))
	# Whoever was walking may have moved on.
	go(v.folk.spot(id)+Vector2(.7,.7))
	check(v.folk.at_hand(g)==id,"%s non è dove dice la guida (%s, %s)"%[id,v.folk.at_hand(g),v.folk.state[id].place])
	v.folk.talk(g,id)
	var rows: Array = v.tales.speech(g,id).rows
	for i in rows.size():
		if rows[i][0]==v.tales.TALES[tale].title:
			answer(i)
			return
	check(false,"%s non parla di %s (stadio %d)"%[id,tale,v.tales.at(tale)])

func kill(from: int,to: int):
	for i in 40:
		var keys: Array = g.foes.keys().filter(func(k): return k>=from and k<=to)
		if keys.is_empty():
			return
		var foe = g.foes[keys[0]]
		g.foes.erase(keys[0])
		g.remaining.erase(keys[0])
		g.land.road.fell(g,keys[0],foe)
		steps(.3)

func led(what: String):
	check(g.viva.tales.tracked==what,"la guida non segue "+what)
	g.quest.update(g) if g.quest.has_method("update") else null

func night_chain(how: int):
	var t = g.viva.tales
	check(t.news(g,"rosalba")=="!","Rosalba non offre niente")
	talk("rosalba","notte")
	answer(0)
	check(t.at("notte")==1,"la prima missione non comincia")
	led("notte")
	for s in t.places(g,"notte"):
		touch(s[0],"Osserva")
	check(t.at("notte")==2,"tre tracce non bastano")
	talk("duilio","notte")
	answer(how%2)
	g.close()
	steps(1.)
	talk("ennio","notte")
	answer(how)
	check(t.at("notte")==4,"la scelta su Ennio non conta")
	talk("rosalba","notte")
	check(t.at("notte")==t.DONE,"la prima catena non finisce")
	g.close()

func custom_house(how: String):
	var v = g.viva
	var t = v.tales
	talk("nives","dogana")
	answer(0)
	touch(T.SPY,"Osserva")
	g.close()
	check(t.at("dogana")==2,"l’altura non basta")
	match how:
		"forza":
			v.summon(g,10000,v.Foe.OFFICER,T.CAMP)
			kill(10000,10000)
			await process_frame
		"scorte":
			for i in 3:
				touch(T.STORES[i],"Brucia")
			check(v.camp==v.WEAK,"senza scorte la Dogana non è indebolita")
			check(v.clock.rests[10003]>=v.Living.NEVER and v.clock.rests[10012]>=v.Living.NEVER and not v.clock.vacant(10012),"nessuno ha lasciato la Dogana")
			v.summon(g,10000,v.Foe.OFFICER,T.CAMP)
			kill(10000,10000)
			await process_frame
		"carta":
			touch(t.places(g,"dogana")[0][0],"Prendi il registro")
			var who := "ennio" if v.has("ennio_nascosto") else "sabina"
			talk(who,"dogana")
			g.close()
			touch(t.NOTICE,"Appendi l’avviso")
			g.close()
			check(v.has("vidone_via") and not v.has("vidone_morto"),"Vidone doveva andarsene vivo")
	steps(.5)
	check(v.camp==v.FREED,"la Dogana non è libera ("+how+")")
	check(t.at("dogana")==4,"la storia non sa che la Dogana è libera")
	check(not v.scene.toll.visible,"le cose dei Gabellieri sono ancora lì")
	talk("nives","dogana")
	check(t.at("dogana")==t.DONE,"la seconda catena non finisce")
	g.close()

func bell(named: bool):
	var v = g.viva
	var t = v.tales
	talk("oria","campana")
	answer(0)
	touch(T.RUIN+Vector2(0,1.2),"Ascolta")
	g.close()
	for s in t.places(g,"campana"):
		touch(s[0],"Leggi")
	check(t.at("campana")==3,"tre nomi non bastano")
	touch(v.Tales.Scena.stone(1))
	check(t.lamps==0,"l’ordine sbagliato è stato accettato")
	for i in [0,2,1]:
		touch(v.Tales.Scena.stone(i))
	check(t.at("campana")==4 and g.foes.has(v.RITE),"la Quarta Voce non arriva")
	kill(v.RITE,v.RITE)
	check(t.at("campana")==5,"la Voce non si calma")
	touch(T.RUIN+Vector2(0,1.2),"Parla alla voce")
	answer(0 if named else 1)
	g.close()
	talk("oria","campana")
	check(t.at("campana")==t.DONE and v.has("voce_nome")==named,"la terza catena non finisce")
	g.close()

# The three written as data: every step by what it holds, first or last answer.
func more(last: bool):
	var v = g.viva
	var t = v.tales
	for id in t.order_:
		var one: Dictionary = t.TALES[id]
		var first: int = v.FIRST+t.keys(id)
		for s in one.steps:
			for p in s.get("seek",[])+s.get("puzzle",[])+[s.get("stand",[]),[s.get("at",Vector2.INF)]]:
				if p and p[0]!=Vector2.INF:
					var a: Vector3 = v.scene.at(p[0])
					check(a.distance_to(g.land.walkable(a,a))<.12,"%s: %s è dentro qualcosa, meglio %s"%[id,p[0],g.land.walkable(a,a)])
		v.clock.hour = 10.
		steps(1.)
		talk(one.giver,id)
		answer(0)
		check(t.at(id)==1,id+" non comincia")
		for n in one.steps.size():
			var s: Dictionary = one.steps[n]
			g.close()
			check(t.at(id)==n+1,"%s è al passo %d invece che al %d"%[id,t.at(id),n+1])
			if s.has("seek"):
				for p in s.seek:
					touch(p[0],p[1])
			elif s.has("who"):
				talk(s.who,id)
				answer(1 if last and s.has("choices") else 0)
			elif s.has("puzzle"):
				touch(s.puzzle[s.order[1]][0],s.puzzle[s.order[1]][1])
				check(t.done_.get(id,0)==0,id+": l’ordine sbagliato è stato accettato")
				for i in s.order:
					touch(s.puzzle[i][0],s.puzzle[i][1])
			elif s.has("fight"):
				touch(s.at,s.verb)
				for w in s.fight:
					check(v.standing_from(g,t.keys(id),t.keys(id)+16),id+": non arriva nessuno")
					kill(first,first+15)
					steps(6.)
			elif s.has("stand"):
				touch(s.stand[0],s.stand[1])
				var came := 0
				for i in 60:
					g.health = 100
					steps(1.)
					if v.standing_from(g,t.keys(id),t.keys(id)+16):
						came += 1
						kill(first,first+15)
					if t.trial.is_empty():
						break
				check(came>=s.waves.size(),"%s: ondate %d"%[id,came])
		check(t.at(id)==t.DONE,"%s non finisce (%d)"%[id,t.at(id)])
		check(v.has(one.steps[-1].choices[1 if last else 0].fx.mark[0]),id+": la scelta non resta")
		g.close()

func run():
	var only := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--only="):
			only = a.get_slice("=",1)
	if only in ["","negromante"]:
		await necromancer()
	if only in ["","paladino"]:
		await paladin()
	if only in ["","ladro"]:
		await thief()
	g.file = ""
	print("PASS valbruma_storie" if bad.is_empty() else "FAILED valbruma_storie %d"%bad.size())
	quit(0 if bad.is_empty() else 1)

func necromancer():
	# A necromancer takes the peaceful way through everything.
	await begin("negromante")
	var v = g.viva
	var t = v.tales
	check(not t.offered(g,"giuramento","nives") and not t.offered(g,"sigillo","sabina"),"missioni di altre classi")
	night_chain(1)
	await custom_house("carta")
	bell(true)
	talk("oria","spiriti")
	answer(0)
	for s in t.places(g,"spiriti"):
		touch(s[0],"Evoca")
	check(t.at("spiriti")==2,"i tre spiriti non bastano")
	kill(v.RITE+1,v.RITE+1)
	touch(Vector2(-40,105.4),"Parla ai tre")
	answer(1)
	g.close()
	talk("oria","spiriti")
	check(t.at("spiriti")==t.DONE and v.has("spiriti_legati"),"la missione del Negromante non finisce")
	g.close()
	more(false)
	# Time passes: they build, then somebody wants it back. Vidone is alive.
	go(Vector2(0,90))
	v.since = v.BUILD+1.
	steps(1.5)
	check(v.camp==v.REBUILT and v.scene.works.visible,"nessuno ricostruisce la Dogana")
	v.since = v.lasting+1.
	steps(2.5)
	check(v.camp==v.THREATENED and t.active("ritorno"),"nessuno minaccia di nuovo la Dogana")
	go(Vector2(84,92))
	steps(3.)
	check(g.foes.has(10600) and g.foes[10600].breed==v.Foe.OFFICER,"Vidone doveva tornare di persona")
	g.close()
	kill(10600,10699)
	await process_frame
	steps(1.)
	check(v.camp==v.REBUILT and v.defended==1 and not t.active("ritorno"),"la difesa non conta")

func paladin():
	# A paladin by force, with a prisoner to judge.
	await begin("paladino")
	var v = g.viva
	var t = v.tales
	check(v.camp==v.HELD and v.flags.is_empty() and t.stage.is_empty(),"il nuovo personaggio eredita la regione di un altro")
	night_chain(0)
	check(v.scene.gibbet.visible,"la gogna non si vede")
	await custom_house("scorte")
	bell(false)
	talk("nives","giuramento")
	answer(0)
	touch(t.OATH+Vector2(-.6,1.),"Giura")
	answer(0)
	touch(t.GATEWAY,"Tieni la porta")
	check(t.besieged(g),"nessuno attacca la porta")
	kill(v.RITE+10,v.RITE+11)
	g.health = 100
	steps(6.)
	check(t.besieged(g),"manca la seconda ondata")
	kill(v.RITE+12,v.RITE+13)
	touch(t.GATEWAY,"Il prigioniero")
	answer(0)
	talk("nives","giuramento")
	check(t.at("giuramento")==t.DONE and v.has("predone_graziato"),"la missione del Paladino non finisce")
	g.close()
	more(true)

func thief():
	# A thief in the dark.
	await begin("ladro")
	var v = g.viva
	var t = v.tales
	v.praise(12)
	night_chain(2)
	check(v.has("ennio_garante"),"la terza via per Ennio")
	await custom_house("forza")
	talk("sabina","sigillo")
	answer(0)
	go(t.SEAL)
	check(g.viva.verb(g)!="Prendi il sigillo","il sigillo si prende di giorno")
	v.clock.hour = 23.
	steps(1.)
	# Seen: the guard looks this way from three steps.
	go(t.SEAL)
	v.folk.state.tullio.at = t.SEAL+Vector2(0,3.)
	v.folk.state.tullio.path = []
	g.health = 100
	var most := 0.
	for i in 160:
		v.folk.body("tullio").show()
		v.folk.actors.tullio.position = v.scene.at(t.SEAL+Vector2(0,3.))
		v.folk.actors.tullio.rotation.y = 0.
		t.prowl(g,.05)
		most = maxf(most,t.suspicion)
	check(most>.5 and t.caught>0.,"le guardie non si accorgono di niente (%.2f)"%most)
	check(t.at("sigillo")==1,"chi viene visto deve poter riprovare")
	t.suspicion = 0.
	var got := false
	for i in 60:
		go(t.SEAL)
		if g.viva.verb(g)=="Prendi il sigillo":
			g.viva.interact(g,false)
			got = true
			break
	check(got and t.at("sigillo")==2,"il sigillo non si prende di notte")
	talk("nives","sigillo")
	answer(0)
	check(t.at("sigillo")==t.DONE and v.has("sigillo_reso"),"la missione del Ladro non finisce")
	g.close()

	# Every other class meets the same three chains and nothing it cannot do.
	for who in g.path.Vocations.ALL if "Vocations" in g.path else preload("res://vocations.gd").ALL:
		g.path.choose(who)
		t.stage = {}
		var mine: Array = t.TALES.keys().filter(func(id): return t.TALES[id].giver and t.offered(g,id,t.TALES[id].giver))
		check(mine.size()==(5 if who in ["negromante","paladino","ladro"] else 4),"%s ha %s"%[who,mine])
