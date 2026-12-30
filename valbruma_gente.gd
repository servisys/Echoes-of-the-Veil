extends RefCounted

# The people of living Valbruma. Each one has a day: hours and places, one
# line of the table PEOPLE. Close to the hero they walk it along the paths of
# the village; from afar nobody walks, they are simply where the hour wants
# them (abstract), looked at once a second. Trouble sends them indoors and
# brings the guards out.
const T = preload("res://valbruma_terra.gd")
const Text = preload("res://valbruma_testi.gd")
const Look = preload("res://champion.gd")
const Foley = preload("res://foley.gd")
const HEART := Vector2(3,97)
const SEEN := 62.
const DRAWN := 44.
const LIVELY := 30.
const PACE := 1.55
const REACH := 2.7
# Name of a place: where one stands, which way one looks, whether it is indoors.
const PLACES := {
	"locanda":[Vector2(20.6,99.2),-1.57,false],"locanda dentro":[Vector2(21.6,100),0.,true],"panca":[Vector2(19.9,101.9),-1.3,false],
	"fucina":[Vector2(22.2,88.2),-1.2,false],"mercato":[Vector2(19.,93.),-1.57,false],"banco":[Vector2(18.2,96.),-1.2,false],
	"dispensa":[Vector2(22.9,109),-1.57,false],"posto":[Vector2(18,83.6),-.9,false],"cancello":[Vector2(14.6,80.2),1.57,false],
	"pozzo":[Vector2(-2.6,109.4),2.4,false],"pozzo est":[Vector2(2.9,109.8),-2.5,false],"tiglio":[Vector2(-15.4,102.6),-.6,false],"tiglio due":[Vector2(-15.2,105.2),-2.2,false],
	"casa nord":[Vector2(-18.6,99),1.57,true],"casa sud":[Vector2(-18.6,109),1.57,true],"dietro fucina":[Vector2(20.8,86.2),0.,true],
	"legnaia":[Vector2(-33,94.4),1.2,false],"soglia":[Vector2(-27,84.2),1.57,false],"strada nord":[Vector2(0,75),0.,false],"strada":[Vector2(0,88.5),0.,false],
	"mulino":[Vector2(-3.4,101),1.57,false],"scuola":[Vector2(3.4,90),-1.57,false],"orto":[Vector2(-15.6,95.4),.4,false],
	"dogana":[Vector2(134.4,100),.6,false],"dogana due":[Vector2(130.4,102.4),2.,false],"capanno":[Vector2(29.6,110.6),-2.2,false]
}
# Corners that only serve to walk by.
const WAYS := [Vector2(0,68),Vector2(0,79.5),Vector2(0,84.5),Vector2(0,95),Vector2(0,101.5),Vector2(-3,106.5),Vector2(3,106.5),Vector2(13.4,79.5),Vector2(16.4,85),Vector2(17.4,90.6),Vector2(13,90.5),Vector2(18.,98),Vector2(14.,101.5),Vector2(19.2,104.6),Vector2(20.4,107),Vector2(-13.4,79.5),Vector2(-20,81),Vector2(-13,90.5),Vector2(-15.4,96),Vector2(-14.4,101.5),Vector2(-17.,106.),Vector2(-31,88),Vector2(6,79.5),Vector2(-6,79.5),Vector2(6.5,90.5),Vector2(-6.5,90.5),Vector2(6.5,101.5),Vector2(-6.5,101.5)]
# id: name, trade, body, dye, hair, height, day.
const PEOPLE := {
	"rosalba":["Rosalba","Locandiera","mira",Color(1.05,.72,.6),Color("3a241c"),1.,[[5.5,"locanda"],[9.,"pozzo est"],[10.,"locanda"],[22.5,"locanda dentro"]]],
	"duilio":["Duilio","Dispensiere","ferry",Color(.86,.78,.6),Color("4a3a2a"),1.,[[6.,"dispensa"],[12.,"panca"],[13.5,"dispensa"],[19.5,"panca"],[22.,"casa sud"]]],
	"nives":["Nives","Sergente delle guardie","mira",Color(.55,.62,.75),Color("c8c4c0"),1.05,[[6.,"posto"],[12.5,"panca"],[13.5,"cancello"],[18.,"posto"],[23.5,"dietro fucina"]]],
	"tullio":["Tullio","Guardia","smith",Color(.5,.56,.7),Color("6a4a30"),1.02,[[6.,"strada nord"],[10.,"strada"],[14.,"pozzo"],[18.,"strada nord"],[22.,"cancello"],[2.,"strada nord"]]],
	"dina":["Dina","Guardia","mira",Color(.6,.6,.72),Color("1c1618"),1.02,[[7.,"cancello"],[11.,"soglia"],[15.,"cancello"],[21.,"soglia"],[1.,"casa nord"]]],
	"fosco":["Fosco","Fabbro","smith",Color(.62,.5,.45),Color("2a2024"),1.05,[[6.5,"fucina"],[12.5,"banco"],[13.5,"fucina"],[20.,"panca"],[22.5,"dietro fucina"]]],
	"oria":["Oria","La più vecchia","mira",Color(.45,.42,.5),Color("e0dcd8"),.94,[[7.5,"tiglio"],[16.,"soglia"],[18.5,"tiglio"],[21.,"casa nord"]]],
	"sabina":["Sabina","Mercante girovaga","mira",Color(1.05,.85,.4),Color("8a3a1e"),1.,[[7.5,"mercato"],[19.,"locanda"],[21.5,"locanda dentro"]]],
	"lapo":["Lapo","Boscaiolo","smith",Color(.48,.6,.45),Color("7a4a2a"),1.02,[[6.5,"legnaia"],[12.,"tiglio due"],[13.5,"legnaia"],[18.5,"panca"],[22.,"casa sud"]]],
	"ines":["Ines","Tessitrice","mira",Color(.7,.85,1.05),Color("b08a5a"),1.,[[7.,"orto"],[10.,"pozzo"],[11.5,"tiglio due"],[14.,"scuola"],[17.,"mulino"],[20.5,"casa sud"]]],
	"tino":["Tino","Sei anni e mezzo","mira",Color(1.1,.7,.5),Color("a5583a"),.68,[[8.,"scuola"],[12.,"tiglio"],[14.5,"pozzo est"],[17.,"strada"],[19.5,"casa sud"]]],
	"ennio":["Ennio","Un uomo che si guarda alle spalle","ferry",Color(.6,.52,.48),Color("4a3a30"),1.,[[0.,"capanno"]]],
	"pellegrino":["Un viandante","Va verso sud","ferry",Color(.7,.68,.85),Color(1.7,1.7,1.7),1.,[[0.,"soglia"]]],
}
const GUARDS := ["nives","tullio","dina"]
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
			if nodes[i].distance_to(nodes[j])<15. and maxf(absf(nodes[i].x),absf(nodes[j].x))<60.:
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
	if g.spirit or not viva.open(g):
		return false
	match id:
		"ennio":
			return viva.tales.at("notte") in [2,3] or viva.has("ennio_nascosto")
		"pellegrino":
			return viva.event=="pellegrino"
		"duilio":
			return not viva.has("ennio_consegnato") or viva.clock.days>viva.tales.pick("notte_giorno")+1
		"sabina":
			return viva.event!="carro" and viva.clock.days>viva.wares_shut
	return true

# Where the hour, the story and what is happening want somebody.
func wish(g,id: String) -> String:
	var special: String = viva.tales.summons(g,id)
	if special:
		return special
	if id=="tino" and viva.event=="tino":
		return "perso"
	if id in ["lapo","fosco"] and viva.camp==viva.REBUILT and viva.clock.between(8.,17.):
		return "dogana" if id=="lapo" else "dogana due"
	if id=="ennio" and viva.has("ennio_nascosto") and viva.tales.at("notte")>=viva.tales.DONE:
		return "fucina" if viva.clock.between(8.,18.) and viva.camp==viva.REBUILT else ("panca" if viva.clock.between(8.,21.) else "casa nord")
	if viva.event=="nebbia" and id not in GUARDS and id!="rosalba":
		return "casa sud" if at_hour(id).begins_with("casa sud") or id in ["tino","ines"] else "locanda dentro"
	return at_hour(id)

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
	return viva.tales.LOST if place=="perso" else PLACES[place][0]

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
		place = "casa sud" if s.at.x<0. else "locanda dentro"
	if id=="tino" and viva.event=="tino" and viva.event_step==1:
		s.place = "perso"
		return
	if place!=s.place:
		s.place = place
		if away>SEEN or here.distance_to(goal(place))>SEEN and away>40. or not woven or not s.has("seen"):
			s.at = goal(place)
			s.path = []
			s.seen = true
		else:
			s.path = route(s.at,goal(place))
	elif away>SEEN and s.path:
		s.at = goal(place)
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
	if id=="tino" and viva.event=="tino" and viva.event_step==1:
		# He holds on to the cloak of who found him.
		var way := Vector2(g.hero.position.x,g.hero.position.z)-s.at as Vector2
		if way.length()>1.9:
			s.at += way.normalized()*minf(dt*(5.2 if way.length()>5. else 3.6),way.length()-1.8)
	elif id in GUARDS and s.fear>0. and stand(g,id,s,dt):
		pass
	elif s.path:
		step(s,dt,PACE*(2.4 if quick else 1.)*(1.35 if id=="tino" else 1.))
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
	var list: Array = Text.FEAR if s.fear>0. else Text.barks(self,g,id)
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
	if id=="tino" and viva.event=="tino":
		return "Accompagna" if viva.event_step==0 else ""
	return "Parla"

func interact(g):
	var id := at_hand(g)
	if id=="tino" and viva.event=="tino":
		viva.event_step = 1
		viva.event_left = 9999.
		g.say("Tino • «Non mi ero perso. Ero… lontano.»   Riportalo sotto il tiglio, a Valbruma")
		return
	talk(g,id)

func talk(g,id: String):
	var plan: Array = PEOPLE[id]
	var head: String = plan[0].to_upper()+"   •   "+plan[1].to_upper()
	var page: Dictionary = viva.tales.speech(g,id)
	var rows: Array = page.get("rows",[])
	var story: String = page.get("say","")
	if story=="":
		story = Text.line(self,g,id)
	if not page.get("only",false):
		rows = rows+services(g,id)
	rows = rows+[[page.get("leave","A presto"),g.close]]
	g.land.road.sheet(g,head,story,rows)

func services(g,id: String) -> Array:
	var rows := []
	match id:
		"rosalba":
			var night_: bool = viva.clock.between(19.,5.)
			rows.append(["Dormi fino al mattino" if night_ else "Riposa fino a sera",rest.bind(g,7. if night_ else 20.)])
			if viva.herbs>=3:
				rows.append(["Tre erbe per un tonico",brew.bind(g)])
		"sabina":
			var cost: int = 8 if viva.has("carro_salvato") else 10
			rows.append(["Compra un tonico • %d corone"%cost,buy.bind(g,cost)])
			if viva.herbs>=3:
				rows.append(["Tre erbe per un tonico",brew.bind(g)])
		"fosco":
			if viva.esteem>=30 and not viva.has("dono_fosco"):
				rows.append(["«Hai qualcosa per me?»",gift.bind(g)])
		"pellegrino":
			if not viva.has("viandante_%d"%viva.clock.days):
				rows.append(["Dagli 5 corone",alms.bind(g)])
	return rows

func rest(g,to: float):
	g.close()
	viva.clock.until(to)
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
	g.say("Un tonico di erba di luna • Ora ne hai %d"%g.satchel.tonics)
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

func gift(g):
	viva.mark("dono_fosco")
	var id: int = g.loot.choose(g.loot.CHOSEN)
	g.loot.gain(g,id)
	g.land.road.sheet(g,"FOSCO   •   FABBRO","Fosco si asciuga le mani, sparisce dietro la forgia e torna con un involto.\n\n«L’avevo fatto per uno che non è tornato. Tu torni sempre. È già una qualità.»\n\n"+g.loot.FINDS[id][0],[["Grazie",g.close]])
	g.save()

func alms(g):
	g.close()
	if g.satchel.coins<5:
		g.say("Ti mancano %d corone."%(5-g.satchel.coins))
		return
	g.satchel.coins -= 5
	viva.mark("viandante_%d"%viva.clock.days)
	viva.praise(2)
	for i in viva.HIDDEN.size():
		if not viva.found&(1<<i):
			g.say("Il viandante • «Hai visto %s? %s. Io non ho cercato, ma tu hai la faccia di chi cerca.»"%[["il tronco cavo","la botola","il mucchio di sassi sul poggio","la croce dietro la dogana"][i],["Sul limite del bosco, a sud, passato il poggio","Nel bosco, oltre la cappella rotta","A sud del sentiero, dove il bosco sale","A sud est dello steccato, dove c’è un varco"][i]])
			return
	g.path.renown += 1
	g.say("Il viandante • «Hai già visto tutto. Allora prendi una benedizione.»   Fama +1")
