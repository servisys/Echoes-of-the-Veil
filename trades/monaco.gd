extends RefCounted

# Numbers and trees of the class. How to read them: talents.gd and spells.gd.
const BASE := [12,15,13,10,14,8]
const KEY := 1
const SAVES := [0,1]
const DIE := 8
const ARMOUR := "monaco"
const SHIELD := false
const DEEDS := [
	["Arti marziali",[["dmg","auto",15]]],
	["Movimento senza armatura",[["swift",8],["on","schiva",6.,"energia",8]]],
	["Elusione",[["evade"]]],
	["Colpo stordente",[["on","scoppio",12.,"ferma",1.5]]],
	["Corpo e mente",[["ac",3],["save",4,3],["dmg","blows",8]]]]
const TREES := [
	[["Nocche","gesture-tap",[["dmg","auto",6]]],["Tre respiri","timer-sand",[["wait","path",1]]],
	["Ritmo interno","heart-pulse",[["energy",.25]]],["Pugno di ferro","anvil",[["dmg","open",5]]],
	["Centounesimo","flash",[["on","path",6.,"colpisci",130,"ferro"]]],
	["Non fermarti","run-fast",[["on","critico",2.,"energia",3]]],["Sciame","circle-multiple",[["crit",2]]],
	["Mille mani","gesture-tap",[["on","open",5.,"colpisci",45,"ferro"],["dmg","auto",15]]]],
	[["Acqua ferma","waves",[["guard","immobile",3]]],["Corrente","water",[["on","schiva",3.,"cura",3]]],
	["Cedere","feather",[["save",1,1],["ac",1]]],["Bere al fiume","water",[["care",6]]],
	["Piena","waves",[["wait","path",5]]],
	["Risacca","undo-variant",[["on","mancato",3.,"energia",3]]],["Specchio d’acqua","circle-double",[["on","art0",4.,"riparo",4,3.]]],
	["Il fiume non si ferma","waves",[["on","schiva",7.,"affretta",3,"arts"],["on","sfinito",45.,"ristoro",6,6.]]]],
	[["Punto di pressione","crosshairs",[["vs","segno.vibra",5]]],["Palmo caldo","handshake",[["dmg","art1",6]]],
	["Eco nelle ossa","bell-ring",[["school","anima",6]]],["Dito fermo","gesture-tap",[["hold",8]]],
	["Doppia vibrazione","bell-ring",[["wait","path",4],["dmg","path",10]]],
	["Silenzio dopo","bell",[["on","spezza",5.,"esponi",4,6.]]],["Soffio","feather",[["wait","art1",.5]]],
	["Il colpo che arriva domani","timer-sand",[["on","path",10.,"esponi",18,6.],["vs","capo",6]]]]]
const SPELLS := [
	{"cap":"Calcio","title":"Calcio volante","icon":"run-fast","tint":"a8f0e0","reach":12.,"wait":9.,"tag":"ferro","text":"Attraversi l’aria fino a 12 metri e colpisci il nemico con tutto il peso.","when":"Per non perdere mai il contatto.","kind":"apre","why":"raggiungilo in volo","does":[["leap"],["hit",1.3,"ferro",.4]]},
	{"cap":"Quiete","title":"Quiete della mente","icon":"candle","tint":"7fd0ff","wait":24.,"tag":"anima","text":"Un respiro lungo: recuperi 25 vita e per 6 secondi le attese scorrono il 30% più in fretta.","when":"Sotto due terzi di vita, lontano dalla terra che brucia.","kind":"salva","why":"","does":[["heal",25.],["buff","haste.quiete",6.,.3]]}]
