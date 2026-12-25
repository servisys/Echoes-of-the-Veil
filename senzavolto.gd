extends RefCounted

# Senzavolto, the hamlet under the citadel. Second part of "Il Re Senza Nome".
# Its people wear wax masks until somebody brings their name back.
const Husk = preload("res://husk.gd")
const DOOR := Vector3(0,0,-153)
const COLUMN := Vector3(0,0,-176)
const STAIR := Vector3(0,0,-197)
const LIMIT := -198.
const ODA := Vector3(2.7,0,-171)
const RAGMAN := Vector3(-3.6,0,-165.4)
const TREE := Vector3(-8.2,0,-97)
const LAIR := Vector3(-6.6,0,-127.5)
const HOMES := [Vector3(-9.6,0,-162.5),Vector3(9.6,0,-162.5),Vector3(-9.6,0,-174),Vector3(9.6,0,-174),Vector3(-9.6,0,-185.5),Vector3(9.6,0,-185.5)]
# Marked graves on the road. Only the last one carries the right signs.
const GRAVES := [Vector3(5.7,0,-68),Vector3(-6.2,0,-114),Vector3(6.4,0,-103)]
const TRUE_GRAVE := 1
const SIGNS := ["Un martello e una spiga. Sotto, sette tacche.","Uno scalpello e una foglia. Sotto, cinque tacche.","Uno scalpello e un’onda. Sotto, sei tacche."]
const PEOPLE := [Vector3(-4.7,0,-179.6),Vector3(4.9,0,-180.4),Vector3(3.5,0,-157.9)]
const BLANK := ["La donna che canticchia","L’uomo che scolpisce","La sentinella"]
const NAMES := ["Marta","Corrado","Vieri"]
const TITLES := ["La ninna nanna","La lapide giusta","Il volto rubato"]
const WAYS := [["Borgo di Mira",Vector3(-3.4,0,13.3)],["Abbazia",Vector3(-3.7,0,-27)],["Valbruma",Vector3(-3.5,0,71)],["Senzavolto",Vector3(-3.4,0,-159.4)]]
const THIEF := 1960
const AMBUSH := 1970
const PRICES := [30,55,95,170]
const TONIC := 10
enum {UNKNOWN,ASKED,FOUND,GIVEN}
var met := false
var thanked := false
var stones := false
var tasks := [UNKNOWN,UNKNOWN,UNKNOWN]
var bells := 0
var read := 0
var wares := []
# Weak, because the road owns this village.
var link: WeakRef
var road:
	get:
		return link.get_ref()
var actors := []
var masks := []
var plates := []
var letters := []
var ways := []
var leaves: Node3D

func store(data: ConfigFile):
	for key in ["met","thanked","stones","tasks","bells","read","wares"]:
		data.set_value("senzavolto",key,get(key))

func whole(data: ConfigFile,key: String,top: int) -> int:
	var v = data.get_value("senzavolto",key,0)
	return clampi(v,0,top) if v is int else 0

func restore(data: ConfigFile):
	if not road.knocked:
		return
	met = data.get_value("senzavolto","met",false)==true
	stones = data.get_value("senzavolto","stones",false)==true
	var saved = data.get_value("senzavolto","tasks",[])
	if met and saved is Array and saved.size()==3:
		for i in 3:
			tasks[i] = clampi(saved[i],0,GIVEN) if saved[i] is int else UNKNOWN
	bells = whole(data,"bells",3)
	read = whole(data,"read",7)
	thanked = given()==3 and data.get_value("senzavolto","thanked",false)==true
	var stock = data.get_value("senzavolto","wares",[])
	if stock is Array and stock.size()==3 and stock.all(func(id): return id is int and id>=0 and id<15):
		wares = stock

func given() -> int:
	return tasks.count(GIVEN)

func inside(g) -> bool:
	return road.here(g) and g.hero.position.z<DOOR.z-2.

func refresh(g):
	var way: bool = road.open(g)
	leaves.get_child(0).rotation.y = 1.7 if road.knocked and way else 0.
	leaves.get_child(1).rotation.y = -1.7 if road.knocked and way else 0.
	for i in actors.size():
		actors[i].visible = way and road.knocked
	for i in 3:
		var known: bool = tasks[i]==GIVEN
		masks[i].visible = not known
		letters[i].visible = known
		plates[i].text = NAMES[i] if known else BLANK[i]
	masks[3].visible = not thanked
	for i in range(5,masks.size()):
		# Everybody has a face again, unless the Veil still stands.
		masks[i].visible = road.tower.ending not in [1,3]
	for i in ways.size():
		ways[i].visible = stones and way
	ways[3].visible = way and road.knocked

func people() -> Array:
	return actors

func tick(g,_dt: float):
	if g.hero.position.z>-41.:
		return
	for key in g.foes.keys():
		if key>=THIEF and key<road.court.GUARD and not g.foes[key].alert and g.hero.position.distance_to(g.foes[key].post)>road.FORGET:
			road.remove(g,key)
	if tasks[2]==ASKED and not g.foes.has(THIEF) and g.hero.position.distance_to(LAIR)<road.NEAR and road.rests.get(THIEF,0.)<=0.:
		road.add(g,THIEF,Husk.THIEF,LAIR)

# Echo under the tree of bells.
func listen(g):
	if tasks[0]!=ASKED or not road.here(g) or not g.near(TREE,6.5) or ambushed(g):
		return
	bells += 1
	g.chime()
	g.say(["","Le campanelle rispondono • Una nota. Qualcuno l’ha sentita.","Le campanelle rispondono • Due note. Altri si alzano.","Le campanelle rispondono • «Marta, vieni a dormire.»"][bells])
	if bells==3:
		tasks[0] = FOUND
		g.path.renown += 1
		g.impact.sparks(g.land,TREE+Vector3.UP*2.4,Color("ffcf7a"))
	else:
		for i in 1+bells:
			var turn := i*2.1+bells
			var spot: Vector3 = g.land.walkable(TREE,TREE+Vector3(4.6+absf(sin(turn)),0,5.*cos(turn)))
			var foe = road.add(g,AMBUSH+i,Husk.MOURNER if i==2 else Husk.HUSK,spot)
			foe.alert = true
			g.impact.sparks(g.land,spot,Color("cfe4ff"))
	refresh(g)
	g.save()

func ambushed(g) -> bool:
	for i in 3:
		if g.foes.has(AMBUSH+i):
			return true
	return false

# The thief drops the face it was wearing.
func unmask(g,at: Vector3):
	if tasks[2]==ASKED:
		tasks[2] = FOUND
		g.path.renown += 1
		g.say("Il volto rubato cade a terra • Dietro c’è inciso un nome: Vieri.")
	road.spoils(g,at,1,1.,14)

func grave(g) -> int:
	if tasks[1]!=ASKED or not road.here(g):
		return -1
	for i in 3:
		if g.near(GRAVES[i],2.2):
			return i
	return -1

# ---------------------------------------------------------------- guidance

func next_task(g) -> int:
	# What is already found comes home first, then the closest errand.
	for i in 3:
		if tasks[i]==FOUND and inside(g):
			return i
	var best := -1
	var gap := INF
	for i in 3:
		if tasks[i]==GIVEN:
			continue
		var d: float = g.hero.position.distance_to(place(g,i))
		if tasks[i]==UNKNOWN and not inside(g):
			d += 60.
		if tasks[i]==FOUND:
			d += 40.
		if d<gap:
			gap = d
			best = i
	return best

func place(g,i: int) -> Vector3:
	if tasks[i]!=ASKED:
		return PEOPLE[i]
	match i:
		0:
			var close := INF
			var spot := TREE
			for j in 3:
				if g.foes.has(AMBUSH+j) and g.hero.position.distance_to(g.foes[AMBUSH+j].actor.position)<close:
					spot = g.foes[AMBUSH+j].actor.position
					close = g.hero.position.distance_to(spot)
			return spot
		1:
			var best := INF
			var goal := Vector3.ZERO
			for j in 3:
				var gap: float = g.hero.position.distance_to(GRAVES[j])
				if (read==7 or not read&(1<<j)) and gap<best:
					best = gap
					goal = GRAVES[j]
			return goal
	return g.foes[THIEF].actor.position if g.foes.has(THIEF) else LAIR

func target(g) -> Vector3:
	if thanked:
		return road.court.target(g)
	if not met or given()==3:
		return ODA
	return place(g,next_task(g))

func describe(g,q):
	if thanked:
		return road.court.describe(g,q)
	if not met:
		return q.step(g,"Senzavolto",ODA,2.6,"Cerca Oda accanto alla colonna","T Parla con Oda",[KEY_E],"La porta è aperta. Oda ti aspetta in piazza. Vicino all’ingresso, la pietra dei passi permette di viaggiare in fretta.")
	if given()==3:
		return q.step(g,"I nomi di Senzavolto",ODA,2.6,"Torna da Oda accanto alla colonna","T Parla con Oda",[KEY_E],"Marta, Corrado e Vieri hanno riavuto il loro nome. Oda ha qualcosa da dirti.")
	var i := next_task(g)
	var goal := place(g,i)
	var chapter := "%s • Nomi restituiti %d/3"%[TITLES[i],given()]
	match tasks[i]:
		UNKNOWN:
			return q.step(g,chapter,goal,2.3,"Parla con "+BLANK[i].to_lower(),"T Parla",[KEY_E],"Tre abitanti ricordano ancora qualcosa di sé. Parla con ognuno e riporta il suo nome.")
		FOUND:
			return q.step(g,chapter,goal,2.3,"Riporta il nome a Senzavolto","T Restituisci il nome",[KEY_E],"Hai trovato il nome di %s. Torna in piazza e pronuncialo."%NAMES[i])
	if i==0:
		if ambushed(g):
			return preload("res://combat_guide.gd").describe(q,g,chapter,goal,"Abbatti chi ha sentito le campanelle","Le campanelle attirano gli Svuotati. Abbattili, poi usa di nuovo Eco sotto l’albero.")
		return q.step(g,chapter,goal,5.4,"Raggiungi l’albero delle campanelle sulla strada","K Usa Eco sotto l’albero • %d/3"%bells,[KEY_K],"Usa Eco tre volte sotto l’albero. Ogni nota attira dei nemici: abbattili prima di suonare la successiva.")
	if i==1:
		return q.step(g,chapter,goal,2.2,"Leggi le lapidi con la candela • %d/3"%count(read) if read!=7 else "Scegli la lapide giusta","T Leggi la lapide",[KEY_E],"«Tenevo uno scalpello. Qualcuno contava i miei colpi, e il conto era sempre dispari.» Leggi le tre lapidi con la candela e incidi il nome su quella giusta.")
	return preload("res://combat_guide.gd").describe(q,g,chapter,goal,"Cerca il ladro di volti vicino alla fossa del Becchino","Il ladro colpisce tre volte di fila: ventaglio, cerchio, anello. Resta mobile e contrattacca dopo l’anello.")

static func count(bits: int) -> int:
	return (bits&1)+(bits>>1&1)+(bits>>2&1)

func journal() -> String:
	var lines := ["SENZAVOLTO   •   Nomi restituiti %d/3"%given()]
	for i in 3:
		if tasks[i]!=UNKNOWN:
			lines.append("%s   •   %s"%[TITLES[i],["","Da trovare","Nome trovato, da restituire","Restituito a "+NAMES[i]][tasks[i]]])
	if thanked:
		lines.append("Oda era la scrivana del re. Ha compilato lei il registro dei nomi.")
	if thanked:
		lines.append(road.court.journal())
	return "\n".join(lines)

# ---------------------------------------------------------------- actions

func identify(g,s) -> bool:
	var way := waystone(g)
	if way>=0:
		s.verb = "Viaggia" if stones else "Tocca"
		return true
	if not road.here(g):
		return false
	if grave(g)>=0:
		s.verb = "Leggi"
		return true
	if not road.knocked:
		if g.near(road.DOOR,3.6):
			s.verb = "Bussa"
			return true
		return false
	if g.near(ODA,2.6):
		s.select(actors[3],"Oda","Parla")
	elif g.near(RAGMAN,2.6):
		s.select(actors[4],"Il rigattiere","Compra")
	elif g.near(STAIR,3.4) and not road.court.opened:
		s.verb = "Bussa"
	elif road.court.identify(g,s):
		return true
	else:
		for i in 3:
			if g.near(PEOPLE[i],2.3):
				s.select(actors[i],NAMES[i] if tasks[i]==GIVEN else BLANK[i],"Parla")
				return true
		return false
	return true

func waystone(g) -> int:
	if g.party or g.spirit or g.descent.level or not road.open(g):
		return -1
	for i in WAYS.size():
		if g.near(WAYS[i][1],1.9) and (stones or (i==3 and road.knocked)):
			return i
	return -1

func interact(g,alt: bool) -> bool:
	if alt:
		return false
	var way := waystone(g)
	if way>=0:
		if not stones:
			stones = true
			g.say("Pietra dei passi • Le altre pietre della valle si accendono.")
			g.impact.sparks(g.land,WAYS[3][1]+Vector3.UP,Color("9fd8ff"))
		journey(g,way)
		return true
	if not road.here(g):
		return false
	var slab := grave(g)
	if slab>=0:
		study(g,slab)
		return true
	if not road.knocked:
		return false
	if g.near(ODA,2.6):
		speak(g)
		return true
	if g.near(RAGMAN,2.6):
		shop(g)
		return true
	for i in 3:
		if g.near(PEOPLE[i],2.3):
			visit(g,i)
			return true
	if g.near(STAIR,3.4) and not road.court.opened:
		road.court.knock(g)
		return true
	return road.court.interact(g)

func commit(g):
	g.refresh()
	g.save()
	g.view()

func speak(g):
	var first := not met
	met = true
	var leave := [["A presto",g.close]]
	if first:
		road.sheet(g,"ODA","«Così sei tu che hai bussato. Qui nessuno ti chiederà come ti chiami, perché nessuno saprebbe risponderti alla stessa domanda.»\n\n«La cera copre quello che manca. Prima se ne va il nome, poi il volto, poi la voce. Io ricordo appena il mio.»\n\n«In tre stanno ancora cercando: la donna che canticchia, l’uomo che scolpisce e la sentinella alla porta. Se riporti i loro nomi, la colonna in piazza tornerà a parlare.»",leave)
	elif given()<3:
		road.sheet(g,"ODA",["«La colonna è liscia come un osso. Un tempo c’erano incisi tutti.»","«Un nome è tornato. Hai visto come si voltano tutti, quando lo dici ad alta voce?»","«Due nomi. Il re se ne sarà accorto. Affrettati.»"][given()]+"\n\n«Parla con chi porta la maschera. Ognuno ricorda una cosa sola, ma è quella giusta.»",leave)
	else:
		if road.tower.ending:
			road.sheet(g,"ODA",road.tower.word("oda"),leave)
			return
		if road.court.silenced:
			road.sheet(g,"ODA","«Senti? Non legge più nessuno. In piazza stanno provando a parlare tutti insieme, e sbagliano, e ridono.»\n\n«Ora resta lui. Prima di salire ascolta chi devi ascoltare: a Valbruma, e qui.»",leave)
			return
		if not thanked:
			thanked = true
			g.path.renown += 5
			g.health = 100
			var prize: int = g.loot.choose(2)
			g.say("Dono di Oda • %s • %s"%[g.loot.FINDS[prize][0],g.loot.gain(g,prize)])
			g.impact.sparks(g.land,ODA+Vector3.UP*1.6,Color("ffe2a8"))
		var hint := "«Toma, Ari e Nilo hanno già raccontato la loro parte. Chi presta un nome senza perderlo può fare molto, lassù.»"
		if g.village.heard!=7:
			hint = "«A Valbruma c’è chi ricorda ancora l’ultima barca. Ascolta tutte e tre le voci, prima di salire. Ti serviranno.»"
		road.sheet(g,"ODA","Oda si toglie la maschera. Sotto c’è un volto intero.\n\n«Non ho mai dimenticato niente. Ero la scrivana del re. Il registro dei nomi l’ho compilato io, riga per riga. Il Velo è cucito con quelli.»\n\n«L’ultima riga era il suo. L’ha cancellata da sé, e da allora ne cerca altri.»\n\n"+hint,leave)
	commit(g)

func visit(g,i: int):
	var leave := [["A presto",g.close]]
	match tasks[i]:
		UNKNOWN:
			if not met:
				road.sheet(g,BLANK[i].to_upper(),"La maschera si volta verso di te, poi verso la piazza.\n\n«Chiedi a Oda. Lei sa che cosa domandare.»",leave)
				return
			tasks[i] = ASKED
			road.sheet(g,TITLES[i].to_upper(),[
				"«La canto da sempre e non la finisco mai. Mancano tre note.»\n\n«C’è un albero, sulla strada, pieno di campanelle. Le appendevamo noi, una per ogni figlio. Falle suonare con il tuo Eco: loro il mio nome lo sanno.»\n\n«Ma fai attenzione. Le sentono anche gli altri.»",
				"«Le lapidi della strada le ho fatte io. Una è mia, ma non ricordo quale.»\n\n«Tenevo uno scalpello. Qualcuno contava i miei colpi, e il conto era sempre dispari.»\n\n«Tre hanno ancora la candela accesa. Leggile e incidi il nome su quella giusta. Se sbagli, disturberai chi ci dorme.»",
				"«Io il nome non l’ho perso. Me l’hanno preso, insieme alla faccia.»\n\n«Uno Svuotato se ne va in giro con il mio volto addosso, vicino alla fossa del Becchino. L’ho visto dalle mura. Camminava come me.»\n\n«Riportami quello che è mio.»"][i],leave)
		ASKED:
			road.sheet(g,TITLES[i].to_upper(),["«Tre note, sotto l’albero delle campanelle.»","«Uno scalpello. E un conto dispari.»","«Cammina come me, vicino alla fossa del Becchino.»"][i],leave)
		FOUND:
			tasks[i] = GIVEN
			g.path.renown += 3
			g.satchel.coins = mini(9999,g.satchel.coins+25)
			g.say("%s • Nomi restituiti %d/3 • Fama +3 • +25 corone"%[NAMES[i],given()])
			g.impact.sparks(g.land,PEOPLE[i]+Vector3.UP*1.6,Color("ffe2a8"))
			g.impact.play(g.land,3)
			road.sheet(g,NAMES[i].to_upper(),[
				"La cera si crepa e cade. Sotto, un volto stanco che ride.\n\n«Marta. Marta! Mia madre mi chiamava così dalla finestra, quando faceva buio.»\n\nFinisce la canzone. In tutta la piazza nessuno si muove finché non è finita.",
				"La cera si crepa e cade. L’uomo si guarda le mani.\n\n«Corrado. Cinque figli, cinque tacche. Era mia moglie a contare.»\n\nPrende lo scalpello e incide il proprio nome sulla colonna, prima ancora di ringraziarti.",
				"La cera si crepa e cade. La sentinella si tocca il naso, la fronte, la barba.\n\n«Vieri. Guardia alla porta di Senzavolto. Era tanto che volevo dirlo.»\n\n«Lassù c’è uno che i nomi li annuncia. L’Araldo. Quando sentirai la sua voce, non rispondere.»"][i],leave)
		GIVEN:
			if road.tower.ending and i==2:
				road.sheet(g,"VIERI",road.tower.word("town"),leave)
				return
			road.sheet(g,NAMES[i].to_upper(),["«Ho ripreso ad appendere campanelle. Una è per te.»","«Sulla colonna c’è ancora posto. Lo tengo liscio per gli altri.»","«Chi va là? Ah, ti conosco. Che bella cosa da poter dire.»"][i],leave)
	commit(g)

func study(g,i: int):
	read |= 1<<i
	road.sheet(g,"LAPIDE CON LA CANDELA","Il nome è stato raschiato via. Restano i segni di un mestiere.\n\n"+SIGNS[i]+"\n\n«Tenevo uno scalpello. Qualcuno contava i miei colpi, e il conto era sempre dispari.»",
		[["Incidi qui il suo nome",carve.bind(g,i)],["Lascia stare",g.close]])

func carve(g,i: int):
	g.close()
	if tasks[1]!=ASKED:
		return
	if i==TRUE_GRAVE:
		tasks[1] = FOUND
		g.path.renown += 1
		g.say("La pietra si scalda • Sotto la polvere riaffiora un nome: Corrado.")
		g.impact.sparks(g.land,GRAVES[i]+Vector3.UP,Color("ffcf7a"))
	else:
		g.say("Non era la sua • Chi dormiva qui si è svegliato.")
		for j in 2:
			if not g.foes.has(AMBUSH+j):
				var spot: Vector3 = g.land.walkable(GRAVES[i],GRAVES[i]+Vector3(-signf(GRAVES[i].x)*2.2,0,3.4*(j*2-1)))
				road.add(g,AMBUSH+j,Husk.HUSK,spot).alert = true
				g.impact.sparks(g.land,spot,Color("cfe4ff"))
	commit(g)

func journey(g,from: int):
	var rows := []
	for i in WAYS.size():
		rows.append([WAYS[i][0],["bridge","church","water-well","drama-masks"][i],["8c6a3c","5f74a8","3a7f86","8a5fa0"][i],travel.bind(g,i),i==from])
	preload("res://folio.gd").crossroads(g,"PIETRA DEI PASSI",rows)

func travel(g,to: int):
	g.close()
	if not stones or not g.satchel.safe(g) or g.chorus.remaining>0:
		g.say("Non ora • La pietra risponde solo quando non c’è pericolo.")
		return
	g.cancel_motion()
	road.clear(g)
	var at: Vector3 = WAYS[to][1]
	g.hero.position = Vector3(at.x*.35,0,at.z+(1.2 if to!=3 else -1.2))
	g.say(WAYS[to][0]+" • Il passo è breve, tra le pietre.")
	g.chime()
	commit(g)

func price(id: int) -> int:
	return PRICES[mini(3,int(preload("res://loot.gd").FINDS[id][2]))]

func fill(g):
	while wares.size()<3:
		var id: int = g.loot.choose(1)
		if id not in wares and g.loot.FINDS[id][2]<4:
			wares.append(id)

func shop(g):
	fill(g)
	var goods := []
	for slot in 3:
		var id: int = wares[slot]
		var find: Array = g.loot.FINDS[id]
		var facts: Dictionary = g.loot.amounts(id)
		var line := "   ".join(facts.keys().map(func(k): return "%s +%d"%[g.CharacterSheet.Wardrobe.NAMES[k],facts[k]]))
		goods.append([find[0]+"   •   "+g.loot.GRADES[find[2]],100+id,line,price(id),purchase.bind(g,slot),"+1" if g.loot.owned[id] else "",g.CharacterSheet.QUALITY_COLOR[find[2]]])
	goods.append(["Tonico di achillea",11,"Ridà 35 vita, anche in battaglia",TONIC,purchase.bind(g,3),"×%d"%g.satchel.tonics,"6f7a68"])
	preload("res://pages.gd").ragman(g,goods)

func purchase(g,slot: int):
	var cost: int = TONIC if slot==3 else price(wares[slot])
	if not g.near(RAGMAN,3.2):
		return
	if g.satchel.coins<cost:
		g.say("Ti mancano %d corone."%(cost-g.satchel.coins))
		return
	if slot==3:
		if g.satchel.tonics>=9:
			g.say("Non puoi portarne altri.")
			return
		g.satchel.tonics += 1
		g.say("Tonico di achillea • Ora ne hai %d"%g.satchel.tonics)
	else:
		var id: int = wares[slot]
		if g.loot.owned[id]>=g.loot.PEAK:
			g.say("Il tuo è già al massimo.")
			return
		wares.remove_at(slot)
		g.say("%s • %s"%[g.loot.FINDS[id][0],g.loot.gain(g,id)])
	g.satchel.coins -= cost
	commit(g)
	shop(g)

# Paths around the wall gate and the column.
static func steer(here: Vector3,goal: Vector3) -> Vector3:
	if (here.z>DOOR.z)!=(goal.z>DOOR.z) and absf(here.z-DOOR.z)<14.:
		var side := 1. if here.z>DOOR.z else -1.
		if absf(here.x)>.9 and absf(here.z-DOOR.z)<3.4:
			return Vector3(0,0,DOOR.z+side*3.6)
		return Vector3(0,0,DOOR.z-side*4.)
	if (here.z>COLUMN.z)!=(goal.z>COLUMN.z) and here.z<DOOR.z and absf(here.x)<2.5 and absf(here.z-COLUMN.z)<7.:
		return Vector3(-3.2 if goal.x<0. else 3.2,0,COLUMN.z+(2. if here.z>COLUMN.z else -2.))
	return preload("res://corte.gd").steer(here,goal)

# ---------------------------------------------------------------- scenery

func build(land):
	var seed_before: int = land.rng.state
	for home in HOMES:
		land.house(home)
	land.rng.state = seed_before
	var rng := RandomNumberGenerator.new()
	rng.seed = 1212
	for side in [-1,1]:
		for i in 5:
			var peak = land.shape(land,Vector3(side*rng.randf_range(27,30),3,-181-i*9.),Vector3(26,rng.randf_range(28,46),22),"303146","stone")
			peak.rotation.z = side*.14
			land.peaks.append(peak)
		for z in [-168.2,-183.4,-192]:
			land.lamp(Vector3(side*(5.2 if z==-183.4 else 4.6),0,z))
		# Fences of nailed boards between the houses.
		for gap in [-168.3,-179.8]:
			for i in 8:
				var x: float = side*(6.9+i*.62)
				land.shape(land,Vector3(x,.72+.09*sin(i*2.3),gap),Vector3(.42,1.45+.2*sin(i*5.1),.09),"64504a" if i%3 else "493137").rotation.z = .05*sin(i*3.7)
			land.shape(land,Vector3(side*9.1,.95,gap-.1),Vector3(5.2,.13,.1),"422f30")
		# Firewood, crates and barrels against the walls.
		for home in HOMES:
			if signf(home.x)!=side:
				continue
			for i in 3:
				var at := Vector3(side*6.45,0,home.z+(1.9 if i%2 else -1.9)+rng.randf_range(-.3,.3))
				land.shape(land,at+Vector3(0,.33,0),Vector3(.62,.66,.62),"664638",1 if i else "box").rotation.y = rng.randf()
				land.shape(land,at+Vector3(0,.5,0),Vector3(.66,.07,.66),"35262e",1 if i else "box")
	paving(land,rng)
	column(land)
	climb(land)
	graves(land)
	leaves = road.leaf_pair(land,Vector3(0,0,-151.75),1.42,4.5)
	land.blockers.append(Vector3(RAGMAN.x-1.35,1.05,RAGMAN.z))
	land.buildings.append(AABB(RAGMAN+Vector3(-2.5,0,-1.45),Vector3(2.3,3.,2.9)))
	for i in WAYS.size():
		# The old stones were always there. Only their light is new.
		var at: Vector3 = WAYS[i][1]
		var slab = land.shape(land,at+Vector3(0,1.05,0),Vector3(.46,2.5,.86),"6b6878",.55)
		slab.rotation = Vector3(.04,.2*sin(i*3.),.03)
		land.shape(land,at+Vector3(0,.08,0),Vector3(1.5,.3,1.6),"5a5868","stone")
		for j in 3:
			var a := j*2.1+i
			land.shape(land,at+Vector3(sin(a)*.8,.07,cos(a)*.8),Vector3.ONE*(.3+.08*j),"625c68","stone")
		ways.append(menhir(land,at,i))

func paving(land,rng: RandomNumberGenerator):
	# A round square of worn slabs around the column.
	for ring in range(3,10):
		var radius := ring*.78
		var n := int(TAU*radius/.95)
		for i in n:
			var a := TAU*(i+.5*(ring%2))/n
			if rng.randf()<.06*ring-.2:
				continue
			var slab = land.shape(land,COLUMN+Vector3(sin(a)*radius,-.03+rng.randf()*.018,cos(a)*radius),Vector3(.88,.1,.7),["6b6878","5a5868","625c68"][rng.randi()%3])
			slab.rotation.y = a
	for i in 26:
		var z := -156.4-i*.62
		for x in [-1.05,-.02,1.02]:
			if z<-168.8:
				break
			var slab = land.shape(land,Vector3(x+rng.randf_range(-.07,.07),-.035+rng.randf()*.02,z),Vector3(.92,.1,.56),["6b6878","5a5868","625c68"][rng.randi()%3])
			slab.rotation.y = rng.randf_range(-.06,.06)

func column(land):
	land.blockers.append(Vector3(COLUMN.x,1.75,COLUMN.z))
	for i in 3:
		land.shape(land,COLUMN+Vector3.UP*(.15+i*.3),Vector3(3.3-i*.6,.32,3.3-i*.6),"5a5868",1)
	land.shape(land,COLUMN+Vector3.UP*3.6,Vector3(1.24,5.6,1.24),"74707e",.86)
	for y in [1.05,2.55,4.05,5.55]:
		land.shape(land,COLUMN+Vector3.UP*y,Vector3(1.46-.03*y,.16,1.46-.03*y),"9a7554",1)
	# A crowned head without a face looks down on the square.
	land.shape(land,COLUMN+Vector3.UP*6.5,Vector3(1.5,.3,1.5),"5a5868",1)
	land.shape(land,COLUMN+Vector3.UP*7.35,Vector3(1.,1.5,1.05),"74707e","sphere")
	for i in 7:
		var a := i*TAU/7.
		land.shape(land,COLUMN+Vector3(sin(a)*.45,8.05,cos(a)*.45),Vector3(.17,.75,.17),"9a7554",0)
	for i in 3:
		var word := Label3D.new()
		word.text = NAMES[i].to_upper()
		word.font = preload("res://assets/fonts/cinzel-latin-700-normal.woff2")
		word.font_size = 64
		word.pixel_size = .0046
		word.outline_size = 10
		word.modulate = Color("ffdf9a")
		word.outline_modulate = Color("a5521a")
		word.position = COLUMN+Vector3(0,4.9-i*1.5,.66)
		word.visibility_range_end = 40.
		land.add_child(word)
		letters.append(word)

# The stair to the court. The great door stays shut until the Herald falls.
func climb(land):
	for i in 7:
		land.shape(land,Vector3(0,.12+i*.24,-200.4-i*.62),Vector3(7.4-.2*i,.26,.8),"646072" if i%2 else "515164")
	for side in [-1,1]:
		land.shape(land,Vector3(side*4.6,2.2,-202.5),Vector3(1.7,4.4,6.4),"454256")
		land.shape(land,Vector3(side*4.6,4.5,-202.5),Vector3(2.,.26,6.8),"646072")
		land.shape(land,Vector3(side*3.6,7.,-206),Vector3(2.8,14.,3.4),"454256")
		land.shape(land,Vector3(side*3.6,15.4,-206),Vector3(3.6,3.6,3.6),"393748",0)
		land.lamp(Vector3(side*3.2,0,-198.6))
		for i in 4:
			land.shape(land,Vector3(side*(7.+i*3.1),4.4,-205.4),Vector3(3.2,8.8,2.4),"515164")
			land.shape(land,Vector3(side*(7.+i*3.1),9.,-205.4),Vector3(3.3,.36,2.8),"454256")
			for j in 2:
				land.shape(land,Vector3(side*(6.3+i*3.1+j*1.5),9.6,-204.6),Vector3(.8,.95,.7),"49576c")
		# Tall windows lit from the court.
		land.shape(land,Vector3(side*8.4,5.,-204.14),Vector3(.95,3.3,.08),"232032")
		land.shape(land,Vector3(side*8.4,5.,-204.08),Vector3(.62,2.9,.05),"ffcb78")
		land.shape(land,Vector3(side*8.4,5.,-204.04),Vector3(.09,3.,.05),"232032")
	land.shape(land,Vector3(0,8.6,-206),Vector3(4.6,5.2,2.8),"515164")

func graves(land):
	for i in 3:
		var at: Vector3 = GRAVES[i]
		land.shape(land,at+Vector3(0,.12,0),Vector3(1.5,.24,1.),"5a5868")
		land.shape(land,at+Vector3(0,.95,-.1),Vector3(1.,1.6,.26),"74707e")
		var arch = land.shape(land,at+Vector3(0,1.75,-.1),Vector3(1.,.26,1.),"74707e",1)
		arch.basis = Basis(Vector3.RIGHT,PI/2.)*Basis.from_scale(Vector3(1.,.26,1.))
		for x in [-.52,.52]:
			land.shape(land,at+Vector3(x,.36,.3),Vector3(.13,.24,.13),"e8dcc0",1)
			preload("res://hearth.gd").flame(land,at+Vector3(x,.47,.3),Vector2(.17,.33),"warm",true)
		land.lamps.append(at+Vector3(0,-1.2,.35))
		var flame := OmniLight3D.new()
		land.add_child(flame)
		flame.position = at+Vector3(0,.7,.6)
		flame.light_color = Color("ffa85a")
		flame.light_energy = 1.5
		flame.omni_range = 3.2
		flame.distance_fade_enabled = true
		flame.distance_fade_begin = 14
		flame.distance_fade_length = 6
		land.blockers.append(Vector3(at.x,.62,at.z))

func menhir(land,at: Vector3,i: int) -> Node3D:
	var root := Node3D.new()
	land.add_child(root)
	root.position = at
	root.rotation.y = PI/2.+.2*sin(i*3.)
	# Two footprints climb the stone.
	for j in 4:
		var foot = land.shape(root,Vector3(-.09 if j%2 else .09,.62+j*.34,.215-.018*j),Vector3(.12,.24,.05),"79fff1","sphere")
		foot.rotation.z = -.12 if j%2 else .12
	for mesh in root.get_children():
		mesh.visibility_range_end = 60.
	var glow := OmniLight3D.new()
	root.add_child(glow)
	glow.position = Vector3(0,1.3,.8)
	glow.light_color = Color("7fd6ff")
	glow.light_energy = 1.1
	glow.omni_range = 4.
	glow.distance_fade_enabled = true
	glow.distance_fade_begin = 14.
	glow.distance_fade_length = 6.
	return root

# Bodies and coats of the hamlet. The first three get their name back.
const CAST := [
	["mira",Color(1.32,.86,.62),"2c1d16",3],["smith",Color(.82,.98,1.2),"5b4b3f",5],["ferry",Color(.78,1.02,.8),"3a2a22",1],
	["mira",Color(.62,.56,.86),"8c8791",2],["ferry",Color(1.3,.8,1.),"241a18",4],
	["smith",Color(.7,.66,.66),"2c2622",3],["mira",Color(.72,.74,.78),"6b5a4c",4],["ferry",Color(.75,.68,.6),"4a4038",3]]
const IDLERS := [Vector3(-5.6,0,-169.6),Vector3(5.5,0,-168.),Vector3(-2.2,0,-189.4)]

func settle(land):
	# The stall needs the shared grain texture.
	preload("res://market.gd").new().build(land,RAGMAN,0)
	var spots := PEOPLE+[ODA,RAGMAN]+IDLERS
	for i in CAST.size():
		var plan: Array = CAST[i]
		var actor = preload("res://resident.gd").new().dress(land,spots[i],plan[3])
		var look = preload("res://champion.gd").attach(actor,plan[0],plan[1],"",Color(plan[2]))
		actor.set_meta("look",look)
		land.sightline.register(actor)
		var way: Vector3 = (COLUMN if i!=2 else Vector3(0,0,-160))-spots[i]
		if i==4:
			way = Vector3.RIGHT
		actor.rotation.y = atan2(-way.x,-way.z)
		actors.append(actor)
		masks.append(wax(look,plan[0]=="mira",i==4))
		if i<5:
			var plate := Label3D.new()
			actor.add_child(plate)
			plate.text = "" if i<3 else ["Oda","Il rigattiere"][i-3]
			plate.position.y = 2.4
			plate.font_size = 36
			plate.outline_size = 9
			plate.pixel_size = .0009
			plate.fixed_size = true
			plate.modulate = Color("d0c3a3")
			plate.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			plate.visibility_range_end = 16.
			plates.append(plate)

# A smooth face of wax tied over the real one.
static func wax(look,small: bool,gold:=false) -> Node3D:
	var tie := BoneAttachment3D.new()
	look.skeleton.add_child(tie)
	tie.bone_name = "Head" if look.skeleton.find_bone("Head")>=0 else "head"
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rows := 34
	var cols := 34
	var point := func(r: int,c: int) -> Vector3:
		var v := lerpf(-1.,1.,r/float(rows))
		var a := lerpf(-1.25,1.25,c/float(cols))
		var ring := sqrt(maxf(0.,1.-v*v*.97))
		var p := Vector3(sin(a)*ring*(.081-.012*maxf(0.,-v)),v*.122,cos(a)*ring*.1)
		for s in [-1,1]:
			p.z -= .017*exp(-(pow(p.x-s*.031,2.)+pow(p.y-.018,2.)*1.6)/.00026)
		p.z += .015*exp(-(p.x*p.x/.00013+pow(p.y+.012,2.)/.0011))
		return p
	for r in rows+1:
		for c in cols+1:
			st.set_uv(Vector2(c/float(cols),r/float(rows)))
			var at: Vector3 = point.call(r,c)
			# Soot settles in the hollows, along two tear lines and a sealed mouth.
			var soot := 0.
			for side in [-1,1]:
				soot += .85*exp(-(pow(at.x-side*.031,2.)+pow(at.y-.018,2.)*2.4)/.00017)
				if at.y<.01:
					soot += .55*exp(-pow(at.x-side*(.033+.004*sin(at.y*90.)),2.)/.000022)*smoothstep(-.1,-.01,at.y)
			soot += .6*exp(-pow(at.y+.062,2.)/.00002)*smoothstep(.034,.02,absf(at.x))
			soot += .5*smoothstep(.07,.122,absf(at.y))
			st.set_color(Color(1,1,1).lerp(Color(.12,.085,.07),clampf(soot,0.,.92)))
			st.add_vertex(at)
	for r in rows:
		for c in cols:
			var i := r*(cols+1)+c
			for k in [i,i+cols+1,i+1,i+1,i+cols+1,i+cols+2]:
				st.add_index(k)
	st.generate_normals()
	var node := MeshInstance3D.new()
	node.mesh = st.commit()
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("a89878") if not gold else Color("a8743a")
	mat.metallic = .75 if gold else 0.
	mat.roughness = .42
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.emission_enabled = true
	mat.emission = mat.albedo_color*.03
	node.material_override = mat
	node.set_meta("shown",true)
	tie.add_child(node)
	node.position = Vector3(0,.034,.034) if small else Vector3(0,.04,.066)
	node.scale = Vector3.ONE*(.86 if small else .95)
	return node
