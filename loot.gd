extends RefCounted

# Items found in the field. They fall to the ground with a light of their
# quality, are picked up by walking over them and never leave the solo save.
const Foley = preload("res://foley.gd")
# What lies in the hall of a raid is given back when the save opens again.
const Raid = preload("res://raid_scena.gd")
const GRADES := ["Comune","Non comune","Raro","Epico","Leggendario"]
const COLORS := ["a6a9ae","5fd07a","4a9dff","b66cff","ff8c2a"]
const EFFECTS := {"colpo":"Colpo +%d","eco":"Eco +%d","critico":"Critico %d%%","difesa":"Difesa %d","sangue":"Crepa +%d vita","cura":"Vittoria +%d vita"}
# name, slot, quality, bonuses, model, glow. The first bonus grows with temper.
const FINDS := [
	["Ascia del taglialegna",0,0,{"colpo":5},"Axe",""],
	["Mazza ferrata",0,1,{"colpo":6,"critico":6},"Mace",""],
	["Scimitarra del guado",0,2,{"colpo":7,"critico":15},"Scimitar",""],
	["Bastone astrale",0,3,{"eco":14,"critico":8},"Astral","7f9dff"],
	["Martello della campana",0,3,{"colpo":12,"critico":10},"Hammer","ffae3c"],
	["Spina del Re",0,4,{"colpo":13,"critico":14,"sangue":3},"Thorn","ff2438"],
	["Cappuccio del viandante",1,0,{"difesa":1},"Hood","a8d4e2"],
	["Elmo cornuto",1,2,{"colpo":3,"difesa":2},"Horned","ff9a3c"],
	["Maschera d’ossa",1,3,{"eco":7,"critico":8},"Skull","54e4ff"],
	["Corona di spine",1,4,{"colpo":5,"eco":6,"sangue":2},"Crown","ff2430"],
	["Giaco di cuoio",2,0,{"difesa":2},"Strap",""],
	["Corazza brunita",2,1,{"difesa":3,"cura":2},"",""],
	["Piastre del gelo",2,2,{"eco":6,"difesa":3},"Frost",""],
	["Costato d’ossa",2,3,{"cura":8,"difesa":4},"Ribs",""],
	["Armatura di brace",2,4,{"colpo":6,"difesa":5,"sangue":2},"Ember","ff4a18"],
	["Guanti di cuoio",3,0,{"difesa":1},"GloveSoft",""],
	["Manopole ferrate",3,1,{"colpo":2,"difesa":1},"GlovePlate",""],
	["Guanti del tessitore",3,2,{"eco":5,"critico":3},"GloveSoft",""],
	["Artigli di brace",3,4,{"colpo":5,"critico":6,"sangue":1},"GloveClaw","ff3a10"],
	["Brache di lana",4,0,{"difesa":1},"LegWool",""],
	["Gambali di cuoio",4,1,{"difesa":2,"cura":2},"LegHide",""],
	["Gambali di piastre",4,2,{"difesa":2,"colpo":2},"LegPlate",""],
	["Gambali del vespro",4,3,{"eco":5,"difesa":3},"LegPlate",""],
	["Cerchio di rame",5,0,{"eco":2},"EarHoop",""],
	["Goccia d’ambra",5,1,{"cura":4,"eco":1},"EarDrop","ff9a24"],
	["Lacrima di luna",5,2,{"eco":4,"critico":4},"EarDrop","9fd0ff"],
	["Dente di corvo",5,3,{"critico":8,"colpo":2},"EarFang",""],
	["Goccia del Re",5,4,{"colpo":3,"critico":6,"sangue":1},"EarDrop","ff1c28"],
	["Guanti del Nostromo",3,2,{"colpo":3,"difesa":1},"GloveClaw","4fe8c8"],
	["Gambali dell’abisso",4,4,{"eco":7,"colpo":4,"difesa":3},"LegPlate",""],
	["Ascia del Becchino",0,2,{"colpo":8,"cura":4},"Axe",""],
	["Mazza dell’Araldo",0,2,{"colpo":7,"critico":9},"Mace",""],
	["Falce di marea",0,2,{"colpo":7,"eco":6},"Scimitar",""],
	["Bastone dell’Esattore",0,2,{"eco":11,"critico":5},"Astral","ffb040"],
	["Cappuccio del Vespro",1,2,{"eco":5,"difesa":2},"Hood","b48cff"],
	["Elmo di Saverna",1,2,{"eco":3,"difesa":2},"Horned","4fe8c8"],
	["Corazza dell’Araldo",2,2,{"difesa":3,"colpo":3},"",""],
	["Manopole del Becchino",3,2,{"colpo":3,"cura":4},"GlovePlate",""],
	["Gambali del Re",4,2,{"difesa":2,"critico":5},"LegPlate",""],
	["Zanna di sale",5,2,{"colpo":2,"critico":5},"EarFang",""],
	["Cappello del sapiente",1,1,{"eco":2,"difesa":1},"",""],
	["Fascia del monaco",1,1,{"colpo":2,"difesa":1},"",""],
	["Diadema di scintille",1,1,{"eco":2,"critico":2},"",""],
	["Corna del patto",1,1,{"eco":2,"difesa":1},"",""],
	["Berretto del menestrello",1,1,{"cura":2,"difesa":1},"",""],
	["Testa di lupo",1,1,{"colpo":2,"difesa":1},"",""],
	["Luna del sognatore",1,1,{"eco":2,"difesa":1},"",""],
	["Occhiali da forgia",1,1,{"colpo":2,"critico":2},"",""],
	["Tricorno del cartografo",1,1,{"critico":3,"difesa":1},"",""]
]
# The headgear of nine classes, by place of the class: it falls and is sold only
# to them. What it looks like is in garb.gd.
const CAPS := {1:40,8:41,9:42,10:43,12:44,15:45,16:46,18:47,20:48}
# What can be worn at once: weapon, helm, armour, gloves, trousers and an
# earring on each side. The kind of an item is its first place in this list.
const EAR := 5
const SEATS := 7
const PEAK := 5
# Who leaves a thing: a common enemy, a chosen one, a boss, or a merchant's bench.
enum {COMMON,CHOSEN,BOSS,BENCH}
# Out of a thousand things left by each of them, how many of every quality.
# Epic and legendary things wait for the raids: nobody leaves them yet.
const ODDS := [[680,280,40,0,0],[250,450,300,0,0],[0,0,1000,0,0],[400,400,200,0,0]]
# How often an enemy leaves a thing at all. Measured in World of Warcraft: about
# 4 in a hundred for a common one, 19 for an elite. Here enemies are far fewer,
# so the odds are a little higher. Those who come in numbers use SCANT.
const CHANCE := .07
const SCANT := .03
const SOME := .35
# A boss leaves one of four rare things, with these odds out of a hundred.
const SHARES := [40,30,20,10]
# The bosses of the valley and of the three descents. Those of the road and of
# the sea are in lapidi.gd.
const VALLEY := {90:[33,25,7,17],-23:[34,17,25,33]}
const DEPTHS := {1:[7,2,21,12],2:[38,2,25,36],3:[21,33,39,34]}
# What a copy is worth once the thing has its full temper.
const WORTH := [5,10,20,45,90]
# Armour never stops more than this part of a blow.
const HOLD := .6
const REACH := 1.35
# The level of a thing is that of who left it. Every level past PLAIN adds this
# part to the bonuses named here: three quarters more at the fortieth.
const GROWING := ["colpo","eco","cura"]
const PLAIN := 10
const MORE := .025
# A drop of life, left by broken things. Never saved.
const DROP := -2
const SIP := 12
const SETTLE := .85
var owned := []
# The level of each thing owned: the best among its copies.
var power := []
# The level of the enemy that is leaving its spoils now, 0 for none.
var source := 0
var worn := [-1,-1,-1,-1,-1,-1,-1]
# Tells the class of who is looking for things, see world.gd.
var trade := Callable()
var ground := []
static var atlas: Texture2D

func _init():
	owned.resize(FINDS.size())
	owned.fill(0)
	power.resize(FINDS.size())
	power.fill(0)

static func icon(id: int) -> AtlasTexture:
	if not atlas:
		atlas = load("res://assets/characters/finds_icons.webp")
	var cell := AtlasTexture.new()
	cell.atlas = atlas
	# Weapons are slender, so frame them tighter.
	var trim := 13 if FINDS[id][1]==0 else 0
	cell.region = Rect2(id%5*128+trim,id/5*128+trim,128-2*trim,128-2*trim)
	return cell

# One stone for a common thing, five for a legendary one, so that the quality
# can be read without telling the colours apart.
static func stones(on: CanvasItem,mid: Vector2,level: int,size: float):
	for i in level+1:
		var at := mid+Vector2((i-level*.5)*size*2.1,0)
		for r in [size*1.5,size]:
			on.draw_colored_polygon([at+Vector2(0,-r),at+Vector2(r,0),at+Vector2(0,r),at+Vector2(-r,0)],Color("0a080a") if r>size else Color(COLORS[level]).lightened(.15))

# The headgear meant for who plays, -1 for the classes without one.
func cap() -> int:
	return CAPS.get(trade.call(),-1) if trade.is_valid() else -1

func count() -> int:
	return owned.size()-owned.count(0)

func amounts(id: int) -> Dictionary:
	return measure(id,owned[id],power[id])

# What it would be once taken here and now: for the counters.
func promise(g,id: int) -> Dictionary:
	return measure(id,mini(owned[id]+1,PEAK),maxi(power[id],g.path.level()))

static func measure(id: int,copies: int,lv: int) -> Dictionary:
	var values: Dictionary = FINDS[id][3].duplicate()
	var main: String = values.keys()[0]
	# A stronger enemy leaves a better piece. Chances and defence stay: they are
	# shares of a whole, and life never grows.
	for key in values:
		if key in GROWING:
			values[key] += roundi(values[key]*MORE*maxi(0,lv-PLAIN))
	# Defence grows once every two copies, or plain clothes would beat a legend.
	var more := maxi(0,copies-1)
	values[main] += more/2 if main=="difesa" else more
	return values

func describe(id: int) -> String:
	var parts := []
	var values := amounts(id)
	for key in values:
		parts.append(EFFECTS[key]%values[key])
	if power[id]:
		parts.append("Liv. %d"%power[id])
	return " • ".join(parts)

func bonus(g,key: String) -> int:
	if g.party:
		return 0
	var total: int = g.land.road.tower.bonus(key)+g.sea.ship.bonus(g,key)+g.land.realms.reduce(func(sum,r): return sum+r.bonus(key),0)
	for id in worn:
		if id>=0:
			total += amounts(id).get(key,0)
	return total

# Where an item goes: the place it already has, else a free one.
func seat(id: int) -> int:
	var slot: int = FINDS[id][1]
	if slot==EAR and worn[EAR]!=id and (worn[EAR+1]==id or (worn[EAR]>=0 and worn[EAR+1]<0)):
		return EAR+1
	return slot

func fits(id: int,place: int) -> bool:
	return FINDS[id][1]==(EAR if place==EAR+1 else place)

# Without a place it wears an item or takes it off. An earring moved to the
# other ear trades places with the one that hangs there.
func wear(g,id: int,place:=-1) -> bool:
	if id<0 or id>=FINDS.size() or not owned[id] or not g.satchel.safe(g):
		return false
	var before := worn.duplicate()
	if place>=0 and not fits(id,place):
		return false
	var old: int = worn.find(id)
	if place<0 or place==old:
		var free := seat(id)
		worn[free] = -1 if old>=0 else id
	else:
		if old>=0:
			worn[old] = worn[place]
		worn[place] = id
	if not g.save():
		worn = before
		return false
	g.satchel.apply(g)
	return true

# Returns the line shown to the player.
func gain(g,id: int,lv:=0) -> String:
	lv = clampi(lv if lv else g.path.level(),1,g.path.TOP)
	var had: int = power[id] if owned[id] else 0
	power[id] = maxi(had,lv)
	if owned[id]>=PEAK:
		if measure(id,PEAK,lv)!=measure(id,PEAK,had) and lv>had:
			g.satchel.apply(g)
			return "Migliorato • "+describe(id)
		var worth: int = WORTH[FINDS[id][2]]
		g.satchel.coins = mini(9999,g.satchel.coins+worth)
		return "Già al massimo • +%d corone"%worth
	owned[id] += 1
	if owned[id]>1:
		return "Tempra %d • %s"%[owned[id],describe(id)]
	var slot := seat(id)
	if worn[slot]<0 and (slot>0 or g.satchel.weapon==0):
		worn[slot] = id
		g.satchel.apply(g)
		return "Indossato • "+describe(id)
	return describe(id)

static func grade(rank: int) -> int:
	var roll := randi()%1000
	var level := 0
	while roll>=ODDS[rank][level]:
		roll -= ODDS[rank][level]
		level += 1
	return level

# The kinds are what this enemy is likely to carry. Any other can still fall.
func choose(rank: int,kinds:=[]) -> int:
	var level := grade(rank)
	var mine := cap()
	var all := range(FINDS.size()).filter(func(id): return FINDS[id][2]==level and (id==mine or id not in CAPS.values()))
	var apt := all.filter(func(id): return FINDS[id][1] in kinds)
	if not apt.is_empty() and randf()<.6:
		all = apt
	var fresh := all.filter(func(id): return not owned[id])
	# While a part of the body still wears only linen, what covers it comes first:
	# the first finds are those one sees.
	var plain := fresh.filter(func(id): return FINDS[id][1] in [0,2,3,4] and worn[FINDS[id][1]]<0)
	if not plain.is_empty():
		fresh = plain
	if not fresh.is_empty() and randf()<.75:
		return fresh.pick_random()
	var useful := all.filter(func(id): return owned[id]<PEAK)
	return (all if useful.is_empty() else useful).pick_random()

static func pick(pool: Array) -> int:
	var roll := randi()%100
	for i in SHARES.size():
		roll -= SHARES[i]
		if roll<0:
			return pool[i]
	return pool[0]

# Everything a fallen enemy leaves. A boss always leaves one thing of its pool.
func spoils(g,rank: int,at: Vector3,coins: int,chance:=1.,pool:=[],kinds:=[]):
	var id := -1
	if rank==BOSS and pool:
		id = pick(pool)
	elif randf()<chance or (rank==CHOSEN and not count()):
		# Whoever has nothing yet learns from the first guardian what falls.
		id = choose(rank,kinds)
	var side: Vector3 = (at-g.hero.position).slide(Vector3.UP).normalized().rotated(Vector3.UP,PI/2.)
	if side==Vector3.ZERO:
		side = Vector3.RIGHT
	var level: int = g.descent.level
	if coins:
		lay(g,{"id":-1,"coins":coins,"at":clear(g,at,-side*1.5),"level":level},at)
	if id>=0:
		lay(g,{"id":id,"coins":0,"at":clear(g,at,side*1.7),"level":level},at)

func drop(g,key: int,at: Vector3):
	if g.party:
		return
	var level: int = g.descent.level
	var rank := COMMON
	var pool := []
	if not level:
		pool = VALLEY.get(key,[])
		rank = BOSS if pool else CHOSEN
	elif level<=3 and g.foes.is_empty():
		rank = BOSS
		pool = DEPTHS[level]
	elif key in [-51,-52]:
		rank = CHOSEN
	spoils(g,rank,at,3+randi()%6+rank*6,[.15,SOME,1.][rank],pool)

func clear(g,at: Vector3,step: Vector3) -> Vector3:
	var origin: Vector3 = at
	origin.y = g.hero.position.y
	if g.descent.level:
		return origin+step*.8
	var point: Vector3 = g.land.walkable(origin,origin+step)
	return point if point.distance_to(origin)>.6 else g.land.walkable(origin,origin-step)

func lay(g,item: Dictionary,from: Vector3):
	item.age = 0.
	if not item.get("lv",0):
		item.lv = source if source else g.path.level()
	item.from = from+Vector3.UP*1.1
	item.rung = false
	item.node = figure(g,item)
	item.node.position = item.from
	ground.append(item)

func figure(g,item: Dictionary) -> Node3D:
	var node := Node3D.new()
	node.name = "Loot"
	g.land.add_child(node)
	if item.id==DROP:
		var bead := MeshInstance3D.new()
		var ball := SphereMesh.new()
		ball.radius = .13
		ball.height = .3
		ball.radial_segments = 12
		ball.rings = 8
		var blood := StandardMaterial3D.new()
		blood.albedo_color = Color("d3121c")
		blood.roughness = .15
		blood.emission_enabled = true
		blood.emission = Color("a30a12")
		ball.material = blood
		bead.mesh = ball
		bead.position.y = .32
		node.add_child(bead)
		return node
	if item.id<0:
		var gold := StandardMaterial3D.new()
		gold.albedo_color = Color("d9a640")
		gold.metallic = .85
		gold.roughness = .3
		gold.emission_enabled = true
		gold.emission = Color("6b4310")
		var coin := CylinderMesh.new()
		coin.top_radius = .075
		coin.bottom_radius = .075
		coin.height = .022
		coin.radial_segments = 12
		coin.rings = 0
		coin.material = gold
		for i in 7:
			var piece := MeshInstance3D.new()
			piece.mesh = coin
			piece.position = Vector3(.13*sin(i*2.4)*(i%3)*.6,.03+.02*(i%3),.13*cos(i*2.4)*(i%3)*.6)
			piece.rotation = Vector3(sin(i*4.)*.35,i,cos(i*3.)*.35)
			node.add_child(piece)
		return node
	var find: Array = FINDS[item.id]
	var tint := Color(COLORS[find[2]])
	var picture := Sprite3D.new()
	picture.name = "Picture"
	picture.texture = icon(item.id)
	picture.pixel_size = .0068 if find[1] else .0095
	picture.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	picture.position.y = .55
	node.add_child(picture)
	for i in 2:
		var light := MeshInstance3D.new()
		light.name = ["Beam","Pool"][i]
		var quad := QuadMesh.new()
		quad.size = Vector2(1.5,[3.2,4.4,6.,7.5,10.][find[2]]) if i==0 else Vector2(2.3,2.3)
		light.mesh = quad
		var mat := ShaderMaterial.new()
		mat.shader = preload("res://loot_beam.gdshader")
		mat.set_shader_parameter("tint",tint)
		mat.set_shader_parameter("pool",i==1)
		mat.set_shader_parameter("power",[.35,.6,.8,.95,1.15][find[2]])
		light.material_override = mat
		light.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if i==0:
			light.position.y = quad.size.y*.5
		else:
			light.rotation.x = -PI/2.
			light.position.y = .06
		node.add_child(light)
	var label := Label3D.new()
	label.name = "Title"
	label.text = find[0]+"\n"+GRADES[find[2]].to_upper()
	label.font = preload("res://assets/fonts/alegreya-latin-700-normal.woff2")
	label.font_size = 40
	label.outline_size = 12
	label.pixel_size = .0062
	label.modulate = tint
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.position.y = 1.35
	node.add_child(label)
	return node

func tick(g,dt: float):
	for i in range(ground.size()-1,-1,-1):
		var item: Dictionary = ground[i]
		item.age += dt
		var t := minf(1.,item.age/.55)
		var node: Node3D = item.node
		node.position = item.from.lerp(item.at,t)+Vector3.UP*sin(PI*t)*1.3
		if item.id>=0:
			node.get_node("Picture").position.y = .55+.06*sin(item.age*2.6)
			var glow := smoothstep(.5,SETTLE,item.age)
			for part in ["Beam","Pool"]:
				node.get_node(part).material_override.set_shader_parameter("open",glow)
			node.get_node("Title").visible = item.age>.55 and g.near(item.at,16.)
		if t>=1. and not item.rung:
			item.rung = true
			var grade: int = FINDS[item.id][2] if item.id>=0 else 0
			Foley.at(g.land,item.at,("cloth" if item.id==DROP else "coins") if item.id<0 else ("bell" if grade>=2 else "latch"),-6.,1.+.12*grade)
		# Tell a newcomer once what the light is for.
		if item.id>=0 and not count() and item.age>2.5 and item.age-dt<=2.5:
			g.say("%s • Passa sul fascio di luce per raccoglierlo"%FINDS[item.id][0])
		var elsewhere: bool = item.level!=g.descent.level
		if elsewhere or (item.age>=SETTLE and g.near(item.at,REACH)):
			take(g,i)

func take(g,index: int):
	var item: Dictionary = ground[index]
	ground.remove_at(index)
	item.node.queue_free()
	if item.id==DROP:
		var before: int = g.health
		g.health = mini(100,g.health+SIP)
		Foley.play(g.land,"cloth",-6.,1.4)
		if g.health>before:
			g.say("Stilla di vita • +%d"%(g.health-before))
		return
	if item.id<0:
		g.satchel.coins = mini(9999,g.satchel.coins+item.coins)
		Foley.play(g.land,"coins",-5.,1.)
		if g.battle_bar.loot_time<=0.:
			g.battle_bar.found("Corone","+%d nella borsa"%item.coins,0)
	else:
		var find: Array = FINDS[item.id]
		var line := gain(g,item.id,item.lv)
		Foley.play(g.land,["draw","latch","cloth","cloth","cloth","latch"][find[1]],-3.,.95)
		if find[2]>=3:
			Foley.play(g.land,"bell",-9.,1.5)
		g.battle_bar.found(find[0],GRADES[find[2]]+"  •  "+line,find[2])
		g.say("%s • %s • %s"%[GRADES[find[2]],find[0],line])
	g.save()

func clean(item) -> bool:
	return item is Array and item.size() in [4,5] and (item.size()==4 or item[4] is int) and item[0] is int and item[0] in range(-1,FINDS.size()) and item[1] is int and item[1] in range(0,100) and item[2] is Vector3 and item[2].is_finite() and item[3] is int

func store(data: ConfigFile):
	data.set_value("loot","owned",owned)
	data.set_value("loot","levels",power)
	# Two entries, so that saves from before the later places keep their shape.
	data.set_value("loot","worn",worn.slice(0,3))
	data.set_value("loot","more",worn.slice(3))
	data.set_value("loot","ground",ground.filter(func(item): return item.id!=DROP).map(func(item): return [item.id,item.coins,item.at,1 if Raid.within(item.at) else item.level,item.lv]))

func restore(g,data: ConfigFile):
	var bag = data.get_value("loot","owned",[])
	if bag is Array:
		for i in mini(bag.size(),FINDS.size()):
			owned[i] = clampi(bag[i],0,PEAK) if bag[i] is int else 0
	var levels = data.get_value("loot","levels",[])
	for i in FINDS.size():
		if owned[i]:
			# Things from before had no level: they get the one of who carries them.
			var lv = levels[i] if levels is Array and i<levels.size() else g.path.level()
			power[i] = clampi(lv,0,g.path.TOP) if lv is int else 0
	for part in [["worn",0,3],["more",3,SEATS-3]]:
		var slots = data.get_value("loot",part[0],[])
		if not slots is Array or slots.size()!=part[2]:
			continue
		for i in part[2]:
			var id = slots[i]
			if id is int and id in range(FINDS.size()) and owned[id] and fits(id,part[1]+i) and id not in worn:
				worn[part[1]+i] = id
	var left = data.get_value("loot","ground",[])
	if left is Array:
		for item in left.slice(0,12):
			if not clean(item):
				continue
			var lv: int = clampi(item[4],0,g.path.TOP) if item.size()==5 else 0
			if item[3]!=0:
				# An arena closes behind the player, so its spoils come along.
				if item[0]>=0:
					gain(g,item[0],lv)
				else:
					g.satchel.coins = mini(9999,g.satchel.coins+item[1])
			else:
				lay(g,{"id":item[0],"coins":item[1],"at":item[2],"level":0,"lv":lv},item[2])
