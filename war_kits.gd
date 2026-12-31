extends RefCounted

# How each class fights in the tactical combat (war.gd). A class is a page of
# plain data: the resource it lives on, what its two main blows ask and give,
# six abilities learnt with the levels, and the stroke of luck that changes the
# order of things. Nothing here runs: war.gd reads it, the page of the
# abilities explains it, the advice and the test bots follow it, so the four
# can never disagree.
#
# "res": name, symbol, colour, kind, what it does by itself in a fight a second
#   furia     empty at first: blows given and wounds taken fill it, peace drains it
#   mana      full at first and slow to come back: spending it badly is losing
#   energia   full at first and quick: never let it stand full
#   essenza   empty at first, filled by curses and wounds over time
#   pool      the resource of the class itself (craft.gd) is the main one
# "j" the blow that gathers: price, main resource gained, class resource
#   gained, steps besides the blow, what it does, when.
# "k" the blow that spends: price, class resource spent, rest in seconds,
#   whether it reaches everybody around, conditions that make it great, the
#   same in words, steps besides the blow, what it does.
# "luck": moment, chance, ability made free, seconds, name.
# An ability: see the columns below. Conditions and steps are listed in war.gd.
enum {ID,NAME,ICON,TINT,LV,KIND,PRICE,REST,CAST,PACE,REACH,MORE,DOES,WHAT,WHY,BEST}
# Kinds, in the order in which a careful player thinks of them (war.gd, advise).
const KINDS := ["difesa","cura","provoca","segno","fortuna","slancio","fine","folla","controllo","colpo"]
const SPOKEN := {"difesa":"Difesa","cura":"Cura","provoca":"Provocazione","segno":"Da mantenere","fortuna":"Occasione","slancio":"Grande ricarica","fine":"Colpo finale","folla":"Contro i gruppi","controllo":"Controllo","colpo":"Situazione"}
const STD := 1.5
const LOW := 1.
const OFF := 0.
# Measured with tests/war_fights.gd: what a class deals and suffers, so that a
# common enemy lasts about 25 seconds for everybody and nobody walks through
# the Champion of the yard untouched. [damage, wounds]
const TUNE := {
	"guerriero":[.95,1.9],"barbaro":[.66,.7],"paladino":[1.3,1.6],"monaco":[1.4,.72],"ladro":[1.5,.65],"ranger":[1.35,.65],"branco":[.52,1.3],
	"burattinaio":[1.2,.75],"mago":[1.85,.62],"stregone":[.95,.85],"warlock":[1.35,1.],"druido":[1.5,1.5],"bardo":[2.1,1.],"chierico":[2.7,1.],
	"negromante":[.88,1.2],"emomante":[1.1,.85],"tessitore":[2.4,.85],"onironauta":[1.,1.6],"forgiatore":[.74,.85],"architetto":[1.5,1.],"cartografo":[1.65,1.]}
const ALL := {
"guerriero":{
	"res":["Furia","flare","e8503a","furia",0.],
	"j":[0.,15.,0.,[],"Un colpo di scudo che accende la Furia di 15.","È il tuo modo di raccogliere Furia: usala quando non hai di meglio."],
	"k":[35.,0.,6.,true,["su:spacca"],"su chi ha l’armatura spaccata",[],"Spende 35 Furia e scuote tutti quelli che ti stanno intorno. Su chi porta Spaccarmatura fa molto più male."],
	"luck":["ferito",.22,902,8.,"Rappresaglia"],
	"arts":[
		["spacca","Spaccarmatura","axe","e8a060",2,"segno",15.,0.,0.,STD,3.2,{},[["hit",.55,"ferro"],["segno","spacca",1.,3.,14.],["mark","esposto",6.,18.,14.]],"Rompe l’armatura per 14 secondi: ogni volta il nemico subisce il 6% in più, fino a tre volte.","tieni aperta la sua armatura",["fuori:spacca:3"]],
		["rappresaglia","Rappresaglia","sword-cross","ffce5a",4,"fortuna",0.,0.,0.,STD,3.2,{"only":true},[["hit",1.7,"ferro"],["shell",8.]],"Si accende quando un colpo ti ferisce: rispondi forte, gratis, e lo scudo assorbe 8 danni.","la Rappresaglia è pronta",[]],
		["ferro","Muro di ferro","shield","c8d0dc",6,"difesa",0.,40.,0.,OFF,0.,{},[["buff","guard.ferro",7.,.45]],"Per 7 secondi subisci quasi la metà. Non ferma il resto.","sta per arrivare un colpo grave",["pericolo"]],
		["grido","Grido di guerra","bell-ring","ff7a4a",8,"slancio",0.,60.,0.,OFF,0.,{},[["energia",35.],["buff","might.grido",12.,.22]],"Subito 35 Furia, e per 12 secondi colpisci il 22% più forte.","apri la tua finestra d’attacco",["lungo","su:spacca"]],
		["provoca","Provocazione","drama-masks","ffb074",3,"provoca",0.,9.,0.,OFF,20.,{},[["provoca"]],"Il nemico guarda solo te per 4 secondi, e poi ti ricorda.","sta andando addosso a un compagno",["altrui"]],
		["finale","Colpo di grazia","skull","ff5a4a",10,"fine",25.,4.,0.,STD,3.2,{"fine":.28},[["hit",2.5,"ferro"]],"Solo su chi ha meno di un quarto di vita: un colpo da due e mezzo.","è quasi finito",["fine"]]]},
"barbaro":{
	"res":["Ira","flare","ff5a2c","pool",0.],
	"j":[0.,6.,0.,[],"Un colpo dall’alto che accende l’Ira.","Ti serve Ira."],
	"k":[40.,0.,5.,true,["ris:75"],"con 75 Ira o più",[],"Spende 40 Ira e falcia chi ti sta intorno. Con almeno 75 Ira al momento del colpo fa molto più male."],
	"luck":["auto",.25,902,7.,"Colpo furioso"],
	"arts":[
		["lacera","Lacerare","knife","ff3a3a",2,"segno",12.,0.,0.,STD,3.4,{},[["hit",.4,"ferro"],["dot","lacera",.24,8,1.5,"sangue"]],"Apre una ferita che sanguina per 12 secondi.","fallo sanguinare",["fuori:lacera:2.5"]],
		["furioso","Colpo furioso","axe-battle","ffb040",4,"fortuna",0.,0.,0.,LOW,3.4,{"only":true},[["hit",1.5,"ferro"],["carica",12.]],"A volte l’arma ne chiama un altro: colpo gratis, più rapido, e 12 Ira.","il Colpo furioso è pronto",[]],
		["pelle","Pelle dura","shield","c0a080",6,"difesa",0.,40.,0.,OFF,0.,{},[["buff","guard.pelle",6.,.35],["buff","regen.pelle",6.,4.]],"Per 6 secondi subisci un terzo in meno e recuperi 4 vita al secondo.","le prendi troppo forte",["pericolo"]],
		["cieca","Furia cieca","flash","ff4a2a",8,"slancio",0.,60.,0.,OFF,0.,{},[["carica",50.],["buff","haste.cieca",10.,.35],["buff","might.cieca",10.,.15],["buff","frail.cieca",10.,.15]],"Per 10 secondi sei molto più veloce e più forte, ma subisci il 15% in più.","scatenati adesso",["lungo","vita>:55"]],
		["terrore","Urlo del terrore","ghost","c08aff",7,"controllo",10.,30.,0.,STD,0.,{"span":6.},[["paura_tutti",6.,3.]],"Chi è entro 6 metri scappa per 3 secondi.","sono in troppi",["folla:3"]],
		["turbine","Turbine","sync","ff9a5a",10,"folla",30.,8.,0.,STD,0.,{"channel":3.,"every":.6,"moving":true,"span":4.},[["blast",4.,.42,"ferro"]],"Giri su te stesso per 3 secondi, anche camminando, e ferisci tutti quelli vicini.","sono vicini fra loro",["folla:2"]]]},
"paladino":{
	"res":["Fervore","candelabra","ffd86a","mana",3.2],
	"j":[5.,0.,1.,[],"Una martellata che accende una Luce.","Ti servono tre Luci."],
	"k":[0.,3.,4.,true,["zona:consacra"],"dentro la tua terra consacrata",[["shell",8.]],"Spende tre Luci: un colpo sacro intorno a te e uno scudo che assorbe 8 danni. Nella terra consacrata fa molto più male."],
	"luck":["auto",.18,902,9.,"Parola di luce"],
	"arts":[
		["consacra","Terra consacrata","circle-double","ffe08a",2,"segno",12.,0.,0.,STD,0.,{},[["zone","consacra",5.,12.,1.5,"luce",[["hit",.16,"luce"]],[]]],"Per 12 secondi la terra sotto di te brucia i nemici e li tiene attenti a te.","consacra la terra dove combatti",["fuori_zona:consacra"]],
		["parola","Parola di luce","heart-plus","fff0a8",4,"cura",18.,0.,1.8,STD,0.,{"amico":true},[["cura",24.]],"Un secondo e otto di preghiera: 24 vita a chi sta peggio. Quando si accende da sola è immediata e gratis.","qualcuno è ferito",["feriti:60"]],
		["egidad","Scudo divino","shield-sun","fff4c8",6,"difesa",0.,45.,0.,OFF,0.,{},[["buff","guard.egidad",6.,.5]],"Per 6 secondi subisci la metà.","sta per arrivare un colpo grave",["pericolo"]],
		["giusta","Ira dei giusti","white-balance-sunny","ffb84a",8,"slancio",0.,60.,0.,OFF,0.,{},[["carica",3.],["buff","might.giusta",12.,.2]],"Subito tre Luci, e per 12 secondi colpisci il 20% più forte.","apri la tua finestra d’attacco",["lungo"]],
		["castigo","Mano del castigo","drama-masks","ffcf74",3,"provoca",3.,9.,0.,OFF,20.,{},[["provoca"]],"Il nemico guarda solo te per 4 secondi.","sta andando addosso a un compagno",["altrui"]],
		["ira","Martello dell’ira","hammer","ff9a4a",10,"fine",8.,6.,0.,STD,16.,{"fine":.28},[["hit",1.9,"luce"],["carica",1.]],"Da lontano, solo su chi ha meno di un quarto di vita. Accende anche una Luce.","è quasi finito",["fine"]]]},
"monaco":{
	"res":["Energia","flash","ffe070","energia",10.],
	"j":[28.,0.,0.,[],"Un pugno rapido. Costa 28 energia, che torna in fretta.","Mai due volte di fila la stessa mossa."],
	"k":[30.,0.,4.,false,["me:slegato"],"dopo tre mosse diverse di fila",[["togli","slegato"]],"Il colpo che chiude. Dopo tre mosse diverse di fila fa molto più male."],
	"luck":["open",.3,902,8.,"Calcio della gru"],
	"flow":"slegato",
	"arts":[
		["meridiani","Punti di pressione","gesture-tap","8fe0d0",2,"segno",20.,0.,0.,LOW,3.,{},[["hit",.45,"ferro"],["segno","meridiani",1.,1.,14.],["mark","esposto",10.,10.,14.]],"Per 14 secondi il nemico subisce il 10% in più.","tocca i suoi punti di pressione",["fuori:meridiani:2.5"]],
		["gru","Calcio della gru","feather","c8f0ff",4,"fortuna",0.,0.,0.,LOW,3.4,{"only":true},[["hit",1.4,"ferro"],["cura_me",4.]],"Un pugno a volte apre la strada: calcio gratis che ti ridà 4 vita.","il Calcio della gru è pronto",[]],
		["quiete","Respiro profondo","candle","a8e0ff",6,"cura",0.,35.,0.,STD,0.,{"channel":3.,"every":.5},[["cura_me",7.],["energia",5.]],"Tre secondi fermo: recuperi 42 vita e 30 energia. Se cammini si interrompe.","fermati a respirare",["vita:50"]],
		["drago","Soffio del drago","flare","ff9a5a",8,"slancio",0.,60.,0.,OFF,0.,{},[["energia",50.],["buff","haste.drago",10.,.4]],"Subito 50 energia, e per 10 secondi le tue mosse sono molto più rapide.","apri la tua finestra d’attacco",["lungo"]],
		["spazzata","Spazzata","sync","ffd098",7,"controllo",15.,24.,0.,STD,0.,{"span":4.},[["stordisci_tutti",4.,2.]],"Chi è entro 4 metri resta stordito per 2 secondi.","fermali tutti",["folla:2"]],
		["morte","Tocco della morte","skull","e8f0ff",10,"fine",20.,12.,0.,STD,3.,{"fine":.22},[["hit",3.4,"anima"]],"Solo su chi ha meno di un quinto di vita: il colpo più forte che hai.","è quasi finito",["fine"]]]},
"ladro":{
	"res":["Energia","flash","ffe070","energia",10.],
	"j":[35.,0.,0.,[],"Costa 35 energia e dà un’Occasione, due se colpisci alle spalle.","Ti mancano Occasioni."],
	"k":[25.,0.,1.5,false,["pool:4"],"con quattro o cinque Occasioni",[],"Spende tutte le Occasioni: più ne hai, più fa male. Con quattro o cinque è il tuo colpo migliore."],
	"luck":["auto",.2,905,7.,"Colpo basso"],
	"arts":[
		["ritmo","Danza di lame","fencing","ffd070",2,"segno",20.,0.,0.,LOW,0.,{"pool":2.},[["buff","haste.ritmo",18.,.25]],"Spende due Occasioni: per 18 secondi arma ed energia corrono un quarto più veloci.","tieni viva la danza",["senza:haste.ritmo:2","pool:2"]],
		["taglio","Emorragia","water","ff4a5a",4,"segno",25.,0.,0.,LOW,3.,{"pool":3.},[["dot","taglio",.3,8,2.,"sangue"]],"Spende tre Occasioni: il nemico sanguina per 16 secondi.","fallo sanguinare",["fuori:taglio:2.5","pool:3","lungo"]],
		["evasione","Evasione","domino-mask","b8b0ff",6,"difesa",0.,40.,0.,OFF,0.,{},[["buff","guard.evasione",5.,.6]],"Per 5 secondi quasi ogni colpo ti manca.","ti stanno addosso",["pericolo"]],
		["adrenalina","Adrenalina","heart-pulse","ff8a5a",8,"slancio",0.,60.,0.,OFF,0.,{},[["energia",60.],["buff","might.adrenalina",10.,.2]],"Subito 60 energia, e per 10 secondi colpisci il 20% più forte.","apri la tua finestra d’attacco",["lungo","basso:45"]],
		["basso","Colpo basso","knife","c8a8ff",3,"controllo",20.,20.,0.,LOW,3.,{},[["stordisci",2.5],["carica",2.]],"Lo stordisci per 2 secondi e mezzo e guadagni due Occasioni. A volte torna pronto da solo.","stordiscilo",["pool<:3"]],
		["polvere","Polvere negli occhi","ghost","d8d0c0",10,"controllo",10.,35.,0.,LOW,10.,{},[["acceca",5.]],"Un nemico che non stai colpendo vaga alla cieca per 5 secondi.","togline uno di mezzo",["folla:3"]]]},
"ranger":{
	"res":["Concentrazione","crosshairs","c0e070","energia",7.],
	"j":[0.,10.,0.,[],"Una spina, anche in cammino, che ti ridà 10 Concentrazione.","Ti serve Concentrazione."],
	"k":[40.,0.,5.,false,["su:morso"],"su chi è già avvelenato",[],"Spende 40 Concentrazione. Su chi porta il tuo morso di serpe fa molto più male."],
	"luck":["auto",.2,902,8.,"Raffica"],
	"arts":[
		["morso","Morso di serpe","bottle-tonic-plus","9fe05a",2,"segno",15.,0.,0.,STD,28.,{},[["hit",.3,"natura"],["dot","morso",.24,9,2.,"natura"]],"Una spina avvelenata: brucia per 18 secondi e prepara il colpo grande.","avvelenalo",["fuori:morso:3"]],
		["raffica","Raffica","feather","e0ffb0",4,"fortuna",0.,0.,0.,STD,16.,{"only":true},[["hit",.6,"natura"],["later",.2,[["hit",.6,"natura"]]],["later",.4,[["hit",.6,"natura"]]]],"L’arco a volte trova il ritmo: tre spine gratis in un respiro.","la Raffica è pronta",[]],
		["disimpegno","Disimpegno","undo-variant","a8d8ff",6,"difesa",0.,22.,0.,OFF,0.,{},[["blink",-8.],["buff","guard.disimpegno",3.,.4]],"Salti indietro di 8 metri, e per 3 secondi subisci meno.","ti è addosso",["addosso","ferito:80"]],
		["rapido","Tiro rapido","run-fast","ffd070",8,"slancio",0.,60.,0.,OFF,0.,{},[["energia",40.],["buff","haste.rapido",10.,.45]],"Subito 40 Concentrazione, e per 10 secondi tiri molto più in fretta.","apri la tua finestra d’attacco",["lungo"]],
		["pastoia","Spina uncinata","link-variant","93d78b",5,"controllo",10.,18.,0.,LOW,18.,{},[["rallenta",.5,8.],["hit",.2,"natura"]],"Per 8 secondi il nemico cammina a metà velocità.","rallentalo prima che arrivi",["lontano:7","di_corsa"]],
		["mirato","Tiro mirato","crosshairs","f0ffc0",10,"colpo",30.,9.,2.2,STD,24.,{},[["hit",2.7,"natura"]],"Due secondi fermo con il fiato trattenuto, poi un tiro da quasi tre.","hai il tempo di mirare",["calmo"]]]},
"branco":{
	"res":["Fiato","paw","f0b060","energia",7.],
	"j":[0.,9.,0.,[],"Un morso di lancia che ti ridà 9 Fiato e fa crescere il Legame.","Ti serve Fiato."],
	"k":[35.,0.,5.,true,["su:odore"],"su chi perde sangue",[],"Spende 35 Fiato e chiude la morsa intorno a te. Su chi perde sangue fa molto più male."],
	"luck":["bestia",.16,902,8.,"Assalto del branco"],
	"arts":[
		["odore","Odore di sangue","water","ff6a5a",2,"segno",14.,0.,0.,STD,3.4,{},[["hit",.35,"natura"],["dot","odore",.22,8,2.,"sangue"]],"Sanguina per 16 secondi, e le bestie lo sentono.","fallo sanguinare",["fuori:odore:2.5"]],
		["assalto","Assalto del branco","account-group","ffcf74",4,"fortuna",0.,0.,0.,LOW,18.,{"only":true},[["hit",1.6,"natura"],["carica",10.]],"Un morso delle bestie apre la strada: tutti addosso, gratis.","il branco è pronto",[]],
		["pelliccia","Pelliccia folta","shield","c8a880",6,"difesa",0.,40.,0.,OFF,0.,{},[["buff","guard.pelliccia",6.,.4]],"Per 6 secondi subisci il 40% in meno.","le prendi troppo forte",["pericolo"]],
		["luna_c","Luna di caccia","star-crescent","ffd8a0",8,"slancio",0.,60.,0.,OFF,0.,{},[["carica",50.],["buff","might.luna_c",12.,.2]],"Subito 50 Legame, e per 12 secondi tu e le bestie colpite più forte.","apri la caccia",["lungo"]],
		["ringhio","Ringhio","ghost","c08aff",5,"controllo",10.,26.,0.,STD,0.,{"span":6.},[["paura_tutti",6.,2.5]],"Chi è entro 6 metri scappa per 2 secondi e mezzo.","sono in troppi",["folla:3"]],
		["gola","Alla gola","knife","ff5a4a",10,"fine",20.,6.,0.,STD,3.4,{"fine":.3},[["hit",2.3,"natura"]],"Solo su chi ha meno di un terzo di vita.","è quasi finito",["fine"]]]},
"burattinaio":{
	"res":["Destrezza","gesture-swipe-horizontal","f0c8a0","energia",9.],
	"j":[25.,0.,0.,[["filo"]],"Un ago che costa 25 Destrezza e lega il nemico con un filo.","Legane più che puoi."],
	"k":[30.,0.,5.,false,["pool:3"],"con tre o più nemici legati, o tre fili sullo stesso",[],"Tagli i fili di colpo. Con almeno tre fili tesi fa molto più male."],
	"luck":["open",.22,902,8.,"Strappo improvviso"],
	"arts":[
		["nodo","Nodo stretto","link-variant","ffe0c0",2,"segno",18.,0.,0.,STD,16.,{},[["dot","nodo",.24,8,2.,"ombra"],["fiacca",.15,16.]],"Il filo sega per 16 secondi, e intanto lui colpisce il 15% più piano.","stringi il nodo",["fuori:nodo:3"]],
		["strappo_f","Strappo improvviso","knife","ffa07a",4,"fortuna",0.,0.,0.,LOW,16.,{"only":true},[["hit",1.5,"ombra"],["energia",15.]],"Un filo cede al momento giusto: colpo gratis e 15 Destrezza.","lo Strappo è pronto",[]],
		["scambio_p","Al suo posto","human-male","e0c0a0",6,"difesa",0.,38.,0.,OFF,0.,{},[["buff","guard.scambio_p",6.,.5]],"Per 6 secondi metà dei colpi li prende un fantoccio.","fatti sostituire",["pericolo"]],
		["prima","Prima attrice","drama-masks","ff9ab0",8,"slancio",0.,60.,0.,OFF,0.,{},[["energia",60.],["buff","haste.prima",10.,.35]],"Subito 60 Destrezza, e per 10 secondi le mani corrono.","sali in scena",["lungo"]],
		["pendolo","Pendolo","timer-sand","d8c0ff",5,"controllo",15.,24.,0.,LOW,14.,{},[["radica",4.]],"I fili lo tengono fermo sul posto per 4 secondi: può colpire solo chi gli è vicino.","tienilo dov’è",["di_corsa"]],
		["sipario","Sipario","circle-multiple","ffc0a0",10,"folla",30.,10.,0.,STD,14.,{},[["blast",5.,1.1,"ombra"]],"Tutti i fili si tendono insieme: ferisce chi è entro 5 metri dal bersaglio.","sono vicini fra loro",["folla_lui:2"]]]},
"mago":{
	"res":["Mana","water","4a90ff","mana",1.9],
	"j":[7.,0.,0.,[["segno","scossa",1.,4.,10.]],"Si lancia da fermo e costa 7 mana. Ogni Dardo carica il bersaglio, fino a quattro volte.","È il tuo lancio di base."],
	"k":[18.,0.,6.,false,["su:scossa:3"],"con tre o quattro cariche sul nemico",[["togli_segno","scossa"]],"Costa 18 mana, è immediata, e fa scoppiare le cariche dei Dardi. Con tre o quattro fa molto più male."],
	"luck":["open",.22,902,10.,"Dardo rovente"],
	"arts":[
		["ardore","Bruciatura","torch","ff8a3a",2,"segno",10.,0.,0.,STD,28.,{},[["dot","ardore",.23,8,2.,"fuoco"]],"Brucia per 16 secondi. Si lancia anche camminando.","dagli fuoco",["fuori:ardore:3","lungo"]],
		["rovente","Dardo rovente","flare","ffb040",4,"fortuna",0.,0.,0.,STD,28.,{"only":true},[["hit",1.9,"fuoco"]],"Un Dardo a volte ne prepara un altro: gratis, immediato, quasi il doppio.","il Dardo rovente è pronto",[]],
		["barriera","Barriera di gelo","snowflake","a8e4ff",6,"difesa",8.,30.,0.,OFF,0.,{},[["ward",28.,10.]],"Uno scudo che assorbe 28 danni per 10 secondi. Finché regge, i colpi non rallentano i lanci.","copriti",["pericolo"]],
		["potere","Potere arcano","star-four-points","c8a8ff",8,"slancio",0.,60.,0.,OFF,0.,{},[["buff","might.potere",12.,.25],["buff","haste.potere",12.,.15]],"Per 12 secondi lanci più in fretta e fai un quarto di danno in più. Usalo con mana da spendere.","apri la tua finestra d’attacco",["lungo","ris:50"]],
		["ritorno","Richiamo del mana","sync","6ab0ff",5,"cura",0.,50.,0.,STD,0.,{"channel":4.,"every":.5},[["energia",6.5]],"Quattro secondi fermo: recuperi 52 mana. Se cammini o ti interrompono, il resto è perso.","ti manca il mana: fermati a raccoglierlo",["basso:22","calmo"]],
		["pecora","Forma d’agnello","paw","f0e8ff",7,"controllo",10.,20.,1.4,STD,22.,{"altro":true},[["trasforma",8.]],"Un nemico che non stai colpendo diventa un agnello per 8 secondi. Un colpo lo risveglia.","togline uno di mezzo",["folla:2"]]]},
"stregone":{
	"res":["Mana","water","7a80ff","mana",2.],
	"j":[6.,0.,0.,[],"Lancio breve da 6 mana che alza l’Instabilità.","È il tuo lancio di base."],
	"k":[16.,0.,6.,false,["pool:50"],"con l’Instabilità sopra metà",[["scarica",30.]],"Costa 16 mana e scarica 30 Instabilità. Sopra metà fa molto più male: è il modo di non perdere il controllo."],
	"luck":["burst",.35,902,8.,"Riflusso"],
	"arts":[
		["statica","Carica statica","flash","c8b8ff",2,"segno",10.,0.,0.,STD,16.,{},[["dot","statica",.23,8,2.,"fulmine"]],"Scintille per 16 secondi, anche lanciate camminando.","caricalo di scintille",["fuori:statica:3"]],
		["riflusso","Riflusso","sync","ff9ae0",4,"fortuna",0.,0.,0.,STD,16.,{"only":true},[["hit",1.7,"arcano"],["energia",10.]],"La magia che torna indietro: gratis, immediata, e ti ridà 10 mana.","il Riflusso è pronto",[]],
		["velo_s","Pelle di Velo","shield","b8a8ff",6,"difesa",6.,32.,0.,OFF,0.,{},[["ward",26.,10.]],"Uno scudo che assorbe 26 danni.","copriti",["pericolo"]],
		["marea_s","Marea selvaggia","waves","ff80d0",8,"slancio",0.,60.,0.,OFF,0.,{},[["energia",25.],["buff","haste.marea_s",12.,.35]],"Subito 25 mana, e per 12 secondi lanci molto più in fretta.","apri la tua finestra d’attacco",["lungo"]],
		["repulsione","Repulsione","undo-variant","d0c0ff",5,"controllo",10.,24.,0.,LOW,0.,{"span":5.},[["push",6.,5.],["rallenta_tutti",9.,.5,4.]],"Spinge via chi ti è addosso e lo rallenta per 4 secondi.","allontanali",["addosso"]],
		["prisma","Prisma","diamond-stone","ffc0f0",10,"colpo",24.,12.,2.2,STD,16.,{},[["hit",1.6,"arcano"],["later",.25,[["hit",.7,"fuoco"]]],["later",.5,[["hit",.7,"gelo"]]]],"Due secondi di lancio, tre colori in fila: quasi tre colpi in uno.","hai il tempo di lanciarlo",["calmo"]]]},
"warlock":{
	"res":["Mana","water","8a60ff","mana",1.2],
	"j":[7.,0.,0.,[],"Lancio da fermo di 7 mana che toglie Debito.","È il tuo lancio di base."],
	"k":[14.,0.,6.,false,["su:agonia","su:corrode"],"con Agonia e Corrosione sul nemico",[],"Costa 14 mana. Con tutte e due le tue maledizioni addosso fa molto più male."],
	"luck":["piaga",.12,902,9.,"Crepuscolo"],
	"arts":[
		["agonia","Agonia","eye","a0ff80",2,"segno",9.,0.,0.,STD,16.,{},[["dot","agonia",.21,9,2.,"ombra"]],"Consuma per 18 secondi.","maledicilo con Agonia",["fuori:agonia:3"]],
		["crepuscolo","Crepuscolo","star-crescent","9a7aff",4,"fortuna",0.,0.,0.,STD,16.,{"only":true},[["hit",1.8,"ombra"]],"Le maledizioni a volte aprono uno spiraglio: dardo gratis e immediato.","il Crepuscolo è pronto",[]],
		["patto","Patto di sangue","heart-pulse","ff6a8a",5,"cura",0.,6.,0.,STD,0.,{},[["paga",14.],["energia",24.]],"Dai 14 vita, ricevi 24 mana.","cambia vita con mana",["basso:25","vita>:65"]],
		["corrode","Corrosione","mushroom","c0d060",4,"segno",9.,0.,1.2,STD,16.,{},[["dot","corrode",.26,7,2.,"ombra"]],"Lancio breve: consuma per 14 secondi.","maledicilo con Corrosione",["fuori:corrode:3"]],
		["drena","Risucchio","water","ff7a9a",7,"cura",10.,14.,0.,STD,14.,{"channel":4.,"every":1.},[["hit",.45,"ombra"],["cura_me",7.]],"Quattro secondi fermo: lo ferisci e ti prendi 28 vita.","riprenditi la vita",["vita:60"]],
		["oscuro","Patto oscuro","pentagram","b07aff",8,"slancio",0.,60.,0.,OFF,0.,{},[["ward",24.,10.],["buff","might.oscuro",12.,.22]],"Uno scudo da 24, e per 12 secondi fai il 22% in più.","apri la tua finestra d’attacco",["lungo"]]]},
"druido":{
	"res":["Mana","water","7ac8ff","mana",2.4],
	"j":[6.,0.,0.,[],"Costa 6 mana e fa crescere la Linfa.","È il tuo colpo di base."],
	"k":[15.,0.,6.,false,["su:lunare"],"su chi porta il Fuoco di luna",[],"Costa 15 mana. Su chi porta il Fuoco di luna fa molto più male, e cura."],
	"luck":["auto",.2,902,9.,"Germoglio improvviso"],
	"arts":[
		["lunare","Fuoco di luna","star-crescent","c8d8ff",2,"segno",9.,0.,0.,STD,18.,{},[["hit",.25,"natura"],["dot","lunare",.21,8,2.,"natura"]],"Brucia di luce per 16 secondi, in qualunque forma.","tieni acceso il Fuoco di luna",["fuori:lunare:3"]],
		["ricrescita","Ricrescita","leaf","9be070",3,"cura",14.,0.,1.7,STD,0.,{"amico":true},[["cura",18.],["cura_poi",12.,8.]],"Cura 18 subito e 12 in otto secondi a chi sta peggio. Quando sboccia da sola è gratis e immediata.","qualcuno è ferito",["feriti:62"]],
		["corteccia","Corteccia","tree","b0a070",6,"difesa",0.,38.,0.,OFF,0.,{},[["buff","guard.corteccia",7.,.4]],"Per 7 secondi subisci il 40% in meno, anche mentre curi.","sta per arrivare un colpo grave",["pericolo"]],
		["natura_c","Respiro della foresta","forest","7ad070",8,"slancio",0.,60.,0.,OFF,0.,{},[["energia",30.],["carica",40.],["buff","might.natura_c",12.,.2]],"Subito 30 mana e 40 Linfa, e per 12 secondi tutto rende di più.","apri la tua finestra",["lungo"]],
		["rovi_d","Rovi","link-variant","b8d86a",5,"controllo",10.,20.,1.2,STD,18.,{"altro":true},[["radica",7.]],"Un nemico resta impigliato per 7 secondi: può colpire solo chi gli è vicino.","tienine fermo uno",["folla:2"]],
		["purga","Acqua di fonte","water-well","a8f0e8",7,"cura",8.,8.,0.,STD,0.,{"amico":true},[["purifica"],["cura",8.]],"Toglie una maledizione o un veleno, e cura 8.","togli la maledizione",["maledetto"]]]},
"bardo":{
	"res":["Fiato","music-note","ffb0d8","mana",3.],
	"j":[5.,0.,1.,[],"Costa 5 Fiato e aggiunge una Nota.","Ti servono Note."],
	"k":[10.,3.,5.,false,["me:haste.marcia_b"],"mentre suona la Marcia",[],"Spende tre Note: ferisce e cura. Durante la Marcia fa molto più male."],
	"luck":["auto",.2,902,9.,"Ispirazione"],
	"arts":[
		["marcia_b","Marcia","bell","ffcf74",2,"segno",12.,0.,0.,STD,0.,{},[["buff","haste.marcia_b",20.,.15]],"Per 20 secondi tutta la compagnia ha il passo più svelto.","tieni viva la Marcia",["senza:haste.marcia_b:3"]],
		["ispira","Ispirazione","star-four-points","fff0b0",3,"cura",14.,0.,1.6,STD,0.,{"amico":true},[["cura",20.]],"Una strofa che cura 20 a chi sta peggio. Quando arriva da sola è gratis e immediata.","qualcuno è ferito",["feriti:62"]],
		["controcanto","Controcanto","shield","ffd8f0",6,"difesa",6.,35.,0.,OFF,0.,{},[["ward_all",18.,8.]],"Uno scudo da 18 a tutta la compagnia.","coprili tutti",["pericolo"]],
		["bis","Gran finale","flare","ff9a5a",8,"slancio",0.,60.,0.,OFF,0.,{},[["carica",5.],["buff","might.bis",12.,.2]],"Subito cinque Note, e per 12 secondi ogni nota pesa di più.","apri la tua finestra",["lungo"]],
		["stonata","Stonatura","bell-ring","d08aff",5,"segno",10.,0.,0.,STD,14.,{},[["dot","stonata",.2,8,2.,"anima"],["fiacca",.12,16.]],"Un fischio nelle orecchie per 16 secondi: ferisce, e lui colpisce il 12% più piano.","fagli fischiare le orecchie",["fuori:stonata:3"]],
		["placa","Nota pura","candle","a8f0e8",7,"cura",8.,8.,0.,STD,0.,{"amico":true},[["purifica"],["cura",8.]],"Toglie una maledizione o un veleno, e cura 8.","togli la maledizione",["maledetto"]]]},
"chierico":{
	"res":["Mana","water","8ab8ff","mana",2.6],
	"j":[6.,0.,0.,[],"Lancio da fermo di 6 mana: ferisce e fa crescere la Fede.","Nessuno ha bisogno di te."],
	"k":[14.,0.,6.,false,["su:sacro"],"su chi porta il Fuoco sacro",[],"Costa 14 mana: ferisce da lontano e cura tutti. Su chi porta il Fuoco sacro fa molto più male."],
	"luck":["open",.25,902,10.,"Lampo di grazia"],
	"arts":[
		["sacro","Fuoco sacro","candelabra","ffd45a",2,"segno",9.,0.,0.,STD,28.,{},[["dot","sacro",.22,8,2.,"luce"]],"Brucia di luce per 16 secondi.","accendi il Fuoco sacro",["fuori:sacro:3"]],
		["preghiera","Preghiera","heart-plus","fff0b0",3,"cura",14.,0.,1.8,STD,0.,{"amico":true},[["cura",28.]],"Due secondi scarsi di preghiera: 28 vita a chi sta peggio. Il Lampo di grazia la rende gratis e immediata.","qualcuno è ferito",["feriti:65"]],
		["scudo_c","Parola di scudo","shield-sun","fff8d0",5,"difesa",10.,14.,0.,STD,0.,{"amico":true},[["copri",22.,12.]],"Uno scudo da 22 su chi sta peggio.","coprilo prima del colpo",["pericolo"]],
		["ali","Ali di grazia","feather","ffffff",8,"slancio",0.,60.,0.,OFF,0.,{},[["energia",35.],["buff","might.ali",12.,.2]],"Subito 35 mana, e per 12 secondi luce e cure rendono di più.","apri la tua finestra",["lungo"]],
		["purifica","Purificazione","water-well","a8f0e8",6,"cura",8.,8.,0.,STD,0.,{"amico":true},[["purifica"],["cura",10.]],"Toglie una maledizione o un veleno, e cura 10.","togli la maledizione",["maledetto"]],
		["scongiuro","Scongiuro","ghost","e8e0ff",10,"controllo",10.,30.,0.,STD,0.,{"span":7.},[["paura_tutti",7.,3.]],"Chi è entro 7 metri fugge per 3 secondi.","sono in troppi",["folla:3"]]]},
"negromante":{
	"res":["Essenza","ghost","a070e0","essenza",0.],
	"j":[0.,8.,0.,[],"Maledice il nemico, anche camminando: ogni volta che marcisce ti dà Essenza.","Tieni la maledizione addosso e raccogli Essenza."],
	"k":[45.,0.,5.,false,["su:rot","su:putrefa"],"con Maledizione e Putrefazione sul nemico",[["energia",0.]],"Spende 45 Essenza, da fermo. Con tutte e due le maledizioni addosso raccoglie molto di più."],
	"luck":["piaga",.12,902,9.,"Tocco gelido"],
	"arts":[
		["putrefa","Putrefazione","mushroom","a8d84a",2,"segno",0.,0.,0.,STD,18.,{},[["dot","putrefa",.22,8,2.,"natura"]],"Una seconda maledizione che marcisce per 16 secondi e dà Essenza.","aggiungi la Putrefazione",["fuori:putrefa:3"]],
		["gelido","Tocco gelido","snowflake","9ad8ff",4,"fortuna",0.,0.,0.,STD,18.,{"only":true},[["hit",1.5,"morte"],["cura_me",5.],["energia",10.]],"Le maledizioni a volte aprono una crepa: colpo gratis, 5 vita e 10 Essenza.","il Tocco gelido è pronto",[]],
		["ossa_a","Armatura d’ossa","bone","e8e0c8",6,"difesa",15.,30.,0.,OFF,0.,{},[["ward",26.,12.]],"Spende 15 Essenza: ossa che assorbono 26 danni.","copriti",["pericolo"]],
		["esercito","Chiamata dei morti","account-group","8fffc0",8,"slancio",30.,60.,1.5,STD,0.,{},[["summon","schiera",{"look":"bones","left":16.,"hp":40.,"power":.32,"every":1.25,"speed":5.4,"tag":"morte","tint":"8fffc0"}],["summon","schiera",{"look":"bones","left":16.,"hp":40.,"power":.32,"every":1.25,"speed":5.4,"tag":"morte","tint":"8fffc0"}],["buff","might.esercito",14.,.15]],"Spende 30 Essenza: due morti si alzano per 16 secondi e tu fai il 15% in più.","chiama i morti",["lungo","ris:30"]],
		["risucchio","Risucchio di vita","water","cf92ff",5,"cura",20.,10.,0.,STD,15.,{"channel":3.,"every":.75},[["hit",.4,"morte"],["cura_me",7.]],"Tre secondi fermo e 20 Essenza: lo ferisci e ti prendi 28 vita.","riprenditi la vita",["vita:62"]],
		["orrore","Orrore","skull","b08aff",7,"controllo",10.,24.,0.,STD,16.,{"altro":true},[["paura",5.]],"Un nemico che non stai colpendo fugge per 5 secondi.","mandane via uno",["folla:2"]]]},
"emomante":{
	"res":["Sangue","water","ff3a52","pool",0.],
	"j":[0.,8.,0.,[["paga",2.]],"Costa 2 vita e dà Sangue: il nemico sanguina.","Ti serve Sangue."],
	"k":[30.,0.,5.,false,["vita<:70"],"con meno di 70 vita",[["cura_me",8.]],"Spende 30 Sangue e ti ridà 8 vita. Più sei ferito, più conviene: sotto 70 vita fa molto più male."],
	"luck":["piaga",.12,902,8.,"Goccia che trabocca"],
	"arts":[
		["marchio_s","Marchio cremisi","pentagram","ff6a6a",2,"segno",0.,0.,0.,STD,14.,{"vita":5.},[["dot","marchio_s",.25,8,2.,"sangue"]],"Costa 5 vita: il nemico perde sangue per 16 secondi, e tu ne guadagni.","imprimi il Marchio",["fuori:marchio_s:3"]],
		["goccia","Goccia che trabocca","water","ff9aa0",4,"fortuna",0.,0.,0.,STD,14.,{"only":true},[["hit",1.6,"sangue"],["cura_me",6.]],"Il sangue a volte trabocca: colpo gratis e 6 vita.","il sangue trabocca",[]],
		["coagulo","Coagulo","shield","d86a6a",6,"difesa",15.,30.,0.,OFF,0.,{},[["ward",26.,12.]],"Spende 15 Sangue: una crosta che assorbe 26 danni.","copriti",["pericolo"]],
		["febbre","Febbre","heart-pulse","ff5a3a",8,"slancio",0.,60.,0.,OFF,0.,{"vita":10.},[["carica",50.],["buff","haste.febbre",12.,.3]],"Costa 10 vita: subito 50 Sangue, e per 12 secondi tutto è più rapido.","alza la febbre",["lungo","vita>:55"]],
		["sorso","Sorso","heart-plus","ff8a8a",5,"cura",25.,12.,0.,STD,13.,{"channel":3.,"every":.75},[["hit",.4,"sangue"],["cura_me",8.]],"Spende 25 Sangue: tre secondi fermo, e ti riprendi 32 vita.","riprenditi la vita",["vita:55"]],
		["pulsa","Pozza viva","circle-double","ff4a5a",10,"folla",25.,12.,0.,STD,14.,{},[["blast",5.,.7,"sangue"],["zone","sangue",5.,6.,1.,"sangue",[["hit",.16,"sangue"]],[]]],"Ferisce chi è vicino al bersaglio e lascia una pozza che brucia.","sono vicini fra loro",["folla_lui:2"]]]},
"tessitore":{
	"res":["Mana","water","9ad0ff","mana",2.],
	"j":[6.,0.,0.,[["segno","lutto_t",1.,3.,12.]],"Lancio da fermo di 6 mana. Ogni Lamento pesa sul nemico, fino a tre volte.","È il tuo lancio di base."],
	"k":[14.,0.,6.,false,["su:lutto_t:3"],"con tre Lamenti addosso",[["togli_segno","lutto_t"],["anima"]],"Costa 14 mana. Con tre Lamenti addosso fa molto più male, e ti lascia un’Anima."],
	"luck":["open",.22,902,9.,"Voce ritrovata"],
	"arts":[
		["filamento","Filamento","link-variant","b8e4ff",2,"segno",9.,0.,0.,STD,15.,{},[["dot","filamento",.22,8,2.,"anima"]],"Un filo d’anima che si consuma per 16 secondi.","tendi il Filamento",["fuori:filamento:3"]],
		["voce","Voce ritrovata","ghost","e0f4ff",4,"fortuna",0.,0.,0.,STD,15.,{"only":true},[["hit",1.7,"anima"],["energia",8.]],"Qualcuno risponde al Lamento: colpo gratis, immediato, e 8 mana.","una Voce ti risponde",[]],
		["sudario","Sudario","shield","c8d8e8",6,"difesa",8.,30.,0.,OFF,0.,{},[["ward",26.,10.]],"Un velo che assorbe 26 danni.","copriti",["pericolo"]],
		["raccolto","Raccolto","coffin","8ff0ff",8,"slancio",0.,60.,0.,OFF,0.,{},[["anima"],["anima"],["buff","might.raccolto",12.,.22]],"Subito due Anime, e per 12 secondi fai il 22% in più.","apri la tua finestra",["lungo"]],
		["silenzio_t","Bavaglio","music-note","d0d0ff",7,"controllo",10.,24.,0.,LOW,18.,{},[["silenzia",5.]],"Per 5 secondi il nemico non può lanciare nulla.","toglili la voce",["canta"]],
		["consola","Consolazione","heart-plus","c8ffe8",5,"cura",14.,4.,1.6,STD,0.,{"amico":true},[["cura",20.]],"Un’anima consola chi sta peggio: 20 vita.","qualcuno è ferito",["feriti:55"]]]},
"onironauta":{
	"res":["Mana","water","b89aff","mana",2.2],
	"j":[6.,0.,0.,[],"Costa 6 mana, anche camminando, e lascia Torpore.","È il tuo lancio di base."],
	"k":[15.,0.,6.,false,["su:torpore:3"],"con tre o più Torpore",[],"Costa 15 mana. Su chi ha tre o più Torpore fa molto più male."],
	"luck":["auto",.18,902,9.,"Sogno a occhi aperti"],
	"arts":[
		["incubo","Incubo","eye","9d7bff",2,"segno",9.,0.,0.,STD,16.,{},[["dot","incubo",.22,8,2.,"sogno"]],"Un brutto sogno che lo consuma per 16 secondi.","dagli un Incubo",["fuori:incubo:3"]],
		["aperti","Sogno a occhi aperti","creation","e8d8ff",4,"fortuna",0.,0.,0.,STD,16.,{"only":true},[["hit",1.6,"sogno"],["energia",8.]],"Un colpo che avevi già sognato: gratis, e 8 mana.","l’avevi già sognato",[]],
		["nebbia","Corpo di nebbia","ghost","c8c0e8",6,"difesa",0.,38.,0.,OFF,0.,{},[["buff","guard.nebbia",5.,.55]],"Per 5 secondi più di metà dei colpi ti attraversa.","diventa nebbia",["pericolo"]],
		["profondo","Sonno profondo","star-crescent","a890ff",8,"slancio",0.,60.,0.,OFF,0.,{},[["energia",25.],["buff","might.profondo",12.,.25]],"Subito 25 mana, e per 12 secondi fai un quarto in più.","apri la tua finestra",["lungo"]],
		["addorm","Addormentare","star-crescent","b8c0ff",5,"controllo",10.,18.,1.4,STD,18.,{"altro":true},[["trasforma",8.]],"Un nemico che non stai colpendo dorme per 8 secondi. Un colpo lo sveglia.","addormentane uno",["folla:2"]],
		["eco_s","Sogno che torna","sync","d8b8ff",10,"colpo",22.,12.,2.,STD,16.,{},[["hit",1.4,"sogno"],["later",1.5,[["hit",1.2,"sogno"]]]],"Due secondi di lancio: colpisce adesso, e di nuovo un attimo dopo.","hai il tempo di lanciarlo",["calmo"]]]},
"forgiatore":{
	"res":["Vigore","hammer","ffb060","furia",0.],
	"j":[0.,14.,0.,[],"Un colpo di martello che dà 14 Vigore e scalda la forgia.","Ti serve Vigore."],
	"k":[35.,0.,6.,true,["pool:50"],"con il Calore sopra metà",[],"Spende 35 Vigore intorno a te e lascia piastre addosso. Con il Calore sopra metà fa molto più male."],
	"luck":["ferito",.2,902,8.,"Scintilla viva"],
	"arts":[
		["marchia","Marchio rovente","torch","ff8a3a",2,"segno",12.,0.,0.,STD,3.4,{},[["hit",.35,"fuoco"],["dot","marchia",.2,8,2.,"fuoco"],["fiacca",.1,16.]],"Brucia per 16 secondi, e lui colpisce il 10% più piano.","marchialo a fuoco",["fuori:marchia:3"]],
		["scintilla_v","Scintilla viva","flash","ffe080",4,"fortuna",0.,0.,0.,STD,3.4,{"only":true},[["hit",1.6,"fuoco"],["shell",8.]],"Un colpo subìto fa scintille: rispondi gratis e aggiungi una piastra.","la Scintilla è pronta",[]],
		["incudine","Incudine","anvil","c0c8d0",6,"difesa",0.,40.,0.,OFF,0.,{},[["buff","guard.incudine",7.,.45]],"Per 7 secondi subisci quasi la metà.","sta per arrivare un colpo grave",["pericolo"]],
		["mantice","Mantice","waves","ff9a4a",8,"slancio",0.,60.,0.,OFF,0.,{},[["energia",35.],["buff","might.mantice",12.,.22]],"Subito 35 Vigore, e per 12 secondi colpisci il 22% più forte.","soffia sul fuoco",["lungo"]],
		["richiama","Rintocco d’incudine","bell-ring","ffb074",3,"provoca",0.,9.,0.,OFF,20.,{},[["provoca"]],"Il nemico guarda solo te per 4 secondi.","sta andando addosso a un compagno",["altrui"]],
		["tempra_f","Ultima tempra","hammer","ff6a3a",10,"fine",25.,5.,0.,STD,3.4,{"fine":.28},[["hit",2.3,"fuoco"]],"Solo su chi ha meno di un quarto di vita.","è quasi finito",["fine"]]]},
"architetto":{
	"res":["Midollo","bone","e8e0c8","essenza",0.],
	"j":[0.,10.,0.,[],"Una scheggia che raccoglie 10 Midollo.","Ti serve Midollo."],
	"k":[40.,0.,5.,false,["su:crepato"],"su chi ha le ossa incrinate",[],"Spende 40 Midollo, da fermo. Su chi ha le ossa incrinate fa molto più male e ti rende Ossa."],
	"luck":["bestia",.16,902,8.,"Pezzo di ricambio"],
	"arts":[
		["crepato","Ossa incrinate","bone","fff0d0",2,"segno",12.,0.,0.,STD,16.,{},[["hit",.3,"morte"],["segno","crepato",1.,1.,16.],["mark","esposto",10.,10.,16.]],"Per 16 secondi il nemico subisce il 10% in più.","incrinagli le ossa",["fuori:crepato:3"]],
		["ricambio","Pezzo di ricambio","cog","ffe8b0",4,"fortuna",0.,0.,0.,STD,16.,{"only":true},[["hit",1.5,"morte"],["carica",2.]],"La creatura perde un pezzo utile: colpo gratis e due Ossa.","un pezzo è pronto",[]],
		["gabbia","Gabbia toracica","shield","f0e8d0",6,"difesa",15.,32.,0.,OFF,0.,{},[["ward",28.,12.]],"Spende 15 Midollo: costole che assorbono 28 danni.","copriti",["pericolo"]],
		["cantiere","Cantiere","pickaxe","d8c8a0",8,"slancio",0.,60.,0.,OFF,0.,{},[["energia",30.],["carica",5.],["buff","might.cantiere",12.,.2]],"Subito 30 Midollo e cinque Ossa, e per 12 secondi fai il 20% in più.","apri il cantiere",["lungo"]],
		["palizzata","Palizzata","castle","e0d0b0",5,"controllo",10.,22.,0.,STD,16.,{},[["radica",4.]],"Ossa dal terreno lo tengono fermo sul posto per 4 secondi.","tienilo dov’è",["di_corsa"]],
		["frana","Frana d’ossa","grave-stone","f0f0e0",10,"folla",30.,10.,1.4,STD,14.,{},[["blast",5.,1.3,"morte"]],"Ferisce chi è entro 5 metri dal bersaglio.","sono vicini fra loro",["folla_lui:2"]]]},
"cartografo":{
	"res":["Energia dimensionale","radar","6ae0ff","energia",8.],
	"j":[22.,0.,6.,[["segno","coord",1.,3.,12.]],"Costa 22 energia e segna una coordinata sul nemico, fino a tre.","Ti servono tre coordinate."],
	"k":[25.,0.,5.,false,["su:coord:3"],"con tre coordinate sul nemico",[["togli_segno","coord"]],"Spende 25 energia. Con tre coordinate lo spazio si chiude nel punto esatto e fa molto più male."],
	"luck":["auto",.2,902,8.,"Scorciatoia"],
	"arts":[
		["deriva","Deriva","waves","3ab8ff",2,"segno",16.,0.,0.,STD,16.,{},[["dot","deriva",.22,8,2.,"vuoto"],["rallenta",.35,16.]],"Lo spazio gli scivola sotto per 16 secondi: lo ferisce e lo rallenta.","mandalo alla Deriva",["fuori:deriva:3"]],
		["scorciatoia","Scorciatoia","map-marker-path","b0f4ff",4,"fortuna",0.,0.,0.,LOW,16.,{"only":true},[["hit",1.4,"vuoto"],["segno","coord",3.,3.,12.]],"Una strada che non c’era: colpo gratis e subito tre coordinate.","la Scorciatoia è aperta",[]],
		["altrove","Altrove","door-open","c8f4ff",6,"difesa",0.,38.,0.,OFF,0.,{},[["buff","guard.altrove",5.,.55]],"Per 5 secondi più di metà dei colpi finisce altrove.","sii altrove",["pericolo"]],
		["zenit","Zenit","compass-rose","ffe0a0",8,"slancio",0.,60.,0.,OFF,0.,{},[["energia",60.],["carica",50.],["buff","might.zenit",12.,.2]],"Subito 60 energia e 50 Rotta, e per 12 secondi fai il 20% in più.","apri la tua finestra",["lungo"]],
		["confine","Confine","circle-double","8ab0ff",5,"controllo",12.,24.,0.,LOW,16.,{},[["radica",4.]],"Una riga che non può passare: resta sul posto per 4 secondi.","tienilo dov’è",["di_corsa"]],
		["atlante","Pagina strappata","book-open-variant","a8e8ff",10,"folla",30.,10.,0.,STD,14.,{},[["blast",5.,1.,"vuoto"]],"Strappi il pezzo di mondo intorno a lui: ferisce chi è entro 5 metri.","sono vicini fra loro",["folla_lui:2"]]]}
}
# Bodies of a class that change its resource: the bear of the druid.
static var faces := {}
static var pages := {}

static func page(id: String) -> Dictionary:
	if not pages.has(id):
		var way := "res://hearts/%s.gd"%(id if id else "guerriero")
		pages[id] = load(way).PAGE if ResourceLoader.exists(way) else ALL.get(id,{})
	return pages[id]

# The name, symbol and colour of an effect that an ability leaves, for the list
# on the screen (auras.gd). Empty for the effects of the classes themselves.
static func face(id: String) -> Array:
	if faces.is_empty():
		for who in ALL:
			var p := page(who)
			for row in p.arts+[p.J,p.K]:
				faces[row[ID]] = [row[NAME],row[ICON],row[TINT]]
			faces.merge(p.get("faces",{}))
		faces.merge({"scossa":["Carica","flash","9fb6ff"],"slegato":["Tre mosse","sync","ffe39a"],"lutto_t":["Lamento","ghost","9ad0ff"],"coord":["Coordinata","crosshairs","6ae0ff"]})
	return faces.get(id,faces.get(id.get_slice(".",1),[]) if "." in id else [])
