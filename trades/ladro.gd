extends RefCounted

# Numbers and trees of the class. How to read them: talents.gd and spells.gd.
const BASE := [10,15,12,13,8,14]
const KEY := 1
const SAVES := [1,3]
const DIE := 8
const ARMOUR := "leggera"
const SHIELD := false
const DEEDS := [
	["Attacco furtivo",[["vs","dietro",10]]],
	["Schivata prodigiosa",[["halve",12.]]],
	["Elusione",[["evade"]]],
	["Azione scaltra",[["on","schiva",5.,"energia",12]]],
	["Colpo di fortuna",[["crit",6],["on","critico",5.,"risorsa",1]]]]
const TREES := [
	[["Tra le costole","knife",[["vs","dietro",4]]],["Ombra lunga","domino-mask",[["wait","art0",1]]],
	["Punto debole","crosshairs",[["crit",2]]],["Buio alle spalle","star-crescent",[["when","spalle",6]]],
	["Lavoro pulito","skull",[["price","path",1]]],
	["Sangue freddo","snowflake",[["vs","solo",4]]],["Nessun testimone","ghost",[["on","uccidi",3.,"affretta",2,"art0"]]],
	["Una sola volta","skull-crossbones",[["critdmg",45]]]],
	[["Lame unte","bottle-tonic-plus",[["dot",8]]],["Mani sporche","knife",[["dmg","art1",6]]],
	["Febbre","heart-pulse",[["vs","segno.veleno",4]]],["Dose piena","mortar-pestle",[["wait","path",1.2]]],
	["Tasso nero","tree",[["on","path",6.,"piaga",55,"natura"]]],
	["Respiro corto","waves",[["on","morde",1.,"risorsa",1],["on","art1",4.,"esponi",3,5.]]],["Vena giusta","water",[["vs","piaga",4]]],
	["Farmacista","mortar-pestle",[["on","uccidi",6.,"scoppio",90,"natura",5.],["dot",15]]]],
	[["Passo felpato","run-fast",[["swift",3]]],["Finta","drama-masks",[["save",1,1]]],
	["Fumo negli occhi","waves",[["on","schiva",4.,"riparo",4,3.]]],["Due posti insieme","ghost",[["company","left",12]]],
	["Scambio","sync",[["wait","path",4],["on","path",6.,"schivata",6]]],
	["Mano svelta","gesture-tap",[["on","schiva",5.,"risorsa",1],["dmg","open",2]]],["Ombra affilata","knife",[["school","ombra",4]]],
	["Mai stato qui","domino-mask",[["on","schiva",8.,"forza",20,5.],["guard","agguato",15]]]]]
const SPELLS := [
	{"cap":"Fumo","title":"Nube di fumo","icon":"waves","tint":"8f7bff","wait":18.,"tag":"ombra","text":"Per 5 secondi una nube di 4 metri ti nasconde: chi vi entra si ferma, e tu subisci un quarto di danni in meno.","when":"Quando sei circondato.","kind":"regge","why":"sparisci nel fumo","does":[["zone","fumo",4.,5.,1.,"ombra",[["halt",.4]],[["buff","guard.fumo",1.2,.25]]]]},
	{"cap":"Raffica","title":"Raffica di pugnali","icon":"knife","tint":"d5c2ff","reach":10.,"wait":11.,"cost":1.,"tag":"ferro","text":"Quattro pugnali in un respiro sullo stesso nemico. Costa un’Occasione.","when":"Quando il nemico è lontano o ha poca vita.","kind":"colpo","why":"quattro pugnali","does":[["hit",.55,"ferro"],["later",.12,[["hit",.55,"ferro"]]],["later",.24,[["hit",.55,"ferro"]]],["later",.36,[["hit",.7,"ferro"]]]]}]
