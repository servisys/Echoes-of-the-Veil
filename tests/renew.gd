extends SceneTree

# The forced update: tests/renew.mjs starts the server and this.
const Native = preload("res://native.gd")
const Account = preload("res://account.gd")
const Renew = preload("res://renew.gd")
const Ota = preload("res://ota.gd")
const Heroes = preload("res://heroes.gd")
var site := OS.get_environment("VEIL_SITE")
var opened := []
var pages := []
var works := false

func _initialize():
	run.call_deferred()

func seen(id: String):
	return current_scene.panel.find_child(id,true,false) if current_scene.panel else null

func press(id: String):
	var b = seen(id)
	assert(b and not b.disabled,id)
	b.pressed.emit()

func until(ready: Callable):
	for i in 2000:
		if ready.call():
			for j in 4:
				await process_frame
			return
		await create_timer(.01).timeout
	assert(false,"nothing came")

func inside():
	for i in 4:
		await process_frame
	var glass: Rect2 = root.get_visible_rect()
	for b in current_scene.panel.find_children("*","Control",true,false):
		if b is Button or b is Label or b is ProgressBar:
			assert(glass.encloses(b.get_global_rect()),"%s %s"%[b.name,b.get_global_rect()])

# What the server does from now on. Gives where each download started so far.
func mode(page: Dictionary) -> Array:
	var ask := HTTPRequest.new()
	root.add_child(ask)
	ask.request(site+"/mode",[],HTTPClient.METHOD_POST,JSON.stringify(page))
	var reply: Array = await ask.request_completed
	ask.queue_free()
	return JSON.parse_string(reply[3].get_string_from_utf8())

# The game closed and opened again: answered once the version was asked.
func reopen():
	for one in [Renew.one,Account.one]:
		if one:
			one.free()
	Renew.one = null
	Account.one = null
	Heroes.greeted = false
	if current_scene:
		current_scene.file = ""
		reload_current_scene()
	else:
		change_scene_to_file("res://world.tscn")
	await scene_changed
	await until(func(): return Renew.one and Renew.one.is_inside_tree() and Renew.one.ask.get_http_client_status()==HTTPClient.STATUS_DISCONNECTED)

func run():
	Account.site = site
	Account.opened = func(page): pages.append(page)
	Renew.started = func(file):
		opened.append(file)
		return works
	Native.trial = "android"
	FileAccess.open(Native.ADULT,FileAccess.WRITE).store_string("[adulto]\n\nsi=true\n")
	Ota.trial = {"account_site":site,"update_key":OS.get_environment("VEIL_KEY"),"version":"0.1.362.524 (abc)","shell":"conchiglia","kind":"android"}

	# No server, no sense, the same, an older one, a foreign name: one enters.
	for page in [{"away":true},{"text":"<html>"},{"text":"[]"},{"text":"{\"app\":{\"android\":3}}"},{"version":"0.1.362.524"},{"version":"0.1.361.1286"},{"version":"0.1.400.1","more":{"file":"http://example.test/Echoes-of-the-Veil-0.1.400.1-android.apk"}},{"version":"0.1.400.1","more":{"firma":"AAAA"}}]:
		await mode(page)
		await reopen()
		assert(not Renew.due() and seen("Door"),str(page))

	# On a phone it waits for the person, and nothing goes round it.
	await mode({"version":"0.1.363.10","cut":2})
	await reopen()
	assert(Renew.due() and seen("Renew") and seen("Install") and not seen("Notice") and not seen("Door"))
	await inside()
	current_scene.Roster.open(current_scene)
	assert(seen("Renew") and not seen("Door"))
	press("Browser")
	assert(pages==[site+"/app/Echoes-of-the-Veil-0.1.363.10-android.apk"])
	# The line falls in the second piece: the download goes on from where it was.
	press("Install")
	assert(seen("Stage") and seen("Bar") and not seen("Install"))
	await inside()
	works = true
	await until(func(): return seen("Install"))
	var starts := await mode({"version":"0.1.363.10"})
	assert(starts==[0.,8388608.,8388608.,16777216.],str(starts))
	assert(opened.size()==1 and opened[0].ends_with("/Echoes-of-the-Veil-0.1.363.10-android.apk"))
	assert("Android" in seen("Notice").text)
	await inside()
	# Asked again, the file is here already.
	press("Install")
	await until(func(): return opened.size()==2 and seen("Install"))
	assert((await mode({"version":"0.1.363.11","wrong":true})).is_empty())

	# A file that is not the promised one is never opened, and does not stay.
	await reopen()
	press("Install")
	await until(func(): return seen("Install"))
	assert("integro" in seen("Notice").text and opened.size()==2)
	assert(DirAccess.get_files_at(Renew.PLACE)==PackedStringArray(["tentativo"]))
	await mode({"version":"0.1.363.11","missing":true})
	press("Install")
	await until(func(): return seen("Install"))
	assert("non è sul server" in seen("Notice").text and opened.size()==2)
	press("Browser")
	assert(pages[-1]==site+"/accesso/")
	# Replaced meanwhile: the newer one is taken instead.
	await mode({"version":"0.1.363.11","missing":true,"then":{"version":"0.1.363.14"}})
	press("Install")
	await until(func(): return opened.size()==3 and seen("Install"))
	assert(opened.pop_back().ends_with("-0.1.363.14-android.apk"))
	# Withdrawn meanwhile: one plays with what one has.
	await mode({"version":"0.1.363.15"})
	await reopen()
	await mode({"version":"0.1.363.15","missing":true,"then":{"version":"0.1.361.1"}})
	press("Install")
	await until(func(): return seen("Door"))
	assert(not Renew.due() and opened.size()==2)

	# On a computer it starts by itself, once. If that did not help it waits.
	Native.trial = "windows"
	Ota.trial.kind = "windows"
	works = false
	# This server knows no pieces, either.
	await mode({"version":"0.1.363.12","whole":true})
	await reopen()
	await until(func(): return opened.size()==3 and seen("Install"))
	assert(opened[2].ends_with("-windows.exe") and "Windows" in seen("Notice").text)
	await reopen()
	assert(seen("Install") and seen("Notice") and opened.size()==3)
	await inside()

	# When the changed files are enough, a game that is already open takes those,
	# and opens again with them. A phone has to be closed by its owner.
	works = true
	await mode({"version":"0.1.363.13","light":true})
	Native.trial = "android"
	Ota.trial.kind = "android"
	await reopen()
	assert(seen("Install") and not seen("Notice"))
	press("Install")
	await until(func(): return seen("Shut"))
	assert(opened.size()==3 and Ota.laid().version=="0.1.363.13")
	await inside()
	await mode({"version":"0.1.363.14","light":true})
	Native.trial = "windows"
	Ota.trial.kind = "windows"
	works = false
	await reopen()
	await until(func(): return opened.size()==4 and seen("Shut"))
	assert(opened.pop_back()=="" and Ota.laid().version=="0.1.363.14")
	# Not on the server: said, with a way out.
	await mode({"version":"0.1.363.15","light":true,"lost":true})
	await reopen()
	await until(func(): return seen("Notice"))
	assert("non è sul server" in seen("Notice").text and seen("Install") and seen("Browser"))

	# Whoever is playing is not disturbed, and finds it at the list.
	await mode({"version":"0.1.362.524"})
	await reopen()
	assert(not Renew.due() and Array(DirAccess.get_files_at(Renew.PLACE)).all(func(n): return not n.begins_with("Echoes") and n!="tentativo"))
	current_scene.close()
	current_scene.choosing = false
	await mode({"version":"0.1.363.12"})
	Native.trial = "android"
	Ota.trial.kind = "android"
	await Renew.one.check()
	assert(Renew.due() and not current_scene.panel)
	current_scene.Roster.open(current_scene)
	assert(seen("Renew"))
	# A function of this test must not outlive it.
	Account.opened = Callable()
	Renew.started = Callable()
	current_scene.file = ""
	print("PASS renew")
	quit()
