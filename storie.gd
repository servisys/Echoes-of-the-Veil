extends RefCounted

# The stories of a living land. A story is a line of TALES and, for each
# stage, what plan() returns: somebody to talk to ("who"), things to touch
# ("spots"), somebody to face ("fight"). The guide on the screen, the button,
# the diary and the marks over the heads all read the same plan, so a new
# story needs no other code: a line, its stages, its pages. Valbruma writes
# its plans by hand (valbruma_storie.gd), the other lands as data
# (contrada_storie.gd).
#
# A story with a "trade" is only for that class (id of vocations.gd). The
# others never see it and nothing waits for it.
const Foley = preload("res://foley.gd")
const DONE := 100
const NEAR := 2.5
# Before the name of a story in the list of the diary.
var prefix := "Viva"
var TALES := {}
# Enemies of the land, for whom the guide points at.
var from_key := 0
var to_key := 0
var keeper
var viva:
	set(v):
		keeper = v
	get:
		return keeper.get_ref()
var stage := {}
var marks := {}
var picks := {}
var tracked := ""

# --------------------------------------------------------------- the save

func store() -> Dictionary:
	return {"stage":plainly(stage),"marks":plainly(marks),"picks":plainly(picks),"tracked":tracked}

# A character taken out to a file may only hold plain words as names, and
# "stage.notte = 1" would write another kind of word.
static func plainly(from: Dictionary) -> Dictionary:
	var out := {}
	for id in from:
		out[String(id)] = from[id]
	return out

func restore(data):
	stage = {}
	marks = {}
	picks = {}
	tracked = ""
	fresh()
	if not data is Dictionary:
		return
	for spec in [["stage",stage],["marks",marks]]:
		var from = data.get(spec[0],{})
		if from is Dictionary:
			for id in from:
				if TALES.has(id) and from[id] is int:
					spec[1][id] = clampi(from[id],0,1000)
	var chosen = data.get("picks",{})
	if chosen is Dictionary:
		for id in chosen:
			if id is String and chosen[id] is int and picks.size()<40:
				picks[id] = chosen[id]
	var led = data.get("tracked","")
	if led is String and active(led):
		tracked = led

# What is of the moment starts again.
func fresh():
	pass

func at(id: String) -> int:
	return stage.get(id,0)

func pick(id: String) -> int:
	return picks.get(id,0)

func active(id: String) -> bool:
	return TALES.has(id) and at(id)>0 and at(id)<DONE

static func bits(n: int) -> int:
	var sum := 0
	while n:
		sum += n&1
		n >>= 1
	return sum

func seen(id: String,i: int) -> bool:
	return marks.get(id,0)&(1<<i)!=0

func go(g,id: String,to: int):
	stage[id] = to
	marks[id] = 0
	if to>=DONE:
		if tracked==id:
			tracked = ""
		Foley.play(g.land,"open",-4.,.8)
	viva.dress(g)
	viva.folk.refresh(g)
	g.save.call_deferred()

func begin(g,id: String):
	g.close()
	go(g,id,1)
	follow(g,id)
	g.say("Nuova missione • "+TALES[id].title)

func reward(g,coins: int,fame: int,love: int,find:=false) -> String:
	g.satchel.coins = mini(9999,g.satchel.coins+coins)
	g.path.renown += fame
	viva.praise(love)
	var out := "+%d corone • Fama +%d"%[coins,fame]
	if find:
		var id: int = g.loot.choose(g.loot.CHOSEN)
		g.loot.gain(g,id)
		out += " • "+g.loot.FINDS[id][0]
	return out

# What the end of a great story teaches.
func teach(g,id: String) -> String:
	if not TALES[id].has("level"):
		return ""
	var n: int = g.Ranks.tale(g,TALES[id].level)
	g.path.feats += n
	return "Esperienza +%d"%n

func page(g,who: String,text: String,rows: Array):
	g.land.road.sheet(g,who,text,rows)

# ------------------------------------------------------------ what to do now

# spots: [place, word on the button, what it does, bit or -1, reach]
func plan(_g,_id: String) -> Dictionary:
	return {}

func place(p: Vector2) -> Vector3:
	return viva.scene.at(p)

func flat(p: Vector3) -> Vector2:
	return Vector2(p.x,p.z)

# Where the guide points when a stage says nothing.
func middle() -> Vector2:
	return Vector2.ZERO

# What a story adds when somebody is asked, and what it answers.
func offer(_g,_id: String):
	pass

func answer(_g,_id: String,_who: String):
	pass

# Somebody that a story keeps in a place at this hour.
func summons(_g,_who: String) -> String:
	return ""

# A story whose spots matter more than whoever is at the throat.
func grabs(_word: String) -> bool:
	return false

# A story that waits for something else.
func ready_for(_g,_id: String) -> bool:
	return true

func places(g,id: String) -> Array:
	return plan(g,id).get("spots",[]).filter(func(s): return s[3]<0 or not seen(id,s[3]))

func goal(g,id: String) -> Vector3:
	var p := plan(g,id)
	if p.has("who"):
		return viva.folk.where(p.who)
	var here := flat(g.hero.position)
	var best: Vector2 = p.get("goal",middle())
	if not p.has("goal") or p.get("any",false):
		var least := INF
		for s in places(g,id):
			if here.distance_to(s[0])<least:
				least = here.distance_to(s[0])
				best = s[0]
	return place(best)

func at_hand(g) -> Array:
	if not viva.open(g):
		return []
	for id in TALES:
		if active(id):
			for s in places(g,id):
				if g.near(place(s[0]),s[4]):
					return s
	return []

func verb(g) -> String:
	var s = at_hand(g)
	# With somebody at the throat hands are busy.
	if s and g.duel.fighting and g.battle_bar.current() and not grabs(s[1]):
		return ""
	return s[1] if s else ""

func interact(g):
	if verb(g):
		at_hand(g)[2].call()

func see(g,id: String,i: int,text: String) -> bool:
	marks[id] = marks.get(id,0)|1<<i
	Foley.play(g.land,"cloth",-6.,.9)
	g.say(text)
	g.save.call_deferred()
	return bits(marks[id])>=3

# ----------------------------------------------------------- talking to people

func waits(g,id: String,who: String) -> bool:
	var p := plan(g,id) if active(id) else {}
	return p.get("who","")==who or p.get("also","")==who

func offered(g,id: String,who: String) -> bool:
	var one: Dictionary = TALES[id]
	if one.giver!=who or at(id)!=0 or one.get("trade",g.path.vocation)!=g.path.vocation:
		return false
	return ready_for(g,id) and g.path.level()>=one.get("level",1)

# A story one can already hear about, and not yet begin.
func early(g,id: String,who: String) -> bool:
	var one: Dictionary = TALES[id]
	return one.giver==who and at(id)==0 and one.get("trade",g.path.vocation)==g.path.vocation and ready_for(g,id) and g.path.level()<one.get("level",1)

func wait_for(g,id: String):
	page(g,viva.folk.head(TALES[id].giver),TALES[id].get("soon","«Non ancora. Torna quando avrai visto di peggio.»")+"\n\nQuesta storia comincia al livello %d. Tu sei al %d."%[TALES[id].level,g.path.level()],[["Tornerò",g.close]])

func news(g,who: String) -> String:
	for id in TALES:
		if waits(g,id,who):
			return "?"
	for id in TALES:
		if offered(g,id,who):
			return "!"
	return ""

func speech(g,who: String) -> Dictionary:
	var rows := []
	for id in TALES:
		if waits(g,id,who):
			rows.append([TALES[id].title,answer.bind(g,id,who)])
		elif offered(g,id,who):
			rows.append([TALES[id].title,offer.bind(g,id)])
		elif early(g,id,who):
			rows.append([TALES[id].title+" • dal livello %d"%TALES[id].level,wait_for.bind(g,id)])
	return {"rows":rows}

# ------------------------------------------------------- guide and diary

func guiding(g) -> bool:
	return tracked!="" and active(tracked) and viva.calm(g)

func follow(g,id: String):
	if active(id):
		g.quest.quiet(g)
		tracked = id
		g.refresh()

func target(g) -> Vector3:
	return aim(g,tracked)

# Where a story takes place, led by it or not: the map asks as well.
func aim(g,id: String) -> Vector3:
	var p := plan(g,id)
	if p.get("fight",false):
		var spots := places(g,id)
		if spots and not p.get("free",false):
			return place(spots[0][0])
		var foe = nearest(g)
		if foe:
			return foe.actor.position
	return goal(g,id)

func nearest(g):
	var best = null
	var least := 26.
	for key in g.foes:
		if key>=from_key and key<=to_key:
			var gap: float = g.foes[key].actor.position.distance_to(g.hero.position)
			if gap<least:
				least = gap
				best = g.foes[key]
	return best

func tally(g,id: String) -> String:
	var p := plan(g,id)
	return "%d/3"%bits(marks.get(id,0)) if p.get("tally",false) else p.get("count","")

func guide(g,q):
	var p := plan(g,tracked)
	var title: String = TALES[tracked].title
	var count := tally(g,tracked)
	if count:
		title += " • "+count
	var to := target(g)
	var combat = preload("res://combat_guide.gd")
	var close = combat.focus(g)
	if close and (p.get("fight",false) or close.alert):
		return combat.describe(q,g,title,to,p.get("travel","Difenditi"),p.help)
	if p.has("who"):
		var name_: String = viva.folk.PEOPLE[p.who][0]
		return q.step(g,title,to,viva.folk.REACH,"Raggiungi "+name_,"F Parla con "+name_,[KEY_E],p.help)
	var s = at_hand(g)
	return q.step(g,title,to,s[4] if s else 2.,p.travel,"F "+s[1] if s else p.travel,[KEY_E] if s else [],p.help)

func errands(g) -> Array:
	var list := []
	if not viva.ready:
		return list
	for id in TALES:
		if active(id):
			var one: Dictionary = TALES[id]
			var p := plan(g,id)
			var entry := {"id":prefix+id,"icon":one.icon,"tint":one.tint,"title":one.title,"line":p.help.get_slice(". ",0).trim_suffix(".")+".","on":false,"badge":"!" if p.has("who") else "","tally":tally(g,id)}
			if at(id)==1 and not one.get("forced",false):
				entry.quit = drop.bind(g,id)
			list.append(entry)
	return list

func drop(g,id: String):
	stage[id] = 0
	marks[id] = 0
	if tracked==id:
		tracked = ""
	viva.folk.refresh(g)
	g.save()
