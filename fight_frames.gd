extends "res://war_hud.gd"

# The ordered screen of a fight, as in World of Warcraft: everything has one
# place and never moves. Above at the left one's own portrait, the enemy beside
# it with what he is casting, the companions in a column below. Above at the
# right the map, and the effects with their time. At the foot the slots
# (spell_bars.gd) and, on the computer, what has happened. In the middle only
# names, thin bars of life and few numbers: no advice, no sentence.
# Classes that do not use it yet keep war_hud.gd.
const Faces = preload("res://faces.gd")
const Bars = preload("res://spell_bars.gd")
const PLATE := Color("140e0ad9")
const EDGE := Color("6d5430")
const GREEN := Color("4fb85c")
var faces := Faces.new()
var bars := Bars.new()
var log_ := []
var told := ""
var singing := {}
var was := -1

func setup(game):
	super.setup(game)
	add_child(faces)
	bars.setup(g)

func neat() -> bool: return g.duel.neat(g)
func phone() -> bool: return g.skin.arranged==1

# -------------------------------------------------------------- what happened

func tell(text: String,tint: String):
	log_.append([text,Color(tint)])
	if log_.size()>30: log_.pop_front()

func dealt(foe,damage: int,who: int):
	if damage<=0 or not neat(): return
	var band: Array = g.duel.band()
	tell(("Colpisci %s: %d" if who<=0 or who>band.size() else band[who-1].name_+" colpisce %s: %d")%[g.encounter.known(g,foe),damage],"ffd9a0" if who<=0 else "cfe0b8")

func taken_(foe,damage: int):
	if damage>0 and neat(): tell("%s ti colpisce: %d"%[g.encounter.known(g,foe),damage],"ff9a86")

func listen():
	if was>=0 and g.health-was>=3: tell("Recuperi %d vita"%(g.health-was),"a6e8a8")
	was = g.health
	var now := {}
	for f in g.foes.values():
		if f.wind>0. and g.duel.engaged(g,f):
			now[f.key] = true
			if not singing.has(f.key): tell("%s prepara %s"%[g.encounter.known(g,f),f.verse()],"d0b8ff")
	singing = now
	var said: String = g.note.text
	if said!=told:
		told = said
		if g.duel.fighting and said and said!=g.duel.refused_: tell(said,"a8dcd0")
	if g.battle_bar.notice_time>2.9 and (not log_ or log_[-1][0]!=g.battle_bar.notice): tell(g.battle_bar.notice,"ffe5a0")

func _process(dt):
	super._process(dt)
	if visible and neat(): listen()

# ------------------------------------------------------------------- the plan

func _draw():
	if not g: return
	if not neat():
		super._draw()
		return
	taken.clear()
	frames.clear()
	orders.clear()
	head = Rect2()
	leader = null
	auras.turn()
	var tel := phone()
	var left: float = 14.+(g.deck.margin.x if tel else 0.)
	var chosen = g.battle_bar.current()
	# The notice has its place first: no name ends under it.
	urgent = find_urgent()
	bell = bell_of(left) if urgent else Rect2()
	if urgent: taken.append(bell.grow(3.))
	for f in g.foes.values(): name_plate(f,f==chosen)
	var k := 1.28 if tel else 1.1
	mine(Vector2(left,10.),k)
	if chosen: enemy(chosen,Vector2(left+(244. if tel else 222.),10.),k)
	var at := Vector2(left,98. if tel else 88.)
	var small := 1. if tel else .84
	var list: Array = g.duel.band()
	for i in list.size():
		friend(list[i],i+1,at,small)
		at.y += 58.*small+4.
	for m in company_(): at.y = servant(m,at,small)
	g.duel.below = at.y
	gifts()
	if not tel and g.duel.shows("diario"): chronicle()
	lance()
	if urgent: alarm()
	elif g.duel.refused_wait>0. and g.duel.refused_:
		letters(BOLD,Vector2(size.x*.5-300.,100. if not tel else 84.),g.duel.refused_.get_slice(" • ",0),600.,big(18,25),Color(1.,.35,.28,minf(1.,g.duel.refused_wait*2.)))

func tap_width(text: String,pixels: int,room: float) -> int:
	while pixels>9 and BOLD.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels).x>room: pixels -= 1
	return pixels

# A portrait with its plate: name, life, and what one pays with.
func portrait(at: Vector2,k: float,id: String,body: Node3D,symbol: String,rim: Color,flip:=false):
	var r := 27.*k
	var mid := at+Vector2(r,r)
	Rounds.disc(self,mid+Vector2(0,1.5),r+2.,Color(0,0,0,.6))
	var face: Texture2D = faces.of(id,body) if body else null
	if face:
		draw_texture_rect(face,Rect2(mid-Vector2(r,r),Vector2(r,r)*2.),false)
	else:
		Rounds.disc(self,mid,r,Color("2b211b"))
		draw_texture_rect_region(Emblem.SHEET,Rect2(mid-Vector2(r,r)*.62,Vector2(r,r)*1.24),Emblem.piece(symbol),rim.lightened(.3))
	Rounds.ring(self,mid,r,3.2*k,Color("1a120a"))
	Rounds.ring(self,mid,r,2.*k,rim)

func badge(mid: Vector2,k: float,text: String,rim: Color):
	Rounds.disc(self,mid,9.5*k,rim)
	Rounds.disc(self,mid,8.2*k,Color("1a120a"))
	letters(BOLD,mid+Vector2(-20.,4.*k),text,40.,int(11*k),Color("f6ead0"))

func line_(box: Rect2,part: float,tint: Color,text:="",pixels:=0):
	draw_rect(box.grow(1.),Color("3d2e1c"))
	draw_rect(box,Color("0a0706"))
	var full := box
	full.size.x *= clampf(part,0.,1.)
	if full.size.x>.5: Rounds.fall(self,full,tint)
	if text: letters(BOLD,Vector2(box.position.x,box.get_center().y+pixels*.34),text,box.size.x,pixels,Color("ffffff"))

func board(at: Vector2,k: float,flip: bool) -> Rect2:
	var box := Rect2(at+Vector2(0. if flip else 46.*k,6.*k),Vector2(144.*k,45.*k))
	draw_rect(box,PLATE)
	Rounds.frame(self,box,EDGE,1.)
	return box

func mine(at: Vector2,k: float):
	var box := board(at,k,false)
	var inner := box.position+Vector2(13.*k,0)
	var wide := 125.*k
	var d = g.duel
	var title: String = g.path.trade()
	letters(BOLD,inner+Vector2(0,13.*k),title,wide,tap_width(title,int(13*k),wide),Color("ffe9c0"),HORIZONTAL_ALIGNMENT_LEFT)
	line_(Rect2(inner+Vector2(0,17.*k),Vector2(wide,14.*k)),g.skin.shown_life,GREEN if g.health>35 else RED,"%d%s / 100"%[g.health,"  +%d"%int(d.shell) if d.shell>=1. else ""],int(11*k))
	if d.shell>=1.:
		draw_rect(Rect2(inner+Vector2(0,17.*k),Vector2(wide*minf(1.,d.shell/100.),3.*k)),Color(.9,.96,1.,.85))
	line_(Rect2(inner+Vector2(0,33.5*k),Vector2(wide,8.*k)),d.amount(g)/d.brim(g),Color(d.res(g)[2]),"%d"%int(d.amount(g)),int(9*k))
	portrait(at,k,"io"+str([g.path.vocation,g.path.origin,g.loot.worn,g.satchel.weapon]),g.hero,"shield",Color("c79b5c"))
	badge(at+Vector2(46.,46.)*k,k,str(g.path.level()),Color("c79b5c"))
	if d.fighting:
		Rounds.ring(self,at+Vector2(27.,27.)*k,30.*k,1.6*k,Color(1.,.3,.2,.55+.25*sin(clock*3.)))

func enemy(f,at: Vector2,k: float):
	var box := board(at,k,true)
	var d = g.duel
	head = Rect2(at,Vector2(192.,54.)*k)
	var inner := box.position+Vector2(6.*k,0)
	var wide := 125.*k
	var title: String = g.encounter.known(g,f)
	letters(BOLD,inner+Vector2(0,13.*k),title,wide,tap_width(title,int(13*k),wide),Color("ffb8a0"),HORIZONTAL_ALIGNMENT_LEFT)
	var part: float = float(g.remaining[f.key])/g.encounter.full(g,f)
	line_(Rect2(inner+Vector2(0,17.*k),Vector2(wide,14.*k)),part,Color("c83a30"),"%d%%"%ceili(part*100.),int(11*k))
	var mark: Array = d.heart.brand(f) if d.heart else []
	if mark: line_(Rect2(inner+Vector2(0,33.5*k),Vector2(wide,8.*k)),mark[0],Color(mark[1]),mark[2] if mark[2]!="Equilibrio" else "",int(9*k))
	portrait(at+Vector2(138.,0)*k,k,"%s %s %d"%[title,f.actor.name,f.key],f.actor,"skull",Color("c0503c"),true)
	badge(at+Vector2(146.,46.)*k,k,str(maxi(1,g.Ranks.shown(g,f))),Color("c0503c"))
	var y := box.end.y+5.*k
	if f.wind>0.:
		var low := Rect2(Vector2(at.x,y),Vector2(144.*k,15.*k))
		var tint := GOLD if f.singing() and not f.firm else (GREY if f.firm and f.singing() else Color("ff7a3c"))
		line_(low,1.-f.wind/f.duration,tint.darkened(.15))
		if d.path_of(g)=="guerriero" and not f.singing() and f.duration>0.:
			# The moment to parry, at the end of the bar.
			var w: float = low.size.x*clampf(d.heart.wide()/f.duration,0.,1.)
			draw_rect(Rect2(low.end.x-w,low.position.y,w,low.size.y),Color(1,1,1,.3))
		letters(BOLD,Vector2(low.position.x+5.,low.end.y-4.*k),f.verse(),low.size.x-34.*k,tap_width(f.verse(),int(11*k),low.size.x-36.*k),Color("fff6e0"),HORIZONTAL_ALIGNMENT_LEFT)
		letters(BOLD,Vector2(low.position.x,low.end.y-4.*k),("%.1f"%f.wind).replace(".",","),low.size.x-5.,int(11*k),Color("fff6e0"),HORIZONTAL_ALIGNMENT_RIGHT)
		y += 20.*k
	row_of(auras.on_foe(f,f.wind>0.),Vector2(at.x,y),18.*k,6 if d.shows("effetti") else 3,false)

# ---------------------------------------------- the servants of a Necromancer

func company_() -> Array:
	var h = g.duel.heart
	return h.servants() if h and g.duel.path_of(g)=="negromante" and h.lean() else []

func servant(m: Dictionary,at: Vector2,k: float) -> float:
	var d = g.duel
	var id: String = m.id.trim_prefix("s_")
	var kind: Array = d.heart.KINDS[id]
	var box := Rect2(at+Vector2(0,4.*k),Vector2(190.*k,36.*k))
	var part: float = clampf(m.hp/m.max,0.,1.)
	var low := part<.35
	draw_rect(box,PLATE)
	Rounds.frame(self,box,EDGE if not low else Color(1.,.25,.2),1. if not low else 2.)
	Bars.Icons.put(self,id,kind[1],Color(kind[2]),Rect2(box.position+Vector2(3.,3.)*k,Vector2(30.,30.)*k))
	var inner := box.position+Vector2(38.*k,0)
	letters(BOLD,inner+Vector2(0,14.*k),kind[0],148.*k,maxi(11,int(13*k)),Color("d8f0e0") if not low else Color("ffb0a0"),HORIZONTAL_ALIGNMENT_LEFT)
	# How many of them are looking at him.
	var many: int = g.foes.values().filter(func(f): return d.engaged(g,f) and d.Rules.quarry(g,f)==d.Rules.SERVANT+m.n).size()
	if many: letters(BOLD,inner+Vector2(0,14.*k),"su di lui: %d"%many,146.*k,maxi(10,int(11*k)),Color("ffb074"),HORIZONTAL_ALIGNMENT_RIGHT)
	line_(Rect2(inner+Vector2(0,18.*k),Vector2(146.*k,13.*k)),part,GREEN if not low else RED,"%d / %d"%[ceili(m.hp),int(m.max)],maxi(10,int(11*k)))
	return at.y+44.*k

# ------------------------------------------- the one thing that cannot wait

# [words, ability that answers, colour, part of the time left].
# Never more than one: what hurts most and can still be answered comes first.
var urgent := []
var calling_
var bell := Rect2()
const ANSWERS := {"guerriero":["parata","guardia"],"mago":["specchio"],"negromante":["cerchia"]}

func answer_() -> String:
	var d = g.duel
	for id in ANSWERS[d.path_of(g)]:
		var key: int = d.art_key(id,g)
		if key and d.known(g,key) and d.waits(g,key)<.3: return id
	return ""

func find_urgent() -> Array:
	var d = g.duel
	if not d.fighting: return []
	var chosen = g.battle_bar.current()
	var free: bool = g.parry_wait<=.3 and d.known(g,KEY_V)
	var best := []
	var most := 0.
	for f in g.foes.values():
		if f.wind<=0. or not f.weave or not d.engaged(g,f): continue
		var plan: Array = f.plan_
		var on_me: bool = plan[d.Rules.HURT]>=1.2 and f.on==0
		var open: bool = f.singing() and not f.firm and g.near(f.actor.position,d.voice(g))
		var row := []
		var worth_ := 0.
		if free and open and f.weave in d.WORTH:
			worth_ = 5.
			row = ["Interrompi: %s"%f.verse() if f==chosen else "Interrompi %s: %s"%[f.title,f.verse()],"interrompi",Color("ffd45a")]
		elif on_me:
			var id := answer_()
			worth_ = 4.
			if id=="parata":
				# A parry too early stops nothing: first get ready, then the word.
				var now_: bool = f.wind<=d.heart.wide()
				row = ["Parata adesso!" if now_ else "%s: tieni pronta Parata"%f.verse(),id,Color("ffd45a") if now_ else Color("ff7a3c")]
			else: row = ["%s: %s"%[d.label(g,d.art_key(id,g)),f.verse()] if id else "%s su di te"%f.verse(),id,Color("ff7a3c")]
		if worth_>most:
			most = worth_
			best = row+[f.wind/maxf(.1,f.duration)]
			calling_ = f
	if best: return best
	if chosen and d.Rules.held(chosen,"difeso")>.5 and g.foes.values().any(func(o): return o!=chosen and d.engaged(g,o)):
		return ["Scudo spirituale: colpisci un altro","",Color("ffe08a"),d.Rules.held(chosen,"difeso")/d.Rules.AEGIS_TIME]
	if d.path_of(g)=="negromante" and d.heart.lean() and d.known(g,d.art_key("guardiano",g)) and d.heart.servants("guardiano").is_empty():
		return ["Il Guardiano è caduto: evocalo" if d.amount(g)>=25. else "Il Guardiano è caduto: tieni l’Essenza","guardiano",Color("ff8a70"),d.amount(g)/25.]
	for m in company_():
		if m.id=="s_guardiano" and m.hp<m.max*.35:
			var mends: bool = d.known(g,KEY_6) and d.Lore.rest(g,KEY_6)<=0.
			return ["Guardiano in pericolo"+(": Ricuci le ossa" if mends else ""),"arte1" if mends else "",Color("ff8a70"),m.hp/m.max]
	return []

# In the sky, beside the portrait of the chosen enemy, far from the heads.
func bell_of(left: float) -> Rect2:
	var tel := phone()
	var tall := 46. if tel else 38.
	var wide: float = BOLD.get_string_size(urgent[0],HORIZONTAL_ALIGNMENT_LEFT,-1,24 if tel else 20).x+(tall+16. if urgent[1] else 26.)
	return Rect2(maxf(size.x*.5-wide*.5,left+(490. if tel else 438.)),14. if tel else 50.,wide,tall)

func alarm():
	var tel := phone()
	var pixels := 24 if tel else 20
	var box := bell
	var tall := box.size.y
	var wide := box.size.x
	var tint: Color = urgent[2]
	draw_rect(box,Color(.06,.04,.03,.9))
	Rounds.frame(self,box,tint,2.5)
	draw_rect(Rect2(box.position.x+3.,box.end.y-6.,(box.size.x-6.)*clampf(urgent[3],0.,1.),4.),tint)
	var x := box.position.x+12.
	if urgent[1]:
		var look: Array = bars.face(urgent[1])
		Bars.Icons.put(self,look[0],look[1],look[2],Rect2(box.position+Vector2(4.,3.),Vector2.ONE*(tall-11.)))
		x = box.position.x+tall+2.
	letters(BOLD,Vector2(x,box.position.y+tall*.5+pixels*.24),urgent[0],wide,pixels,Color("fff6e0"),HORIZONTAL_ALIGNMENT_LEFT)

func friend(m,i: int,at: Vector2,k: float):
	var box := board(at,k,false)
	frames.append([Rect2(at,Vector2(192.,54.)*k),i])
	var inner := box.position+Vector2(13.*k,0)
	var wide := 125.*k
	var d = g.duel
	letters(BOLD,inner+Vector2(0,13.*k),m.name_+(" • a terra" if m.down() else ""),wide,maxi(11,int(13*k)),RED if m.down() else Color(m.TINTS[m.role]).lightened(.45),HORIZONTAL_ALIGNMENT_LEFT)
	line_(Rect2(inner+Vector2(0,17.*k),Vector2(wide,14.*k)),m.life/m.FULL,GREEN if m.life>m.FULL*.4 else RED,"%d%%"%ceili(m.life/m.FULL*100.),maxi(9,int(11*k)))
	line_(Rect2(inner+Vector2(0,33.5*k),Vector2(wide,7.*k)),m.mana/m.MANA if m.role==m.HEALER else 1.,Color("4a7fd0") if m.role==m.HEALER else Color("d8b54a"))
	portrait(at,k,m.id,m.body,"account-group",Color("c79b5c"))
	if d.friend_==i: Rounds.frame(self,box.grow(1.),GOLD,1.6)
	if g.foes.values().any(func(f): return d.engaged(g,f) and d.Rules.quarry(g,f)==i):
		draw_rect(Rect2(Vector2(box.end.x-3.,box.position.y),Vector2(3.,box.size.y)),RED)

func row_of(list: Array,at: Vector2,side: float,many: int,back: bool):
	for i in mini(list.size(),many):
		var e: Dictionary = list[i]
		var box := Rect2(at+Vector2((-side if back else 0.)+(-1. if back else 1.)*i*(side+5.),0),Vector2(side,side))
		token(box,e)
		if e.n: letters(BOLD,Vector2(box.position.x,box.end.y-1.),str(e.n),side,int(side*.5),Color.WHITE,HORIZONTAL_ALIGNMENT_RIGHT)
		if e.left>=0.: letters(BOLD,Vector2(box.position.x-10.,box.end.y+side*.52),"%d"%ceili(e.left) if e.left<60. else "%dm"%ceili(e.left/60.),side+20.,maxi(10,int(side*.48)),hour(e))

# What stands on the hero, from the map towards the middle, what harms first.
func gifts():
	var list: Array = auras.on_hero()
	list = list.filter(func(e): return e.bad)+(list.filter(func(e): return not e.bad) if g.duel.shows("effetti") else [])
	var tel := phone()
	row_of(list,Vector2(size.x-(164. if not tel else 160.+g.deck.margin.y),12. if not tel else 92.),30. if tel else 25.,8,true)

func chronicle():
	var tall := 17.
	var box := Rect2(14.,size.y-12.-5*tall-10.,minf(244.,bars.field().position.x-28.),5*tall+10.)
	if log_.is_empty() or box.size.x<150.: return
	draw_rect(box,Color(.04,.027,.023,.5))
	for i in mini(5,log_.size()):
		var one: Array = log_[log_.size()-1-i]
		letters(BOLD,Vector2(box.position.x+7.,box.end.y-9.-i*tall),one[0],box.size.x-14.,13,one[1],HORIZONTAL_ALIGNMENT_LEFT)

# Over the slots: what the class has in hand, and what is being cast.
func lance():
	var d = g.duel
	var f: Rect2 = bars.field()
	if bars.book or not f.size.x: return
	var at := Vector2(f.position.x+f.size.x*.5-120.,f.position.y-4.)
	var tall := 0.
	if d.path_of(g)!="guerriero" and company_().is_empty() and vital(): tall = soul(at,240.)
	if d.casting.is_empty(): return
	var part: float = d.casting.left/d.casting.time
	if not d.casting.get("channel",false): part = 1.-part
	var box := Rect2(Vector2(at.x,f.position.y-tall-big(32,36)),Vector2(240.,big(18,22)))
	line_(box,part,tint_of(d.casting.key).darkened(.1))
	letters(BOLD,Vector2(box.position.x+8.,box.end.y-5.),d.Lore.title(g,d.casting.key),180.,big(14,18),Color("fff3d8"),HORIZONTAL_ALIGNMENT_LEFT)
	letters(BOLD,Vector2(box.position.x,box.end.y-5.),("%.1f"%maxf(0.,d.casting.left)).replace(".",","),232.,big(14,18),Color("fff3d8"),HORIZONTAL_ALIGNMENT_RIGHT)

# A name and a thin life over every head, and the bar of who is casting.
func name_plate(f,chosen: bool):
	if not f.actor.visible or not g.near(f.actor.position,28.): return
	# While one fights, who has not noticed is no part of the picture.
	if g.duel.fighting and not chosen and not g.duel.engaged(g,f): return
	var top: Vector3 = f.actor.global_position+Vector3.UP*2.2*f.actor.scale.y
	if not g.camera.is_position_in_frustum(top): return
	var at: Vector2 = g.camera.unproject_position(top)
	var pixels := big(14,19)
	var wide := float(big(66,88))
	var here: bool = g.duel.engaged(g,f)
	var tall := float(big(26,34))
	at.y = maxf(at.y,84.)
	at.y += settle(Rect2(at.x-wide*.5-8.,at.y-tall,wide+16.,tall+(14. if f.wind>0. else 0.)),70.)
	letters(BOLD,Vector2(at.x-130.,at.y-8.),g.encounter.known(g,f),260.,pixels,Color("ffe07a") if chosen else Color("ffb8a0"))
	if here or chosen:
		var life: float = float(g.remaining[f.key])/g.encounter.full(g,f)
		if chosen: draw_rect(Rect2(at.x-wide*.5,at.y-3.,wide,big(6,8)).grow(2.),Color("ffe07a"))
		line_(Rect2(at.x-wide*.5,at.y-3.,wide,big(6,8)),life,Color("d0443a"))
	if f.wind>0. and here and not chosen:
		var box := Rect2(at.x-wide*.5,at.y+float(big(7,9)),wide,big(8,11))
		line_(box,1.-f.wind/f.duration,GOLD if f.singing() and not f.firm else (GREY if f.singing() else Color("ff7a3c")))

func touched(point: Vector2,finger:=false) -> bool:
	if not visible or g.panel or not neat(): return super.touched(point,finger)
	if bell.has_point(point) and urgent and urgent[1]:
		# The notice is a key as well: the first touch chooses who is casting, the
		# next one answers.
		g.action(bars.key_of(urgent[1])) if not urgent[1].begins_with("arte") else g.battle_bar.activate(4+int(urgent[1].trim_prefix("arte")))
		return true
	if finger and phone() and head.has_point(point):
		g.battle_bar.cycle()
		return true
	for f in frames:
		if f[0].has_point(point):
			g.duel.friend_ = -1 if g.duel.friend_==f[1] else f[1]
			return true
	return false

# Words stand in the list of what happened, not over the heads.
func float_text(actor: Node3D,text: String,tint: Color):
	if not neat():
		super.float_text(actor,text,tint)
	elif text=="Sbilanciato!": tell("Il nemico ha perso l’equilibrio","ffe07a")
