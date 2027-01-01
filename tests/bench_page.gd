extends SceneTree

# The bench as a person meets it: from the options of a real character to the
# page that compares two fights, and back, with the save untouched.
# "-- FOLDER [touch]" also takes pictures (not headless).
const Heroes = preload("res://heroes.gd")
const Road = preload("res://lapidi.gd")
const Pages = preload("res://war_pages.gd")
var bad := 0

func _initialize(): run.call_deferred()

func ok(what: String,good: bool):
	print("ok   " if good else "FAIL ",what)
	if not good:
		bad += 1
		push_error(what)

func shot(name_: String):
	var folder := "".join(Array(OS.get_cmdline_user_args()).filter(func(a): return a.begins_with("/")))
	if not folder: return
	for i in 8: await process_frame
	root.get_texture().get_image().save_jpg(folder+"/"+name_+(".tel" if "touch" in OS.get_cmdline_user_args() else "")+".jpg",.9)

func said(g) -> String:
	var out := ""
	for n in g.panel.find_children("*","Label",true,false)+g.panel.find_children("*","Button",true,false): out += n.text+"\n"
	return out

func press(g,start: String):
	for b in g.panel.find_children("*","Button",true,false):
		if b.text.begins_with(start):
			b.pressed.emit()
			return
	ok("button "+start,false)

func ready_(g):
	g.set_physics_process(false)
	if "touch" in OS.get_cmdline_user_args(): g.skin.touch = true
	g.skin.arrange()

# One Lancia d'ombra let through, with nobody to take it instead: who was nearly
# whole stays up. And the blow that does end a fight is counted in the page.
func mistakes(g):
	var d = g.duel
	g.close()
	for id in ["guerriero","mago","negromante"]:
		for keys in [1,0]:
			d.sparse = keys
			var worst := 0
			var fell_ := false
			var counted := -1.
			var name_ := "%s, %s"%[id,"seven keys" if keys else "all the keys"]
			# The dice halve or worsen a blow: more than one try, the worst counts.
			for life in [93,93,93,93,93,93,93,93,93,93,3,3,3,3]:
				d.yard.pick(g,id,10,false)
				g.craft.c.minions.clear()
				for key in g.foes.keys():
					if g.foes[key].duty!=preload("res://tactics.gd").CAST: g.land.road.remove(g,key)
				var f = g.foes.values()[0]
				g.hero.position = f.actor.position+Vector3(0,0,5)
				f.alert = true
				g.health = life
				d.ledger.clear()
				g._physics_process(1./30.)
				preload("res://war_rules.gd").begin(g,f,"lancia_o")
				for i in 130:
					var before: int = g.health
					g._physics_process(1./30.)
					if g.panel: break
					if life==93: worst = maxi(worst,before-g.health)
				fell_ = fell_ or life==93 and g.panel!=null
				if life==3 and g.panel!=null and counted<0.: counted = d.yard.tries.back().hurt
				g.close()
				if counted>=0.: break
			ok("one mistake hurts and does not end it: %s, %d"%[name_,worst],not fell_ and worst>=15 and worst<=60)
			ok("the last blow is counted: %s, %d"%[name_,counted],counted>=3.)
	d.sparse = -1

func run():
	Road.chosen = "banco"
	change_scene_to_file("res://world.tscn")
	for i in 4: await process_frame
	var g = current_scene
	ready_(g)
	ok("nothing is saved",g.file=="" and g.duel.trial and g.duel.bench)
	ok("the first page offers the three classes",g.panel!=null and "Guerriero" in said(g) and "Mago" in said(g) and "Negromante" in said(g) and "Torna al gioco" in said(g))
	await shot("banco_1_scelta")
	press(g,"Mago")
	await shot("banco_2_mago")
	press(g,"Comincia")
	ok("the class is chosen and the three wait",g.panel==null and g.path.vocation=="mago" and g.path.level()==10 and g.foes.size()==3)
	await shot("banco_3_inizio")
	var d = g.duel
	for f in g.foes.values(): f.alert = true
	g.hero.position = d.yard.SPOT+Vector3(0,0,9)
	d.grown_to = 99
	for i in 700:
		if i==30: g.health = 60
		if i%9==0: g.battle_bar.selected = g.foes.values()[0].actor.get_instance_id() if g.foes else 0
		if i%20==0: g.action([KEY_J,KEY_K,KEY_V,KEY_J][(i/20)%4])
		if i==150: await shot("banco_4_scontro")
		if g.panel: break
		g._physics_process(1./30.)
	if not g.panel:
		g.health = 0
		d.lost(g,"Lancia d’ombra")
	ok("a defeat is told",g.panel!=null and "SCONFITTA" in said(g) and "La prossima volta" in said(g) and not "Risorse sprecate" in said(g))
	d.yard.Report.open(g,d.yard,true)
	ok("the rest is one touch away","Risorse sprecate" in said(g))
	ok("the hero stands again",g.health==100 and g.foes.size()==3)
	await shot("banco_5_sconfitta")
	press(g,"Riprova")
	for i in 40: g._physics_process(1./30.)
	d.ledger.n.kept = 71.
	d.ledger.n.hurt = 107.
	d.ledger.n.cuts = 4.
	d.yard.ended(g,true,"")
	g.close()
	d.yard.Report.open(g,d.yard)
	ok("a victory stands beside it","VITTORIA" in said(g) and "1 • Mago" in said(g) and "2 • Mago" in said(g) and "1:11" in said(g))
	await shot("banco_6_confronto")
	g.close()
	mistakes(g)
	Pages.open(g)
	ok("the options stop the fight","Ricomincia" in said(g))
	Heroes.folder = "user://bench-page-%d"%Time.get_ticks_usec()
	ok("a character",Heroes.create(0,"Prova",0,0,"chierico"))
	Heroes.current = 0
	Heroes.greeted = true
	Pages.leave(g)
	for i in 6: await process_frame
	g = current_scene
	ready_(g)
	ok("back to the game",not g.duel.trial and Road.chosen=="" and g.file!="")
	# A real character goes to the bench and comes back as it was.
	g.close()
	g.path.grow_to(7)
	g.path.choose("chierico")
	g.satchel.tonics = 2
	if g.file: ok("saved",g.save())
	var file: String = g.file
	var before := FileAccess.get_file_as_string(file)
	Pages.open(g)
	ok("the options offer the bench","Banco di prova" in said(g))
	await shot("banco_0_opzioni")
	press(g,"Banco di prova")
	for i in 6: await process_frame
	g = current_scene
	ready_(g)
	ok("the bench opens",g.duel.trial and g.file=="")
	press(g,"Guerriero")
	press(g,"Comincia")
	for i in 60: g._physics_process(1./30.)
	Pages.leave(g)
	for i in 6: await process_frame
	g = current_scene
	ready_(g)
	ok("the same character",g.path.vocation=="chierico" and g.path.level()==7 and g.satchel.tonics==2)
	ok("the save has not been touched",FileAccess.get_file_as_string(file)==before or same(before,FileAccess.get_file_as_string(file)))
	print("PASS bench_page" if not bad else "%d wrong"%bad)
	quit(1 if bad else 0)

# Only the hour of the save may differ.
func same(a: String,b: String) -> bool:
	var x := a.split("\n")
	var y := b.split("\n")
	var odd := 0
	for i in mini(x.size(),y.size()):
		if x[i]!=y[i]:
			odd += 1
			print("     differs: ",x[i].left(80)," | ",y[i].left(80))
	return x.size()==y.size() and odd<=1
