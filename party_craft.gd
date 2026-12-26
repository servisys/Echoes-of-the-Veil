extends "res://solo_arena.gd"

# The rules of the class as a member of a group sees them on their own screen.
# Nothing is played here: the host does it (party_arena.gd) and sends pictures,
# and this copy holds them where bar, buttons and advice already look.
class Shadow extends "res://classes/base.gd":
	var body := 0
	var say := ""
	func stance(_c) -> int: return body
	func status(_c) -> String: return say

class Mirror extends "res://craft.gd":
	var hint := -1
	func advise() -> int: return hint
	# The class starts on the host: here it only has a name and a page.
	func clear(waits:=false):
		rules = []
		super(waits)

func sync(_game): pass
func tick(_dt: float): pass

# In a group the class plays all its arts, also those of the first six.
func native() -> bool: return false

func read(game,me: Dictionary):
	g = game
	active = me.vocation!=""
	if not active:
		return
	if not c:
		c = Mirror.new()
	c.setup(self,me.vocation,me.spec,g.party.Arena.level(me.wins),me.rise)
	if not c.trade is Shadow:
		var shadow := Shadow.new()
		shadow.page = c.trade.data()
		c.trade = shadow
	var art: Dictionary = me.get("art",{})
	if art.is_empty():
		return
	c.pool = art.pool
	c.cap = art.cap
	c.wait = art.wait.duplicate()
	c.window = art.window.duplicate()
	c.shield = art.shield
	c.hint = art.advice
	c.trade.say = art.say
	c.trade.body = me.duel.body
	c.calm = 0. if me.duel.war else 99.
	length = me.duel.reach
	figure = art.figure
