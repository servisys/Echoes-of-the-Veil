extends RefCounted

# Numbers and trees of the class. How to read them: talents.gd and spells.gd.
const BASE := [15,13,14,8,12,10]
const KEY := 0
const SAVES := [0,4]
const DIE := 10
const ARMOUR := "media"
const SHIELD := false
const DEEDS := [
	["Compagno di tana",[["company","hp",15]]],
	["Fiuto",[["vs","segno.preda",10],["save",4,2]]],
	["Assalto coordinato",[["on","open",8.,"colpisci",55,"natura"]]],
	["Pelo ritto",[["on","sfinito",40.,"riparo",35,6.]]],
	["Primo del branco",[["company","power",20],["dmg","blows",10]]]]
const TREES := [
	[["Dominanza","crown",[["when","capo",4]]],["Artigli lunghi","paw",[["dmg","auto",6]]],
	["Collottola","paw",[["vs","vicino",4]]],["Sfida","sword-cross",[["wait","path",1.3]]],
	["Alfa e basta","crown",[["on","path",8.,"scudo",20]]],
	["Gola","knife",[["crit",2]]],["Zampata doppia","paw",[["dmg","open",5]]],
	["Il più grosso","paw",[["when","artigli",18],["on","critico",3.,"cura",6]]]],
	[["Giro largo","map-marker-path",[["swift",3]]],["Al fianco","paw",[["company","power",6]]],
	["Indica la preda","crosshairs",[["price","art1",4]]],["Affannare","heart-pulse",[["vs","segno.preda",5]]],
	["Caccia lunga","map-marker-path",[["wait","path",3],["price","path",8]]],
	["Pasto","bone",[["on","uccidi",3.,"risorsa",7]]],["Accerchiare","circle-multiple",[["vs","solo",4]]],
	["Notte di caccia","star-crescent",[["on","path",12.,"fretta",25,10.],["on","morde",4.,"energia",6]]]],
	[["Ciotola piena","heart-plus",[["company","hp",12]]],["Richiamo dolce","bell",[["wait","art0",.5]]],
	["Pelo contro pelo","shield",[["guard","compagnia",3]]],["Leccare le ferite","heart",[["on","morde",3.,"cura",1]]],
	["Sangue di fratelli","link-variant",[["wait","path",4],["on","path",8.,"cura",12]]],
	["Nessuno solo","account-group",[["company","left",12]]],["Lutto","grave-stone",[["on","perdi",5.,"forza",5,8.]]],
	["Tana","forest",[["on","perdi",8.,"affretta",5,"art0"],["guard","compagnia",10]]]]]
const SPELLS := [
	{"cap":"Ululato","title":"Ululato di caccia","icon":"bell-ring","tint":"e8b870","wait":20.,"tag":"natura","text":"Per 8 secondi tu e i compagni colpite il 15% più forte.","when":"All’inizio di uno scontro.","kind":"nutre","why":"chiama la caccia","does":[["buff","might.ululato",8.,.15],["gain",15.]]},
	{"cap":"Azzanna","title":"Morso alla caviglia","icon":"paw","tint":"ff8a5a","reach":10.,"wait":13.,"tag":"natura","text":"Balzi sul nemico, lo azzanni e lo tieni fermo per 1,5 secondi: sanguina.","when":"Per fermare chi canta o scappa.","kind":"ferma","why":"tienilo per la caviglia","does":[["leap"],["hit",.9,"natura",1.5],["dot","squarcio",.2,4,1.,"natura"]]}]
