extends RefCounted

# What stands on the hero and on each enemy at this moment, and for how long:
# gifts, wounds over time and weaknesses. It reads the rules (craft.gd), the
# arts (arts.gd) and the slow fight (duel.gd) and changes none of them;
# duel_hud.gd draws the lists. An entry is
# {title, icon, tint, left (-1 without an end), full, n (doses), bad}.
#
# A new buff, mark, wound over time or zone needs a line in one of these
# tables, or in HIDDEN when the player has no use for it: tests/auras.gd reads
# the sources of the classes and complains about any that is missing.
#
# title, symbol, colour. Buffs are looked up whole and then by what follows the
# dot, so that "might.inno" and "haste.inno" are one thing for the player.
const GIFTS := {
	"guard":["Fermezza","shield","ffb074"],
	"ossa":["Vestito d’ossa","bone","f0e8d0"],
	"strage":["Sete di strage","water","ff3a3a"],
	"guard.totem":["Totem dell’Orso","paw","e0b27a"],
	"haste.totem":["Totem dell’Aquila","feather","a8d8ff"],
	"might.totem":["Totem del Lupo","paw","ff8a5a"],
	"inno":["Inno","bell","ffcf74"],
	"assolo":["Assolo","feather","ff9ac8"],
	"artigli":["Artigli","paw","ff8a5a"],
	"capotre":["Artigli","paw","ff8a5a"],
	"capo":["Dono del branco","paw","e0a860"],
	"vincolo":["Vincolo di sangue","link-variant","9be070"],
	"grazia":["Grazia","heart-plus","ffe08a"],
	"presagio":["Presagio","eye","ffe9a8"],
	"offerta":["Offerta","heart","ff8a8a"],
	"runa":["Runa sull’arma","hammer","ffb050"],
	"corazza":["Corazza viva","shield","ff9060"],
	"agguato":["Agguato","domino-mask","b58cff"],
	"spalle":["Alle spalle","domino-mask","b58cff"],
	"intinto":["Lame avvelenate","bottle-tonic-plus","9fe05a"],
	"cento":["Mille Mani","gesture-tap","ffcf74"],
	"flusso":["Via dell’Acqua","waves","8ad0ff"],
	"specchi":["Specchi","drama-masks","e8c8ff"],
	"lucido":["Sogno lucido","eye","fff0ff"],
	"egida":["Egida","shield-sun","fff0b8"],
	"appostato":["Appostato","crosshairs","d8ffb0"],
	"scaglie":["Scaglie","shield","ff8a3a"],
	"drago":["Forma di drago","flare","ff8a3a"],
	"anima":["Possessione","ghost","ff9ad8"],
	"fame":["Possessione","ghost","ff9ad8"],
	"posseduto":["Possessione","ghost","ff9ad8"],
	"essenza":["Essenza","bottle-tonic-plus","ff7a4a"],
	"lama":["Lama evocata","fencing","b0c0ff"],
	"filo":["Filo arcano","sword","9ab0ff"],
	"primordio":["Forma primordiale","paw","ffb060"],
	"corte":["Corte dei morti","crown","c8f0b0"],
	"miracolo":["Miracolo","white-balance-sunny","fff0b8"],
	# From the talents and the spells of the masters (trades/).
	"talento":["Talento","star-four-points","ffe9a8"],
	"sfida":["Sfida","shield","ffb074"],
	"fumo":["Fumo","ghost","b0a8c0"],
	"quiete":["Quiete","candle","7fd0ff"],
	"ululato":["Ululato","paw","ff8a5a"],
	"tempra":["Tempra","anvil","ffb050"],
	"bacche":["Bacche","leaf","9be070"],
	"crisalide":["Crisalide","heart","ff8a8a"],
	"ballata":["Ballata","music-note","ff9ac8"]}
# Weaknesses of the hero.
const HARMS := {
	"frail":["Vulnerabile","heart-pulse","ff6a5a"],
	"lutto":["Senza lupo","paw","ff6a5a"]}
# On an enemy, whoever put it there. Marks first, then wounds over time.
const MARKS := {
	"fiacco":["Fiacco","undo-variant","d08aff"],
	"sonno":["Dorme","star-crescent","b8c0ff"],
	"dorme":["Dorme","star-crescent","b8c0ff"],
	"esposto":["Esposto","crosshairs","ffe05a"],
	"preda":["Preda","map-marker-path","ffd070"],
	"filo":["Legato","link-variant","ffe0c0"],
	"veleno":["Veleno","bottle-tonic-plus","9fe05a"],
	"el.gelo":["Gelato","snowflake","98dcff"],
	"el.fuoco":["In fiamme","flare","ff8a3a"],
	"vibra":["Vibrazione","bell-ring","ffb0d0"],
	"torpore":["Torpore","creation","cbb4ff"],
	"sigillo":["Sigillo","creation","ffe9a8"],
	"condanna":["Condanna","scale-balance","ffb84a"],
	"maledetto":["Maledetto","eye","a0ff80"],
	"paura":["Paura","ghost","c08aff"],
	"timore":["Timore","eye","b07aff"]}
const WOUNDS := {
	"squarcio":["Squarcio","axe","ff5a3c"],
	"veleno":["Veleno","bottle-tonic-plus","9fe05a"],
	"emorragia":["Emorragia","water","ff3a52"],
	"brace":["Brace","torch","ff7a3a"],
	"lama":["Sanguina","knife","ff6f8a"],
	"fuoco":["Brucia","flare","ff8a3a"],
	"peste":["Peste","mushroom","a8d84a"],
	"tomba":["Gelo di tomba","snowflake","9ad8ff"],
	"maledetto":["Maledetto","eye","a0ff80"],
	"ira":["Ira","flare","ff6a4a"],
	"spore":["Spore","mushroom","c0e05a"],
	"talento":["Ferita aperta","star-four-points","ffb08a"]}
# Circles on the ground: title, symbol, colour, whether they help who stands
# inside, whether they hurt or slow the enemies there.
const GROUNDS := {
	"crepa":["Terra rotta","bridge","c98a5a",false,true],
	"tela":["Ragnatela","link-variant","ffe0c0",false,true],
	"figura":["Figura","compass-rose","8ae0ff",false,true],
	"frattura":["Frattura","compass-rose","8ae0ff",false,true],
	"grazia":["Grazia","heart-plus","ffe08a",true,false],
	"germoglio":["Germoglio","leaf","9be070",true,false],
	"ciclone":["Ciclone","feather","a8c8ff",true,false],
	"radici":["Radici","tree","7ac860",false,true],
	"rune":["Cerchio runico","pentagram","c8a0ff",false,true],
	"muro":["Muro di scudi","castle","ffd9a0",true,true],
	"stendardo":["Stendardo","lighthouse-on","ffcf74",true,false],
	"faro":["Faro","lighthouse-on","fff6cc",true,true],
	"tentacoli":["Tentacoli","waves","5ad8c8",false,true],
	"marea":["Marea nera","waves","6ae0d8",true,true],
	"silenzio":["Silenzio","bell","e8e8ff",false,true],
	"tempesta":["Tempesta","flash","a8c8ff",false,true],
	"fumo":["Fumo","ghost","b0a8c0",true,true],
	"spine":["Spine","tree","9bd070",false,true],
	"guardiani":["Guardiani","white-balance-sunny","fff0b0",true,true],
	"turbine":["Turbine","axe","ff8a5a",false,true],
	"luna":["Luna","star-crescent","c8d8ff",false,true],
	"ballata":["Ballata","music-note","ff9ac8",true,false],
	"sangue":["Pozza di sangue","water","ff4a5a",false,true],
	"fame":["Fame","eye","9d7bff",false,true],
	"sonno":["Sonno","star-crescent","b8c0ff",false,true]}
# Moments shorter than a glance, clocks the rules keep for themselves, gifts
# already told by their circle, traps and pins that touch nobody yet. The
# spores already show as a wound.
const HIDDEN := ["swift.talenti","guard.vento","might.ripeti","might.ritmo","scambio","esilio","guard.muro","might.stendardo","guard.grazia","guard.marea","swift.marea","guard.orso","might.orso","swift.corvo",
	"zone.presagio","zone.tagliola","zone.ancora","zone.spore"]
# Renewed at every step while their reason lasts: there is no end to count.
const STEADY := ["capo","appostato","corte"]
# Marks worth a number, and marks whose effect comes before they fade.
const DOSES := ["veleno","vibra","torpore"]
const EARLY := {"vibra":1.,"condanna":1.}
# No enemy has this key.
const HERO := -1000000
const Kits = preload("res://war_kits.gd")
var g
# The longest each entry has been seen to last, to draw how much is gone.
var longest := {}
var passing := {}

func setup(game):
	g = game

# Once for every picture, before the lists are asked for.
func turn():
	longest = passing
	passing = {}

static func gift(id: String) -> Array:
	var known: Array = GIFTS.get(id,GIFTS.get(id.get_slice(".",1),[]) if "." in id else [])
	return known if known else Kits.face(id)

static func harm(id: String) -> Array:
	return HARMS.get(id,[])

# Two entries of the same name are one, with the longer of their times.
func put(list: Array,words: Array,left: float,bad: bool,n:=0,title:=""):
	if words.is_empty():
		return
	var name: String = title if title else words[0]
	for e in list:
		if e.title==name:
			e.left = maxf(e.left,left)
			e.n = maxi(e.n,n)
			return
	list.append({"title":name,"icon":words[1],"tint":Color(words[2]),"left":left,"full":0.,"n":n,"bad":bad})

func measure(owner: int,list: Array) -> Array:
	for e in list:
		if e.left<0.:
			continue
		var id := "%d %s"%[owner,e.title]
		var before: Array = longest.get(id,[0.,0.])
		# Put again, it starts from full.
		e.full = e.left if e.left>before[1]+.05 else maxf(before[0],e.left)
		passing[id] = [e.full,e.left]
	return list

func on_hero() -> Array:
	var list := []
	var arts = g.arts
	var duel = g.duel
	if g.forms.left>0.:
		put(list,["Ali di sangue","bat","ff5a6a"] if g.forms.vampire() else ["Forma di lupo","paw","ffb060"],g.forms.left/(3. if g.forms.illuminated else 1.),false)
	if arts.power>=0 and arts.left>0.:
		var plan: Array = arts.ORIGIN[arts.power]
		put(list,[plan[1],plan[2],plan[3]],arts.left,false)
	if duel.shielded>0.:
		put(list,GIFTS.guard,duel.shielded,false)
	if duel.ambush:
		put(list,GIFTS.agguato,-1.,false)
	if g.riposte>0.:
		put(list,["Risposta","sword-cross","ffe39a"],g.riposte,false)
	if g.resonance>0.:
		put(list,["Eco +12","bell-ring","8af0ff"],g.resonance,false)
	if g.chorus.blessing>0:
		put(list,["Coro","music-note","ffe08a"],g.chorus.blessing,false)
	if duel.shell>=1.:
		put(list,["Riparo","shield","d8ecff"],duel.lasting,false,int(duel.shell))
	if duel.tactical:
		for id in duel.woes:
			var w: Array = duel.Rules.WOES[id]
			put(list,w,duel.woes[id].left,true,int(duel.woes[id].n) if duel.woes[id].n>1. else 0)
	if not g.craft.active:
		return measure(HERO,list)
	var c = g.craft.c
	if c.shield>=1.:
		put(list,["Scudo","shield","a8d8ff"],c.shield_left,false,int(c.shield))
	for z in c.zones:
		if GROUNDS.has(z.id) and GROUNDS[z.id][3] and c.flat(z.pos-g.hero.position).length()<=z.r:
			put(list,GROUNDS[z.id],z.left,false)
	for id in c.buffs:
		if id in HIDDEN:
			continue
		var left: float = c.buffs[id].left
		if id.get_slice(".",1) in STEADY:
			left = -1.
		elif id.ends_with(".totem"):
			# The gift is renewed while the totem stands.
			for m in c.company("totem"):
				if m.gift==id:
					left = m.left
		var bad := not harm(id).is_empty()
		put(list,harm(id) if bad else gift(id),left,bad)
	return measure(HERO,list)

# "still" also names the moment in which an enemy cannot move.
func on_foe(f,still:=true) -> Array:
	var list := []
	var k: int = f.key
	if f.get("apart") and f.apart>0.:
		put(list,["Isolato","link-variant","b8c0ff"],f.apart,true)
	elif still and f.root>.15:
		put(list,["Fermo","lock","9fe8ff"],f.root,true)
	if g.duel.tactical:
		for id in f.held:
			put(list,g.duel.Rules.HOLDS[id],f.held[id][0],not id in ["feroce_t","scudo_t","difeso"])
	# What the gifts of a champion are doing now: ranks.gd.
	if f.gifts and g.Ranks.has(f,g.Ranks.ARMOUR) and f.bare>0.:
		put(list,["Corazza aperta","shield","ffb04a"],f.bare,true)
	if f.get("split") and f.split>0.:
		put(list,["Scudo spezzato","shield","ffb04a"],f.split,true)
	if f.get("rage") and f.rage>0.:
		put(list,["Feroce","flash","ff5a34"],f.rage,false)
	if f.hurry:
		put(list,["Furia","flash","ff5a34"],-1.,false)
	if f.gifts and g.Ranks.has(f,g.Ranks.SHIELDED) and g.Ranks.escorted(g,f):
		put(list,["Scorta","account-group","f0c860"],-1.,false)
	for w in g.arts.wounds:
		if w.key!=k or not w.has("id"):
			continue
		var left: float = w.wait+(w.times-1)*w.every
		if w.id=="rot":
			var main: Array = g.duel.Lore.main_(g,KEY_J)
			put(list,[main[0],main[1],w.tint],left,true)
		else:
			put(list,WOUNDS[w.id],left,true)
	if not g.craft.active:
		return measure(k,list)
	var c = g.craft.c
	for id in c.marks.get(k,{}):
		if Kits.face(id):
			put(list,Kits.face(id),c.marks[k][id].left,true,int(c.marks[k][id].n) if c.marks[k][id].n>1. else 0)
			continue
		var m: Dictionary = c.marks[k][id]
		if not id in HIDDEN and m.n>0.:
			put(list,MARKS.get(id,[]),maxf(0.,m.left-EARLY.get(id,0.)),true,int(m.n) if id in DOSES else 0)
	for d in c.dots:
		if d.k==k:
			put(list,Kits.face(d.id) if Kits.face(d.id) else WOUNDS.get(d.id,WOUNDS.get(d.id.get_slice(".",0),[])),d.wait+(d.times-1)*d.every,true)
	for z in c.zones:
		if GROUNDS.has(z.id) and GROUNDS[z.id][4] and c.flat(z.pos-f.actor.position).length()<=z.r:
			put(list,GROUNDS[z.id],z.left,true)
	return measure(k,list)

# Whole seconds, and tenths when it is about to end.
static func clock(left: float) -> String:
	if left<0.:
		return ""
	if left>=60.:
		return "%d:%02d"%[int(left)/60,int(left)%60]
	return "%.1f"%left if left<3. else "%d"%ceili(left)
