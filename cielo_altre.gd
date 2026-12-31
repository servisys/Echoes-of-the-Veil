extends RefCounted

# More stories for Soprabruma (how one is written: contrada_storie.gd).
const Foe = preload("res://valbruma_foe.gd")
const Beast = preload("res://branco.gd")
const NEWS := [
	["+temporale_sciolto","«Il golfino di Zenobia si è sfilato tutto e ha piovuto a valle. Lei dice: capo riuscito.»"],
	["+temporale_messo","«Eusebio porta un golfino di temporale. Tuona quando ha paura, così almeno si spaventa anche il vuoto.»"],
	["+cappello_preso","«Armida è arrivata a diciotto cappelli! DICIOTTO! Il diciottesimo ha messo su famiglia.»"],
	["+cappello_volo","«Al tramonto i cappelli partono insieme, fanno un giro largo e tornano. Armida li conta due volte. Ci sono sempre tutti.»"],
]
const TALES := {
	"temporale":{"title":"Un diritto, un rovescio, un temporale","icon":"creation","tint":"b0b8e0","giver":"zenobia",
		"offer":"Zenobia tira il filo e il filo non viene. Tira ancora. Da sotto il parapetto arriva un brontolio.\n\n«Ho agganciato un temporale» dice, senza smettere. «Capita. Uno prende una nuvola che sembra buona, morbida, e dentro c’è il carattere.»\n\nTi mostra il golfino: è bellissimo, grigio perla, e ogni tanto lampeggia.\n\n«Era per Eusebio. Ha freddo e ha paura. Adesso, se glielo do così, ha freddo, ha paura e prende la scossa.» Sospira. «Bisogna andare in fondo al filo e fare due chiacchiere con chi tira.»",
		"yes":"Seguo il filo","steps":[
			{"help":"Il filo del golfino corre lungo la via di mezzogiorno. Seguilo e guarda dove si è impigliato.","travel":"Segui il filo di nuvola",
				"seek":[[Vector2(47.,20.),"Tocca il filo","Ti si rizzano i capelli • Tutti. Anche quelli di Fulvio, lontano"],[Vector2(36.,30.6),"Tocca il filo","Un nodo fatto da qualcuno che non sa fare i nodi • Ma ci ha messo impegno"],[Vector2(18.,44.),"Tocca il filo","Il filo è bagnato • Il temporale, qui, ha pianto"]],
				"won":"Non tira per dispetto • Si tiene. Ha paura di essere finito in un golfino e di non poter più tuonare"},
			{"help":"Il temporale è salito alla terrazza e fa la voce grossa. Non ha un corpo fermo: interrompilo con 3 quando prende fiato, o spezzalo con due crepe.","travel":"Raggiungi la terrazza di mezzogiorno",
				"at":Vector2(14.,46.),"from":Vector2(8.,46.),"verb":"Tira il filo due volte","call":"«IO SONO LA TEMPESTA!» • Poi, più piano: «Quella piccola»","pitch":.6,
				"fight":[[[Foe.PREY,Vector2(-1.6,0),"Cornacchia di corte",Beast.STRIGE],[Foe.PREY,Vector2(1.6,0),"Cornacchia di corte",Beast.STRIGE]],[[Foe.ECHO,Vector2.ZERO,"Il Temporale Agganciato",-1,1]]],"again":"Un tuono, da vicino • Ha provato anche a fare la grandine. Un chicco","won":"Il temporale si sgonfia e ti si siede su una spalla • È tiepido"},
			{"help":"Riportalo a Zenobia. Lungo la strada brontola piano, come uno che racconta.","who":"zenobia",
				"say":"«Allora sei tu» dice Zenobia al temporale. Lo guarda da sopra gli occhiali. «Sei una bella lana, lo sai? Un po’ nervosa.»\n\nIl temporale fa un lampo piccolo. Lusingato.\n\n«Io non lavoro chi non vuole» dice lei. «Se vuoi il tuo filo, te lo sfilo, e vai a piovere dove ti pare.» Posa i ferri. «Se no c’è un ragazzo alla porta nord che ha paura di tutto quello che ha sotto i piedi. E tu fai paura. Potreste mettervi d’accordo.»",
				"choices":[{"row":"«Sfilalo. A valle serve acqua»","fx":{"mark":["temporale_sciolto"],"love":7,"fame":1},"end":[80,5,2,false],"then":"Zenobia trova il capo e tira.\n\nIl golfino si disfa in tre minuti, maglia dopo maglia, e a ogni maglia piove un poco, giù, lontanissimo. Si sente un contadino che ride.\n\nL’ultimo pezzo è un tuono intero, rotondo, fatto come si deve.\n\n«Ecco» dice Zenobia. «Quello aveva bisogno di spazio.»"},
					{"row":"«Un golfino con il carattere»","fx":{"mark":["temporale_messo"],"love":9},"end":[80,5,2,true],"then":"Eusebio lo infila a occhi chiusi. Gli sta a pennello.\n\nGuarda giù, per sbaglio. Vede il cielo. Si irrigidisce.\n\nIl golfino tuona.\n\nIl vuoto, sotto, fa un passo indietro. O almeno sembra. Eusebio alza la testa, piano. «L’ha sentito anche lui» dice. «Il vuoto. Si è spaventato LUI.»"}]},
		]},
	"cappelli":{"title":"Diciassette cappelli","icon":"feather","tint":"e0c090","giver":"armida","if":"calm",
		"offer":"«Quindici» dice Armida, col naso per aria. «Stamattina diciassette.»\n\nTi spiega. Quando la gente saliva in fila per l’udienza, il vento prendeva i cappelli. Lei li conta da allora: passano ogni giorno, sempre gli stessi, in giro largo intorno alle torri.\n\n«Adesso che l’Anticamera è chiusa, chi aspettava è sceso. E i cappelli non trovano più le teste. Ne cade uno, ogni tanto. Così, di colpo. Come se si ricordasse di pesare.» Abbassa la voce. «Uno è di mia madre. Paglia, nastro verde. Oggi volava basso.»",
		"yes":"Lo prendo al volo","steps":[
			{"help":"Due cappelli mancano all’appello. Cerca dove sono caduti, sulla via del belvedere.","travel":"Cerca i cappelli caduti",
				"seek":[[Vector2(55.6,-22.),"Raccogli","Una bombetta • Dentro, un biglietto: «Numero 88. Torno subito»"],[Vector2(56.,-30.),"Raccogli","Un cappello da cuoco, con un uovo dentro • L’uovo è di cornacchia, e ha un’aria provvisoria"],[Vector2(54.,-39.),"Osserva","Nastro verde, impigliato a un chiodo • Manca il cappello"]],
				"won":"Eccolo: paglia, senza nastro, gira basso sul belvedere • Ha perso la strada"},
			{"help":"Il cappello di paglia scende dal belvedere verso il paese a mezz’aria. Corri con lui, prima che trovi un buco fra le nuvole. A piedi.","travel":"Raggiungi il cappello di paglia",
				"race":[Vector2(52.,-43.),"Corri sotto il cappello"],"gates":[Vector2(55.,-36.),Vector2(56.,-27.),Vector2(55.6,-18.),Vector2(51.,-9.)],"time":15.,"tint":"f0d890",
				"call":"Il cappello si inclina, come chi saluta, e prende il vento","run":"Corri sotto il cappello","lost":"Il cappello è risalito • Gira intorno al belvedere e ti aspetta. Con calma, lui","won":"Il cappello ti si posa in testa, da solo • Sa di fieno, e di qualcuno che canta stendendo i panni"},
			{"help":"Le cornacchie di corte ci avevano messo gli occhi sopra: è un ottimo nido. Difendi il cappello vicino al ponte.","travel":"Difendi il cappello",
				"at":Vector2(32.,.6),"from":Vector2(24.,.4),"verb":"Tieniti il cappello","call":"Cra. • Hanno già il cappello da cuoco e la bombetta. Vogliono il servizio completo","pitch":.9,
				"fight":[[[Foe.PREY,Vector2(-1.6,0),"Cornacchia di corte",Beast.STRIGE],[Foe.PREY,Vector2(1.6,0),"Cornacchia di corte",Beast.STRIGE]],[[Foe.HEAD,Vector2.ZERO,"Il Valletto dei Cappelli",Beast.CHIEF],[Foe.PREY,Vector2(2.,0),"Cornacchia di corte",Beast.STRIGE]]],"again":"Una ti porta via un guanto • Poi lo riporta: non è la sua misura","won":"Le cornacchie se ne vanno a piedi, per dignità"},
			{"help":"Armida è alla porta del ponte. Sta contando, ma non guarda in alto: guarda te.","who":"armida",
				"say":"«Sedici» dice Armida, e le manca la voce per il resto.\n\nPrende il cappello. Rimette il nastro. Le mani lo sanno fare da sole.\n\n«Lei era in fila per me» dice. «Per farmi avere un posto da guardia. Il vento gliel’ha portato via davanti alla porta, e lei è corsa dietro, e io ero piccola e contavo i cappelli per non pensare.» Se lo prova. Le sta grande, di pochissimo.\n\nIn alto gli altri quindici girano piano. Aspettano.",
				"choices":[{"row":"«Tienilo. Conta anche la tua testa»","fx":{"mark":["cappello_preso"],"love":9},"end":[90,6,2,true],"then":"Armida se lo cala sugli occhi, poi lo rialza.\n\n«Sedici, con questo» dice. «E la bombetta diciassette. E…» Si tocca la testa nuda di sotto. «E io. Quanto fa?»\n\nFa diciotto, se si conta così.\n\nQuel giorno alla porta del ponte c’è una guardia col cappello di paglia, e chi passa, senza sapere perché, si toglie il suo."},
					{"row":"«Lancialo. Fallo guidare agli altri»","fx":{"mark":["cappello_volo"],"love":8,"fame":1},"end":[90,5,2,false],"then":"Armida lo tiene per la tesa. Prende la mira. Lo lancia come si lancia un sasso sull’acqua.\n\nIl nastro verde si apre. Gli altri quindici lo vedono, si inclinano tutti insieme, e gli vanno dietro.\n\nFanno un giro largo sopra la torre del re, la prima, la seconda. Nessuno cade.\n\n«Diciassette» conta Armida. «E uno davanti.»"}]},
		]},
}
