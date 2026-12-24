extends Control

# Camera-relative field map, 36 metres across. The gold diamond tracks
# the same intermediate waypoint as the text route, even across the river.
const MID := Vector2(70,70)
const GOLD := Color("f5cd79")
var game
var center := Vector3.ZERO
var angle := 0.0
var cooldown := 0.0

func _ready():
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _process(dt):
	cooldown -= dt
	if cooldown<=0:
		queue_redraw()
		cooldown = .08

func project(p: Vector3) -> Vector2:
	var delta := (p-center).rotated(Vector3.UP,-angle)
	return Vector2(delta.x,delta.z)*3.25

func dot(pos,color,r):
	var offset := project(pos)
	if offset.length()<56-r:
		draw_circle(MID+offset,r,color,true,-1,true)

func _draw():
	if not game or not game.is_node_ready():
		return
	center = game.hero.position
	angle = game.yaw
	var crypt: bool = center.z< -300 and not game.land.road.tower.within(center)
	draw_circle(MID,65,Color("11151de8"),true,-1,true)
	draw_circle(MID,58,Color("39304b" if crypt else ("82482e" if center.z>=119 else ("3b3331" if center.z<-47 else "394728"))),true,-1,true)
	if game.archive.inside(game):
		for site in game.archive.SITES:
			dot(site,Color("79fff1"),3.5)
		dot(game.archive.CENTER,GOLD,4)
	elif game.cloister.inside(game):
		for site in game.cloister.SHRINES:
			dot(site,Color("79fff1"),3.5)
		dot(game.cloister.CENTER,GOLD,4)
	elif not crypt:
		for z in range(floori(center.z)-18,ceili(center.z)+19):
			if z>25 and z<38:
				for x in range(-18,19,2):
					dot(Vector3(x,0,z),Color("266082"),4)
			if z>-300:
				dot(Vector3(.62*sin(z*.27),0,z),Color("997a4a"),4)
		if center.z>22 and center.z<78:
			for x in range(2,55,2):
				dot(game.land.Ridge.ground(x,50+.58*sin(x*.43)),Color("aa8658"),4)
			for p in game.land.ridge.LENSES:
				dot(p,Color("79fff1"),3)
			dot(game.land.ridge.ORRERY,GOLD,4)
		for p in game.land.blockers:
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
	if game.party:
		for actor in game.party.actors.values():
			dot(actor.position,Color("42e4de"),3)
	draw_arc(MID,64,0,TAU,80,GOLD,1.3,true)
	draw_arc(MID,59,0,TAU,80,Color("997248"),2,true)
	for i in 16:
		var dir := Vector2.UP.rotated(i*TAU/16+angle)
		draw_line(MID+dir*56,MID+dir*62,GOLD,2 if i%4==0 else 1,true)
	draw_string(ThemeDB.fallback_font,MID+Vector2.UP.rotated(angle)*60+Vector2(-6,6),"N",HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color.WHITE)
	var aim := MID+project(game.next_point()).limit_length(51)
	for r in [7,5]:
		draw_colored_polygon(PackedVector2Array([aim+Vector2.UP*r,aim+Vector2.RIGHT*r,aim+Vector2.DOWN*r,aim+Vector2.LEFT*r]),GOLD if r==5 else Color("503112"))
	draw_colored_polygon(PackedVector2Array([MID+Vector2(0,-7),MID+Vector2(5,6),MID,MID+Vector2(-5,6)]),Color.WHITE)
