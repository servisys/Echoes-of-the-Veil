extends RefCounted

# What the people of living Valbruma say in passing. The words of the stories
# are in valbruma_storie.gd, beside what they do.
const FEAR := ["Dentro, dentro!","Chiudi la porta!","Aiuto!","Alle case!"]
const HELLO := {
	"rosalba":["«Al Quarto Rintocco si dorme bene. Il quarto rintocco non arriva mai, è per quello.»","«Il pane è di ieri. La minestra è di oggi. Sulle notizie non garantisco.»"],
	"duilio":["«Conto tutto due volte. Una volta per il villaggio, una per me.»","«Se cerchi qualcosa, c’è. Se ne cerchi due, vediamo.»"],
	"nives":["«Tre guardie per novanta anime. Facciamo i turni anche per avere paura.»","«Se senti il corno, stai lontano dal cancello. O vicinissimo, se sai usare quella.»"],
	"tullio":["«Da qui a lì, e poi da lì a qui. Lo chiamano servizio.»","«Di notte il bosco cammina. Io guardo da un’altra parte.»"],
	"dina":["«Tullio guarda le ombre. Io guardo le mani.»","«I lupi non passano la soglia, se c’è una lancia. Di solito.»"],
	"fosco":["«Il ferro è onesto. Se lo tratti male te lo dice subito.»","«Appoggialo lì. Quello che è rotto, intendo.»"],
	"oria":["«Ho piantato novantun alberi. Uno per ogni nato. Li chiamo ancora tutti per nome.»","«Siediti. Quelli che vanno di fretta non mi ascoltano, e poi tornano.»"],
	"sabina":["«Tutto quello che vedi è in vendita. Quello che non vedi, dipende.»","«La strada delle vigne è lunga. La fanno sembrare più lunga i Gabellieri.»"],
	"lapo":["«Non taglio gli alberi con un nome. Gli altri sì. Chiedo scusa anche a loro.»","«Se senti fischiare nel bosco, è un merlo. Se senti fischiare il tuo nome, torna indietro.»"],
	"ines":["«Il blu non viene mai due volte uguale. Meno male.»","«Mia nonna aveva una dote. È sparita nel bosco, dicono. Io dico che l’ha nascosta lei.»"],
	"tino":["«Io non ho paura dei lupi. Ho paura della maestra.»","«Lo sai che c’è una botola? No? Allora non te l’ho detto.»"],
	"ennio":["«Se qualcuno chiede, tu non hai visto nessuno.»"],
	"pellegrino":["«Cammino verso sud perché a nord ci sono già stato.»"]
}
# How somebody greets, by what they know of the hero.
const RANKS := {
	"Forestiero":"Ti guarda un momento di troppo, come si guarda chi viene da fuori.",
	"Conosciuto":"Ti fa un cenno con la testa. Qui vuol dire molto.",
	"Di casa":"Ti sorride prima ancora che tu arrivi.",
	"Uno di noi":"Ti chiama per nome, a voce alta, perché lo sentano anche gli altri."
}
const ORIGIN := ["","«Un elfo del crepuscolo. Mia nonna lasciava il latte sul davanzale, per quelli come te.»","«Un nano! Allora il gradino della cantina lo aggiusti tu.»","«Ferino, eh? I cani non abbaiano. Buon segno.»","«Morvano. Hai gli occhi di chi ha già visto la nostra nebbia altrove.»","«Un orco che bussa. Mio nonno non mi avrebbe creduto.»","«Goblin. Le tasche restano dove le vedo, d’accordo?»","«Uno dei poggi! Allora stasera qualcuno cucina come si deve.»","«Gorgiera fatta a mano, vedo. Se cerchi lavoro, la nostra fucina ha più ferro che braccia.»","«Mezzelfo. Allora capirai metà delle canzoni, e l’altra metà la sai già.»","«Mia sorella ha sposato un mezzorco. Il tetto più dritto del paese.»","«Attento alla trave. Ecco. L’hai presa.»"]
const TRADE := {"negromante":"«Tieni i tuoi morti fuori dalla porta, per piacere. O almeno falli pulire i piedi.»","paladino":"«Un voto si vede da come uno sta in piedi. Tu stai in piedi bene.»","ladro":"«Ho contato i cucchiai. Così, per abitudine.»","chierico":"«Una preghiera non guasta. Due, se piove.»","druido":"«Il bosco ti conosce. Si è zittito quando sei arrivato.»","emomante":"«Non chiedo di chi sia, quel sangue.»","bardo":"«Se canti, si cena gratis. Se canti male, si cena in silenzio.»","guerriero":"«Con una spada così, la gente dorme meglio. O peggio.»","mago":"«Non accendere niente, qui è tutto di legno.»","warlock":"«Con chi hai fatto il patto non lo voglio sapere.»"}
const SWORN := ["","«Porti il segno dei Custodi. La campana, qui, non la suona più nessuno.»","«Odori di cera. Non è un’offesa.»","«Riva Nera… da quelle parti pagano il traghetto coi ricordi, vero?»"]
const CAMP := [
	"«I Gabellieri tengono la Dogana, sulla collina a est. Chiedono un pedaggio anche a chi non passa.»",
	"«Hai visto il fumo? Alla Dogana non hanno più da mangiare. Metà se n’è andata di notte.»",
	"«La collina è vuota. È strano guardare a est e non contare i fuochi.»",
	"«Alla Dogana si pianta e si inchioda. Lapo dice che il tetto terrà. Lapo lo dice sempre.»",
	"«Sono tornati. La Dogana era quasi finita, e sono tornati.»"]

static func line(folk,g,id: String) -> String:
	var v = folk.viva
	var parts := []
	var n: int = v.clock.days+int(v.clock.hour/4.)
	var hello: Array = HELLO[id]
	if id!="pellegrino":
		parts.append(RANKS[v.standing()])
	parts.append(hello[n%hello.size()])
	# One thing they noticed about the hero, one about the world.
	var about := []
	if TRADE.has(g.path.vocation):
		about.append(TRADE[g.path.vocation])
	if ORIGIN[g.path.origin]:
		about.append(ORIGIN[g.path.origin])
	if SWORN[clampi(g.sides.sworn,0,3)]:
		about.append(SWORN[clampi(g.sides.sworn,0,3)])
	if about and id in ["rosalba","sabina","oria","fosco","duilio","ines"]:
		parts.append(about[(n+id.length())%about.size()])
	var world := [CAMP[v.camp]]
	if v.has("capre_prese"):
		world.append("«I lupi si sono presi una capra. La prossima volta non sarà una capra.»")
	if v.has("tino_salvato") and id in ["ines","oria","rosalba"]:
		world.append("«Tino racconta a tutti che ti ha salvato lui.»")
	if v.has("ennio_consegnato"):
		world.append("«Quella gogna dietro il posto di guardia… Era meglio la campanella.»")
	if v.has("ennio_nascosto") and v.tales.at("notte")>=v.tales.DONE:
		world.append("«Ennio lavora per tre. Qualcuno dice che mangia per quattro.»")
	if v.has("voce_nome"):
		world.append("«Stanotte la campana ha suonato quattro colpi. Ho pianto, e non so perché.»")
	if v.has("dente_rosso"):
		world.append("«Hai ucciso Dente Rosso. Mio padre diceva che non si poteva.»")
	for one in preload("res://valbruma_altre.gd").NEWS:
		if v.holds(one[0]):
			world.append(one[1])
	if id not in ["tino","pellegrino","ennio"]:
		parts.append(world[(n+id.length()*3)%world.size()])
	return "\n\n".join(parts)

static func barks(folk,g,id: String) -> Array:
	var v = folk.viva
	if id=="tino":
		return ["Preso! Tocca a te!","Uno, due, tre, stella!","La maestra dorme."] if v.event!="tino" else ["Non piango, ho il raffreddore."]
	if id in folk.GUARDS:
		return ["Tutto tranquillo.","Chi va là? Ah, tu.","Occhi aperti."] if v.camp!=v.THREATENED else ["Stanotte doppio turno.","Guarda a est."]
	if v.clock.night()>.6:
		return ["Che buio.","È tardi.","Senti? No, niente."]
	if v.event=="nebbia":
		return ["Questa nebbia…"]
	match v.camp:
		v.FREED:
			return ["La collina è libera!","Hai visto? Nessun fuoco a est.","Si brinda, stasera."]
		v.REBUILT:
			return ["Servono altri chiodi.","Lapo è già alla Dogana.","Il pane torna a costare poco."]
		v.THREATENED:
			return ["Sono tornati…","Non andare a est.","E adesso?"]
		v.WEAK:
			return ["Hai visto il fumo?","Dicono che scappano di notte."]
	return ["Un altro pedaggio…","Buona giornata.","Che umidità.","Hai sentito la campanella?"]
