extends RefCounted

# Numbers and trees of the class. How to read them: talents.gd and spells.gd.
const BASE := [8,14,13,15,12,10]
const KEY := 3
const SAVES := [3,4]
const DIE := 6
const ARMOUR := "nessuna"
const SHIELD := false
const DEEDS := [
	["Recupero arcano",[["on","uccidi",3.,"energia",12]]],
	["Armatura del mago",[["ac",3]]],
	["Invocazione potente",[["dmg","blows",10]]],
	["Scudo",[["on","sfinito",40.,"scudo",28]]],
	["Padronanza degli incantesimi",[["wait","arts",1.5]]]]
const TREES := [
	[["Scintille","flare",[["school","fuoco",4]]],["Mano calda","torch",[["wait","art1",.5]]],
	["Combustione","flash",[["dot",10]]],["Aria secca","waves",[["vs","segno.el.fuoco",5]]],
	["Cometa gemella","star",[["on","path",8.,"scoppio",80,"fuoco",4.,1]]],
	["Incendio","flare",[["dmg","art1",7]]],["Cenere viva","candle",[["on","uccidi",4.,"affretta",1,"art1"]]],
	["Cuore di fornace","torch",[["on","critico",3.,"piaga",45,"fuoco"],["crit",5]]]],
	[["Brina sulle dita","snowflake",[["school","gelo",4]]],["Aria di vetro","diamond-stone",[["hold",8]]],
	["Gelo profondo","snowflake",[["wait","art0",1]]],["Lama di ghiaccio","knife",[["vs","fermo",5]]],
	["Cuspide doppia","snowflake",[["on","path",6.,"affretta",4,"art0"]]],
	["Pelle di brina","shield",[["on","art0",4.,"scudo",5]]],["Crepa nel ghiaccio","creation",[["vs","crepe",4]]],
	["Inverno","star-crescent",[["on","scoppio",8.,"ferma",1.5],["guard","scudo",12]]]],
	[["Studio notturno","book-open-variant",[["school","arcano",5]]],["Memoria","script-text",[["pool",8],["gain",5]]],
	["Frase breve","timer-sand",[["price","blows",2]]],["Attenzione","eye",[["when","immobile",4]]],
	["Eco dell’eco","sync",[["on","path",4.,"energia",18]]],
	["Formula chiusa","pentagram",[["on","pieno",5.,"forza",6,6.]]],["Penna ferma","feather",[["dmg","blows",4]]],
	["Parola assoluta","wizard-hat",[["on","pieno",12.,"affretta",6,"arts"],["critdmg",25]]]]]
const SPELLS := [
	{"cap":"Dardi","title":"Dardo incantato","icon":"star-four-points","tint":"c8a8ff","reach":18.,"wait":8.,"tag":"arcano","text":"Tre dardi di forza che non sbagliano mai: colpiscono il nemico uno dopo l’altro.","when":"Sempre utile, anche mentre ti sposti.","kind":"apre","why":"tre dardi sicuri","does":[["hit",.55,"arcano"],["later",.2,[["hit",.55,"arcano"]]],["later",.4,[["hit",.55,"arcano"]]]]},
	{"cap":"Tempesta","title":"Tempesta di ghiaccio","icon":"snowflake","tint":"98dcff","reach":16.,"wait":20.,"tag":"gelo","text":"Per 6 secondi grandine e gelo cadono sul nemico e su chi gli sta entro 5 metri, e li rallentano.","when":"Su un gruppo, prima che ti raggiunga.","kind":"nutre","why":"chiama la grandine","does":[["zone","tempesta",5.,6.,1.,"gelo",[["hit",.4,"gelo"],["halt",.3]]]]}]
