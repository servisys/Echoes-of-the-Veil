extends RefCounted

# Numbers and trees of the class. How to read them: talents.gd and spells.gd.
const BASE := [8,14,12,15,13,10]
const KEY := 3
const SAVES := [1,3]
const DIE := 8
const ARMOUR := "leggera"
const SHIELD := false
const DEEDS := [
	["Senso della distanza",[["vs","lontano",6]]],
	["Scorciatoia",[["on","schiva",6.,"affretta",1.5,"arts"]]],
	["Linea retta",[["dmg","open",15]]],
	["Punto cieco",[["halve",13.]]],
	["Mappa del mondo",[["school","vuoto",12],["swift",6]]]]
const TREES := [
	[["Suole buone","run-fast",[["swift",3]]],["Diario di viaggio","book-open-variant",[["gain",8]]],
	["Prossima tappa","map-marker-path",[["wait","path",.9]]],["Aria nuova","feather",[["on","art0",4.,"scudo",3]]],
	["Due porte","door-open",[["on","path",6.,"energia",18]]],
	["Mai nello stesso posto","run-fast",[["on","schiva",4.,"forza",4,4.]]],["Vento alle spalle","waves",[["ac",1]]],
	["Ovunque","compass-rose",[["on","art0",6.,"scoppio",85,"vuoto",4.],["wait","art0",1.]]]],
	[["Compasso","compass-rose",[["when","immobile",4]]],["Angolo retto","crosshairs",[["crit",2]]],
	["Perimetro","circle-double",[["zone",10]]],["Triangolo","pentagram",[["vs","gruppo",4]]],
	["Figura perfetta","pentagram",[["wait","path",4],["dmg","path",10]]],
	["Costante","scale-balance",[["energy",.25]]],["Dimostrazione","script-text",[["when","zona",5]]],
	["Come volevasi","check-bold",[["on","path",10.,"esponi",18,7.],["critdmg",20]]]],
	[["Crepa sottile","diamond-stone",[["school","vuoto",4]]],["Strappo","waves",[["dmg","art1",6]]],
	["Bordo","knife",[["vs","crepe",4]]],["Vertigine","circle-double",[["hold",7]]],
	["Faglia aperta","diamond-stone",[["on","path",7.,"crepa",1]]],
	["Gravità","circle-multiple",[["vs","segno.esposto",5]]],["Il foglio si piega","script-text",[["wait","art1",.6]]],
	["Fuori mappa","star-four-points",[["on","scoppio",6.,"scoppio",95,"vuoto",5.,1]]]]]
const SPELLS := [
	{"cap":"Meridiano","title":"Meridiano","icon":"compass-rose","tint":"6ae0ff","reach":18.,"wait":10.,"tag":"vuoto","text":"Una linea taglia il mondo per 18 metri e ferisce tutto ciò che attraversa.","when":"Quando i nemici sono in fila.","kind":"apre","why":"traccia la linea","does":[["line",18.,1.4,1.3,"vuoto"]]},
	{"cap":"Bussola","title":"Bussola rotta","icon":"compass-rose","tint":"d08aff","reach":14.,"wait":19.,"tag":"vuoto","text":"Il nemico perde l’orientamento: fermo per 1,8 secondi, poi subisce il 15% di danni in più per 6 secondi.","when":"Per fermare un canto o preparare il colpo più forte.","kind":"ferma","why":"fagli perdere il nord","does":[["halt",1.8],["mark","esposto",15.,15.,6.],["hit",.6,"vuoto"]]}]
