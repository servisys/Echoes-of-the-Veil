extends Control

# A single 48-unit drawing space keeps silhouettes legible at touch scale.
var item := 0
# On a tile the picture stands alone, without its disc.
var bare := false
const GOLD := Color("e6bb75")
const LIGHT := Color("fff0cb")
const IRON := Color("818d99")
const INK := Color("10141d")
const TINT := ["a4a8a6","c0d8e1","73cbc7","bb7c51","ec9b4c","8fc0ee","b46953","52a7ac","69ded5","e05b69","ffac42","cb4859"]

func _init(id: int):
	item = id
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	position = Vector2(9,12)
	size = Vector2(48,48)

func gem(at: Vector2,r: float,c: Color):
	var a := at+Vector2.UP*r
	var b := at+Vector2.RIGHT*r*.74
	var d := at+Vector2.DOWN*r
	var e := at+Vector2.LEFT*r*.74
	draw_colored_polygon([a,b,d,e],c.darkened(.25))
	draw_colored_polygon([a,d,e],c)
	draw_polyline([a,b,d,e,a],GOLD,1.3,true)
	draw_line(a,e,LIGHT,1.6,true)

func _draw():
	if item>=100:
		var find: Array = preload("res://loot.gd").FINDS[item-100]
		if not bare:
			draw_circle(Vector2(24,24),23,INK)
			draw_arc(Vector2(24,24),22,.2,TAU-.2,40,Color(preload("res://loot.gd").COLORS[find[2]]).darkened(.35),1.25,true)
		draw_texture_rect(preload("res://loot.gd").icon(item-100),Rect2(-2,-2,52,52),false)
		return
	var dye := Color(TINT[item] if item<12 else ["87dbaa","83e6dc","f4af66","db7692","b9a2ff","87bbff"][item-12])
	if not bare:
		draw_circle(Vector2(24,24),23,INK)
		draw_arc(Vector2(24,24),22,.2,TAU-.2,40,dye.darkened(.42),1.25,true)
	match item:
		12,13,14,15,16,17:
			draw_arc(Vector2(24,28),12,0,TAU,32,GOLD,4,true)
			draw_arc(Vector2(24,28),10,.4,2.4,16,LIGHT,1.4,true)
			gem(Vector2(24,15),8,dye)
		0,1:
			draw_set_transform(Vector2(24,24),.72)
			draw_line(Vector2(0,6),Vector2(0,18),Color("95664c"),5,true)
			draw_colored_polygon([Vector2(-4,7),Vector2(-3,-13),Vector2(0,-21),Vector2(3,-13),Vector2(4,7)],IRON)
			draw_colored_polygon([Vector2(0,7),Vector2(0,-21),Vector2(3,-13),Vector2(4,7)],dye)
			draw_line(Vector2(-9,8),Vector2(9,8),GOLD,3,true)
			draw_circle(Vector2(0,18),3,GOLD)
			if item==1:
				gem(Vector2(0,7),4,Color("65b9de"))
		2:
			draw_line(Vector2(13,40),Vector2(30,14),Color("a77345"),4,true)
			draw_arc(Vector2(30,15),9,0,PI,16,GOLD,2,true)
			gem(Vector2(30,14),9,dye)
		3:
			draw_colored_polygon([Vector2(10,11),Vector2(29,11),Vector2(26,26),Vector2(39,31),Vector2(40,37),Vector2(13,37)],dye)
			for y in [13,20,27]:
				draw_line(Vector2(12,y),Vector2(28,y-1),GOLD,2,true)
			draw_line(Vector2(13,37),Vector2(39,37),IRON,4,true)
		4,5:
			draw_circle(Vector2(24,24),14,dye.darkened(.6))
			draw_arc(Vector2(24,24),15,0,TAU,32,dye,3,true)
			gem(Vector2(24,24),11,dye)
		6,7:
			draw_colored_polygon([Vector2(16,12),Vector2(31,12),Vector2(40,38),Vector2(8,38)],dye)
			draw_line(Vector2(21,17),Vector2(17,37),dye.darkened(.5),3,true)
			draw_line(Vector2(27,17),Vector2(32,37),dye.darkened(.5),3,true)
			gem(Vector2(24,13),6,GOLD)
		8,9,10:
			draw_polyline([Vector2(10,11),Vector2(24,24),Vector2(38,11)],GOLD,2,true)
			gem(Vector2(24,29),11,dye)
		11:
			draw_rect(Rect2(19,8,10,14),IRON)
			draw_circle(Vector2(24,28),12,dye)
			draw_arc(Vector2(24,28),12,0,TAU,24,LIGHT,1.4,true)
			draw_line(Vector2(17,11),Vector2(31,11),GOLD,4,true)
			draw_circle(Vector2(20,24),3,LIGHT)
