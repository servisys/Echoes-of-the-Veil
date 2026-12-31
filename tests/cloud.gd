extends SceneTree

# The characters of an account, against the true service: tests/cloud.mjs
# starts it and this. "Elsewhere" is another device of the same player.
const Heroes = preload("res://heroes.gd")
const Roster = preload("res://roster.gd")
const Cloud = preload("res://cloud.gd")
const Native = preload("res://native.gd")
class Service:
	var player := OS.get_environment("VEIL_PLAYER")
	var late := false
	var left = null
	func who() -> String:
		return player
	func unsaved(yes):
		late = yes
	func leave(why):
		left = why

var api := OS.get_environment("VEIL_API")
var page := Service.new()

func _initialize():
	run.call_deferred()

func settle():
	for i in 4:
		await process_frame

func press(id: String):
	var b = current_scene.panel.find_child(id,true,false)
	assert(b and not b.disabled,id)
	b.pressed.emit()

func seen(id: String):
	return current_scene.panel.find_child(id,true,false) if current_scene.panel else null

# One exchange with the account, whatever the clock says.
func exchange():
	while Cloud.one.busy:
		await Cloud.one.settled
	Cloud.one.go()
	await Cloud.one.settled
	await settle()

func call_(where: String,cookie: String,body) -> Dictionary:
	var ask := HTTPRequest.new()
	root.add_child(ask)
	ask.request(where,["Content-Type: application/json","X-Veil: 1","Origin: "+OS.get_environment("VEIL_SITE"),"Cookie: "+cookie],HTTPClient.METHOD_POST,JSON.stringify(body))
	var reply: Array = await ask.request_completed
	ask.queue_free()
	assert(reply[1]==200,str(reply[1])+reply[3].get_string_from_utf8())
	return JSON.parse_string(reply[3].get_string_from_utf8())

func elsewhere(more:={}) -> Dictionary:
	var body := {"push":[],"hold":[],"drop":[],"aside":[]}
	body.merge(more,true)
	return await call_(api+"sync",OS.get_environment("VEIL_COOKIE_B"),body)

func network(on: bool):
	await call_(api.replace("/api/","/network"),"",{"on":on})

func inside():
	await settle()
	var glass: Rect2 = root.get_visible_rect()
	for b in current_scene.panel.find_children("*","Control",true,false):
		if (b is Button or b is Label) and not b.find_parent("Seats"):
			assert(glass.encloses(b.get_global_rect()),"%s %s"%[b.name,b.get_global_rect()])

# Plays a little: something that a save keeps.
func play(coins: int):
	current_scene.satchel.coins = coins
	assert(current_scene.save())

func coins(data: String) -> int:
	return Heroes.decode(data).get_value("satchel","coins",-1)

func encoded(data: ConfigFile,version: String,coins_: int) -> String:
	var mine := Heroes.trial
	Heroes.trial = version
	data.set_value("satchel","coins",coins_)
	data.set_value("who","seen",Time.get_unix_time_from_system()+coins_)
	var text := Heroes.encode(data)
	Heroes.trial = mine
	return text

# An iPhone whose game is older than the account: what a newer game wrote is
# shown and never written, whatever one does. The rest is played as always.
func left_behind(farther: ConfigFile):
	Native.trial = "ios"
	Heroes.trial = "0.1.364.900"
	var ids := {}
	for seat in [1,2,3]:
		ids[seat] = Cloud.ledger().seats[str(seat)]
	var newest := encoded(farther,"0.1.364.1000",800)
	assert((await elsewhere({"push":[{"id":ids[1].id,"base":ids[1].base,"data":newest,"note":""},{"id":ids[3].id,"base":ids[3].base,"data":encoded(farther,"0.1.364.900",300),"note":""}]})).kept.size()==2)
	await exchange()
	assert(Cloud.text(1)==newest and Heroes.ahead(Heroes.path(1)) and not Heroes.ahead(Heroes.path(3)))
	Roster.picked = 1
	Roster.open(current_scene)
	assert(seen("Behind") and seen("Renew"))
	for id in ["Play","Rename","Erase"]:
		assert(not seen(id),id)
	await inside()
	Roster.play(current_scene,1)
	await settle()
	assert(Heroes.current!=1 and seen("Behind"))
	assert(not Heroes.write(Heroes.path(1),farther) and not Heroes.rename(1,"Altra"))
	# The last one played, but the world must not be built from it.
	Heroes.current = 1
	assert(Heroes.begin()!=Heroes.path(1))
	Heroes.current = -1
	# Played here without a network, and by a newer game elsewhere.
	assert(Heroes.write(Heroes.path(2),Heroes.decode(encoded(farther,"0.1.364.900",5))))
	var other := encoded(farther,"0.1.364.1000",900)
	assert((await elsewhere({"push":[{"id":ids[2].id,"base":ids[2].base,"data":other,"note":""}]})).kept.size()==1)
	await exchange()
	Roster.picked = 2
	Roster.open(current_scene)
	assert(Cloud.clash(2) and seen("Behind") and not seen("Mine") and not seen("Theirs"))
	await exchange()
	var there: Array = (await elsewhere()).fresh.map(func(h): return h.data)
	assert(newest in there and other in there and coins(Cloud.text(2))==5)
	Roster.picked = 3
	Roster.open(current_scene)
	assert(seen("Play") and not seen("Behind"))
	# Updated: everything opens again.
	Heroes.trial = "0.1.364.1000"
	Roster.picked = 1
	Roster.open(current_scene)
	assert(seen("Play"))
	Roster.picked = 2
	Roster.open(current_scene)
	press("Theirs")
	await Cloud.one.settled
	await exchange()
	assert(coins(Cloud.text(2))==900 and Cloud.clash(2)==null)
	# A page that went back to an older version opens every character.
	Heroes.trial = "0.1.300.1"
	for system in ["","windows","android"]:
		Native.trial = system
		assert(not Heroes.ahead(Heroes.path(1)))
	Native.trial = ""
	Heroes.trial = ""

func run():
	Heroes.ancient = "user://nobody.cfg"
	Cloud.service = page
	Cloud.address = api
	Cloud.headers = PackedStringArray(["Origin: "+OS.get_environment("VEIL_SITE"),"Cookie: "+OS.get_environment("VEIL_COOKIE_A")])
	# A new device without a network: it says so, and does not pretend to be empty.
	await network(false)
	change_scene_to_file("res://world.tscn")
	await scene_changed
	await settle()
	assert(Heroes.folder=="user://players/"+page.player)
	assert(seen("Waiting"))
	await exchange()
	assert(Cloud.one.state=="away" and seen("Retry") and seen("Create"))
	await inside()
	await network(true)
	await exchange()
	assert(Cloud.one.state=="well" and seen("Next"))

	# A new character reaches the account, and so does what it does.
	assert(Heroes.create(0,"Oda",0,0))
	assert(page.late)
	await exchange()
	assert(not page.late and Cloud.one.clock.time_left>Cloud.LOOK-5. and not Cloud.one.clock.is_stopped())
	var there := await elsewhere()
	assert(there.fresh.size()==1 and Heroes.called(Heroes.decode(there.fresh[0].data))=="Oda")
	Roster.picked = 0
	Roster.open(current_scene)
	assert(seen("Account").text=="Account")
	await inside()
	press("Play")
	await scene_changed
	await settle()
	assert(Cloud.one.g==current_scene and not current_scene.choosing)
	assert(Cloud.one.played(0))
	# While a browser prepares the game the list has still to come.
	Heroes.greeted = false
	assert(not Cloud.one.played(0))
	Heroes.greeted = true
	# The errands of the far lands travel with the rest.
	for land in [current_scene.land.nevi,current_scene.land.palude]:
		land.step = 1
		land.tasks[0] = 1
		land.lit = 1
		land.opened = 1
		land.spoken = true
	current_scene.viva.flags = ["provato"]
	play(41)
	await exchange()
	there = await elsewhere()
	assert(coins(there.fresh[0].data)==41 and there.fresh[0].version==2)
	var copy := Heroes.decode(there.fresh[0].data)
	# So does the life of Valbruma, whole.
	var here: ConfigFile = Heroes.read(Heroes.path(0))
	assert(copy.get_section_keys("viva")==here.get_section_keys("viva") and "provato" in copy.get_value("viva","flags"))
	for key in here.get_section_keys("viva"):
		assert(copy.get_value("viva",key)==here.get_value("viva",key),key)
	for land in [current_scene.land.nevi,current_scene.land.palude]:
		var twin = land.get_script().new()
		twin.restore(copy)
		for key in land.KEPT:
			assert(twin.get(key)==land.get(key) and copy.get_value(land.id,key)==land.get(key),key)

	# The network falls: one plays on, and at its return nothing is missing.
	await network(false)
	play(55)
	await exchange()
	assert(Cloud.one.state=="away" and page.late and not Cloud.one.clock.is_stopped())
	play(60)
	Roster.leave(current_scene)
	assert("rete" in seen("Weather").text)
	await inside()
	press("BackToGame")
	await network(true)
	await exchange()
	assert(Cloud.one.state=="well" and not page.late)
	there = await elsewhere()
	assert(coins(there.fresh[0].data)==60)

	# Played elsewhere while this one is in play: nothing is overwritten.
	var line: Dictionary = there.fresh[0]
	var farther := Heroes.decode(line.data)
	farther.set_value("satchel","coins",500)
	assert((await elsewhere({"push":[{"id":line.id,"base":line.version,"data":Heroes.encode(farther),"note":"Livello 9"}]})).kept.size()==1)
	await exchange()
	assert(current_scene.satchel.coins==60 and Cloud.clash(0)==null)
	play(61)
	await exchange()
	assert(Cloud.clash(0) and page.late)
	Roster.leave(current_scene)
	assert(seen("Mine") and seen("Theirs") and not seen("Play"))
	await inside()
	press("Mine")
	await Cloud.one.settled
	await exchange()
	assert(Cloud.clash(0)==null and not page.late)
	there = await elsewhere()
	line = there.fresh[0]
	assert(coins(line.data)==61)
	# Now the other one wins, and the world is built again from it.
	assert((await elsewhere({"push":[{"id":line.id,"base":line.version,"data":Heroes.encode(farther),"note":"Livello 9"}]})).kept.size()==1)
	press("BackToGame")
	play(62)
	await exchange()
	Roster.leave(current_scene)
	press("Theirs")
	await Cloud.one.settled
	await exchange()
	assert(Heroes.current==-1 and not page.late and Cloud.clash(0)==null)
	press("Play")
	await scene_changed
	await settle()
	assert(current_scene.satchel.coins==500)
	var me := await call_(api+"me",OS.get_environment("VEIL_COOKIE_B"),{})
	assert(me.shelf.size()==2)

	# On the list, what is new elsewhere simply arrives.
	Roster.leave(current_scene)
	await exchange()
	there = await elsewhere()
	line = there.fresh[0]
	farther.set_value("satchel","coins",700)
	farther.set_value("who","name","Oda Vera")
	await elsewhere({"push":[{"id":line.id,"base":line.version,"data":Heroes.encode(farther),"note":""},{"id":"a".repeat(32),"base":0,"data":Heroes.encode(farther),"note":""}]})
	await exchange()
	assert(Heroes.seats()==[0,1] and Heroes.called(Heroes.read(Heroes.path(0)))=="Oda Vera")
	assert(Heroes.current==-1 and not seen("BackToGame"))

	# Deletions travel both ways. A file that broke here comes back whole.
	Heroes.erase(1)
	await exchange()
	assert((await elsewhere()).fresh.size()==1)
	var f := FileAccess.open(Heroes.path(0),FileAccess.WRITE)
	f.store_string("{")
	f.close()
	await exchange()
	assert(Heroes.read(Heroes.path(0))!=null)
	line = (await elsewhere()).fresh[0]
	await elsewhere({"drop":[{"id":line.id,"base":line.version}]})
	await exchange()
	assert(Heroes.seats().is_empty())

	# Ten elsewhere and one made here without a network: it goes on the shelf.
	assert(Heroes.create(0,"Undici",0,0))
	var ten := []
	for i in 10:
		ten.append({"id":str(i).repeat(32),"base":0,"data":Heroes.encode(farther),"note":""})
	await elsewhere({"push":ten})
	await exchange()
	await exchange()
	Roster.open(current_scene)
	assert(Heroes.seats().size()==10 and seen("Notice") and "Undici" in seen("Notice").text)
	assert((await call_(api+"me",OS.get_environment("VEIL_COOKIE_B"),{})).shelf.any(func(s): return s.nome=="Undici"))

	await left_behind(farther)

	# The session ends while one plays: one plays on, nothing goes away.
	Heroes.erase(5)
	await exchange()
	Roster.picked = 0
	Roster.open(current_scene)
	press("Play")
	await scene_changed
	await settle()
	Cloud.headers[1] = "Cookie: __Host-veil=x"
	play(900)
	await exchange()
	assert(Cloud.one.state=="out" and page.late and page.left==null)
	play(901)
	Roster.leave(current_scene)
	assert("scaduto" in seen("Weather").text)
	assert(not seen("SignOut"))
	press("Account")
	await settle()
	assert(page.left=="")
	# The next visit starts at the entrance, and finds everything on return.
	Cloud.one.free()
	Cloud.one = null
	page.left = null
	Heroes.greeted = false
	current_scene.file = ""
	reload_current_scene()
	await scene_changed
	await settle()
	while Cloud.one.busy:
		await Cloud.one.settled
	assert(page.left=="scaduto")
	Cloud.headers[1] = "Cookie: "+OS.get_environment("VEIL_COOKIE_A")
	await exchange()
	assert(not page.late)
	assert((await elsewhere()).fresh.any(func(h): return coins(h.data)==901))
	current_scene.file = ""
	print("PASS cloud")
	quit()
