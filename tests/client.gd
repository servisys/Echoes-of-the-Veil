extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var game = preload("res://world.tscn").instantiate()
	root.add_child(game)
	var party = game.party
	# Whoever does not get to the end says where it stopped.
	create_timer(74.).timeout.connect(func():
		var me: Dictionary = party.players.get(party.slot,{})
		print("STUCK ",party.slot," at ",game.hero.position," boss ",party.boss," looks ",party.looks," advice ",game.duel.advised," foe ",game.duel.foe.state()," me ",me))
	var seat = party.slot
	while not party.players.has(seat):
		await process_frame
	if "--classes" in OS.get_cmdline_user_args():
		# Asked through the page, granted by the host, seen by the other.
		var wish: String = ["negromante","druido"][seat-1]
		await walk(game,game.land.MIRA+Vector3(-1,0,1))
		game.action(KEY_G)
		game.panel.find_child("Calling",true,false).pressed.emit()
		game.panel.find_child("Shelf_"+["morte","natura"][seat-1],true,false).pressed.emit()
		game.panel.find_child("Class_"+wish,true,false).pressed.emit()
		var take = game.panel.find_child("Take",true,false)
		assert(not take.disabled)
		take.pressed.emit()
		while party.players[seat].vocation!=wish or party.players.size()<2 or party.players[3-seat].get("vocation","")!=["druido","negromante"][seat-1]:
			await process_frame
		# What is not due is not given, whatever a client claims.
		party.calling.rpc_id(1,"rise","lama")
		party.calling.rpc_id(1,"spec",preload("res://vocations.gd").page(wish).specs.keys()[0])
		party.calling.rpc_id(1,"vocation","drago")
		party.players[seat].wins = 99
		await create_timer(.6).timeout
		assert(party.players[seat].wins<9 and party.players[seat].spec=="" and party.players[seat].rise=="" and party.players[seat].vocation==wish)
		await walk(game,Vector3(-1.2+seat*.8,0,3.4))
		# The screen of the slow fight, on both sides of the socket.
		while not game.duel.fighting or not game.foes.has(game.duel.foe.key):
			await process_frame
		assert(game.duel.on and game.battle_bar.current()==game.duel.foe and game.craft.active)
		assert(game.path.vocation==wish and game.buttons[KEY_V].visible and game.buttons[KEY_7].visible)
		assert(is_instance_valid(game.duel.foe.actor) and game.duel.mate!=null)
		# A healer reads the name of whoever is worse off: see duel_lore.gd.
		game.duel.mate.life = 20.
		assert(game.duel.mate.name_==party.called(3-seat))
		for id in ["chierico","druido","bardo"]:
			game.path.vocation = id
			game.duel.Lore.advise(game)
		game.path.vocation = wish
		var until := Time.get_ticks_msec()+14000
		var pressed := false
		var company := false
		var changed := false
		var timed := false
		while Time.get_ticks_msec()<until and not (pressed and company and changed and timed):
			for key in [KEY_J,KEY_5,KEY_6]:
				game.action(key)
			pressed = pressed or game.buttons[KEY_5].disabled or game.buttons[KEY_6].disabled
			company = company or not party.show.bodies.is_empty()
			changed = changed or party.players[2].art.figure!="" and not party.show.forms.is_empty()
			# What stands on the Sentinel and on the hero, with the time left.
			timed = timed or game.foes.has(game.duel.foe.key) and (game.duel.hud.auras.on_foe(game.duel.foe,false)+game.duel.hud.auras.on_hero()).any(func(e): return e.left>0.)
			await create_timer(.12).timeout
		assert(pressed and company and changed and timed,"%s %s %s %s"%[pressed,company,changed,timed])
		assert(party.players[seat].art.cap>0 and game.buttons[KEY_5].visible and not game.buttons[KEY_8].visible)
		await create_timer(1.5).timeout
		print("PASS classes ",seat)
		quit()
		return
	if "--sigils" in OS.get_cmdline_user_args():
		assert(party.players[seat].sigil==seat+1)
		game.action(KEY_G)
		assert(game.panel.find_child("Sigil%d"%(seat+1),true,false).disabled)
		game.close()
		await walk(game,Vector3(0,0,100))
		if seat==1:
			await walk(game,Vector3(0,0,108.7))
			while party.chorus.blessing<=0:
				if party.chorus.response<1:
					game.action(KEY_E)
				await create_timer(.2).timeout
		else:
			while party.chorus.remaining<=0:
				await process_frame
			for i in 3:
				var site = party.chorus.site()
				await walk(game,Vector3(0,0,site.z))
				await walk(game,site)
				while party.chorus.step==i and party.chorus.blessing<=0:
					if party.chorus.response>0:
						game.action(KEY_K)
					await create_timer(.15).timeout
				if i<2:
					await walk(game,Vector3(0,0,site.z))
		assert(party.chorus.blessing>0 and party.guilds.charters[0].glory==8)
		await create_timer(1.25).timeout
		print("PASS sigils ",seat)
		quit()
		return
	if "--restore" in OS.get_cmdline_user_args():
		assert(party.players[seat].wins==1 and party.players[seat].job==0 and party.players[seat].relic)
		while not party.looks.has(3-seat):
			await process_frame
		assert(party.called(1)=="Alda" and party.called(2)=="Bruno" and party.look_of(seat)[0]==seat+1)
		assert(party.guilds.charters[0].glory==5 and party.guilds.charters[0].members==[2,1])
		assert(party.players[seat].ferry and party.players[seat].sigil==0)
		game.action(KEY_G)
		var option = game.panel.find_child("Sigil%d"%(seat+1),true,false)
		assert(not option.disabled)
		option.pressed.emit()
		while party.players[seat].sigil!=seat+1:
			await process_frame
		assert(not game.panel)
		if party.leader==seat:
			for i in 5:
				game.action(KEY_F)
				await create_timer(.14).timeout
		while party.rally!=5:
			await process_frame
		game.action(KEY_C)
		game.action(KEY_SPACE)
		while not party.players[seat].run or party.players[seat].jump<=0:
			await process_frame
		assert(game.running and game.jump>0)
		game.action(KEY_C)
		while party.players[seat].run:
			await process_frame
		await walk(game,Vector3(0,0,47))
		await walk(game,game.land.Ridge.ORRERY)
		assert(game.hero.position.y==8 and party.actors[seat].position.y==8)
		print("PASS restore ",seat)
		quit()
		return
	while party.players.size()<2:
		await process_frame
	# Each shows a face, and the other sees it on the figure.
	party.present.rpc_id(1,seat+1,[seat-1],["Alda","Bruno"][seat-1])
	while party.called(1)!="Alda" or party.called(2)!="Bruno":
		await process_frame
	assert(party.look_of(3-seat)[0]==4-seat and party.look_of(3-seat)[1][0]==2-seat)
	await create_timer(.2).timeout
	assert(party.actors[3-seat].get_meta("dressed")[2][0]==4-seat and party.actors[3-seat].get_node("Sign").text==["Alda","Bruno"][2-seat])
	assert(game.hero==party.actors[seat] and game.path.origin==seat+1)
	if seat==1:
		game.send_guild("found",0)
		game.send_guild("invite",2)
	else:
		while party.guilds.invitations.get(seat,-1)!=0:
			await process_frame
		game.send_guild("accept",0)
	while party.guilds.membership(2)!=0:
		await process_frame
	game.action(KEY_P)
	party.command.rpc_id(1,KEY_G)
	while party.players.size()!=2 or not party.players[1].ready or not party.players[2].ready:
		await process_frame
	assert(party.players[seat].job==0)
	game.action(KEY_G)
	assert(game.panel)
	assert("Sentinella" in game.panel.find_child("PartyObjective",true,false).text)
	assert(game.panel.find_child("Sigil1",true,false).disabled)
	game.close()
	if party.leader==seat:
		game.action(KEY_F)
	game.stick = Vector2.UP
	while game.hero.position.z>2.5:
		await process_frame
	assert(party.actors[seat].phase>0 and party.actors[seat].has_node("Leg1/Knee"))
	game.stick = Vector2.ZERO
	await combat(game)
	assert(party.rally==1 and party.players[seat].wins==1)
	assert(party.players[3-seat].wins==1)
	await walk(game,game.land.ABBEY)
	game.action(KEY_E)
	while not party.players[seat].oath:
		await process_frame
	game.action(KEY_E)
	while game.hero.position.z> -70:
		await process_frame
	for i in 3:
		await walk(game,game.land.CRYPT+game.land.PAIRS[i][seat-1])
		while party.phase==i:
			await process_frame
	assert(party.players[seat].relic)
	assert("Esci" in game.buttons[KEY_E].text)
	game.action(KEY_E)
	while game.hero.position.z< -70:
		await process_frame
	assert(party.guilds.charters[0].glory==3)
	await walk(game,game.land.PORT)
	game.action(KEY_E)
	await walk(game,game.land.BEACONS[seat-1])
	game.action(KEY_E)
	if seat==1:
		await walk(game,game.land.PORT)
		game.action(KEY_E)
		await walk(game,game.land.BEACONS[2])
		game.action(KEY_E)
		game.send_guild("promote",2)
	while party.event.blessing<=0 or party.guilds.charters[0].members[0]!=2:
		await process_frame
	assert(party.guilds.charters[0].glory==5)
	assert(party.players[seat].ferry)
	print("PASS battle ",seat)
	await create_timer(0.8).timeout
	quit()

func walk(game,target):
	while game.hero.position.distance_to(target)>0.55:
		var dir = game.hero.position.direction_to(target)
		game.stick = Vector2(dir.x,dir.z)
		await process_frame
	game.stick = Vector2.ZERO

# Fights with what is on the screen alone: the advice, the ground that burns,
# the chants, and the way back after a fall.
func combat(game):
	var party = game.party
	var opened := false
	while party.boss>0:
		var foe = game.duel.foe
		var way: Vector3 = (game.hero.position-foe.at).slide(Vector3.UP)
		var out := way.normalized() if way.length()>.1 else Vector3.BACK
		var dir := Vector3.ZERO
		if foe.contains(game.hero.position):
			dir = out
			match foe.page()[2]:
				foe.RING,foe.FAN: dir = -out if way.length()>.6 else -Vector3(foe.cut.x,0,foe.cut.y)
				foe.UNDER:
					for spot in foe.spots:
						if spot.distance_to(game.hero.position)<=foe.radius:
							dir = (game.hero.position-spot).slide(Vector3.UP).normalized()
			if foe.wind<.5:
				game.action(KEY_L)
		elif way.length()>game.duel.reach(game,foe)*.85:
			dir = -out
		game.stick = Vector2(dir.x,dir.z)
		if foe.singing():
			game.action(KEY_V)
		elif way.length()<=game.duel.reach(game,foe):
			game.action(game.duel.advised if game.duel.advised else KEY_J)
		opened = opened or foe.cracks>0
		await create_timer(.08).timeout
	game.stick = Vector2.ZERO
	assert(opened)
