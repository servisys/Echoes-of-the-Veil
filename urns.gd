extends RefCounted

# Local coordinates. The two bridges meet again behind the chasm.
const SLABS := [Rect2(-9,-1,18,4),Rect2(-2,3,4,4),Rect2(-9,-5,4,4),Rect2(5,-5,4,4),Rect2(-9,-9,18,4)]
var blessing := 0
var flames := {}
var passage := false
var urns := {}
var vault: Node3D

func beyond(p: Vector3) -> bool:
	return passage and -blessing*p.x>8.

func trap(g,previous: Vector3):
	var p: Vector3 = g.hero.position-g.descent.CENTER
	if not beyond(p):
		return
	var before := absf(previous.x-g.descent.CENTER.x)
	var after := absf(p.x)
	if minf(before,after)>12.5 or maxf(before,after)<11.5:
		return
	if not preload("res://movement.gd").over_ring(g.jump):
		g.hero.position = g.descent.CENTER+Vector3(-blessing*9.,0,1)
		g.cancel_motion()
		g.impact.sparks(g.land,g.hero.position,Color("ff554d"))
		g.say("Spine • Salta prima della fascia rossa")

func at_urn(p: Vector3) -> bool:
	return blessing!=0 and p.distance_to(Vector3(-blessing*7.7,0,1))<=1.9

func inside(p: Vector3) -> bool:
	if beyond(p):
		return absf(p.x)<18. and absf(p.z-1.)<(2.35 if absf(p.x)>14. else 1.24)
	if absf(p.x)>8. or p.z< -8.2:
		return false
	for slab in SLABS:
		if slab.has_point(Vector2(p.x,p.z)):
			return true
	return false

func walk(p: Vector3,delta: Vector3) -> Vector3:
	var x := Vector3.RIGHT*delta.x
	var z := Vector3.BACK*delta.z
	if inside(p+x):
		p += x
	if inside(p+z):
		p += z
	return p

func target(p: Vector3) -> Vector3:
	if passage and (beyond(p) or at_urn(p)):
		return Vector3(-blessing*16.,0,1)
	var side := 7. if p.x>0 else -7.
	if p.z>2.5 and absf(p.x)<2.:
		return Vector3.BACK
	if p.z<-5.5:
		if blessing:
			return Vector3.FORWARD*7.
		if absf(p.x)<5.4:
			return Vector3(side,0,-7)
	if blessing and (p.z<-1. or absf(p.x)>=5.4):
		return Vector3(side,0,-7)
	return Vector3(signf(side)*7.7,0,1)

func title(side: int) -> String:
	return "Brace • +5 danni in mischia" if side<0 else "Brina • +12 danni Eco"

func guide(g):
	var p: Vector3 = g.hero.position-g.descent.CENTER
	if not g.path.mastery and at_urn(p) and not passage:
		return g.quest.step(g,"Urna spenta",g.descent.CENTER+Vector3(-blessing*7.7,0,1),1.9,"","T Ispeziona la cenere",[KEY_E],"C’è aria tra le pietre.")
	if passage and (beyond(p) or at_urn(p)):
		return g.quest.step(g,"Cripta del sole",g.descent.CENTER+Vector3(-blessing*16.,0,1),1.75,"Salta la fascia rossa • Raggiungi lo scrigno","T Apri lo scrigno",[KEY_E],"Le spine ti respingono. Salta un passo prima delle punte.")
	var goal := target(p)
	var travel := "Brace +5 mischia • Brina +12 Eco"
	var action := "T Prendi "+title(-1 if goal.x<0 else 1)
	var usable := goal.z==1 and goal.x!=0
	if blessing:
		travel = "Segui il ponte fino al varco rosso"
		action = "T Scendi al trono"
		usable = goal.x==0 and goal.z<0
	return g.quest.step(g,"Via delle urne",g.descent.CENTER+goal,1.9 if usable else -1.,travel,action,[KEY_E],"Una sola benedizione fino al ritorno in valle. F per uscire.")

func interact(g):
	if blessing:
		var p: Vector3 = g.hero.position-g.descent.CENTER
		if passage and p.distance_to(Vector3(-blessing*16.,0,1))<=1.75:
			g.path.mastery = 1
			if not g.save():
				g.path.mastery = 0
				return
			g.hero.position = g.descent.CENTER+Vector3(-blessing*7.,0,1)
			g.cancel_motion()
			passage = false
			vault.hide()
			urns[-blessing].show()
			g.chime()
			g.say("Maestria sbloccata • Torna in valle e apri P Patto")
			return
		if not g.path.mastery and not passage and at_urn(p):
			passage = true
			urns[-blessing].hide()
			vault.scale.x = -blessing
			vault.show()
			g.chime()
			g.say("Cripta del sole • Salta le spine")
			return
		if g.near(g.descent.GATE,1.9):
			g.descent.start(g,2)
		return
	for side in flames:
		if g.near(g.descent.CENTER+Vector3(side*7.7,0,1),1.9):
			blessing = side
			flames[-side].hide()
			g.chime()
			g.say(title(side)+(" • Indaga sull’altra urna" if not g.path.mastery else ""))
			return
	g.say("Prendi il fuoco di un’urna prima di scendere")

func build(land,room,stone):
	flames.clear()
	urns.clear()
	passage = false
	vault = Node3D.new()
	room.add_child(vault)
	vault.hide()
	land.shape(vault,Vector3(11.5,-1.5,1),Vector3(5,3,2.7),"393037").material_override = stone
	land.shape(vault,Vector3(16.2,-1.5,1),Vector3(4.4,3,5),"393037").material_override = stone
	for z in [-1.6,3.6]:
		for x in [14.2,16.2,18.2]:
			land.shape(vault,Vector3(x,.9,z),Vector3(.58,2,.58),"74707e",1)
			land.shape(vault,Vector3(x,1.9,z),Vector3(.7,.12,.7),"625c68",1)
	land.shape(vault,Vector3(12,.01,1),Vector3(1,.02,2.7),"ff554d")
	for i in 9:
		for x in [11.7,12.3]:
			land.shape(vault,Vector3(x,.32,-.2+i*.3),Vector3(.26,.64,.26),"732333",0)
	var coffer := Node3D.new()
	vault.add_child(coffer)
	coffer.position = Vector3(16.8,.4,1)
	land.shape(coffer,Vector3.ZERO,Vector3(1.1,.8,1.6),"633e32")
	for z in [-.63,0.,.63]:
		land.shape(coffer,Vector3(0,.01,z),Vector3(1.14,.86,.12),"9a7554")
	land.shape(coffer,Vector3(-.6,.02,0),Vector3(.18,.32,.32),"ffcb78","stone")
	light(vault,Vector3(16,2,1),"ffbd67")
	light(vault,Vector3(12,2,1),"ff554d")
	for slab in SLABS:
		var c: Vector2 = slab.get_center()
		land.shape(room,Vector3(c.x,-1.5,c.y),Vector3(slab.size.x,3,slab.size.y),"393037").material_override = stone
	preload("res://descent.gd").abyss(land,room,SLABS)
	for side in [-1,1]:
		var color := "ffcb78" if side<0 else "79fff1"
		for i in 5:
			for edge in [5,9]:
				if i==0 and edge==9:
					continue
				var at := Vector3(side*edge,0,1-i*2)
				land.shape(room,at,Vector3(.58,.94,.58),"5a5868",1)
				land.shape(room,at+Vector3.UP*.48,Vector3(.68,.1,.68),"353038",1)
				preload("res://hearth.gd").flame(room,at+Vector3.UP*.52,Vector2(.34,.72),"warm" if side<0 else "cold",true)
		for i in 4:
			land.shape(room,Vector3(side*(i+1),.01,1),Vector3(.36,.02,.08),color).rotation.y = side*.6
		var base := Vector3(side*8.74,0,1)
		var urn := Node3D.new()
		room.add_child(urn)
		urns[side] = urn
		for y in [0.,.75,1.]:
			land.shape(urn,base+Vector3.UP*y,Vector3(.77,.12,.77),"bf9053",1)
		land.shape(urn,base+Vector3.UP*.46,Vector3(1,.93,1),"695252","sphere")
		land.shape(urn,base+Vector3.UP*.85,Vector3(.61,.3,.61),"452833",1)
		var fire := Node3D.new()
		flames[side] = fire
		room.add_child(fire)
		fire.position = base+Vector3.UP
		preload("res://hearth.gd").bed(land,fire,Vector3.UP*.06,.3,1.35,"warm" if side<0 else "cold")
		light(fire,Vector3.UP,color)
		light(room,Vector3(side*7,2,-6),color)
		for x in [1.6,4.,7.]:
			land.shape(room,Vector3(side*x,1.8,-9),Vector3(1,4,1),"74707e",1)
			land.shape(room,Vector3(side*x,3.8,-9),Vector3(1.3,.46,1.3),"625c68")
		land.shape(room,Vector3(side*1.6,2,-8.45),Vector3(.11,4,.11),"ff554d")
	land.shape(room,Vector3(0,4,-9),Vector3(16,.4,1),"454256")
	light(room,Vector3(0,2,-8),"ff554d")
	light(room,Vector3(0,3,3),"c7daff")
	land.scenery.settle(room)
	land.scenery.settle(vault,false)

func light(parent,at,color):
	var lamp := OmniLight3D.new()
	parent.add_child(lamp)
	lamp.position = at
	lamp.light_color = Color(color)
	lamp.light_energy = 5.
	lamp.omni_range = 8.
