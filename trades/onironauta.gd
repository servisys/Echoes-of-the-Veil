extends RefCounted

# Numbers and trees of the class. How to read them: talents.gd and spells.gd.
const BASE := [8,13,12,14,10,15]
const KEY := 5
const SAVES := [4,5]
const DIE := 6
const ARMOUR := "nessuna"
const SHIELD := false
const DEEDS := [
	["Dormiveglia",[["vs","segno.torpore",6]]],
	["Sonno leggero",[["save",4,3],["on","schiva",6.,"risorsa",10]]],
	["Sogno dentro il sogno",[["on","critico",6.,"risorsa",15]]],
	["Corpo lasciato indietro",[["halve",14.]]],
	["Il sognatore si sveglia",[["on","mortale",150.,"revive",40],["school","sogno",8]]]]
const TREES := [
	[["Specchietto","drama-masks",[["company","left",12]]],["Falso passo","run-fast",[["wait","art1",.8]]],
	["Vetro rotto","diamond-stone",[["on","perdi",2.,"scudo",3]]],["Quale dei due","ghost",[["when","compagnia",4]]],
	["Corridoio di specchi","drama-masks",[["wait","path",5]]],
	["Riflesso","circle-double",[["guard","compagnia",3]]],["Applauso falso","handshake",[["on","art1",5.,"energia",4]]],
	["Nessuno è qui","ghost",[["on","perdi",4.,"scoppio",85,"sogno",4.],["ac",3]]]],
	[["Fiato sul collo","ghost",[["school","sogno",4]]],["Sotto il letto","eye",[["vs","ferito",5]]],
	["Sussulto","heart-pulse",[["crit",2]]],["Nome sbagliato","script-text",[["price","path",5]]],
	["Terrore puro","ghost",[["on","path",8.,"piaga",55,"sogno"]]],
	["Non è finita","sync",[["dmg","burst",5]]],["Buio","star-crescent",[["when","pieno",5]]],
	["Incubo ricorrente","skull",[["on","path",9.,"affretta",6,"path"],["critdmg",25]]]],
	[["Sapere di sognare","eye",[["save",1,1],["save",4,1]]],["Polvere fine","creation",[["wait","art0",.5]]],
	["Leggero","feather",[["swift",3]]],["Cambiare scena","sync",[["on","schiva",4.,"affretta",.7,"arts"]]],
	["Sempre lucido","eye",[["wait","path",5]]],
	["Volare","feather",[["guard","lucido",5]]],["Riscrivere","script-text",[["when","lucido",6]]],
	["Architetto del sogno","castle",[["on","path",12.,"energia",35],["on","path",12.,"scudo",22]]]]]
const SPELLS := [
	{"cap":"Sonno","title":"Sonno profondo","icon":"star-crescent","tint":"cbb4ff","reach":14.,"wait":17.,"tag":"sogno","text":"Chi sta entro 4 metri dal nemico prende 2 Torpore e si ferma per un secondo e mezzo.","when":"Per fermare un gruppo o un canto.","kind":"ferma","why":"addormentali","does":[["zone","sonno",4.,.4,1.,"sogno",[["mark","torpore",2.,5.,8.],["halt",1.5]]]]},
	{"cap":"Caduta","title":"Sogno di cadere","icon":"stairs-down","tint":"9a5aff","reach":15.,"wait":11.,"tag":"sogno","text":"Il nemico cade per un istante che dura un’ora: un colpo subito, uno più forte dopo un secondo.","when":"Prima di far esplodere le crepe.","kind":"apre","why":"fallo cadere","does":[["hit",.6,"sogno"],["later",1.,[["hit",1.2,"sogno"]]]]}]
