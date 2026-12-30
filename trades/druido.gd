extends RefCounted

# Numbers and trees of the class. How to read them: talents.gd and spells.gd.
const BASE := [10,13,14,12,15,8]
const KEY := 4
const SAVES := [3,4]
const DIE := 8
const ARMOUR := "leggera"
const SHIELD := true
const DEEDS := [
	["Druidico",[["save",4,2],["on","uccidi",3.,"cura",4]]],
	["Forma selvatica",[["on","art0",6.,"scudo",10]]],
	["Furia elementale",[["on","burst",6.,"colpisci",55,"fulmine"]]],
	["Incantesimi della bestia",[["wait","art1",1.2]]],
	["Arcidruido",[["on","art0",8.,"energia",15],["gain",20]]]]
const TREES := [
	[["Pelliccia","paw",[["soak",2]]],["Artigli","paw",[["vs","vicino",4]]],
	["Letargo","star-crescent",[["on","sfinito",40.,"ristoro",2,6.]]],["Peso dell’orso","hammer",[["dmg","burst",5]]],
	["Ruggito lungo","bell-ring",[["wait","path",3],["price","path",8]]],
	["Miele","bottle-tonic-plus",[["on","path",8.,"cura",6]]],["Ira della tana","flare",[["on","ferito",4.,"risorsa",3]]],
	["Orso antico","paw",[["guard","orso",12],["on","mortale",150.,"revive",35]]]],
	[["Penne nere","feather",[["school","fulmine",4]]],["Vento a favore","waves",[["swift",3]]],
	["Occhi in alto","eye",[["vs","lontano",4]]],["Nuvole basse","waves",[["wait","path",1]]],
	["Tuono nel becco","flash",[["on","path",8.,"scoppio",80,"fulmine",6.,1]]],
	["Planare","feather",[["on","schiva",4.,"affretta",.7,"art1"]]],["Becco","knife",[["crit",2]]],
	["Regina delle tempeste","flash",[["on","critico",3.,"colpisci",55,"fulmine"],["when","corvo",8]]]],
	[["Linfa lenta","leaf",[["care",4]]],["Semi","flower",[["wait","art1",.4]]],
	["Corteccia","tree",[["ac",1]]],["Muschio","leaf",[["zone",9]]],
	["Il bosco cammina","forest",[["wait","path",5],["company","hp",40]]],
	["Pioggia di maggio","water",[["on","burst",4.,"cura_tutti",3]]],["Radice madre","tree",[["pool",8],["gain",4]]],
	["Primavera","flower",[["on","cura",8.,"scudo",12],["care",10]]]]]
const SPELLS := [
	{"cap":"Raggio","title":"Raggio di luna","icon":"star-crescent","tint":"c8d8ff","reach":15.,"wait":16.,"tag":"luce","text":"Un raggio d’argento resta per 6 secondi sul nemico e brucia chi sta entro 3 metri.","when":"Su chi non può spostarsi.","kind":"apre","why":"chiama la luna","does":[["zone","luna",3.,6.,1.,"luce",[["hit",.4,"luce"]]]]},
	{"cap":"Bacche","title":"Bacche benefiche","icon":"leaf","tint":"9be070","wait":18.,"tag":"natura","text":"Una manciata di bacche: 14 vita a te e ai compagni subito, e altre per 6 secondi.","when":"Quando la vita scende per tutti.","kind":"salva","why":"","does":[["heal_all",14.,14.],["buff","regen.bacche",6.,3.]]}]
