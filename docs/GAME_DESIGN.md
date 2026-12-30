# Echoes of the Veil • playable design

The source brief is [Echoes of the Veil GDD](Echoes_of_the_Veil_GDD_Astra.md). See DECISIONS.md for approved choices. This page describes the implemented game.

## Route through the valley

The player starts near Mira. Before accepting the first quest, Patto selects an origin and one of 21 classes (see [Classes](CLASSES.md)). The first road leads north past three guardians. Telegraphed circles announce incoming damage. Colpo deals close-range damage, Eco affects a larger area and Scatto grants brief protection. The last guardian can send a defeated player into the spirit world. The guide there teaches the second path. The hybrid of a class is taught on the island of the Six; once learned, a player can switch between the base class and its hybrid at the abbey.

Freeing the souls restores health on Eco. Binding them instead strengthens its damage. The first victory also unlocks the bronze seal. The journal tracks equipment and redistributable talents. Three more relics are hidden across both worlds.

Mira then sends the player across the southern bridge. The bell decision changes the order and purpose of the three braziers. Ivo can come home or keep watch. Reporting back unlocks longer dodge protection or faster Eco recovery respectively.

South beyond the crossing is Valbruma. Leda asks what happened when the bell rang. Eco uncovers the memories of the bakery, school and mill. The diary retains each clue. Each discovered site creates shelter. Waves arrive every eight seconds for freed souls and every six for bound souls. At the well, bringing the residents back strengthens close attacks, while granting them rest adds healing to Eco.

## Shared play

The valley geometry is common to both modes. One local server coordinates four seats. Group members can select class near Mira, mark readiness and follow the leader's rally. Victories over the Sentinel permit a personal oath and access to a two-player minimum crypt. Three paired switches require simultaneous occupation while timing dodges against periodic waves. Participants earn a persistent Prism.

The estuary event lasts 38 seconds from the first pickup. Deliveries to all three braziers bless the party for 90 seconds. Failure starts a 15-second cooldown. Guilds earn glory for shared contributions to the Sentinel, crypt and crossing. Solo decisions remain local to the campaign.

## Active transformations

Origin, profession, hybrid path and curse remain independent. Vampirism and lycanthropy are earned in solo play through two rites tracked from Patto after the three trials (`bane.gd`): the chalice of Ysolde, carried away from lamps to the altar, and the hunt for Old Bite along trails of blood. Each ends with a choice to accept or refuse. Conditions already known can be switched at the abbey after resolving the bell. A defeat outside descents and the king's hall makes the hero a spirit who walks back to the body (`passage.gd`) or revives at once at the last refuge. Three damaging attacks charge the transformation. A single area attack awards at most one charge. A miss or an attack during a transformation awards none. Both forms last up to ten seconds. Changing condition, death and crossing into the spirit world clear the resource. Solo saves retain charge or remaining duration.

Vampire wings strengthen Echo and add healing per target. Lamp proximity accelerates expiry. The wolf runs 50 percent faster, increases melee radius and damage, and loses access to Echo. Players can cancel either state early. Origins and jobs continue to affect base actions. Each origin has a build and a head of its own (`kin.gd`), and one trait that shows under a helm: ears, beard, or the Morvano's lantern. Without a helm the face is visible.

## Blood and steel
The game is for adults: the public page asks for 18 years once per browser. A melee blow steps in until the blade reaches the body, and the enemy reels from the side that was struck. Wounds stay where the steel passed, blood lands on the ground, on the blade and stays for a while. A killing blow takes a head, an arm, a leg or opens the belly; the hero's last movement is the one that does it, and an Echo tears more than one part away. Bodies remain, at most six for 45 seconds. Ghosts and the voice of the bell do not bleed. Timing and damage are the same as before; only the step towards the target moves the hero.

## Classes
Twenty-one classes in four groups, each with a resource, a rule of its own, two main blows and two arts. At level 3 one of three paths adds a third art and another way to fight. Twelve disciplines are learnt in the world, two at a time. Fifteen secret evolutions are found through clues, proved by deeds and taken with a rite. See [Classes](CLASSES.md).

## The island of the Six
After the abbey bell is answered and with 3 renown a black boat waits east of the bridge (`isola.gd`, scenery in `isola_scena.gd`). Nives, sister of Ivo, keeps seven graves. Six masters climbed the king's tower, each having learned a second trade, and came back only to die. Three bells held by the drowned wake them. The stone of the hero's class then opens a lesson with a rule of its own: hold the circle, Echo at two paces, perfect dodges, rooted kills, kills by Echo, or fighting on little life while Echo costs blood. A duel follows and the hybrid path can be accepted or declined, and asked for again later. The seventh grave carries the hero's own name: the last opponent wears the hero's gear and changes trade after every series. Taking him back gives a last breath, one lethal blow survived every 90 seconds. Letting him sleep gives full life whenever the spirit returns to its body. `?prova=isola` starts by the boat with its own save.

## Music
Six pieces share one theme: `valle`, `riva`, `strada`, `isola` for places, `scontro` for common fights and `re` for guardians of a descent, masters and lords. A fight takes over within a second and gives the place its music back five seconds after the last enemy gives up. The diary offers full, low or no music.

## Three sides
After the archive has its answer, `fazioni.gd` brings the Keepers of the Bell (Suor Dorotea, in the village), the people of wax (Cerasa, in the square of Senzavolto) and the Black Shore (Capitan Sauro, by the ford). At the first meeting each one judges what the hero chose in the story. Each offers three errands with a rule of its own: a vigil inside the light of a lamp, a thief to recognise among three voices, three bottles of souls to carry past the lanterns. The bottles can also be opened in front of their owner. Errands move esteem in opposite directions; at 20 and 45 a side pays or gives a find, at 70 it offers an oath, to one side only.

Many tasks can be in hand at once. `quests.gd` lists them in the first page of the diary: the story, the shores beyond the valley, one errand for each side, a rite, a place chosen in Velo and every errand of the open lands and of the Alba. One leads on the screen, chosen with Segui; Non seguire goes back to the story and keeps the task; Abbandona gives it up and asks twice. `quest_guide.gd` has `quiet`, which whoever starts to lead calls first: it only moves the screen, it never ends a task or a rite. The sea without water waits behind anything else that was chosen. Fighting for the banners waits until no errand of a side is under way.

The oath gives a power: a kill stops the blows around it, common enemies notice late and the first blow counts twice, or every kill pays life and coins. The other sides then send people after the hero, never near the village. The night of the three banners follows on the road before the abbey: two groups, two chiefs, and a choice between one banner (the power grows, the hunt goes on, every banner takes its colour) and a truce (no more hunters, sixty coins and three tonics). Co-op has no sides. `?prova=fazioni` starts next to Suor Dorotea with its own save.

## The sea without water
After the tower has its ending and the voices of the Salt Pass are home, the salt arch leads to the bed of a sea that left (`mare.gd`, scenery in `mare_scena.gd`). Saverna, the Helmswoman, asked the sea to give back her crew and it came away with her. Whoever fled Valbruma and looked back is salt. Tullio, keeper of a lighthouse with nothing to warn, asks for three ship's lanterns.

Three enemies have a rule of their own. A statue of salt stands still while it is in front of the hero and walks when the hero's back is turned; blades slip on its crust until Echo, a finishing blow or an answer breaks it. The harpooner throws along a narrow line and pulls whoever is hit. The boatswain fights with an anchor and wakes three statues at half life. Crews come back after a hundred seconds. The lighthouse opens the gate of Secca.

Secca (`secca.gd`) is a street between two stranded hulls. Orsola keeps a harbour with no sea; three errands earn her ladder. Nilde's well holds reflections, Agata's husband is salt on the shore and can be woken for one breath or left looking home, Fosco wants the crew list the wind tore in three. Fosco sells tonics and closed sea chests.

The hold of Saverna's ship (`stiva.gd`) has three sluices, each kept shut by a mirror of standing water. Reflections walk under the water, where blades do not reach: they rise to strike and stay up for a few seconds, or Echo pulls them out. From the last mirror comes the hero's own reflection, with the same equipment and trade. Saverna fights before a wall of sea with her crew inside. Twice she calls the tide: crates are the only dry place, and after the wave she stands open. She kneels rather than dies, and the hero gives the sea back, leaves it with her, or divides it between morning and evening. Each end changes the shore for good and grants a gift (healing, defence, or blow and Echo).

`?prova=mare` starts under the arch, `?prova=secca` in the town and `?prova=stiva` in the hold, all with a save of their own.

## The shore of the dawn
Beyond the lake, open once the first bell has its ending and the island can be reached. In Quasigiorno it has been one minute to six for a hundred years: Costanza the clockmaker stopped the hour so that her daughter Alba would not reach the dawn the doctor spoke of. Three nails hold it, in any order: the Meridiana (turn three mirrors until the light reaches the gnomon), the Clessidra (stay 46 seconds inside a ring of stones), the Pendolo (pass three swinging blades). Then a fight on the great dial, whose hands sweep the floor. The choice changes sky, light, water and clock for good, and leaves a gift: the sun rises (victory +10 life), the hour is kept (critical +10%), one gives an hour of their own (defence +3).

The Attardati should have died long ago. When one falls his watch goes on ticking, and he gets up again, twice at most, unless somebody steps on it. Seven errands: honey with bees behind you, hide and seek, three papers about a condemned captain and a verdict, a midwife to escort, three stolen watches, a lap on horseback in 30 seconds, three letters for people of the other shore. Four towers, ten chests, thirteen camps.

## The silent snow
By sledge from the refuge of Monte Corvo. Fifty years ago Maestro Evaristo asked his choir of forty for the last note before the mountain; they found it, and the mountain came down to listen. Since then he fears every sound and keeps the air frozen, and in Sottovoce nobody raises their voice. Three voices got away: the ice pipes (repeat a tune, three phrases), the glass lake (the ice holds who walks and gives way under who stands), the whistle (climb between the waves of snow, behind the rocks). Sleepers in the ice wake to Echo and to fighting, so a quiet way pays. Evaristo fights inside a blizzard. Each of the three endings leaves a gift: Echo +4, blow +3 or two more life for each crack.

## The low land of lights
By black boat, from Fondolume on its stilts. The village itself called the fog to forget its twenty-three drowned, and the Smemora took three lights with what they lit. Three lights: the wisps (one of three beats steady), the way of braziers (carry a flame, a blow puts it out), the ring of mushrooms (each changes its neighbours). The drowned walk tied in pairs: one falls for good only when the other falls too. In the last fight the lanterns must be lit again. Each land has six errands, eleven camps, four towers, ten chests and three endings that change its sky.

## On the road
The world is meant to be seen on the way. From level 10 a hero can buy from Ivo the animal of their own origin (horse, stag, ram, great cat, steed of bones; four coats each, all as fast as each other), from level 20 any of them. It answers the whistle anywhere outdoors: it canters at twice the walking pace and gallops faster than the wolf runs, but a blow throws the rider. Ivo's cart takes the place of the old step stones and of the salt arch shortcut: it drives by itself between the village, the abbey, Valbruma, the Salt Pass and Senzavolto once each is reached, and the traveller may look around or get off anywhere. The black boat crosses river and lake; the crossing can be cut short.

## Where each people begins
The same night a bell nobody rang is heard far away, and in the morning a name is missing in every house. Each people meets that loss at home, and all roads lead to Mira, the only one who knows where the sound comes from. Morvani: the graveyard of the Cipressi, a stone gone white and the dead man who asks what he was called. Elfi: the old oak that drops every leaf in one night, and the white stag that carries the last one. Ferini: seven beds by the fold of Livia and six who sleep there, a dawn with no howl to answer. Umani: the mill of Berta, a table laid for three by hands that remember better than heads. One choice each, kept in the save for the return home. Nani: Fondocorvo under Monte Corvo, where everybody works to one beat until nobody beats it and the great furnace goes out; the clapper of the bell was kept there, and whoever beat the time has carried it back to the abbey.

After the ford and before Valbruma each people is called back home. Whoever had been drawn to the abbey has returned there without knowing who they are: Saverio the bell-ringer, Ontano who sang the other half of the vigil, Neve the seventh wolf, Tonio of the mill, Bronzo who beat the time. One finds the name again, then either gives it back, with the memory of what was done for the bell, or keeps it, so that they stay in peace without knowing. The rest of the story is the same for all, with four moments in the words of each people.
