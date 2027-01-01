extends SceneTree

# The slots each player fills: what they hold at first, the mouse on the
# computer, the finger on a phone, the keys, the save, and the classes that
# keep the old screen. Headless.
var g
var bad := 0
func _initialize(): run.call_deferred()
func ok(what: String,good: bool):
	print("ok   " if good else "FAIL ",what)
	if not good: bad += 1
func world(touch: bool):
	g = preload("res://world.tscn").instantiate()
	g.file = ""
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame
	g.skin.touch = touch
	g.skin.arrange()
	g.close()
func settle():
	g.skin.refresh(0.)
	for i in 3: await process_frame
func mouse(at: Vector2,down):
	if down==null:
		var m := InputEventMouseMotion.new()
		m.position = at
		m.button_mask = MOUSE_BUTTON_MASK_LEFT
		root.push_input(m,true)
		return
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.position = at
	e.pressed = down
	root.push_input(e,true)
func finger(at: Vector2,down):
	if down==null:
		var m := InputEventScreenDrag.new()
		m.position = at
		root.push_input(m,true)
		return
	var e := InputEventScreenTouch.new()
	e.position = at
	e.pressed = down
	root.push_input(e,true)
func key(code: int,shift:=false):
	var e := InputEventKey.new()
	e.keycode = code
	e.physical_keycode = code
	e.shift_pressed = shift
	e.pressed = true
	root.push_input(e,true)
func mid(i: int) -> Vector2: return g.duel.hud.bars.spots[i].get_center()

func run():
	root.size = Vector2i(1152,648)
	preload("res://lapidi.gd").chosen = "banco"
	await world(false)
	var d = g.duel
	var Bars = preload("res://spell_bars.gd")
	for who in ["guerriero","mago","negromante"]:
		d.yard.pick(g,who,10)
		g.close()
		await settle()
		var b = d.hud.bars
		var row: Array = b.mine()
		ok("%s: everything learnt is in a slot: %s"%[who,b.owned().filter(func(x): return not x in row)],b.owned().all(func(x): return x in row))
		ok("%s: nothing twice"%who,row.filter(func(x): return x).all(func(x): return row.count(x)==1))
		ok("%s: every ability has a key and a picture"%who,row.filter(func(x): return x).all(func(x): return b.key_of(x)!=0 and Bars.Icons.has(b.face(x)[0]) or x in ["cavalca","muta"]))
	d.yard.pick(g,"guerriero",10)
	g.close()
	await settle()
	var b = d.hud.bars
	ok("the slots are shown, the old bars are not",b.visible and not g.battle_bar.visible and not d.hud.second.visible and not g.pool.visible and not g.skin.life.visible)
	var first: String = b.mine()[0]
	var second: String = b.mine()[1]
	mouse(mid(0),true); mouse(mid(0)+Vector2(20,0),null); mouse(mid(1),null); mouse(mid(1),false)
	ok("dragging one onto another changes their places",b.mine()[0]==second and b.mine()[1]==first)
	mouse(mid(1),true); mouse(mid(20),null); mouse(mid(20),false)
	ok("an empty slot takes it",b.mine()[20]==first and b.mine()[1]=="")
	mouse(mid(20),true); mouse(Vector2(600,200),null); mouse(Vector2(600,200),false)
	ok("with the page closed nothing is lost",b.mine()[20]==first)
	b.open()
	b.over.queue_redraw()
	await settle()
	ok("the page leaves every slot in sight",b.page.has_area() and not b.page.intersects(b.field()) and b.page.position.y>60.)
	await settle()
	ok("the page lists all",b.entries.size()==b.owned().size() and b.entries.all(func(e): return b.page.encloses(e[2])))
	mouse(mid(20),true); mouse(Vector2(600,200),null); mouse(Vector2(600,200),false)
	ok("with the page open it is taken away",not first in b.mine())
	await settle()
	for e in b.entries:
		if e[1]==first:
			mouse(e[2].get_center(),true); mouse(mid(5),null); mouse(mid(5),false)
			break
	ok("from the page into a slot",b.mine()[5]==first and b.mine().count(first)==1)
	key(KEY_ESCAPE)
	ok("Esc closes the page",not b.book and g.panel==null)
	# The keys play what stands in their slot.
	g.hero.position = d.yard.SPOT+Vector3(0,0,4)
	g.battle_bar.selected = g.foes.values()[0].actor.get_instance_id()
	for i in 5: g._physics_process(1./30.)
	var hits := {}
	for i in [0,5,12]: b.flash.clear(); key(Bars.DIGITS[i%12],i>11); hits[i] = b.flash.has(i) or not b.mine()[i]
	ok("digits and Maiusc reach their slots: %s"%hits,hits.values().all(func(x): return x))
	ok("a page taken away does not come back by itself",b.mine()==b.mine())
	var file := ConfigFile.new()
	d.store(file)
	var kept: Array = b.mine().duplicate()
	d.bars = {}
	ok("the save keeps them",Bars.sane(file.get_value("duel","barre"))["guerriero"].pc==kept)
	ok("nonsense in a save is dropped",Bars.sane({"mago":{"pc":[1,2],"tel":"x"},3:4,"ladro":{"pc":[]}})=={} and Bars.sane("x")=={} and Bars.sane(null)=={})
	# A class with the old screen.
	d.yard.pick(g,"guerriero",10)
	g.path.choose("ladro"); g.craft.sync(g); g.close()
	await settle()
	g.battle_bar.refresh()
	ok("another class keeps its screen",not b.visible and g.battle_bar.visible and g.skin.life.visible and g.buttons[KEY_P].position.y<60.)
	g.queue_free()
	await process_frame
	# A phone.
	root.size = Vector2i(1402,648)
	await world(true)
	d = g.duel
	d.yard.pick(g,"mago",10)
	g.close()
	await settle()
	b = d.hud.bars
	ok("twelve slots on a phone, none outside or touching",b.spots.size()==12 and b.spots.all(func(r): return root.get_visible_rect().encloses(r)) and b.spots.all(func(r): return b.spots.filter(func(o): return o.intersects(r)).size()==1))
	var loose: Array = g.deck.RING.keys().filter(func(k): return g.deck.offered(k))
	ok("the old round keys are gone: %s"%str(loose),loose.all(func(k): return k in g.deck.LOOSE and not b.field().intersects(g.deck.area(k))))
	first = b.mine()[0]
	second = b.mine()[1]
	finger(mid(0),true)
	OS.delay_msec(600)
	await settle()
	ok("a long hold opens the page",b.book)
	finger(mid(0),false)
	finger(mid(0),true); finger(mid(1),null); finger(mid(1),false)
	ok("the finger changes two places",b.mine()[0]==second and b.mine()[1]==first)
	await settle()
	var done: Rect2 = b.buttons_[0][0]
	finger(done.get_center(),true); finger(done.get_center(),false)
	ok("Fatto closes it",not b.book)
	g.hero.position = d.yard.SPOT+Vector3(0,0,8)
	for f in g.foes.values(): f.alert = true
	for i in 10: g._physics_process(1./30.)
	await settle()
	ok("a fight",d.fighting)
	b.flash.clear()
	finger(mid(2),true)
	ok("in a fight the finger plays at once",b.flash.has(2))
	OS.delay_msec(600); await settle()
	ok("and a long hold does not open the page",not b.book)
	finger(mid(2),false)
	print("PASS spell_bars" if not bad else "%d wrong"%bad)
	quit(1 if bad else 0)
