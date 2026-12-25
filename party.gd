extends Node
const Motion = preload("res://movement.gd")
const Valley = preload("res://valley.gd")
const Path = preload("res://path.gd")
const Sigils = preload("res://sigils.gd")
const SENTINEL = Vector3(0,0,1)
const COLORS = ["932f43","386d8c","4b8541","91518c"]
const PORT = 19347
const PrivateSession = preload("res://private_session.gd")
var session: PrivateSession
var roster_poll := 1.0
var joined_from_menu := false
var save_file := "user://party.cfg"
var guilds := preload("res://guilds.gd").new()
var chorus := preload("res://chorus.gd").new()
var event := preload("res://estuary.gd").new()
var server := false
var slot := 0
var world
var socket := WebSocketMultiplayerPeer.new()
const GRACE_SECONDS := 20.0
const BACKOFF := [1.0,2.0,4.0,8.0]
var resume_key := ""
var keys := {}
var paused := {}
var attempts := 0
var retry_in := -1.0
var waiting := false
var stopped := false
var silent := 0.0
var seats := {}
var players := {}
var inputs := {}
var actors := {}
var profile := ConfigFile.new()
var boss := 240
var pulse := 3.0
var respawn := 0.0
var contributors := {}
var clock := 0.0
# The rules of the classes, one for each member, and what each has practised.
# Only the host fills them.
const Arena = preload("res://party_arena.gd")
const Vocations = preload("res://vocations.gd")
const Evolutions = preload("res://evolutions.gd")
const LIFE := 240
var arenas := {}
var deeds := {}
var patience := Arena.PATIENCE
var held := 0.
var spill := 0.
var ripening := 0.
var show = null
var monster: Node3D
const Omen = preload("res://omen.gd")
var danger: MeshInstance3D
var info := "Connessione al borgo…"
var phase := 0
var hold := 0.0
var beat := 6.0
var helpers := {}
var leader := 0
var rally := 0
const PLACES = ["Mira","Sentinella","Abbazia","Guado","Valbruma","Osservatorio"]
const POINTS = [Valley.MIRA,SENTINEL,Valley.ABBEY,Valley.PORT,Vector3(0,0,111),Valley.Ridge.ORRERY]

static func mode() -> int:
	var args := OS.get_cmdline_user_args()
	if "--host" in args:
		return -1
	if "--join" in args:
		for arg in args:
			if arg.begins_with("--slot="):
				return clampi(arg.trim_prefix("--slot=").to_int(),1,4)
		return 1
	if OS.has_feature("web"):
		var url: String = JavaScriptBridge.get_interface("window").location.href
		if url.begins_with("http://localhost:") or url.begins_with("http://127.0.0.1:"):
			if url.right(2) in ["#1","#2","#3","#4"]:
				return url.right(1).to_int()
	return 0

func begin(game, seat, invitation: PrivateSession = null):
	world = game
	server = seat==-1
	slot = seat
	socket.handshake_timeout = 20
	multiplayer.server_relay = false
	session = invitation
	joined_from_menu = invitation!=null
	if "--private" in OS.get_cmdline_user_args() and session==null:
		session = PrivateSession.new()
		if not server and not session.parse(OS.get_environment("ECHOES_INVITE")):
			push_error("Missing or invalid invitation")
			get_tree().quit(1)
			return
	if session:
		save_file = "user://private-party.cfg"
		if not (session.configure_host() if server else session.configure_client()):
			push_error("Private session configuration invalid")
			get_tree().quit(1)
			return
		session.setup(multiplayer,server)
		if not server:
			slot = session.seat
	if server:
		var result := profile.load(save_file)
		if result!=OK and result!=ERR_FILE_NOT_FOUND:
			push_error("Cannot load party.cfg")
			get_tree().quit(1)
			return
		guilds.charters = profile.get_value("social","charters",{})
		multiplayer.peer_disconnected.connect(depart)
		if socket.create_server(PORT,session.address if session else "127.0.0.1",session.tls if session else null)!=OK:
			push_error("Port unavailable")
			get_tree().quit(1)
			return
		print("HOST READY")
	else:
		show = preload("res://craft_view.gd").new()
		world.buttons[KEY_P].text = "P  Classe"
		world.buttons[KEY_B].text = "G  Gruppo"
		world.land.crypt_room()
		chorus.build(world.land)
		for z in [1,10,25,38]:
			for i in range(-4,5):
				var point := Vector3(i*0.55,3.4+0.06*i*i,z)
				world.land.garlands.append(world.land.shape(world.land,point,Vector3.ONE*0.22,"79fff1","sphere"))
		world.land.lights.hide()
		world.land.guide.hide()
		for item in world.land.chests+world.land.fires:
			item.hide()
		monster = world.land.figure(SENTINEL,"42263e","ff554d")
		monster.scale *= 1.65
		monster.rotation.y = PI
		danger = Omen.field(world.land,SENTINEL+Vector3.UP*.08,4.,Omen.FIRE)
		danger.hide()
		world.hero.hide()
		multiplayer.connected_to_server.connect(func(): reserve.rpc_id(1,slot,resume_key))
		multiplayer.connection_failed.connect(func(): fail("Server non raggiungibile"))
		multiplayer.server_disconnected.connect(func(): fail("Connessione interrotta"))
		connect_client()
		return
	multiplayer.multiplayer_peer = socket

func connect_client():
	if session:
		session.denied = false
	waiting = false
	stopped = false
	silent = 0
	retry_in = -1
	world.status.text = info
	if joined_from_menu:
		world.buttons[KEY_B].text = "Indietro"
	world.task.text = ""
	world.buttons[KEY_E].text = "T   Agisci"
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	socket.close()
	socket = WebSocketMultiplayerPeer.new()
	socket.handshake_timeout = 20
	var endpoint := session.endpoint if session else "ws://127.0.0.1:%d"%PORT
	if socket.create_client(endpoint,session.tls if session else null)!=OK:
		fail("Errore di rete")
		return
	multiplayer.multiplayer_peer = socket

func fail(reason, permanent:=false):
	if waiting or stopped:
		return
	if session and session.denied:
		reason = "Invito revocato o non valido"
		permanent = true
		resume_key = ""
	players.clear()
	for actor in actors.values():
		actor.hide()
	danger.hide()
	world.reset_touch()
	world.close()
	world.quest.hide()
	world.status.text = reason
	if joined_from_menu:
		world.buttons[KEY_B].text = "Indietro"
	world.note.hide()
	if permanent or attempts>=BACKOFF.size():
		stopped = true
		world.task.text = "T   Riprova la connessione"
		world.buttons[KEY_E].text = "Riprova"
	else:
		waiting = true
		retry_in = BACKOFF[attempts]
		attempts += 1

func network_step(dt):
	if stopped:
		return
	if waiting:
		retry_in -= dt
		world.task.text = "Riconnessione tra %d s   •   Tentativo %d/%d"%[maxi(0,ceili(retry_in)),attempts,BACKOFF.size()]
		if retry_in<=0:
			connect_client()
		return
	silent += dt
	if socket.get_connection_status()==MultiplayerPeer.CONNECTION_DISCONNECTED or silent>22:
		fail("Connessione interrotta")

func expire(dt):
	for seat in paused.keys():
		paused[seat].time -= dt
		if paused[seat].time<=0:
			paused.erase(seat)
			keys.erase(seat)

func identity(seat: int) -> int:
	return session.profiles[seat] if session else seat

func assigned(person: int) -> int:
	if not session:
		return person
	var seat = session.profiles.find_key(person)
	return seat if seat!=null else 0

func public_charters() -> Dictionary:
	if not session:
		return guilds.charters
	# Offline, unassigned members appear as zero. Never transmit private profile IDs.
	var visible := guilds.charters.duplicate(true)
	for guild in visible.values():
		for i in guild.members.size():
			guild.members[i] = assigned(guild.members[i])
	return visible

func profile_award(participants: Dictionary, points: int):
	var by_profile := {}
	for seat in participants:
		by_profile[identity(seat)] = participants[seat]
	guilds.award(by_profile,points)

func depart(id):
	if not seats.has(id):
		return
	var seat = seats[id]
	seats.erase(id)
	paused[seat] = {"time":GRACE_SECONDS,"player":players[seat]}
	players.erase(seat)
	inputs.erase(seat)
	if arenas.has(seat):
		arenas[seat].release()
		arenas.erase(seat)
	guilds.invitations.erase(identity(seat))
	event.carriers.erase(seat)
	helpers.erase(seat)
	contributors.erase(seat)
	if leader==seat:
		leader = 0 if players.is_empty() else players.keys()[0]
		rally = 0

@rpc("any_peer","reliable")
func reserve(seat: int, proof: String):
	if not server:
		return
	var id := multiplayer.get_remote_sender_id()
	if session and session.authorized.get(id,0)!=seat:
		reject.rpc_id(id)
		return
	if seats.has(id):
		return
	if seat<1 or seat>4 or players.has(seat):
		reject.rpc_id(id)
		return
	if paused.has(seat) and keys[seat]!=proof:
		reject.rpc_id(id)
		return
	if leader==0:
		leader = seat
	seats[id] = seat
	var key := str(identity(seat))
	players[seat] = {
		"pos":Valley.START+Vector3.FORWARD+Vector3.RIGHT*(seat-2.5)*0.7,"hp":100,
		"job":profile.get_value(key,"job",-1),"wins":profile.get_value(key,"wins",0),
		"relic":profile.get_value(key,"relic",false),"oath":profile.get_value(key,"oath",false),"ready":false,
		"echo":0.0,"strike":0.0,"dash":0.0,"rush":0.0,"jump":0.,"roll":0.,"run":false,"face":Vector3.FORWARD}
	Sigils.restore(players[seat],profile,key)
	learn(seat,key)
	if paused.has(seat):
		var saved = paused[seat].player
		for field in ["pos","hp","face","strike","echo","dash"]:
			players[seat][field] = saved[field]
		paused.erase(seat)
	else:
		keys[seat] = Crypto.new().generate_random_bytes(24).hex_encode()
	grant.rpc_id(id,keys[seat])
	inputs[seat] = {"dir":Vector3.ZERO,"ttl":0.0}

@rpc("authority","reliable")
func grant(proof: String):
	resume_key = proof

@rpc("authority","reliable")
func reject():
	fail("Posto occupato o riservato",true)
	socket.close()

func _notification(what):
	if what==NOTIFICATION_PREDELETE:
		for seat in arenas:
			arenas[seat].release()

func persist(seat):
	for key in ["job","wins","oath","relic","ferry","sigil","vocation","spec","rise","risen"]:
		profile.set_value(str(identity(seat)),key,players[seat][key])
	profile.set_value(str(identity(seat)),"deeds",deeds[seat])
	profile.set_value("social","charters",guilds.charters)
	if profile.save(save_file+".tmp")!=OK or DirAccess.rename_absolute(save_file+".tmp",save_file)!=OK:
		push_error("Cannot persist party")

# Class, path and evolutions of a member, each checked against what exists.
func learn(seat: int,key: String):
	var p = players[seat]
	var id = profile.get_value(key,"vocation","")
	p.vocation = id if Vocations.known(id) else (Vocations.TRUNKS[p.job] if p.job>=0 else "")
	if p.vocation:
		p.job = Vocations.page(p.vocation).trunk
	var spec = profile.get_value(key,"spec","")
	p.spec = spec if p.vocation and spec is String and Vocations.has_spec(p.vocation,spec) and Arena.level(p.wins)>=Vocations.PATH_LEVEL else ""
	p.risen = Path.names(profile.get_value(key,"risen",[]),Evolutions.ALL)
	var rise = profile.get_value(key,"rise","")
	p.rise = rise if rise is String and rise in p.risen else ""
	p.vow = ""
	deeds[seat] = Path.tally(profile.get_value(key,"deeds",{}),[])
	settle(seat)

# The rules wake with the class and change with it.
func settle(seat: int):
	if players[seat].vocation=="":
		return
	if not arenas.has(seat):
		arenas[seat] = Arena.new(self,seat)
	arenas[seat].sync()

# What an evolution asks in a group. The host knows only what happened here:
# the Prism, the oath, four victories and what the member has practised.
static func owed(p: Dictionary,done: Dictionary,id: String) -> Array:
	var list := []
	if p.wins<4:
		list.append("Vittorie %d/4"%p.wins)
	if not p.oath:
		list.append("Presta il giuramento all’abbazia")
	if not p.relic:
		list.append("Conquista il Prisma nella cripta")
	for need in Evolutions.page(id).needs:
		if need[0]=="deed" and done.get(need[1],0.)<need[2]*.25:
			list.append("%s %d/%d"%[preload("res://rise.gd").DEEDS[need[1]],int(done.get(need[1],0.)),ceili(need[2]*.25)])
	return list

@rpc("any_peer","reliable")
func calling(kind: String,id: String):
	var peer := multiplayer.get_remote_sender_id()
	if server and seats.has(peer) and id.length()<32:
		become(seats[peer],kind,id)

# A member asks for a class, a path or an evolution. Nothing is taken on trust.
func become(seat: int,kind: String,id: String) -> bool:
	var p = players[seat]
	if p.pos.distance_to(Valley.MIRA)>4.:
		return false
	match kind:
		"vocation":
			if not Vocations.known(id) or p.vocation==id:
				return false
			p.vocation = id
			p.job = Vocations.page(id).trunk
			p.spec = ""
		"spec":
			if p.vocation=="" or not Vocations.has_spec(p.vocation,id) or Arena.level(p.wins)<Vocations.PATH_LEVEL:
				return false
			p.spec = id
		"rise":
			if id and not Evolutions.known(id):
				return false
			if id and not id in p.risen:
				# The rite of a group: a vow, kept by beating the Sentinel.
				if owed(p,deeds[seat],id):
					return false
				p.vow = id
				return true
			p.rise = id
		_:
			return false
	settle(seat)
	persist(seat)
	return true

# Every wound to the Sentinel passes here, whoever or whatever deals it.
func wound(seat: int,n: float) -> bool:
	if boss<=0:
		return true
	contributors[seat] = guilds.membership(identity(seat))
	spill += n
	var whole := floori(spill)
	spill -= whole
	boss = maxi(0,boss-whole)
	if boss>0:
		return false
	respawn = 12
	profile_award(contributors,1)
	for winner in contributors.keys():
		var ally = players[winner]
		ally.wins += 1
		if ally.job==5:
			ally.hp = mini(100,ally.hp+12)
		if ally.vow:
			if not ally.vow in ally.risen:
				ally.risen.append(ally.vow)
			ally.rise = ally.vow
			ally.vow = ""
		if arenas.has(winner):
			arenas[winner].c.slew(Arena.FOE,SENTINEL)
		persist(winner)
	contributors.clear()
	return true

# More members with a class, more life: 240 for the first, 160 for each other.
func fullness() -> int:
	return LIFE+160*maxi(0,arenas.size()-1)

# The same for a client, who has no rules but sees the members.
func fullness_seen() -> int:
	return LIFE+160*maxi(0,players.values().filter(func(p): return p.get("vocation","")!="").size()-1)

# A blow of the enemy on a member, softened by what protects them.
func hurt(seat: int,n: float,home: Vector3):
	var p = players[seat]
	if arenas.has(seat):
		n = arenas[seat].c.suffer(Arena.FOE,n)
	p.hp -= roundi(n)
	if p.hp<=0:
		if arenas.has(seat):
			if arenas[seat].c.spare():
				p.hp = maxi(1,p.hp)
				return
			arenas[seat].c.clear()
		p.hp = 100
		p.pos = home

@rpc("any_peer","unreliable_ordered")
func steer(axis: Vector3,sprint: bool=false):
	var id := multiplayer.get_remote_sender_id()
	if server and seats.has(id) and axis.is_finite():
		inputs[seats[id]] = {"dir":Vector3(axis.x,0,axis.z).limit_length(),"ttl":0.35,"sprint":sprint}

@rpc("any_peer","reliable")
func command(key: int):
	var id := multiplayer.get_remote_sender_id()
	if server and seats.has(id):
		apply(seats[id],key)

func apply(seat, key):
	var p = players[seat]
	if key==KEY_G:
		p.ready = not p.ready
	elif key==KEY_F and leader==seat:
		rally = (rally+1)%POINTS.size()
	elif key==KEY_P and p.pos.distance_to(Valley.MIRA)<=4:
		p.job = (p.job+1)%6
		p.vocation = Vocations.TRUNKS[p.job]
		p.spec = ""
		settle(seat)
		persist(seat)
	elif p.job<0:
		return
	elif key in Sigils.KEYS:
		var selected := Sigils.KEYS.find(key)+1
		if Sigils.can_choose(p,selected):
			p.sigil = selected
			persist(seat)
	elif key==KEY_E and p.pos.z>=63:
		chorus.call_well(p.pos,identity(seat))
	elif key==KEY_E and p.pos.z>=38:
		if event.use(seat,p.pos,guilds.membership(identity(seat)),identity(seat)):
			guilds.award(event.delivered,2)
			# One save also covers contributors who left after their delivery.
			for helper in event.delivered:
				profile.set_value(str(helper),"ferry",true)
				var active := assigned(helper)
				if players.has(active):
					players[active].ferry = true
			persist(seat)
	elif key==KEY_E and p.pos.z< -70:
		p.pos = Valley.ABBEY
	elif key==KEY_E and p.pos.distance_to(Valley.ABBEY)<=4 and p.wins>0:
		if p.oath:
			p.pos = Valley.CRYPT
		else:
			p.oath = true
			persist(seat)
	elif key==KEY_C:
		p.run = not p.get("run",false)
	elif key==KEY_SPACE and p.get("jump",0.)<=0 and p.get("roll",0.)<=0:
		p.jump = Motion.AIR
	elif key==KEY_L and p.dash<=0:
		p.jump = 0.
		p.roll = Motion.ROLL
		p.dash = 0.85 if p.job==2 else 1.3
		p.rush = 0.26
		arenas[seat].c.dodged()
	elif key in Arena.KEYS:
		if p.get("roll",0.)<=0. and arenas[seat].use(key):
			p.cast = p.get("cast",0)+1
	elif key in [KEY_J,KEY_K]:
		var special = key==KEY_K
		var cd := "echo" if special else "strike"
		if p[cd]>0:
			return
		var arena: Arena = arenas[seat]
		p[cd] = (3.0 if p.sigil==Sigils.PRISM else 4.0) if special else maxf(.4,arena.c.blow().tempo)
		if special:
			if chorus.answer(p.pos,identity(seat)):
				var credit := {}
				for person in chorus.credits:
					credit[person] = guilds.membership(person)
				guilds.award(credit,3)
				chorus.credits.clear()
				persist(seat)
			if chorus.blessing>0:
				p.hp = mini(100,p.hp+10)
		var radius: float = Path.reach(p.job,true) if special else arena.radius()
		if special and p.job==4:
			for ally in players.values():
				if p.pos.distance_to(ally.pos)<=radius:
					ally.hp = mini(100,ally.hp+14)
		if boss>0 and p.pos.distance_to(SENTINEL)<=radius:
			if special:
				if not wound(seat,Path.base_damage(p.job,true,0)+(5 if p.relic else 0)):
					arena.c.resound(Arena.FOE)
			else:
				arena.strike()

func simulate(dt):
	for seat in players:
		var p = players[seat]
		var input = inputs[seat]
		input.ttl -= dt
		var roll_step := Motion.roll_speed(p.get("roll",0.),dt)
		for key in ["dash","echo","strike","rush","jump","roll"]:
			p[key] = maxf(0,p.get(key,0.)-dt)
		var dir: Vector3 = input.dir if input.ttl>0 else Vector3.ZERO
		if roll_step>0.:
			dir = p.face*roll_step
		else:
			if dir.length()>0.05:
				p.face = dir.normalized()
			if p.get("run",false) or input.get("sprint",false):
				dir *= Motion.RUN
			dir *= 6.21 if p.sigil==Sigils.CURRENT else 5.4
			if arenas.has(seat):
				dir *= arenas[seat].c.speed()
		p.pos = world.land.walkable(p.pos,p.pos+dir*dt)
	patience = minf(Arena.PATIENCE,patience+dt*.16)
	held = maxf(0.,held-dt)
	for seat in arenas:
		arenas[seat].tick(dt)
		players[seat].art = arenas[seat].picture()
		if ripening<=0.:
			players[seat].ripe = Evolutions.ALL.keys().filter(func(e): return owed(players[seat],deeds[seat],e).is_empty())
	ripening = 2. if ripening<=0. else ripening-dt
	event.advance(dt)
	chorus.advance(dt)
	crypt_step(dt)
	if boss==0:
		respawn -= dt
		if respawn<=0:
			boss = fullness()
			spill = 0.
			pulse = 3
	elif held<=0.:
		pulse -= dt
		if pulse<=0:
			pulse = 3
			for seat in players:
				var p = players[seat]
				if p.pos.distance_to(SENTINEL)<=4 and p.rush<=0:
					hurt(seat,(15 if event.blessing>0 else 25)-(5 if p.sigil==Sigils.BASTION else 0),Valley.START)

func refresh_access():
	var previous := session.profiles
	var changed := session.refresh_roster()
	for seat in changed:
		guilds.invitations.erase(previous[seat])
		# Remove authority immediately, including peers still completing authentication.
		for id in session.authorized.keys():
			if session.authorized[id]==seat:
				session.cleanup(id)
				depart(id)
				multiplayer.disconnect_peer(id)
		paused.erase(seat)
		keys.erase(seat)
		print("ACCESS UPDATED ",seat)

func tick(dt,dir):
	clock += dt
	if server:
		if session:
			roster_poll -= dt
			if roster_poll<=0:
				roster_poll = 1.0
				refresh_access()
		expire(dt)
		simulate(dt)
	else:
		network_step(dt)
		for seat in actors:
			if players.has(seat) and actors[seat].visible:
				var p = players[seat]
				var actor = actors[seat]
				actor.network_pose(dt,p)
		draw(dt)
	if clock<0.05:
		return
	clock = fmod(clock,0.05)
	if server:
		var projected := public_charters()
		var region: Array = event.state()
		region.append(chorus.state(assigned(chorus.caller)))
		for id in seats:
			snapshot.rpc_id(id,players,boss,pulse,respawn,leader,rally,phase,hold,beat,projected,guilds.invitations.get(identity(seats[id]),-1),region)
	elif players.has(slot):
		steer.rpc_id(1,dir,Input.is_key_pressed(KEY_SHIFT))

# Company, circles and effects of every member, as the host pictured them.
func draw(dt: float):
	var row := []
	for seat in range(1,5):
		var here: bool = players.has(seat) and actors.has(seat) and actors[seat].visible and players[seat].has("art")
		row.append([players[seat].art if here else {"minions":[],"zones":[],"events":[]},actors[seat] if here else world.hero])
		if here:
			show.shape(world,actors[seat],players[seat].art.figure)
	show.draw(world,world.land,row,dt)

# Letters of the two pages the keys of the class need, for the client.
func plan(key: int) -> Dictionary:
	var me = players.get(slot,{})
	if me.get("vocation","")=="" or not key in Arena.KEYS:
		return {}
	var page := Vocations.page(me.vocation)
	match key:
		KEY_5: return page.arts[0]
		KEY_6: return page.arts[1]
		KEY_8: return page.specs[me.spec].art if me.spec else {}
	return Evolutions.page(me.rise).get("art",{}) if me.rise else {}

@rpc("authority","unreliable_ordered")
func snapshot(state: Dictionary,hp: int,warning: float,delay: float,captain: int,point: int,step: int,progress: float,wave: float,roster: Dictionary,invite: int,region: Array):
	if server or stopped or waiting or not state.has(slot):
		return
	attempts = 0
	silent = 0
	world.buttons[KEY_B].text = "G  Gruppo"
	guilds.charters = roster
	guilds.invitations[slot] = invite
	phase = step
	hold = progress
	beat = wave
	for i in world.land.plates.size():
		world.land.plates[i].visible = i/2==phase
	var before = players
	players = state
	if hp<boss:
		world.impact.play(world.land,1)
		world.impact.sparks(world.land,SENTINEL,Color("ffbc67"))
	boss = hp
	pulse = warning
	respawn = delay
	leader = captain
	rally = point
	monster.visible = boss>0
	Omen.ripen(danger,boss>0 and pulse<.85,1. if pulse>=.85 else 1.-pulse/.85)
	for seat in actors.keys():
		if not players.has(seat):
			actors[seat].queue_free()
			actors.erase(seat)
	for seat in players:
		var p = players[seat]
		if not actors.has(seat):
			actors[seat] = world.land.figure(p.pos,COLORS[seat-1],"79fff1")
			actors[seat].look = preload("res://champion.gd").attach(actors[seat],"hero")
			world.land.shape(actors[seat],Vector3.UP*2.35,Vector3.ONE*0.42,"79fff1","sphere").name = "Light"
		var actor = actors[seat]
		preload("res://wanderer.gd").dress_class(actor,p.job,COLORS[seat-1])
		actor.show()
		actor.sample(p.pos)
		actor.look_at(p.pos+p.face)
		if before.has(seat) and p.job>=0:
			var old = before[seat]
			if p.hp<old.hp:
				actor.recoil = .3
			for key in ["echo","strike"]:
				if p[key]>old[key]+.14:
					var magic: bool = key=="echo"
					if not magic:
						actor.hand *= -1
					var radius := Path.reach(p.job,magic)
					world.impact.cast(world.land,actor,p.job,magic,radius)
	var me = players[slot]
	world.hero.position = me.pos
	world.health = me.hp
	world.strike = me.strike
	world.echo = me.echo
	world.dash = me.dash
	world.running = me.get("run",false)
	world.jump = me.get("jump",0.)
	world.roll = me.get("roll",0.)
	if region.size()>5:
		chorus.receive(region[5])
	world.view()
	world.status.text = "Viandante %d   •   %s   •   Vita %d   •   Vittorie %d"%[slot,trade(me),me.hp,me.wins]
	if me.has("art"):
		var a: Dictionary = me.art
		var pool: Dictionary = Vocations.page(me.vocation).pool
		world.status.text += "   •   %s %d/%d"%[pool.name,int(a.pool),int(a.cap)]
	if me.relic:
		world.status.text += "   •   Prisma +5"
	if me.get("sigil",0):
		world.status.text += "   •   "+Sigils.NAMES[me.sigil]
	world.note.show()
	var group_info := "Gruppo %d/4   •   Capo %d   •   Raduno a %s"%[players.size(),leader,PLACES[rally]]
	world.note.text = group_info
	event.show_state(region,world,slot)
	var q = world.quest
	var prompt = preload("res://party_guide.gd").describe(self,slot in region[4])
	if q.chapter!="Guado":
		world.note.text = group_info
	if world.panel:
		var hint = world.panel.find_child("PartyObjective",true,false)
		if hint:
			hint.text = q.chapter+"   •   "+prompt+"\n"+q.detail
	world.task.text = prompt if q.ready_here else world.route()+"   •   "+prompt
	world.task.modulate = Color.WHITE
	world.buttons[KEY_E].text = "T   Agisci"
	world.buttons[KEY_F].text = "F   Raduno"
	world.buttons[KEY_F].visible = leader==slot
	if KEY_E in q.keys:
		world.buttons[KEY_E].text = "T   "+prompt.split(" ")[1]
	if me.pos.z < -70:
		world.buttons[KEY_E].text = "T   Esci"
		if phase<3:
			world.note.text = "Cripta %d/3   •   Onda tra %.1f s   •   L Schiva"%[phase+1,beat]
			world.task.modulate = Color("ff6655") if beat<0.85 else Color.WHITE
	elif q.chapter=="Coro":
		world.note.text = "Uno chiama al pozzo, l’altro risponde nei cerchi"
		if chorus.remaining>0:
			world.note.text = "Coro %d/3   •   %d s   •   "%[chorus.step,ceili(chorus.remaining)]
			world.note.text += "Richiamo di %d • %.1f s"%[chorus.caller,chorus.response] if chorus.response>0 else "Serve un richiamo"
	elif q.chapter=="Sentinella" and boss and world.near(SENTINEL,8):
		world.note.text = "Onda tra %.1f s   •   Esci dalle crepe o usa Schiva"%pulse
	elif me.pos.z<63 and chorus.blessing>0:
		world.note.text += "   •   Coro %d s"%ceili(chorus.blessing)
	chorus.display(world.land,true)
	q.follow(world,world.next_point())
	if me.get("art",{}).get("words",""):
		world.note.text = me.art.words
	if invite>=0:
		world.note.text = "G   Invito alla gilda "+guilds.NAMES[invite]

@rpc("any_peer","reliable")
func guild_command(action_name: String, target: int):
	var id := multiplayer.get_remote_sender_id()
	if not server or not seats.has(id):
		return
	var seat = seats[id]
	var online := {}
	for active in players:
		online[identity(active)] = true
	if action_name in ["invite","promote"]:
		if not players.has(target):
			return
		target = identity(target)
	if guilds.change(identity(seat),action_name,target,online):
		if action_name=="leave":
			if event.delivered.has(identity(seat)):
				event.delivered[identity(seat)] = -1
			for group in [helpers,contributors]:
				if group.has(seat):
					group[seat] = -1
		persist(seat)

static func trade(p: Dictionary) -> String:
	if p.get("rise",""):
		return Evolutions.page(p.rise).name
	return Vocations.page(p.vocation).name if p.get("vocation","") else "Senza classe"

func action(key):
	if joined_from_menu and not players.has(slot) and key in [KEY_G,KEY_B,KEY_ESCAPE]:
		world.return_to_campaign()
		return
	if stopped and key==KEY_E:
		attempts = 0
		connect_client()
		return
	if world.panel:
		world.close()
		return
	if not players.has(slot):
		return
	if key in [KEY_B,KEY_G]:
		world.menu_party()
	else:
		command.rpc_id(1,key)

func crypt_step(dt):
	var inside := []
	for seat in players:
		if players[seat].pos.z< -70:
			inside.append(seat)
	if inside.is_empty():
		phase = 0
		hold = 0
		beat = 6
		helpers.clear()
		return
	if phase>=3:
		return
	beat -= dt
	if beat<=0:
		beat = 6
		for seat in inside:
			var p = players[seat]
			if p.rush<=0 and not Motion.over_ring(p.get("jump",0.)):
				hurt(seat,19 if p.sigil==Sigils.BASTION else 24,Valley.CRYPT)
	var occupied := {}
	for seat in inside:
		for pos in Valley.PAIRS[phase]:
			if players[seat].pos.distance_to(Valley.CRYPT+pos)<=1.35:
				occupied[pos] = seat
	if occupied.size()!=2:
		hold = 0
		return
	hold += dt
	if hold>=1.5:
		for seat in occupied.values():
			helpers[seat] = guilds.membership(identity(seat))
		hold = 0
		phase += 1
		if phase==3:
			var eligible := {}
			for seat in inside:
				if helpers.has(seat):
					eligible[seat] = helpers[seat]
			profile_award(eligible,2)
			for seat in inside:
				if helpers.has(seat):
					players[seat].relic = true
					persist(seat)

func leave():
	stopped = true
	waiting = false
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	socket.close()
	if session:
		session.clear()
	resume_key = ""
