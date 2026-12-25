extends "res://classes/base.gd"

func _init():
	page = {"id":"cronofranto","name":"Cronofranto","icon":"timer-sand","tint":"ffe6a8",
		"line":"Un istante della sua vita si è rotto, e da allora può tornarci.",
		"whisper":"Le campane segnano ore che non sono ancora passate. Chi ha visto cadere il re, e sa contare il tempo, può sentirne una di troppo.",
		"art":art("Riavvolgi","Riavvolgere","timer-sand","ffe9b8",0.,24.,0.,"arcano","Torni a quattro secondi fa: posizione, vita se era più alta, risorsa. Le ferite che hai inflitto intanto accadono di nuovo, a metà.","Subito dopo una raffica di danni, o un colpo terribile.","spende","torna a prima del colpo"),
		"gift":"Il tempo che hai già vissuto non pesa: ogni 10 secondi di lotta un’abilità torna pronta 3 secondi prima.","price":"Dopo aver riavvolto, per 5 secondi subisci un quarto di danni in più.",
		"needs":[["fact","king"],["lore","tempo",2],["level",5]],
		"rite":{"place":"campana","foe":"other","name":"Il te stesso di ieri","life":900,"harm":22,"text":"La campana suona un’ora sbagliata. Davanti a te ci sei tu, quattro secondi prima di decidere."}}

var past := []
var dealt := []
var beat := 0.
var gone := 0.

func start(_c):
	past = []
	dealt = []

func act(c,_slot,_k) -> bool:
	if past.is_empty():
		return false
	var p: Array = past[0]
	c.fx("ring",c.a.me(),"luce",2.5)
	c.a.go(p[0])
	if p[1]>c.a.life():
		c.a.mend(c.a.self_id(),p[1]-c.a.life())
	if c.vocation not in ["tessitore","burattinaio","monaco","bardo"]:
		c.pool = maxf(c.pool,p[2])
	var again := dealt.duplicate()
	dealt = []
	c.later(.4,func():
		var sums := {}
		for d in again:
			sums[d[1]] = sums.get(d[1],0.)+d[2]
		for f in sums:
			c.fx("shatter",c.a.at(f) if c.alive(f) else c.a.me(),"luce",1.2)
			c.hit(f,minf(4.5,sums[f]*.5/c.a.force()),"arcano"))
	c.buff("frail",5.,.25)
	c.fx("ring",c.a.me(),"luce",2.5)
	return true

func wounded(c,k,n,_tag): dealt.append([c.time,k,n])

func strike(c,k,_heavy): dealt.append([c.time,k,c.a.force()])

func tick(c,dt):
	beat -= dt
	if c.fighting():
		gone += dt
		if gone>=10.:
			gone = 0.
			var worst := 0
			for i in 3:
				if c.wait[i]>c.wait[worst]:
					worst = i
			c.hasten(worst,3.)
	if beat<=0.:
		beat = .25
		past.append([c.a.me(),c.a.life(),c.pool])
		if past.size()>16:
			past.pop_front()
		dealt = dealt.filter(func(d): return d[0]>c.time-4.)

func advise(c) -> int: return 3 if past and past[0][1]>c.a.life()+25. else -1
