extends RefCounted

# The painted icons of the abilities: one sheet, each picture whole to its
# frame. scripts/spell_icons.py lays the sheet in this order. What has no
# picture yet shows its old symbol on its own colour, in the same frame.
const SHEET = preload("res://assets/icons/spells.webp")
const Emblem = preload("res://emblem.gd")
const Rounds = preload("res://rounds.gd")
const COLUMNS := 8
const CELL := 128.
const NAMES := [
	"scudata","parata","contrattacco","affondo","guardia","grido","provoca","spazzata",
	"fermezza","carica","muro","tempo","vessillo","g_fuoco","g_gelo","g_arcano",
	"lancia","specchio","memoria","agnello","doppia","gelo","fuoco","meteora",
	"cuspide","ripeti","assalto","lama","guardiano","spettro","cerchia","armata",
	"sacrificio","tributo","sifone","ossa","schiera","peste","falce","interrompi",
	"schiva","tonico","arma","salta","fiato","cornice","vuota"]
# The arts of the class and of the path, by the short name of arts.gd.
const ARTS := {"Fermezza":"fermezza","Carica":"carica","Muro":"muro","Tempo":"tempo","Stendardo":"vessillo","Vessillo":"vessillo","Gelo":"gelo","Fuoco":"fuoco","Meteora":"meteora","Cuspide":"cuspide","Ripeti":"ripeti","Sifone":"sifone","Ossa":"ossa","Schiera":"schiera","Peste":"peste","Falce":"falce","Fiato":"fiato"}

static func piece(name_: String) -> Rect2:
	var i: int = NAMES.find(name_)
	return Rect2(i%COLUMNS*CELL,i/COLUMNS*CELL,CELL,CELL)

# Not painted yet.
const MISSING := "contrattacco guardia grido provoca spazzata fermezza carica muro tempo vessillo g_arcano specchio memoria agnello doppia gelo fuoco meteora cuspide ripeti guardiano spettro cerchia armata sacrificio sifone ossa schiera peste falce arma salta fiato"
static func has(name_: String) -> bool: return NAMES.has(name_) and not name_ in MISSING.split(" ")

# "shade" colours the picture: white as painted, darker when it cannot be used.
static func put(on: CanvasItem,name_: String,symbol: String,tint: Color,box: Rect2,shade:=Color.WHITE):
	if has(name_):
		on.draw_texture_rect_region(SHEET,box,piece(name_),shade)
		return
	on.draw_rect(box.grow(-box.size.x*.05),Color("17100c").lerp(tint,.42)*shade)
	on.draw_texture_rect_region(Emblem.SHEET,box.grow(-box.size.x*.13),Emblem.piece(symbol),tint.lightened(.35)*shade)
	on.draw_texture_rect_region(SHEET,box,piece("cornice"),shade)

static func empty(on: CanvasItem,box: Rect2):
	on.draw_texture_rect_region(SHEET,box,piece("vuota"))

# How much of a rest is left, as the hand of a clock that uncovers the picture:
# 32 pictures made once, because a wedge drawn by hand makes buffers each time.
const STEPS := 32
const WEDGE := 48
static var clock: Texture2D
static func sweep(on: CanvasItem,box: Rect2,part: float,dark:=.72):
	if part<=0.:
		return
	if not clock:
		var image := Image.create_empty(WEDGE*8,WEDGE*4,false,Image.FORMAT_LA8)
		var bytes := PackedByteArray()
		bytes.resize(WEDGE*8*WEDGE*4*2)
		var angles := PackedFloat32Array()
		for y in WEDGE:
			for x in WEDGE:
				angles.append(fposmod(Vector2(x+.5-WEDGE*.5,y+.5-WEDGE*.5).angle()+PI*.5,TAU)/TAU)
		for n in STEPS:
			var gone := 1.-float(n+1)/STEPS
			for y in WEDGE:
				var at := ((n/8*WEDGE+y)*WEDGE*8+n%8*WEDGE)*2
				for x in WEDGE:
					bytes[at+x*2+1] = 255 if angles[y*WEDGE+x]>=gone else 0
		image = Image.create_from_data(WEDGE*8,WEDGE*4,false,Image.FORMAT_LA8,bytes)
		clock = ImageTexture.create_from_image(image)
	var i := clampi(ceili(part*STEPS)-1,0,STEPS-1)
	on.draw_texture_rect_region(clock,box.grow(-box.size.x*.05),Rect2(i%8*WEDGE,i/8*WEDGE,WEDGE,WEDGE).grow(-.5),Color(1,1,1,dark))
