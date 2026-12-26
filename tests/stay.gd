extends SceneTree
# Enters a private group and stays, standing still: says how long the entry took,
# every drop, and whether the host was still the same one afterwards.
#   ECHOES_STAY  seconds to stay once inside
#   ECHOES_POKE  seconds between plain requests to the host, 0 for none
# Ends with PASS only if there was no drop.

const END := "END drops=%d restarts=%d entry=%.1f"

var from := Time.get_ticks_msec()

func _initialize():
	run.call_deferred()

func now() -> float:
	return (Time.get_ticks_msec()-from)/1000.

func tell(what: String):
	print("STAY %7.1f  %s"%[now(),what])

func run():
	var stay := OS.get_environment("ECHOES_STAY").to_float()
	var poke := OS.get_environment("ECHOES_POKE").to_float()
	var game = preload("res://world.tscn").instantiate()
	root.add_child(game)
	var party = game.party
	var asking := HTTPRequest.new()
	asking.timeout = 10
	root.add_child(asking)
	var proof := ""
	var entered := -1.
	var inside := false
	var drops := 0
	var restarts := 0
	var next_poke := poke
	var minute := 1
	while entered<0 or now()-entered<stay:
		await process_frame
		var here: bool = party.players.has(party.slot) and party.resume_key!=""
		if here and not inside:
			if entered<0:
				entered = now()
				tell("ENTERED")
			else:
				var same: bool = party.resume_key==proof
				restarts += 0 if same else 1
				tell("BACK, "+("same place" if same else "place lost: host restarted, or away over 20 s"))
			proof = party.resume_key
		elif inside and not here:
			drops += 1
			tell("DROPPED")
		inside = here
		if party.stopped:
			tell("GAVE UP: "+game.status.text)
			if entered>=0:
				tell(END%[drops,restarts,entered])
			quit(1)
			return
		if entered>=0 and now()-entered>=minute*60.:
			tell("%d min, %s"%[minute,"inside" if inside else "outside"])
			minute += 1
		if poke>0 and entered>=0 and now()-entered>=next_poke:
			next_poke += poke
			asking.request(party.session.endpoint.replace("wss://","https://"))
	tell(END%[drops,restarts,entered])
	if inside and drops==0:
		print("PASS stay")
	quit(0 if inside and drops==0 else 1)
