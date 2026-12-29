extends Control

# Camera-relative field map, 36 metres across. The gold diamond tracks
# the same intermediate waypoint as the text route, even across the river.
# The view points up; the arrow in the middle points where the hero faces.
const MID := Vector2(70,70)
const GOLD := Color("f5cd79")
var game
var center := Vector3.ZERO
var angle := 0.0
var cooldown := 0.0

func _ready():
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	material = game.ornaments.veneer()

func _process(dt):
	cooldown -= dt
	if cooldown<=0:
		queue_redraw()
		cooldown = .066

func project(p: Vector3) -> Vector2:
	var delta := (p-center).rotated(Vector3.UP,-angle)
	return Vector2(delta.x,delta.z)*3.25

# Clockwise from the top of the dial, in radians.
func bearing() -> float:
	var body: Node3D = game.hero
	if game.party:
		# In a group the visible hero is one of the actors.
		body = game.party.actors.get(game.party.slot,body)
	return angle_difference(body.rotation.y,angle)

func dot(pos,color,r):
	var offset := project(pos)
	if offset.length()<56-r:
		game.ornaments.dot(self,MID+offset,r,color)

func _draw():
	if not game or not game.is_node_ready():
		return
	center = game.hero.position
	angle = game.yaw
	var crypt: bool = center.z< -300 and not game.land.road.tower.within(center) and not game.isle.within(center) and not game.sea.within(center) and not game.land.abroad(center)
	var sheet = game.ornaments
	sheet.put(self,sheet.DIAL,MID)
	sheet.put(self,sheet.GROUND,MID,0.,Color("2e211d") if game.raid.on() else Color("39304b" if crypt else ("5b4a46" if center.z>=119 else ("3b3331" if center.z<-47 else ("4b5160" if center.y>game.land.terra.Monte.SNOW and center.x<game.land.terra.Monte.EDGE else "394728")))))
	if game.archive.inside(game):
		for site in game.archive.SITES:
			dot(site,Color("79fff1"),3.5)
		dot(game.archive.CENTER,GOLD,4)
	elif game.cloister.inside(game):
		for site in game.cloister.SHRINES:
			dot(site,Color("79fff1"),3.5)
		dot(game.cloister.CENTER,GOLD,4)
	elif game.land.abroad(center):
		var ground = game.land.abroad(center).terra
		for x in range(floori(center.x/2.)*2-18,ceili(center.x)+19,2) if ground else []:
			for z in range(floori(center.z/2.)*2-18,ceili(center.z)+19,2):
				if ground.at(x,z)<-.3:
					dot(Vector3(x,0,z),Color("5f6f86"),4)
				elif ground.track(x,z)>.5:
					dot(Vector3(x,0,z),Color("997a4a"),4)
		for i in range(floori(center.x/6.)-3,floori(center.x/6.)+4) if ground else []:
			for j in range(floori(center.z/6.)-3,floori(center.z/6.)+4):
				for p in ground.walls.get(Vector2i(i,j),[]):
					dot(Vector3(p.x,0,p.z),Color("201f21" if p.y>1.3 else "3a3320"),clampf(p.y*3.25,2.,8.))
		for p in game.foes.values():
			dot(p.actor.position,Color("ff5845"),3.4)
	elif not crypt:
		var terra = game.land.terra
		for x in range(floori(center.x/2.)*2-18,ceili(center.x)+19,2):
			var bed: float = terra.river(x)
			if absf(bed-center.z)<24. and x>terra.Monte.POOL:
				for z in range(-6,7,2):
					dot(Vector3(x,0,bed+z),Color("266082"),4)
		if absf(center.x)>2.:
			# Tracks and trunks of the open lands.
			for x in range(floori(center.x/2.)*2-18,ceili(center.x)+19,2):
				for z in range(floori(center.z/2.)*2-18,ceili(center.z)+19,2):
					if absf(x)>13 and terra.track(x,z)>.5:
						dot(Vector3(x,0,z),Color("997a4a"),4)
			for i in range(floori(center.x/6.)-3,floori(center.x/6.)+4):
				for j in range(floori(center.z/6.)-3,floori(center.z/6.)+4):
					for p in terra.walls.get(Vector2i(i,j),[]):
						dot(Vector3(p.x,0,p.z),Color("201f21" if p.y>1.3 else "162c25"),clampf(p.y*3.25,2.,8.))
		for z in range(floori(center.z)-18,ceili(center.z)+19):
			if z>-300 and absf(center.x)<19.:
				dot(Vector3(.62*sin(z*.27),0,z),Color("997a4a"),4)
		if center.z>22 and center.z<78 and absf(center.x-28.)<46.:
			for x in range(2,55,2):
				dot(game.land.Ridge.ground(x,50+.58*sin(x*.43)),Color("aa8658"),4)
			for p in game.land.ridge.LENSES:
				dot(p,Color("79fff1"),3)
			dot(game.land.ridge.ORRERY,GOLD,4)
		for p in game.land.blockers:
			if absf(p.x-center.x)<18. and absf(p.z-center.z)<18.:
				dot(Vector3(p.x,0,p.z),Color("201f21" if p.y>2 else "162c25"),minf(8,p.y*3.25))
		for p in game.foes.values():
			dot(p.actor.position,Color("ff5845"),3.4)
	if not game.party and game.village.choice and not game.spirit:
		for i in 3:
			if not (game.village.heard & (1<<i)):
				dot(game.village.SITES[i],Color("82ffea"),3.7)
		for gate in game.salt.curtains:
			if gate.visible:
				for x in range(-13,14):
					if absf(x-gate.position.x)>game.salt.HALF_GAP:
						dot(Vector3(x,0,gate.position.z),Color("ff7451"),1.9)
	if game.raid.on():
		for i in game.raid.Scene.BELLS.size():
			if game.raid.standing&(1<<i):
				dot(game.raid.C+game.raid.Scene.BELLS[i],Color("c98a45"),5.)
		for m in game.raid.mates:
			dot(m.body.position,Color("7ad98c") if m.up() else Color("6b6b70"),3.)
	if game.party:
		for actor in game.party.actors.values():
			dot(actor.position,Color("42e4de"),3)
	sheet.put(self,sheet.TICKS,MID,angle)
	sheet.put(self,sheet.NORTH,MID+Vector2.UP.rotated(angle)*60)
	if not game.party and game.atlas.pinned_here(game):
		var flag := MID+project(game.atlas.mark).limit_length(51)
		sheet.dot(self,flag,6.,Color("10302c"))
		sheet.dot(self,flag,4.,Color("7df0dc"))
	var aim := MID+project(game.next_point()).limit_length(51)
	sheet.put(self,sheet.AIM,aim)
	sheet.put(self,sheet.ARROW,MID,bearing())
