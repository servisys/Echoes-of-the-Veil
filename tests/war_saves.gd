extends SceneTree

# Characters written by the game from before the tactical fight, opened here.
#   --make=dir   writes one character for each class (run it with the old game)
#   --read=dir   opens them and writes beside each what this game keeps of it
#   --check=dir  opens them, compares with what the old game kept, fights once,
#                saves, opens again
# Without a word it makes them by itself and checks its own reading.
const Vocations = preload("res://vocations.gd")
const Evolutions = preload("res://evolutions.gd")
var g
var bad := []

func _initialize():
	run.call_deferred()

# "--only=mago,druido" for some of them, so that several can run together.
func roll() -> Array:
	return Array(option("only").split(",")) if option("only") else Vocations.ALL.keys()

func option(name: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--%s="%name):
			return a.get_slice("=",1)
	return ""

func open(file: String):
	if g:
		g.free()
	g = preload("res://world.tscn").instantiate()
	g.file = file
	g.rostered = true
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame
	g.close()

func make(dir: String):
	var n := 0
	for id in Vocations.ALL:
		seed(hash(id))
		var file := "%s/%s.cfg"%[dir,id]
		DirAccess.remove_absolute(file)
		await open(file)
		var p = g.path
		p.choose(id)
		p.renown = 12+n*9
		p.feats = 0
		if not p.follow(Vocations.page(id).specs.keys()[n%3]):
			bad.append(id+": nessuna specializzazione")
		for turn in 60:
			p.learn(randi()%3,randi()%9)
		for i in 6:
			p.raise(i)
		for slot in p.Talents.SKILLS:
			p.skills[slot] = 1+randi()%2
		var way: String = Evolutions.ALL.keys()[n%Evolutions.ALL.size()]
		p.risen = [way]
		p.evolve(way)
		for k in 14:
			var item: int = randi()%g.loot.FINDS.size()
			g.loot.gain(g,item,1+randi()%p.level())
		for item in g.loot.FINDS.size():
			if g.loot.owned[item]:
				var seat: int = g.loot.seat(item)
				if g.loot.worn[seat]<0:
					g.loot.worn[seat] = item
		g.satchel.apply(g)
		g.satchel.coins = 100+n
		g.satchel.tonics = 1+n%3
		g.stage = 1+n%6
		g.discovered = true
		if g.onset:
			g.onset.step = g.onset.DONE
		g.viva.esteem = n
		g.viva.mark("carro_salvato")
		g.duel.begin(g,null)
		g.duel.lessons = g.duel.PACKS.size()
		g.duel.welcomed = true
		g.duel.briefed = true
		g.hero.position = g.land.MIRA+Vector3(2,0,2)
		if not g.save():
			bad.append(id+": non si salva")
		n += 1
	print("scritti ",n)

func told() -> Dictionary:
	var d: ConfigFile = g.snapshot()
	var out := {}
	for s in d.get_sections():
		for k in d.get_section_keys(s):
			if s!="duel" or k in ["lessons","skill","briefed"]:
				out[s+"/"+k] = var_to_str(d.get_value(s,k))
	return out

func steps(n: int):
	for i in n:
		g._physics_process(1./30.)

func check(dir: String):
	var seen := 0
	for id in roll():
		var file := "%s/%s.cfg"%[dir,id]
		var mine := "user://war-saves-%s.cfg"%id
		DirAccess.copy_absolute(file,ProjectSettings.globalize_path(mine))
		await open(mine)
		var now := told()
		var old: Dictionary = str_to_var(FileAccess.get_file_as_string(file+".letto"))
		for key in old:
			if key=="who/seen":
				continue
			seen += 1
			if now.get(key)!=old[key]:
				bad.append("%s %s: %s, era %s"%[id,key,str(now.get(key)).left(120),old[key].left(120)])
		var d = g.duel
		if d.get("tactical")!=true or d.company:
			bad.append(id+": non comincia nel modo tattico, da solo")
		# One page says what has changed, then an enemy of the lands.
		g.hero.position = g.land.terra.on(60,-118)
		var page: bool = false
		steps(3)
		page = explained()
		g.close()
		var foe = g.land.road.add(g,1510,0,g.hero.position+Vector3(0,0,-3))
		foe.alert = true
		for i in 40:
			g.health = 100
			steps(3)
			if g.panel:
				page = page or explained()
				g.close()
			g.battle_bar.selected = foe.actor.get_instance_id() if is_instance_valid(foe.actor) else 0
			if d.advised:
				g.action(d.advised)
		if not page:
			bad.append(id+": la pagina che spiega il cambiamento non esce")
		if d.tally.is_empty() and not d.fighting and d.slain==0:
			bad.append(id+": non si combatte")
		g.hero.position = g.land.MIRA+Vector3(2,0,2)
		for key in g.foes.keys():
			if g.foes[key].get("alert") and key>=g.land.road.FIRST:
				g.land.road.remove(g,key)
		d.fighting = false
		d.company = ["oreste","ilde"]
		d.swap(g,0,3)
		var order: Array = d.slots[id].duplicate()
		g.save()
		var before := told()
		await open(mine)
		var after := told()
		for key in before:
			if after.get(key)!=before[key] and key not in ["hero/position","hero/health","who/seen","calling/deeds"]:
				bad.append("%s dopo %s: %s, era %s"%[id,key,str(after.get(key)).left(120),before[key].left(120)])
		if g.duel.company!=["oreste","ilde"] or g.duel.slots.get(id)!=order or not g.duel.welcomed:
			bad.append(id+": compagni, ordine o spiegazione non restano")
		DirAccess.remove_absolute(ProjectSettings.globalize_path(mine))
	print("voci confrontate ",seen)

func explained() -> bool:
	return g.panel!=null and g.panel.find_children("*","Label",true,false).any(func(l): return l.text=="UN COMBATTIMENTO PIÙ TATTICO")

func read(dir: String):
	for id in Vocations.ALL:
		var file := "%s/%s.cfg"%[dir,id]
		await open(file)
		var f := FileAccess.open(file+".letto",FileAccess.WRITE)
		f.store_string(var_to_str(told()))
		f.close()

func run():
	var dir := option("make")+option("read")+option("check")
	var all := dir==""
	if all:
		dir = ProjectSettings.globalize_path("user://war-saves")
		DirAccess.make_dir_recursive_absolute(dir)
	if all or option("make"):
		await make(dir)
	if all or option("read"):
		await read(dir)
	if all or option("check"):
		await check(dir)
	g.free()
	for b in bad:
		print("  - ",b)
	print("PASS war_saves" if bad.is_empty() else "FAILED war_saves %d"%bad.size())
	quit(0 if bad.is_empty() else 1)
