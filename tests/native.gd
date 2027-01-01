extends SceneTree

# The installed game: age asked once, Back one step at a time, the way out, the
# free part of a phone's glass. A browser and the sources see none of it.
const Native = preload("res://native.gd")
const Glass = preload("res://glass.gd")
const Roster = preload("res://roster.gd")
const Heroes = Roster.Heroes

func _initialize():
	run.call_deferred()

func world(file:=""):
	var g = preload("res://world.tscn").instantiate()
	g.file = file
	root.add_child(g)
	await process_frame
	return g

# A newer version is out: only words, beside the characters, and one still plays.
func flight(g):
	var Flight = g.Renew.Flight
	Heroes.trial = "0.1.364.1230"
	var page := func(version): return JSON.stringify({"pagina":"0","app":{"android":{"versione":version}}})
	assert(Flight.newest(page.call("0.1.365.85"))=="0.1.365.85" and Flight.newest(page.call("0.1.1000.2"))=="0.1.1000.2")
	for odd in [page.call("0.1.364.1230"),page.call("0.1.364.9"),page.call("9.9 <b>"),page.call(7),"","[]","<html>",'{"app":{"android":3}}']:
		assert(Flight.newest(odd)=="",odd)
	var server := TCPServer.new()
	assert(server.listen(0,"127.0.0.1")==OK)
	g.Account.site = "http://127.0.0.1:%d"%server.get_local_port()
	g.choosing = true
	g.Renew.begin(g)
	assert(g.Renew.one==null and not g.Renew.due() and Flight.due()=="")
	while not server.is_connection_available():
		await process_frame
	var line := server.take_connection()
	while line.get_available_bytes()==0:
		await process_frame
		line.poll()
	assert(line.get_utf8_string(line.get_available_bytes()).begins_with("GET /versione.json "))
	var body: String = page.call("0.1.365.85")
	line.put_data(("HTTP/1.1 200 OK\r\nContent-Length: %d\r\nConnection: close\r\n\r\n%s"%[body.length(),body]).to_utf8_buffer())
	g.Account.site = ""
	while Flight.due()=="":
		await process_frame
	await process_frame
	Roster.select(g,0)
	await process_frame
	assert(g.panel.find_child("Update",true,false) and g.panel.find_child("Play",true,false))
	assert(g.panel.get_global_rect().grow(1).encloses(g.panel.find_child("Flight",true,false).get_global_rect()))
	# An answer that fails takes nothing away.
	Flight.one.came(HTTPRequest.RESULT_CANT_CONNECT,0,[],PackedByteArray())
	assert(Flight.due()=="0.1.365.85")
	Flight.one.came(HTTPRequest.RESULT_SUCCESS,200,[],page.call("0.1.364.1230").to_utf8_buffer())
	await process_frame
	assert(Flight.due()=="" and not g.panel.find_child("Flight",true,false))
	Flight.one.free()
	Flight.one = null
	server.stop()
	Heroes.trial = ""

func run():
	Heroes.folder = "user://native-%d"%Time.get_ticks_usec()
	Heroes.ancient = Heroes.folder+"/none.cfg"
	var known := FileAccess.file_exists(Native.ADULT)
	DirAccess.remove_absolute(Native.ADULT)
	var file := "user://native-%d.cfg"%Time.get_ticks_usec()
	# From the sources nothing changes.
	assert(not Native.on() and not Native.phone() and not Native.desk())
	var g = await world(file)
	assert(not g.has_node("Native") and not paused and Glass.page()==null)
	g.CharacterSheet.open(g,7)
	assert(not g.panel.find_child("Leave",true,false) and not g.panel.find_child("Full",true,false))
	g.free()
	# A phone: the notice stops the world until it is answered, once.
	Native.trial = "android"
	g = await world(file)
	assert(paused and g.has_node("Native/Gate"))
	g.find_child("Yes",true,false).pressed.emit()
	await process_frame
	assert(not paused and not g.has_node("Native/Gate"))
	assert(g.quality.steps==g.quality.STEPS and g.quality.step>=0)
	# Back opens the options, then closes them.
	var n = g.get_node("Native")
	n.back()
	assert(g.panel and g.panel.find_child("Leave",true,false) and not g.panel.find_child("Full",true,false))
	n.back()
	assert(not g.panel)
	g.free()
	# Back among the characters: from a page to the list, from the list to the game.
	Heroes.greeted = true
	g = await world()
	assert(not paused)
	var data = g.snapshot()
	assert(Heroes.write(Heroes.path(0),data))
	Heroes.current = 0
	g.file = Heroes.path(0)
	Roster.open(g)
	await process_frame
	assert(not g.panel.find_child("Leave",true,false))
	Roster.farewell(g,0)
	await process_frame
	n = g.get_node("Native")
	n.back()
	await process_frame
	assert(g.choosing and g.panel.find_child("Seats",true,false))
	n.back()
	assert(not g.choosing and not g.panel)
	g.free()
	# iPhone and iPad: no button closes the app, no file window, no installer.
	Native.trial = "ios"
	assert(Native.phone() and Native.apple() and not Native.desk())
	g = await world(file)
	g.CharacterSheet.open(g,7)
	assert(g.panel.find_child("WaysOut",true,false) and not g.panel.find_child("Leave",true,false))
	Roster.open(g)
	await process_frame
	Roster.select(g,0)
	await process_frame
	assert(g.panel.find_child("Look",true,false) and not g.panel.find_child("Export",true,false))
	Roster.select(g,1)
	await process_frame
	assert(g.panel.find_child("Create",true,false) and not g.panel.find_child("Import",true,false))
	Heroes.erase(0)
	Roster.create(g)
	await process_frame
	assert(g.panel.find_child("Next",true,false) and not g.panel.find_child("Import",true,false).visible)
	var old: String = g.Account.site
	assert(Heroes.write(Heroes.path(0),data))
	await flight(g)
	g.Account.site = old
	g.free()
	# Windows: the whole screen can be left and is remembered.
	var held := FileAccess.get_file_as_string(Native.FILE) if FileAccess.file_exists(Native.FILE) else ""
	DirAccess.remove_absolute(Native.FILE)
	Native.trial = "windows"
	g = await world(file)
	# The automatic choice never goes below 1080 lines there either.
	assert(g.quality.steps[g.quality.last][0]==1080.)
	assert(g.quality.steps==g.quality.DESK and Glass.page()==Native.screen and Native.screen.on())
	g.CharacterSheet.open(g,7)
	assert(g.panel.find_child("Leave",true,false) and g.panel.find_child("Full",true,false))
	await process_frame
	await process_frame
	var way := g.panel.find_child("Leave",true,false) as Button
	assert(way.text.strip_edges()=="Chiudi il gioco" and way.is_visible_in_tree())
	assert(g.panel.get_global_rect().grow(1).encloses(g.panel.find_child("Card",true,false).get_global_rect()))
	Native.screen.turn()
	var again := Native.Screen.new()
	again.begin()
	assert(not Native.screen.on() and not again.on())
	Roster.open(g)
	await process_frame
	assert(g.panel.find_child("Leave",true,false))
	assert(Glass.ask()==PackedFloat64Array([0.,0.,0.,0.]))
	g.free()
	# A Pixel 8 Pro lying down: the camera hole on the left, 489 points an inch.
	var m := Glass.measure(Vector2i(2992,1344),Rect2i(132,0,2860,1344),489)
	assert(absf(m[0]-43.2)<.1 and m[1]==0. and m[2]==0. and absf(m[3]-439.8)<.1)
	m = Glass.measure(Vector2i(2400,1080),Rect2i(),420)
	assert(m[0]==0. and m[1]==0. and m[2]==0.)
	DirAccess.remove_absolute(Native.FILE)
	if held:
		FileAccess.open(Native.FILE,FileAccess.WRITE).store_string(held)
	if not known:
		DirAccess.remove_absolute(Native.ADULT)
	DirAccess.remove_absolute(file)
	Native.trial = ""
	Native.screen = null
	await create_timer(.2).timeout
	print("PASS native")
	quit()
