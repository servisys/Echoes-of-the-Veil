extends RefCounted

# Numbers and trees of the class. How to read them: talents.gd and spells.gd.
const BASE := [12,15,13,8,14,10]
const KEY := 1
const SAVES := [0,1]
const DIE := 10
const ARMOUR := "media"
const SHIELD := false
const DEEDS := [
	["Nemico prescelto",[["vs","solo",6]]],
	["Esploratore",[["swift",6],["save",1,2]]],
	["Tiro multiplo",[["on","open",9.,"colpisci",60,"ferro"]]],
	["Velo della natura",[["on","sfinito",45.,"riparo",40,5.]]],
	["Uccisore di nemici",[["vs","ferito",15]]]]
const TREES := [
	[["Fiato trattenuto","crosshairs",[["when","immobile",4]]],["Corda lunga","feather",[["vs","lontano",4]]],
	["Mira paziente","eye",[["gain",8]]],["Punta forata","diamond-stone",[["crit",2]]],
	["Da parte a parte","crosshairs",[["price","path",15]]],
	["Prima freccia","flash",[["vs","intatto",6]]],["Un solo colpo","skull",[["critdmg",12]]],
	["Occhio di falco","eye",[["on","critico",4.,"risorsa",25],["hit",3]]]],
	[["Nodo scorsoio","link-variant",[["hold",7]]],["Radici amare","tree",[["wait","art0",1]]],
	["Denti di ferro","cog",[["school","ferro",5]]],["Terreno scelto","map-marker-path",[["vs","fermo",4]]],
	["Doppia molla","cog",[["wait","path",1.5],["dmg","path",15]]],
	["Spine","leaf",[["on","art0",6.,"piaga",16,"natura"]]],["Pazienza","timer-sand",[["on","uccidi",4.,"affretta",1,"art0"]]],
	["Il bosco chiude","forest",[["on","art0",10.,"esponi",18,6.],["vs","gruppo",10]]]],
	[["Osso condiviso","bone",[["company","hp",12]]],["Fischio","bell",[["wait","art1",1.5]]],
	["Zanne","paw",[["company","power",7]]],["Caccia in due","paw",[["when","compagnia",4]]],
	["Assalto alla gola","paw",[["on","path",6.,"ferma",1.5]]],
	["Istinto","leaf",[["on","schiva",4.,"risorsa",7]]],["Corsa","run-fast",[["on","path",6.,"affretta",1,"art1"]]],
	["Un solo respiro","link-variant",[["on","morde",2.5,"cura",3],["guard","compagnia",8]]]]]
const SPELLS := [
	{"cap":"Marchio","title":"Marchio del cacciatore","icon":"crosshairs","tint":"d8ffb0","reach":20.,"wait":14.,"tag":"natura","text":"Per 12 secondi la preda subisce un quinto di danni in più, da te e dai tuoi compagni.","when":"All’inizio, sul nemico più duro.","kind":"nutre","why":"marchia la preda","does":[["mark","esposto",20.,20.,12.],["hit",.4,"natura"]]},
	{"cap":"Pioggia","title":"Pioggia di spine","icon":"leaf","tint":"93d78b","reach":18.,"wait":18.,"tag":"natura","text":"Per 5 secondi le spine cadono sul nemico e su chi gli sta entro 5 metri.","when":"Su tre nemici raccolti.","kind":"apre","why":"falli piovere addosso","does":[["zone","spine",5.,5.,1.,"natura",[["hit",.42,"natura"]]]]}]
