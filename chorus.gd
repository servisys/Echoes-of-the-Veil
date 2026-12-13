extends RefCounted

const Village = preload("res://valbruma.gd")
const ORDER = [2,1,0]
const WINDOW = 8.0
const DURATION = 45.0
const BLESSING = 120.0
var remaining := 0.0
var response := 0.0
var blessing := 0.0
var step := 0
var caller := 0
var credits := {}
var rings := []

func site() -> Vector3:
	return Village.SITES[ORDER[step]]

func reset():
	remaining = 0
	step = 0
	caller = 0
	response = 0
	credits.clear()

func advance(dt):
	blessing = maxf(0,blessing-dt)
	if remaining<=0:
		return
	remaining -= dt
	if remaining<=0:
		reset()
	elif response>0:
		response = maxf(0,response-dt)
		if response<=0:
			caller = 0

func call_well(pos: Vector3,person:=0):
	if blessing>0 or pos.distance_to(Village.WELL)>3.2:
		return false
	if remaining<=0:
		remaining = DURATION
	caller = person
	response = WINDOW if person else 0
	return true

func answer(pos: Vector3,person:=0) -> bool:
	if remaining<=0 or pos.distance_to(site())>3:
		return false
	if person and (not caller or person==caller or response<=0):
		return false
	if person:
		credits[caller] = true
		credits[person] = true
	caller = 0
	response = 0
	step += 1
	if step<3:
		return false
	step = 0
	remaining = 0
	blessing = BLESSING
	return true

func state(caller_slot: int):
	return [remaining,step,response,caller_slot,blessing]

func receive(data):
	remaining = data[0]
	step = data[1]
	response = data[2]
	caller = data[3]
	blessing = data[4]

func build(land):
	for pos in [Village.WELL]+Village.SITES:
		var ring := MeshInstance3D.new()
		var torus := TorusMesh.new()
		torus.inner_radius = 2.8
		torus.outer_radius = 3.0
		torus.rings = 36
		torus.ring_segments = 6
		ring.mesh = torus
		ring.position = pos+Vector3.UP*.13
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		land.add_child(ring)
		ring.hide()
		for i in 8:
			var dir := Vector3.RIGHT.rotated(Vector3.UP,TAU*i/8)
			land.shape(ring,dir*2.9+Vector3.UP*.26,Vector3(.17,.57,.17),"79fff1","stone")
		rings.append(ring)

func display(land,enabled: bool):
	for i in rings.size():
		var ring = rings[i]
		ring.visible = enabled and (i==0 or (remaining>0 and i==ORDER[step]+1))
		if ring.visible:
			ring.material_override = land.materials["79fff1" if blessing>0 or i>0 else "ffcb78"]
			ring.rotation.y = remaining*.5

func caption():
	return "Coro   •   %d/3   •   %d s   •   K   Eco presso %s"%[step,ceili(remaining),Village.NAMES[ORDER[step]]]

func party_hud(game,me):
	display(game.land,true)
	if me.pos.z<63 and blessing>0:
		game.note.text += "   •   Coro %d s"%ceili(blessing)
	if me.pos.z<63 or me.job<0:
		return
	if blessing>0:
		game.task.text = "Coro di Valbruma   •   Eco cura 10   •   %d s"%ceili(blessing)
	elif remaining>0:
		game.task.text = game.route()+"   "+caption()
		game.note.text = "E al pozzo   •   Un compagno risponde con Eco" if response<=0 else "Richiamo di %d   •   Rispondi entro %.1f s"%[caller,response]
	else:
		game.task.text = game.route()+"   Coro di Valbruma   •   E al pozzo per iniziare in due"
		game.note.text = "Uno chiama al pozzo, l’altro risponde nei cerchi turchesi"
