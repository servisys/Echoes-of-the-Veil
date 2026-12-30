extends RefCounted

# The mounts one can buy: one animal for each origin, in the order of path.gd,
# and four coats for each. They all run alike: a coat is only a coat.
# From this level a hero may ride at all, with the animal of their own origin,
# and from this one with any animal. The two numbers live only here.
# A mount is one number: the animal by four, plus the coat.
const FIRST := 10
const ANY := 20
const KINDS := ["Cavallo","Cervo","Ariete","Felino","Destriero d’ossa","Cinghiale","Lupo","Pony","Orso","Alce","Bisonte","Rinoceronte"]
const ORIGINS := ["degli Umani","degli Elfi","dei Nani","dei Ferini","dei Morvani","degli Orchi","dei Goblin","dei Poggiani","degli Orchi ferrigni","dei Mezzelfi","dei Mezzorchi","dei Troll"]
# The level at which somebody of one origin may buy an animal.
static func needed(kind: int,origin: int) -> int:
	return FIRST if kind==own(origin) else ANY

# An origin without an animal of its own yet rides the horse.
static func own(origin: int) -> int:
	return origin if origin<KINDS.size() else 0

const COUNT := 48
const PRICE := [90,140,200,280]
# Coats: body, mane and horns from dark to light, saddle cloth, eyes, glow.
# Patterns: 1 stripes, 2 rosettes, 3 dapples.
# Who made the models that art/ready.py starts from: the licence CC BY 4.0
# wants them named where the player can read it. Links in assets/ASSETS.md.
const MAKERS := ["“Armored Horse” di naminoff","“deer_full body” di zcxsad1","","“jaguar” di Ear.Rodriguez","“Horse Skeleton” di Diego Luján García","","","","","","",""]
const COATS := [
	[{"id":"baio","name":"Baio della valle","line":"Mantello castano e criniera nera. Conosce ogni strada di Mira.","cast":"94886e","sock":"120d0b","cloth":"6a1c20"},
	{"id":"morello","name":"Morello","line":"Nero come la notte oltre il ponte.","body":["060608","1c1b20","3a383c"],"hair":["020203","0a0a0d","1c1c22"],"cloth":"25304c"},
	{"id":"pomellato","name":"Grigio pomellato","line":"Argento e nuvole. Si vede anche nella nebbia.","body":["1c1e22","5c6068","a9abae"],"hair":["3a3c42","9b9da2","dcdad4"],"cloth":"2f4a3a","pattern":3,"mark":"a4a8ad"},
	{"id":"dorato","name":"Palomino dorato","line":"Oro il pelo, avorio la criniera. Un cavallo da corte, con la sua barda d’acciaio.","armour":true,"body":["4a3018","9a7040","dcc79c"],"hair":["8a7650","dccba0","fbf2dc"],"cloth":"5a2440"}],
	[{"id":"bosco","name":"Cervo di bosco","line":"Rosso d’autunno. Cammina senza spezzare un ramo.","hair":["20130c","6a4426","a98a62"],"cloth":"2c4030"},
	{"id":"bianco","name":"Cervo bianco","line":"Chi lo vede esprime un desiderio. Tu lo cavalchi.","body":["6d6a68","cfcac0","fbf8f0"],"hair":["8a8680","ddd8cc","ffffff"],"horns":["6a5a40","c2a868","f4e2b0"],"cloth":"33507a","eyes":"8fd8ff"},
	{"id":"ombra","name":"Cervo d’ombra","line":"Il manto del crepuscolo, i palchi d’argento.","body":["07080d","222838","7f8aa6"],"hair":["0a0c14","2a3248","6a7694"],"horns":["3a4252","8e9ab0","dfe8f4"],"cloth":"46305e","eyes":"b79bff"},
	{"id":"maculato","name":"Cervo maculato","line":"Le macchie dei cerbiatti, rimaste per sempre.","body":["2a1509","94552a","ead2a8"],"hair":["2c180c","8a552e","d8b78a"],"cloth":"6a5a24","pattern":3,"mark":"f0dcb8"}],
	[{"id":"grigio","name":"Ariete di miniera","line":"Lana grigia di polvere, corna che sfondano le porte.","hair":["17130f","5a5248","a39a8a"],"cloth":"3a3f52"},
	{"id":"nero","name":"Ariete di carbone","line":"Nato vicino alle forge. Non teme le scintille.","body":["050505","1d1b1c","4a4646"],"hair":["050505","18161a","3a3638"],"horns":["2a1a10","74502e","c49a5c"],"cloth":"6a2418","eyes":"ff9a3c"},
	{"id":"neve","name":"Ariete delle nevi","line":"Lana bianca di Monte Corvo e muso di pece.","body":["26262b","9c9c9b","e6e5e1"],"hair":["55565a","c9c9c8","ffffff"],"horns":["33383f","7f8a94","d2dce4"],"cloth":"244a6a"},
	{"id":"rame","name":"Ariete ramato","line":"Il più testardo. I Nani dicono che sia un complimento.","body":["1c0e08","6e3c24","b07a50"],"hair":["200f08","643620","a56c44"],"horns":["1a1614","4e463e","a2947e"],"cloth":"2c4a34"}],
	[{"id":"leopardo","name":"Leopardo","line":"Rosette d’inchiostro su pelo d’ambra.","hair":["3a2412","c49458","fbf2de"],"cloth":"5a3018","eyes":"d8c04a"},
	{"id":"tigre","name":"Tigre","line":"Quando corre, i Ferini smettono di parlare.","body":["3a1a08","b8662a","f6ead4"],"hair":["3a1c0a","e0a868","ffffff"],"cloth":"2a3a34","pattern":1,"mark":"0e0705","eyes":"e8b030"},
	{"id":"pantera","name":"Pantera nera","line":"Restano solo gli occhi, e poi nemmeno quelli.","body":["020203","111116","2c2c36"],"hair":["040406","18181f","3c3c48"],"cloth":"4a1a2a","eyes":"8fe04a"},
	{"id":"nevi","name":"Leopardo delle nevi","line":"Viene dalle Nevi Mute e non ha mai fretta.","body":["1c1e22","a9aaac","ffffff"],"hair":["5a5c60","c8c8c8","ffffff"],"cloth":"2a4a64","eyes":"8fd0e8"}],
	[{"id":"pallido","name":"Destriero pallido","line":"Ossa chiare e fuoco azzurro. Non beve, non dorme.","body":["100d0b","6f6350","a89a80"],"cloth":"1f1a26","glow":"58c8ff"},
	{"id":"brace","name":"Destriero di brace","line":"È uscito da un rogo e se l’è portato dietro.","body":["060404","2e2422","7a665c"],"cloth":"3a120c","glow":"ff6a1c"},
	{"id":"cripta","name":"Destriero della cripta","line":"Muschio tra le costole e un lume verde nel petto.","body":["0c100a","6d7354","b8bc94"],"cloth":"22301e","glow":"7dff5a"},
	{"id":"velo","name":"Destriero del Velo","line":"Ossa nere, fiamma viola. Da vicino si sente cantare.","body":["050408","26202e","6a5e7a"],"cloth":"2c1a44","glow":"b46aff"}],
	[{"id":"guerra","name":"Cinghiale da guerra","line":"Carica prima di aver capito perché.","cloth":"5a1e18"},
	{"id":"cenere","name":"Cinghiale di cenere","line":"Setole grigie. Dove si rotola non cresce più l’erba.","body":["121213","5b5a5c","a5a3a0"],"cloth":"3a2a20"},
	{"id":"sangue","name":"Setola rossa","line":"Rosso come la terra di Cascina bruciata.","body":["1a0a07","5a2b20","a2745c"],"cloth":"26262c"},
	{"id":"tempesta","name":"Dorso di tempesta","line":"Pelo nero e dorso d’argento. I tamburi tacciono quando passa.","body":["07080b","22262f","8d97a6"],"cloth":"4a3410"}],
	[{"id":"bigio","name":"Lupo bigio","line":"Fiuta la strada più corta, non la più sicura.","cloth":"4a3a22"},
	{"id":"fulvo","name":"Lupo fulvo","line":"Color di volpe, fame di lupo.","body":["1e0e06","7a4a2c","cdb08c"],"cloth":"2c4030"},
	{"id":"tenebra","name":"Lupo di tenebra","line":"Di notte resta solo il fiato.","body":["040406","17181e","4a4e5a"],"cloth":"5a1c2a"},
	{"id":"luna","name":"Lupo della luna","line":"Bianco. Ulula solo quando ha già vinto.","body":["3a3e46","a4a9b0","f0f2f4"],"cloth":"2a3a6a"}],
	[{"id":"castano","name":"Pony castano","line":"Conosce tutte le locande e a che ora aprono.","cloth":"2e4424"},
	{"id":"burro","name":"Pony color burro","line":"Rotondo, paziente, sempre vicino alla dispensa.","body":["5a3a1c","b08a50","efdcb0"],"cloth":"6a3a1c"},
	{"id":"fuliggine","name":"Pony fuliggine","line":"Nero di camino. Spazzolarlo non serve.","body":["070708","262427","6e6a6a"],"cloth":"7a2420"},
	{"id":"bianchetto","name":"Pony bianchetto","line":"Dice il venditore che era un cavallo da re, visto da lontano.","body":["55534f","b9b5ab","f6f2e8"],"cloth":"34507a"}],
	[{"id":"ferro","name":"Orso di ferro","line":"Lastre battute sul pelo. Il fabbro porta ancora i segni.","cloth":"3a1614"},
	{"id":"grotta","name":"Orso di grotta","line":"Pelo pallido di chi non ha mai visto il sole.","body":["2a2620","8a7f6c","d6ccb8"],"cloth":"4a4a50"},
	{"id":"fornace","name":"Orso della fornace","line":"Ha dormito accanto al fuoco e ne ha preso il colore.","body":["140705","5a2e1c","a6764f"],"cloth":"1c1c20"},
	{"id":"notte","name":"Orso di mezzanotte","line":"Nero, e silenzioso per quel che pesa.","body":["040405","1a1a20","565a66"],"cloth":"43320f"}],
	[{"id":"palude","name":"Alce di palude","line":"Attraversa l’acqua come fosse un prato.","cloth":"2c4a48"},
	{"id":"argento","name":"Alce d’argento","line":"Metà del bosco lo vuole, metà lo teme.","body":["26292e","7f868e","dfe3e6"],"cloth":"33407a"},
	{"id":"autunno","name":"Alce d’autunno","line":"Rosso e oro, come le foglie che calpesta.","body":["1c0c06","6a3a20","b98e5e"],"cloth":"4a5a24"},
	{"id":"crepuscolo","name":"Alce del crepuscolo","line":"Compare tra il giorno e la notte, come chi lo cavalca.","body":["0b0b10","2f2c3c","8b8799"],"cloth":"5a2a4a"}],
	[{"id":"steppa","name":"Bisonte di steppa","line":"Quando parte, la strada si fa da parte.","body":["140b06","553822","8e6a46"],"cloth":"5a3414"},
	{"id":"notturno","name":"Bisonte nero","line":"Una collina che cammina al buio.","body":["050505","1c1a1a","55504c"],"cloth":"6a1c1c"},
	{"id":"sacro","name":"Bisonte bianco","line":"Ne nasce uno ogni cent’anni. Questo è in vendita.","body":["4c4640","b4aa9a","f6f0e2"],"cloth":"2a5a6a"},
	{"id":"ruggine","name":"Bisonte di ruggine","line":"Color del ferro lasciato alla pioggia.","body":["180a06","5e3420","a87a58"],"cloth":"34343c"}],
	[{"id":"lanoso","name":"Rinoceronte lanoso","line":"Non salta gli ostacoli: li toglie.","cloth":"4a2a18"},
	{"id":"brina","name":"Rinoceronte di brina","line":"Lana gelata. Scricchiola quando respira.","body":["30363e","8c97a2","e8eef2"],"cloth":"24466a"},
	{"id":"muschio","name":"Rinoceronte di muschio","line":"È rimasto fermo così a lungo che il bosco l’ha preso per suo.","body":["10120c","4c4f38","9a987c"],"cloth":"4a3420"},
	{"id":"ossidiana","name":"Rinoceronte d’ossidiana","line":"Nero e lucido. Anche i Troll gli chiedono permesso.","body":["040406","18181e","5c6070"],"cloth":"4a380f"}]]
