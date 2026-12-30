extends RefCounted

# Numbers and trees of the class. How to read them: talents.gd and spells.gd.
const BASE := [8,14,12,13,10,15]
const KEY := 5
const SAVES := [1,5]
const DIE := 8
const ARMOUR := "leggera"
const SHIELD := false
const DEEDS := [
	["Ispirazione bardica",[["on","burst",7.,"forza",8,5.]]],
	["Fattotum",[["save",0,1],["save",2,1],["save",3,1],["save",4,1],["hit",2]]],
	["Fonte d’ispirazione",[["on","uccidi",3.,"risorsa",1],["on","uccidi",3.,"energia",8]]],
	["Controfascino",[["on","spezza",8.,"cura_tutti",12]]],
	["Parole della creazione",[["dmg","blows",12],["care",15]]]]
const TREES := [
	[["Passo di marcia","run-fast",[["swift",3]]],["Tamburo di guerra","circle-double",[["when","inno",7]]],
	["Coro","account-group",[["when","pieno",4]]],["Strofa accesa","flare",[["dmg","blows",3]]],
	["Seconda strofa","bell",[["wait","path",5]]],
	["Canto dei vincitori","crown",[["on","uccidi",4.,"forza",3,6.]]],["Note alte","music-note",[["crit",2]]],
	["L’inno di tutti","bell",[["on","path",12.,"scudo",20],["on","path",12.,"energia",25]]]],
	[["Voce bassa","music-note",[["hold",7]]],["Culla","star-crescent",[["wait","path",1.3]]],
	["Sbadiglio","waves",[["on","art1",5.,"esponi",3,5.]]],["Dormi ancora","star-crescent",[["vs","fermo",4]]],
	["Incubo in minore","ghost",[["on","path",8.,"affretta",5,"art1"]]],
	["Pausa","timer-sand",[["guard","sano",3]]],["Sottovoce","feather",[["on","spezza",5.,"energia",7]]],
	["Nessuno si svegli","star-crescent",[["on","scoppio",9.,"ferma",2.],["vs","fermo",8]]]],
	[["Dita veloci","gesture-tap",[["wait","art0",.6]]],["Corda tesa","link-variant",[["school","anima",4]]],
	["Improvvisare","drama-masks",[["on","critico",3.,"energia",3]]],["Applausi","handshake",[["on","burst",4.,"cura_tutti",3]]],
	["Bis","sync",[["wait","path",4],["on","path",6.,"risorsa",2]]],
	["Acuto","bell-ring",[["critdmg",12]]],["Palco vuoto","drama-masks",[["vs","solo",4]]],
	["Il pezzo impossibile","feather",[["on","pieno",7.,"scoppio",90,"anima",7.],["when","assolo",12]]]]]
const SPELLS := [
	{"cap":"Beffa","title":"Beffa crudele","icon":"drama-masks","tint":"ff9ac8","reach":14.,"wait":8.,"tag":"anima","text":"Un insulto in rima: ferisce il nemico e gli toglie coraggio, i suoi colpi fanno un quarto di danni in meno per 5 secondi.","when":"Prima del suo colpo pesante.","kind":"apre","why":"prendilo in giro","does":[["hit",.9,"anima"],["mark","fiacco",1.,1.,5.]]},
	{"cap":"Ballata","title":"Ballata dei sopravvissuti","icon":"music-note","tint":"ffc8e4","wait":22.,"tag":"anima","text":"Per 8 secondi, entro 7 metri, la musica ridà vita a te e ai compagni e ti alleggerisce il passo.","when":"In uno scontro lungo.","kind":"nutre","why":"canta per loro","does":[["heal_all",12.,14.],["zone","ballata",7.,8.,1.,"anima",[],[["heal_all",2.,8.],["buff","swift.ballata",1.3,.15]]]]}]
