extends RefCounted

enum { NONE, BASTION, CURRENT, FROST, REFLUX }
const NAMES = ["Nessun legame", "Bastione", "Corrente", "Brina lunare", "Riflusso"]
const EFFECTS = [
	"Indossa un sigillo e un mantello per attivare un legame.",
	"Il terzo colpo a segno ti protegge per 0,65 s.",
	"Il terzo colpo a segno ricarica subito Schiva.",
	"Eco immobilizza per 2,5 s anziché 1 s.",
	"Una schivata perfetta ricarica subito Eco."
]
const PAIRS = [[],[0,2],[0,3],[1,2],[1,3]]
const TINTS = ["f4cf82","acdaff","f59367","5be4dc"]
const HINTS = ["Sconfiggi i tre custodi","Dopo la scelta alla campana","A ovest, prima del ponte","Dopo la scelta di Ivo"]
const TRAITS = ["Colpo +12","Eco immobilizza per 1 s","Danni subiti −4","Schiva riduce di 1 s il recupero di Eco"]

static func active(path) -> int:
	return maxi(0,PAIRS.find(path.worn))

static func dress(g):
	var fabric = g.hero.get_node("Cloak").material_override
	fabric.set_shader_parameter("mantle",g.path.worn[1])
	fabric.set_shader_parameter("seal",g.path.worn[0])

static func label(text: String,tint: String,size: int):
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size",size)
	l.add_theme_color_override("font_color",Color(tint))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

static func card(g,title,desc,action,tint,callback,selected,locked):
	var b = g.button("",callback)
	b.custom_minimum_size = Vector2(394,124)
	b.disabled = locked
	var box = g.style("253c43" if selected else "151f30")
	box.border_color = Color(tint if selected else "465064")
	box.set_border_width_all(3 if selected else 1)
	b.add_theme_stylebox_override("normal",box)
	b.add_theme_stylebox_override("disabled",g.style("101521"))
	var stack := VBoxContainer.new()
	b.add_child(stack)
	stack.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stack.alignment = BoxContainer.ALIGNMENT_CENTER
	stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stack.add_child(label(title,"a5b1c6" if locked else tint,23))
	stack.add_child(label(desc,"c3cdd5" if locked else "f4ecd8",18))
	stack.add_child(label(action,"99a0ac" if locked else tint,17))
	return b

static func choose(g,index):
	for item in PAIRS[index]:
		if not g.path.owned[item]:
			return
	for item in PAIRS[index]:
		if not item in g.path.worn:
			g.path.wear(item)
	dress(g)
	g.save()
	open(g,true)

static func open(g,sets:=false):
	g.close()
	g.reset_touch()
	g.panel = PanelContainer.new()
	g.panel.add_theme_stylebox_override("panel",g.style("101522fa"))
	g.place(g.panel,-415,-277,830,554,.5,.5)
	var list := VBoxContainer.new()
	g.panel.add_child(list)
	list.add_theme_constant_override("separation",10)
	var nav := HBoxContainer.new()
	list.add_child(nav)
	for b in [g.button("‹   Personaggio",g.CharacterSheet.open.bind(g)),g.button("Oggetti" if sets else "Tutti i legami",open.bind(g,not sets)),g.button("Chiudi   ×",g.close)]:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nav.add_child(b)
	nav.get_child(1).name = "SwitchRelics"
	var current := active(g.path)
	var stats = label("Valori base     •     Colpo %d     •     Eco %d     •     Raggio %.1f m"%[g.path.damage(false,g.stage)+(5 if g.village.choice==1 else 0),g.path.damage(true,g.stage)+(8 if g.archive.choice==2 else 0),g.echo_radius()],"f6dab0",21)
	list.add_child(stats)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation",10)
	grid.add_theme_constant_override("v_separation",10)
	list.add_child(grid)
	for i in 4:
		var b: Button
		if sets:
			var pair = PAIRS[i+1]
			var desc = ["Bronzo","Luna"][pair[0]]+" + "+["Cenere","Marea"][pair[1]-2]
			var locked = not g.path.owned[pair[0]] or not g.path.owned[pair[1]]
			var action = desc+("   •   Incompleto" if locked else ("   •   Attivo" if current==i+1 else "   •   Indossa"))
			b = card(g,NAMES[i+1],EFFECTS[i+1],action,TINTS[i],choose.bind(g,i+1),current==i+1,locked)
		else:
			var worn = i in g.path.worn
			var tracked: bool = i!=0 and g.seeking==i
			var reachable := available(g,i)
			var callback = g.equip.bind(i) if g.path.owned[i] else track.bind(g,i)
			var hint = ["","Nel Velo a est dell’abbazia","A ovest, prima del ponte","A est del guado"][i] if reachable else HINTS[i]
			var action := "Indossa" if g.path.owned[i] else "Da trovare"
			if worn:
				action = "◆   Indossato   •   Rimuovi"
			elif tracked or reachable:
				action = "Interrompi ricerca" if tracked else "Segui il rombo"
			b = card(g,g.Path.ITEMS[i][0],TRAITS[i] if g.path.owned[i] else hint,action,TINTS[i],callback,worn or tracked,not (g.path.owned[i] or reachable or tracked))
		b.name = ("Pair" if sets else "Item")+str(i)
		grid.add_child(b)
	list.add_child(label(NAMES[current],"ffda86",25))
	var effect = label(EFFECTS[current],"b7ebe1",20)
	effect.name = "ActiveEffect"
	list.add_child(effect)

static func available(g,i: int) -> bool:
	if i<1 or i>3 or g.path.owned[i] or g.archive.inside(g) or g.cloister.inside(g):
		return false
	if g.hero.position.x>13 or g.chorus.remaining>0 or g.hero.position.z>118:
		return false
	if i==1:
		return g.stage>=3 or g.spirit
	return not g.spirit and (i==2 or g.phase>=3)

static func track(g,i):
	if g.seeking==i:
		g.seeking = 0
	elif available(g,i):
		g.seeking = i
	else:
		return
	g.close()
	g.save()
	g.action(KEY_N)
	g.view()

static func goal(g) -> Vector3:
	if g.seeking==1 and not g.spirit:
		return g.land.ABBEY
	return g.land.CHESTS[g.seeking-1]

static func guide(g,q):
	var title = g.Path.ITEMS[g.seeking][0]
	var stop := " Per interrompere la ricerca tocca la scheda in Equipaggiamento."
	if g.seeking==1 and not g.spirit:
		return q.step(g,title,goal(g),4,"Vai alla campana dell’abbazia","F Attraversa il Velo",[KEY_F],"Alla campana premi F. Cerca il forziere a est nel mondo degli spiriti."+stop)
	return q.step(g,title,goal(g),2.5,"Cerca il forziere • "+title,"T Apri • "+title,[KEY_E],"Segui il rombo fino al forziere. Poi apri Diario ed Equipaggiamento per indossare l’oggetto."+stop)
