extends RefCounted

# Numbers and trees of the class. How to read them: talents.gd and spells.gd.
const BASE := [8,12,13,14,15,10]
const KEY := 4
const SAVES := [4,5]
const DIE := 8
const ARMOUR := "nessuna"
const SHIELD := false
const DEEDS := [
	["Occhio per le anime",[["vs","ferito",6]]],
	["Filo di scorta",[["on","uccidi",3.,"energia",12]]],
	["Ordito fitto",[["dmg","art1",12]]],
	["Coperta di voci",[["on","sfinito",40.,"scudo",26]]],
	["Telaio completo",[["pool",1],["dmg","arts",10]]]]
const TREES := [
	[["Tasche profonde","sack",[["wait","path",.6]]],["Etichette","script-text",[["when","pieno",4]]],
	["Scaffale","treasure-chest",[["on","art0",4.,"energia",3]]],["Pezzo raro","diamond-stone",[["crit",2]]],
	["Vetrina","treasure-chest",[["on","path",8.,"affretta",3,"art0"]]],
	["Catalogo","book-open-variant",[["school","anima",4]]],["Doppioni","circle-multiple",[["on","critico",6.,"risorsa",.4]]],
	["Collezione completa","crown",[["on","pieno",8.,"forza",18,8.],["on","pieno",8.,"scudo",14]]]],
	[["Porta socchiusa","door-open",[["when","posseduto",6]]],["Altra voce","ghost",[["wait","path",1]]],
	["Pelle in prestito","human-male",[["guard","posseduto",5]]],["Mani altrui","handshake",[["vs","vicino",4]]],
	["Ospite gradito","ghost",[["on","path",8.,"cura",18]]],
	["Due respiri","heart-pulse",[["on","burst",4.,"cura",2]]],["Fuori controllo","flare",[["critdmg",12]]],
	["Casa infestata","ghost",[["on","path",10.,"fretta",30,8.],["on","path",10.,"forza",12,8.]]]],
	[["Prima voce","music-note",[["company","power",7]]],["Seconda voce","music-note",[["company","left",12]]],
	["Filo e nodo","link-variant",[["dmg","art1",5]]],["Risonanza","bell",[["when","compagnia",4]]],
	["Coro intero","account-group",[["price","path",1]]],
	["Lamento basso","waves",[["on","morde",3.,"esponi",2,4.]]],["Voce che resta","ghost",[["on","perdi",3.,"energia",5]]],
	["Canone a tre","account-group",[["company","power",25],["on","perdi",5.,"scoppio",70,"anima",4.]]]]]
const SPELLS := [
	{"cap":"Sudario","title":"Sudario","icon":"ghost","tint":"d8ecff","wait":18.,"tag":"anima","text":"Le voci ti avvolgono: 22 danni assorbiti, e chi ti sta entro 4 metri si ferma per un secondo.","when":"Quando ti raggiungono.","kind":"regge","why":"copriti di voci","does":[["ward",22.,8.],["halt_all",4.,1.]]},
	{"cap":"Cucitura","title":"Cucitura","icon":"link-variant","tint":"b8e0ff","reach":15.,"wait":12.,"tag":"anima","text":"Un filo passa da un nemico all’altro, fino a quattro, e li ferisce tutti.","when":"Contro più nemici vicini fra loro.","kind":"apre","why":"cucili insieme","does":[["chain",4,1.1,"anima"]]}]
