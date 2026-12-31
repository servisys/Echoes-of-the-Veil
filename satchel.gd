extends RefCounted

# Solo inventory. Party profiles and server rewards remain separate.
const STOCK = [
	["Tonico di achillea", "Recupera 35 vita, anche in battaglia", 8],
	["Lama di ferro", "Arma • Colpo +4", 24],
	["Bastone di frassino", "Arma • Eco +6", 24],
	["Stivali da viandante", "Piedi • recupero Schiva −0,15 s", 18]
]
const NAMES = ["Rugo • Fabbro itinerante", "Ada • Speziale"]
const SITES = [Vector3(-3,0,19), Vector3(3,0,21.5)]
const OFFERS = [[1,2,3], [0]]
# Finds that each counter always has, by catalogue index, and their price by quality.
const WARES := [[15,19,16],[23,24]]
const COST := [14,30]
# Seconds between two sips while enemies are near.
const THIRST := 20.
var coins := 24
var tonics := 1
var owned := [true,false,false,false]
var weapon := 0
const CHARMS = ["Nessun amuleto","Dente di cenere","Cuore di spine","Sole sepolto"]
const RARITY = ["","Raro","Epico","Leggendario"]
const EFFECTS = ["","Aprire una crepa • +4 vita","Risposta • +18 danni","Eco blocca per 1,4 s"]
var charm := 0
var boots := false
var paid := 0
var actors := []
var stalls := []
var destination := -1
const JOBS = [
	["Corno incrinato","Guardia dei pini","Rugo","Il manico del martello"],
	["Polvere runica","Tessitrice di rune","Ada","La cura di Ada"]
]
const KEEPERS = [-5,-16]
const PURSE = 16
var delivered := 0

# These are bound drops. Ownership follows permanent campaign kills, including old saves.
const HUNTS := [-5,-16,-30,90,-23]
const RINGS := [
	["Pino d’ambra","Colpo +2","Guardia dei pini",1],
	["Runa d’inverno","Eco +5","Tessitrice di rune",1],
	["Bronzo vivo","Crepa aperta cura 5","Campanaro del Velo",2],
	["Debito di sangue","Risposta +18","Esattore dei Nomi",3],
	["Stella del vespro","Eco +10","Serafide del Vespro",3],
	["Patto delle botteghe","Colpo +3 ed Eco +6","Rugo e Ada",2]
]
const SHARD := 12
# Finds follow the things above, and the ragman the two merchants of the road.
const FIND := 100
const RAGMAN := 2
var ring := -1
# The ring on the other hand.
var ring2 := -1
var wait := 0.
var fragments := 0
var forged := false

func unlocked(g,id: int) -> bool:
	if g.party:
		return false
	match id:
		0,1,2:
			var alive: Dictionary = g.descent.survivors if g.descent.level else g.remaining
			return g.stage>=2 or (g.stage==1 and not alive.is_empty() and not alive.has(HUNTS[id]))
		3: return g.lantern
		4: return g.feather
		5: return forged
	return false

func collect(g,key: int):
	if g.party or g.descent.level or key not in HUNTS:
		return
	var index := HUNTS.find(key)
	var count := mini(99-fragments,1 if index<2 else 3)
	fragments += count
	var title: String = RINGS[index][0] if g.stage<=2 or index>=3 else "Bottino"
	g.battle_bar.loot(title,count,RINGS[index][3])

# A ring that moves to the other hand trades places with the one there.
func wear_ring(g,id: int,second:=false) -> bool:
	if not safe(g) or (id!=-1 and not unlocked(g,id)):
		return false
	var before := [ring,ring2]
	var here := ring2 if second else ring
	var there := ring if second else ring2
	if id>=0 and there==id:
		there = here
	here = id
	ring = there if second else here
	ring2 = here if second else there
	if not g.save():
		ring = before[0]
		ring2 = before[1]
		return false
	g.path.ring = ring
	g.path.ring2 = ring2
	return true

func forge(g) -> bool:
	if forged or delivered!=3 or fragments<3 or nearby(g)<0 or not safe(g):
		return false
	fragments -= 3
	forged = true
	if not g.save():
		forged = false
		fragments += 3
		return false
	return true

func sale_name(id: int) -> String:
	return "Frammento d’argento" if id==SHARD else STOCK[id][0]

# The opening battle is already persisted, including survivors during a descent.
# Derive trophies from it so old saves can hand them in too.
func has_trophy(g,id: int) -> bool:
	if g.party or id not in [0,1] or (delivered & (1<<id)):
		return false
	var survivors: Dictionary = g.descent.survivors if g.descent.level else g.remaining
	return g.stage>=2 or (g.stage==1 and not survivors.is_empty() and not survivors.has(KEEPERS[id]))

func commission(g,id: int) -> String:
	var job: Array = JOBS[id]
	if delivered & (1<<id):
		return "%s • Completato"%job[3]
	if has_trophy(g,id):
		return "%s • Porta a %s • +%d corone e +1 fama"%[job[0],job[2],PURSE]
	return "%s • %s dalla %s"%[job[3],job[0],job[1]]

func deliver(g,id: int) -> bool:
	if not has_trophy(g,id) or nearby(g)!=id or not safe(g) or coins+PURSE>9999:
		return false
	var balance := coins
	var rewards := paid
	delivered |= 1<<id
	coins += PURSE
	g.path.renown += 1
	if not g.save():
		delivered &= ~(1<<id)
		coins = balance
		paid = rewards
		g.path.renown -= 1
		return false
	return true

func can_guide(g) -> bool:
	if g.party or g.descent.level or g.spirit or g.archive.inside(g) or g.chorus.remaining>0:
		return false
	if g.land.Ridge.upon(g.hero.position) or g.hero.position.z>118:
		return false
	for foe in g.foes.values():
		if g.near(foe.actor.position,12.):
			return false
	return true

func track(g,id: int):
	if id not in [0,1] or not can_guide(g):
		return
	destination = -1 if destination==id else id
	g.close()
	g.reset_touch()
	g.action(KEY_N)
	g.view()

func waypoint(g) -> Vector3:
	# Approach on the road to avoid the house corners and the bridge rails.
	var p: Vector3 = g.hero.position
	var site: Vector3 = SITES[destination]
	if p.z>25 or g.lands.outside(p):
		return g.route_over_land(site,false)
	if p.z<16.5 and absf(p.x)>2.6:
		return Vector3(0,0,p.z)
	if p.z<9. or (p.z<16.5 and absf(p.x)>1.5):
		return Vector3(0,0,17)
	return site

func restore(data: ConfigFile,cleared:=0):
	var jobs = data.get_value("satchel","delivered",0)
	delivered = jobs if jobs is int and jobs in [0,1,2,3] else 0
	var worn = data.get_value("satchel","ring",-1)
	ring = worn if worn is int and worn in range(RINGS.size()) else -1
	var other = data.get_value("satchel","ring2",-1)
	ring2 = other if other is int and other in range(RINGS.size()) and other!=ring else -1
	var ore = data.get_value("satchel","fragments",0)
	fragments = clampi(ore,0,99) if ore is int else 0
	forged = delivered==3 and data.get_value("satchel","forged",false)==true
	var saved = data.get_value("satchel","charm",0)
	charm = saved if saved is int and saved in [1,2,3] and saved<=cleared else 0
	var money = data.get_value("satchel","coins",24)
	coins = clampi(money,0,9999) if money is int else 24
	var count = data.get_value("satchel","tonics",1)
	tonics = clampi(count,0,9) if count is int else 1
	var items = data.get_value("satchel","owned",[])
	if items is Array and items.size()==4:
		for i in range(1,4):
			owned[i] = items[i] is bool and items[i]
	var equipped = data.get_value("satchel","weapon",0)
	weapon = equipped if equipped is int and equipped in [0,1,2] and owned[equipped] else 0
	boots = owned[3] and data.get_value("satchel","boots",false)==true
	var rewards = data.get_value("satchel","paid",0)
	paid = clampi(rewards,0,4095) if rewards is int else 0

func store(data: ConfigFile):
	for key in ["coins","tonics","owned","weapon","boots","paid","charm","delivered","ring","ring2","fragments","forged"]:
		data.set_value("satchel",key,get(key))

func settle(g):
	# Each story milestone pays once, including existing saves. Replayed foes do not.
	var milestones = [g.stage>=2,g.phase==4,g.village.choice!=0,g.salt.complete,
		g.archive.choice!=0,g.feather,g.brina.bond!=0,g.lantern,
		g.path.owned[1],g.path.owned[2],g.path.owned[3],g.land.ridge.choice!=0]
	for i in milestones.size():
		if milestones[i] and (paid & (1<<i))==0:
			paid |= 1<<i
			coins = mini(9999,coins+12)

func apply(g):
	g.path.weapon = weapon if g.loot.worn[0]<0 else 0
	g.path.ring = ring if unlocked(g,ring) else -1
	g.path.ring2 = ring2 if unlocked(g,ring2) else -1
	preload("res://kit_visual.gd").dress(g.hero,weapon,boots,charm)

func equip_charm(g,id: int):
	if g.party or id<0 or id>mini(3,g.descent.completed):
		return
	var before := charm
	charm = id
	if not g.save():
		charm = before
	apply(g)

# Rugo also keeps the headgear of who asks.
static func wares(g,merchant: int) -> Array:
	var cap: int = g.loot.cap()
	return WARES[merchant]+([cap] if merchant==0 and cap>=0 else [])

func nearby(g) -> int:
	if g.party or g.spirit or g.archive.inside(g):
		return -1
	for i in SITES.size():
		if g.near(SITES[i],2.6):
			return i
	return -1

func safe(g) -> bool:
	if g.party or g.spirit or g.archive.inside(g) or g.jump>0 or g.roll>0:
		return false
	for f in g.foes.values():
		if g.near(f.actor.position,12.):
			return false
	return g.impact.waves.is_empty()

func buy(g,merchant: int,item: int) -> bool:
	if merchant not in [0,1] or nearby(g)!=merchant or item not in OFFERS[merchant] or not safe(g):
		return false
	var price: int = STOCK[item][2]
	if coins<price or (tonics>=9 if item==0 else owned[item]):
		return false
	coins -= price
	if item==0:
		tonics += 1
	else:
		owned[item] = true
	if not g.save():
		coins += price
		if item==0:
			tonics -= 1
		else:
			owned[item] = false
		return false
	return true

# Finds sold at the counters. One of each: copies come from the enemies.
func acquire(g,merchant: int,id: int) -> bool:
	if merchant not in [0,1] or nearby(g)!=merchant or id not in wares(g,merchant) or not safe(g):
		return false
	var price: int = COST[g.loot.FINDS[id][2]]
	if g.loot.owned[id] or coins<price:
		return false
	var worn: Array = g.loot.worn.duplicate()
	coins -= price
	g.loot.gain(g,id)
	if not g.save():
		coins += price
		g.loot.owned[id] = 0
		g.loot.worn = worn
		apply(g)
		return false
	return true

func wear(g,item: int):
	if item not in [0,1,2,3] or not owned[item]:
		return
	if item==3:
		boots = not boots
	else:
		weapon = item
		g.loot.worn[0] = -1
	apply(g)
	g.save()

# At the counter of Rugo, of Ada or, in Senzavolto, of the ragman.
func at_counter(g,merchant: int) -> bool:
	if merchant==RAGMAN:
		return not g.party and g.near(g.land.road.town.RAGMAN,3.2)
	return merchant in [0,1] and nearby(g)==merchant

# What a merchant pays. Finds are counted from FIND: they go with all their
# temper, and are paid once for every copy that made it.
func offer(g,merchant: int,item) -> int:
	if not item is int or not at_counter(g,merchant) or not safe(g):
		return 0
	# A goblin never takes the first price.
	var price := ceili(worth(g,item)*(1.25 if g.path.origin==6 else 1.))
	return 0 if using(g,item) or coins+price>9999 else price

func worth(g,item: int) -> int:
	if item==SHARD:
		return 3 if fragments>0 else 0
	if item>=FIND and item<FIND+g.loot.FINDS.size():
		return g.loot.WORTH[g.loot.FINDS[item-FIND][2]]*g.loot.owned[item-FIND]
	if item<0 or item>=STOCK.size() or (tonics<=0 if item==0 else not owned[item]):
		return 0
	return int(STOCK[item][2]/2)

func using(g,item: int) -> bool:
	if item>=FIND:
		return item-FIND in g.loot.worn
	return item>0 and item!=SHARD and (boots if item==3 else weapon==item)

func sell(g,merchant: int,item) -> bool:
	var price := offer(g,merchant,item)
	if price==0:
		return false
	var balance := coins
	var rewards := paid
	var copies: int = g.loot.owned[item-FIND] if item>=FIND else 0
	if item>=FIND:
		g.loot.owned[item-FIND] = 0
	elif item==SHARD:
		fragments -= 1
	elif item==0:
		tonics -= 1
	else:
		owned[item] = false
	coins += price
	if not g.save():
		if item>=FIND:
			g.loot.owned[item-FIND] = copies
		elif item==SHARD:
			fragments += 1
		elif item==0:
			tonics += 1
		else:
			owned[item] = true
		coins = balance
		paid = rewards
		return false
	return true

# Why a tonic cannot be drunk now, empty when it can.
func refusal(g) -> String:
	if g.party or g.spirit or g.archive.inside(g):
		return "Qui non puoi bere"
	if tonics<=0:
		return "Nessun tonico • Li vende Ada, sulla strada per il ponte"
	if g.health>=100:
		return "Vita già al massimo"
	if g.duel.on and g.duel.tactical and g.duel.drunk:
		return "Un solo tonico per scontro"
	if wait>0.:
		return "Un altro sorso tra %d s"%ceili(wait)
	return "Prima torna in piedi" if g.jump>0 or g.roll>0 else ""

func drink(g) -> bool:
	if refusal(g):
		return false
	var before: int = g.health
	var calm := safe(g)
	tonics -= 1
	g.heal(35)
	if not g.save():
		g.health = before
		tonics += 1
		return false
	wait = 0. if calm else THIRST
	if g.duel.on and g.duel.tactical and g.duel.fighting and g.duel.strict(g):
		g.duel.drunk = true
	g.view()
	return true

# The button on the field.
func sip(g):
	var no := refusal(g)
	if no:
		g.say(no)
		return
	var before: int = g.health
	if drink(g):
		g.Foley.play(g.land,"cloth",-6.,1.4)
		g.impact.sparks(g.land,g.hero.position,Color("ff6a5a"))
		g.say("Tonico di achillea • +%d vita"%(g.health-before))

func build(g):
	for i in SITES.size():
		var actor = g.land.resident(SITES[i],5 if i==0 else 4)
		actors.append(actor)
		actor.rotation.y = -PI/2 if i==0 else PI/2
		var nameplate := Label3D.new()
		actor.add_child(nameplate)
		nameplate.text = NAMES[i]
		nameplate.position.y = 2.45
		nameplate.font_size = 36
		nameplate.outline_size = 9
		nameplate.pixel_size = .0009
		nameplate.fixed_size = true
		nameplate.modulate = Color("d0c3a3")
		nameplate.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		nameplate.no_depth_test = false
		nameplate.visibility_range_end = 16
		stalls.append(preload("res://market.gd").new().build(g.land,SITES[i],i))

func refresh(g):
	for i in actors.size():
		actors[i].visible = not g.spirit and not g.archive.inside(g) and not g.descent.level
		stalls[i].visible = actors[i].visible

func frame(g,focus: Vector3):
	for i in stalls.size():
		var stall: MeshInstance3D = stalls[i]
		var bounds := stall.transform*stall.get_aabb()
		stall.visible = actors[i].visible and bounds.intersects_segment(g.camera.position,focus)==null
