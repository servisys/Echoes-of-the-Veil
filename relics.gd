extends RefCounted

enum { NONE, BASTION, CURRENT, FROST, REFLUX }
const NAMES = ["Nessun legame", "Bastione", "Corrente", "Brina lunare", "Riflusso"]
const EFFECTS = [
	"Indossa un sigillo e un mantello per attivare un legame.",
	"Il terzo colpo a segno ti protegge per 0,65 s.",
	"Il terzo colpo a segno ricarica subito Schiva.",
	"Eco immobilizza per 2,5 s anziché 1 s.",
	"Una schivata perfetta ricarica subito Eco."
]
const PAIRS = [[],[0,2],[0,3],[1,2],[1,3]]
const TINTS = ["f4cf82","acdaff","f59367","5be4dc"]
const HINTS = ["Sconfiggi i tre custodi","Dopo la scelta alla campana","A ovest, prima del ponte","Dopo la scelta di Ivo"]
const TRAITS = ["Colpo +12","Eco immobilizza per 1 s","Danni subiti −4","Schiva riduce di 1 s il recupero di Eco"]

static func active(path) -> int:
	return maxi(0,PAIRS.find(path.worn))

static func dress(g):
	var fabric = g.hero.get_node("Cloak").material_override
	fabric.set_shader_parameter("mantle",g.path.worn[1])
	fabric.set_shader_parameter("seal",g.path.worn[0])

static func choose(g,index):
	for item in PAIRS[index]:
		if not g.path.owned[item]:
			return
	for item in PAIRS[index]:
		if not item in g.path.worn:
			g.path.wear(item)
	dress(g)
	g.save()
	open(g)

static func open(g):
	g.CharacterSheet.open(g,8)

static func available(g,i: int) -> bool:
	if i<1 or i>3 or g.path.owned[i] or g.archive.inside(g) or g.cloister.inside(g):
		return false
	if g.land.Ridge.upon(g.hero.position) or g.chorus.remaining>0 or g.hero.position.z>118:
		return false
	if i==1:
		return g.stage>=3 or g.spirit
	return not g.spirit and (i==2 or g.phase>=3)

static func track(g,i):
	if g.seeking==i:
		g.seeking = 0
	elif available(g,i):
		g.seeking = i
	else:
		return
	g.close()
	g.save()
	g.action(KEY_N)
	g.view()

static func goal(g) -> Vector3:
	if g.seeking==1 and not g.spirit:
		return g.land.ABBEY
	return g.land.CHESTS[g.seeking-1]

static func guide(g,q):
	var title = g.Path.ITEMS[g.seeking][0]
	var stop := " Per interrompere la ricerca tocca l’oggetto tra i legami."
	if g.seeking==1 and not g.spirit:
		return q.step(g,title,goal(g),4,"Vai alla campana dell’abbazia","F Attraversa il Velo",[KEY_F],"Alla campana premi F. Cerca il forziere a est nel mondo degli spiriti."+stop)
	return q.step(g,title,goal(g),2.5,"Cerca il forziere • "+title,"T Apri • "+title,[KEY_E],"Segui il rombo fino al forziere. Poi aprilo tra i legami dello Zaino."+stop)
