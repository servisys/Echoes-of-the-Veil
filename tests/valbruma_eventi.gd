extends SceneTree

# What happens by chance in living Valbruma, brought to its end both ways, the
# hidden places, the herbs and the red glade.
const T = preload("res://valbruma_terra.gd")
var g
var bad := []

func _initialize():
	run.call_deferred()

func check(ok: bool,text: String):
	if not ok:
		bad.append(text)
		print("  - ",text)

func steps(time: float):
	for i in int(time*20.):
		g.health = 100
		g._physics_process(.05)

func at(p: Vector2):
	g.hero.position = g.viva.scene.at(p)

func slay(from: int,to: int):
	for key in g.foes.keys():
		if key>=from and key<=to:
			var foe = g.foes[key]
			g.foes.erase(key)
			g.remaining.erase(key)
			g.land.road.fell(g,key,foe)

func run():
	g = preload("res://world.tscn").instantiate()
	g.file = "user://eventi-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame
	g.path.choose("guerriero")
	g.land.road.rehearse(g,"valbruma")
	g.duel.welcomed = true
	g.duel.briefed = true
	g.close()
	var v = g.viva
	v.next_event = 9999.
	for one in v.ROLL:
		v.clock.rests[one[0]] = 9999.
	at(Vector2(0,90))
	steps(6.)
	# Three that end with a fight.
	for spec in [["carro",3],["lupi",3],["strappo",1]]:
		var love: int = v.esteem
		v.start_event(g,spec[0])
		check(range(3).filter(func(i): return g.foes.has(v.EVENTS+i)).size()==spec[1],spec[0]+": mancano i nemici")
		check(v.scene.cart.visible==(spec[0]=="carro") and v.scene.rift.visible==(spec[0]=="strappo"),spec[0]+": non si vede")
		slay(v.EVENTS,v.EVENTS+9)
		await process_frame
		check(v.event=="" and v.esteem>love,spec[0]+": vincere non cambia niente")
	check(v.has("carro_salvato"),"il carro salvato non resta in mente")
	# And what it costs to let it be.
	v.start_event(g,"carro")
	v.event_left = .1
	steps(.5)
	check(v.event=="" and not v.folk.present(g,"sabina"),"il banco di Sabina doveva restare chiuso")
	v.wares_shut = -1
	v.start_event(g,"lupi")
	v.event_left = .1
	steps(.5)
	check(v.has("capre_prese") and not g.foes.has(v.EVENTS),"i lupi lasciati fare non portano via niente")
	# Tino is found and walks home behind the hero.
	v.clock.hour = 10.
	v.start_event(g,"tino")
	at(v.tales.LOST+Vector2(1.4,0))
	steps(1.)
	check(v.verb(g)=="Accompagna","Tino non si trova: «%s»"%v.verb(g))
	v.interact(g,false)
	var goal: Vector3 = v.scene.at(T.LIME)
	for i in 900:
		var way: Vector3 = goal-g.hero.position
		if way.length()<6. or v.event=="":
			break
		g.hero.position = g.land.terra.on(g.hero.position.x+way.normalized().x*.2,g.hero.position.z+way.normalized().z*.2)
		steps(.05)
	check(v.folk.spot("tino").distance_to(Vector2(g.hero.position.x,g.hero.position.z))<9.,"Tino è rimasto indietro")
	steps(.3)
	check(v.has("tino_salvato") and v.event=="","Tino non torna a casa")
	# The mist lasts, and herbs give twice.
	v.start_event(g,"nebbia")
	at(v.scene.HERBS[0])
	steps(5.)
	check(v.fog>.9,"la nebbia non sale")
	var had: int = v.herbs
	v.interact(g,false)
	check(v.herbs==had+2 and v.verb(g)!="Raccogli","l’erba nella nebbia doveva dare due foglie, una volta sola")
	v.end_event(g,true)
	steps(5.)
	check(v.fog<.1,"la nebbia non se ne va")
	# Who walks by.
	v.start_event(g,"pellegrino")
	at(T.EDGE+Vector2(3.,.4))
	steps(1.)
	check(v.folk.at_hand(g)=="pellegrino","il viandante non c’è")
	g.satchel.coins = 50
	v.folk.alms(g)
	check(g.satchel.coins==45,"l’elemosina")
	v.end_event(g,true)
	# Hidden places, once each.
	for i in 4:
		at(v.HIDDEN[i][1]+Vector2(1.6,.6))
		steps(.4)
		check(v.secret(g)==i,"non si trova: "+v.HIDDEN[i][0])
		v.uncover(g,i)
		check(v.secret(g)==-1,"si trova due volte: "+v.HIDDEN[i][0])
	check(v.found==15,"luoghi nascosti %d"%v.found)
	# A night at the inn.
	v.clock.hour = 22.
	v.folk.rest(g,7.)
	check(absf(v.clock.hour-7.)<.05,"la notte alla locanda finisce alle %.1f"%v.clock.hour)
	v.herbs = 3
	g.satchel.tonics = 0
	v.folk.brew(g)
	check(v.herbs==0 and g.satchel.tonics==1,"tre erbe non fanno un tonico")
	# The red glade: above the hero, once for ever.
	g.duel.grown_to = 99
	for key in [10200,10201,10202]:
		v.clock.rests.erase(key)
	g.close()
	at(T.RED+Vector2(17,0))
	steps(2.)
	check(g.foes.has(10200) and g.foes[10200].rank>g.path.level() if "rank" in g.foes.get(10200,{}) else g.foes.has(10200),"Dente Rosso non c’è")
	var worn: int = g.loot.count()
	slay(10200,10200)
	check(v.has("dente_rosso") and v.clock.rests[10200]>=v.Living.NEVER,"Dente Rosso può tornare")
	g.file = ""
	print("PASS valbruma_eventi" if bad.is_empty() else "FAILED valbruma_eventi %d"%bad.size())
	quit(0 if bad.is_empty() else 1)
