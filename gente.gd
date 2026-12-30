extends RefCounted

# People with a day of their own: hours and places, one line of the table
# PEOPLE. Close to the hero they walk it along the paths of their village; from
# afar nobody walks, they are simply where the hour wants them (abstract),
# looked at once a second. Trouble sends them indoors and brings the guards
# out. Each living land extends this with its tables: see valbruma_gente.gd
# and contrada_gente.gd.
const Look = preload("res://champion.gd")
const Foley = preload("res://foley.gd")
const SEEN := 62.
const DRAWN := 44.
const LIVELY := 30.
const PACE := 1.55
const REACH := 2.7
# The tables of a land, filled by whoever extends this.
# PLACES, name of a place: where one stands, which way one looks, whether it
# is indoors. WAYS: corners that only serve to walk by. PEOPLE, by id: name,
# trade, body, dye, hair, height, day (hours and places).
var PLACES := {}
var WAYS := []
var PEOPLE := {}
# They carry a spear and stand up to whoever comes.
var GUARDS := []
# What they shout when something is near.
var FEAR := ["Dentro, dentro!","Chiudi la porta!","Aiuto!","Alle case!"]
var keeper
var viva:
	get:
		return keeper.get_ref()
var land
var actors := {}
var state := {}
var net := AStar3D.new()
var nodes := []
var pairs := []
var woven := false
var said := {}
var clock := 0.
var sweep := 0.
var bark := 9.

func build(g,region):
	keeper = weakref(region)
	land = g.land
	for one in WAYS:
		nodes.append(one)
	for id in PLACES:
		nodes.append(PLACES[id][0])
	for i in nodes.size():
		net.add_point(i,at(nodes[i]))
		for j in i:
			if nodes[i].distance_to(nodes[j])<15. and joined(nodes[i],nodes[j]):
				pairs.append([i,j])
	for id in PEOPLE:
		state[id] = {"place":"","at":nodes[0],"path":[],"in":true,"fear":0.,"arm":0.,"turn":0.}

func at(p: Vector2) -> Vector3:
	return land.terra.on(p.x,p.y)

# The figure is made the first time somebody can see it.
func body(id: String) -> Node3D:
	if actors.has(id):
		return actors[id]
	var plan: Array = PEOPLE[id]
	var actor: Node3D = land.body(at(state[id].at))
	actor.look = Look.attach(actor,plan[2],plan[3],"",plan[4])
	lend(actor.look,plan[2])
	actor.scale *= plan[5]
	actor.set_meta("throat","man" if plan[2]!="mira" else "woman")
	for spec in [["plate",2.42,34,"ffe2a8"],["voice",2.74,30,"f4ead8"]]:
		var l := Label3D.new()
		l.name = spec[0]
		l.position.y = spec[1]
		l.font_size = spec[2]
		l.outline_size = 9
		l.pixel_size = .0009
		l.fixed_size = true
		l.modulate = Color(spec[3])
		l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		l.visibility_range_end = 15.
		actor.add_child(l)
	if id in GUARDS:
		var spear := Node3D.new()
		actor.add_child(spear)
		spear.position = Vector3(.4,.75,-.16)
		land.shape(spear,Vector3(0,.35,0),Vector3(.045,2.3,.045),"795641",1)
		land.shape(spear,Vector3(0,1.6,0),Vector3(.1,.34,.05),"8a7a5a",0)
		for part in spear.get_children():
			part.set_meta("shown",true)
	actors[id] = actor
	return actor

# Residents were made to stand and talk: they have the bones of the hero but
# not the steps. These are lent from the hero, one copy for each body, with
# the hips at their own height and every other bone as long as it is.
static var steps := {}

static func lend(look,kind: String):
	if not steps.has(kind):
		var donor: Node3D = Look.read("hero").instantiate()
		var from: AnimationPlayer = donor.find_children("*","AnimationPlayer",true,false)[0]
		var bones: Skeleton3D = donor.find_children("*","Skeleton3D",true,false)[0]
		var own: Animation = look.player.get_animation("Wait")
		var root := String(own.track_get_path(0).get_concatenated_names())
		var hips := bones.find_bone("pelvis")
		var rate: float = look.skeleton.get_bone_rest(look.skeleton.find_bone("pelvis")).origin.length()/bones.get_bone_rest(hips).origin.length()
		var library := AnimationLibrary.new()
		for id in ["Walk","Jog","Slash1"]:
			var clip: Animation = from.get_animation(id).duplicate()
			clip.loop_mode = Animation.LOOP_NONE if id=="Slash1" else Animation.LOOP_LINEAR
			for t in range(clip.get_track_count()-1,-1,-1):
				var bone := String(clip.track_get_path(t).get_concatenated_subnames())
				var sort := clip.track_get_type(t)
				if sort==Animation.TYPE_SCALE_3D or sort==Animation.TYPE_POSITION_3D and bone!="pelvis":
					clip.remove_track(t)
					continue
				clip.track_set_path(t,NodePath(root+":"+bone))
				if sort==Animation.TYPE_POSITION_3D:
					for k in clip.track_get_key_count(t):
						clip.track_set_key_value(t,k,clip.track_get_key_value(t,k)*rate)
			library.add_animation(id,clip)
		donor.free()
		steps[kind] = library
	look.player.add_animation_library("step",steps[kind])

func present(g,id: String) -> bool:
	return not g.spirit and viva.open(g) and there(g,id)

# Where the hour, the story and what is happening want somebody.
func wish(g,id: String) -> String:
	var special: String = viva.tales.summons(g,id)
	if special:
		return special
	if id==viva.lost():
		return "perso"
	special = called(g,id)
	return special if special else at_hour(id)

# --------------------------------------------------- what each land adds

# Whether two corners may be joined by a path.
func joined(_a: Vector2,_b: Vector2) -> bool:
	return true

# Whether somebody is in this land at all, by what happened.
func there(_g,_id: String) -> bool:
	return true

# A place that what is happening wants before the hour, or nothing.
func called(_g,_id: String) -> String:
	return ""

# Where one runs to.
func shelter(s: Dictionary) -> String:
	var best := ""
	var least := INF
	for id in PLACES:
		var gap: float = PLACES[id][0].distance_to(s.at)
		if PLACES[id][2] and gap<least:
			least = gap
			best = id
	return best

func line(_g,_id: String) -> String:
	return ""

func barks(_g,_id: String) -> Array:
	return []

func services(_g,_id: String) -> Array:
	return []

# Who found somebody lost, and what is said.
func found(_g,_id: String):
	pass

func at_hour(id: String) -> String:
	var day: Array = PEOPLE[id][6]
	var place: String = day[-1][1]
	var best := -1.
	for row in day:
		if row[0]<=viva.clock.hour and row[0]>best:
			best = row[0]
			place = row[1]
	if best<0.:
		# Before the first hour of the list it is still the night before.
		var late := -1.
		for row in day:
			if row[0]>late:
				late = row[0]
				place = row[1]
	return place

func spot(id: String) -> Vector2:
	return state[id].at

func where(id: String) -> Vector3:
	return at(state[id].at)

func shown(id: String) -> bool:
	return actors.has(id) and actors[id].visible

func refresh(g):
	for id in PEOPLE:
		if actors.has(id) and not present(g,id):
			actors[id].hide()
	sweep = 0.

func sleep():
	for id in actors:
		actors[id].hide()

func goal(place: String) -> Vector2:
	return viva.lost_at() if place=="perso" else PLACES[place][0]

# Whoever finds a corner already taken stands beside whoever is there.
func seat(id: String,place: String) -> Vector2:
	var p := goal(place)
	if place=="perso" or PLACES[place][2]:
		return p
	var free := func(q: Vector2) -> bool:
		for other in PEOPLE:
			var s: Dictionary = state[other]
			if other!=id and s.get("on",false) and s.place==place and s.get("seat",p).distance_to(q)<1.3:
				return false
		return true
	if free.call(p):
		return p
	for i in 8:
		var q := p+Vector2.from_angle(PLACES[place][1]+i*TAU/8.)*1.5
		var clear: Vector3 = land.walkable(at(p),at(q))
		if Vector2(clear.x,clear.z).distance_to(q)<.1 and free.call(q):
			return q
	return p

func tick(g,dt: float):
	clock += dt
	var here := Vector2(g.hero.position.x,g.hero.position.z)
	if not woven:
		weave(10)
	sweep -= dt
	var looked := sweep<=0.
	if looked:
		sweep = .5
	bark -= dt
	for id in PEOPLE:
		var s: Dictionary = state[id]
		if looked:
			plan(g,id,s,here)
		if not s.get("on",false):
			continue
		var gap: float = here.distance_to(s.at)
		if gap<SEEN:
			live(g,id,s,dt,gap)

# Twice a second: who is here, where they should be, whether they are afraid.
func plan(g,id: String,s: Dictionary,here: Vector2):
	s.on = present(g,id)
	if not s.on:
		if actors.has(id):
			actors[id].hide()
		s.place = ""
		return
	var place := wish(g,id)
	var away: float = here.distance_to(s.at)
	s.fear = maxf(0.,s.fear-.5)
	for key in g.foes:
		var foe = g.foes[key]
		var gap := Vector2(foe.actor.position.x,foe.actor.position.z).distance_to(s.at)
		if gap<15. and foe.get("alert")==true or gap<8.:
			s.fear = 6.
	if s.fear>0. and id not in GUARDS and not s.in and place!="perso":
		place = shelter(s)
	if id==viva.lost() and viva.event_step==1:
		s.place = "perso"
		return
	if place!=s.place:
		s.place = place
		s.seat = seat(id,place)
		if away>SEEN or here.distance_to(s.seat)>SEEN and away>40. or not woven or not s.has("seen"):
			s.at = s.seat
			s.path = []
			s.seen = true
		else:
			s.path = route(s.at,s.seat)
	elif away>SEEN and s.path:
		s.at = s.seat
		s.path = []
	var arrived: bool = s.path.is_empty()
	s.in = arrived and place!="perso" and PLACES[place][2]
	# A phone on the lowest quality draws fewer bodies, and nobody far throws a
	# shadow: it would cost as much as the body and nobody would see it.
	var show: bool = away<(DRAWN if g.quality.choice!=3 else DRAWN*.62) and not s.in
	if show:
		var actor := body(id)
		if not actor.visible:
			actor.position = at(s.at)
			if arrived and place!="perso":
				actor.rotation.y = PLACES[place][1]
			actor.show()
		var news: String = viva.tales.news(g,id)
		var plate: Label3D = actor.get_node("plate")
		plate.text = (news+"\n" if news else "")+PEOPLE[id][0]
		plate.visibility_range_end = 32. if news else 13.
		shade(actor,away<15.)
	elif actors.has(id):
		actors[id].hide()

func shade(actor: Node3D,on: bool):
	if actor.has_meta("shade") and actor.get_meta("shade")==on:
		return
	actor.set_meta("shade",on)
	for mesh: MeshInstance3D in actor.look.find_children("*","MeshInstance3D",true,false):
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if on else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func live(g,id: String,s: Dictionary,dt: float,gap: float):
	if not shown(id):
		if s.path and gap<SEEN:
			step(s,dt,PACE)
		return
	var actor: Node3D = actors[id]
	var before: Vector3 = actor.position
	var quick: bool = s.fear>0.
	if id==viva.lost() and viva.event_step==1:
		# He holds on to the cloak of who found him.
		var way := Vector2(g.hero.position.x,g.hero.position.z)-s.at as Vector2
		if way.length()>1.9:
			s.at += way.normalized()*minf(dt*(5.2 if way.length()>5. else 3.6),way.length()-1.8)
	elif id in GUARDS and s.fear>0. and stand(g,id,s,dt):
		pass
	elif s.path:
		step(s,dt,PACE*(2.4 if quick else 1.)*(1.35 if PEOPLE[id][5]<.8 else 1.))
	var p := at(s.at)
	actor.position = p
	var moved := before.distance_to(p)
	if gap>LIVELY and int(clock*8.)%2:
		return
	var way: Vector3 = p-before
	if moved>.002:
		actor.rotation.y = lerp_angle(actor.rotation.y,atan2(-way.x,-way.z),1.-exp(-dt*8.))
		actor.look.play("step/Jog" if quick or moved/maxf(dt,.001)>2.6 else "step/Walk",.25)
	elif s.arm<=0.:
		var close: Vector3 = g.hero.position-p
		if gap<5. and gap>.3 and not g.duel.fighting:
			actor.rotation.y = lerp_angle(actor.rotation.y,atan2(-close.x,-close.z),1.-exp(-dt*2.6))
		elif PLACES.has(s.place):
			actor.rotation.y = lerp_angle(actor.rotation.y,PLACES[s.place][1],1.-exp(-dt*1.4))
		actor.look.play("Talk" if gap<3. or chatting(id,s) else "Wait",.4)
	if gap<LIVELY:
		actor.look.player.advance(dt)
	speak_up(g,id,s,actor,dt,gap)

# Two who share a corner talk to each other.
func chatting(id: String,s: Dictionary) -> bool:
	for other in PEOPLE:
		if other!=id and state[other].get("on",false) and state[other].path.is_empty() and state[other].at.distance_to(s.at)<4.2:
			return int(clock*.25+id.length())%2==0
	return false

func step(s: Dictionary,dt: float,speed: float):
	var left := dt*speed
	while left>0. and s.path:
		var next: Vector2 = s.path[0]
		var gap: float = s.at.distance_to(next)
		if gap<=left:
			s.at = next
			s.path.pop_front()
			left -= gap
		else:
			s.at += (next-s.at).normalized()*left
			left = 0.

# Guards go towards whoever threatens the village and strike now and then.
func stand(g,id: String,s: Dictionary,dt: float) -> bool:
	var near_ = null
	var least := 14.
	for foe in g.foes.values():
		var gap := Vector2(foe.actor.position.x,foe.actor.position.z).distance_to(s.at)
		if gap<least:
			least = gap
			near_ = foe
	if not near_:
		return false
	var p := Vector2(near_.actor.position.x,near_.actor.position.z)
	s.path = []
	s.place = ""
	s.arm = maxf(0.,s.arm-dt)
	if least>2.2:
		var to: Vector3 = land.walkable(at(s.at),at(s.at+(p-s.at).normalized()*dt*3.4))
		s.at = Vector2(to.x,to.z)
	elif s.arm<=0.:
		s.arm = 2.1
		var actor: Node3D = actors[id]
		var way: Vector3 = near_.actor.position-actor.position
		actor.rotation.y = atan2(-way.x,-way.z)
		actor.look.play("step/Slash1",.1,0.)
		Foley.at(land,actor.position,"swing",-8.)
		# They help, they never finish: the last blow is the hero's.
		g.remaining[near_.key] = maxi(1,g.remaining[near_.key]-9)
	return true

func route(from: Vector2,to: Vector2) -> Array:
	var a := net.get_closest_point(at(from))
	var b := net.get_closest_point(at(to))
	var out := []
	for i in net.get_id_path(a,b):
		out.append(nodes[i])
	if out.is_empty() or out[-1].distance_to(to)>.1:
		out.append(to)
	# No going back to a corner already passed.
	if out.size()>1 and from.distance_to(out[1])<out[0].distance_to(out[1]):
		out.pop_front()
	return out

# Which corners see each other, a few at a time so that nobody notices.
func weave(many: int):
	for i in many:
		if pairs.is_empty():
			woven = true
			return
		var pair: Array = pairs.pop_back()
		var a := at(nodes[pair[0]])
		var b := at(nodes[pair[1]])
		var n := ceili(a.distance_to(b)/.7)
		var clear := true
		for k in range(1,n):
			var p := a.lerp(b,k/float(n))
			var q: Vector3 = land.walkable(p,p)
			if Vector2(p.x-q.x,p.z-q.z).length()>.08:
				clear = false
				break
		if clear:
			net.connect_points(pair[0],pair[1])

# ----------------------------------------------------------- few words

func speak_up(g,id: String,s: Dictionary,actor: Node3D,dt: float,gap: float):
	var l: Label3D = actor.get_node("voice")
	if s.turn>0.:
		s.turn -= dt
		if s.turn<=0.:
			l.text = ""
	if bark>0. or gap>9. or g.duel.fighting and s.fear<=0.:
		return
	bark = 11.+4.*sin(clock)
	var list: Array = FEAR if s.fear>0. else barks(g,id)
	if list:
		l.text = list[(int(clock*7.)+id.length())%list.size()]
		s.turn = 4.5

# ------------------------------------------------------------ talking

func at_hand(g) -> String:
	var best := ""
	var least := REACH
	for id in actors:
		if shown(id) and (state[id].fear<=0. or state[id].place=="perso"):
			var gap: float = g.hero.position.distance_to(actors[id].position)
			if gap<least:
				least = gap
				best = id
	return best

func verb(g) -> String:
	var id := at_hand(g)
	if id=="":
		return ""
	if id==viva.lost():
		return "Accompagna" if viva.event_step==0 else ""
	return "Parla"

func interact(g):
	var id := at_hand(g)
	if id==viva.lost():
		viva.event_step = 1
		viva.event_left = 9999.
		found(g,id)
		return
	talk(g,id)

func talk(g,id: String):
	var plan: Array = PEOPLE[id]
	var head: String = plan[0].to_upper()+"   •   "+plan[1].to_upper()
	var page: Dictionary = viva.tales.speech(g,id)
	var rows: Array = page.get("rows",[])
	var story: String = page.get("say","")
	if story=="":
		story = line(g,id)
	if not page.get("only",false):
		rows = rows+services(g,id)
	rows = rows+[[page.get("leave","A presto"),g.close]]
	g.land.road.sheet(g,head,story,rows)

func rest(g,to: float):
	g.close()
	viva.sleep(g,to)
	g.health = 100
	for id in PEOPLE:
		state[id].place = ""
		state[id].erase("seen")
	sweep = 0.
	g.say("Hai riposato • Sono le %02d:00"%int(to))
	Foley.play(g.land,"cloth",-5.,.7)
	g.refresh()
	g.save()

func brew(g):
	g.close()
	if g.satchel.tonics>=9:
		g.say("Non puoi portare altri tonici.")
		return
	viva.herbs -= 3
	g.satchel.tonics += 1
	g.say("Un tonico di %s • Ora ne hai %d"%[viva.get("herb_name") if "herb_name" in viva else "erba di luna",g.satchel.tonics])
	g.save()

func buy(g,cost: int):
	g.close()
	if g.satchel.coins<cost:
		g.say("Ti mancano %d corone."%(cost-g.satchel.coins))
	elif g.satchel.tonics>=9:
		g.say("Non puoi portarne altri.")
	else:
		g.satchel.coins -= cost
		g.satchel.tonics += 1
		Foley.play(g.land,"coins",-6.)
		g.say("Tonico • Ora ne hai %d"%g.satchel.tonics)
		g.save()
