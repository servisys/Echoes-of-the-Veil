extends RefCounted

# The page of Ivo's mounts: the animals of all peoples above, the four coats of the one
# chosen below. It can be looked at and used to change mount from anywhere;
# buying needs Ivo, see refusal() in ride.gd.
const Mounts = preload("res://mounts.gd")
const Folio = preload("res://folio.gd")
const PAGE := 23
const TINTS := ["7a5230","3f6a48","5a5f78","9a6a2c","4a3a68","6a2a1c","55585e","8a5a30","4a3a34","2f5a5a","5f4426","66707a"]

static func open(g,kind:=-1):
	var ride = g.ride
	var level: int = g.path.level()
	if kind<0:
		kind = ride.mine/4 if ride.mine>=0 else Mounts.own(g.path.origin)
	var main := Folio.shell(g,2)
	# When the phone turns or the window changes, stay on this page.
	for child in g.panel.get_children():
		if child is Folio.Glass:
			child.again = open.bind(g,kind)
	Folio.heading(main,"Cavalcature   •   "+("Dal livello %d, da Ivo al suo carro"%Mounts.FIRST if level<Mounts.FIRST else ("Fino al livello %d solo quella del tuo popolo"%Mounts.ANY if level<Mounts.ANY else "Tocca un animale, poi scegli il mantello")))
	var animals := HFlowContainer.new()
	animals.name = "Animals"
	animals.add_theme_constant_override("h_separation",26)
	main.add_child(animals)
	for i in Mounts.KINDS.size():
		var b := Folio.Emblem.new()
		b.name = "Animal%d"%i
		b.mount = i*4
		b.tint = Color(TINTS[i])
		b.side = 84.
		b.lit = i==kind
		b.locked = level<Mounts.needed(i,g.path.origin)
		b.caption = Mounts.KINDS[i].replace(" ","\n") if " " in Mounts.KINDS[i] else Mounts.KINDS[i]
		b.tooltip_text = Mounts.KINDS[i]+" "+Mounts.ORIGINS[i]
		b.pressed.connect(open.bind(g,i))
		if Folio.paired(g):
			b.mouse_filter = Control.MOUSE_FILTER_PASS
		animals.add_child(b)
	Folio.heading(main,Mounts.KINDS[kind]+", la cavalcatura "+Mounts.ORIGINS[kind])
	var list := []
	for i in 4:
		var id := kind*4+i
		var coat: Dictionary = Mounts.COATS[kind][i]
		var entry := {"id":"Mount%d"%id,"mount":id,"tint":TINTS[kind],"title":coat.name,"line":coat.line,"on":ride.has(id)}
		if ride.has(id):
			entry.more = "È la tua cavalcatura: chiamala con X." if id==ride.mine else "È già tua."
			if id==ride.mine:
				entry.badge = "In uso"
			else:
				entry.verb = "Usa questa"
				entry.off = ride.passive()
				entry.why = "Prima scendi."
				entry.act = func():
					ride.pick(g,id)
					open(g,kind)
		else:
			entry.price = Mounts.PRICE[i]
			entry.verb = "Compra"
			entry.why = ride.refusal(g,id)
			entry.off = entry.why!=""
			if not entry.off:
				entry.more = "Corre come tutte le altre: cambia l’aspetto."
			entry.act = func():
				var paid: bool = ride.buy(g,id)
				open(g,kind)
				if paid:
					ride.Foley.play(g.land,"coins",-6.,1.)
					g.say("%s è tuo   •   X Chiama"%coat.name)
		list.append(entry)
	Folio.shelf(g,PAGE,main,"paw",Folio.named(list),104.,30)
	var by := Folio.words(("Sella di naminoff" if Mounts.MAKERS[kind]=="" else "Dal modello "+Mounts.MAKERS[kind]+(", sella di naminoff" if kind>0 else ""))+" • sketchfab.com • CC BY 4.0, modificato",13,"8f8674")
	by.name = "Makers"
	main.add_child(by)
	Folio.footer(g,PAGE,main,"Mount%d"%(ride.mine if ride.mine>=0 and ride.mine/4==kind else kind*4))
