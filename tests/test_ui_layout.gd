extends SceneTree

func _initialize():
	run.call_deferred()

func drag(g,source,target):
	for i in 4:
		await process_frame
	var a = g.panel.find_child(source,true,false).get_global_rect().get_center()
	var b = g.panel.find_child(target,true,false).get_global_rect().get_center()
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.button_mask = MOUSE_BUTTON_MASK_LEFT
	click.position = a
	click.pressed = true
	root.push_input(click,true)
	for i in range(1,6):
		var motion := InputEventMouseMotion.new()
		motion.position = a.lerp(b,i/5.)
		motion.relative = (b-a)/5.
		motion.button_mask = MOUSE_BUTTON_MASK_LEFT
		root.push_input(motion,true)
		await process_frame
	assert(root.gui_is_dragging())
	click.position = b
	click.pressed = false
	click.button_mask = 0
	root.push_input(click,true)
	await process_frame
	assert(not root.gui_is_dragging())

func run():
	var g = preload("res://world.tscn").instantiate()
	g.file = "user://layout-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	# The keys at the top never cover the bar of the chosen enemy, whatever the
	# shape of the window, nor one another.
	g.skin.touch = false
	g.refresh()
	var tops := [KEY_P,KEY_B,KEY_M,KEY_O,KEY_ESCAPE]
	for size in [Vector2i(1024,768),Vector2i(1152,648),Vector2i(1280,800),Vector2i(2560,1440),Vector2i(3440,1440)]:
		root.size = size
		g.skin.refresh(0.)
		for i in 2:
			await process_frame
		var middle: float = g.get_viewport().get_visible_rect().size.x*.5
		for key in tops:
			var box: Rect2 = g.buttons[key].get_global_rect()
			assert(box.end.x<=middle-preload("res://duel_hud.gd").WIDE*.5)
			for other in tops:
				assert(other==key or not box.intersects(g.buttons[other].get_global_rect()))
	root.size = Vector2i(1152,648)
	var sheet = g.CharacterSheet
	for job in 6:
		g.path.job = job
		sheet.open(g)
		await process_frame
		var preview = g.panel.find_child("Preview",true,false)
		var camera = preview.get_viewport().get_camera_3d()
		var helm = preview.get_node("Armour")
		var top = helm.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		for angle in 8:
			preview.rotation.y = TAU*angle/8.
			for v in top:
				if v.y>2.:
					assert(camera.is_position_in_frustum(helm.to_global(v)))
			assert(camera.is_position_in_frustum(preview.to_global(Vector3(0,0,-.22))))
		g.close()
	g.path.job = 0
	assert(not sheet.accepts(g,1,0) and not sheet.accepts(g,99,1))
	g.path.owned = [true,true,true,true]
	g.satchel.owned = [true,true,true,true]
	assert(not sheet.accepts(g,8,4))
	g.descent.completed = 3
	g.health = 71
	sheet.open(g,1)
	for size in [Vector2i(480,240),Vector2i(1152,648),Vector2i(1280,720)]:
		root.size = size
		for i in 5:
			await process_frame
		assert(root.gui_get_focus_owner()!=null)
		if sheet.Folio.paired(g):
			# As low as a phone: clothes, bag and card stand on parts of their own.
			for part in [["DropSlot0","DropSlot3","DropSlot4","DropSlot12","Portrait","Card"],["PackItem3","PackRelic3","PackCharm3","Card"],["CharacterStats","Bonds","Card"]]:
				for id in part:
					assert(g.panel.get_global_rect().encloses(g.panel.find_child(id,true,false).get_global_rect()),id)
				var next: int = (sheet.Calls.leaf[0]+1)%3
				g.panel.find_child("Leaf%d"%next,true,false).pressed.emit()
				for i in 3:
					await process_frame
			continue
		for id in ["DropSlot0","DropSlot3","Stash","PackItem3","PackRelic3","PackCharm2","PackCharm3","DropSlot4","DropSlot7","DropSlot9","DropSlot11","DropSlot12","Card"]:
			var control = g.panel.find_child(id,true,false)
			assert(g.panel.get_global_rect().encloses(control.get_global_rect()))
	await drag(g,"PackItem1","DropSlot3")
	assert(g.satchel.weapon==0)
	for id in range(1,11):
		var slot = sheet.Wardrobe.slot_of(id)
		var source = "PackItem%d"%id if id<4 else ("PackRelic%d"%(id-4) if id<8 else "PackCharm%d"%(id-7))
		var target = "DropSlot%d"%slot
		await drag(g,source,target)
		assert(sheet.equipped(g)[slot]==id)
		await drag(g,target,"Stash")
		assert(sheet.equipped(g)==[0,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1])
		assert(g.health==71 and g.path.damage(false,0)==28 and g.path.damage(true,0)==42)
		assert(not g.hero.has_node("Leg1/Knee/BootStrap"))
	g.close()
	await process_frame
	assert(root.gui_get_focus_owner()==null)
	g.hero.position = g.satchel.SITES[0]
	g.view()
	await process_frame
	await process_frame
	var trade = g.buttons[KEY_E]
	assert("Commercia" in trade.text and trade.size.x==114)
	assert(not trade.get_global_rect().intersects(g.buttons[KEY_L].get_global_rect()))
	assert(trade.get_theme_font("font").get_string_size(trade.text,0,-1,trade.get_theme_font_size("font_size")).x<=100)
	g.action(KEY_E)
	var money: int = g.satchel.coins
	await drag(g,"TradeItem1","TradeItem2")
	assert(g.satchel.owned[1] and g.satchel.coins==money)
	await drag(g,"TradeItem1","SellTarget")
	assert(not g.satchel.owned[1] and g.satchel.coins==money+12)
	assert(not g.satchel.sell(g,0,1))
	assert(not g.satchel.sell(g,0,4))
	assert(not g.satchel.sell(g,1,2))
	g.satchel.wear(g,2)
	assert(not g.satchel.sell(g,0,2))
	g.hero.position = g.satchel.SITES[1]
	sheet.open(g,2,1)
	assert(not g.CharacterSheet.Folio.use(g,"TradeItem2"))
	await drag(g,"TradeItem3","SellTarget")
	assert(not g.satchel.owned[3] and g.satchel.coins==money+21)
	g.panel.find_child("TradeItem0",true,false).pressed.emit()
	assert(g.satchel.tonics==1)
	g.panel.find_child("SellTarget",true,false).pressed.emit()
	assert(g.satchel.tonics==0 and g.satchel.coins==money+25)
	g.satchel.fragments = 3
	sheet.open(g,2,1)
	await drag(g,"TradeSilver","SellTarget")
	assert(g.satchel.fragments==2 and g.satchel.coins==money+28)
	# Finds from the field can be sold too: plain ones at once, dear ones after
	# one more touch, those in use never.
	var before: int = money
	var purse: int = g.satchel.coins
	money = purse
	g.loot.owned[0] = 1
	g.loot.owned[6] = 1
	g.loot.owned[7] = 3
	g.loot.owned[10] = 1
	g.loot.worn[2] = 10
	sheet.open(g,2,1)
	await drag(g,"TradeItem100","SellTarget")
	assert(g.loot.owned[0]==0 and g.satchel.coins==money+5)
	assert(sheet.Folio.use(g,"TradeItem106"))
	assert(g.loot.owned[6]==0 and g.satchel.coins==money+10)
	assert(sheet.Folio.use(g,"TradeItem107"))
	assert(g.loot.owned[7]==3 and g.satchel.coins==money+10)
	g.panel.find_child("Act",true,false).pressed.emit()
	assert(g.loot.owned[7]==0 and g.satchel.coins==money+70)
	assert(not sheet.Folio.use(g,"TradeItem110") and not g.satchel.sell(g,1,110))
	assert(not g.satchel.sell(g,1,100) and not g.satchel.sell(g,1,100+g.loot.FINDS.size()) and not g.satchel.sell(g,2,110))
	# A window that changes size does not send the hero away from the counter.
	root.size = Vector2i(1500,720)
	for i in 4:
		await process_frame
	assert(g.panel.find_child("SellTarget",true,false))
	# The ragman of Senzavolto buys as well.
	g.hero.position = g.land.road.town.RAGMAN+Vector3(1.6,0,0)
	g.loot.owned[1] = 1
	g.land.road.town.shop(g)
	assert(sheet.Folio.use(g,"TradeItem101"))
	assert(g.loot.owned[1]==0 and g.satchel.coins==money+80 and g.panel.find_child("Ware0",true,false))
	g.satchel.coins = purse
	money = before
	g.loot.worn[2] = -1
	g.loot.owned[10] = 0
	assert(g.save())
	var data := ConfigFile.new()
	assert(data.load(g.file)==OK)
	var restored = preload("res://satchel.gd").new()
	restored.restore(data)
	assert(restored.owned==[true,false,true,false] and restored.tonics==0 and restored.coins==money+28 and restored.fragments==2)
	DirAccess.remove_absolute(g.file)
	g.free()
	await create_timer(.8).timeout
	print("PASS test_ui_layout")
	quit()
