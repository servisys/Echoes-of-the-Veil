extends RefCounted

# Numbers and trees of the class. How to read them: talents.gd and spells.gd.
const BASE := [15,8,13,10,12,14]
const KEY := 0
const SAVES := [4,5]
const DIE := 10
const ARMOUR := "pesante"
const SHIELD := true
const DEEDS := [
	["Imposizione delle mani",[["on","sfinito",50.,"cura",25]]],
	["Punizione divina",[["on","burst",5.,"colpisci",55,"luce"]]],
	["Aura di protezione",[["save",0,2],["save",1,2],["save",2,2],["save",3,2],["save",4,2],["save",5,2]]],
	["Aura di coraggio",[["soak",5]]],
	["Punizione radiosa",[["dmg","blows",12],["school","luce",6]]]]
const TREES := [
	[["Giuramento","shield",[["ac",1]]],["Schiena dritta","shield-sun",[["guard","scudo",4]]],
	["Pane e ferro","heart-plus",[["on","open",4.,"cura",2]]],["Porta chiusa","castle",[["wait","path",1.2]]],
	["Egida doppia","shield-sun",[["on","path",8.,"cura_tutti",15]]],
	["Pietà","handshake",[["care",5]]],["Colpo assorbito","shield",[["on","ferito",4.,"scudo",3]]],
	["Baluardo dei vivi","crown",[["on","sfinito",45.,"riparo",50,6.],["ac",2]]]],
	[["Dito puntato","scale-balance",[["vs","segno.condanna",7]]],["Martello caldo","hammer",[["dmg","open",5]]],
	["Occhio per occhio","eye",[["on","ferito",3.,"forza",2,5.]]],["Sentenza","hammer",[["dmg","art1",6]]],
	["Condanna breve","scale-balance",[["wait","path",5]]],
	["Ira giusta","flare",[["crit",2]]],["Nessun appello","skull",[["vs","ferito",5]]],
	["Giorno del giudizio","white-balance-sunny",[["on","art1",7.,"colpisci",90,"luce"],["critdmg",20]]]],
	[["Lume","candle",[["school","luce",4]]],["Canto del mattino","music-note",[["wait","art0",.8]]],
	["Olio nella lampada","candelabra",[["zone",9]]],["Mani calde","heart",[["on","art1",4.,"cura",3]]],
	["Faro sul mare","lighthouse-on",[["price","path",1],["wait","path",3]]],
	["Dentro la luce","white-balance-sunny",[["when","zona",5]]],["Carica in più","star",[["on","critico",4.,"risorsa",.4]]],
	["Alba","white-balance-sunny",[["on","scoppio",7.,"cura_tutti",12],["on","scoppio",7.,"risorsa",1]]]]]
const SPELLS := [
	{"cap":"Destriero","title":"Carica consacrata","icon":"run-fast","tint":"ffe9a8","reach":13.,"wait":13.,"tag":"luce","text":"Ti lanci sul nemico fino a 13 metri, lo colpisci e lo fermi per un secondo.","when":"Per raggiungere chi è lontano o fermare un canto.","kind":"ferma","why":"piombagli addosso","does":[["leap"],["hit",1.1,"luce",1.]]},
	{"cap":"Scudo","title":"Scudo della fede","icon":"shield-sun","tint":"fff0b8","wait":20.,"cost":1.,"tag":"luce","text":"Uno scudo di luce assorbe 25 danni a te e ai compagni per 10 secondi. Costa una Luce.","when":"Prima dello scontro duro.","kind":"regge","why":"alza lo scudo","does":[["ward_all",25.,10.]]}]
