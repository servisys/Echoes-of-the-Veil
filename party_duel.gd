extends "res://duel.gd"

# The slow fight on the screen of a member of a group. The host decides
# (party_fight.gd); here its numbers are put where the bars, the thumb controls
# and the advice of duel_lore.gd read them, so a group fights with the same
# picture as the journey alone.
const Sentinel = preload("res://sentinel.gd")
var foe := Sentinel.new()
var last := 0

# Stands where the squire of the healer would: the companion worse off.
class Friend:
	var name_ := ""
	var life := 100.
	var body: Node3D
	var here := false
	var hurt := 0.
	func up() -> bool: return life>0.

func open_group(g):
	start(g)
	on = false
	g.path = preload("res://party_path.gd").new()
	g.craft = preload("res://party_craft.gd").new()

func known(g,key: int) -> bool:
	return g.path.job>=0 or not (COST.has(key) or key in [KEY_H,KEY_U])

func learnt(_g,_key: int) -> bool:
	return false

func lost_touch(g):
	on = false
	fighting = false
	foe.vanish()
	g.foes.clear()
	g.battle_bar.clear()

func read(g,group,me: Dictionary,row: Array):
	on = true
	foe.read(row)
	g.path.read(me)
	g.craft.read(g,me)
	g.health = me.hp
	g.strike = me.strike
	g.echo = me.echo
	g.dash = me.dash
	g.jump = me.jump
	g.roll = me.roll
	g.facing = me.face
	if group.boss>0 and not is_instance_valid(foe.actor):
		foe.appear(g.land)
	if group.boss>0:
		g.foes[foe.key] = foe
		g.remaining[foe.key] = group.boss
	else:
		g.foes.erase(foe.key)
	fighting = false
	advised = 0
	reason = ""
	if not me.has("duel"):
		return
	var d: Dictionary = me.duel
	energy = d.energy
	gcd = d.gcd
	swing = d.swing
	shell = d.shell
	lasting = d.lasting
	foe.fading = d.fading
	g.riposte = d.riposte
	g.parry_wait = d.parry
	g.satchel.tonics = d.tonics
	g.satchel.wait = d.thirst
	g.arts.blood = d.blood
	g.arts.power = d.power
	g.arts.left = d.left
	foe.cracks = d.cracks
	fighting = d.war and group.boss>0
	casting = {"key":d.casting[0],"left":d.casting[1],"time":d.casting[2]} if d.casting else {}
	ahead = role(g).role=="Tank"
	friend(g,group)
	price(g)
	if g.foes.has(foe.key) and (fighting or g.near(foe.at,18.)):
		g.battle_bar.selected = foe.actor.get_instance_id()
	elif g.battle_bar.selected:
		g.battle_bar.clear()

func friend(g,group):
	mate = null
	for seat in group.players:
		var p: Dictionary = group.players[seat]
		if seat==group.slot or p.pos.distance_to(g.hero.position)>24.:
			continue
		if not mate or p.hp<mate.life:
			mate = Friend.new()
			mate.name_ = group.called(seat)
			mate.life = float(p.hp)
			mate.body = group.actors.get(seat)

# Between one picture and the next the clocks run on by themselves.
func pass_time(g,dt: float):
	if not on:
		return
	for key in ["gcd","swing"]:
		set(key,maxf(0.,get(key)-dt))
	if casting:
		casting.left = maxf(0.,casting.left-dt)
	if foe.wind>0. and foe.root<=0.:
		foe.wind = maxf(.001,foe.wind-dt)
	foe.draw(g.land,dt)
	counsel(g)
	var f = g.battle_bar.current()
	if f and fighting:
		follow(g,f,dt)

# What has happened since the last picture, once each.
func tell(g,group,events: Array):
	for e in events:
		if e[0]<=last:
			continue
		last = e[0]
		var mine: bool = e[1]==group.slot
		var actor = group.actors.get(e[1])
		if actor==null:
			continue
		match e[3]:
			"auto","heavy","echo","art":
				if not is_instance_valid(foe.actor):
					continue
				if mine:
					g.impact.number(g.land,foe.actor,e[2],e[4])
				if e[3]!="art" and mine:
					g.heft.contact(g,foe.actor,e[4] or e[3]=="heavy",e[3]=="echo",Color(g.impact.COLORS[g.path.job] if e[3]=="echo" else "ffbc67"),false)
				else:
					g.heft.flash(foe.actor,Color(1.,.76,.55,.3))
				foe.actor.recoil = .3
				if e[3]=="echo" and e[4]:
					g.heft.star(g.land,foe.at+Vector3.UP*1.4,Color("ffb04a"),4.)
					Foley.at(g.land,foe.at,"deep",0.,.9)
			"spezza":
				actor.brace = .32
				g.impact.sparks(g.land,foe.at+Vector3.UP*.3,Color("ffe09c"))
				g.heft.star(g.land,foe.at+Vector3.UP*1.5,Color("ffe09c"),2.6)
				Foley.at(g.land,foe.at,"parry",0.,.9)
			"soffio":
				var wisp: Node3D = g.arts.wisp(g,foe.at+Vector3.UP*1.8,Color("9fc4ff"),.5)
				var tween := wisp.create_tween()
				tween.tween_property(wisp,"position",actor.position+Vector3.UP*1.1,.16)
				tween.tween_callback(wisp.queue_free)
			"lieve":
				if mine:
					graze(g)
			"ferita":
				actor.recoil = .3
				if mine:
					g.heft.wound(g,foe.at)
					g.skin.wound = 1.
					g.impact.play(g.land,1)
			"caduto":
				if mine:
					g.say("Sei caduto • Ti rialzi al borgo")

# The Sentinel falls where it stands, and another body rises later.
func felled(g):
	if is_instance_valid(foe.actor):
		g.impact.defeat(foe.actor)
	foe.actor = null
	foe.vanish()
	g.foes.erase(foe.key)
	g.battle_bar.clear()

# The page that explains this way of fighting, from the menu of the group.
func explain(g):
	var keys := [KEY_J,KEY_K,KEY_V,KEY_L,KEY_H]
	for key in Lore.CRAFTS:
		if g.buttons[key].visible:
			keys.append(key)
	hud.teach("COME SI COMBATTE",keys,Lore.intro(g))
