extends "res://reame.gd"

# A wide land without a tale of its own to finish: people, camps, errands,
# towers and chests, and whatever its living side tells (lontana.gd). It has
# no trials and no ending, so its sky never changes for good. The first
# landing opens it and nothing more is asked.
const Foe = preload("res://aperto_foe.gd")

func make_foe(land,key: int,sort: int,at: Vector3):
	return Foe.new(land,key,sort,at,land.terra,T.FOES)

func restore(data):
	super.restore(data)
	step = DONE if str(data.get_value(id,"step",CALL))==str(DONE) else CALL
	nails = 0
	ending = 0
	if tracked==MAIN and step==DONE:
		tracked = -1

func sail(g,out: bool):
	super.sail(g,out)
	arrived(g)

# Seen once, it is open.
func arrived(g):
	if step==CALL or step==DONE and tracked!=MAIN:
		return
	step = DONE
	if tracked==MAIN:
		tracked = -1
	g.save()

func fallen() -> int:
	return -9

func elder() -> int:
	return -9

func journal(_g) -> String:
	return T.JOURNAL[int(step==DONE)]

func guide(g,q):
	if within(g.hero.position) and tracked<0:
		return q.step(g,T.TITLE,landing,2.6,T.BACK_WAY if tasks.all(func(t): return t==3) else T.BACK_WAY+" • C’è ancora da fare","F "+T.BACK_DO,[KEY_E],T.BACK_HELP)
	return super.guide(g,q)

func aim(g,i: int) -> Vector3:
	return landing if i<0 or i==MAIN else super.aim(g,i)

func rehearse(g,_last:=false):
	super.rehearse(g)
