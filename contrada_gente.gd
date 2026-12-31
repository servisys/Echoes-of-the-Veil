extends "res://gente.gd"

# The people of a living land written as data (contrada.gd), read from its
# words file: SPOTS, CORNERS, FOLK, GUARDS, HELLO, CAMP, NEWS, BARKS, MEET,
# and three lists that move them: THERE (who is there and when), CALLED (who
# changes place: [who or "*", condition, place]), SERVICES.
const Common = preload("res://valbruma_testi.gd")
var words
# All that file says, by name.
var own := {}
# What they say of what happened, the great stories included.
var news_ := []

func read(from,id: String):
	words = from
	PLACES = from.SPOTS
	WAYS = from.CORNERS
	PEOPLE = from.FOLK
	GUARDS = from.GUARDS
	own = from.get_script_constant_map()
	FEAR = own.get("FEAR",FEAR)
	news_ = from.NEWS
	var stories = preload("res://contrada_storie.gd")
	for more in [stories.great(id),stories.others(id)]:
		if more:
			news_ = news_+more.NEWS

func at(p: Vector2) -> Vector3:
	return viva.at(p)

func flat(p: Vector3) -> Vector2:
	return viva.flat(p)

func there(_g,id: String) -> bool:
	return viva.holds(words.THERE.get(id,""))

func called(_g,id: String) -> String:
	for one in words.CALLED:
		if (one[0]==id or one[0]=="*" and id not in GUARDS) and viva.holds(one[1]):
			return one[2]
	return ""

func line(g,id: String) -> String:
	var v = viva
	var n: int = v.clock.days+int(v.clock.hour/4.)
	var hello: Array = words.HELLO[id]
	var parts := []
	if PEOPLE[id][5]>=.8:
		parts.append(Common.RANKS[v.standing()])
	parts.append(hello[n%hello.size()])
	# One thing they noticed about the hero, one about the world.
	var about := []
	for spec in [["TRADE",g.path.vocation],["ORIGIN",g.path.origin],["SWORN",clampi(g.sides.sworn,0,3)]]:
		var from = own.get(spec[0],{"TRADE":Common.TRADE,"ORIGIN":Common.ORIGIN,"SWORN":Common.SWORN}[spec[0]])
		var one = from.get(spec[1],"") if from is Dictionary else (from[spec[1]] if spec[1]<from.size() else "")
		if one:
			about.append(one)
	if about and id not in words.SHORT and (n+id.length())%3:
		parts.append(about[(n+id.length())%about.size()])
	var world := [words.CAMP[v.camp]]
	for one in news_:
		if v.holds(one[0]):
			world.append(one[1])
	if id not in words.SHORT:
		parts.append(world[(n+id.length()*3)%world.size()])
	return "\n\n".join(parts)

func barks(_g,id: String) -> Array:
	for one in words.BARKS:
		if (one[0]=="*" or one[0]==id or one[0]=="guards" and id in GUARDS) and viva.holds(one[1]):
			return one[2]
	return []

func found(g,_id: String):
	g.say(viva.EVENTS[viva.event].found)

func services(g,id: String) -> Array:
	var rows := []
	for one in words.SERVICES.get(id,[]):
		match one[0]:
			"rest":
				var late: bool = viva.clock.between(19.,5.)
				rows.append(["Dormi fino al mattino" if late else "Riposa fino a sera",rest.bind(g,7. if late else 20.)])
			"brew":
				if viva.herbs>=3:
					rows.append(["Tre erbe per un tonico",brew.bind(g)])
			"tonic":
				var cost: int = one[1]-(2 if viva.esteem>=30 else 0)
				rows.append(["Compra un tonico • %d corone"%cost,buy.bind(g,cost)])
			"gift":
				if viva.esteem>=one[1] and not viva.has("dono_"+id):
					rows.append(["«Hai qualcosa per me?»",gift.bind(g,id,one[2])])
			"alms":
				if not viva.has("obolo_%d"%viva.clock.days):
					rows.append(["Dagli 5 corone",alms.bind(g,id)])
	return rows

func head(id: String) -> String:
	return PEOPLE[id][0].to_upper()+"   •   "+PEOPLE[id][1].to_upper()

func gift(g,id: String,text: String):
	viva.mark("dono_"+id)
	var got: String = viva.apply(g,{"find":true})
	g.land.road.sheet(g,head(id),text+"\n\n"+got,[["Grazie",g.close]])
	g.save()

func alms(g,id: String):
	g.close()
	if g.satchel.coins<5:
		g.say("Ti mancano %d corone."%(5-g.satchel.coins))
		return
	g.satchel.coins -= 5
	# Only the last one is worth keeping.
	viva.flags = viva.flags.filter(func(f): return not f.begins_with("obolo_"))
	viva.mark("obolo_%d"%viva.clock.days)
	viva.praise(2)
	for i in viva.HIDDEN.size():
		if not viva.found&(1<<i):
			g.say(PEOPLE[id][0]+" • «"+viva.HIDDEN[i][5]+"»")
			return
	g.path.renown += 1
	g.say(PEOPLE[id][0]+" • «Hai già visto tutto. Allora prendi una benedizione.»   Fama +1")
