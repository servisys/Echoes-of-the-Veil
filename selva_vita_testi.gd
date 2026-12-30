extends RefCounted

# The people of Ceppovivo, in the Selva Alta, and the stories they give. See
# contrada_gente.gd and contrada_storie.gd; enemies and places are in
# selva_vita.gd.
const Beast = preload("res://branco.gd")
const Foe = preload("res://valbruma_foe.gd")
const FEAR := ["Al fuoco! Tutti al fuoco!","Non toccate gli alberi!","Le accette! Dove sono le accette?","Rina! In casa!"]
const SPOTS := {
	"pentola":[Vector2(-186.6,-23.6),1.6,false],"ceppo":[Vector2(-181.4,-29.4),-1.2,false],"ceppo due":[Vector2(-185.6,-31.),.6,false],"panca":[Vector2(-181.,-24.6),-1.9,false],"panca due":[Vector2(-182.4,-22.2),-2.6,false],
	"porta sud":[Vector2(-188.8,-16.6),.2,false],"porta ponente":[Vector2(-198.8,-21.8),-1.5,false],"porta levante":[Vector2(-171.8,-25.2),1.5,false],
	"filare":[Vector2(-202.4,-28.4),-1.8,false],"filare due":[Vector2(-204.8,-33.6),.4,false],"cavalletto":[Vector2(-177.,-33.),2.4,false],"funghi":[Vector2(-191.4,-30.8),1.2,false],
	"altalena":[Vector2(-194.6,-35.8),1.6,false],"edicola":[Vector2(-171.2,-19.4),2.2,false],"catasta":[Vector2(-180.4,-16.4),-2.,false],
	"casa olga":[Vector2(-191.6,-26.3),0.,true],"casa cosimo":[Vector2(-187.9,-33.6),0.,true],"casa fulvia":[Vector2(-180.3,-33.9),0.,true],"casa guardie":[Vector2(-176.2,-29.4),0.,true],"casa nando":[Vector2(-177.2,-18.9),0.,true],
	"carbonaia":[Vector2(-280.,-22.),-2.6,false],"sentiero":[Vector2(-240.,2.4),1.6,false],
}
const CORNERS := [Vector2(-186.6,-20.),Vector2(-184.,-16.),Vector2(-189.,-22.6),Vector2(-189.6,-27.),Vector2(-186.,-28.4),Vector2(-182.2,-31.6),Vector2(-178.8,-30.4),Vector2(-178.8,-25.8),Vector2(-179.,-21.6),Vector2(-174.6,-22.4),Vector2(-195.,-31.4),Vector2(-199.4,-30.8),Vector2(-195.,-21.6),Vector2(-190.2,-33.),Vector2(-184.4,-34.8)]
const FOLK := {
	"olga":["Olga","Pianta un albero per ogni nato","mira",Color(.5,.62,.42),Color("c8c4ba"),.99,[[6.,"filare"],[12.5,"panca"],[14.,"filare"],[19.5,"panca"],[22.,"casa olga"]]],
	"cosimo":["Cosimo","Fa la zuppa di corteccia","smith",Color(.75,.55,.35),Color("6a4a34"),1.03,[[5.5,"pentola"],[23.,"casa cosimo"]]],
	"ettore":["Ettore","Guardia, accetta al fianco","smith",Color(.4,.52,.45),Color("2e2822"),1.07,[[6.,"porta sud"],[13.,"panca due"],[14.5,"porta ponente"],[21.,"porta sud"],[3.,"casa guardie"]]],
	"adele":["Adele","Guardia, riconosce i passi","mira",Color(.45,.5,.36),Color("7a4a2a"),1.05,[[7.,"porta levante"],[12.,"panca due"],[13.,"porta levante"],[20.,"porta ponente"],[2.,"casa guardie"]]],
	"fulvia":["Fulvia","Fa culle e bare","mira",Color(.8,.68,.5),Color("3a2a22"),1.03,[[7.,"cavalletto"],[12.5,"ceppo"],[14.,"cavalletto"],[20.,"ceppo"],[22.5,"casa fulvia"]]],
	"nando":["Nando","Ha freddo da tre mesi","smith",Color(.6,.62,.7),Color("a89c90"),.98,[[8.,"panca"],[12.,"catasta"],[19.,"ceppo due"],[23.5,"casa nando"]]],
	"bice":["Bice","Funghi, tonici e malumori","mira",Color(.7,.45,.5),Color("8a8078"),1.,[[7.5,"funghi"],[13.,"ceppo due"],[15.,"funghi"],[21.,"casa nando"]]],
	"rina":["Rina","Sette anni, parla con il suo albero","mira",Color(.85,.75,.4),Color("6a4428"),.7,[[8.,"altalena"],[12.,"ceppo"],[13.5,"filare due"],[17.,"altalena"],[20.5,"casa olga"]]],
	"sesto":["Sesto","Tagliava, adesso ascolta","smith",Color(.5,.42,.34),Color("d0ccc4"),1.02,[[7.,"catasta"],[11.5,"edicola"],[19.,"panca due"],[22.,"casa cosimo"]]],
	"loris":["Loris","Faceva carbone","smith",Color(.35,.34,.36),Color("1e1a18"),1.04,[[7.,"ceppo due"],[13.,"cavalletto"],[13.5,"altalena"],[16.,"edicola"],[21.5,"casa cosimo"]]],
	"verde":["Verde","È arrivato martedì","mira",Color(.45,.8,.5),Color("3a5a34"),.72,[[8.,"filare due"],[13.,"ceppo due"],[15.,"edicola"],[20.5,"casa olga"]]],
	"viandante":["Un uomo con un alberello in spalla","Cerca un posto che gli piaccia","smith",Color(.55,.6,.5),Color("5a4a3a"),1.,[[0.,"sentiero"]]],
}
const GUARDS := ["ettore","adele"]
const THERE := {"loris":"calm","verde":"+nome_dato","viandante":"@viandante"}
const CALLED := [
	["loris","built day","carbonaia"],
]
const MEET := {"olga":"filare","cosimo":"pentola","ettore":"porta sud","adele":"porta levante","fulvia":"cavalletto","nando":"panca","bice":"funghi","rina":"altalena","sesto":"catasta"}
const SERVICES := {
	"cosimo":[["rest"]],
	"bice":[["tonic",12],["brew"]],
	"olga":[["gift",30,"Olga ti porta in fondo al filare. C’è una buca, fatta da poco, e un alberello avvolto nella iuta.\n\n«Non sei nato qui. Pazienza, non è colpa tua.» Ti mette in mano la vanga, poi qualcosa di più piccolo. «Questo era sotto le radici. Vuol dire che ti aspettava.»"]],
	"viandante":[["alms"]],
}
const HELLO := {
	"olga":["«Qui, quando uno nasce, si pianta. Quando muore, si taglia, e Fulvia sa cosa farne. In mezzo c’è solo da dare acqua.»","«Non appoggiarti a quello. È il Bruno. Soffre il solletico.»"],
	"cosimo":["«Zuppa di corteccia. Prima mastichi, poi ti abitui, poi ne chiedi ancora. In quest’ordine.»","«Oggi c’è il fungo. Bice giura che è quello giusto.»"],
	"ettore":["«L’accetta serve per i vivi. Gli alberi, qui, si salutano.»","«Se senti odore di fumo dolce, non è cucina. Torna indietro.»"],
	"adele":["«Zoppichi un filo dal sinistro. Non te n’eri accorto? Io sì, da mezz’ora.»","«I lupi fanno quattro passi, i ladri due. I morti strascicano. È tutto qui, il mestiere.»"],
	"fulvia":["«Dallo stesso albero viene la culla dei figli e la cassa del padre. Se sbagli le misure, si nota in tutti e due i casi.»","«Tieni ferma l’asse. Ecco. Adesso sai fare metà del mio lavoro.»"],
	"nando":["«Fa freddo o sono io?» Ha tre coperte. È quasi estate. «Sono io.»","«Il fuoco lo vedo. Lo vedo, eh. Però non mi arriva.»"],
	"bice":["«Quello rosso ti ammazza, quello marrone ti sistema, quello viola ti fa parlare con tua suocera. Quale ti incarto?»","«Compra o spostati, che mi fai ombra ai funghi. Anzi resta: l’ombra gli piace.»"],
	"rina":["«Il mio albero è più alto di me. Però io corro.»","«Ha detto che ti conosce. Dice che cammini pesante.»"],
	"sesto":["«Quarant’anni a tagliare. Poi un giorno ho sentito il colpo prima di darlo.» Alza la manica vuota. «Ho cambiato mestiere.»","«Appoggia l’orecchio. Ecco. Quello è un vivo.»"],
	"loris":["«Nove notti a guardare il fumo. Se diventa azzurro è pronto, se diventa nero hai sbagliato, se ti chiama per nome te ne vai.»","«Mi lavo tre volte al giorno. Il nero viene via. L’odore, dice Bice, no.»"],
	"verde":["«Tu sei quello del nome! Grazie. Lo uso tutti i giorni.»","«Olga dice che ho già sette anni. Io me ne ricordo quattro giorni, ma belli.»"],
	"viandante":["«Quando lui smette di pesare, è il posto giusto.» Sposta l’alberello sull’altra spalla. «Pesa ancora.»"],
}
const SHORT := ["rina","verde","viandante"]
const TRADE := {"ranger":"«Tu cammini come si deve. Non hai svegliato nessuno.»","druido":"«Ti hanno salutato, entrando. Gli alberi. A me ci hanno messo sei anni.»","barbaro":"«Con quelle braccia mi spacchi la legna di un mese. Quella morta, però. Chiedi prima.»","forgiatore":"«Il ferro buono qui lo scambiamo con il carbone. Carbone di legna caduta, si capisce.»","branco":"«Le tue bestie possono bere. Il secchio di Rina no, che poi si arrabbia.»","negromante":"«Quelli sotto, qui, tengono su un albero ciascuno. Se ne svegli uno, reggi tu la pianta.»","burattinaio":"«Legno che si muove? Purché non sia di qualcuno.»","architetto":"«Guarda le case. Nessun chiodo. Il legno si tiene, se glielo chiedi.»"}
const ORIGIN := ["«Vieni dalla strada? Qui le strade le fanno le radici.»","«Tu conoscevi la vecchia quercia, vero? Lei non dimentica quelli della tua gente.»","«La tua gente vive sotto le montagne. Le radici ci arrivano. Vi sentono cantare.»","«Annusa, annusa. Lo so che dal naso ne sai più di Adele.»","«Chi è già morto una volta l’albero ce l’ha ancora in piedi? Mi piacerebbe vederlo.»"]
const CAMP := [
	"«A ponente, prima della Vedetta alta, c’è la Carbonaia. Il carbone di pino dura una sera. Quello di un albero con il nome dura quanto doveva durare la persona. I signori lo pagano a peso d’oro.»",
	"«Le cataste non fumano più. Stanotte Nando ha tolto una coperta. Una sola, ma l’ha tolta.»",
	"«Niente fumo a ponente. Si vedono le stelle anche da quella parte, chi se lo ricordava.»",
	"«Alla Carbonaia piantano. Loris ha le mani nere come prima, però adesso è terra.»",
	"«Fumo. Dritto, azzurro. Olga stanotte dorme in mezzo al filare, con la scure.»",
]
const NEWS := [
	["+innesto","«Nando e Bice litigano anche per interposto albero, adesso. Quando lei si arrabbia, a lui viene caldo.»"],
	["+brace","«Nando ha un barattolo con dentro una brace. Ci parla. Dice che gli resta un tizzone buono, e che non ha fretta.»"],
	["+nome_dato","«Un bambino. Così, un martedì. Olga ha contato gli alberi, ha contato i bambini, e per la prima volta il conto torna.»"],
	["+culla_vuota","«Fulvia ha fatto una culla con un legno che non aveva mai visto. È la più bella che abbia fatto. È vuota, e aspetta, e a nessuno mette tristezza.»"],
	["piana.free","«Dalla piana è arrivato un sacco di grano. Intero. Con dentro un biglietto: “Contatelo, ci siamo tutti”.»"],
	["valbruma.free","«A Valbruma respirano di nuovo. Il vento da giù sa di pane, non di bruma.»"],
	["monte.free","«I corvi sono tornati a salire. Li ho visti passare all’alba, in fila, educati.»"],
	["#4","«Corrado ha appeso la balestra e gli è venuta la gobba. Portava lei metà del peso.»"],
]
const BARKS := [
	["rina","@rina",["Bevi piano, albero."]],
	["rina","",["Cento! Vengo a cercarvi!","Dice che domani piove.","Non spingere, sono già alta."]],
	["*","@schianto",["Sotto il tetto, presto!","Senti come scricchiola…"]],
	["guards","again",["Fumo a ponente.","Stanotte si veglia il filare."]],
	["guards","",["Due passi, uno pesante. Un uomo.","Tutto quieto tra i pini.","Chi va là, albero o cristiano?"]],
	["*","night",["Buonanotte. Buonanotte anche a te, pianta.","Copri il fuoco."]],
	["*","built",["Hanno messo le foglie, laggiù!","Quello piccolo si chiama come me."]],
	["*","free",["Niente fumo. Che bella parola, niente.","Stanotte ho avuto caldo!"]],
	["*","",["Hai dato acqua al tuo?","Senti che profumo, è resina.","Ne manca un altro, nel filare."]],
]

const STORIES := {
	"freddo":{"title":"Il freddo di Nando","icon":"snowflake","tint":"6a8ac0","giver":"nando",
		"offer":"Nando batte i denti davanti al fuoco. Ha tre coperte e le labbra blu.\n\n«Il giorno che sono nato hanno piantato un frassino. Tre mesi fa me l’hanno portato via, di notte. La mattina ho messo la mano sul muro al sole e non ho sentito niente.»\n\n«Lo stanno bruciando un pezzo alla volta. Lo so perché ogni tanto, all’improvviso, ho caldo. E poi molto più freddo di prima.»\n\nProva a sorridere. «Non so quanto ne resta. Di lui, dico.»",
		"yes":"Cerco quel che resta","steps":[
			{"help":"Un frassino intero non si porta in tasca: chi l’ha trascinato ha lasciato segni, dal filare verso la strada di ponente.","travel":"Segui le tracce del frassino",
				"seek":[[Vector2(-211.,-28.),"Osserva","Un ceppo tagliato basso, di notte e in fretta • Dal legno esce ancora linfa, tiepida"],[Vector2(-213.,-6.),"Osserva","Un solco nella terra, largo un tronco • Accanto, impronte di stivali pesanti: Gabellieri"],[Vector2(-228.,6.),"Osserva","Schegge di frassino vicino a un bivacco • Qui l’hanno fatto a pezzi e se lo sono divisi"]],
				"won":"Il frassino è passato dal bivacco dei Gabellieri • Quel che avanza è ancora lì"},
			{"help":"Al bivacco si scaldano con l’albero di Nando. Ne hanno ancora un sacco, e non vogliono dividerlo.","travel":"Riprendi il sacco",
				"at":Vector2(-240.,12.),"from":Vector2(-234.,14.),"verb":"Prendi il sacco","call":"«Quello è nostro! Con quello ci si dorme in maniche di camicia!»",
				"fight":[[[Foe.BLADE,Vector2(-2.,0),"Gabelliere accaldato",Beast.TOLL],[Foe.HEAD,Vector2(2.,0),"Chi vende il caldo",Beast.CHIEF]]],"won":"In fondo al sacco c’è un ramo verde, vivo, e una brace che non si spegne"},
			{"help":"Hai un ramo e una brace. Bastano per una cosa sola. Olga saprebbe usare il ramo.","who":"nando",
				"say":"Nando guarda il ramo, guarda la brace, e non tocca nessuno dei due.\n\nOlga si avvicina, zitta. «Il ramo si può innestare» dice. «Ma su un albero che lo voglia. Sul tuo ceppo non attacca più.»\n\nDal banco dei funghi arriva una voce. «Sul mio» dice Bice. «Che sarà mai. Tanto il freddo me lo attacca comunque.»",
				"choices":[{"row":"Innestate il ramo sull’albero di Bice","fx":{"mark":["innesto"],"love":8},"then":"Olga taglia, lega, sputa sul nodo. Bice intanto si lamenta della corda.\n\nLa mattina dopo Nando ha due coperte, e Bice una.\n\n«Ha i piedi gelati» dice lei. «Io, ho i piedi gelati. I suoi.» Ma non chiede di tornare indietro."},
					{"row":"Dagli la brace, che sia solo sua","fx":{"mark":["brace"],"love":4,"tonics":1},"then":"Nando chiude la brace nelle mani. Non lo scotta.\n\n«Quanto dura?» chiede.\n\n«Quanto te» dice Olga.\n\nLui ci pensa. Poi si toglie una coperta, la piega bene, e la dà a Rina. «Allora non c’è da risparmiare.»"}]},
			{"help":"Nando ti aspetta. Senza coperte, per la prima volta.","who":"nando",
				"say":[["+innesto","«Lo sai che lei ha sempre fame a mezzanotte?» Nando ha le guance rosse. «Quarant’anni che siamo vicini di casa. Non lo sapevo.»"],"Nando ha un barattolo di terracotta alla cintura. Dentro, qualcosa respira rosso.\n\n«Stamattina ho sentito il sole» dice. «Me n’ero dimenticato. Pizzica.»"],
				"yes":"Stai al caldo","end":[60,3,8,true]},
		]},
	"carbonaia":{"title":"Nove notti di fumo","icon":"castle","tint":"8a4a2a","giver":"ettore",
		"offer":[["held","Ettore indica una colonna di fumo azzurro, a ponente.\n\n«Elvio Nove Notti. Un albero con il nome lui lo copre di terra, gli dà fuoco dal basso, e lo guarda per nove notti. Ne esce un carbone che scalda una casa per anni. Tanti quanti ne restavano a chi c’era scritto sopra.»\n\n«È nato qui. L’abbiamo mandato via da ragazzo, per una cosa di fuoco. Gli dicemmo che il suo albero era stato tagliato. Qui vuol dire: per noi sei morto.»\n\nSi tocca l’accetta. «Forse non fu una buona idea.»"],"«Il fumo a ponente non c’è più.» Ettore si toglie il cappello, che non fa mai. «Non so se devo ringraziare te. Nel dubbio lo faccio.»"],
		"yes":"Vado alla Carbonaia","steps":[
			{"help":"Dalla salita della Vedetta alta si vede la Carbonaia senza essere visti.","travel":"Osserva la Carbonaia da lontano","skip":"calm",
				"read":[Vector2(-303.,-14.),"Osserva"],"head":"La Carbonaia",
				"say":"Tre cataste coperte di terra, ognuna grande come una casa. Respirano. Il fumo esce azzurro, piano, come fiato d’inverno.\n\nElvio gira tra una e l’altra con una forca da braci. La pianta in terra con tutto il peso: se gli esci di sotto, ci mette un momento a tirarla fuori.\n\nSu un palo ha inchiodato le targhette. Le legge, la sera. Ne cerca una. Non la trova mai.",
				"yes":"Ho visto abbastanza","fx":{"reveal":[Vector2(-282,-27),32.]}},
			{"help":[["+foglia_elvio","Hai la foglia dell’albero di Elvio. Mostragliela dalla strada della Carbonaia, dove può vederti arrivare."],"Tre strade: batti Elvio; soffoca le tre cataste, e metà dei suoi se ne andrà al freddo; oppure cerca il suo albero. Gli dissero che era stato tagliato. Olga non sa mentire: quando glielo chiedi, guarda verso l’edicola."],
				"travel":"Spegni la Carbonaia a modo tuo","skip":"calm",
				"ways":[[Vector2(-160.,-21.),"Guarda la targhetta","-foglia_elvio",{"mark":["foglia_elvio"],"sound":"echo"},"Dietro l’edicola, chiuso da una siepe che qualcuno pota da trent’anni, c’è un acero rosso. La targhetta dice: «Elvio» • Prendi una foglia e portagliela"],
					[Vector2(-294.,-13.),"Alza la foglia","+foglia_elvio",{"free":"foglia","mark":["elvio_via"],"sound":"gush","pitch":1.3},"Elvio la riconosce da lontano. È rossa, e quel rosso nella selva ce l’ha uno solo.\n\n«L’avevano tagliato» dice.\n\n«No.»\n\nResta fermo tanto a lungo che una catasta, dietro di lui, si spegne per conto suo.\n\n«Trent’anni» dice. «Trent’anni che cerco la mia targhetta, sera dopo sera, in mezzo alle loro. Per sapere quanto mi restava.»\n\nStacca le targhette dal palo, a una a una, e te le mette in mano. Poi va a vedere un albero. Non chiede la strada."]],
				"won":"Le cataste sono fredde • Torna da Ettore"},
			{"help":"A ponente non c’è più fumo. Ettore ti aspetta alla porta.","who":"ettore",
				"say":[["+foglia","«È passato di qui» dice Ettore. «Non ha salutato. È stato tutta la notte sotto l’acero.» Si gratta la barba. «Olga lo ha potato per trent’anni di nascosto. Io, a farle la guardia, per trent’anni di nascosto. Nessuno dei due lo sapeva.»"],["+affamati","«Sono passati i suoi, stamattina. Avevano freddo. Cosimo gli ha dato la zuppa.» Ettore alza le spalle. «Chi mangia due volte quella zuppa è pentito davvero.»"],"«Hai fatto da solo quello che noi rimandavamo da trent’anni.» Ettore non sembra contento. Sembra leggero. «L’acero lo tagliamo domani. Fulvia ci farà la cassa. Bella.»"],
				"yes":"E le targhette?","then":"Tornano tutte nel filare, anche quelle di chi l’albero non ce l’ha più. Olga le appende ai rami vicini.\n\nQuando c’è vento suonano. Rina dice che si raccontano le cose.\n\nUn carbonaio giovane, con le mani nere, è rimasto a tenere la scala. Nessuno gli ha detto di andare via. «Loris» si presenta, a un certo punto. Fulvia gli passa un martello.","bye":"Buon lavoro, Loris","end":[80,5,10,true]},
		]},
	"unodipiu":{"title":"Uno di troppo","icon":"tree","tint":"4a9a6a","giver":"olga",
		"offer":"Olga conta gli alberi del filare con un dito, muovendo le labbra. Poi conta le targhette. Poi ti guarda.\n\n«Ce n’è uno in più. Senza nome. Io non l’ho piantato, e qui pianto io.»\n\n«Cresce in fretta. L’altro ieri mi arrivava al ginocchio. E Rina dice che le parla con la sua voce. Con quella di Rina.»\n\nAbbassa la sua, di voce. «Qui, per ogni nato si pianta un albero. Ma se nasce prima l’albero, chi è che deve arrivare?»",
		"yes":"Lo scopro io","steps":[
			{"help":"L’albero senza nome ha radici lunghe. Dove escono dalla terra, la selva è diversa. Cerca a levante dell’edicola e lungo la strada.","travel":"Segui le radici senza nome",
				"seek":[[Vector2(-158.,-14.),"Osserva","La radice esce qui • Sulla corteccia, piccole impronte di mani, dall’interno"],[Vector2(-168.,8.),"Osserva","Un’altra radice, avvolta intorno a una scarpina • È nuova. Non l’ha mai messa nessuno"],[Vector2(-206.,8.),"Osserva","La radice beve da una pozza dove l’acqua riflette un cielo diverso • È il Velo, sottile come buccia"]],
				"won":"Qualcuno, dall’altra parte, sta cercando di nascere • Tre tronchi, sulla strada, suonano vuoti"},
			{"help":"I vecchi, per chiamare uno che si è perso, battevano sui tronchi: prima il più giovane, poi il mezzano, per ultimo il più vecchio. Come si cresce.","travel":"Batti sui tre tronchi",
				"puzzle":[[Vector2(-228.,-5.),"Batti sul tronco vecchio","Un colpo basso • Gli anelli sono tanti che si perde il conto"],[Vector2(-221.,-9.),"Batti sul tronco giovane","Un colpo chiaro • È poco più di un alberello"],[Vector2(-233.,-15.),"Batti sul tronco mezzano","Un colpo rotondo • Ha l’età di un padre"]],"order":[1,2,0],"sound":"slam",
				"hint":"Giovane, mezzano, vecchio.","lost":"Così si invecchia al contrario • Ricomincia","won":"Da sotto, qualcuno risponde tre colpi • E non è solo"},
			{"help":"È la voce di chi non è mai nato, e non vuole che nasca un altro al posto suo. I colpi le passano attraverso: interrompila con 3, o spezzala con due crepe.","travel":"Affronta Chi Non Fu",
				"at":Vector2(-228.,-14.),"from":Vector2(-222.,-6.),"verb":"Rispondi ai colpi","call":"Chi Non Fu • «C’ero prima io. Io non ci sono da molto più tempo.»","pitch":.45,
				"fight":[[[Foe.ECHO,Vector2.ZERO,"Chi Non Fu",Beast.WEEPER,1]]],"won":"La voce si spegne • Al filare, una gemma si è aperta"},
			{"help":"L’albero senza nome aspetta, in fondo al filare.","travel":"Torna all’albero senza nome",
				"read":[Vector2(-208.6,-34.4),"Metti la mano sul tronco"],"reach":4.,"head":"L’albero senza nome",
				"say":"È tiepido. Sotto la corteccia batte qualcosa, svelto, come un cuore di uccello.\n\nHa la voce di Rina perché non ne ha ancora una sua. Dice poche cose. Che fa buio. Che sente correre. Che gli piacerebbe provare la zuppa.\n\nOlga ha portato una targhetta bianca e un chiodo. Fulvia, dietro di lei, ha portato la scure: non per cattiveria. Un legno così lo aspetta da tutta la vita.",
				"choices":[{"row":"Scrivi un nome sulla targhetta","fx":{"mark":["nome_dato"],"love":8,"sound":"bell","pitch":1.5},"then":"Scrivi la prima parola che ti viene guardandolo: «Verde».\n\nOlga pianta il chiodo piano, come si bussa.\n\nIl martedì dopo, all’alba, sotto l’albero c’è un bambino che dorme. Ha una scarpa sola. L’altra ce l’hai tu."},
					{"row":"Lascia fare a Fulvia","fx":{"mark":["culla_vuota"],"love":4,"fame":1},"then":"Un colpo solo, pulito. L’albero non grida. Sospira, come chi posa un peso.\n\nFulvia lavora tre giorni senza parlare. Ne esce una culla. Quando la spingi, dondola da sola per un’ora buona.\n\n«Non è un no» dice. «È un quando.»"}]},
			{"help":"Olga conta di nuovo.","who":"olga",
				"say":[["+nome_dato","«Ventitré alberi, ventitré nomi.» Olga chiude il quaderno. «Ha mangiato tre scodelle di zuppa. Tre. E ha chiesto se domani c’è ancora.»\n\nSi soffia il naso. «Domani c’è ancora. Glielo ho detto io.»"],"«Ventidue alberi, ventidue nomi.» Olga chiude il quaderno, poi lo riapre e lascia una riga bianca, in fondo.\n\n«La culla sta in casa mia. Così, per quando.»"],
				"yes":"Il conto torna","end":[70,5,9,true]},
		]},
	"ritorno_selva":{"title":"Fumo azzurro","icon":"castle","tint":"a03a2a","giver":"","forced":true,
		"steps":[{"help":"Alla Carbonaia fumano di nuovo le cataste. Fermali prima della nona notte.","travel":"Riprendi la Carbonaia","ways":[],"won":""}]},
}
