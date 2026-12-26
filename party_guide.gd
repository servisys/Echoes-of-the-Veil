extends RefCounted

# Use the same snapshot on every client. Keep occupied plates assigned even
# when the first two players arrived in the opposite order.
static func plate(p):
	var origin = p.Valley.CRYPT
	var pair = p.Valley.PAIRS[p.phase]
	var inside := []
	for seat in p.players:
		if p.players[seat].pos.z < -70:
			inside.append(seat)
	inside.sort()
	var owners := [0,0]
	for seat in inside:
		for i in 2:
			if not owners[i] and p.players[seat].pos.distance_to(origin+pair[i])<=1.35:
				owners[i] = seat
	for seat in inside:
		if not seat in owners and 0 in owners:
			owners[owners.find(0)] = seat
	if not p.slot in owners:
		return origin
	return origin+pair[owners.find(p.slot)]

static func caller(p):
	if p.chorus.caller and p.players.has(p.chorus.caller):
		return p.chorus.caller
	var closest := 0
	var distance := INF
	for seat in p.players:
		var actor = p.players[seat]
		if actor.job<0 or actor.pos.z<63:
			continue
		var d: float = actor.pos.distance_to(p.chorus.Village.WELL)
		if d<distance or (d==distance and seat<closest):
			distance = d
			closest = seat
	return closest

static func describe(p,carrying):
	var g = p.world
	var q = g.quest
	var me = p.players[p.slot]
	var v = p.Valley
	var pos: Vector3 = me.pos
	var c = p.chorus
	var event = p.event
	if me.job<0:
		return q.step(g,"Compagnia",v.MIRA,4,"Raggiungi Mira","P Scegli la classe",[KEY_P],"Premi Classe vicino a Mira. Premi ancora per cambiare. Poi segui il rombo verso la Sentinella.")
	if pos.z < -70:
		if p.phase>=3:
			return q.step(g,"Cripta",pos,0,"","Cripta purificata • T Esci",[KEY_E],"Hai completato i tre turni. Esci per tornare alla campana.")
		var goal = plate(p)
		var count := 0
		for member in p.players.values():
			if member.pos.z < -70:
				count += 1
		var hold := "Resta nel cerchio • %.1f / 1,5 s"%p.hold
		if count<2:
			hold = "Attendi un compagno nella Cripta"
		elif goal==v.CRYPT:
			hold = "Cerchi assegnati • Attendi al centro"
		elif not p.hold:
			hold = "Resta qui • Serve un alleato sull’altro cerchio"
		var title := "Cripta %d/3"%(p.phase+1)
		var travel := "Vai al centro" if goal==v.CRYPT else "Entra nel cerchio dorato"
		return q.step(g,title,goal,1.35,title+" • "+travel,hold,[],"Due alleati devono occupare due cerchi diversi per 1,5 secondi. Schiva l’onda con Schiva. T per uscire.")
	if p.rally==5 or v.Ridge.upon(pos):
		if p.rally==5:
			return q.step(g,"Osservatorio",v.Ridge.ORRERY,3,"Sali all’Osservatorio","Raduno raggiunto • G Gruppo",[KEY_B],"Segui la salita a est del guado. Il capo può cambiare raduno nel menu Gruppo.")
		return q.step(g,"Guado",v.Ridge.RETURN,-1,"Scendi al guado","",[],"Scendi dal sentiero per raggiungere il gruppo.")
	if (p.rally==4 or pos.z>=63) and c.blessing<=0:
		var hint := "Uno chiama dal pozzo con T. Un altro ha 8 secondi per usare Eco nel cerchio. Ripetete per mulino, scuola e forno entro 45 secondi."
		if not c.remaining or caller(p)==p.slot:
			var wait: bool = c.response>0 and c.caller==p.slot
			return q.step(g,"Coro",c.Village.WELL,3.2,"Raggiungi il pozzo","Resta al pozzo • Attendi Eco" if wait else "T Chiama dal pozzo",[] if wait else [KEY_E],hint)
		var place = c.Village.NAMES[c.ORDER[c.step]]
		return q.step(g,"Coro",c.site(),3,"Raggiungi "+place,"K Usa Eco" if c.response>0 else "Attendi il richiamo dal pozzo",[KEY_K] if c.response>0 else [],hint)
	if p.rally==4:
		return q.step(g,"Valbruma",pos,0,"","Coro riuscito • Eco cura 10 • %d s"%ceili(c.blessing),[],"Il capo può cambiare raduno nel menu Gruppo.")
	var at_ford: bool = pos.z>=38 and pos.z<63 and p.rally!=4
	if carrying or ((p.rally==3 or at_ford) and event.blessing<=0 and event.cooldown<=0):
		var hint := "Prendi una luce da Ivo e consegnala a un braciere spento. Accendete tutti e tre i bracieri entro 38 secondi."
		if carrying:
			var target = v.PORT
			var distance := INF
			for i in 3:
				var d := pos.distance_to(v.BEACONS[i])
				if not (event.lit & (1<<i)) and d<distance:
					distance = d
					target = v.BEACONS[i]
			return q.step(g,"Guado",target,2.5,"Vai al braciere spento","T Consegna la luce",[KEY_E],hint)
		return q.step(g,"Guado",v.PORT,3,"Vai da Ivo oltre il ponte","T Prendi la luce",[KEY_E],hint)
	if p.rally==3:
		return q.step(g,"Guado",v.PORT,3,"Raduno al guado","Raduno raggiunto • G Gruppo",[KEY_B],"Il capo può cambiare raduno nel menu Gruppo.")
	if not me.wins or (p.rally==1 and p.boss and g.near(p.SENTINEL,8)):
		var prompt := "Tre crepe, poi falle esplodere"
		return q.step(g,"Sentinella",p.SENTINEL,9.,"Vai alla Sentinella",prompt if p.boss else "Ritorno tra %d s"%ceili(p.respawn),[],"L’arma colpisce da sola. Ognuno apre le proprie crepe e le fa esplodere. Interrompete il canto dorato, uscite dalla terra che brucia. Chi fa da tank la tiene su di sé.")
	if p.rally==0 and me.relic:
		return q.step(g,"Raduno",v.MIRA,4,"Raggiungi Mira","G Gruppo • Scegli un sigillo",[KEY_B],"Apri Gruppo vicino a Mira per cambiare il sigillo attivo.")
	return q.step(g,"Abbazia",v.ABBEY,4,"Vai alla campana dell’abbazia","T Entra nella Cripta" if me.oath else "T Giura alla campana",[KEY_E],"Ogni giocatore deve sconfiggere la Sentinella e giurare alla campana. Premete ancora T per entrare nella Cripta in due.")
