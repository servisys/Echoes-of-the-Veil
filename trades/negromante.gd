extends RefCounted

# Numbers and trees of the class. How to read them: talents.gd and spells.gd.
const BASE := [8,12,14,15,13,10]
const KEY := 3
const SAVES := [3,4]
const DIE := 6
const ARMOUR := "nessuna"
const SHIELD := false
const DEEDS := [
	["Raccolto macabro",[["on","uccidi",1.,"cura",7]]],
	["Pelle morta",[["guard","compagnia",8]]],
	["Servi non morti",[["company","hp",25],["company","power",12]]],
	["Assuefazione alla morte",[["save",2,3],["on","perdi",6.,"scudo",12]]],
	["Comandare i non morti",[["on","mortale",150.,"revive",35]]]]
const TREES := [
	[["Ossa buone","bone",[["company","hp",10]]],["Terra smossa","grave-stone",[["wait","art1",1.4]]],
	["Dita affilate","skull",[["company","power",6]]],["Paga dei morti","hand-coin",[["on","perdi",2.,"energia",5]]],
	["Fila serrata","account-group",[["wait","path",4]]],
	["Coro di denti","skull-crossbones",[["on","morde",3.,"risorsa",.4]]],["Passo comune","timer-sand",[["company","left",12]]],
	["Il re e la corte","crown",[["when","compagnia",12],["on","perdi",4.,"scoppio",70,"morte",4.]]]],
	[["Aria viziata","waves",[["dot",8]]],["Mosche","mushroom",[["wait","path",1]]],
	["Carne molle","heart-pulse",[["vs","piaga",4]]],["Fossa comune","coffin",[["vs","gruppo",4]]],
	["Focolaio","mushroom",[["on","path",6.,"esponi",12,6.]]],
	["Contagio lento","timer-sand",[["school","natura",5]]],["Febbre fredda","snowflake",[["on","burst",5.,"piaga",17,"morte"]]],
	["Anno della peste","skull",[["dot",20],["on","uccidi",5.,"energia",20]]]],
	[["Lama curva","skull",[["school","morte",4]]],["Sete","water",[["wait","art0",1]]],
	["Il conto","script-text",[["vs","ferito",5]]],["Resti in tasca","sack",[["pool",1]]],
	["Falce larga","skull",[["price","path",1],["dmg","path",10]]],
	["Bacio freddo","heart-pulse",[["on","art0",4.,"cura",4]]],["Vicino alla fine","coffin",[["when","ferito",5]]],
	["Mietitura piena","grave-stone",[["on","scoppio",6.,"risorsa",2],["on","scoppio",6.,"cura",8]]]]]
const SPELLS := [
	{"cap":"Raggio","title":"Raggio d’indebolimento","icon":"heart-pulse","tint":"cf92ff","reach":14.,"wait":10.,"tag":"morte","text":"Un raggio nero ferisce il nemico e lo lascia esposto: per 8 secondi subisce il 12% di danni in più.","when":"Prima di far esplodere le crepe.","kind":"apre","why":"indeboliscilo","does":[["hit",1.,"morte"],["mark","esposto",12.,12.,8.]]},
	{"cap":"Mani","title":"Mani dalla fossa","icon":"grave-stone","tint":"8fffc0","reach":15.,"wait":22.,"cost":1.,"tag":"morte","text":"Mani di morti afferrano chi sta entro 4 metri dal nemico: fermo per 2 secondi e ferito. Costa un Resto.","when":"Per tenere lontano un gruppo o fermare un canto.","kind":"ferma","why":"afferrali","does":[["blast",4.,.8,"morte",2.]]}]
