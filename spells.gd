extends RefCounted

# The two spells a master teaches to each class. They are written in
# trades/<class>.gd as a list of steps, and played here with what craft.gd
# already knows how to do. A step is a verb and what it needs:
#   hit m tag [stun] • blast r m tag [stun] (on the enemy, or around the hero
#   when the spell has no target) • cone r wide m tag [stun] • line long wide m
#   tag [stun] • chain n m tag • dot id m times every tag • mark id n top s •
#   halt s • halt_all r s • break • heal n • heal_all n r • ward n s • buff id s v
#   • gain n • leap • behind • blink m • pull m • push m r • summon id {…} •
#   zone id r s every tag [steps for each enemy] [steps for the hero] • later s
#   [steps] • cleanse
const Vocations = preload("res://vocations.gd")
const Base = preload("res://classes/base.gd")
static var pages := {}

static func plan(id: String,i: int) -> Dictionary:
	var key := id+str(i)
	if not pages.has(key):
		var s: Dictionary = load("res://trades/%s.gd"%id).SPELLS[i]
		var a := Base.art(s.cap,s.title,s.icon,s.tint,s.get("reach",0.),s.wait,s.get("cost",0.),s.tag,s.text,s.when,s.kind,s.why,s.get("span",0.))
		a.does = s.does
		pages[key] = a
	return pages[key]

static func cast(c,id: String,i: int,k: int) -> bool:
	for step in plan(id,i).does:
		play(c,step,k)
	return true

static func each(c,steps: Array,k: int):
	for step in steps:
		play(c,step,k)

static func play(c,s: Array,k: int):
	var here: Vector3 = c.a.at(k) if k else c.a.me()
	var more: float = s[-1] if s.size()>4 and (s[-1] is float) else 0.
	match s[0]:
		"hit": c.hit(k,s[1],s[2],s[3] if s.size()>3 else 0.)
		"blast": c.blast(here,s[1],s[2],s[3],more)
		"cone": c.cone(s[1],s[2],s[3],s[4],more if s.size()>5 else 0.)
		"line": c.line(c.a.me(),c.a.me()+c.a.heading()*s[1],s[2],s[3],s[4],more if s.size()>5 else 0.)
		"chain":
			var last := here
			var power: float = s[2]
			for key in c.near(here,8.).slice(0,s[1]):
				c.fx("beam",last,s[3],.6,c.a.at(key))
				last = c.a.at(key)
				c.hit(key,power,s[3])
				power *= .8
		"dot": c.dot(k,s[1],s[2],s[3],s[4],s[5])
		"mark": c.mark(k,s[1],s[2],s[3],s[4])
		"halt": c.halt(k,s[1])
		"halt_all":
			c.fx("ring",here,"",s[1])
			for key in c.near(here,s[1]):
				c.halt(key,s[2])
		"break": c.interrupt(k)
		"heal": c.heal(s[1])
		"heal_all": c.aid_all(s[1],s[2])
		"mend":
			c.fx("column",c.a.mate_at(c.weakest(16.)),"luce",.9)
			c.aid(c.weakest(16.),s[1],"luce")
		"ward": c.ward(s[1],s[2])
		"ward_all": c.ward_all(s[1],s[2],12.)
		"buff": c.buff(s[1],s[2],s[3])
		"gain": c.gain(s[1])
		"leap": c.leap(k)
		"behind": c.behind(k)
		"blink": c.blink(s[1])
		"pull":
			for key in c.near(c.a.me(),s[2]):
				c.pull(key,c.a.me(),s[1])
		"push":
			for key in c.near(c.a.me(),s[2]):
				c.push(key,c.a.me(),s[1])
		"summon": c.summon(s[1],s[2])
		"zone": c.zone(s[1],here,s[2],s[3],s[4],s[5],{"does":s[6] if s.size()>6 else [],"gives":s[7] if s.size()>7 else []})
		"later": c.later(s[1],func(): each(c,s[2],k))
		"cleanse":
			c.drop("frail")
