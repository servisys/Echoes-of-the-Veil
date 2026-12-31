extends "res://hearts/heart.gd"

# Barbaro: how long dare you stay. The Furore is a state one enters by choice:
# everything is quicker and stronger while the Furia burns, there is no way to
# defend, and whoever lets it burn out falls exhausted. The gain is in leaving
# a moment before the end, never in staying safe.
const ENTER := 40.
const PAGE := {
	"heart":["Furore","Entra nel Furore quando hai 40 Furia: colpi rapidi e feroci che la bruciano. Esci prima che finisca con un ultimo urlo, o resti sfinito."],
	"specs":{"berserker":"Sotto metà vita il Furore brucia la metà. Più sei vicino a cadere, più a lungo puoi restarci.","totemico":"Entrando pianti il totem dell’ultima cosa che hai fatto: Lupo ferisce, Aquila accelera, Orso protegge. Il Furore vale solo lì attorno.","spaccaterra":"Ogni colpo nel Furore apre una crepa sotto il nemico. L’ultimo urlo le fa saltare tutte insieme."},
	"world":"Spacchi tutto ciò che hai a portata.",
	"res":["Furia","flare","ff5a2c","pool",0.],
	"J":["fendente","Fendente","axe","ff9a5a",1,"colpo",0.,0.,0.,1.5,3.6,{},[],"Un colpo largo che accende la Furia. Nel Furore ne brucia 9, ma è molto più rapido e ti ridà vita.","accendi la Furia",[]],
	"K":["furore","Furore","flash","ff4a2a",1,"slancio",0.,.8,0.,0.,0.,{},[],"Con almeno 40 Furia entri nel Furore: la Furia brucia da sola, sempre più in fretta, e non puoi difenderti. Premi ancora per uscirne con un urlo che ferisce tutti: più a lungo sei rimasto, più è forte. Se si spegne da sola, 6 secondi sfinito.","hai Furia da bruciare",[]],
	"arts":[
		["lacera","Lacerare","knife","ff3a3a",2,"segno",10.,0.,0.,1.5,3.6,{},[["hit",.35,"ferro"],["dot","lacera",.24,8,1.5,"sangue"]],"Una ferita che sanguina per 12 secondi. Nel Furore ogni tuo colpo su chi sanguina ti ridà 4 Furia.","fallo sanguinare",["fuori:lacera:2.5"]],
		["rischia","Tutto o niente","heart-pulse","ff7a6a",4,"slancio",0.,8.,0.,0.,0.,{"vita":12.},[["carica",28.]],"Rinunci a 12 vita e guadagni 28 Furia. Anche nel Furore, per restarci ancora un poco.","paga con la vita",[]],
		["pelle","Pelle dura","shield","c0a080",6,"difesa",0.,26.,0.,0.,0.,{},[["buff","guard.pelle",6.,.4],["buff","regen.pelle",6.,4.]],"Solo fuori dal Furore: per 6 secondi subisci il 40% in meno e recuperi 4 vita al secondo.","riprendi fiato",["pericolo"]],
		["schianto","Ultima forza","hammer","ffb040",8,"fine",0.,6.,0.,1.5,4.,{},[],"Solo nel Furore: bruci tutta la Furia che resta in un colpo solo. Se non lo uccide, resti sfinito.","chiudi adesso",[]],
		["urlo","Urlo","bell-ring","ffa07a",7,"controllo",0.,20.,0.,1.,0.,{"span":8.},[],"Fuori dal Furore chi è vicino scappa per 3 secondi. Nel Furore invece lo trascini addosso a te.","sono in troppi",[]],
		["turbine","Turbine","sync","ff9a5a",10,"folla",25.,8.,0.,1.5,0.,{"channel":3.,"every":.5,"moving":true,"span":4.},[["blast",4.,.4,"ferro"]],"Giri per 3 secondi, anche camminando. Nel Furore ogni giro brucia 4 Furia e colpisce un terzo più forte.","sono vicini fra loro",[]]],
	"faces":{"sfinito":["Sfinito","undo-variant","c0a0a0"]}}
var on := false
var since := 0.
var spent := 0.
var totem := "lupo"
var cracks := []
var fell_out := 0
var left_well := 0

func start(_c):
	on = false
	spent = 0.
	cracks.clear()

func fed() -> bool: return false
func hot() -> bool: return on
func pace(id,n) -> float: return maxf(.8,n*.6) if on and n>0. else (n*1.3 if spent>0. else n)
func price(id,n) -> float: return 0. if on and id!="turbine" else n

func block(id) -> String:
	match id:
		"furore":
			if spent>0.: return "Sei sfinito • Riprendi fiato"
			if not on and c.pool<ENTER: return "Servono 40 Furia"
			if on and since<1.5: return "Sei appena entrato"
		"pelle": if on: return "Nel Furore non ci si difende"
		"schianto": if not on: return "Solo nel Furore"
	return ""

func enter():
	on = true
	since = 0.
	d.gcd = 0.
	c.fx("burst",g.hero.position,"fuoco",1.8)
	say("FURORE","ff5a2c")
	if spec=="totemico":
		for z in c.area("totem_b"):
			c.zones.erase(z)
		c.zone("totem_b",g.hero.position,7.,30.,99.,"natura")

func leave(well: bool):
	on = false
	if well:
		left_well += 1
		var m: float = .7+.16*minf(12.,since)
		c.blast(g.hero.position,5.,m,"ferro",.6)
		for at in cracks:
			c.blast(at,2.6,.55,"ferro")
		g.heft.kick(g.camera,.5,g.facing)
	else:
		fell_out += 1
		spent = 6.
		say("Sfinito","c0a0a0")
	cracks.clear()

func does(id,k):
	match id:
		"fendente":
			totem = "lupo"
			if on:
				var m := 1.
				if c.festering(k,"lacera"):
					c.pool = minf(c.cap,c.pool+4.)
				if spec=="totemico":
					m = 1.25 if near_totem() else .8
				hit(k,m,"ferro")
				c.pool = maxf(0.,c.pool-9.)
				c.heal(2.5)
				if spec=="spaccaterra" and g.foes.has(k):
					cracks.append(g.foes[k].actor.position)
					c.fx("ring",g.foes[k].actor.position,"ferro",1.4)
			else:
				c.cone(3.6,.1,.75,"ferro")
				c.pool = minf(c.cap,c.pool+7.)
		"furore": leave(true) if on else enter()
		"rischia": totem = "aquila"
		"urlo":
			totem = "orso"
			c.fx("ring",g.hero.position,"ferro",8.)
			for o in fighters(8.):
				if on:
					c.pull(o.key,g.hero.position,6.)
					d.hold(g,o,"stordito",1.)
				else:
					d.hold(g,o,"impaurito",3.)
		"schianto":
			hit(k,1.2+c.pool*.035,"ferro")
			g.heft.kick(g.camera,.8,g.facing)
			c.pool = 0.
			if g.foes.has(k): leave(false)
			else: on = false
		"turbine":
			if on: c.pool = maxf(0.,c.pool-4.)

func near_totem() -> bool: return c.within("totem_b",g.hero.position)

func tick(_c,dt):
	spent = maxf(0.,spent-dt)
	if on:
		since += dt
		# The longer he stays, the quicker it burns: nobody lives there.
		var burn := 4.+since*.6
		if spec=="berserker" and g.health<50: burn *= .5
		if spec=="totemico" and not near_totem(): burn += 4.
		if spec=="totemico" and totem=="aquila": burn *= .7
		c.pool = maxf(0.,c.pool-burn*dt)
		c.buff("haste.furore",.3,.3 if spec!="totemico" or totem!="aquila" else .5)
		c.buff("might.furore",.3,.22+(.15 if spec=="totemico" and totem=="lupo" else 0.))
		if c.pool<=0. or not d.fighting: leave(false) if d.fighting else leave(true)

func hurt(_f,n) -> int:
	if on: return int(n*(.8 if spec=="totemico" and totem=="orso" else 1.12))
	return int(n*1.3) if spent>0. else n

func dealt(_f,n,_how) -> int: return int(n*1.33) if on and d.casting.get("channel",false) else (int(n*.8) if spent>0. else n)

func think(f) -> Array:
	var few: bool = Rules.share(g,f)<.2 and fighters(12.).size()<2
	if on:
		if can("schianto") and (c.pool<16. and few or Rules.share(g,f)<.1+.004*c.pool and fighters(12.).size()<2):
			return ["schianto","chiudi adesso",true]
		if c.pool<17.:
			if can("rischia") and g.health>62: return ["rischia","paga con la vita e resta",true]
			if can("furore"): return ["furore","esci adesso, prima che si spenga",true]
	else:
		if can("furore") and c.pool>=(ENTER if few else 78.) and g.health>35: return ["furore","hai Furia da bruciare",true]
		if can("pelle") and (coming(1.4) or g.health<50): return ["pelle","riprendi fiato",true]
	if can("urlo") and not on and fighters(8.).size()>2: return ["urlo","sono in troppi"]
	if can("turbine") and fighters(4.).size()>1: return ["turbine","sono vicini fra loro"]
	if can("lacera") and d.left_on(g,f.key,"lacera")<2.5 and (not on or c.pool>45.): return ["lacera","fallo sanguinare"]
	if can("rischia") and not on and g.health>75 and c.pool<60.: return ["rischia","paga con la vita"]
	return ["fendente","brucia finché dura" if on else "accendi la Furia"] if can("fendente") else []

func leans() -> bool: return not on

func moment(id,f) -> String:
	var t: Array = think(f) if f else []
	return t[1] if t and t[0]==id else ""

func ripe(_f) -> bool: return on

func panel() -> Array:
	if spent>0.: return [words("SFINITO %.0f • subisci di più"%ceilf(spent),"c0a0a0")]
	if on:
		return [words("FURORE %.0f s%s"%[since,{"lupo":" • Lupo","aquila":" • Aquila","orso":" • Orso"}[totem] if spec=="totemico" else ""],"ff6a3a"),gauge("",c.pool/c.cap,"ff4a2a","",[[0.,.16,"ffffff"]])]
	return []

# He breaks everything within reach.
func roam(_g):
	var n := 0
	for i in 6:
		var prop: Dictionary = d.wreck(g,4.5)
		if prop.is_empty(): break
		g.land.debris.shatter(g,prop,flat(prop.at-g.hero.position).normalized())
		n += 1
	c.fx("ring",g.hero.position,"ferro",4.5)
	g.heft.kick(g.camera,.3,g.facing)
	if not n: g.say("Niente da spaccare qui intorno")
