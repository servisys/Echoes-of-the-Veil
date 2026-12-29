extends SceneTree

# Updates in pieces: tests/ota.mjs starts the server and this.
const Ota = preload("res://ota.gd")
const Boot = preload("res://boot.gd")
var site := OS.get_environment("VEIL_SITE")
var ota

func _initialize():
	run.call_deferred()

func ask(path: String,page):
	var line := HTTPRequest.new()
	root.add_child(line)
	line.request(site+path,[],HTTPClient.METHOD_POST,JSON.stringify(page))
	var reply: Array = await line.request_completed
	line.queue_free()
	return JSON.parse_string(reply[3].get_string_from_utf8())

func answer() -> String:
	var line := HTTPRequest.new()
	root.add_child(line)
	line.request(site+"/versione.json")
	var reply: Array = await line.request_completed
	line.queue_free()
	return reply[3].get_string_from_utf8()

func same(path: String) -> Array:
	return [path,Marshalls.raw_to_base64(FileAccess.get_file_as_bytes("res://"+path))]

# As a new start of the program would find it.
func afresh():
	if ota:
		ota.queue_free()
		await process_frame
	for key in ["veil_laid","veil_installed","veil_answer"]:
		if Engine.has_meta(key):
			Engine.remove_meta(key)
	ProjectSettings.set_setting("application/config/version","0.1.5.1 (old)")
	ota = Ota.new()
	root.add_child(ota)

func bring(next: Dictionary) -> bool:
	return await ota.compare(next) and await ota.bring(next)

func text(path: String) -> String:
	return FileAccess.get_file_as_string("res://"+path)

func pulled(starts: Array) -> int:
	return starts.reduce(func(sum,s): return sum+int(s[1]),0)

func run():
	Ota.trial = {"account_site":site,"update_key":OS.get_environment("VEIL_KEY"),"shell":"conchiglia","kind":"windows"}
	await afresh()
	if OS.get_environment("VEIL_PART"):
		await start()
		return
	var word := func(t: String): return Marshalls.raw_to_base64(t.to_utf8_buffer())
	var files := [same("world.tscn"),same("veil.svg"),["prova/a.txt",word.call("uno")],["prova/b.bin",3_000_000],["prova/c.bin",3_000_000],["prova/d.bin",9_000_000],["prova/e.txt",word.call("uno")]]
	await ask("/files",files)

	# Only what we signed, for this system, newer, and from our own machines.
	for page in [{"version":"0.1.5.1"},{"version":"0.1.4.99"},{"version":"0.1.5.2","stranger":true},{"version":"0.1.5.2","changed":true},{"version":"0.1.5.2","kind":"android"},{"version":"0.1.5.2","home":"https://example.test"},{"text":"<html>"},{"text":"[]"},{"text":"{\"app\":{\"windows\":{}}}"}]:
		await ask("/mode",page)
		assert(Ota.newer(await answer()).is_empty(),str(page))
	var home := "https://echoes-prova.layertre.it"
	for file in ["https://echoes-prova-vps.layertre.it/app/a.exe","https://a.layertre.it/a.exe"]:
		assert(Ota.neighbour(file,home),file)
	for file in ["http://a.layertre.it/a.exe","https://a.layertre.it.example.test/a.exe","https://layertre.it@example.test/a.exe","https://a.layertreXit/a.exe","https://example.test/a.layertre.it/a.exe"]:
		assert(not Ota.neighbour(file,home),file)
	assert(Ota.numbers("0.1.99.3")<Ota.numbers("0.1.362.524 (abc)") and Ota.numbers("0.1.362.524")<Ota.numbers("0.1.363.2"))

	# Another shell needs the installer.
	await ask("/mode",{"version":"0.1.5.2","shell":"altra"})
	assert(not Ota.light(Ota.newer(await answer())))

	# The line falls once. What the installer has is not taken.
	await ask("/mode",{"version":"0.1.5.2","cut":3})
	var next := Ota.newer(await answer())
	assert(next and Ota.light(next) and next.file.ends_with("-windows.exe"))
	assert(await ota.compare(next))
	assert(ota.plan.size()==5 and ota.total>=15_000_003 and ota.total<15_000_100,str(ota.total))
	assert(await ota.bring(next),ota.trouble)
	var starts: Array = await ask("/mode",{"version":"0.1.5.2","missing":true})
	assert(starts.size()==5,str(starts))
	assert(not FileAccess.file_exists("res://prova/a.txt"))
	assert(DirAccess.get_files_at(Ota.BITS).is_empty())

	# At the next start it lies over the installed files.
	await afresh()
	Engine.set_meta("veil_installed","0.1.5.1")
	assert(Ota.current()=="0.1.5.1" and Ota.laid().version=="0.1.5.2")
	assert(Ota.lay())
	assert(text("prova/a.txt")=="uno" and text("prova/e.txt")=="uno" and FileAccess.get_file_as_bytes("res://prova/d.bin").size()==9_000_000)
	assert(Ota.current()=="0.1.5.2" and Ota.installed()=="0.1.5.1" and str(ProjectSettings.get_setting("application/config/version"))=="0.1.5.2 (abc)")
	assert(Ota.newer(await answer()).is_empty())
	assert(int(Ota.state().starts)==1)
	Ota.proven()
	assert(int(Ota.state().starts)==0)

	# The next version changes one small file: the rest comes from the old pack.
	var sums: Dictionary = Ota.state().files
	var big := func(name_: String): return ["prova/%s.bin"%name_,Marshalls.raw_to_base64(FileAccess.get_file_as_bytes("res://prova/%s.bin"%name_))]
	files = [same("world.tscn"),same("veil.svg"),["prova/a.txt",word.call("due")],big.call("b"),big.call("c"),big.call("d")]
	await ask("/files",files)
	await ask("/mode",{"version":"0.1.5.3"})
	next = Ota.newer(await answer())
	# While the game runs, with the old pack over the installer.
	assert(await bring(next),ota.trouble)
	starts = await ask("/mode",{"version":"0.1.5.3"})
	assert(starts.size()==2 and starts[1][1]==3,str(starts))
	assert(Ota.state().files["res://prova/d.bin"]==sums["res://prova/d.bin"])
	await afresh()
	Engine.set_meta("veil_installed","0.1.5.1")
	Ota.sweep()
	assert(not FileAccess.file_exists(Ota.pack("0.1.5.2")) and Ota.lay() and text("prova/a.txt")=="due" and Ota.current()=="0.1.5.3")

	# Missing or false files leave the game as it was, and say so.
	files[2] = ["prova/a.txt",word.call("tre")]
	await ask("/files",files)
	for page in [{"missing":true},{"lie":true}]:
		await ask("/mode",page.merged({"version":"0.1.5.4"}))
		next = Ota.newer(await answer())
		assert(not await bring(next) and ota.trouble and ota.gone==page.has("missing"))
		assert(Ota.state().version=="0.1.5.3" and Ota.laid())

	# A pack that does not arrive in the game twice is given up, and that version
	# asks for its installer. So is a spoiled one, but it may be taken again.
	await afresh()
	Engine.set_meta("veil_installed","0.1.5.1")
	var page := Ota.state()
	page.starts = 2
	Ota.remember(page)
	assert(not Ota.lay() and Ota.laid().is_empty() and Ota.current()=="0.1.5.1")
	await ask("/mode",{"version":"0.1.5.3"})
	next = Ota.newer(await answer())
	assert(next and not Ota.light(next))
	await ask("/mode",{"version":"0.1.5.5"})
	next = Ota.newer(await answer())
	assert(Ota.light(next) and await bring(next))
	var f := FileAccess.open(Ota.pack("0.1.5.5"),FileAccess.READ_WRITE)
	f.seek(500)
	f.store_8(f.get_8()^1)
	f.close()
	assert(Ota.laid() and not Ota.lay() and Ota.light(next))
	assert(await bring(next) and Ota.laid())
	# A new installer: the pack was for the other one.
	Engine.set_meta("veil_installed","0.1.5.5")
	assert(Ota.laid().is_empty())
	Ota.sweep()
	assert(Array(DirAccess.get_files_at(Ota.PLACE)).filter(func(n): return n.ends_with(".pck")).is_empty())

	await end()

func end():
	ota.queue_free()
	await process_frame
	print("PASS ota")
	quit()

# In a program of its own, as it is: ask, take, open the game with it.
func start():
	var word := func(t: String): return Marshalls.raw_to_base64(t.to_utf8_buffer())
	var files := [same("veil.svg"),["prova/a.txt",word.call("quattro")],["prova/b.bin",5_000_000],["prova/c.bin",5_000_000]]
	files.append(["world.tscn",word.call("[gd_scene format=3]\n[node name=\"Nuovo\" type=\"Node\"]\n")])
	await ask("/files",files)
	await ask("/mode",{"version":"0.1.5.6"})
	change_scene_to_file("res://boot.tscn")
	for i in 3000:
		if current_scene and current_scene.name=="Nuovo":
			break
		await create_timer(.01).timeout
	assert(current_scene and current_scene.name=="Nuovo" and text("prova/a.txt")=="quattro" and Ota.current()=="0.1.5.6")
	# Without the server the game opens all the same, with the same pack.
	await ask("/mode",{"away":true})
	Engine.remove_meta("veil_laid")
	ProjectSettings.set_setting("application/config/version","0.1.5.1 (old)")
	change_scene_to_file("res://boot.tscn")
	await scene_changed
	await scene_changed
	assert(current_scene.name=="Nuovo" and Ota.current()=="0.1.5.6")
	await end()
