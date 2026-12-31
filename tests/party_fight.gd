extends SceneTree

# The slow fight of a group on the host alone: who sees whom, cracks of each
# member, what stops the Sentinel for everybody, who it goes for, life by the
# number of members, falls, the village, and the looks a member may ask for.
const Bot = preload("res://tests/party_bot.gd")
const Party = preload("res://party.gd")
const Duel = preload("res://duel.gd")
var p

func _initialize():
	run.call_deferred()

func wait(seconds: float):
	for i in int(seconds/Bot.DT):
		p.simulate(Bot.DT)

func run():
	var g = preload("res://world.tscn").instantiate()
	g.file = "user://party-fight-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	p = Party.new()
	g.add_child(p)
	p.world = g
	p.server = true
	p.fight = Party.Fight.new(p)
	p.save_file = "user://party-fight-%d-group.cfg"%Time.get_ticks_usec()
	for seat in [1,2,3,4]:
		Bot.member(p,seat)
	for seat in 4:
		assert(p.become(seat+1,"vocation",["guerriero","mago","chierico","ladro"][seat]))
	var f = p.fight
	var foe = f.foe
	# ------------------------------------------------- the village is quiet
	wait(3.)
	assert(f.threat.is_empty() and p.boss==Party.LIFE and foe.at==p.SENTINEL)
	p.apply(1,KEY_J)
	assert(f.threat.is_empty() and p.players[1].hp==100)
	# ------------------------------------- it sees who comes, and walks there
	Bot.ready(p,[1,2])
	p.players[1].pos = p.SENTINEL+Vector3(0,0,-7)
	p.players[2].pos = p.Valley.MIRA
	wait(1.)
	assert(f.fighting(1) and not f.fighting(2) and foe.at.z<p.SENTINEL.z-.8)
	assert(p.boss==p.fullness() and p.fullness()==Party.LIFE)
	# ------------------------------------ a spell from afar calls the caster in
	var half: int = p.boss/2
	p.boss = half
	p.apply(2,KEY_J)
	assert(not f.fighting(2) and not f.men[2].casting.is_empty())
	p.inputs[2] = {"dir":Vector3.LEFT,"ttl":9.}
	wait(.1)
	assert(f.men[2].casting.is_empty() and not f.fighting(2))
	p.inputs[2] = {"dir":Vector3.ZERO,"ttl":0.}
	p.players[2].pos = p.Valley.MIRA
	f.men[2].early = 0
	p.apply(2,KEY_J)
	wait(2.6)
	assert(f.fighting(2) and f.men[2].cracks==1 and p.fullness()==Party.LIFE+Party.MORE)
	assert(absf(float(p.boss)/p.fullness()-.5)<.1)
	# ------------------------------ cracks belong to who opened them
	assert(f.men[1].cracks==0)
	# ------------------------------------ the tank holds it, the others do not
	Bot.ready(p,[1,2])
	f.hit(1,50.,"auto")
	f.hit(2,120.,"echo")
	assert(f.worst()==1)
	f.hit(2,200.,"echo")
	assert(f.worst()==2)
	# --------------------------------------- one breaks the chant for everybody
	Bot.ready(p,[1,2,4])
	p.players[1].pos = foe.at+Vector3(0,0,2)
	p.players[4].pos = foe.at+Vector3(0,0,-2)
	wait(.1)
	foe.begin("rintocco",[foe.at],1.)
	p.apply(4,KEY_V)
	assert(foe.wind==0. and foe.root>1. and f.men[4].parry==Duel.BREAK_REST and f.men[1].parry==0.)
	# Still for one is still for all, and a blow on it weighs more.
	f.men[1].cracks = 0
	p.players[1].strike = 0.
	p.apply(1,KEY_J)
	wait(.2)
	assert(f.men[1].cracks==(2 if f.body(1).open[7].has("still") else 1),str(f.men[1].cracks))
	# Nobody breaks what is not a chant.
	foe.root = 0.
	foe.begin("schianto",[foe.at],1.)
	f.men[1].parry = 0.
	p.apply(1,KEY_V)
	assert(foe.wind>0. and f.men[1].parry==0.)
	# --------------------------------- the ground wounds who stays, not who left
	p.players[1].hp = 100
	p.players[4].hp = 100
	p.players[4].pos = foe.at+Vector3(0,0,-6.)
	foe.wind = .05
	foe.beat = 5.
	wait(.1)
	assert(p.players[1].hp<100 and p.players[4].hp==100)
	# A chant that ends reaches everybody.
	foe.begin("rintocco",[foe.at],1.)
	p.players[1].hp = 100
	foe.wind = .05
	wait(.1)
	assert(p.players[1].hp<100 and p.players[4].hp<100)
	# ------------------- a fall sends home; when nobody is left it heals and rests
	var was: int = p.boss
	assert(was<p.fullness())
	p.players[1].hp = 1
	f.wounded(1,30.,false)
	assert(p.players[1].hp==100 and p.players[1].pos==p.Valley.START and not f.fighting(1) and p.boss==was)
	for seat in [2,4]:
		if f.fighting(seat):
			p.players[seat].hp = 1
			f.wounded(seat,60.,false)
	assert(f.threat.is_empty() and p.boss==p.fullness())
	wait(4.)
	assert(foe.at==p.SENTINEL)
	# ---------------------------------------- three tonics, and Mira has more
	p.players[1].pos = p.SENTINEL+Vector3(0,0,-6)
	for i in 4:
		p.players[1].hp = 20
		f.men[1].thirst = 0.
		p.apply(1,KEY_H)
	assert(p.players[1].hp==20 and f.men[1].tonics==0)
	f.rest_()
	p.players[1].pos = p.Valley.MIRA
	wait(.1)
	assert(f.men[1].tonics==f.TONICS)
	# ------------------------- who wanders off is forgotten, and it goes back
	Bot.ready(p,[4])
	p.players[4].pos = p.SENTINEL+Vector3(0,0,-6)
	wait(1.5)
	assert(f.fighting(4))
	p.players[4].pos = p.SENTINEL+Vector3(0,0,-40)
	wait(6.)
	assert(not f.fighting(4) and foe.at==p.SENTINEL)
	p.players[4].pos = p.Valley.MIRA
	# ------------------------------------- groups: longer than a rush, not a siege
	var words := ""
	for seats in [[1],[2,4],[1,2,3],[1,2,3,4]]:
		var time := Bot.fight(p,seats,120.)
		assert(p.boss<=0 and time>30. and time<80.,"%s %.0f"%[seats,time])
		words += "  %d: %.0f s"%[seats.size(),time]
		for seat in seats:
			assert(p.players[seat].wins>0)
			p.players[seat].wins = 0
			p.players[seat].pos = p.Valley.MIRA
		p.respawn = .01
		wait(.1)
		assert(p.boss==p.fullness())
	print("members and length",words)
	# ---------------------------------------------------------------- looks
	assert(p.appear(1,3,[1,"x",{}],"  Orsa  "))
	assert(p.looks[1][0]==3 and p.looks[1][2]=="Orsa" and p.players[1].origin==3 and p.called(1)=="Orsa" and p.called(2)=="Viandante 2")
	var face: Array = p.looks[1][1]
	assert(face==p.Look.Visage.tidy(face,3))
	assert(p.appear(2,99,[],"") and p.looks[2][0]==p.Path.ORIGINS.size()-1)
	Bot.ready(p,[1])
	p.players[1].pos = p.SENTINEL+Vector3(0,0,3)
	wait(.1)
	assert(not p.appear(1,0,[],"Altro") and p.looks[1][0]==3)
	# What the host keeps comes back with the member.
	Bot.member(p,1)
	assert(p.looks[1][0]==3 and p.looks[1][1]==face and p.players[1].origin==3)
	# The art of the blood belongs to the race that was chosen.
	p.players[1].pos = p.Valley.MIRA
	p.apply(1,KEY_7)
	assert(f.men[1].power==3 and f.men[1].blood>0.)
	# The later peoples: each art starts, and a boulder needs somebody to hit.
	p.players[1].pos = p.Valley.MIRA+Vector3(0,0,60)
	for race in [8,9,10,11]:
		p.players[1].origin = race
		p.players[1].hp = 50
		f.men[1].blood = 0.
		f.men[1].gcd = 0.
		p.apply(1,KEY_7)
		assert((f.men[1].blood>0.)==(race!=11),str(race))
		assert((p.players[1].hp>50)==(race==9),str([race,p.players[1].hp]))
	p.players[1].pos = p.SENTINEL+Vector3(0,0,3)
	wait(.1)
	var stout: int = p.boss
	f.men[1].blood = 0.
	f.men[1].gcd = 0.
	p.apply(1,KEY_7)
	assert(f.men[1].blood>0. and p.boss<stout)
	for seat in p.arenas:
		p.arenas[seat].release()
	p.arenas.clear()
	f.release()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(p.save_file))
	g.free()
	print("PASS party_fight")
	quit()
