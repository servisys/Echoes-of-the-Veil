extends RefCounted

# Numbers and trees of the class. How to read them: talents.gd and spells.gd.
const BASE := [8,15,12,14,10,13]
const KEY := 1
const SAVES := [1,3]
const DIE := 8
const ARMOUR := "leggera"
const SHIELD := false
const DEEDS := [
	["Mani sicure",[["hit",2],["company","hp",15]]],
	["Filo di seta",[["vs","segno.filo",8]]],
	["Secondo atto",[["on","burst",8.,"affretta",3,"arts"]]],
	["Uscita di scena",[["halve",14.]]],
	["Gran finale",[["dmg","burst",20],["company","power",15]]]]
const TREES := [
	[["Legno duro","tree",[["company","hp",12]]],["Giunture","cog",[["company","power",6]]],
	["Vernice","shield",[["guard","compagnia",3]]],["Occhi di vetro","eye",[["crit",2]]],
	["Il gigante","human-male",[["wait","path",5]]],
	["Lacrima dipinta","water",[["on","perdi",4.,"scudo",6]]],["Riparazioni","hammer",[["on","morde",3.,"energia",1.5]]],
	["Non è più un pupazzo","heart",[["company","power",30],["on","morde",5.,"ferma",.8]]]],
	[["Nodo piano","link-variant",[["hold",7]]],["Seta","link-variant",[["dmg","art0",6]]],
	["Tirare","undo-variant",[["wait","art1",.8]]],["Impigliati","circle-multiple",[["vs","gruppo",4]]],
	["Tela grande","circle-multiple",[["zone",30],["wait","path",2]]],
	["Più ti muovi","waves",[["vs","fermo",4]]],["Ragno","eye",[["school","ombra",4]]],
	["Tutti i fili","link-variant",[["on","pieno",7.,"scoppio",95,"ombra",6.,1],["when","pieno",8]]]],
	[["Copione","script-text",[["energy",.25]]],["Luci basse","candle",[["wait","path",.9]]],
	["Pausa d’effetto","timer-sand",[["when","immobile",4]]],["Colpo in quinta","knife",[["dmg","blows",3]]],
	["Applauso","handshake",[["on","path",6.,"energia",18]]],
	["Improvviso","flash",[["on","critico",4.,"affretta",.7,"path"]]],["Silenzio in sala","bell",[["on","spezza",5.,"esponi",4,6.]]],
	["Sipario","drama-masks",[["on","scoppio",7.,"forza",18,6.],["vs","ferito",10]]]]]
const SPELLS := [
	{"cap":"Aghi","title":"Pioggia di aghi","icon":"creation","tint":"f0b080","reach":14.,"wait":10.,"tag":"ombra","text":"Aghi e filo in ogni direzione: ferisci il nemico e chi gli sta entro 4 metri.","when":"Contro più nemici.","kind":"apre","why":"cucili al terreno","does":[["blast",4.,1.,"ombra"]]},
	{"cap":"Sosia","title":"Sosia di stoffa","icon":"human-male","tint":"ffe0c0","wait":20.,"tag":"ombra","text":"Al tuo posto resta un fantoccio che assorbe 24 danni, e tu scatti indietro di 6 metri.","when":"Quando il colpo sta per arrivare.","kind":"regge","why":"lascia il fantoccio","does":[["ward",24.,8.],["blink",-6.]]}]
