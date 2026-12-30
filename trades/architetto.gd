extends RefCounted

# Numbers and trees of the class. How to read them: talents.gd and spells.gd.
const BASE := [10,8,14,15,13,12]
const KEY := 3
const SAVES := [2,3]
const DIE := 8
const ARMOUR := "media"
const SHIELD := false
const DEEDS := [
	["Fondamenta",[["company","hp",15],["on","inizio",20.,"risorsa",2]]],
	["Pietra angolare",[["guard","compagnia",7]]],
	["Volta portante",[["company","power",15]]],
	["Cantiere aperto",[["on","perdi",12.,"affretta",6,"arts"]]],
	["Opera compiuta",[["school","morte",12],["on","mortale",180.,"revive",30]]]]
const TREES := [
	[["Righello","script-text",[["company","left",12]]],["Calce","mortar-pestle",[["company","hp",10]]],
	["Scarti","bone",[["gain",8]]],["Mano d’opera","account-group",[["company","power",6]]],
	["Variante in corso d’opera","script-text",[["wait","path",3],["on","path",6.,"risorsa",1]]],
	["Collaudo","check-bold",[["on","morde",4.,"scudo",2]]],["Pianta larga","castle",[["pool",1]]],
	["Cattedrale","church",[["company","power",25],["company","hp",40]]]],
	[["Dentro le ossa","bone",[["ac",1]]],["Sterno","shield",[["guard","ossa",4]]],
	["Pugno d’osso","skull",[["when","ossa",5]]],["Midollo","heart",[["on","art1",4.,"cura",2]]],
	["Più alto","castle",[["wait","path",5],["price","path",1]]],
	["Peso proprio","hammer",[["dmg","burst",5]]],["Giunto elastico","link-variant",[["save",1,1],["save",2,1]]],
	["Colosso","castle",[["on","path",12.,"scudo",28],["when","ossa",10]]]],
	[["Schegge","diamond-stone",[["dmg","open",5]]],["Punta","bone",[["crit",2]]],
	["Osso dentro","skull",[["on","critico",3.,"piaga",12,"morte"]]],["Veste stretta","sword-cross",[["wait","path",1.2]]],
	["Costole aperte","skull-crossbones",[["on","path",7.,"scoppio",80,"morte",4.]]],
	["Frattura esposta","bone",[["vs","piaga",4]]],["Lima","knife",[["dmg","art1",5]]],
	["Ossario","grave-stone",[["on","scoppio",6.,"scoppio",70,"morte",5.,1],["critdmg",20]]]]]
const SPELLS := [
	{"cap":"Muro","title":"Muro d’ossa","icon":"castle","tint":"f8f0d8","wait":18.,"cost":2.,"tag":"morte","text":"Ossa si alzano intorno a te: 26 danni assorbiti e chi ti è vicino viene respinto. Costa 2 Ossa.","when":"Quando ti sono addosso.","kind":"regge","why":"alza il muro","does":[["ward",26.,9.],["push",2.5,4.]]},
	{"cap":"Lancia","title":"Lancia d’osso","icon":"bone","tint":"fff4d8","reach":18.,"wait":9.,"tag":"morte","text":"Una costola lunga come un’asta trapassa tutto ciò che trova in linea per 18 metri.","when":"Quando i nemici sono in fila.","kind":"apre","why":"trapassali","does":[["line",18.,1.2,1.3,"morte"]]}]
