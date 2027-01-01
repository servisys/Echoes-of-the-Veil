extends RefCounted

# The page at the end of a fight of the bench (war_bench.gd): the last fights
# side by side, one column each, the newest in gold.
const Tale = preload("res://tale.gd")
const LINES := [["Durata","time"],["Vita persa","hurt"],["Interruzioni riuscite","cuts"],["Danni evitati","avoided"],["Creature perdute","lost"],["Abilità usate","used"],
	["Da colpi leggeri","light"],["Da colpi preparati","prepared"],["Vita recuperata","healed"],["Magie nemiche andate a segno","through"],["Creature evocate","raised"],["Risorse sprecate","wasted"],["Abilità non valide","invalid"],["Lanci tuoi perduti","broken"],["Tempo in movimento","moved"]]
# What is read at once; the rest is behind "Dettagli".
const FIRST_ := ["time","hurt","cuts","avoided","lost","used"]
const SHOWN := 4

static func write(t: Dictionary,id: String) -> String:
	if id=="time": return "%d:%02d"%[int(t.time)/60,int(t.time)%60]
	if id=="moved": return "%d%%"%roundi(100.*t.moved/maxf(1.,t.time))
	return str(roundi(t[id]))

# The two greatest of a count, as words.
static func top(count: Dictionary,form: String) -> String:
	var keys := count.keys()
	keys.sort_custom(func(a,b): return count[a]>count[b])
	return ", ".join(keys.slice(0,3).filter(func(k): return count[k]>0).map(func(k): return form%[k,roundi(count[k])]))

# What killed the hero, and the one thing that would have helped.
static func story(g,t: Dictionary) -> String:
	if t.won: return "Li hai battuti tutti e tre."
	var most := ""
	for k in t.wounds:
		if not most or t.wounds[k]>t.wounds[most]: most = k
	var out: String = "Ti ha abbattuto: %s."%t.by
	if not most: return out
	var guard: String = {"guerriero":"Parata","mago":"Specchio","negromante":"Cerchia"}[t["class"]]
	var cure := "premi %s quando si accende"%guard
	for id in g.duel.Rules.SPELLS:
		if g.duel.Rules.SPELLS[id][0]==most and g.duel.Rules.SPELLS[id][2]: cure = "premi Interrompi mentre la lancia"
	if most=="Colpi leggeri": cure = {"guerriero":"batti prima il Guaritore, così lo scontro dura meno","mago":"tre glifi di Gelo bloccano chi ti è addosso","negromante":"tieni in piedi il Guardiano e usa Provoca"}[t["class"]]
	return out+" Ti ha ferito di più: %s. La prossima volta %s."%[most,cure]

static func details(t: Dictionary) -> String:
	var out := ""
	var wounds := top(t.wounds,"%s %d")
	if wounds: out += "Danni maggiori: %s.\n"%wounds
	var why := top(t.why,"%s (%d)")
	if why: out += "Perché alcune abilità non sono partite: %s."%why
	return out.strip_edges()

static func open(g,yard,full:=false):
	var list: Array = yard.tries.slice(-SHOWN)
	var last: Dictionary = list[-1]
	g.close()
	g.reset_touch()
	g.panel = PanelContainer.new()
	g.panel.name = "Report"
	var page = g.style(Tale.PAGE+"fa")
	page.set_content_margin_all(14.)
	page.border_color = Color("8a6a3f")
	g.panel.add_theme_stylebox_override("panel",page)
	var k: Dictionary = Tale.scale_of(g)
	var size_: int = k.answer-3
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation",6)
	g.panel.add_child(box)
	line(box,"VITTORIA" if last.won else "SCONFITTA",k.title,Color("f0d6a0") if last.won else Color("ff9a86"),Tale.TITLE,true)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	var inside := VBoxContainer.new()
	inside.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inside.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scroll.add_child(inside)
	var said := line(inside,story(g,last),k.answer,Color("fff0d0"))
	said.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var grid := GridContainer.new()
	grid.columns = 1+list.size()
	grid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	grid.add_theme_constant_override("h_separation",14)
	grid.add_theme_constant_override("v_separation",3)
	inside.add_child(grid)
	line(grid,"Tentativo",size_,Color("b8a78c"))
	for i in list.size():
		var t: Dictionary = list[i]
		line(grid,"%d • %s"%[yard.tries.size()-list.size()+i+1,yard.d.Lore.Vocations.page(t["class"]).name],size_,tone(i,list),null,true)
	line(grid,"Esito",size_,Color("b8a78c"))
	for i in list.size():
		line(grid,"Vittoria" if list[i].won else "Sconfitta",size_,Color("a8e08a") if list[i].won else Color("ff9a86"),null,true)
	for row in LINES:
		if not full and not row[1] in FIRST_: continue
		if row[1] in ["lost","raised"] and not list.any(func(t): return t["class"]=="negromante"): continue
		line(grid,row[0],size_,Color("b8a78c"))
		for i in list.size(): line(grid,write(list[i],row[1]),size_,tone(i,list),null,true)
	if full:
		var words := line(inside,details(last),size_,Color("efe3cb"))
		words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var answers := HBoxContainer.new()
	answers.add_theme_constant_override("separation",8)
	box.add_child(answers)
	var rows := [["Riprova",yard.again.bind(g)],["Cambia classe",yard.welcome.bind(g)],["Meno dettagli" if full else "Dettagli",open.bind(g,yard,not full)]]
	if yard.Road.chosen: rows.append(["Torna al gioco",yard.Pages.leave.bind(g)])
	for row in rows:
		var b: Button = preload("res://folio.gd").answer(g,row[0],row[1])
		b.add_theme_font_size_override("font_size",k.answer)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size.y = k.row
		answers.add_child(b)
	var tall: float = minf(k.tall,k.title+k.row+90.+((LINES.size() if full else FIRST_.size())+6)*(size_*1.4+3.))
	g.place(g.panel,-k.width*.5,-tall*.5,k.width,tall,.5,.5)

static func tone(i: int,list: Array) -> Color:
	return Color("ffda78") if i==list.size()-1 else Color("d8ccb4")

static func line(to: Node,words: String,size_: int,tint: Color,face=null,middle:=false) -> Label:
	var l := Label.new()
	l.text = words
	l.add_theme_font_override("font",face if face else Tale.BOLD)
	l.add_theme_font_size_override("font_size",size_)
	l.add_theme_color_override("font_color",tint)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if middle: l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	to.add_child(l)
	return l
