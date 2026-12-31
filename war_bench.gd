extends "res://war_yard.gd"

# ?prova=banco, or Opzioni, Combattimento, Banco di prova: always the same three
# enemies, for the three classes on which the tactical rules are tried. Fight
# once running and pressing everything, once thinking, and look at the two rows
# of the page side by side. Nothing is saved.
const SPOT := Vector3(0,0,-92)
const START := Vector3(0,0,-76)
const WHO := ["guerriero","mago","negromante"]
# kind, duty, part of its usual life, name
const TRIO := [
	[Husk.HUSK,Tactics.BRUTE,1.,"Combattente"],
	[Husk.HUSK,Tactics.CAST,.8,"Incantatore"],
	[Husk.MOURNER,Tactics.HEAL,1.,"Guaritore"]]
const PLACES := [Vector3(0,0,2.5),Vector3(-3.4,0,-2.6),Vector3(3.4,0,-3.4)]

var joined := false

func restart(g,_done:=0):
	super.restart(g,0)
	g.hero.position = START
	d.clock = 0.

func place(g,_p: int):
	for i in TRIO.size():
		var plan: Array = TRIO[i]
		var foe := Husk.new(g.land,FIRST+i,plan[0],SPOT+PLACES[i],i)
		foe.enlisted = true
		foe.duty = plan[1]
		foe.vital = int((115 if plan[0]!=Husk.MOURNER else 95)*plan[2])
		foe.title = plan[3]
		if foe.duty==Tactics.BRUTE:
			Tactics.bear(foe)
			foe.plate_.hide()
		enter(g,foe,0,1.)
		foe.leash = 90.

# Three who fight together: whoever sees the hero calls the others.
func tick(g):
	var list: Array = g.foes.values().filter(func(f): return f.get_meta("yard",-1)==0)
	if list.any(func(f): return f.alert) and not joined:
		for f in list: f.alert = true
	joined = list.any(func(f): return f.alert)

func fell(g,foe):
	if foe.get_meta("yard",-1)<0 or g.foes.values().any(func(f): return f.get_meta("yard",-1)==0):
		return
	beaten.append(0)

func lost(_g,_by: String):
	d.falls += 1

func next() -> int: return 0
func target(_g) -> Vector3: return SPOT
