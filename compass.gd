extends Control

# Camera-relative field map, 36 metres across unless one looks closer or
# further with the two small signs at its foot or the wheel. The gold diamond tracks
# the same intermediate waypoint as the text route, even across the river.
# The view points up; the arrow in the middle points where the hero faces.
const MID := Vector2(70,70)
# Metres from the middle to the rim.
const REACH := [11.,18.,31.,50.]
const USUAL := 1
# The signs, minus and plus: where they lie, how wide they are, and how far
# from them a finger still counts.
const SIGNS := [Vector2(9,130),Vector2(131,130)]
const DISC := 15.
const FINGER := 27.
const GOLD := Color("f5cd79")
var game
var center := Vector3.ZERO
var angle := 0.0
var cooldown := 0.0
var level := USUAL
var reach := 18.
# Dots a metre, how many metres lie between two dots of the ground, their size.
var dots := 3.25
var step := 2
var thick := 4.

func _ready():
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	material = game.ornaments.veneer()

func _process(dt):
	cooldown -= dt
	if game.atlas.reach!=level:
		look(game.atlas.reach)
	if cooldown<=0:
		queue_redraw()
		cooldown = .066 if reach<20. else .1

func look(at: int):
	level = clampi(at,0,REACH.size()-1)
	game.atlas.reach = level
	reach = REACH[level]
	dots = 58.5/reach
	step = [2,2,3,4][level]
	thick = 4.*maxf(.7,dots*step/6.5)
	cooldown = 0.

# A finger or the mouse on one of the signs. Whoever asks lets it go no further.
func press(at: Vector2) -> bool:
	if not is_visible_in_tree():
		return false
	var here := get_global_transform().affine_inverse()*at
	for i in 2:
		if here.distance_to(SIGNS[i])<FINGER:
			look(level+(1 if i==0 else -1))
			return true
	return false

func over(at: Vector2) -> bool:
	return is_visible_in_tree() and (get_global_transform().affine_inverse()*at).distance_to(MID)<MID.x

func project(p: Vector3) -> Vector2:
	var delta := (p-center).rotated(Vector3.UP,-angle)
	return Vector2(delta.x,delta.z)*dots

# Clockwise from the top of the dial, in radians.
func bearing() -> float:
	var body: Node3D = game.hero
	if game.party:
		# In a group the visible hero is one of the actors.
		body = game.party.actors.get(game.party.slot,body)
	return angle_difference(body.rotation.y,angle)

# Points of the ground along one side of the dial.
func across(middle: float,every:=step) -> Array:
	return range(floori((middle-reach)/every)*every,ceili(middle+reach)+1,every)

# Squares of six metres that hold trunks and walls. From far they are dust.
func trunks(middle: float) -> Array:
	var many := ceili(reach/6.)
	return range(floori(middle/6.)-many,floori(middle/6.)+many+1) if reach<40. else []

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
	# Far apart the dots would step over a narrow track.
	var worn := .5 if step==2 else .3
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
		for x in across(center.x) if ground else []:
			for z in across(center.z):
				if ground.at(x,z)<-.3:
					dot(Vector3(x,0,z),Color("5f6f86"),thick)
				elif ground.track(x,z)>worn:
					dot(Vector3(x,0,z),Color("997a4a"),thick)
		for i in trunks(center.x) if ground else []:
			for j in trunks(center.z):
				for p in ground.walls.get(Vector2i(i,j),[]):
					dot(Vector3(p.x,0,p.z),Color("201f21" if p.y>1.3 else "3a3320"),clampf(p.y*dots,2.,8.*maxf(1.,dots/3.25)))
		for p in game.foes.values():
			dot(p.actor.position,Color("ff5845"),3.4)
	elif not crypt:
		var terra = game.land.terra
		for x in across(center.x):
			var bed: float = terra.river(x)
			if absf(bed-center.z)<reach+6. and x>terra.Monte.POOL:
				for z in range(-6,7,2):
					dot(Vector3(x,0,bed+z),Color("266082"),maxf(4.,dots*1.2))
		if absf(center.x)>2.:
			# Tracks and trunks of the open lands.
			for x in across(center.x):
				for z in across(center.z):
					if absf(x)>13 and terra.track(x,z)>worn:
						dot(Vector3(x,0,z),Color("997a4a"),thick)
			for i in trunks(center.x):
				for j in trunks(center.z):
					for p in terra.walls.get(Vector2i(i,j),[]):
						dot(Vector3(p.x,0,p.z),Color("201f21" if p.y>1.3 else "162c25"),clampf(p.y*dots,2.,8.*maxf(1.,dots/3.25)))
		for z in across(center.z,maxi(1,step-1)):
			if z>-300 and absf(center.x)<reach+1.:
				dot(Vector3(.62*sin(z*.27),0,z),Color("997a4a"),thick)
		if center.z>40.-reach and center.z<60.+reach and absf(center.x-28.)<28.+reach:
			for x in range(2,55,2):
				dot(game.land.Ridge.ground(x,50+.58*sin(x*.43)),Color("aa8658"),thick)
			for p in game.land.ridge.LENSES:
				dot(p,Color("79fff1"),3)
			dot(game.land.ridge.ORRERY,GOLD,4)
		for p in game.land.blockers:
			if absf(p.x-center.x)<reach and absf(p.z-center.z)<reach:
				dot(Vector3(p.x,0,p.z),Color("201f21" if p.y>2 else "162c25"),minf(8.*maxf(1.,dots/3.25),p.y*dots))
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
	for i in 2:
		var shut := level==(REACH.size()-1 if i==0 else 0)
		var ink := Color("6d6257") if shut else Color("f3d9a4")
		draw_circle(SIGNS[i],DISC,Color("120e12e6"),true,-1,true)
		draw_arc(SIGNS[i],DISC,0,TAU,28,Color("9a7a48",.5 if shut else 1.),1.8,true)
		draw_line(SIGNS[i]-Vector2(6.5,0),SIGNS[i]+Vector2(6.5,0),ink,2.8)
		if i==1:
			draw_line(SIGNS[i]-Vector2(0,6.5),SIGNS[i]+Vector2(0,6.5),ink,2.8)
