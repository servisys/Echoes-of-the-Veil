extends RefCounted

# Numbers and trees of the class. How to read them: talents.gd and spells.gd.
const BASE := [8,13,14,12,10,15]
const KEY := 5
const SAVES := [4,5]
const DIE := 8
const ARMOUR := "leggera"
const SHIELD := false
const DEEDS := [
	["Magia del patto",[["on","uccidi",2.,"energia",14]]],
	["Deflagrazione agonizzante",[["dmg","art1",12]]],
	["Benedizione dell’oscuro",[["on","uccidi",4.,"scudo",12]]],
	["Dono del patrono",[["save",4,3],["on","mortale",180.,"revive",30]]],
	["Maestro dell’occulto",[["dmg","arts",12],["wait","arts",.5]]]]
const TREES := [
	[["Acqua nera","waves",[["school","vuoto",5]]],["Fondo del mare","circle-double",[["hold",7]]],
	["Pressione","water",[["vs","fermo",4]]],["Sale in bocca","bottle-tonic-plus",[["pool",6]]],
	["Il nono braccio","waves",[["zone",40],["wait","path",2]]],
	["Annegare","heart-pulse",[["on","path",6.,"piaga",16,"vuoto"]]],["Scaglie d’abisso","shield",[["guard","zona",3],["soak",1]]],
	["Quello che dorme","eye",[["on","path",12.,"ferma",2.5],["vs","fermo",8]]]],
	[["Clausole","script-text",[["price","blows",2]]],["Unghie","bat",[["company","power",7]]],
	["Zolfo","flare",[["school","fuoco",5]]],["Sangue in calce","water",[["on","morde",3.,"cura",1]]],
	["Un secondo servo","bat",[["on","path",8.,"forza",12,8.]]],
	["Interessi","hand-coin",[["when","pieno",5]]],["Corna","skull",[["company","hp",12],["company","left",8]]],
	["Il diavolo paga","crown",[["on","morde",6.,"colpisci",80,"fuoco"],["when","compagnia",8]]]],
	[["Palpebra","eye",[["vs","segno.maledetto",4]]],["Fissare","crosshairs",[["wait","path",.9]]],
	["Parole all’orecchio","ghost",[["school","ombra",5]]],["Non guardare","eye",[["crit",2]]],
	["Occhio spalancato","eye",[["on","path",8.,"esponi",15,6.]]],
	["Mille pupille","circle-multiple",[["dmg","art1",5]]],["Tutto è scritto","book-open-variant",[["vs","esposto",5]]],
	["L’Occhio vede","eye",[["on","critico",4.,"affretta",3,"path"],["critdmg",25]]]]]
const SPELLS := [
	{"cap":"Fame","title":"Fame dell’oscurità","icon":"star-crescent","tint":"5ad8c8","reach":15.,"wait":20.,"tag":"vuoto","text":"Per 6 secondi un vuoto di 4 metri si apre sotto il nemico: chi vi sta dentro soffre e rallenta.","when":"Su un gruppo, o su chi non si sposta.","kind":"nutre","why":"apri il vuoto","does":[["zone","fame",4.,6.,1.,"vuoto",[["hit",.42,"vuoto"],["halt",.25]]]]},
	{"cap":"Rimbrotto","title":"Intimorire infernale","icon":"flare","tint":"ff7a5a","reach":16.,"wait":11.,"tag":"fuoco","text":"Il patrono risponde per te: fiamme sul nemico, che brucia ancora per qualche secondo.","when":"Quando ha meno di tre crepe.","kind":"apre","why":"rispondi con il fuoco","does":[["hit",1.2,"fuoco"],["dot","brace",.22,4,1.,"fuoco"]]}]
