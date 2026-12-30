extends SceneTree

func _initialize():
	run.call_deferred()

func start(file):
	var g = preload("res://world.tscn").instantiate()
	g.file = file
	root.add_child(g)
	g.set_physics_process(false)
	return g

# Tap an item or a slot, then the button on its card.
func act(g,id: String):
	g.panel.find_child(id,true,false).pressed.emit()
	g.panel.find_child("Act",true,false).pressed.emit()

func run():
	var file = "user://satchel-%d.cfg"%Time.get_ticks_usec()
	var g = start(file)
	var bag = g.satchel
	g.path.renown = 5
	g.path.choose("guerriero")
	g.battle_bar.refresh()
	assert("Livello 3" in g.battle_bar.notice)
	g.battle_bar.press(Vector2(160,77))
	for n in 2:
		assert(g.CharacterSheet.Folio.use(g,"Node1%d"%n))
	assert(g.path.talent(1,0)==1 and g.path.talent(1,1)==1 and g.path.available()==0)
	g.panel.find_child("Refund",true,false).pressed.emit()
	assert(g.echo_radius()==5.5 and g.path.available()==2)
	g.close()
	g.path.vocation = ""
	g.craft.sync(g)
	g.path.renown = 0
	g.seeking = 2
	for i in 2:
		g.hero.position = g.land.START if i==0 else g.land.PORT
		g.CharacterSheet.open(g,2)
		assert(g.CharacterSheet.Folio.use(g,"Trader%d"%i))
		assert(not g.panel and bag.destination==i)
		for step in 480:
			if bag.nearby(g)==i:
				break
			g.action(KEY_N)
			var p = g.hero.position
			g.hero.position = g.land.walkable(p,p+g.facing*.09)
		assert(bag.nearby(g)==i)
		g.view()
		assert(g.quest.ready_here and g.quest.keys==[KEY_E])
		g.action(KEY_E)
		assert(g.panel and bag.destination==-1 and g.seeking==2)
		g.close()
		assert(g.next_point()==g.land.CHESTS[1])
	g.hero.position = g.land.START
	g.seeking = 0
	g.land.ridge.tracked = true
	g.hero.position = g.land.PORT
	bag.track(g,1)
	assert(g.next_point()==Vector3(0,0,39))
	bag.track(g,1)
	assert(g.land.ridge.tracked and g.next_point().x==14)
	g.land.ridge.tracked = false
	g.hero.position = g.land.START
	bag.track(g,0)
	bag.track(g,0)
	assert(bag.destination==-1 and g.next_point()==g.land.MIRA)
	g.spirit = true
	g.refresh()
	assert(not bag.stalls[0].visible and not bag.stalls[1].visible)
	g.spirit = false
	g.refresh()
	for site in bag.SITES:
		assert(g.land.walkable(Vector3(0,0,site.z),site).distance_to(site)<.1)
	assert(bag.coins==24 and bag.tonics==1 and bag.weapon==0)
	assert(not bag.buy(g,0,1)) # No remote trading.
	g.hero.position = bag.SITES[0]
	g.action(KEY_E)
	assert(g.panel.find_child("Buy1",true,false)!=null)
	assert(g.CharacterSheet.Folio.use(g,"Buy1"))
	assert(bag.owned[1] and bag.coins==0)
	assert(not bag.buy(g,0,1) and not bag.buy(g,0,-1))
	assert(not bag.buy(g,1,0)) # Wrong merchant.
	bag.wear(g,1)
	assert(g.path.damage(false,0)==32)
	g.stage = 2
	g.save()
	assert(bag.coins==12)
	g.save()
	assert(bag.coins==12) # No repeat reward on saves.
	g.hero.position = bag.SITES[1]
	assert(bag.buy(g,1,0) and bag.tonics==2 and bag.coins==4)
	assert(not bag.buy(g,1,0)) # Insufficient funds.
	g.health = 60
	assert(bag.drink(g) and g.health==95 and bag.tonics==1)
	g.spirit = true
	assert(not bag.drink(g) and not bag.buy(g,1,0))
	g.spirit = false
	g.save()
	g.free()
	g = start(file)
	bag = g.satchel
	assert(bag.coins==4 and bag.tonics==1 and bag.weapon==1 and g.path.weapon==1)
	g.save()
	assert(bag.coins==4)
	bag.coins = 100
	g.hero.position = bag.SITES[0]
	assert(bag.buy(g,0,2) and bag.buy(g,0,3))
	bag.wear(g,2)
	assert(g.path.damage(true,2)==48)
	bag.wear(g,3)
	g.evade()
	assert(is_equal_approx(g.dash,1.15))
	g.cancel_motion()
	g.dash = 0
	g.CharacterSheet.open(g)
	var portrait = g.panel.find_child("Portrait",true,false)
	var preview = portrait.find_child("Preview",true,false)
	var yaw: float = g.hero.rotation.y
	var angle: float = preview.rotation.y
	var drag := InputEventMouseMotion.new()
	drag.button_mask = MOUSE_BUTTON_MASK_LEFT
	drag.relative = Vector2(65,0)
	portrait.gui_input.emit(drag)
	assert(not is_equal_approx(angle,preview.rotation.y) and yaw==g.hero.rotation.y)
	assert(preview.is_processing() and not g.hero.is_processing())
	assert(g.panel.find_child("Eco",true,false).text=="48")
	act(g,"DropSlot0")
	assert(bag.weapon==0 and g.path.weapon==0)
	act(g,"DropSlot3")
	assert(not bag.boots and not g.hero.has_node("Leg1/Knee/BootStrap"))
	act(g,"PackItem3")
	g.path.owned[0] = true
	g.path.owned[2] = true
	g.CharacterSheet.open(g)
	for item in [0,2]:
		act(g,"PackRelic%d"%item)
	assert(g.path.worn==[0,2])
	for slot in [1,2]:
		act(g,"DropSlot%d"%slot)
	assert(g.path.worn==[-1,-1])
	act(g,"PackItem1")
	assert(g.path.weapon==1 and g.satchel.weapon==1)
	assert(g.hero.get_node("Arm1/Elbow/HeldWeapon").get_child_count()==4)
	g.hero.position = bag.SITES[1]
	bag.coins = 100
	bag.tonics = 9
	assert(not bag.buy(g,1,0))
	assert(bag.sell(g,1,0) and bag.coins==104 and bag.tonics==8)
	bag.tonics = 0
	assert(not bag.sell(g,1,0))
	bag.tonics = 1
	g.save()
	g.free()
	g = start(file)
	bag = g.satchel
	assert(bag.boots and bag.weapon==1 and bag.coins==104 and bag.tonics==1)
	assert(g.hero.get_node("Leg1/Knee").has_node("BootStrap"))
	g.health = 90
	g.jump = .3
	assert(not bag.drink(g))
	g.cancel_motion()
	g.remaining = {-5:55}
	g.spawn()
	g.hero.position = Vector3(0,0,-5)
	# Close to an enemy one sip at a time, from the button on the field.
	bag.tonics = 3
	g.health = 40
	g.action(KEY_H)
	assert(g.health==75 and bag.tonics==2 and bag.wait==bag.THIRST)
	g.action(KEY_H)
	assert(g.health==75 and bag.tonics==2)
	g.battle_bar.tick(bag.THIRST)
	assert(bag.drink(g) and g.health==100 and bag.tonics==1)
	g.battle_bar.tick(bag.THIRST)
	assert(not bag.drink(g) and "massimo" in bag.refusal(g))
	g.free()
	var old := ConfigFile.new()
	var legacy = preload("res://satchel.gd").new()
	legacy.restore(old)
	assert(legacy.coins==24 and legacy.tonics==1)
	old.set_value("satchel","owned",[true,false,false,false])
	old.set_value("satchel","weapon",2)
	old.set_value("satchel","coins","invalid")
	legacy.restore(old)
	assert(legacy.weapon==0 and legacy.coins==24)
	# Pre-commission saves already past the guardians qualify for both jobs.
	old.set_value("hero","stage",2)
	assert(old.save(file)==OK)
	g = start(file)
	bag = g.satchel
	assert(bag.has_trophy(g,0) and bag.has_trophy(g,1))
	assert(bag.fragments==5 and not bag.wear_ring(g,3))
	assert(bag.wear_ring(g,0) and g.path.damage(false,2)==30)
	g.action(KEY_O)
	assert(g.panel.find_child("Ring3",true,false)==null)
	act(g,"Ring1")
	# The free hand takes the second ring. The same ring cannot be worn twice.
	assert(bag.ring==0 and bag.ring2==1)
	assert(g.path.damage(true,2)==47 and g.path.damage(false,2)==30)
	assert(bag.wear_ring(g,1) and bag.ring==1 and bag.ring2==0)
	assert(bag.wear_ring(g,-1,true) and bag.ring==1 and g.path.bears(1) and not g.path.bears(0))
	g.close()
	assert(g.satchel.actors[0].get_node("QuestSign").text=="?")
	assert(not bag.deliver(g,0))
	g.hero.position = bag.SITES[0]
	assert(not bag.deliver(g,1))
	assert(not bag.forge(g))
	g.CharacterSheet.open(g,2,0)
	var balance: int = bag.coins
	var fame: int = g.path.renown
	assert(g.CharacterSheet.Folio.use(g,"DeliverTrophy"))
	assert(bag.coins==balance+16 and g.path.renown==fame+1)
	assert(not bag.deliver(g,0) and not bag.has_trophy(g,0))
	g.view()
	assert(not g.satchel.actors[0].get_node("QuestSign").visible)
	g.free()
	g = start(file)
	bag = g.satchel
	assert(bag.delivered==1 and not bag.has_trophy(g,0) and bag.has_trophy(g,1))
	assert(bag.ring==1 and g.path.ring==1 and bag.fragments==5)
	g.hero.position = bag.SITES[1]
	g.jump = .2
	assert(not bag.deliver(g,1))
	g.cancel_motion()
	assert(bag.deliver(g,1) and bag.coins==balance+32 and g.path.renown==fame+2)
	assert(not bag.deliver(g,1))
	g.CharacterSheet.open(g,2)
	assert(g.CharacterSheet.Folio.use(g,"Forge"))
	assert(bag.forged and bag.fragments==2 and not bag.forge(g))
	# Gloves, trousers and earrings are always on the two counters.
	bag.coins = 200
	assert(not bag.acquire(g,0,15) and bag.acquire(g,1,23) and bag.coins==186 and g.loot.worn[5]==23)
	assert(not bag.acquire(g,1,23))
	g.hero.position = bag.SITES[0]
	g.CharacterSheet.open(g,2,0)
	assert(g.CharacterSheet.Folio.use(g,"BuyFind19") and g.loot.worn[4]==19 and bag.coins==172)
	g.loot.wear(g,23)
	# The free hand takes the new ring, unless a hand was touched first.
	g.CharacterSheet.open(g)
	act(g,"Ring5")
	assert(bag.ring==1 and bag.ring2==5 and g.path.damage(false,2)==31 and g.path.damage(true,2)==53)
	act(g,"DropSlot5")
	assert(bag.ring==-1 and bag.ring2==5)
	act(g,"DropSlot12")
	act(g,"Ring5")
	assert(g.path.damage(false,2)==31 and g.path.damage(true,2)==48)
	g.free()
	g = start(file)
	bag = g.satchel
	assert(bag.forged and bag.fragments==2 and g.path.ring==5)
	g.descent.level = 1
	bag.collect(g,-30)
	assert(bag.fragments==2)
	g.free()
	DirAccess.remove_absolute(file)
	await create_timer(.8).timeout
	print("PASS satchel")
	quit()
