extends RefCounted

const Valley = preload("res://valley.gd")
var remaining := 0.0
var cooldown := 0.0
var blessing := 0.0
var lit := 0
var carriers := {}
var delivered := {}

func use(seat,position: Vector3,guild: int,person:=0) -> bool:
	if cooldown>0 or blessing>0:
		return false
	if position.distance_to(Valley.PORT)<=3 and not carriers.has(seat):
		if remaining<=0:
			remaining = 38
		carriers[seat] = true
	elif carriers.has(seat):
		for i in 3:
			if position.distance_to(Valley.BEACONS[i])<=2.5 and not (lit & (1<<i)):
				lit |= 1<<i
				carriers.erase(seat)
				delivered[person if person else seat] = guild
				if lit==7:
					remaining = 0
					blessing = 90
					carriers.clear()
					return true
	return false

func advance(dt):
	if remaining>0:
		remaining = maxf(0,remaining-dt)
		if remaining<=0:
			reset()
			cooldown = 15
	elif blessing>0:
		blessing = maxf(0,blessing-dt)
		if blessing<=0:
			reset()
	else:
		cooldown = maxf(0,cooldown-dt)

func reset():
	lit = 0
	carriers.clear()
	delivered.clear()

func state():
	return [remaining,cooldown,blessing,lit,carriers.keys()]

func show_state(data,game,seat):
	remaining = data[0]
	cooldown = data[1]
	blessing = data[2]
	lit = data[3]
	for i in 3:
		game.land.fires[i].visible = bool(lit & (1<<i))
	for lantern in game.land.garlands:
		lantern.visible = blessing>0
	for id in game.party.actors:
		game.party.actors[id].get_node("Light").visible = id in data[4]
	if blessing>0:
		game.note.text = "Guado benedetto   •   Danni dell’onda −10   •   %d s"%ceili(blessing)
	elif remaining>0:
		var goal := "E   Consegna al braciere" if seat in data[4] else "E   Prendi luce da Ivo"
		game.note.text = "%s   •   %d/3   •   %d s"%[goal,int(bool(lit&1))+int(bool(lit&2))+int(bool(lit&4)),ceili(remaining)]
	elif game.hero.position.z>20:
		game.note.text = "Nuovo tentativo tra %d s"%ceili(cooldown) if cooldown>0 else "E   Prendi la luce da Ivo oltre il ponte   •   Accendi tre bracieri"
