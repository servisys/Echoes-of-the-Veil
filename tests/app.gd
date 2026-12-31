extends SceneTree

# How one enters the installed game, against the true service: tests/app.mjs
# starts it and this.
const Heroes = preload("res://heroes.gd")
const Roster = preload("res://roster.gd")
const Cloud = preload("res://cloud.gd")
const Native = preload("res://native.gd")
const Account = preload("res://account.gd")
var site := OS.get_environment("VEIL_SITE")
var pages := []

func _initialize():
	run.call_deferred()

func settle():
	for i in 4:
		await process_frame

func seen(id: String):
	return current_scene.panel.find_child(id,true,false) if current_scene.panel else null

func press(id: String):
	var b = seen(id)
	assert(b and not b.disabled,id)
	b.pressed.emit()

func until(ready: Callable):
	for i in 1200:
		if ready.call():
			await settle()
			return
		await create_timer(.01).timeout
	assert(false,"nothing came")

func inside():
	await settle()
	var glass: Rect2 = root.get_visible_rect()
	for b in current_scene.panel.find_children("*","Control",true,false):
		if (b is Button or b is Label) and not b.find_parent("Seats"):
			assert(glass.encloses(b.get_global_rect()),"%s %s"%[b.name,b.get_global_rect()])

# What the person does in the browser.
func browser(path: String,body: Dictionary,who:="") -> Dictionary:
	var ask := HTTPRequest.new()
	root.add_child(ask)
	ask.request(site+path,["Content-Type: application/json","X-Veil: 1","Origin: "+site,"Cookie: "+OS.get_environment("VEIL_COOKIE"+who)],HTTPClient.METHOD_POST,JSON.stringify(body))
	var reply: Array = await ask.request_completed
	ask.queue_free()
	assert(reply[1]==200,str(reply[1])+reply[3].get_string_from_utf8())
	return JSON.parse_string(reply[3].get_string_from_utf8())

func account(who:="") -> Array:
	return (await browser("/held",{"player":OS.get_environment("VEIL_PLAYER"+who)})).fresh.map(func(h): return Heroes.called(Heroes.decode(h.data)))

func network(on: bool):
	await browser("/network",{"on":on})

# Asks for a code and gives what the page would read from the address.
func code() -> String:
	pages.clear()
	press("Enter")
	await until(func(): return seen("Code"))
	assert(pages.size()==1 and pages[0].begins_with(site+"/accesso/#app="))
	var word: String = pages[0].get_slice("#app=",1)
	assert(seen("Code").text==word.left(4)+"-"+word.right(4))
	return word

func poll():
	while Account.one.busy:
		await process_frame
	Account.one.poll()
	await until(func(): return not Account.one.busy)

func at_ease():
	await until(func(): return Cloud.one and Cloud.one.is_inside_tree() and not Cloud.one.busy)

# The game closed and opened again.
func reopen():
	if Cloud.one:
		Cloud.one.free()
		Cloud.one = null
	Account.one.free()
	Account.one = null
	Heroes.greeted = false
	Heroes.current = -1
	Roster.picked = -1
	current_scene.file = ""
	reload_current_scene()
	await scene_changed
	await settle()

func run():
	var player := OS.get_environment("VEIL_PLAYER")
	Account.opened = func(page): pages.append(page)
	# From the sources, and in an app without an address, there is no account.
	Account.site = site
	assert(not Account.on())
	Native.trial = OS.get_environment("VEIL_APP") if OS.has_environment("VEIL_APP") else "android"
	assert(Account.on())
	Account.site = ""
	assert(not Account.on())
	Account.site = site
	FileAccess.open(Native.ADULT,FileAccess.WRITE).store_string("[adulto]\n\nsi=true\n")
	# One who played before there was an account.
	assert(Heroes.create(0,"Prima",0,0))
	change_scene_to_file("res://world.tscn")
	await scene_changed
	await settle()
	assert(seen("Door") and seen("Older") and not Cloud.one and Heroes.seats().is_empty())
	await inside()

	# Without a network it says so and one can try again.
	await network(false)
	press("Enter")
	await until(func(): return seen("Notice"))
	assert("rete" in seen("Notice").text and not Account.one.waiting())
	await network(true)

	# Given up, refused, and a code that nobody has confirmed: nobody enters.
	await code()
	await inside()
	current_scene.get_node("Native").back()
	assert(seen("Enter") and not Account.one.waiting())
	var word := await code()
	await poll()
	assert(seen("Code") and Account.one.who()=="")
	await browser("/auth/app/deny",{"code":word})
	await poll()
	assert(seen("Enter") and "rifiutato" in seen("Notice").text)

	# The phone closes the game while the person is in the browser, and the
	# network falls: the same code goes on.
	word = await code()
	var secret: String = Account.one.kept.secret
	assert(not secret in FileAccess.get_file_as_bytes(Account.FILE).get_string_from_ascii())
	await network(false)
	await reopen()
	await poll()
	assert(seen("Code") and Account.one.kept.secret==secret)
	await network(true)
	assert((await browser("/auth/app/look",{"code":word})).app==Native.trial)
	await browser("/auth/app/allow",{"code":word})
	await poll()
	await at_ease()
	assert(Account.one.who()==player and Heroes.folder=="user://players/"+player)
	assert(not FileAccess.file_exists(Heroes.folder+"/accesso.dat"))

	# The old character came along, and is in the account.
	assert(Heroes.seats()==[0] and Cloud.one.state=="well" and not Account.one.late)
	assert(await account()==["Prima"])
	assert(FileAccess.file_exists(Account.BEFORE+"/0.json") and not Account.older())

	# Opened again, without a network too: one plays.
	await network(false)
	await reopen()
	await at_ease()
	assert(Cloud.one.state=="away" and seen("Play") and "oda@example.org" in seen("Weather").text and "rete" in seen("Weather").text)
	press("Play")
	await until(func(): return current_scene and not current_scene.choosing)
	assert(not current_scene.choosing)
	current_scene.satchel.coins = 77
	assert(current_scene.save() and Account.one.late)

	# The account from the list; what was not sent is said before leaving.
	Roster.leave(current_scene)
	press("Account")
	await until(func(): return seen("Desk"))
	assert(seen("Late"))
	await inside()
	press("Page")
	assert(pages[-1]==site+"/accesso/")
	current_scene.get_node("Native").back()
	assert(seen("Seats"))
	await network(true)
	Cloud.one.go()
	await at_ease()
	press("Account")
	await until(func(): return seen("Desk"))
	assert(not seen("Late"))
	press("Back")
	# Straight out of the game: saved, sent, asked once, then outside.
	press("BackToGame")
	assert(not current_scene.choosing)
	current_scene.satchel.coins = 78
	current_scene.action(KEY_ESCAPE)
	await settle()
	assert(seen("Who").text=="Sei nell’account oda@example.org")
	press("SignOut")
	await until(func(): return seen("Desk"))
	await inside()
	assert("oda@example.org" in seen("Who").text)
	assert(not seen("Late") and not seen("Page") and not Cloud.one.pending())
	assert(Heroes.read(Heroes.path(0)).get_value("satchel","coins",-1)==78)
	press("Out")
	await scene_changed
	await settle()
	assert(seen("Door") and not Cloud.one and not FileAccess.file_exists(Account.FILE) and not seen("Older"))
	assert(Heroes.exists(0)==false and FileAccess.file_exists("user://players/%s/0.json"%player))

	# Another person on the same device sees only their own.
	word = await code()
	await browser("/auth/app/allow",{"code":word},"_2")
	await poll()
	await at_ease()
	assert(Account.one.who()==OS.get_environment("VEIL_PLAYER_2") and Heroes.seats().is_empty())
	assert(await account("_2")==[] and Cloud.email=="ugo@example.org")
	Roster.open(current_scene,"-")
	press("Account")
	await until(func(): return seen("Desk"))
	press("Out")
	await scene_changed
	await settle()
	word = await code()
	await browser("/auth/app/allow",{"code":word})
	await poll()
	await at_ease()
	assert(Heroes.seats()==[0] and Heroes.read(Heroes.path(0)).get_value("satchel","coins",-1)==78)

	# The same person begins to play in the browser: the app saves, says why it
	# stops, and what it had done without a network arrives when they enter again.
	press("Play")
	await until(func(): return current_scene and not current_scene.choosing)
	await network(false)
	current_scene.satchel.coins = 79
	assert(current_scene.save())
	await network(true)
	await browser("/api/sync",{"push":[],"hold":[],"drop":[],"aside":[],"start":true})
	current_scene.satchel.coins = 80
	Cloud.one.go()
	await until(func(): return Account.outside() and seen("Door"))
	assert("altro dispositivo" in seen("Notice").text and not Cloud.one and not FileAccess.file_exists(Account.FILE))
	await inside()
	word = await code()
	await browser("/auth/app/allow",{"code":word})
	await poll()
	await at_ease()
	assert(Heroes.read(Heroes.path(0)).get_value("satchel","coins",-1)==80 and not Account.one.late)

	# The session is closed from the page while one plays: one plays on, enters
	# again from the list, and what was played meanwhile arrives.
	press("Play")
	await until(func(): return current_scene and not current_scene.choosing)
	var me := await browser("/api/me",{})
	for app in me.apps:
		await browser("/api/app/close",{"id":app.id})
	current_scene.satchel.coins = 88
	assert(current_scene.save())
	Cloud.one.go()
	await until(func(): return not Cloud.one.busy)
	assert(Cloud.one.state=="out" and not current_scene.choosing and Account.one.late)
	Roster.leave(current_scene)
	press("Account")
	await until(func(): return seen("Door"))
	assert(seen("Back"))
	await inside()
	await code()
	press("Stop")
	await settle()
	assert(Account.one.who()==player)
	press("Back")
	assert(seen("Play"))
	press("Account")
	await until(func(): return seen("Door"))
	word = await code()
	await browser("/auth/app/allow",{"code":word})
	await poll()
	await at_ease()
	assert(Cloud.one.state=="well" and Heroes.read(Heroes.path(0)).get_value("satchel","coins",-1)==88 and not Account.one.late)

	# Closed there while the game was shut: the entrance says why.
	me = await browser("/api/me",{})
	for app in me.apps:
		await browser("/api/app/close",{"id":app.id})
	await reopen()
	await until(func(): return seen("Door"))
	assert("scaduto" in seen("Notice").text and Account.one.who()=="" and not Cloud.one)
	current_scene.file = ""
	# A function of this test must not outlive it.
	Account.opened = Callable()
	print("PASS app")
	quit()
