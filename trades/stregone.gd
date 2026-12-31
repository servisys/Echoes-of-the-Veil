extends RefCounted

# Numbers and trees of the class. How to read them: talents.gd and spells.gd.
const BASE := [8,14,13,12,10,15]
const KEY := 5
const SAVES := [2,5]
const DIE := 6
const ARMOUR := "nessuna"
const SHIELD := false
const DEEDS := [
	["Stregoneria innata",[["on","inizio",30.,"forza",10,12.]]],
	["Metamagia: incantesimo rapido",[["on","critico",8.,"affretta",4,"arts"]]],
	["Metamagia: incantesimo potenziato",[["critdmg",25]]],
	["Fonte di magia",[["energy",1.2]]],
	["Apoteosi arcana",[["crit",6],["dmg","arts",10]]]]
const TREES := [
	[["Sangue caldo","water",[["school","fuoco",4]]],["Scaglie","shield",[["ac",1]]],
	["Fiato lungo","flare",[["wait","path",.9]]],["Pupille verticali","eye",[["vs","vicino",4]]],
	["Gola di brace","flare",[["on","path",6.,"piaga",45,"fuoco"]]],
	["Pelle che brucia","torch",[["on","ferito",5.,"scoppio",13,"fuoco",3.5]]],["Orgoglio","crown",[["when","sano",4]]],
	["Sangue antico","crown",[["on","pieno",10.,"scudo",24],["school","fuoco",10]]]],
	[["Carica statica","flash",[["school","fulmine",4]]],["Piedi leggeri","run-fast",[["swift",3]]],
	["Conduttore","link-variant",[["vs","gruppo",4]]],["Lampo","flash",[["wait","art1",.7]]],
	["Occhio del ciclone","circle-double",[["on","path",6.,"energia",20]]],
	["Tuono dopo il lampo","bell-ring",[["on","art1",5.,"esponi",3,5.]]],["Aria carica","creation",[["dmg","path",6]]],
	["Tempesta perfetta","flash",[["on","critico",3.,"scoppio",55,"fulmine",5.,1],["crit",4]]]],
	[["Dadi truccati","diamond-stone",[["crit",2]]],["Sale sulla soglia","star",[["on","pieno",5.,"cura",5]]],
	["Rosso o nero","drama-masks",[["critdmg",10]]],["Mano fortunata","gesture-tap",[["wait","art0",.4]]],
	["Ancora una volta","sync",[["on","path",5.,"affretta",5,"path"]]],
	["Il rischio paga","hand-coin",[["when","pieno",5]]],["Per un soffio","feather",[["on","resisti",4.,"energia",6],["save",2,1]]],
	["Sei e sei","star-four-points",[["on","critico",5.,"energia",20],["on","pieno",12.,"forza",20,6.]]]]]
const SPELLS := [
	{"cap":"Sfera","title":"Globo cromatico","icon":"circle-multiple","tint":"ff8ae0","reach":17.,"wait":8.,"tag":"arcano","text":"Una sfera che cambia colore: esplode sul nemico e rimbalza su altri due.","when":"Contro più di un nemico.","kind":"apre","why":"falla rimbalzare","does":[["hit",.7,"arcano"],["chain",3,.7,"fulmine"]]},
	{"cap":"Vortice","title":"Passo nel vortice","icon":"waves","tint":"ffd0ff","wait":15.,"tag":"arcano","text":"Salti 8 metri avanti. Dove eri e dove arrivi la magia scoppia entro 4 metri.","when":"Quando ti sono addosso.","kind":"muove","why":"esci dalla mischia","does":[["blast",4.,.9,"arcano"],["blink",8.],["blast",4.,.7,"arcano"]]}]
