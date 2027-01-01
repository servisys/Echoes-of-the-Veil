extends SceneTree

# The bench with the fingers only, as on a phone: enemies chosen with a tap on
# either half of the glass, a near miss, the bars of the target that pass to
# the next, a spell broken. "-- FOLDER" also takes pictures (not headless, with
# --fixed-fps 60: nothing is drawn between two pictures).
var g
var bad := 0

func _initialize(): run.call_deferred()

func ok(what: String,good: bool):
	print("ok   " if good else "FAIL ",what)
	if not good:
		bad += 1
		push_error(what)

func finger(id: int,at: Vector2,down: bool):
	var e := InputEventScreenTouch.new()
	e.index = id
	e.position = at
	e.pressed = down
	root.push_input(e,true)

func tap(at: Vector2):
	finger(0,at,true)
	finger(0,at,false)

func shot(name_: String):
	var folder := "".join(Array(OS.get_cmdline_user_args()).filter(func(a): return a.begins_with("/")))
	if not folder: return
	RenderingServer.render_loop_enabled = true
	for i in 5: await process_frame
	root.get_texture().get_image().save_jpg(folder+"/"+name_+".jpg",.9)
	RenderingServer.render_loop_enabled = false

func press(start: String):
	for b in g.panel.find_children("*","Button",true,false):
		if b.is_visible_in_tree() and b.text.begins_with(start):
			b.pressed.emit()
			return
	ok("button "+start,false)

func spot(f) -> Vector2: return g.camera.unproject_position(f.actor.global_position+Vector3.UP*f.actor.scale.y)

func steps(n: int):
	for i in n:
		g._physics_process(1./30.)
		if i%4==0: await process_frame

func run():
	preload("res://lapidi.gd").chosen = "banco"
	RenderingServer.render_loop_enabled = false
	g = preload("res://world.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame
	tap(Vector2(700,200))
	g.skin.arrange()
	g.welcome()
	await process_frame
	ok("the glass is held by a phone",g.skin.arranged==1)
	await shot("tocco_1_scelta")
	press("Mago")
	ok("the words speak of fingers","Tocca un nemico" in g.panel.find_child("Words",true,false).text and not "Tab" in g.panel.find_child("Words",true,false).text)
	await shot("tocco_2_mago")
	press("Comincia")
	var d = g.duel
	d.grown_to = 99
	# Few keys: what the eye has to choose from, and what the thumb finds.
	await steps(8)
	var shown: Array = g.deck.RING.keys().filter(func(k): return g.deck.offered(k))
	ok("five keys and two of the class: %s"%str(shown),shown.size()==5 and d.few_key(g,0)!=0 and d.few_key(g,1)!=0)
	ok("the thumb finds the two of the class",d.hud.second.under(d.hud.second.spot(0))==d.few_key(g,0) and d.hud.second.under(d.hud.second.spot(1))==d.few_key(g,1))
	var far_ := true
	var all: Array = shown.map(func(k): return [g.deck.center(k),g.deck.reach(k)])+[[d.hud.second.spot(0),54.],[d.hud.second.spot(1),54.]]
	for a in all.size():
		for b in a: far_ = far_ and all[a][0].distance_to(all[b][0])>all[a][1]+all[b][1]
	ok("no key touches another",far_)
	g.hero.position = d.yard.SPOT+Vector3(0,0,11)
	for f in g.foes.values(): f.alert = true
	await steps(20)
	g.health = 100
	var wide: float = root.get_visible_rect().size.x
	var tried := {}
	for turn in [0.,.55,-.55]:
		g.yaw = turn
		for i in 3: g.view()
		for f in g.foes.values():
			var at := spot(f)
			if at.x<20. or at.x>wide-20. or at.y<110. or g.deck.at(at): continue
			g.battle_bar.clear()
			tap(at)
			if g.battle_bar.current()==f: tried["left" if at.x<wide*.5 else "right"] = true
			elif not g.foes.values().any(func(o): return o!=f and spot(o).distance_to(at)<50.): ok("a tap chooses %s at %s"%[f.title,at],false)
	ok("a tap chooses on both halves: %s"%str(tried.keys()),tried.size()==2)
	g.yaw = 0.
	for i in 3: g.view()
	# One finger on the stick, the other on the enemy.
	var mage = g.foes[d.yard.FIRST+1]
	g.battle_bar.clear()
	finger(1,Vector2(150,300),true)
	OS.delay_msec(300)
	finger(1,Vector2(150,300),false)
	ok("a long hold of the stick chooses nobody",g.battle_bar.selected==0)
	# The bars of the target pass to the next.
	tap(spot(mage)+Vector2(0,30))
	var first: int = g.battle_bar.selected
	ok("near is enough",first!=0)
	d.hud.visible = true
	d.hud.head = Rect2(wide*.5-200,0,400,62)
	tap(Vector2(wide*.5,40))
	ok("the bars pass to the next enemy",g.battle_bar.selected!=0 and g.battle_bar.selected!=first)
	# A spell broken with two taps: who casts, then the key.
	g.battle_bar.selected = mage.actor.get_instance_id()
	g.hero.position = mage.actor.position+Vector3(0,0,7)
	g.parry_wait = 0.
	mage.hoarse = 0.
	d.Rules.begin(g,mage,"lancia_o")
	for i in 3: g.view()
	await process_frame
	await shot("tocco_3_lancio")
	g.battle_bar.clear()
	tap(spot(mage))
	tap(g.deck.center(KEY_V))
	ok("the spell is broken with two taps",mage.wind<=0. and g.parry_wait>10.)
	await steps(30)
	await shot("tocco_4_scontro")
	d.lost(g,"Combattente")
	d.yard.again(g)
	d.ledger.n.kept = 64.
	d.yard.ended(g,true,"")
	g.close()
	d.yard.Report.open(g,d.yard)
	await shot("tocco_5_riepilogo")
	for b in g.panel.find_children("*","Button",true,false): ok("%s is on the glass"%b.text,root.get_visible_rect().encloses(b.get_global_rect()) and b.size.y>=44.)
	g.close()
	print("PASS bench_touch" if not bad else "%d wrong"%bad)
	quit(1 if bad else 0)
