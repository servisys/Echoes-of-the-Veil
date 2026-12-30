extends SceneTree

# The menus on a long phone: one question a page, letters that can be read,
# nothing under the gesture bar or the notch.
const Glass = preload("res://glass.gd")
const Roster = preload("res://roster.gd")
const Heroes = Roster.Heroes
var g
# The smallest letters allowed, in CSS pixels: 17 is what a page is read in.
const READ := 12.

func _initialize():
	run.call_deferred()

func glass(size: Vector2i,css: Array):
	Glass.trial = PackedFloat64Array(css)
	root.size = size
	await process_frame
	await process_frame

# Everything one can touch or read outside a scroll stays in the free part.
func inside(what: String):
	var room := Glass.room(g).grow(.5)
	for c in g.panel.find_children("*","Button",true,false):
		var up: Node = c.get_parent()
		while up!=g.panel and not up is ScrollContainer:
			up = up.get_parent()
		if up is ScrollContainer:
			continue
		var box: Rect2 = c.get_global_transform()*Rect2(Vector2.ZERO,c.size)
		assert(room.encloses(box),"%s: %s %s outside %s"%[what,c.name,box,room])

func least() -> int:
	var small := 99
	for l in g.panel.find_children("*","Label",true,false):
		small = mini(small,l.get_theme_font_size("font_size"))
	return small

# The bag on a phone: an empty place leads to what fits it, a blade is worn
# with two touches, and every talent and trial still opens its card.
func bag():
	var sheet = g.CharacterSheet
	sheet.Calls.leaf[0] = 0
	sheet.Wardrobe.chosen = -1
	sheet.open(g,0)
	await process_frame
	g.panel.find_child("DropSlot0",true,false).pressed.emit()
	await process_frame
	g.panel.find_child("Pick",true,false).pressed.emit()
	await process_frame
	assert(sheet.Calls.leaf[0]==1)
	var found: Array = g.panel.find_children("Find*","Button",true,false).filter(func(b): return b.name!="Finds")
	assert(found.size()>1)
	found = found.filter(func(b): return not b.id in sheet.equipped(g))
	var chosen: int = found[-1].id
	found[-1].pressed.emit()
	await process_frame
	g.panel.find_child("Act",true,false).pressed.emit()
	await process_frame
	await process_frame
	assert(sheet.Calls.leaf[0]==1 and chosen in sheet.equipped(g))
	sheet.Calls.leaf[3] = 0
	sheet.open(g,3)
	await process_frame
	assert(g.panel.find_children("Node*","Button",true,false).size()==8)
	assert(g.panel.find_child("Refund",true,false))
	for leaf in [1,2]:
		sheet.Calls.leaf[3] = leaf
		sheet.open(g,3)
		await process_frame
		await process_frame
		assert(g.panel.find_child("Ability5" if leaf==1 else "Rolls",true,false))
	sheet.Calls.leaf[3] = 0

func run():
	Heroes.folder = "user://glass-heroes-%s"%Time.get_ticks_usec()
	g = preload("res://world.tscn").instantiate()
	g.file = "user://glass-%s.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	await process_frame
	g.set_physics_process(false)
	g.skin.touch = true
	# An iPhone 16 Pro Max on the whole screen and in Safari, a Pixel 8 Pro with the
	# bar of the browser, a low one, a small old one.
	for phone in [[Vector2i(1408,648),[62,62,21,440]],[Vector2i(1152,648),[0,0,0,375]],[Vector2i(1670,648),[0,0,24,368]],[Vector2i(1548,648),[59,59,21,390]],[Vector2i(1300,648),[0,0,24,330]]]:
		await glass(phone[0],phone[1])
		var unit: float = phone[1][3]/648.
		assert(Glass.wide(g))
		for id in Roster.Calls.Vocations.ALL:
			for reading in [false,true]:
				Roster.draft = {"name":"Prova","origin":4,"vocation":id,"step":1,"reading":reading}
				Roster.forge(g)
				await process_frame
				await process_frame
				inside("class "+id)
				assert(least()*unit>=READ,"%s: letters of %.1f"%[id,least()*unit])
				assert(g.panel.find_child("About",true,false).size.x>300)
				var figure: Control = g.panel.find_child("Portrait",true,false)
				assert(figure.size.y>Glass.room(g).size.y*.9)
				if not reading:
					# What one touches is as large as a finger.
					for b in g.panel.find_children("Class_*","Button",true,false):
						assert(b.side*unit>=44.,"%s %.0f"%[b.name,b.side*unit])
		for role in Roster.Calls.ROLES:
			Roster.draft = {"name":"Prova","origin":1,"vocation":"mago","step":1,"shelf":role}
			Roster.forge(g)
			await process_frame
			await process_frame
			inside("role "+role)
			assert(g.panel.find_child("Words",true,false).size.y>28.,role)
		for step in [0,2,4]:
			for origin in Roster.Path.ORIGINS.size():
				Roster.draft = {"name":"Wwwwwwwwwwwwwwww","origin":origin,"vocation":"cartografo","step":step}
				Roster.forge(g)
				await process_frame
				await process_frame
				inside("step %d"%step)
				assert(least()*unit>=READ)
		# The second step, on every shelf, for who has a beard and who has not.
		for sex in 2:
			Roster.draft = {"name":"Prova","origin":2,"vocation":"ranger","visage":[sex],"step":3}
			Roster.forge(g)
			assert(g.panel.find_child("Shelf6",true,false).disabled==(sex==1))
			for i in 7-sex:
				g.panel.find_child("Shelf%d"%i,true,false).pressed.emit()
				await process_frame
				await process_frame
				inside("looks %d"%i)
				assert(least()*unit>=READ)
		# Ten characters, with a message, and the page that asks before deleting.
		for seat in Heroes.SEATS:
			Heroes.create(seat,"Wwwwwwwwwwwwwwww",4,0,"architetto")
		Roster.picked = 9
		Roster.open(g,"Questo file non è un personaggio di Echoes of the Veil, oppure è rovinato.")
		await process_frame
		await process_frame
		inside("characters")
		assert(g.panel.find_children("Seat*","Button",true,false).size()==10)
		assert(least()*unit>=READ)
		Roster.farewell(g,9)
		await process_frame
		await process_frame
		inside("deleting")
		for seat in Heroes.SEATS:
			Heroes.erase(seat)
		g.choosing = false
		g.path.renown = 38
		g.path.choose("tessitore")
		for i in 9:
			g.loot.owned[i*3] = 1+i%2
		for page in [[10,0],[10,1],[10,2],[11,0],[11,1],[0,0],[0,1],[0,2],[3,0],[3,1],[3,2],[6,0],[6,1],[6,2],[7,0]]:
			var tab: int = page[0]
			if tab in g.CharacterSheet.Calls.leaf:
				g.CharacterSheet.Calls.leaf[tab] = page[1]
			g.CharacterSheet.open(g,tab)
			await process_frame
			await process_frame
			inside("page %d"%tab)
			assert((g.panel.find_child("Halves",true,false)!=null)==(tab in g.CharacterSheet.Calls.leaf))
			if tab in g.CharacterSheet.Calls.leaf:
				assert(g.panel.find_child("Card",true,false).size.x>300)
				assert(least()*unit>=READ,"page %s: letters of %.1f"%[page,least()*unit])
			if tab in [0,3,6]:
				for b in g.panel.find_children("*","Button",true,false):
					for start in ["Node","Train","Find","Ring","DropSlot","Pick","Act","Leaf"]:
						if b.name.begins_with(start):
							var tall: float = b.side if "side" in b else b.size.y
							assert(tall*unit>=(33. if start in ["Leaf","Act","Pick"] else 36.),"page %s: %s of %.2f"%[page,b.name,tall*unit])
			if tab==0 and page[1]<2:
				assert(g.panel.find_child("Portrait",true,false))
		await bag()
		# The same glass on a computer: hero and bag stay on one page.
		g.skin.touch = false
		g.CharacterSheet.open(g,0)
		await process_frame
		await process_frame
		assert(not g.panel.find_child("Halves",true,false))
		assert(g.panel.find_child("Portrait",true,false) and g.panel.find_child("Stash",true,false))
		g.skin.touch = true
	# The bar of the browser goes away: the page is drawn again by itself.
	Roster.forge(g)
	var before = g.panel
	await glass(Vector2i(1480,648),[0,0,0,448])
	assert(g.panel!=before and g.panel.find_child("Next",true,false))
	inside("after a turn")
	g.close()
	assert(Glass.Emblem.big==1.)
	# A common screen asks one question a page too, in lighter letters.
	await glass(Vector2i(1152,648),[0,0,0,1080])
	assert(not Glass.wide(g) and Glass.letters(g)==1.)
	Roster.draft.step = 1
	Roster.forge(g)
	await process_frame
	await process_frame
	inside("desk")
	assert(g.panel.find_child("ClassName",true,false).get_theme_font_size("font_size")==roundi(25*1.25))
	Glass.trial = PackedFloat64Array()
	print("PASS glass")
	quit()
