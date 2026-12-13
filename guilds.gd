extends RefCounted

const NAMES = ["Cervi d’Argento","Corvi di Cenere","Custodi del Guado","Lanterne del Velo"]
var charters := {}
var invitations := {}

func membership(seat: int) -> int:
	for id in charters:
		if seat in charters[id].members:
			return id
	return -1

func clear_invitations(id):
	for target in invitations.keys():
		if invitations[target]==id:
			invitations.erase(target)

func change(seat: int, action: String, target: int, online: Dictionary) -> bool:
	var id := membership(seat)
	if not online.has(seat):
		return false
	if id<0:
		match action:
			"found":
				if target<0 or target>=NAMES.size() or charters.has(target):
					return false
				charters[target] = {"members":[seat],"glory":0}
			"accept","decline":
				if invitations.get(seat,-1)!=target or not charters.has(target):
					return false
				if action=="accept":
					charters[target].members.append(seat)
			_:
				return false
		invitations.erase(seat)
		return true
	var members: Array = charters[id].members
	if action=="leave":
		if members[0]==seat:
			clear_invitations(id)
		members.erase(seat)
		if members.is_empty():
			charters.erase(id)
		return true
	if members[0]!=seat or target==seat or not online.has(target):
		return false
	if action=="invite" and membership(target)<0 and not invitations.has(target):
		invitations[target] = id
		return true
	if action=="promote" and target in members:
		members.erase(target)
		members.push_front(target)
		clear_invitations(id)
		return true
	return false

func award(participants: Dictionary, points: int):
	for id in charters:
		var count := 0
		for seat in charters[id].members:
			if participants.get(seat,-1)==id:
				count += 1
		if count>=2:
			charters[id].glory += points
