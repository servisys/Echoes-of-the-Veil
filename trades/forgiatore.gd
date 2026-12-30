extends RefCounted

# Numbers and trees of the class. How to read them: talents.gd and spells.gd.
const BASE := [14,8,15,13,12,10]
const KEY := 2
const SAVES := [2,3]
const DIE := 10
const ARMOUR := "pesante"
const SHIELD := false
const DEEDS := [
	["Grembiule di cuoio",[["save",1,2],["soak",3]]],
	["Arma migliorata",[["dmg","auto",15],["hit",1]]],
	["Attrezzi giusti",[["wait","arts",1]]],
	["Riparare in piedi",[["on","sfinito",40.,"scudo",30]]],
	["Capolavoro",[["dmg","blows",12],["ac",2]]]]
const TREES := [
	[["Bulloni","cog",[["company","hp",12]]],["Olio","bottle-tonic-plus",[["wait","art0",.7]]],
	["Canna lunga","crosshairs",[["company","power",6]]],["Pezzi di ricambio","cog",[["company","left",12]]],
	["Valvola aperta","flash",[["wait","path",4]]],
	["Fuoco incrociato","crosshairs",[["when","compagnia",4]]],["Rottami","sack",[["on","perdi",3.,"scudo",4]]],
	["Officina","anvil",[["on","morde",4.5,"colpisci",30,"fuoco"],["company","power",15]]]],
	[["Inciso a fondo","script-text",[["wait","art1",.6]]],["Brace buona","torch",[["school","fuoco",4]]],
	["Segno antico","pentagram",[["when","runa",4]]],["Metallo che canta","bell",[["crit",2]]],
	["Doppio cerchio","pentagram",[["zone",35],["on","path",8.,"energia",12]]],
	["Runa nascosta","eye",[["on","art1",5.,"forza",4,5.]]],["Punzone","hammer",[["dmg","open",5]]],
	["La tredicesima runa","star-four-points",[["on","open",5.,"scoppio",65,"arcano",4.],["when","zona",10]]]],
	[["Piastre","shield",[["ac",1]]],["Peso amico","anvil",[["guard","immobile",3]]],
	["Rivetti","cog",[["guard","corazza",5]]],["Calore addosso","flare",[["on","ferito",5.,"scoppio",12,"fuoco",3.]]],
	["Corazza che cresce","shield",[["wait","path",4],["on","path",8.,"ristoro",3,6.]]],
	["Incudine","anvil",[["save",0,1],["save",2,1]]],["Colpo di maglio","hammer",[["dmg","burst",5]]],
	["Uomo di ferro","human-male",[["on","mortale",120.,"revive",30],["soak",7]]]]]
const SPELLS := [
	{"cap":"Mina","title":"Mina a molla","icon":"cog","tint":"ffc070","wait":12.,"tag":"fuoco","text":"Un ordigno ai tuoi piedi scoppia dopo un secondo: ferisce e ferma chi sta entro 4 metri.","when":"Con più nemici addosso.","kind":"apre","why":"accendi la mina","span":4.,"does":[["later",1.,[["blast",4.,1.4,"fuoco",.8]]]]},
	{"cap":"Tempra","title":"Tempra","icon":"anvil","tint":"ffb050","wait":22.,"tag":"ferro","text":"Raffreddi l’acciaio di colpo: per 8 secondi subisci un terzo di danni in meno.","when":"Prima del colpo pesante.","kind":"regge","why":"tempra l’armatura","does":[["buff","guard.tempra",8.,.33]]}]
