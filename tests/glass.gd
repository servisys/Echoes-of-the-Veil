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

func run():
	Heroes.folder = "user://glass-heroes-%s"%Time.get_ticks_usec()
	g = preload("res://world.tscn").instantiate()
	g.file = "user://glass-%s.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	await process_frame
	g.set_physics_process(false)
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
		for step in [0,3]:
			for origin in 5:
				Roster.draft = {"name":"Wwwwwwwwwwwwwwww","origin":origin,"vocation":"cartografo","step":step}
				Roster.forge(g)
				await process_frame
				await process_frame
				inside("step %d"%step)
				assert(least()*unit>=READ)
		# The second step, on every shelf, for who has a beard and who has not.
		for sex in 2:
			Roster.draft = {"name":"Prova","origin":2,"vocation":"ladro","visage":[sex],"step":2}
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
		for page in [[10,0],[10,1],[10,2],[11,0],[11,1],[0,0],[7,0]]:
			var tab: int = page[0]
			if tab>9:
				g.CharacterSheet.Calls.leaf[tab] = page[1]
			g.CharacterSheet.open(g,tab)
			await process_frame
			await process_frame
			inside("page %d"%tab)
			assert((g.panel.find_child("Halves",true,false)!=null)==(tab in [10,11]))
			if tab in [10,11]:
				assert(g.panel.find_child("Card",true,false).size.x>300)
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
