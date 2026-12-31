extends RefCounted

# Numbers and trees of the class. How to read them: talents.gd and spells.gd.
const BASE := [10,13,15,12,8,14]
const KEY := 2
const SAVES := [2,5]
const DIE := 8
const ARMOUR := "nessuna"
const SHIELD := false
const DEEDS := [
	["Sangue vivo",[["on","uccidi",1.,"cura",6]]],
	["Coagulo",[["on","sfinito",40.,"scudo",24]]],
	["Vene aperte",[["school","sangue",10]]],
	["Circolo chiuso",[["wait","arts",.8]]],
	["Cuore secondo",[["on","mortale",120.,"revive",35],["when","ferito",10]]]]
const TREES := [
	[["Goccia","water",[["dmg","art0",6]]],["Filo rosso","link-variant",[["vs","piaga",4]]],
	["Comando","crown",[["wait","path",1.2]]],["Sudditi","account-group",[["vs","gruppo",4]]],
	["Corona di sangue","crown",[["on","path",8.,"scoppio",90,"sangue",5.,1]]],
	["Tributo","hand-coin",[["on","uccidi",2.,"risorsa",6]]],["Marea rossa","waves",[["dot",8]]],
	["Regno","castle",[["on","art0",4.,"piaga",30,"sangue"],["school","sangue",8]]]],
	[["Cicatrici","heart",[["guard","ferito",3]]],["Più a fondo","knife",[["when","ferito",4]]],
	["Il prezzo giusto","scale-balance",[["gain",7]]],["Lama aperta","knife",[["dmg","art1",5]]],
	["Offerta doppia","heart",[["wait","path",4],["on","path",6.,"risorsa",20]]],
	["Quasi","skull",[["crit",2]]],["Fino in fondo","heart-pulse",[["critdmg",12]]],
	["Martirio","skull",[["on","sfinito",25.,"forza",30,8.],["on","sfinito",25.,"affretta",6,"arts"]]]],
	[["Trasfondere","heart-pulse",[["care",5]]],["Plasma","bottle-tonic-plus",[["price","art1",4]]],
	["Crosta","shield",[["on","art1",4.,"scudo",3]]],["Gruppo zero","heart-plus",[["wait","path",1]]],
	["Vaso comunicante","link-variant",[["on","path",7.,"cura_tutti",12]]],
	["Pelle spessa","shield",[["guard","scudo",4]]],["Pulsazione","heart-pulse",[["pool",8]]],
	["Un corpo solo","heart",[["on","cura",6.,"risorsa",12],["soak",6]]]]]
const SPELLS := [
	{"cap":"Pioggia","title":"Pioggia rossa","icon":"water","tint":"ff2a42","reach":14.,"wait":14.,"cost":25.,"tag":"sangue","text":"Il sangue cade per 5 secondi entro 4 metri dal nemico e apre ferite. Costa 25 Sangue.","when":"Su un gruppo.","kind":"spende","why":"fai piovere sangue","does":[["zone","sangue",4.,5.,1.,"sangue",[["hit",.42,"sangue"]]]]},
	{"cap":"Crisalide","title":"Crisalide","icon":"heart","tint":"ff8a8a","wait":26.,"tag":"sangue","text":"Il sangue ti si chiude addosso: 30 danni assorbiti e 3 vita al secondo per 6 secondi.","when":"Quando la vita scende e non hai altro.","kind":"salva","why":"","does":[["ward",30.,8.],["buff","regen.crisalide",6.,3.]]}]
