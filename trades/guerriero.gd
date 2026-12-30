extends RefCounted

# Numbers and trees of the class. How to read them: talents.gd and spells.gd.
# Forza, Destrezza, Costituzione, Intelligenza, Saggezza, Carisma.
const BASE := [15,12,14,8,13,10]
const KEY := 0
const SAVES := [0,2]
const DIE := 10
const ARMOUR := "pesante"
const SHIELD := true
const DEEDS := [
	["Recuperare energie",[["on","sfinito",60.,"cura",22]]],
	["Azione impetuosa",[["on","spezza",12.,"affretta",4,"arts"]]],
	["Attacco extra",[["dmg","auto",25]]],
	["Indomito",[["again",30.]]],
	["Maestro delle armi",[["crit",5],["on","critico",4.,"risorsa",15]]]]
const TREES := [
	[["Piedi piantati","shield",[["guard","immobile",3]]],["Ferro temprato","anvil",[["ac",1]]],
	["Scudata pesante","hammer",[["dmg","open",5]]],["Rancore","scale-balance",[["on","ferito",3.,"risorsa",3]]],
	["Muraglia","castle",[["wait","path",4],["zone",25]]],
	["Fermezza provata","shield-sun",[["wait","art0",1],["on","art0",1.,"scudo",4]]],["Vendetta di ferro","sword",[["when","pieno",5]]],
	["L’ultimo sulla soglia","door-open",[["on","mortale",120.,"revive",30],["guard","ferito",10]]]],
	[["Mano allenata","fencing",[["dmg","auto",6]]],["Occhio al varco","crosshairs",[["hit",1]]],
	["Affondo","sword-cross",[["crit",2]]],["Passo d’arme","run-fast",[["wait","art1",.7]]],
	["Quarto taglio","knife",[["on","path",5.,"colpisci",90,"ferro"]]],
	["Finitore","skull",[["vs","ferito",5]]],["Ritmo rubato","timer-sand",[["on","scoppio",6.,"affretta",1,"path"]]],
	["Danza delle lame","flash",[["critdmg",30],["on","critico",2.,"energia",10]]]],
	[["Voce del capitano","bell-ring",[["on","inizio",10.,"energia",8]]],["Razione divisa","heart-plus",[["on","uccidi",1.,"cura",3]]],
	["Avanti insieme","account-group",[["when","folla",4]]],["Carica di Mira","run-fast",[["dmg","art1",8]]],
	["Stendardo alto","lighthouse-on",[["wait","path",5],["on","path",10.,"scudo",18]]],
	["Ordine secco","script-text",[["on","spezza",6.,"forza",4,6.]]],["Disciplina","scale-balance",[["save",4,1],["price","arts",1]]],
	["Nessuno resta indietro","crown",[["on","uccidi",8.,"affretta",3,"arts"],["on","uccidi",8.,"forza",12,8.]]]]]
const SPELLS := [
	{"cap":"Spazzata","title":"Spazzata d’acciaio","icon":"sword-cross","tint":"ffb074","wait":9.,"tag":"ferro","text":"Un giro completo con l’arma: ferisci tutti entro 4 metri e li respingi di un passo.","when":"Quando ne hai due o più addosso.","kind":"apre","why":"spazzali via","span":4.,"does":[["blast",4.,1.2,"ferro"],["push",1.5,4.]]},
	{"cap":"Sfida","title":"Grido di sfida","icon":"bell-ring","tint":"ffd9a0","wait":22.,"tag":"ferro","text":"Per 8 secondi subisci un terzo di danni in meno e ottieni 30 Tenacia.","when":"Prima che arrivi il peggio.","kind":"regge","why":"sfidali","does":[["buff","guard.sfida",8.,.33],["gain",30.]]}]
