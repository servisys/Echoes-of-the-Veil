extends RefCounted

# Numbers and trees of the class. How to read them: talents.gd and spells.gd.
const BASE := [13,8,14,10,15,12]
const KEY := 4
const SAVES := [4,5]
const DIE := 8
const ARMOUR := "media"
const SHIELD := true
const DEEDS := [
	["Discepolo della vita",[["care",8]]],
	["Incanalare divinità",[["on","spezza",15.,"scoppio",60,"luce",6.]]],
	["Colpi benedetti",[["dmg","blows",12]]],
	["Guaritore benedetto",[["on","art0",4.,"cura_tutti",6]]],
	["Intervento divino",[["on","mortale",180.,"revive",45]]]]
const TREES := [
	[["Mani leggere","heart-plus",[["care",4]]],["Acqua e lino","water",[["wait","art0",.6]]],
	["Olio santo","bottle-tonic-plus",[["on","art0",3.,"scudo",4]]],["Preghiera breve","candle",[["price","art0",2]]],
	["Cerchio largo","circle-double",[["zone",30],["wait","path",2]]],
	["Pane spezzato","hand-coin",[["on","burst",4.,"cura_tutti",3]]],["Costanza","heart",[["save",2,1],["pool",6]]],
	["Nessuno cade","shield-sun",[["on","sfinito",40.,"cura_tutti",35]]]],
	[["Verbo duro","script-text",[["school","luce",4]]],["Campana a morto","bell",[["wait","art1",.8]]],
	["Zelo","flare",[["when","pieno",5]]],["Acqua sul marmo","waves",[["vs","fermo",4]]],
	["Fuori da qui","door-open",[["on","path",6.,"scoppio",70,"luce",5.,1]]],
	["Condanna","white-balance-sunny",[["dmg","art1",7]]],["Fede che brucia","candelabra",[["on","art1",5.,"piaga",16,"luce"]]],
	["Mezzogiorno","white-balance-sunny",[["on","pieno",10.,"affretta",12,"art1"],["school","luce",6]]]],
	[["Sogno premonitore","eye",[["save",1,1]]],["Pelle d’oca","feather",[["on","mancato",3.,"risorsa",4]]],
	["Già visto","sync",[["guard","sano",3]]],["Un passo prima","run-fast",[["on","resisti",4.,"scudo",6]]],
	["Doppio presagio","star-crescent",[["wait","path",5]]],
	["Calma","candle",[["energy",.3]]],["Occhi chiusi","star-crescent",[["school","anima",5],["ac",1]]],
	["Il giorno dopo","timer-sand",[["again",20.],["on","resisti",6.,"affretta",4,"arts"]]]]]
const SPELLS := [
	{"cap":"Parola","title":"Parola guaritrice","icon":"heart-plus","tint":"fff0b0","wait":9.,"tag":"luce","text":"Una parola sola, anche mentre corri: 22 vita a chi ne ha più bisogno.","when":"Quando Grazia non è pronta.","kind":"salva","why":"","does":[["mend",22.]]},
	{"cap":"Guardiani","title":"Guardiani spirituali","icon":"account-group","tint":"ffe08a","wait":24.,"tag":"luce","text":"Per 8 secondi spiriti di luce girano entro 5 metri da te: feriscono i nemici e ti ridanno vita.","when":"Quando i nemici ti vengono addosso.","kind":"nutre","why":"chiama i guardiani","does":[["zone","guardiani",5.,8.,1.,"luce",[["hit",.34,"luce"]],[["heal",1.5]]]]}]
