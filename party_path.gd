extends "res://path.gd"

# A member of a group on their own screen: level comes from the victories the
# host has counted, and there are no talents to spend.
var victories := 0

func level() -> int:
	return preload("res://party_arena.gd").level(victories)

func xp() -> int:
	return THRESHOLDS[level()-1]

func available() -> int:
	return 0

func progress() -> String:
	return "Liv. %d  •  %d %s"%[level(),victories,"vittoria" if victories==1 else "vittorie"]

func read(me: Dictionary):
	victories = me.wins
	job = me.job
	vocation = me.vocation
	spec = me.spec
	rise = me.rise
	risen = me.risen
	origin = me.origin
