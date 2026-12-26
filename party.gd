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
# A private group may be asleep: its host starts with the first who knocks, and
# that takes a minute or so. Until then the attempts are not counted.
const WAKE_SECONDS := 180.0
const KNOCK_SECONDS := 3.0
var resume_key := ""
var keys := {}
var paused := {}
var attempts := 0
var knocking := 0.0
var retry_in := -1.0
var waiting := false
var stopped := false
var silent := 0.0
var seats := {}
var players := {}
var inputs := {}
var actors := {}
var profile := ConfigFile.new()
var boss := LIFE
var respawn := 0.0
var contributors := {}
var clock := 0.0
# The rules of the classes, one for each member, and what each has practised.
# Only the host fills them.
const Arena = preload("res://party_arena.gd")
const Vocations = preload("res://vocations.gd")
const Evolutions = preload("res://evolutions.gd")
const Fight = preload("res://party_fight.gd")
const Look = preload("res://party_look.gd")
# Life of the Sentinel for one member, and what each other brings.
const LIFE := 2000
const MORE := 2100
var fight: Fight
var arenas := {}
var deeds := {}
var patience := Arena.PATIENCE
var spill := 0.
var ripening := 0.
var show = null
# Race, features and name of every member, as the host has accepted them.
var looks := {}
# The character of the journey who has come in from the menu, if any.
var guest := {}
var frames: Control
# How each figure was moving, to carry it on between two snapshots.
var drift := {}
var age := 0.
var told := ""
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
	if get_tree().has_meta("pending_look"):
		guest = get_tree().get_meta("pending_look")
		get_tree().remove_meta("pending_look")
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
		fight = Fight.new(self)
		var result := profile.load(save_file)
		if result!=OK and result!=ERR_FILE_NOT_FOUND:
			push_error("Cannot load party.cfg")
			get_tree().quit(1)
			return
		guilds.charters = profile.get_value("social","charters",{})
		multiplayer.peer_disconnected.connect(depart)
		if socket.create_server(session.port if session else PORT,session.address if session else "127.0.0.1",session.tls if session else null)!=OK:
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
		world.hero.hide()
		world.duel = preload("res://party_duel.gd").new()
		world.duel.open_group(world)
		frames = preload("res://party_hud.gd").new()
		frames.setup(world,self)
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
	if knocking>0:
		await_host()
	world.buttons[KEY_E].text = "T   Agisci"
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	socket.close()
	socket = WebSocketMultiplayerPeer.new()
	# Pictures of the fight wait here while a slow device draws or loads: with
	# the common 64 KB a pause of a second would lose some.
	socket.inbound_buffer_size = 1<<20
	socket.handshake_timeout = 20
	var endpoint := session.endpoint if session else "ws://127.0.0.1:%d"%PORT
	if socket.create_client(endpoint,session.tls if session else null)!=OK:
		fail("Errore di rete")
		return
	multiplayer.multiplayer_peer = socket

func await_host():
	world.status.text = "Riprendo il collegamento…" if resume_key else "Il gruppo si sta svegliando…"
	world.task.text = "Può servire un minuto"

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
	drift.clear()
	world.duel.lost_touch(world)
	world.choosing = false
	world.set_physics_process(true)
	world.reset_touch()
	world.close()
	world.quest.hide()
	world.status.text = reason
	if joined_from_menu:
		world.buttons[KEY_B].text = "Indietro"
	world.note.hide()
	if session and not permanent and knocking<WAKE_SECONDS:
		waiting = true
		retry_in = KNOCK_SECONDS
		await_host()
	elif permanent or attempts>=BACKOFF.size():
		stopped = true
		world.task.text = "T   Riprova la connessione"
		world.buttons[KEY_E].text = "Riprova"
	else:
		waiting = true
		retry_in = BACKOFF[attempts]
		attempts += 1
	# Back to the plain page: a reason, and a way out.
	world.skin.refresh(0.)

func network_step(dt):
	if stopped:
		return
	if session and not players.has(slot):
		knocking += dt
	if waiting:
		retry_in -= dt
		if not session or knocking>=WAKE_SECONDS:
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
	fight.dismiss(seat)
	# The others hear of it with the next arrival: nobody asks before.
	looks.erase(seat)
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
		"echo":0.0,"strike":0.0,"dash":0.0,"rush":0.0,"jump":0.,"roll":0.,"run":false,"face":Vector3.FORWARD,"origin":0}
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
	publish()
	inputs[seat] = {"dir":Vector3.ZERO,"ttl":0.0}

@rpc("authority","reliable")
func grant(proof: String):
	resume_key = proof
	knocking = 0
	if guest:
		present.rpc_id(1,guest.origin,guest.visage,guest.name)

# What everybody looks like travels once, not with every snapshot.
func publish():
	for id in seats:
		faces.rpc_id(id,looks)

@rpc("authority","reliable")
func faces(all: Dictionary):
	looks = all

func look_of(seat: int) -> Array:
	return looks.get(seat,[0,[],""])

func called(seat: int) -> String:
	var word: String = look_of(seat)[2]
	return word if word else "Viandante %d"%seat

@rpc("any_peer","reliable")
func present(origin: int,visage: Array,title: String):
	var id := multiplayer.get_remote_sender_id()
	if server and seats.has(id) and visage.size()<32 and title.length()<80:
		appear(seats[id],origin,visage,title)

# A member shows a face. Not in a fight: the race brings an art of its own.
func appear(seat: int,origin: int,visage: Array,title: String) -> bool:
	if fight.fighting(seat):
		return false
	looks[seat] = Look.tidy(origin,visage,title)
	players[seat].origin = looks[seat][0]
	var key := str(identity(seat))
	for i in 3:
		profile.set_value(key,["origin","visage","name"][i],looks[seat][i])
	store()
	publish()
	return true

@rpc("authority","reliable")
func reject():
	fail("Posto occupato o riservato",true)
	socket.close()

func _notification(what):
	if what==NOTIFICATION_PREDELETE:
		for seat in arenas:
			arenas[seat].release()
		if fight:
			fight.release()

func persist(seat):
	for key in ["job","wins","oath","relic","ferry","sigil","vocation","spec","rise","risen"]:
		profile.set_value(str(identity(seat)),key,players[seat][key])
	profile.set_value(str(identity(seat)),"deeds",deeds[seat])
	store()

func store():
	profile.set_value("social","charters",guilds.charters)
	if profile.save(save_file+".tmp")!=OK or DirAccess.rename_absolute(save_file+".tmp",save_file)!=OK:
		push_error("Cannot persist party")

# Class, path and evolutions of a member, each checked against what exists.
func learn(seat: int,key: String):
	looks[seat] = Look.tidy(profile.get_value(key,"origin",0),profile.get_value(key,"visage",[]),profile.get_value(key,"name",""))
	players[seat].origin = looks[seat][0]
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
	fight.settle(seat)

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
	fight.won()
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
			arenas[winner].c.slew(Arena.FOE,fight.foe.at)
		persist(winner)
	contributors.clear()
	return true

# More members in the fight, or stronger ones, more life.
func fullness() -> int:
	return int((LIFE+MORE*maxi(0,fight.ranks.size()-1))*fight.grade())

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
			if fight.saved(seat):
				p.hp = 40
				return
			arenas[seat].c.clear()
		p.hp = 100
		p.pos = home
		fight.fell(seat)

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
	elif key in [KEY_J,KEY_K,KEY_L,KEY_U,KEY_V,KEY_H,KEY_7] or key in Arena.KEYS:
		fight.press(seat,key)

# An Echo with nobody to strike: the choir, and care for whoever is near.
func listen(seat: int):
	var p = players[seat]
	if chorus.answer(p.pos,identity(seat)):
		var credit := {}
		for person in chorus.credits:
			credit[person] = guilds.membership(person)
		guilds.award(credit,3)
		chorus.credits.clear()
		persist(seat)
	if chorus.blessing>0:
		p.hp = mini(100,p.hp+10)
	if p.job==4:
		for ally in players.values():
			if p.pos.distance_to(ally.pos)<=Path.reach(p.job,true):
				ally.hp = mini(100,ally.hp+14)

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
			if (p.get("run",false) or input.get("sprint",false)) and not fight.fighting(seat):
				dir *= Motion.RUN
			dir *= 6.21 if p.sigil==Sigils.CURRENT else 5.4
			if arenas.has(seat):
				dir *= arenas[seat].c.speed()
		p.pos = world.land.walkable(p.pos,p.pos+dir*dt)
	patience = minf(Arena.PATIENCE,patience+dt*.16)
	for seat in arenas:
		arenas[seat].tick(dt)
	fight.tick(dt)
	for seat in arenas:
		players[seat].art = arenas[seat].picture()
		players[seat].duel = fight.picture(seat)
		if ripening<=0.:
			players[seat].ripe = Evolutions.ALL.keys().filter(func(e): return owed(players[seat],deeds[seat],e).is_empty())
	ripening = 2. if ripening<=0. else ripening-dt
	event.advance(dt)
	chorus.advance(dt)
	crypt_step(dt)
	if boss==0:
		respawn -= dt
		if respawn<=0:
			fight.rest_()
			fight.home()
			boss = fullness()
			spill = 0.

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
		age += dt
		for seat in actors:
			if players.has(seat) and actors[seat].visible:
				var p = players[seat]
				var actor = actors[seat]
				# Snapshots come twenty times a second, the picture more often.
				actor.position = p.pos+drift.get(seat,Vector3.ZERO)*minf(age,.06)
				actor.threatened = p.has("duel") and p.duel.war
				actor.network_pose(dt,p)
		draw(dt)
		if players.has(slot):
			world.heft.tick(dt)
			world.gore.tick(world,dt)
			world.message_time = maxf(0.,world.message_time-dt)
			world.duel.pass_time(world,dt)
			world.view()
	if clock<0.05:
		return
	clock = fmod(clock,0.05)
	if server:
		var projected := public_charters()
		var region: Array = event.state()
		region.append(chorus.state(assigned(chorus.caller)))
		for id in seats:
			snapshot.rpc_id(id,players,boss,fight.foe.state()+[fight.events],respawn,leader,rally,phase,hold,beat,projected,guilds.invitations.get(identity(seats[id]),-1),region)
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
func snapshot(state: Dictionary,hp: int,foe: Array,delay: float,captain: int,point: int,step: int,progress: float,wave: float,roster: Dictionary,invite: int,region: Array):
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
	if hp<=0 and boss>0:
		world.duel.felled(world)
	boss = hp
	respawn = delay
	leader = captain
	rally = point
	for seat in actors.keys():
		if not players.has(seat):
			actors[seat].queue_free()
			actors.erase(seat)
			drift.erase(seat)
	for seat in players:
		var p = players[seat]
		if not actors.has(seat):
			actors[seat] = world.land.figure(p.pos,COLORS[seat-1],"79fff1")
			actors[seat].look = preload("res://champion.gd").attach(actors[seat],"hero")
			world.land.shape(actors[seat],Vector3.UP*2.65,Vector3.ONE*0.42,"79fff1","sphere").name = "Light"
			if seat==slot:
				# The hero of the world is the figure that everybody sees.
				world.hero.queue_free()
				world.hero = actors[seat]
			else:
				var sign_ := Label3D.new()
				sign_.name = "Sign"
				sign_.billboard = BaseMaterial3D.BILLBOARD_ENABLED
				sign_.font = preload("res://assets/fonts/alegreya-latin-700-normal.woff2")
				sign_.font_size = 44
				sign_.outline_size = 12
				# As large far away as near.
				sign_.fixed_size = true
				sign_.pixel_size = .0007
				sign_.modulate = Color(COLORS[seat-1]).lightened(.5)
				sign_.position = Vector3.UP*2.35
				actors[seat].add_child(sign_)
		var actor = actors[seat]
		dress(seat,actor,p)
		actor.show()
		actor.sample(p.pos)
		var stride: Vector3 = p.pos-before[seat].pos if before.has(seat) else Vector3.ZERO
		drift[seat] = stride/.05 if stride.length()<.8 else Vector3.ZERO
		actor.look_at(p.pos+p.face)
		if before.has(seat) and p.job>=0:
			var old = before[seat]
			if p.hp<old.hp:
				actor.recoil = .3
			if p.get("cast",0)>old.get("cast",0):
				actor.look.play("Cast",.06,3.)
				actor.look.action = .5
			for key in ["echo","strike"]:
				if p[key]>old[key]+.14:
					var magic: bool = key=="echo"
					if not magic:
						actor.overhead = p.get("over",false)
						actor.hand = 1 if actor.overhead else -actor.hand
					elif p.get("cast",0)>old.get("cast",0):
						# A spell flies to its enemy: nothing opens underfoot.
						continue
					var radius := Path.reach(p.job,magic)
					world.impact.cast(world.land,actor,p.job,magic,radius)
			if p.get("duel",{}).get("casting",[]):
				actor.look.play("Cast",.06,1.2)
				actor.look.action = .3
	var me = players[slot]
	world.hero.position = me.pos
	world.running = me.get("run",false)
	age = 0.
	world.duel.read(world,self,me,foe)
	world.duel.tell(world,self,foe[-1])
	if guest and guest.get("vocation","") and me.vocation=="":
		# Whoever arrives with a character arrives with its trade.
		calling.rpc_id(1,"vocation",guest.vocation)
		guest.vocation = ""
	if region.size()>5:
		chorus.receive(region[5])
	world.view()
	frames.line = ""
	frames.alarm = false
	event.show_state(region,world,slot)
	var q = world.quest
	var prompt = preload("res://party_guide.gd").describe(self,slot in region[4])
	if world.panel:
		var hint = world.panel.find_child("PartyObjective",true,false)
		if hint:
			hint.text = q.chapter+"   •   "+prompt+"\n"+q.detail
	world.task.text = prompt if q.ready_here else world.route()+"   •   "+prompt
	world.task.modulate = Color.WHITE
	world.buttons[KEY_E].text = "T   Agisci"
	world.buttons[KEY_F].text = "F   Raduno"
	world.buttons[KEY_F].visible = leader==slot and not world.duel.fighting
	if KEY_E in q.keys:
		world.buttons[KEY_E].text = "T   "+prompt.split(" ")[1]
	if me.pos.z < -70:
		world.buttons[KEY_E].text = "T   Esci"
		if phase<3:
			frames.line = "Cripta %d/3   •   Onda tra %.1f s"%[phase+1,beat]
			frames.alarm = beat<.85
	elif q.chapter=="Coro":
		frames.line = "Uno chiama al pozzo, l’altro risponde nei cerchi"
		if chorus.remaining>0:
			frames.line = "Coro %d/3   •   %d s   •   "%[chorus.step,ceili(chorus.remaining)]
			frames.line += "Richiamo di %s • %.1f s"%[called(chorus.caller),chorus.response] if chorus.response>0 else "Serve un richiamo"
	elif me.pos.z<63 and chorus.blessing>0:
		frames.line = "Coro   •   %d s"%ceili(chorus.blessing)
	chorus.display(world.land,true)
	q.follow(world,world.next_point())
	var words: String = me.get("art",{}).get("words","")
	if words!=told:
		told = words
		if words:
			world.say(words)
	if invite>=0:
		frames.line = "G   Invito alla gilda "+guilds.NAMES[invite]

# A figure takes the class, the path and the face of its member. The clothes
# are those the journey gives to the same character, see champion.gd "outfit".
func dress(seat: int,actor,p: Dictionary):
	preload("res://wanderer.gd").dress_class(actor,p.job,COLORS[seat-1])
	var now := [p.job,p.get("vocation",""),look_of(seat)]
	if actor.get_meta("dressed",[])==now:
		return
	actor.set_meta("dressed",now)
	actor.look.outfit(Look.figure(p,look_of(seat)))
	if actor.has_node("Sign"):
		actor.get_node("Sign").text = called(seat)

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
		knocking = 0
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
