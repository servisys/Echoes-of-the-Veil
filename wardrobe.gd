extends RefCounted

# Equipment and bag on one page: clothes hang to the left of the hero, jewels to the right,
# the bag is a grid of pictures, and the card below compares before you wear.
const Bag = preload("res://satchel.gd")
const Gear = preload("res://relics.gd")
const Field = preload("res://loot.gd")
const Tile = preload("res://item_tile.gd")
const Folio = preload("res://folio.gd")
const NAMES := {"colpo":"Colpo","eco":"Eco","critico":"Critico","difesa":"Difesa","sangue":"Vita a ogni crepa","cura":"Vita a ogni vittoria"}
const TITLES := ["ARMA","SIGILLO","SPALLE","PIEDI","COLLO","ANELLO","ELMO","ARMATURA","GUANTI","PANTALONI","ORECCHINO","ORECCHINO","ANELLO"]
# Two columns on the left of the hero, two on the right.
const DOLL := [[6,7,9,3],[2,8,0],[10,5,4],[11,12,1]]
# Places that take the same things, one for each side of the body.
const TWIN := {5:12,10:11}
# The places of loot.worn on this page.
const FIELD := [0,6,7,8,9,10,11]
const PLAIN := ["","Nessun sigillo","Nessun mantello","Calzari consumati","Nessun amuleto","Nessun anello","Celata da viaggio","Corazza da viaggio","Mani nude","Gambe nude","Nessun orecchino","Nessun orecchino","Nessun anello"]
const CELLS := 24
const COLUMNS := 6
# What the card shows: an item, or a slot when it is empty.
static var chosen := -1
static var place := -1
# The place on the hero touched last: the next thing goes there if it can.
static var aim := -1

static func kind(slot: int) -> int:
	return TWIN.find_key(slot) if slot in TWIN.values() else slot

# Where an item would go: the place asked for, a free one, or the first.
static func goal(g,id: int) -> int:
	var slot := slot_of(id)
	if slot in TWIN:
		if aim>=0 and kind(aim)==slot:
			return aim
		var worn := equipped(g)
		if worn[slot]>=0 and worn[TWIN[slot]]<0:
			return TWIN[slot]
	return slot

static func slot_of(id: int) -> int:
	if id>=100:
		return FIELD[Field.FINDS[id-100][1]]
	return 5 if id>=12 else (-1 if id==11 else [0,0,0,3,1,1,2,2,4,4,4][id])

static func owns(g,id: int) -> bool:
	if id>=100:
		return id-100<Field.FINDS.size() and g.loot.owned[id-100]>0
	if id>=18 or id<0:
		return false
	if id>=12:
		return g.satchel.unlocked(g,id-12)
	if id==11:
		return g.satchel.tonics>0
	if id>=8:
		return id-7<=g.descent.completed
	return g.path.owned[id-4] if id>=4 else g.satchel.owned[id]

static func equipped(g) -> Array:
	var worn: Array = g.loot.worn
	return [
		100+worn[0] if worn[0]>=0 else g.satchel.weapon,
		4+g.path.worn[0] if g.path.worn[0]>=0 else -1,
		4+g.path.worn[1] if g.path.worn[1]>=0 else -1,
		3 if g.satchel.boots else -1,
		7+g.satchel.charm if g.satchel.charm else -1,
		12+g.satchel.ring if g.satchel.ring>=0 else -1,
		100+worn[1] if worn[1]>=0 else -1,
		100+worn[2] if worn[2]>=0 else -1,
		100+worn[3] if worn[3]>=0 else -1,
		100+worn[4] if worn[4]>=0 else -1,
		100+worn[5] if worn[5]>=0 else -1,
		100+worn[6] if worn[6]>=0 else -1,
		12+g.satchel.ring2 if g.satchel.ring2>=0 else -1]

static func every() -> Array:
	var ids := range(18)
	ids.append_array(range(100,100+Field.FINDS.size()))
	return ids

static func title(g,id: int) -> String:
	if id>=100:
		return Field.FINDS[id-100][0]
	if id>=12:
		return Bag.RINGS[id-12][0]
	if id==11:
		return "Tonico di achillea"
	if id>=8:
		return Bag.CHARMS[id-7]
	if id>=4:
		return g.Path.ITEMS[id-4][0]
	return ["Lama da viaggio","Lama di ferro","Bastone di frassino",Bag.STOCK[3][0]][id]

static func numbers(g,id: int) -> Dictionary:
	if id>=100:
		return g.loot.amounts(id-100)
	return {1:{"colpo":4},2:{"eco":6},4:{"colpo":12},6:{"difesa":4},12:{"colpo":2},13:{"eco":5},16:{"eco":10},17:{"colpo":3,"eco":6}}.get(id,{})

static func gift(id: int) -> String:
	match id:
		3: return "Schiva torna pronta 0,15 s prima"
		5: return "Eco blocca i nemici per 1 s"
		7: return "Schiva accorcia di 1 s l’attesa di Eco"
		11: return "Ridà 35 vita. Coi nemici vicini, un sorso ogni 20 s"
		14,15: return Bag.RINGS[id-12][1]
	return Bag.EFFECTS[id-7] if id in [8,9,10] else ""

static func better(g,id: int,worn: Array) -> bool:
	var slot := goal(g,id)
	if slot<0 or id in worn:
		return false
	if worn[slot]>=0 and gift(worn[slot])!="":
		return false
	return total(g,id)>(total(g,worn[slot]) if worn[slot]>=0 else 0)

static func total(g,id: int) -> int:
	return numbers(g,id).values().reduce(func(a,b): return a+b,0)

static func accepts(g,item,slot: int) -> bool:
	if g.party or not item is int or item==11 or not owns(g,item):
		return false
	if item>=12 and not g.satchel.safe(g):
		return false
	var worn := equipped(g)
	if slot==-1:
		return item!=0 and item in worn
	return kind(slot)==slot_of(item) and worn[slot]!=item

static func drop(g,item,slot: int):
	if not accepts(g,item,slot):
		return
	chosen = item
	place = -1
	aim = -1
	if item>=100:
		g.loot.wear(g,item-100,FIELD.find(slot))
	elif item>=12:
		g.satchel.wear_ring(g,-1 if slot==-1 else item-12,slot==12 or (slot==-1 and g.satchel.ring2==item-12))
	elif item>=8:
		g.satchel.equip_charm(g,0 if slot==-1 else item-7)
	elif item<4:
		g.satchel.wear(g,0 if slot==-1 and item!=3 else item)
	else:
		g.path.wear(item-4)
		Gear.dress(g)
		g.save()
	g.Foley.play(g.land,"cloth" if slot==-1 else ("draw" if slot==0 else "latch"),-6.,1.)
	g.CharacterSheet.open(g)

static func node_name(id: int) -> String:
	if id>=100:
		return "Find%d"%(id-100)
	if id>=12:
		return "Ring%d"%(id-12)
	return "DrinkTonic" if id==11 else ("PackCharm%d"%(id-7) if id>=8 else ("PackRelic%d"%(id-4) if id>=4 else "PackItem%d"%id))

static func tile(g,id: int,slot: int,side: float) -> Button:
	var t = Tile.new()
	t.id = id
	t.slot = slot
	t.side = side
	t.custom_minimum_size = Vector2(side,side)
	t.focus_mode = Control.FOCUS_ALL
	if id>=0:
		t.tint = Color(g.CharacterSheet.QUALITY_COLOR[g.CharacterSheet.rank(id)])
		t.grade = g.CharacterSheet.rank(id) if id!=11 else -1
		t.tooltip_text = title(g,id)
		if id==11:
			t.count = "×%d"%g.satchel.tonics
		elif id>=100 and g.loot.owned[id-100]>1:
			t.count = "+%d"%(g.loot.owned[id-100]-1)
	t.pressed.connect(func(): select(g,id,slot))
	# Twice in a row wears, stores or drinks without going to the card.
	t.gui_input.connect(func(event):
		if event is InputEventMouseButton and event.double_click and event.button_index==MOUSE_BUTTON_LEFT:
			use.call_deferred(g,id))
	var lift = func(_at):
		if id<0 or (slot>=0 and id==0) or id==11 or not accepts(g,id,-1 if slot>=0 else goal(g,id)):
			return null
		var ghost = Tile.new()
		ghost.id = id
		ghost.side = side
		ghost.tint = t.tint
		ghost.size = Vector2(side,side)
		ghost.position = -Vector2(side,side)*.5
		var holder := Control.new()
		holder.add_child(ghost)
		mark(g,-1,slot_of(id) if slot<0 else -1)
		holder.tree_exiting.connect(func():
			if is_instance_valid(t) and t.is_inside_tree():
				mark(g,chosen,place))
		t.set_drag_preview(holder)
		return id
	if Folio.paired(g):
		# Clothes and bag stand on two pages here: a finger that moves scrolls.
		t.mouse_filter = Control.MOUSE_FILTER_PASS
		return t
	t.set_drag_forwarding(lift,func(_p,value): return accepts(g,value,slot),func(_p,value): drop(g,value,slot))
	return t

static func use(g,id: int):
	if not g.panel or id<0:
		return
	if id==11:
		g.satchel.drink(g)
		g.CharacterSheet.open(g)
		return
	drop(g,id,-1 if id in equipped(g) else goal(g,id))

static func select(g,id: int,slot: int):
	chosen = id
	place = slot
	if slot>=0:
		aim = slot
	mark(g,id,slot)
	card(g)

# Gold frame on the choice. A slot dims whatever cannot go there.
static func mark(g,id: int,slot: int):
	if not g.panel:
		return
	for t in g.panel.find_children("*","Button",true,false):
		if t.get_script()!=Tile or t.disabled:
			continue
		t.lit = (id>=0 and t.id==id) or (slot>=0 and t.slot==slot)
		t.faint = slot>=0 and t.slot<0 and slot_of(t.id)!=kind(slot)
		t.queue_redraw()

static func build(g,body):
	var worn := equipped(g)
	if chosen>=0 and not owns(g,chosen):
		chosen = -1
	if chosen<0 and place>=0:
		chosen = worn[place]
	if chosen>=0:
		place = worn.find(chosen)
	if Folio.paired(g):
		pocket(g,body,worn)
		return
	var row := HBoxContainer.new()
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation",14)
	body.add_child(row)
	var hero := VBoxContainer.new()
	hero.add_theme_constant_override("separation",4)
	row.add_child(hero)
	var heading = g.CharacterSheet.text(g.path.title()+"  •  Livello %d"%g.path.level(),21,"e7d3a8")
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hero.add_child(heading)
	var doll := HBoxContainer.new()
	doll.add_theme_constant_override("separation",4)
	hero.add_child(doll)
	figure(g,doll,worn,72.,22,Vector2(240,408))
	var low := HBoxContainer.new()
	low.add_theme_constant_override("separation",8)
	hero.add_child(low)
	var stats := HFlowContainer.new()
	stats.name = "CharacterStats"
	stats.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stats.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	stats.add_theme_constant_override("h_separation",12)
	stats.add_theme_constant_override("v_separation",0)
	low.add_child(stats)
	for fact in values(g,worn):
		var box: Control = Folio.amount(fact[0],fact[2],fact[3],18)
		box.tooltip_text = fact[1]
		box.get_child(1).name = fact[1]
		stats.add_child(box)
	low.add_child(ties(g,64.))
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation",8)
	row.add_child(right)
	var stash := PanelContainer.new()
	stash.name = "Stash"
	var well = g.style("0c0a0dd8")
	well.border_color = Color("3d3126")
	stash.add_theme_stylebox_override("panel",well)
	right.add_child(stash)
	var store = func(_p,value): drop(g,value,-1)
	stash.set_drag_forwarding(Callable(),func(_p,value): return accepts(g,value,-1),store)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(COLUMNS*84-6,4*84-6)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.mouse_filter = Control.MOUSE_FILTER_PASS
	stash.add_child(scroll)
	var grid := GridContainer.new()
	grid.name = "Finds"
	grid.columns = COLUMNS
	grid.mouse_filter = Control.MOUSE_FILTER_PASS
	grid.add_theme_constant_override("h_separation",6)
	grid.add_theme_constant_override("v_separation",6)
	scroll.add_child(grid)
	# Worn things live on the hero, everything else is here, slot by slot.
	var inside := kept(g,worn)
	if inside.size()<=CELLS:
		scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	fill(g,grid,inside,worn,78.)
	for i in range(inside.size(),CELLS):
		var gap = Tile.new()
		gap.disabled = true
		gap.focus_mode = Control.FOCUS_NONE
		gap.custom_minimum_size = Vector2(78,78)
		gap.side = 78.
		gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		grid.add_child(gap)
	var frame := PanelContainer.new()
	frame.name = "Card"
	frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var parchment = g.style("17131af2")
	parchment.set_content_margin_all(10)
	frame.add_theme_stylebox_override("panel",parchment)
	right.add_child(frame)
	card(g)
	mark(g,chosen,place)
	g.panel.find_child("DropSlot0",true,false).grab_focus()

# What the bag holds, slot by slot.
static func kept(g,worn: Array) -> Array:
	var inside := every().filter(func(id): return owns(g,id) and id not in worn)
	inside.sort_custom(func(a,b): return [slot_of(a),-g.CharacterSheet.rank(a),a]<[slot_of(b),-g.CharacterSheet.rank(b),b])
	return inside

static func fill(g,grid: Control,inside: Array,worn: Array,side: float):
	for id in inside:
		var t := tile(g,id,-1,side)
		t.name = node_name(id)
		t.up = better(g,id,worn)
		grid.add_child(t)

# The hero with what is worn on both sides.
static func figure(g,doll: Control,worn: Array,side: float,gap: int,frame: Vector2,tall:=false):
	for i in 4:
		var column := VBoxContainer.new()
		column.add_theme_constant_override("separation",gap)
		doll.add_child(column)
		if i==1:
			g.CharacterSheet.portrait(g,doll,frame,false,tall)
		for slot in DOLL[i]:
			var t := tile(g,worn[slot],slot,side)
			t.name = "DropSlot%d"%slot
			column.add_child(t)
			t.size_flags_horizontal = Control.SIZE_SHRINK_CENTER

# Symbol, name, value and colour of what the hero is worth.
static func values(g,worn: Array) -> Array:
	return [["heart","Vita",str(g.health),"ff7a6a"],["sword","Colpo",str(g.path.damage(false,g.stage)+(5 if g.village.choice==1 else 0)+g.loot.bonus(g,"colpo")),"f0a070"],
		["creation","Eco",str(g.path.damage(true,g.stage)+(8 if g.archive.choice==2 else 0)+g.loot.bonus(g,"eco")),"8fd0ff"],["circle-double","Raggio","%.1f m"%g.echo_radius(),"8fd0ff"],
		["shield","Difesa",str(g.loot.bonus(g,"difesa")+(4 if 6 in worn else 0)),"9fd0a0"],["crosshairs","Critico","%d%%"%g.loot.bonus(g,"critico"),"ffd070"]]

static func ties(g,side: float) -> Control:
	var bond: int = Gear.active(g.path)
	var bonds = Folio.Emblem.new()
	bonds.name = "Bonds"
	bonds.symbol = "link-variant"
	bonds.tint = Color(Gear.TINTS[bond-1]).darkened(.2) if bond else Color("6a5236")
	bonds.on = bond>0
	bonds.side = side
	bonds.tooltip_text = "Sigilli, mantelli e legami"
	bonds.pressed.connect(Gear.open.bind(g))
	return bonds

# On a phone: what is worn, the bag and the values are three parts of the page,
# each as large as a finger asks, with the card always beside.
static func pocket(g,body: Control,worn: Array):
	var big: float = Folio.Emblem.big
	var room: Vector2 = Folio.Glass.room(g).size
	var at: int = g.CharacterSheet.Calls.leaves(g,body,0,["Indosso","Zaino","Valori"])
	if at==0:
		var side := clampf((room.y-232.)/4.,76.,104.)
		var doll := HBoxContainer.new()
		doll.alignment = BoxContainer.ALIGNMENT_CENTER
		doll.add_theme_constant_override("separation",8)
		body.add_child(doll)
		figure(g,doll,worn,side,8,Vector2(clampf(room.x*.56-side*4.-90.,150.,330.),side*4.+24.),true)
	elif at==1:
		var inside := kept(g,worn)
		if inside.is_empty():
			body.add_child(g.CharacterSheet.text("Lo zaino è vuoto. I nemici abbattuti lasciano armi, elmi e armature.",18))
		var flow := HFlowContainer.new()
		flow.name = "Finds"
		flow.add_theme_constant_override("h_separation",10)
		flow.add_theme_constant_override("v_separation",10)
		body.add_child(flow)
		fill(g,flow,inside,worn,70.*big)
		# The hero stays in sight, to see each thing as it is worn.
		var halves: Control = g.panel.find_child("Halves",true,false)
		g.CharacterSheet.portrait(g,halves,Vector2(clampf(room.x*.18,190.,250.),200),false,true)
		halves.move_child(halves.get_child(-1),0)
	else:
		body.add_child(g.CharacterSheet.text(g.path.title()+"  •  Livello %d"%g.path.level(),20,"e7d3a8"))
		var grid := GridContainer.new()
		grid.name = "CharacterStats"
		grid.columns = 2
		grid.add_theme_constant_override("h_separation",36)
		grid.add_theme_constant_override("v_separation",6)
		body.add_child(grid)
		for fact in values(g,worn):
			var box: HBoxContainer = Folio.amount(fact[0],"%s  %s"%[fact[1],fact[2]],fact[3],roundi(19*big))
			box.get_child(1).name = fact[1]
			grid.add_child(box)
		var bonds := ties(g,66.*big)
		bonds.caption = "Legami"
		bonds.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		body.add_child(bonds)
	var frame := PanelContainer.new()
	frame.name = "Card"
	frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var parchment = g.style("17131af2")
	parchment.set_content_margin_all(12)
	frame.add_theme_stylebox_override("panel",parchment)
	g.panel.find_child("Halves",true,false).add_child(frame)
	card(g)
	mark(g,chosen,place)
	# Arrow keys and a pad start from the open part.
	var tab: Button = g.panel.find_child("Leaf%d"%at,true,false)
	tab.focus_mode = Control.FOCUS_ALL
	tab.grab_focus()

static func turn(g,slot: int):
	aim = slot
	place = slot
	chosen = -1
	g.CharacterSheet.Calls.leaf[0] = 1
	g.CharacterSheet.open(g)

static func big_button(b: Button):
	b.custom_minimum_size.y = 72
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_font_size_override("font_size",roundi(19*Folio.Emblem.big))

static func card(g):
	var frame: PanelContainer = g.panel.find_child("Card",true,false)
	for old in frame.get_children():
		frame.remove_child(old)
		old.queue_free()
	var tall := Folio.paired(g)
	var row: BoxContainer = VBoxContainer.new() if tall else HBoxContainer.new()
	row.add_theme_constant_override("separation",12)
	frame.add_child(row)
	# On a phone the words scroll and the buttons stand below them.
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation",10)
	var pane: Control = null
	if tall:
		pane = ScrollContainer.new()
		pane.size_flags_vertical = Control.SIZE_EXPAND_FILL
		pane.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var words := VBoxContainer.new()
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.add_theme_constant_override("separation",1)
	var worn := equipped(g)
	var id := chosen
	if tall:
		pane.add_child(words)
	if id<0:
		row.add_child(pane if tall else words)
		row.add_child(foot)
		if place<0:
			roll(g,words,worn,1 if tall else 2)
			return
		words.add_child(g.CharacterSheet.text("%s   •   %s"%[TITLES[place],PLAIN[place]],20,"e7d3a8"))
		var here := every().any(func(i): return owns(g,i) and slot_of(i)==kind(place))
		words.add_child(g.CharacterSheet.text("Scegli dallo zaino uno degli oggetti in evidenza." if here else where(g,place),16,"b8ad9b"))
		if tall and here and g.CharacterSheet.Calls.leaf[0]==0:
			var pick = g.button("Scegli dallo zaino",turn.bind(g,place))
			pick.name = "Pick"
			big_button(pick)
			foot.add_child(pick)
		return
	var tint: Color = Color(g.CharacterSheet.QUALITY_COLOR[g.CharacterSheet.rank(id)])
	var picture = Tile.new()
	picture.id = id
	picture.side = 96.
	picture.tint = tint
	picture.grade = g.CharacterSheet.rank(id) if id!=11 else -1
	picture.disabled = true
	picture.custom_minimum_size = Vector2(96,96)
	picture.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	if tall:
		picture.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(picture)
	row.add_child(pane if tall else words)
	var on: bool = id in worn
	var slot := worn.find(id) if on else goal(g,id)
	words.add_child(g.CharacterSheet.text(title(g,id),22,tint.lightened(.15).to_html(false)))
	var grade: String = Field.GRADES[g.CharacterSheet.rank(id)]
	words.add_child(g.CharacterSheet.text("%s  •  %s%s"%[grade.to_upper() if id!=11 else "Tonico",(TITLES[slot].capitalize() if slot>=0 else "Pozione")+("  •  Liv. %d"%g.loot.power[id-100] if id>=100 and g.loot.power[id-100] else ""),"  •  Indossato" if on else ""],16,tint.to_html(false) if id!=11 else "a8967a"))
	var mine := numbers(g,id)
	var rival: int = worn[slot] if slot>=0 and not on else -1
	var theirs := numbers(g,rival) if rival>=0 else {}
	var facts := HFlowContainer.new()
	facts.add_theme_constant_override("h_separation",16)
	facts.add_theme_constant_override("v_separation",0)
	words.add_child(facts)
	for key in NAMES:
		if not mine.has(key) and not theirs.has(key):
			continue
		var value: int = mine.get(key,0)
		var change: int = value-theirs.get(key,0)
		var unit := "%" if key=="critico" else ""
		var fact := HBoxContainer.new()
		fact.add_theme_constant_override("separation",5)
		facts.add_child(fact)
		fact.add_child(line("%s +%d%s"%[NAMES[key],value,unit] if value else NAMES[key]+" 0","f0e6d2",18))
		if not on and slot>=0 and change:
			var tone := "7fe08a" if change>0 else "ff7a62"
			var sign := Control.new()
			sign.custom_minimum_size = Vector2(12,12)
			sign.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			sign.draw.connect(func():
				var tip := 1. if change>0 else 11.
				sign.draw_colored_polygon([Vector2(6,tip),Vector2(12,12-tip),Vector2(0,12-tip)],Color(tone)))
			fact.add_child(sign)
			fact.add_child(line(str(absi(change)),tone,18))
	if gift(id):
		words.add_child(g.CharacterSheet.text(gift(id),17,"9fdcd0"))
	elif mine.is_empty() and theirs.is_empty():
		words.add_child(g.CharacterSheet.text("Nessun bonus",17,"b8ad9b"))
	if rival>=0:
		words.add_child(g.CharacterSheet.text("Al posto di: "+title(g,rival)+(" (perdi: %s)"%gift(rival).to_lower() if gift(rival) else ""),16,"b8ad9b"))
	var act = g.button("Riponi" if on else ("Bevi" if id==11 else "Indossa"),use.bind(g,id))
	act.name = "Act"
	act.custom_minimum_size = Vector2(132,60)
	act.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	act.add_theme_stylebox_override("normal",g.style("5a2a1c" if not on else "23262e"))
	if tall:
		big_button(act)
		foot.add_child(act)
		row.add_child(foot)
		var other := kept(g,worn).any(func(i): return slot>=0 and slot_of(i)==kind(slot))
		if on and other and g.CharacterSheet.Calls.leaf[0]==0:
			var swap = g.button("Cambia",turn.bind(g,slot))
			swap.name = "Pick"
			big_button(swap)
			foot.add_child(swap)
	else:
		row.add_child(act)
	var safe: bool = g.satchel.safe(g)
	if id==11:
		act.disabled = g.satchel.refusal(g)!=""
		if g.satchel.wait>0.:
			words.add_child(g.CharacterSheet.text(g.satchel.refusal(g)+".",16,"ff9a7a"))
	else:
		act.disabled = not accepts(g,id,-1 if on else slot)
	if id==0 and on:
		act.hide()
	elif id!=11 and act.disabled and not safe:
		words.add_child(g.CharacterSheet.text("Prima allontanati dai nemici.",16,"ff9a7a"))

# Nothing chosen yet: the name and the worth of everything worn.
static func roll(g,words: Control,worn: Array,columns: int):
	var heading: Label = g.CharacterSheet.text("Indossi",20,"e7d3a8")
	words.add_child(heading)
	var list := GridContainer.new()
	list.name = "Worn"
	list.columns = columns
	list.add_theme_constant_override("h_separation",14)
	list.add_theme_constant_override("v_separation",0)
	words.add_child(list)
	var count := 0
	for column in DOLL:
		for slot in column:
			var id: int = worn[slot]
			if id<0:
				continue
			count += 1
			var row := HBoxContainer.new()
			row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_theme_constant_override("separation",7)
			list.add_child(row)
			var tint := Color(g.CharacterSheet.QUALITY_COLOR[g.CharacterSheet.rank(id)])
			row.add_child(line(title(g,id),tint.lightened(.15).to_html(false),16))
			var worth := line(brief(g,id),"b8ad9b",14)
			worth.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			worth.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			row.add_child(worth)
	# Beside a full bag the card holds seven lines.
	heading.visible = columns==1 or count<11
	if count<9:
		words.add_child(g.CharacterSheet.text("Tocca un oggetto per i dettagli. Due tocchi lo indossano o lo ripongono.",15,"8f8678"))

# The worth of a thing on one short line.
static func brief(g,id: int) -> String:
	var mine := numbers(g,id)
	var parts := []
	for key in NAMES:
		if mine.has(key):
			parts.append("%s +%d%s"%[NAMES[key],mine[key],"%" if key=="critico" else ""])
	if gift(id):
		parts.append(gift(id))
	return " • ".join(parts)

static func line(value: String,color: String,pixels: int) -> Label:
	var l := Label.new()
	l.text = value
	l.add_theme_font_size_override("font_size",roundi(pixels*Folio.Emblem.big))
	l.add_theme_color_override("font_color",Color(color))
	return l

static func where(g,slot: int) -> String:
	match kind(slot):
		1,2:
			for i in ([0,1] if slot==1 else [2,3]):
				if not g.path.owned[i]:
					return "%s: %s"%[g.Path.ITEMS[i][0],g.Path.ITEMS[i][2]]
		3: return "Rugo, il fabbro, vende stivali da viandante."
		4: return "Gli amuleti si vincono nella Discesa, uno per ogni maestro."
		5: return "Gli anelli si vincono dai custodi: %s."%", ".join(Bag.RINGS.slice(0,3).map(func(r): return r[2]))
		8,9: return "Rugo vende guanti e pantaloni. I migliori li lasciano i nemici."
		10: return "Ada vende orecchini. I migliori li lasciano i nemici."
	return "I nemici abbattuti lasciano armi, elmi e armature. Passa sul fascio di luce per raccoglierli."
