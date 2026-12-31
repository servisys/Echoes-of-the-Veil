extends "res://gente.gd"

# The people of living Valbruma: hours and places of each, what they sell and
# what makes them change their day. How they walk and talk is in gente.gd.
const T = preload("res://valbruma_terra.gd")
const Text = preload("res://valbruma_testi.gd")
# Name of a place: where one stands, which way one looks, whether it is indoors.
const SPOTS := {
	"locanda":[Vector2(20.6,99.2),-1.57,false],"locanda dentro":[Vector2(21.6,100),0.,true],"panca":[Vector2(19.9,101.9),-1.3,false],
	"fucina":[Vector2(22.2,88.2),-1.2,false],"mercato":[Vector2(19.,93.),-1.57,false],"banco":[Vector2(18.2,96.),-1.2,false],
	"dispensa":[Vector2(22.9,109),-1.57,false],"posto":[Vector2(18,83.6),-.9,false],"cancello":[Vector2(14.6,80.2),1.57,false],
	"pozzo":[Vector2(-2.6,109.4),2.4,false],"pozzo est":[Vector2(2.9,109.8),-2.5,false],"tiglio":[Vector2(-15.4,102.6),-.6,false],"tiglio due":[Vector2(-15.2,105.2),-2.2,false],
	"casa nord":[Vector2(-18.6,99),1.57,true],"casa sud":[Vector2(-18.6,109),1.57,true],"dietro fucina":[Vector2(20.8,86.2),0.,true],
	"legnaia":[Vector2(-33,94.4),1.2,false],"soglia":[Vector2(-27,84.2),1.57,false],"strada nord":[Vector2(0,75),0.,false],"strada":[Vector2(0,88.5),0.,false],
	"mulino":[Vector2(-3.4,101),1.57,false],"scuola":[Vector2(3.4,90),-1.57,false],"orto":[Vector2(-15.6,95.4),.4,false],
	"dogana":[Vector2(134.4,100),.6,false],"dogana due":[Vector2(130.4,102.4),2.,false],"capanno":[Vector2(29.6,110.6),-2.2,false]
}
# Corners that only serve to walk by.
const CORNERS := [Vector2(0,68),Vector2(0,79.5),Vector2(0,84.5),Vector2(0,95),Vector2(0,101.5),Vector2(-3,106.5),Vector2(3,106.5),Vector2(13.4,79.5),Vector2(16.4,85),Vector2(17.4,90.6),Vector2(13,90.5),Vector2(18.,98),Vector2(14.,101.5),Vector2(19.2,104.6),Vector2(20.4,107),Vector2(-13.4,79.5),Vector2(-20,81),Vector2(-13,90.5),Vector2(-15.4,96),Vector2(-14.4,101.5),Vector2(-17.,106.),Vector2(-31,88),Vector2(6,79.5),Vector2(-6,79.5),Vector2(6.5,90.5),Vector2(-6.5,90.5),Vector2(6.5,101.5),Vector2(-6.5,101.5)]
# id: name, trade, body, dye, hair, height, day.
const FOLK := {
	"rosalba":["Rosalba","Locandiera","mira",Color(1.05,.72,.6),Color("3a241c"),1.,[[5.5,"locanda"],[9.,"pozzo est"],[10.,"locanda"],[22.5,"locanda dentro"]]],
	"duilio":["Duilio","Dispensiere","ferry",Color(.86,.78,.6),Color("4a3a2a"),1.,[[6.,"dispensa"],[12.,"panca"],[13.5,"dispensa"],[19.5,"panca"],[22.,"casa sud"]]],
	"nives":["Nives","Sergente delle guardie","mira",Color(.55,.62,.75),Color("c8c4c0"),1.05,[[6.,"posto"],[12.5,"panca"],[13.5,"cancello"],[18.,"posto"],[23.5,"dietro fucina"]]],
	"tullio":["Tullio","Guardia","smith",Color(.5,.56,.7),Color("6a4a30"),1.02,[[6.,"strada nord"],[10.,"strada"],[14.,"pozzo"],[18.,"strada nord"],[22.,"cancello"],[2.,"strada nord"]]],
	"dina":["Dina","Guardia","mira",Color(.6,.6,.72),Color("1c1618"),1.02,[[7.,"cancello"],[11.,"soglia"],[15.,"cancello"],[21.,"soglia"],[1.,"casa nord"]]],
	"fosco":["Fosco","Fabbro","smith",Color(.62,.5,.45),Color("2a2024"),1.05,[[6.5,"fucina"],[12.5,"banco"],[13.5,"fucina"],[20.,"panca"],[22.5,"dietro fucina"]]],
	"oria":["Oria","La più vecchia","mira",Color(.45,.42,.5),Color("e0dcd8"),.94,[[7.5,"tiglio"],[16.,"soglia"],[18.5,"tiglio"],[21.,"casa nord"]]],
	"sabina":["Sabina","Mercante girovaga","mira",Color(1.05,.85,.4),Color("8a3a1e"),1.,[[7.5,"mercato"],[19.,"locanda"],[21.5,"locanda dentro"]]],
	"lapo":["Lapo","Boscaiolo","smith",Color(.48,.6,.45),Color("7a4a2a"),1.02,[[6.5,"legnaia"],[12.,"tiglio due"],[13.5,"legnaia"],[18.5,"panca"],[22.,"casa sud"]]],
	"ines":["Ines","Tessitrice","mira",Color(.7,.85,1.05),Color("b08a5a"),1.,[[7.,"orto"],[10.,"pozzo"],[11.5,"tiglio due"],[14.,"scuola"],[17.,"mulino"],[20.5,"casa sud"]]],
	"tino":["Tino","Sei anni e mezzo","mira",Color(1.1,.7,.5),Color("a5583a"),.68,[[8.,"scuola"],[12.,"tiglio"],[14.5,"pozzo est"],[17.,"strada"],[19.5,"casa sud"]]],
	"ennio":["Ennio","Un uomo che si guarda alle spalle","ferry",Color(.6,.52,.48),Color("4a3a30"),1.,[[0.,"capanno"]]],
	"pellegrino":["Un viandante","Va verso sud","ferry",Color(.7,.68,.85),Color(1.7,1.7,1.7),1.,[[0.,"soglia"]]],
}

func _init():
	PLACES = SPOTS
	WAYS = CORNERS
	PEOPLE = FOLK
	GUARDS = ["nives","tullio","dina"]
	FEAR = Text.FEAR

func head(id: String) -> String:
	return PEOPLE[id][0].to_upper()+"   •   "+PEOPLE[id][1].to_upper()

func joined(a: Vector2,b: Vector2) -> bool:
	return maxf(absf(a.x),absf(b.x))<60.

func there(_g,id: String) -> bool:
	match id:
		"ennio":
			return viva.tales.at("notte") in [2,3] or viva.has("ennio_nascosto")
		"pellegrino":
			return viva.event=="pellegrino"
		"duilio":
			return not viva.has("ennio_consegnato") or viva.clock.days>viva.tales.pick("notte_giorno")+1
		"sabina":
			return viva.event!="carro" and viva.clock.days>viva.wares_shut
	return true

func called(_g,id: String) -> String:
	if id in ["lapo","fosco"] and viva.camp==viva.REBUILT and viva.clock.between(8.,17.):
		return "dogana" if id=="lapo" else "dogana due"
	if id=="ennio" and viva.has("ennio_nascosto") and viva.tales.at("notte")>=viva.tales.DONE:
		return "fucina" if viva.clock.between(8.,18.) and viva.camp==viva.REBUILT else ("panca" if viva.clock.between(8.,21.) else "casa nord")
	if viva.event=="nebbia" and id not in GUARDS and id!="rosalba":
		return "casa sud" if at_hour(id).begins_with("casa sud") or id in ["tino","ines"] else "locanda dentro"
	return ""

func shelter(s: Dictionary) -> String:
	return "casa sud" if s.at.x<0. else "locanda dentro"

func line(g,id: String) -> String:
	return Text.line(self,g,id)

func barks(g,id: String) -> Array:
	return Text.barks(self,g,id)

func found(g,_id: String):
	g.say("Tino • «Non mi ero perso. Ero… lontano.»   Riportalo sotto il tiglio, a Valbruma")

func services(g,id: String) -> Array:
	var rows := []
	match id:
		"rosalba":
			var night_: bool = viva.clock.between(19.,5.)
			rows.append(["Dormi fino al mattino" if night_ else "Riposa fino a sera",rest.bind(g,7. if night_ else 20.)])
			if viva.herbs>=3:
				rows.append(["Tre erbe per un tonico",brew.bind(g)])
		"sabina":
			var cost: int = 8 if viva.has("carro_salvato") else 10
			rows.append(["Compra un tonico • %d corone"%cost,buy.bind(g,cost)])
			if viva.herbs>=3:
				rows.append(["Tre erbe per un tonico",brew.bind(g)])
		"fosco":
			if viva.esteem>=30 and not viva.has("dono_fosco"):
				rows.append(["«Hai qualcosa per me?»",gift.bind(g)])
		"pellegrino":
			if not viva.has("viandante_%d"%viva.clock.days):
				rows.append(["Dagli 5 corone",alms.bind(g)])
	return rows

func gift(g):
	viva.mark("dono_fosco")
	var id: int = g.loot.choose(g.loot.CHOSEN)
	g.loot.gain(g,id)
	g.land.road.sheet(g,"FOSCO   •   FABBRO","Fosco si asciuga le mani, sparisce dietro la forgia e torna con un involto.\n\n«L’avevo fatto per uno che non è tornato. Tu torni sempre. È già una qualità.»\n\n"+g.loot.FINDS[id][0],[["Grazie",g.close]])
	g.save()

func alms(g):
	g.close()
	if g.satchel.coins<5:
		g.say("Ti mancano %d corone."%(5-g.satchel.coins))
		return
	g.satchel.coins -= 5
	viva.mark("viandante_%d"%viva.clock.days)
	viva.praise(2)
	for i in viva.HIDDEN.size():
		if not viva.found&(1<<i):
			g.say("Il viandante • «Hai visto %s? %s. Io non ho cercato, ma tu hai la faccia di chi cerca.»"%[["il tronco cavo","la botola","il mucchio di sassi sul poggio","la croce dietro la dogana"][i],["Sul limite del bosco, a sud, passato il poggio","Nel bosco, oltre la cappella rotta","A sud del sentiero, dove il bosco sale","A sud est dello steccato, dove c’è un varco"][i]])
			return
	g.path.renown += 1
	g.say("Il viandante • «Hai già visto tutto. Allora prendi una benedizione.»   Fama +1")
