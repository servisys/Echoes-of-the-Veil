extends SceneTree

# Characters on this device: the old save becomes the first one, each keeps a
# world of its own, and a file from outside is believed only when it is sound.
const Heroes = preload("res://heroes.gd")
const Roster = preload("res://roster.gd")
# Stands for the page around the game, which only a browser has.
class Service:
	func who() -> String:
		return ""

var folder := "user://heroes-%d"%Time.get_ticks_usec()

func _initialize():
	run.call_deferred()

func settle():
	for i in 4:
		await process_frame

func press(id: String):
	var b = current_scene.panel.find_child(id,true,false)
	assert(b and not b.disabled,id)
	b.pressed.emit()

func reload(id: String):
	press(id)
	await scene_changed
	await settle()

func answer(value: String):
	await settle()
	var box = current_scene.hud.find_child("Ask",true,false)
	assert(box.get_node("Field"))
	box.get_node("Field").text = value
	box.confirmed.emit()
	box.hide()
	await settle()

func inside():
	await settle()
	var g = current_scene
	var frame: Rect2 = root.get_visible_rect()
	for b in g.panel.find_children("*","Control",true,false):
		if b is Button or b is Label:
			# Words that a finger scrolls count as the window they scroll in.
			var up: Node = b.get_parent()
			while up!=g.panel and not up is ScrollContainer:
				up = up.get_parent()
			b = up if up is ScrollContainer else b
			assert(frame.encloses(b.get_global_rect()),"%s %s"%[b.name,b.get_global_rect()])

func same(a: ConfigFile,b: ConfigFile):
	for section in a.get_sections():
		for key in a.get_section_keys(section):
			if section!="who":
				assert(var_to_str(a.get_value(section,key))==var_to_str(b.get_value(section,key)),section+"/"+key)

func run():
	Heroes.folder = folder
	Heroes.ancient = folder+"-old.cfg"
	# The save made before: an advanced journey in the old format.
	var g = preload("res://world.tscn").instantiate()
	g.file = Heroes.ancient
	root.add_child(g)
	g.set_physics_process(false)
	g.land.road.rehearse(g,"finale")
	g.path.job = 3
	g.path.origin = 2
	g.satchel.coins = 77
	assert(g.save())
	assert(g.save())
	g.free()
	var before := FileAccess.get_file_as_bytes(Heroes.ancient)
	var old := Heroes.read(Heroes.ancient)

	assert(change_scene_to_file("res://world.tscn")==OK)
	await scene_changed
	await settle()
	g = current_scene
	assert(g.choosing and g.panel.name=="Roster" and Heroes.current==0 and Heroes.seats()==[0])
	assert(FileAccess.get_file_as_bytes(Heroes.ancient)==before)
	var first := Heroes.read(Heroes.path(0))
	same(old,first)
	assert(Heroes.called(first)==Heroes.NAMELESS)
	assert(g.path.job==3 and g.path.origin==2 and g.satchel.coins>=77)
	assert(Heroes.where(first)=="Corte della Cittadella")
	await inside()
	# Keys and the world wait until a character is chosen.
	g.action(KEY_ESCAPE)
	assert(g.panel and not g.is_physics_processing())
	press("Rename")
	await answer("  Oda <b>\n della   Torre infinita")
	g = current_scene
	assert(Heroes.tidy(" Oda  <b>della Torre infinita")=="Oda bdella Torre" and Heroes.tidy("<>")==Heroes.NAMELESS)
	assert(g.who=="Oda b della" and Heroes.called(Heroes.read(Heroes.path(0)))==g.who)
	press("Rename")
	await answer("Oda")
	press("Play")
	assert(not g.choosing and not g.panel and g.is_physics_processing())
	g.set_physics_process(false)
	var coins: int = g.satchel.coins

	# A second one begins from nothing and leaves the first alone.
	# Esc leads to the ways out, which say in words where they go. Leaving saves.
	assert(g.buttons[KEY_ESCAPE].visible and "Menu" in g.buttons[KEY_ESCAPE].text)
	g.action(KEY_ESCAPE)
	assert(g.panel.find_child("Heroes",true,false).text.strip_edges()=="Torna ai personaggi" and not g.panel.find_child("SignOut",true,false))
	await inside()
	g.satchel.coins += 5
	coins += 5
	press("Heroes")
	assert(g.choosing and Heroes.read(Heroes.path(0)).get_value("satchel","coins",0)==coins)
	var kept := FileAccess.get_file_as_bytes(Heroes.path(0))
	press("Seat1")
	press("Create")
	await inside()
	press("Origin4")
	press("Next")
	await inside()
	press("Shelf_morte")
	press("Class_negromante")
	press("Read")
	await inside()
	press("Close")
	press("Next")
	await inside()
	press("Less4")
	press("More1")
	assert(current_scene.panel.find_child("Suggested",true,false).disabled==false)
	press("Next")
	await inside()
	press("Next")
	await inside()
	press("Name")
	await answer("Vesna")
	assert(current_scene.panel.find_child("Name",true,false).text=="Vesna")
	# Any step can be opened again and nothing chosen is lost.
	press("Step0")
	assert(current_scene.panel.find_child("Origin4",true,false).on)
	press("Step4")
	await inside()
	await reload("Begin")
	g = current_scene
	g.set_physics_process(false)
	assert(not g.choosing and Heroes.current==1 and g.who=="Vesna")
	assert(g.path.scores.size()==6 and g.path.scores!=g.path.Dice.suggested("negromante"))
	assert(g.path.job==5 and g.path.origin==4 and g.stage==0 and g.satchel.coins==24 and g.onset.step==1 and g.hero.position.distance_to(g.land.terra.on(236,79))<.1)
	assert(FileAccess.get_file_as_bytes(Heroes.path(0))==kept)
	var plain = preload("res://world.tscn").instantiate()
	plain.file = folder+"-plain.cfg"
	# The Morvani begin in the graveyard, see tests/esordio.gd.
	var bare := ConfigFile.new()
	plain.onset.prepare(bare,4)
	bare.save(plain.file)
	root.add_child(plain)
	plain.path.job = 5
	plain.path.origin = 4
	plain.path.choose("negromante")
	plain.path.scores = g.path.scores.duplicate()
	same(plain.snapshot(),g.snapshot())
	plain.free()
	g.satchel.coins = 31
	assert(g.save())

	# Back to the first: nothing has mixed.
	Roster.leave(g)
	press("Seat0")
	await reload("Play")
	g = current_scene
	g.set_physics_process(false)
	assert(g.who=="Oda" and g.satchel.coins==coins and g.path.job==3)
	assert(Heroes.read(Heroes.path(1)).get_value("satchel","coins")==31)

	# To another device and back.
	var text := Heroes.encode(Heroes.read(Heroes.path(0)))
	assert(text.length()<20000)
	same(Heroes.read(Heroes.path(0)),Heroes.decode(text))
	Roster.leave(g)
	assert(Roster.receive(g,text) and Heroes.seats()==[0,1,2] and Roster.picked==2)
	same(Heroes.read(Heroes.path(0)),Heroes.read(Heroes.path(2)))

	# Files that must be refused, whole.
	var good: Dictionary = JSON.parse_string(text)
	var spoil := func(section: String,key: String,value) -> String:
		var bad := good.duplicate(true)
		bad.data[section][key] = value
		return JSON.stringify(bad)
	var many := {"type":"Dictionary","args":["s:a",true]}
	for i in 12:
		many = {"type":"Dictionary","args":["s:a",many]}
	# A journey left on the shore of the sea without water travels too.
	var shore := good.duplicate(true)
	shore.data["hero"]["position"] = {"type":"Vector3","args":[-9.5,0.,-1757.]}
	shore.data["mare"] = {"step":"i:2","lit":"i:7","tracked":true,"greeted":true}
	var salted := Heroes.inspect(JSON.stringify(shore),g.snapshot())
	assert(salted and Heroes.where(salted)=="Mare senza acqua" and salted.get_value("mare","lit")==7)
	for bad in ["","{","[]","[a]\nk=1",text.left(900),text.replace(Heroes.KIND,"altro"),text.replace("\"version\":1","\"version\":9"),
		"x".repeat(Heroes.LIMIT+1),
		spoil.call("path","job",{"type":"Object","class":"GDScript","props":["source_code","s:x"]}),
		spoil.call("path","job",{"type":"GDScript","args":[]}),
		spoil.call("path","job","s:due"),spoil.call("path","job",2),spoil.call("path","job","i:99999999999999999999"),
		spoil.call("hero","position",{"type":"Vector3","args":[1e9,0,0]}),
		spoil.call("hero","position",{"type":"Vector3","args":["nan",0,0]}),
		spoil.call("form","left","f:nan"),spoil.call("form","left","f:inf"),
		spoil.call("battle","remaining",many)]:
		assert(not Roster.receive(g,bad),bad.left(80))
		assert(Heroes.seats()==[0,1,2])
	# Unknown entries and foes are dropped, numbers out of range are contained.
	var odd := good.duplicate(true)
	odd.data["ferry"]["fate"] = "i:999"
	odd.data["path"]["job"] = "i:-7"
	odd.data["calling"]["vocation"] = "s:imperatore"
	odd.data["calling"]["rise"] = "s:cronofranto"
	odd.data["battle"]["remaining"] = {"type":"Dictionary","args":["i:77","i:5","i:-5","i:40"]}
	odd.data["altro"] = {"cosa":"i:1"}
	odd.data["who"]["name"] = "s:[url]<script>"
	assert(Roster.receive(g,JSON.stringify(odd)))
	var tamed := Heroes.read(Heroes.path(3))
	assert(not tamed.has_section("altro") and tamed.get_value("battle","remaining")=={-5:40} and Heroes.called(tamed)=="urlscript")
	await inside()
	await reload("Play")
	g = current_scene
	g.set_physics_process(false)
	assert(g.fate==2 and g.path.job==0 and g.path.vocation=="guerriero" and g.path.rise=="")

	# Deleting asks first, and the deleted one cannot come back.
	Roster.leave(g)
	var others := range(3).map(func(i): return FileAccess.get_file_as_bytes(Heroes.path(i)))
	press("Erase")
	await inside()
	assert(Heroes.exists(3))
	press("EraseNo")
	assert(Heroes.exists(3) and Roster.picked==3)
	press("Erase")
	press("EraseYes")
	await inside()
	assert(not Heroes.exists(3) and Heroes.current==-1 and g.panel.find_child("Notice",true,false))
	assert(not g.panel.find_child("BackToGame",true,false))
	assert(g.save() and not Heroes.exists(3))
	assert(others==range(3).map(func(i): return FileAccess.get_file_as_bytes(Heroes.path(i))))
	# A damaged file is shown, never replaced.
	var f := FileAccess.open(Heroes.path(3),FileAccess.WRITE)
	f.store_string("rotto")
	f.close()
	press("Seat3")
	await inside()
	assert(not current_scene.panel.find_child("Play",true,false) and Heroes.vacant()==4)
	# It can be deleted too, and its place is free again.
	press("Erase")
	await inside()
	press("EraseYes")
	assert(Heroes.vacant()==3)
	for seat in range(3,10):
		assert(Heroes.create(seat,"Wwwwwwwwwwwwwwww",0,0))
	assert(Heroes.SEATS==10 and Heroes.vacant()==-1 and not Heroes.create(4,"Altro",0,0) and not Roster.receive(g,text))
	await inside()
	press("Seat9")
	await inside()
	assert(Roster.picked==9 and g.panel.find_child("Play",true,false))
	for seat in Heroes.SEATS:
		Heroes.erase(seat)
	# With nobody left the old save does not return by itself.
	assert(Heroes.begin()=="" and Heroes.seats().is_empty())
	Roster.picked = -1
	Roster.open(g)
	assert(g.panel.find_child("Next",true,false) and g.panel.find_child("Import",true,false))
	assert(not g.panel.find_child("Account",true,false))
	await inside()
	# With accounts, both first pages lead to them and still fit.
	Roster.Cloud.service = Service.new()
	Roster.open(g)
	assert(g.panel.find_child("Account",true,false).text=="Accedi")
	await inside()
	assert(Heroes.create(0,"Oda",0,0))
	Heroes.current = 0
	g.file = Heroes.path(0)
	Roster.open(g)
	assert(g.panel.find_child("Account",true,false) and g.panel.find_child("BackToGame",true,false))
	await inside()
	Heroes.erase(0)
	Roster.Cloud.service = null
	g.close()
	for left in ["/adopted","/touched","","-old.cfg"]:
		DirAccess.remove_absolute(folder+left)
	g.queue_free()
	await create_timer(.8).timeout
	print("PASS heroes")
	quit()
