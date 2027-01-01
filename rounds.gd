extends RefCounted

# Discs, rings and shaded boxes as pictures made once. In the web export every
# draw_circle, draw_arc and draw_polygon makes new buffers on the graphics
# chip each time it is drawn again: a fight that redraws them at every frame
# made thousands a second. A picture stretched over a box makes none.
const SIDE := 192
# Room for the soft edge around the round.
const EDGE := .97
static var made := {}

# A full disc.
static func disc(on: CanvasItem,at: Vector2,r: float,tint: Color):
	stamp(on,ring_of(0.),at,r,tint)

# A ring "wide" across, its middle at "r" like draw_arc.
static func ring(on: CanvasItem,at: Vector2,r: float,wide: float,tint: Color):
	stamp(on,ring_of(hollow(r,wide)),at,r+wide*.5,tint)

# The share of the radius that such a ring leaves empty.
static func hollow(r: float,wide: float) -> float:
	return snappedf((r-wide*.5)/(r+wide*.5),.01)

static func stamp(on: CanvasItem,picture: Texture2D,at: Vector2,r: float,tint: Color):
	var half := Vector2.ONE*r/EDGE
	on.draw_texture_rect(picture,Rect2(at-half,half*2.),false,tint)

# White, empty inside this share of the radius.
static func ring_of(inner: float) -> Texture2D:
	if not made.has(inner):
		var image := Image.create_empty(SIDE,SIDE,false,Image.FORMAT_RGBA8)
		var r := SIDE*.5*EDGE
		for y in SIDE:
			for x in SIDE:
				var far := Vector2(x+.5-SIDE*.5,y+.5-SIDE*.5).length()
				var there := clampf(r-far+.5,0.,1.)
				if inner>0.:
					there *= clampf(far-r*inner+.5,0.,1.)
				image.set_pixel(x,y,Color(1,1,1,there))
		image.generate_mipmaps()
		made[inner] = ImageTexture.create_from_image(image)
	return made[inner]

# A full disc with the light and the shade of this radial gradient.
static func dome(on: CanvasItem,at: Vector2,r: float,tint: Color,shade: GradientTexture2D):
	if not made.has("dome"):
		var image := Image.create_empty(SIDE,SIDE,false,Image.FORMAT_RGBA8)
		var span := shade.fill_from.distance_to(shade.fill_to)
		for y in SIDE:
			for x in SIDE:
				var off := Vector2(x+.5-SIDE*.5,y+.5-SIDE*.5)
				var c := shade.gradient.sample((off/(SIDE*EDGE)+Vector2(.5,.5)).distance_to(shade.fill_from)/span)
				c.a *= clampf(SIDE*.5*EDGE-off.length()+.5,0.,1.)
				image.set_pixel(x,y,c)
		image.generate_mipmaps()
		made["dome"] = ImageTexture.create_from_image(image)
	stamp(on,made["dome"],at,r,tint)

# A square standing on its corner, "r" from the middle to each corner.
static func diamond(on: CanvasItem,at: Vector2,r: float,tint: Color):
	if not made.has("diamond"):
		var image := Image.create_empty(64,64,false,Image.FORMAT_RGBA8)
		for y in 64:
			for x in 64:
				image.set_pixel(x,y,Color(1,1,1,clampf(31.-absf(x-31.5)-absf(y-31.5)+.5,0.,1.)))
		image.generate_mipmaps()
		made["diamond"] = ImageTexture.create_from_image(image)
	var half := Vector2.ONE*r*32./31.
	on.draw_texture_rect(made["diamond"],Rect2(at-half,half*2.),false,tint)

# A frame of four full boxes: an empty draw_rect is a line, and makes buffers.
static func frame(on: CanvasItem,box: Rect2,tint: Color,wide: float):
	var b := box.grow(wide*.5)
	on.draw_rect(Rect2(b.position,Vector2(b.size.x,wide)),tint)
	on.draw_rect(Rect2(b.position+Vector2(0,b.size.y-wide),Vector2(b.size.x,wide)),tint)
	on.draw_rect(Rect2(b.position+Vector2(0,wide),Vector2(wide,b.size.y-wide*2.)),tint)
	on.draw_rect(Rect2(b.position+Vector2(b.size.x-wide,wide),Vector2(wide,b.size.y-wide*2.)),tint)

# From the full colour at the top to almost half of it below.
static func fall(on: CanvasItem,box: Rect2,tint: Color):
	on.draw_texture_rect(slope("fall",Color.WHITE,Color(.55,.55,.55),false),box,false,tint)

# From the full colour at the left to nothing at the right, or the contrary.
static func fade(on: CanvasItem,box: Rect2,tint: Color,left:=true):
	var clear := Color(1,1,1,0)
	on.draw_texture_rect(slope("left",Color.WHITE,clear,true) if left else slope("right",clear,Color.WHITE,true),box,false,tint)

static func slope(id: String,from: Color,to: Color,across: bool) -> Texture2D:
	if not made.has(id):
		var many := 64
		var image := Image.create_empty(many if across else 1,1 if across else many,false,Image.FORMAT_RGBA8)
		for i in many:
			image.set_pixel(i if across else 0,0 if across else i,from.lerp(to,(i+.5)/many))
		made[id] = ImageTexture.create_from_image(image)
	return made[id]
