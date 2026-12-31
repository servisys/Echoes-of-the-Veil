extends RefCounted

# More stories for Facciavista (how one is written: contrada_storie.gd).
const Foe = preload("res://valbruma_foe.gd")
const Beast = preload("res://branco.gd")
const NEWS := [
	["+smorfia_vera","«Beniamino ha riso. Non per lezione: gli è scappato. È andato a scriverlo sul registro e poi ha cancellato tutto il registro.»"],
	["+smorfia_scuola","«A teatro c’è il corso serale di pianto. Tre lezioni. Alla seconda di solito viene da ridere, e si passa di livello.»"],
	["+egone_volti","«Egone mi ha detto: buongiorno, Ilda. A me! Senza cappello! Ho offerto da bere a tutta la piazza.»"],
	["+egone_cappelli","«Egone ha il quaderno dei cappelli: accanto a ogni cappello c’è un nome, e accanto al nome una cosa bella di quella persona.»"],
]
const TALES := {
	"smorfia":{"title":"Lezione due: il pianto","icon":"drama-masks","tint":"d0a0b8","giver":"beniamino",
		"offer":"«Lezione due» dice Beniamino. «Il pianto. Si parte dal mento.» Il mento parte. Poi si ferma. «Ecco. Qui mi blocco.»\n\nSi siede sul bordo del palco.\n\n«Insegno le facce a chi non le usava da diciott’anni. Il sorriso, la sorpresa, il “ma guarda chi si vede”. Le so tutte. Le so FARE. Ma l’altro giorno Pippa mi ha chiesto: e la tua qual è?»\n\nSi tocca le guance.\n\n«La mia me la sono scordata. L’ho lasciata in camerino la sera dell’ultima recita. Il camerino c’è ancora. Ci ho sentito dei passi, dentro. Leggeri. I miei.»",
		"yes":"Andiamo in camerino","steps":[
			{"help":"La faccia di Beniamino gira intorno al teatro da sola. È un’attrice: lascia tracce teatrali.","travel":"Cerca intorno al teatro",
				"seek":[[Vector2(66.,-20.),"Osserva","Un fiore di carta, lanciato • E raccolto, e rilanciato. Si applaude da sola"],[Vector2(62.,-31.),"Osserva","Un copione. Tutte le battute sono cancellate tranne una: «Resti ancora un poco»"],[Vector2(72.,-38.),"Osserva","Uno specchio appannato, con un sorriso disegnato col dito • Storto. Vero"]],
				"won":"Dietro il palco qualcuno trattiene una risata • Male"},
			{"help":"Il pubblico in sala non si è mai alzato: aspetta la fine da diciott’anni, e chi interrompe lo fischia. Affrontalo davanti al palco.","travel":"Raggiungi la platea",
				"at":Vector2(66.,-34.),"from":Vector2(72.,-39.),"verb":"«Signore e signori, è finita»","call":"«NO! IL TERZO ATTO! IL TERZO ATTO!»","pitch":.7,
				"fight":[[[Foe.BLADE,Vector2(-2.,0),"Il pubblico in sala",Beast.TURNED],[Foe.BLADE,Vector2(2.,0),"Il pubblico in sala",Beast.TURNED]],[[Foe.HEAD,Vector2.ZERO,"Il Critico",Beast.CHIEF],[Foe.SINGER,Vector2(2.4,0),"Chi suggerisce",Beast.WEEPER]]],"again":"Il Critico prende appunti • «Movimento scenico: discreto»","won":"Qualcuno, in fondo, batte le mani. Poi tutti • Si alzano, cercano il cappotto, vanno a casa"},
			{"help":"Beniamino è sul palco. Dietro di lui, nell’ombra della quinta, c’è una faccia che lo guarda e non osa entrare.","who":"beniamino",
				"say":"«È qui» dici.\n\nBeniamino non si volta. Fa un sorriso perfetto, lezione uno. Se lo toglie.\n\n«Quella sera è morto mio padre» dice. «Il messaggio è arrivato fra il secondo e il terzo atto. E io sono rientrato in scena a far ridere. Ho lasciato la faccia in camerino perché non sapevo quale metterle.»\n\nDalla quinta, un singhiozzo. O una risata. Si somigliano moltissimo.",
				"choices":[{"row":"«Rimettila. Decide lei»","fx":{"mark":["smorfia_vera"],"love":9},"end":[80,5,2,true],"then":"La faccia esce dalla quinta e gli va al suo posto, come un gatto sulla sedia.\n\nIl mento parte. Stavolta non si ferma.\n\nPiange seduto sul palco, malissimo, senza tecnica, col naso. Poi si vede nello specchio in fondo alla sala. «Che orrore» dice. E gli scappa da ridere, e non smette più."},
					{"row":"«Fanne una lezione. Serve a molti»","fx":{"mark":["smorfia_scuola"],"love":7,"fame":1},"end":[80,5,2,false],"then":"La sera dopo ci sono undici sedie, e undici persone, e undici fazzoletti.\n\n«Lezione due» dice Beniamino. Ha la sua faccia. Gli sta un po’ larga. «Il pianto. Non si parte dal mento, ho sbagliato. Si parte da: quella sera…»\n\nSi ferma. Respira.\n\n«Quella sera» dice, e va avanti."}]},
		]},
	"cappelli_egone":{"title":"Ah. Sei tu","icon":"eye","tint":"a8b8d0","giver":"egone","if":"calm",
		"offer":"Egone ti guarda dal mento in su. «Ah. Sei tu» dice al tuo cappello, se ce l’hai, o a dove dovrebbe stare.\n\n«Diciott’anni di guardia, con tutti uguali. Maschera bianca, maschera bianca. Ho imparato i cappelli. Il feltro è il fornaio, la cuffia è Ilda.» Abbassa la voce. «Adesso hanno le facce. E io non le vedo. Cioè: vedo naso, occhi, bocca. Ma non mi si attaccano insieme.»\n\nSi guarda le scarpe.\n\n«Ieri è passata mia figlia. A capo scoperto. Le ho chiesto i documenti.»",
		"yes":"Ti aiuto a vederle","steps":[
			{"help":"Clotilde vende specchi, anche gentili. Forse ne ha uno per chi non vede le facce.","who":"clotilde",
				"say":"«Non è la vista» dice Clotilde. «Ne ho avuti altri. È che a guardare una faccia bisogna lasciarsi guardare. E lui per diciott’anni è stato fermo a un cancello a farsi guardare da nessuno.»\n\nFruga sotto il banco.\n\n«Uno specchio non serve. Serve qualcuno che lo riconosca LUI. La figlia dipinge le insegne, sulla via degli stampi. Si chiama Bruna.» Ti sistema il colletto. «Ha lasciato tre insegne non finite. Tutte con una faccia vuota. Vai a vedere di chi.»",
				"yes":"Vado a vedere"},
			{"help":"Tre insegne dipinte da Bruna, sulla via degli stampi e davanti al teatro.","travel":"Cerca le insegne di Bruna",
				"seek":[[Vector2(83.6,-6.),"Osserva","Una guardia, di spalle, davanti a un cancello • Piccola piccola, e sotto: «Papà lavora»"],[Vector2(84.,-18.),"Osserva","La stessa guardia, di fronte • Al posto della faccia c’è scritto a matita: «chiedere»"],[Vector2(83.6,-27.),"Osserva","La guardia tiene per mano una bambina • Hanno lo stesso cappello"]],
				"won":"Nell’ultima il colore è fresco • Bruna era qui poco fa, e non era sola"},
			{"help":"Le facce di cera ne vogliono una che piaccia a qualcuno, e hanno trovato la figlia di Egone. Tienile lontane da lei.","travel":"Difendi Bruna fra gli stampi",
				"stand":[Vector2(83.6,-30.),"Mettiti davanti a Bruna"],"radius":5.,"far":24.,"time":34.,"every":12.,"from":Vector2(84.,-20.),
				"waves":[[[Foe.BLADE,Vector2(-1.6,0),"Faccia di cera",Beast.WAX],[Foe.BLADE,Vector2(1.6,0),"Faccia di cera",Beast.WAX]],[[Foe.HEAD,Vector2.ZERO,"Il Ritrattista di Cera",Beast.WAX],[Foe.PREY,Vector2(2.,0),"Tarma",Beast.STRIGE]]],
				"call":"«Che bella faccia. È usata?»","run":"Resta fra le facce di cera e Bruna","lost":"L’hanno spinta contro il muro • Lei li tiene a bada col pennello. Riprova","won":"La cera si scioglie sulle pietre • Bruna ci intinge il pennello: «Bel tono di rosa» dice"},
			{"help":"Bruna viene con te fino a poca distanza da Egone. A capo scoperto. Non vuole avvicinarsi da sola.","who":"egone",
				"say":"«Documenti» comincia Egone. Poi si ferma.\n\nGuarda. Si vede la fatica: gli occhi, il naso, la bocca, e ricomincia, gli occhi, il naso.\n\n«Ha una macchia di giallo sul mento» dice piano. «Anche la mia piccola. Sempre. Si appoggiava al pennello.» Un passo. «E alza un sopracciglio quando non ci crede. Quello lì. L’ha appena alzato.»\n\nBruna non respira.\n\nEgone ti guarda, disperato: gli manca così poco.",
				"choices":[{"row":"«Non guardarla. Lascia che ti guardi lei»","fx":{"mark":["egone_volti"],"love":9},"end":[95,6,2,true],"then":"Egone si toglie il cappello. Non se l’è mai tolto, in servizio. Chiude gli occhi, e sta lì, con la faccia scoperta, a farsi guardare.\n\nÈ un tempo lungo.\n\n«Ciao, papà» dice Bruna.\n\nLui apre gli occhi. E di colpo naso, occhi e bocca corrono ognuno al suo posto, come bambini quando suona la campanella.\n\n«Ah» dice Egone. «Sei tu.»"},
					{"row":"«Comincia dal giallo. Il resto verrà»","fx":{"mark":["egone_cappelli"],"love":8},"end":[95,5,2,false],"then":"Bruna gli regala un quaderno. Sulla prima pagina disegna una macchia gialla, e sotto scrive: Bruna.\n\n«Ilda?» chiede.\n\n«Ride prima della battuta» dice Egone.\n\n«Zaccaria?»\n\n«Annusa le cose. Anche le persone.»\n\nVanno avanti fino a sera, una pagina a testa. Le facce, dice Egone, arriveranno. Intanto sa chi sono tutti."}]},
		]},
}
