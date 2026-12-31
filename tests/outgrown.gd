extends SceneTree

# A land outgrown teaches less: the fame stays whole, the points do not. Saves
# of before keep their level, trials lose nothing, map and diary say it.
var g
var bad := 0

func _initialize():
	run.call_deferred()

func check(good: bool,what: String):
	if not good:
		bad += 1
		print("  - ",what)

func begin(file: String):
	if g:
		g.free()
		await process_frame
	g = load("res://world.tscn").instantiate()
	g.file = file
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame

# Points that two of fame are worth to a hero of that level, standing there.
func worth(lv: int,at: Vector3) -> int:
	g.path.renown = 0
	g.path.faded = 0
	g.path.feats = g.path.THRESHOLDS[lv-1]
	g.hero.position = at
	var was: int = g.path.xp()
	g.path.renown += 2
	check(g.path.renown==2,"la fama non è intera")
	return g.path.xp()-was

func run():
	var file := "user://outgrown-%d.cfg"%Time.get_ticks_usec()
	await begin(file)
	var home := Vector3(0,0,8)
	var top: int = 10+g.Ranks.EASE
	check(worth(3,home)==100 and worth(10,home)==100 and worth(top,home)==100,"nella valle si perde troppo presto")
	var mid := worth(top+4,home)
	check(mid<100 and mid>10,"non cala piano: %d"%mid)
	check(worth(39,home)==10 and worth(30,home)==10,"una terra superata non lascia un decimo")
	check(worth(30,Vector3(0,0,-3300))==100,"le Nevi Mute non pagano intero al 30")
	check(worth(30,Vector3(0,0,-120))==10,"la strada delle lapidi paga intero al 30")
	for z in g.atlas.ZONES:
		check(g.Ranks.BANDS.has(z[0]),"senza livelli: "+z[0])
	for life in g.vite.lands:
		check(g.Ranks.RANGES.has(life.zone),"senza livelli: "+life.id)
	# Saved, and read again.
	worth(30,home)
	var xp: int = g.path.xp()
	g.stage = 3
	g.save()
	await begin(file)
	check(g.path.xp()==xp and g.path.faded==90,"il salvataggio non tiene i punti: %d, %d"%[g.path.xp(),xp])
	# A save of before knows nothing of it and loses nothing.
	var data := ConfigFile.new()
	data.load(file)
	data.erase_section_key("path","faded")
	data.set_value("path","renown",40)
	data.set_value("path","feats",500)
	data.save(file)
	await begin(file)
	check(g.path.xp()==2500,"un salvataggio vecchio perde punti: %d"%g.path.xp())
	data.set_value("path","faded","x")
	data.save(file)
	await begin(file)
	check(g.path.xp()==2500,"una voce guasta costa punti")
	# A trial gives what it always gave, and the rule is back after it.
	g.land.road.rehearse(g,"nevialta")
	check(g.path.level()>=35 and g.path.faded==0 and g.path.teach.is_valid(),"la prova perde punti: livello %d"%g.path.level())
	# The diary says it, and only where it is so.
	var easy: String = g.Ranks.easy(g,"valle")
	check("pochissimo" in easy and g.Ranks.easy(g,"palude")=="","il diario non lo dice")
	var tales = g.vite.called("pineta").tales
	var id: String = tales.TALES.keys()[0]
	tales.stage[id] = 1
	var entry = g.vite.errands(g).filter(func(e): return e.id==tales.prefix+id)
	check(entry.size()==1 and entry[0].line.ends_with(easy) and entry[0].tint=="8a857c","la missione facile non è grigia")
	print("PASS outgrown" if not bad else "FAILED outgrown %d"%bad)
	DirAccess.remove_absolute(file)
	g.free()
	quit(mini(bad,1))
