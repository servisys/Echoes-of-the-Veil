# Runtime

Godot 4.7.2 Compatibility. world.tscn mounts world.gd on Borgo. valley.gd supplies deterministic obstacles, camera clipping and procedural scenery. path.gd owns solo progression and shared class damage rules. world.gd handles local combat, quest state, HUD and controls. The campaign writes one JSON file per character via a sibling temporary file.

## Local cooperative sessions

An explicit launch mode installs party.gd at Borgo/Party before loading any solo state. One headless host owns all four seats. Clients request a seat, send actions reliably and update movement at 20 Hz. The host resolves identity from the sending peer and limits input to a finite horizontal unit vector. Movement expires after 350 ms. Simulation uses the physics tick, with snapshots at 20 Hz. Hosts persist classes, victories, oaths and prisms in party.cfg. Transient combat and party state reset on restart. The crypt lives in a separate coordinate range. Its hold timer advances only while distinct pads are occupied.

Use bash tests/party.sh with port 19347 free. It creates isolated Godot data, starts two clients against a loopback host, restarts the server and checks restored player data. The slot number is a local profile selector. Remote deployment would require authenticated identities, transport security, abuse controls, backups and load testing.

## Short interruptions

The loopback host creates a random 24-byte proof per seat. Only the assigned peer receives it, outside shared snapshots. A disconnect removes the player from simulation, clears movement and transient participation, and reserves the seat for 20 seconds. A returning client in the same process can reclaim its position, health, facing and cooldowns. Readiness, held lights and party leadership do not resume. After expiry or a server restart, joining an available seat restores only persisted progress at the village. This temporary reservation does not authenticate remote accounts.

## Invite-only test sessions

The unconfigured default stays offline. A separate --host --private listener requires a TLS key, certificate and four roster entries with distinct SHA-256 verifiers for enabled seats. No plaintext fallback. The host defaults to loopback. Private saves are separate from local party and campaign saves. Invitation text contains an endpoint, a seat number and a random 256-bit bearer credential. A player confirms the endpoint before the game sends the credential over WSS, outside the URL. SceneMultiplayer authentication precedes normal RPCs. The host checks that the authenticated peer owns the requested seat before granting access to snapshots. Connection retries reuse the in-memory credential and temporary proof. Explicit exit resets the peer and callbacks before restoring solo mode.

Browser WebSockets use browser trust settings. Native testing can point ECHOES_CA at a test CA file. Keep credentials outside the checkout. The four-seat roster model still needs production identity management before wider use.

## Salt Pass
The solo world instantiates salt_pass.gd after Valbruma. Its refresh method opens the valley's southern boundary only after the well decision. The multiplayer host retains the existing boundary. The salt section stores a two-bit voice mask and a completion flag. The migration path for saves with a Valbruma ending and no salt section starts with both voices missing. Wind crossings use the swept movement segment and the same gap position as the minimap. Northbound movement is always allowed. The wind phase resets on reload.

## Live private roster
The host checks its local file each second. Missing or invalid input suspends new admissions until a valid roster is loaded. Existing participants remain authorized under the last valid roster during this interval. A changed verifier or disabled entry removes that seat's authorization, active state, resume proof and grace reservation. Leadership transfers through the normal departure path. The Python tool serializes operator edits with a Linux file lock and replaces the roster atomically after writing the new invitation. Durable progress follows the assigned profile. Rotating an invitation is for continued access by the same person.

## Company progression
The server owns each profile's active sigil, class, Sentinel wins, oath, Prism and estuary unlock. The shared state snapshot carries the selected sigil and unlock information. Selection goes through the existing command channel and the server maps the authenticated seat to its own profile before validating each request. The server checks class, unlock and proximity to Mira. The client can display the controls only when the server supplies sigil state. On successful estuary completion the server saves credit for each delivering seat, including absent members. Membership changes can affect guild credit but do not erase the personal contribution. New unlocks never replace the player's current choice.

## Host-managed profiles
A private roster maps four connection slots to distinct positive profile numbers. Legacy mappings are the identity function. Only host configuration can select an identity. A mapping change requires a new verifier for enabled seats. The host evicts affected connections and clears ephemeral reservations. Movement, readiness, transient party leadership and the crypt's occupied circles remain slot-based. Progress, guild membership, invitations and estuary deliveries are keyed by profile. Server-side guild membership is projected to slots in snapshots with zero for unassigned members. Client commands resolve a target slot only for invitations and leadership transfers. Guild IDs remain unchanged. No public account directory or recovery service is involved.

## Guardian warnings
Each guardian owns a world-space warning plane with an independent shader material. The ground position and radii used for the warning and grass clearance are locked by prepare() and shared with contains(). The rooted interval is deducted before consuming remaining frame time. Changing the spirit state, resolving a cast or defeating a guardian updates the corresponding grass uniform. The three uniforms assume one active guardian per spawn key.

## Alise’s ridge
The eastern branch starts at x=13 on the far bank between z=40 and z=60. Its terrain and movement use the same piecewise elevation function, including two plateaus and an eight-metre summit. The host resolves height from planar movement. The compass and Orienta use horizontal headings so a climb cannot tilt the hero. The top of the compass is where the view looks; its arrow is where the hero faces. The journal tracks the lenses in either order and clears tracking on the permanent choice. Missing stars fields load as an undiscovered route.

## Equipment and tonics
`loot.gd` holds the finds and the seven places they fill: weapon, helm, armour, gloves, trousers, one earring on each side. A save keeps the first three under `loot/worn` and the later four under `loot/more`, so saves from before 25 December 2026 load unchanged. New finds go at the end of `FINDS`: saves store positions in that list. The second ring is `satchel/ring2`; the same ring or earring is never worn twice. `wardrobe.gd` draws thirteen slots, `TWIN` names the pairs. Rugo and Ada always sell `WARES`.

`art/wear.py` cuts gloves and trousers from the finished hero, bakes them and draws their icons. `champion.gd` skins them to the hero's own skeleton (`clothe`), recomputing the binds because the exported axes may differ. Earrings hide under a helm.

Every find has one of five qualities (`GRADES`). `ODDS` gives, out of a thousand things, how many of each quality come from a common enemy, a chosen one, a boss and a merchant's bench. A common enemy leaves a thing seven times in a hundred (`CHANCE`; `SCANT` for those who come in numbers), a chosen one 35 (`SOME`), and always to whoever has found nothing yet. A boss always leaves one thing of its own pool of four rare ones, with the odds of `SHARES`; nothing precise is guaranteed. The pools are `VALLEY` and `DEPTHS` in `loot.gd` and `POOLS` in `lapidi.gd`. Epic and legendary finds wait for the raids and fall from nobody; characters who own some keep them. `CARRIES` says what each family is likely to carry. Armour stops at most `HOLD` of a blow, defence grows every second copy, and the life of equipment comes back on the third blow of a chain only. `tests/loot.gd` counts twenty thousand draws for each row.

A tonic (key H, or its button on touch) also works in a fight, one every `THIRST` seconds while enemies are near.

## Characters
`heroes.gd` keeps up to ten characters in `user://heroes/0.json` to `9.json`. Inside the game a save is still a ConfigFile; `encode` and `decode` turn it into plain data and back. A ConfigFile read from outside can run code while it loads, so files from another device are accepted only as JSON: known kinds of value, the same entries and types the running game would write, finite numbers, at most 200 kB. Old saves are never read from outside. `user://bell.cfg`, the only save before, is copied once into the first free place and left as it was; `heroes/adopted` records it.

`roster.gd` shows the characters when the game opens and from the options. The last character played is loaded behind the page, so choosing it costs nothing; another one rebuilds the scene. Deleting goes through a page of its own (`farewell`) that shows who is about to go; its way back lies where the first touch was. The browser page supplies real text and file fields (`veilDialog` in `scripts/public_web.py`), since a phone keyboard does not open for the canvas. Tests and `?prova` chapters set their own file and never show the page.

## The looks of a character
`path.visage` is a list of eleven small numbers, one for each entry of `FIELDS` in `visage.gd`: sex, height, build, skin, shape and colour of the eyes, nose, mouth, hair, its colour, beard. It is saved as `path/visage`. Zero always means what the origin had before there was a choice, so a save without the entry is still valid; `tidy` turns anything else into a look that exists. New choices go at the end of their list: saves store positions.

`visage.gd` builds a head from `characters/visage.res`: a mesh for each sex and origin, and sparse displacements for each feature, added once and kept. `figure.gd` gives the body: lengths of the bones and thickness of what they carry, written in the binds of the skins, so any found armour, glove or cloak fits every body and nothing is computed while playing. The root bone is scaled by the length of the legs and the hips undo it, which keeps the feet on the ground in every clip. `look.stature` is the size of the whole figure; whoever scales the hero for a moment multiplies it.

`garb.gd` dresses the body for its class. `SETS` has a row for each class: the pieces of `characters/garb.glb`, the headgear and ten dyes. Every vertex of a piece carries the number of its zone; `sew` joins the pieces into one mesh and writes the dye of each zone in its place, so a dressed hero costs two draws whatever it wears. Found equipment takes the place of the pieces it covers (`choice`). `Visage.bareness` gives the bare skin the colour of the face. In the Compatibility renderer the pictures and the colours of this project stay in display space: do not convert dyes to linear in a shader.

Hair is made of ribbons with `hair.gdshader`; `below` cuts it under a hat.

`visage_page.gd` is the page: second step of the creation, and "Aspetto" among the tools of a character that exists. Co-op does not carry the looks yet: there everybody wears the full helm.

## Classes and origins in play
`calling.gd` dresses the hero by class: gear on back, head, hip and hand, colours of armour, skirt and cloak. `mantle.gdshader` cuts the cloak to the class and draws its sign, using a second set of coordinates taken from the resting pose. Found weapons and helms replace the ones of the class, the back never changes, so a class is recognised from behind. `kin.gd` gives each origin its head and traits that survive a helm.

`arts.gd` holds the data and the rules of two arts for each of the six trunk classes and one per origin: keys 5, 6 and 7; 8 is the art of the path and 9 that of the evolution, both played by the class. The first art keeps its recovery in `battle_bar.cooldown`. Damage goes through `world.resolve_contact` so bosses keep their rules. Nothing is saved, and `cancel_motion` clears whatever is at work. In a group the host plays the arts (`party_arena.gd`).

## Travelling
`ride.gd` holds every way to travel; nothing moves the hero in an instant any more. `STOPS` lists name, boarding place, vehicle, symbol and colour (the map reads it), `open(g,i)` says whether a stop is in service. The horse (`steed.gd`, key X) is steered with the same stick and stays inside `land.walkable`; any action first brings the hero down. The cart (`cart.gd`) follows `route()` along the road, the boat follows `RIVER` and `LAKE`, joined by one dark curtain in the fog because the island lies far away in the same scene. While `passive()` the hero cannot fight or be hit. Nothing about a journey under way is saved: `anchor()` gives the save a place on firm ground, and `ride/told` only remembers that the horse was explained. `tests/ride.gd` measures the longest stride of each trip, so a jump would fail it. Doors, stairs, the sea without water and the return after death are still passages. Co-op has no vehicles.

## The map
`atlas.gd` knows where the hero is, what has been seen and what can be named; `atlas_page.gd` shows it (key M, the button under the compass, or the menu); `herald.gd` speaks the name of a place on entering. The map never moves the hero. Seen ground is kept in cells of ten metres, under `map/seen`: 68 columns, each row in two integers of 34, first all western halves and then the eastern ones. Older saves have one integer a row, of 18 columns or, with `map/breadth` 36, of 36; `restore` moves them aside; a save from before the map gets it from the progress of the story (`recall`). `map/mark` is the player's own sign, shown in turquoise on the compass; the quest diamond is untouched. `ROAD` in `atlas.gd` and in `art/atlas.py` must stay the same. New places go in `PLACES`, new names in `AREAS`, new regions in `REGIONS` and `SPACES`. Stops of carts and boats are read from `STOPS` of `ride.gd` when that file is present.

To repaint after the scenery changes, run the command at the top of `tests/capture_atlas.gd`, then `art/atlas.py`. 3D drawing is off while the map is open.

## The open lands
The road stays a level strip 28 m wide and no place of the story moved, so old saves keep their position. On both sides, for z from -42 to 118, `lande_terra.gd` adds ground out to 334 m: heights every two metres from noise, the bent river, `TRACKS`, `CROSSINGS`, `GATES` and level `PADS`. `at(x,z)` is the height under the feet on the same triangles that are drawn, `hold` keeps a step out of river, ridge and `walls` (cells of six metres), `way` gives the next point of a route over crossings and gates. `x > 13` no longer means Alise's ridge: ask `observatory.gd` `upon(at)`.

`lande_scena.gd` lays out houses, camps, trees, vines, towers and chests once, with ranges that decide what is drawn. Grass is two carpets that follow the camera (`tuft.gdshader`), placed on a texture that holds height, track, density and kind; `quality.gd` thins them on phones. Corner colours of the ground tell `meadow.gdshader` where tracks, mud and dry fields are; white is plain ground.

`lande.gd` is the play: `CAMPS`, eighteen errands, seventeen towers that open the map, 34 chests, kept in the section `lande` of the save. Enemies are `branco.gd`, a `husk.gd` with one habit for each family, keys 7000 to 7999, never saved and never in co-op. They carry little on purpose (`loot.SCANT`), chiefs use `loot.SOME`. `world.wardens()` counts the guardians of the story without them.

The size of the chart is also written in `tuft.gdshader` and `river.gdshader` (614, 162, 475, 181). Beyond x 170 the lands have names of their own (Selva Alta, Piana dei Mietitori, Delta, Colli dei Cipressi). `tasks` had four entries before them and eight before the mountain, ten before the ash lands, fourteen before the salt lands; `restore` accepts all five lengths.

West of x -334 stands Monte Corvo, on the same grid (`WEST` -614). `monte_terra.gd` is a formula: `line`, a path that climbs 82 m in two turns and a bit, `stairs`, the shorter pilgrims' way from the delta, and `height`, which puts rock between one turn and the next. Everything steeper than 38 degrees is in `lande_terra.gd` `steep`, and `hold` keeps feet and hooves out of it, so the paths are the only way up and nobody can fall. `Monte.way` leads along them. `monte_scena.gd` lays out the places and owns what is only seen up there: the sea of mist, the far ranges, the snow. `lande.gd` `air` thins the mist with height; `world.gd` `view` lifts the camera where `lande_terra.gd` `drop` finds a cliff ahead; `valley.gd` `clear_view` keeps it out of the rock. To make it lighter: the ranges in `woods`, `rocks` and `flakes`, and `HIGH` in `lande.gd`, which decides how far one sees. On the map it is a stretch of its own, `MONTE` in `atlas.gd`; rows were added after the others, `FORMER` tells the older saves.

The chart begins at z -162 (`NORTH`); the green lands begin at `RIM` (-42). Between z -147 and -54, on both sides of the grave road, lie the ash lands: `cenere_terra.gd` holds their edges, gates, tracks, pads and height, `cenere_scena.gd` their places. Hills separate them from the green lands on purpose, because the gate of the abbey opens later in the story: the only way in is the road. `lande_terra.gd` `along` follows the tracks there. The errands with three things each (`THREES`) share the bits of `marks`. `Foe.BURNER` leaves a mark on the ground when he falls and bursts after `FUSE` seconds (`smoulder`): it hurts hero and enemies and never kills. The road itself keeps its own level slab, `AshRoad`.

South of the green lands, between z 129 and 187, lie the salt lands: `sale_terra.gd` and `sale_scena.gd`. The cliffs of the Passo del Sale stay, with four breaches at z 138 and 162; `salt_pass.gd` opens them (`terra.calm`) when Nera and Elio are home, and `lande_terra.gd` `hold` keeps everybody inside a breach while crossing the cliffs. The chart ends at `LAST` (198). `Foe.SALT` and `Foe.TURNED` use the crust of the dry sea (`mare.gd` `petrify`, `struck`): they stand still while watched. `lande.gd` `blow` is the wind: announced 2.4 s before, it lasts `GALE` seconds, thickens the mist and pushes whoever has nothing solid upwind (`sheltered`).

New enemies must not stop the picture. `valley.gd` `body` copies one hidden rig instead of modelling it again, `champion.gd` `read` keeps the models once read, `lande.gd` `build` reads those of the camps while the game loads, and `settle_camps` lets one enemy appear at each step. Before, a camp of four cost 100 to 280 ms on a desktop processor; now about 4 ms, over four steps.

To widen another stretch: move the range of z in `lande_terra.gd` or give the class another range, move the peaks of that stretch outward, add tracks and pads, repaint `terra*` as described in `tests/capture_atlas.gd`.

## Sounds of a fight
`foley.gd` plays them, `art/strikes.py` makes them. A blow is one file with its layers already mixed. `impact.play` gives the weapon through the air, a blow taken and the Echo; `gore.hit` what an edge or a mace does to a body that bleeds; `heft.contact` what it does to one that does not (`Foley.hide`). `Omen.strike` sounds every enemy blow that arrives, a sweep or a slam. `Foley.after` lets blood and then the body reach the ground later than the blow.

`Foley.voice` gives a cry when an enemy gathers a blow, is wounded or dies. The throat comes from the model (`KINDS`) or from the actor's `throat` meta: dead, man, woman, breath, wolf, great, none. New enemies need the meta only when the model says the wrong thing. One cry at a time, a death always, none from a body without its head. Without a display nothing is played and `Foley.heard` holds the names asked for, for the tests.

## Classes, paths, disciplines and evolutions
`docs/CLASSES.md` describes them: one file for each class in `classes/`, rules in `craft.gd` behind an arena, the same rules in the journey alone and on the host of a group. `arts.gd` still plays the first two arts of the six trunk classes in the solo game; every other art is played by the class. `?prova=classi` tries any class with a path and an evolution on the road of the slow fight.

In `world.resolve_contact` the class weighs the blow first, then the slow fight, and last come the enemies that cannot be hurt or never fall by a blow (`sea.struck`, `sides.struck`): nothing may be added after them.

## The slow fight
`duel.gd` sets the rhythm of every fight a named character has: `world._ready` calls `duel.begin`. `duel.on` is false only in co-op and in the checks that load a file of their own, which keep the older quick fight. `duel.trial` is true only with `?prova=scontro`. The weapon strikes the chosen enemy by itself every `RHYTHM` seconds. Everything else costs energy and imposes a pause (`PACE`). Damage still goes through `world.resolve_contact`, weighed by `weigh` and `struck`.

`duel_lore.gd` holds what the abilities are for. The page of the class (`duel` in `classes/`) gives its role (tank, melee, ranged, caster, healer), reach, strength, toughness and its two main blows: the first opens cracks, up to three, the second bursts them, and `BURST` makes three cracks worth far more than one. An enemy who stands still suffers `STILL` times as much. `moment` returns the reason why an ability is worth using now, `advise` the most urgent one: the HUD, the glowing control, the lesson pages, the reproach after a poor use (`judge`) and the report at the end all read from them, so change the rule there and everything follows. Classes from afar do not use `world.attack`: `shoot`, `fly` and `land` carry their blows, and `cast` holds the spells that walking breaks. `STEPS` says which abilities are presented before each pack; a control not yet presented is hidden.

Every class also swings the weapon in its hand (`arm`, key U, "Arma" on the glass). On an enemy it keeps the time of the blows that come by themselves; away from enemies it strikes at once and breaks crates and jars. On the glass every control has the same radius (`SIZE`); `SPARE` lists the free places.

`duel_mate.gd` is Oreste, the squire who exists only beside the three healers and steps back when the Druido becomes a bear: `prey` sends the enemies to him while he stands, and Grazia goes to whoever is worse off. In a group his place belongs to a real player.

`duelist.gd` is a `husk.gd` with another clock. `BOOK` holds the heavy blows: `GROUND` ones are left on foot, `CHANT` ones are broken. `FOLK` holds life, light wound and order of the heavy blows. `PACKS` in `duel.gd` places four packs on the grave road, keys from 8000. The trial has no save file. `duel_hud.gd` draws target, plates over the others, life and energy. `tests/duel.gd` plays the whole road, once following the advice and once badly.

`foe.gd` is the base of `husk.gd` and `guardian.gd`: warning, light blow (`swing`), chant (`sing`), cracks and the still moment after a mistake (`open_up`). `CHANTS` in the two files says who sings and every how many blows. `duel.pace` slows the announced blows by `TEMPO`; geometry stays the same as in co-op. Saves keep the old life: `share` turns damage into the slower measure, `BULK` and `BELOW` give the life meant for guardians and for the Descents. A new boss needs a row there, and a check with a bot of how long it lasts.

A new character learns two abilities before each of the first fights (`lessons`, saved in the section "duel"); who already has a level gets one page instead. With no enemy about, the second blow is again the Echo of the story (`worldly`): free, and named Eco, because quests ask for it. `tests/slow.gd` covers the open game.


## The glass of a phone

`glass.gd` measures what is free of the notch and of the gesture bar, in interface units, and how much larger letters must be for running text to reach 16.5 CSS pixels. Android browsers often do not declare the gesture bar, so 24 pixels are kept for it unless the game has the whole screen. `Emblem.big` is the size of letters for the page being built; `world.close()` puts it back. `Glass.watch` draws a page again when the window changes. A phone is not known by its proportions alone: an iPhone on the whole screen is left with less width than a browser window, because of its notch, so `Glass.wide` also looks at the size of letters.

`creation.gd` asks one question a page: race, class, looks, name. The figure keeps a third of the glass from top to bottom, the steps on top lead anywhere, and nothing chosen is lost. The class page shows one family, or one way to fight, and "Scopri" opens a page with everything about a class. The characters of the device stand in one list that a finger scrolls. Classe and Velo (`Folio.PAIRED`) show one of their parts at a time on a phone (`leaf` in `calling_pages.gd`), with the card beside; on a common screen they stay whole. Other pages of the sheet keep their size and shrink by at most a few hundredths to stay above the bar.

`veilFull` in `scripts/public_web.py` asks for the whole screen on Android at the first touch; Opzioni turns it off and remembers it. iPhones do not offer it to pages. `tests/glass.gd` tries six phones; `tests/capture_glass.gd` takes the pictures: an iPhone 16 Pro Max on the whole screen is `--resolution 1408x648 … 62 62 21 440`.

