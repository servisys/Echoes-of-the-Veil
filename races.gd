extends RefCounted

# What a people decides besides its look: the classes it can be born to and its
# six scores (Strength, Dexterity, Constitution, Intelligence, Wisdom,
# Charisma: they add up to 3, no more than 2 each). In the order of ORIGINS of
# path.gd, where a new people always goes last: a save keeps the number.
#
# The rule holds when a character is created. Who exists keeps the class.
const CLASSES := [
	["guerriero","mago","ladro","ranger","chierico","negromante","paladino","monaco","warlock","bardo","burattinaio","cartografo"],
	["guerriero","mago","ladro","ranger","chierico","monaco","stregone","druido","bardo","tessitore","onironauta"],
	["guerriero","ranger","chierico","barbaro","paladino","burattinaio","forgiatore","architetto","cartografo"],
	["guerriero","ladro","ranger","barbaro","monaco","stregone","druido","branco"],
	["guerriero","mago","ladro","chierico","negromante","warlock","emomante","tessitore","onironauta","architetto"],
	["guerriero","ladro","ranger","barbaro","stregone","warlock","emomante","branco"],
	["mago","ladro","ranger","stregone","warlock","burattinaio","forgiatore","cartografo"],
	["ladro","ranger","chierico","monaco","druido","bardo","onironauta","burattinaio"],
	["guerriero","barbaro","paladino","negromante","emomante","branco","forgiatore","architetto"],
	["guerriero","mago","ladro","ranger","chierico","paladino","stregone","druido","bardo","onironauta"],
	["guerriero","ranger","chierico","barbaro","paladino","monaco","stregone","branco"],
	["guerriero","negromante","barbaro","druido","emomante","tessitore","branco","architetto"]]
const SCORES := [[1,1,1,0,0,0],[0,2,0,0,1,0],[1,0,2,0,0,0],[2,0,0,0,1,0],[0,0,1,1,0,1],[2,0,1,0,0,0],[0,2,0,1,0,0],[0,2,0,0,0,1],[1,0,2,0,0,0],[0,1,0,0,0,2],[2,0,1,0,0,0],[1,0,2,0,0,0]]
# How the name of a people sounds in "non è un mestiere per ...".
const MANY := ["gli Umani","gli Elfi","i Nani","i Ferini","i Morvani","gli Orchi","i Goblin","i Poggiani","gli Orchi ferrigni","i Mezzelfi","i Mezzorchi","i Troll"]
# Under a medallion, where a long name has no room.
const SHORT := {1:"Elfo",8:"Ferrigno"}

static func classes(origin: int) -> Array:
	return CLASSES[origin] if origin in range(CLASSES.size()) else CLASSES[0]

static func scores(origin: int) -> Array:
	return SCORES[origin] if origin in range(SCORES.size()) else SCORES[0]

static func allows(origin: int,vocation: String) -> bool:
	return vocation in classes(origin)

# The class to show first when the one in hand is not for this people.
static func near(origin: int,vocation: String) -> String:
	return vocation if allows(origin,vocation) else classes(origin)[0]
