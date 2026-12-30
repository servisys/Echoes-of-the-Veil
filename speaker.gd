extends Label

var current: Node3D
var verb := "Agisci"
var heading := ""
var signs := {}

func mark(actor: Node3D,symbol: String,height: float):
	if not signs.has(actor):
		var sign := Label3D.new()
		sign.name = "QuestSign"
		sign.position.y = height
		sign.font_size = 82
		sign.outline_size = 15
		sign.pixel_size = .006
		sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		sign.visibility_range_end = 24.
		actor.add_child(sign)
		signs[actor] = sign
	var sign: Label3D = signs[actor]
	sign.visible = not symbol.is_empty() and actor.get_node("Resident").material_override.albedo_color.a>.5
	if sign.text!=symbol:
		sign.text = symbol
		sign.modulate = Color("ffce54" if symbol=="!" else "86ffca")

func update_signs(game):
	var valley: bool = not game.spirit and not game.descent.level and not game.archive.inside(game)
	var offer: bool = game.stage==0 or (game.stage>=3 and game.phase==0) or (game.feather and not game.brina.step)
	var mira := "?" if game.phase==3 else ("!" if offer else "")
	mark(game.land.mira,mira if valley else "",2.99)
	mark(game.land.ivo,"?" if valley and game.phase==2 else "",2.99)
	var town = game.land.road.town
	for i in 3:
		mark(town.actors[i],"" if not valley or not town.met or town.tasks[i] in [1,3] else ("?" if town.tasks[i]==2 else "!"),2.95)
	mark(town.actors[3],"!" if valley and (not town.met or (town.given()==3 and not town.thanked)) else "",2.95)
	for i in game.satchel.actors.size():
		var symbol := "?" if game.satchel.has_trophy(game,i) else "!"
		if not valley or game.satchel.delivered & (1<<i):
			symbol = ""
		mark(game.satchel.actors[i],symbol,3.04)

func _ready():
	horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_font_size_override("font_size",21)
	add_theme_color_override("font_color",Color("ffdf92"))
	add_theme_constant_override("outline_size",6)
	hide()

func identify(game):
	current = null
	verb = "Agisci"
	heading = ""
	if game.passage.ready(game):
		verb = "Rialzati"
		return
	if game.raid.on() or game.raid.verb(game):
		verb = game.raid.verb(game) if game.raid.verb(game) else "Agisci"
		return
	for realm in game.land.realms:
		if realm.verb(game):
			verb = realm.verb(game)
			return
	if game.isle.verb(game):
		verb = game.isle.verb(game)
		return
	if game.sea.verb(game):
		verb = game.sea.verb(game)
		return
	if game.sides.verb(game):
		verb = game.sides.verb(game)
		return
	if game.bane.verb(game):
		verb = game.bane.verb(game)
		return
	if game.rise.verb(game):
		verb = game.rise.verb(game)
		return
	if game.viva.verb(game):
		verb = game.viva.verb(game)
		return
	if game.vite.verb(game):
		verb = game.vite.verb(game)
		return
	if game.onset.verb(game):
		verb = game.onset.verb(game)
		return
	if game.deep.verb(game):
		verb = game.deep.verb(game)
		return
	if game.lands.verb(game):
		verb = game.lands.verb(game)
		return
	if game.spirit:
		if game.cloister.inside(game):
			verb = "Ascolta" if game.path.verses<3 else "Nome"
		elif game.near(game.land.CHESTS[0],2.5):
			verb = "Apri" if not game.path.owned[1] else ("Entra" if game.discovered else "Agisci")
		elif game.near(game.land.GUIDE):
			select(game.land.guide,"Guida","Parla")
		return
	if game.masters.verb(game):
		verb = game.masters.verb(game)
		return
	if game.ride.identify(game):
		verb = "Carro"
		return
	if game.land.road.town.identify(game,self):
		return
	for i in 3:
		if game.land.chests[i].visible and game.near(game.land.CHESTS[i],2.5):
			verb = "Apri"
			return
	if game.near(game.land.MIRA):
		select(game.land.mira,"Mira","Parla" if (game.feather and not game.brina.step) or game.stage==0 or game.phase==3 or (game.stage>=3 and game.phase==0) else "Riposa")
	elif game.phase==2 and game.near(game.land.PORT):
		select(game.land.ivo,"Ivo","Ritorno")
	elif game.village.leda.visible and game.near(game.village.GATE,3):
		select(game.village.leda,"Leda","Parla")
	else:
		var i = game.village.witness(game)
		if i>=0:
			var alive: bool = game.village.choice==1
			select(game.village.people[i] if alive else game.village.markers[i],game.village.RESIDENTS[i],"Parla" if alive else "Ascolta")

func select(actor,title,action):
	current = actor
	verb = action
	heading = title

# First word of what the quest wants from a key: "F Bussa alla porta" gives Bussa.
func asked(game,key: int,letter: String,fallback: String) -> String:
	if not key in game.quest.keys:
		return fallback
	for part in game.quest.instruction.split(" • "):
		if part.begins_with(letter+" "):
			return part.get_slice(" ",1)
	return "Continua"

func follow(game):
	hide()
	if game.party:
		return
	update_signs(game)
	if game.ride.passive():
		current = null
		game.buttons[KEY_E].text = "F   Agisci"
		game.buttons[KEY_F].text = "G   Scelta"
		return
	identify(game)
	game.buttons[KEY_E].text = "F   "+verb
	var other := "Scelta"
	if game.archive.inside(game):
		game.buttons[KEY_E].text = "F   Custodia" if game.archive.notes==3 else "F   Sole"
		other = "Canto" if game.archive.notes==3 else "Luna"
	elif game.brina.choosing(game):
		game.buttons[KEY_E].text = "F   Alba"
		other = "Notte"
	elif game.archive.entrance(game):
		game.buttons[KEY_E].text = "F   Entra"
		other = "Velo"
	elif game.spirit:
		other = "Rivivi" if game.passage.walking else "Torna"
	elif current==game.land.ivo:
		other = "Veglia"
	elif game.salt.complete and (current==game.land.mira or game.near(game.salt.ALTAR)):
		other = "Carro"
	elif game.near(game.land.ABBEY) and game.stage>=2:
		game.buttons[KEY_E].text = "F   Libera" if game.stage==2 else "F   Richiama"
		other = "Vincola" if game.stage==2 else "Velo"
	elif game.phase==1 and game.near(game.land.BEACONS[game.order()[game.solved]],2.5):
		game.buttons[KEY_E].text = "F   Spegni" if game.stage==4 else "F   Accendi"
	elif game.near(game.village.WELL,3.2):
		if game.salt.complete and game.chorus.blessing<=0:
			other = "Coro"
		elif game.village.found==7 and not game.village.choice and game.near(game.village.WELL,3):
			game.buttons[KEY_E].text = "F Richiama"
			other = "Riposo"
	elif game.land.ridge.found==3 and not game.land.ridge.choice and game.near(game.land.ridge.ORRERY,3):
		game.buttons[KEY_E].text = "F   Vivi"
		other = "Morti"
	elif game.salt.found==3 and game.near(game.salt.ALTAR):
		game.buttons[KEY_E].text = "F   Riunisci"
	# Phones hide a key that does nothing, so a key the quest asks for always
	# carries the word of the quest, even where no place above names it.
	if game.buttons[KEY_E].text.ends_with("Agisci"):
		game.buttons[KEY_E].text = "F   "+asked(game,KEY_E,"F","Agisci")
	if other=="Scelta":
		other = asked(game,KEY_F,"G",other)
	game.buttons[KEY_F].text = "G   "+other
	if not current or not current.is_visible_in_tree():
		return
	if current.has_node("Resident") and current.get_node("Resident").material_override.albedo_color.a<.5:
		return
	var anchor := current.global_position+Vector3.UP*(.53 if current is MeshInstance3D else 2.46)
	if not game.camera.is_position_in_frustum(anchor):
		return
	var point: Vector2 = game.camera.unproject_position(anchor)
	var bounds := get_viewport_rect().size
	if point.y<125 or point.x<170 or point.x>bounds.x-180:
		return
	position = point-size*.5
	text = heading
	show()
