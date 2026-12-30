extends RefCounted

# Numbers and trees of the class. How to read them: talents.gd and spells.gd.
const BASE := [15,13,14,8,12,10]
const KEY := 0
const SAVES := [0,2]
const DIE := 12
const ARMOUR := "furia"
const SHIELD := false
const DEEDS := [
	["Ira",[["on","inizio",30.,"riparo",20,14.],["on","inizio",30.,"forza",8,14.]]],
	["Percezione del pericolo",[["save",1,3]]],
	["Attacco irruento",[["crit",5],["dmg","auto",10]]],
	["Ira implacabile",[["on","mortale",120.,"revive",25]]],
	["Campione primitivo",[["dmg","blows",12],["guard","sano",6]]]]
const TREES := [
	[["Occhi rossi","eye",[["when","pieno",4]]],["Carne dura","heart",[["guard","ferito",4]]],
	["Più forte","axe",[["dmg","art0",6]]],["Gola secca","water",[["on","uccidi",2.,"cura",3]]],
	["Ancora sangue","water",[["wait","path",4]]],
	["Dolore buono","heart-pulse",[["on","ferito",2.,"energia",3]]],["Senza ritorno","skull",[["when","ferito",5]]],
	["Furia cieca","flare",[["on","critico",3.,"colpisci",80,"sangue"],["critdmg",20]]]],
	[["Pelle d’orso","paw",[["soak",2]]],["Voce del lupo","paw",[["wait","path",.8]]],
	["Occhio d’aquila","feather",[["crit",2]]],["Terra dei padri","tree",[["school","natura",6]]],
	["Il quarto animale","paw",[["on","path",6.,"ristoro",3,7.]]],
	["Memoria del branco","account-group",[["when","compagnia",4]]],["Tamburo","circle-double",[["company","left",15]]],
	["Tutte le bestie","forest",[["company","power",40],["on","path",10.,"affretta",4,"arts"]]]],
	[["Passo pesante","run-fast",[["wait","art1",.9]]],["Peso morto","hammer",[["dmg","art1",7]]],
	["Sasso contro sasso","hammer",[["vs","fermo",4]]],["Radura","forest",[["vs","gruppo",4]]],
	["La terra ricorda","bridge",[["price","path",10],["on","path",5.,"ferma",1.]]],
	["Scossa","waves",[["on","art1",6.,"scoppio",15,"ferro",4.]]],["Macigno","diamond-stone",[["dmg","burst",5]]],
	["Montagna che cade","grave-stone",[["on","scoppio",7.,"scoppio",110,"ferro",5.]]]]]
const SPELLS := [
	{"cap":"Urlo","title":"Urlo intimidatorio","icon":"bell-ring","tint":"ff9a5a","wait":18.,"tag":"ferro","text":"Un urlo ferma per 1,5 secondi chi ti sta entro 6 metri e ti dà 20 Furia.","when":"Per spezzare un canto o prendere fiato.","kind":"ferma","why":"falli tremare","span":6.,"does":[["halt_all",6.,1.5],["gain",20.]]},
	{"cap":"Turbine","title":"Turbine d’asce","icon":"axe","tint":"ff7a4a","wait":14.,"cost":30.,"tag":"ferro","text":"Giri su te stesso per 3 secondi e ferisci tutti entro 3,5 metri. Costa 30 Furia.","when":"Con due o più nemici addosso.","kind":"spende","why":"gira e taglia","span":4.,"does":[["zone","turbine",3.5,3.,.5,"ferro",[["hit",.42,"ferro"]]]]}]
