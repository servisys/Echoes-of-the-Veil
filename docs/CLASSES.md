# Classes, paths and evolutions

A character keeps six things apart, and each has its own field in `path.gd`:

| What | Field | How many | How it is had |
| --- | --- | --- | --- |
| Origin | `origin` | one of 8 | at creation |
| Class | `vocation` | one of 21, among those of the origin (`races.gd`) | at creation |
| Path (specialization) | `spec` | one of 3 for the class | from level 3, on the Classe page |
| Disciplines | `lore`, `study` | 12 to learn, 2 in use | masters, books, vigils, trails, offerings, relics, trials of rhythm |
| Secret evolution | `rise`, `risen` | 15 to find, 1 in use | clue, conditions, then a rite |
| Supernatural condition | `curse` | none, vampire, werewolf | as before; it bends schools of power and never replaces the class |

`job` (0 to 5) is still there and is called the trunk: older tables and older saves speak in trunks. A save without a class takes the one of its trunk; what was called Custode is now Ranger, with the same arts.

## Where things are

- `classes/`: one file for each class with its page (words, resource, arts, paths, how it fights in the slow fight) and its rules. `classes/base.gd` lists the moments a class may answer to. `vocations.gd` is the registry.
- `evolutions/` with `evolutions.gd`, and `disciplines.gd`: the same for the other two.
- `craft.gd`: the rules while fighting. Resource, waits, marks, wounds over time, company, zones, control that weakens each time. It never sees a screen or a model; it asks an arena. `solo_arena.gd` is the journey alone, `party_arena.gd` the host of a group, `tests/dummy_arena.gd` the measures.
- `lessons.gd` (places) and `rise.gd` (clues, trials, rites): how disciplines and evolutions are found in the world.
- `craft_view.gd` draws companions, zones and effects; `calling.gd` the look of each class.
- `calling_pages.gd` creation, Classe and Velo pages; `pool_bar.gd` the resource; `party_calling.gd` the page in a group.

To add a class: a file in `classes/`, a line in `vocations.gd`, a look in `calling.gd`, a row of clothes in `SETS` of `garb.gd`. The tests go over the registry by themselves. Every buff, mark, wound over time or circle it leaves also needs a name and a symbol in `auras.gd`, where the player reads how long it lasts. **Ids are what saves keep and never change.**

## What makes two classes different

Since 30 December 2026 a class owns its talents, its privileges and its sheet, in `trades/<class>.gd`, one file each. The three branches equal for everybody and the training are gone.

- **Trees** (`TREES`): one for each path, eight talents, twenty points. `NEED` and `RANKS` in `talents.gd` say when a talent opens and how many points it takes. One point a level. A talent is a name, a symbol and a list of effects; `talents.gd` plays the effects and writes their words from the same line, so the page never says what the fight does not do. The grammar of the effects is at the top of that file.
- **Privileges** (`DEEDS`): five, at levels 1, 9, 17, 25 and 33, written the same way.
- **Ranks**: the two main blows and the arts have six ranks, 7% each, at levels 1, 6, 12, 20, 28 and 36 (`GRADES`). A master teaches them for crowns.
- **New spells** (`SPELLS`): two for each class, from levels 10 and 18, only from a master. `spells.gd` plays them as a list of steps. Keys 0 and the one on its right; internal codes `KEY_5+5` and `KEY_5+6`.
- **Sheet** (`dice.gd`): six abilities bought with 27 points at creation (a suggested set is ready), bonus of the origin (`races.gd`, `SCORES`), two points at levels 7, 15, 23, 31 and 37. Half of our level is a level of the SRD.

The twelve steps of a class in `craft.gd` arrive at the levels of `STEPS` in `talents.gd`: `craft.c.level` is the step, not the level of the hero.

### The dice

Nothing the player chooses can fail. The weapon that strikes by itself may graze for half; a light blow of an enemy may miss against the armour class; a heavy blow or a chant asks for a saving throw that halves it. Averages are kept where they were without dice, for a character with the suggested sheet: `dice.gd` divides by the usual outcome. The rolls are written only in the record (Talenti, Registro), the last 60 lines. `Ranks.deal` and `Ranks.take` are the only doors.

### Masters

`masters.gd` has one row for each settlement: name, highest level taught, four masters, one for each family of classes. A new settlement is one more row; its points must be open ground, `tests/masters.gd` checks it. Borgo di Mira teaches up to level 12, Valbruma 20, the Villaggio di vetro 28, the Borgo di sale 40. How much a character of the last level gains from talents, ranks and scores together is measured with `tests/champions_fight.gd -- --table --level=40 --without=talents,ranks,scores`: about twice the wounds. The life of enemies follows it through `CRAFT` in `ranks.gd`.

### Saves

`talents`, `scores`, `raised` and `skills` are under `calling`. A save without `talents` is of before: level and finds stay, all points come back, the sheet is the suggested one, and blows and arts take the highest rank their level allows. Abilities and talents can be spent again for free in a safe place.

Groups do not have any of this yet: `party_craft.gd` has no book, and `dice.gd` stays silent.

`tests/trades.gd` reads every line of the 21 files, `tests/masters.gd` casts the 42 spells, `tests/duel_classes.gd -- --all --table --level=40` fights with everything and `--bare` without: the difference is what talents, ranks and sheet are worth. `tests/capture_trades.gd` takes the pictures.

## In the slow fight

This section is about the classic fight, still used in groups with other players and by choice. In the tactical fight each class has a mechanic of its own in `hearts/<class>.gd`, on top of `hearts/heart.gd`: read [CLASSI-UNICHE.md](CLASSI-UNICHE.md).

The page of a class has a `duel` part: role, distance, strength, toughness, energy, rhythm of the weapon, and its two main blows with their effects. `duel_lore.gd` reads them. The Druido has `bodies` too: each shape has its own role and blows. An art costs either energy or the resource of the class, never both. Every art has a kind (`KINDS` in `duel_lore.gd`) and a reason of a few words, shown when `advise` of the class says that its moment has come. Tank, melee, ranged, caster and healer are the five roles; the three healers fight beside Oreste.

| Class | Role | Resource | Opens cracks | Bursts them | Paths (seconds against the Giurato) |
| --- | --- | --- | --- | --- | --- |
| Guerriero `guerriero` | Tank | Tenacia | Scudata | Terremoto | Bastione 46, Maestro d’armi 28, Condottiero 43 |
| Mago `mago` | Caster | Flusso | Dardo | Nova | Piromante 46, Criomante 41, Arcanista 49 |
| Ladro `ladro` | Melee | Occasioni | Stoccata | Esecuzione | Assassino 38, Avvelenatore 53, Ombra 38 |
| Ranger `ranger` | Ranged | Mira | Spina | Rovo | Cecchino 39, Trappolista 50, Guardaboschi 43 |
| Chierico `chierico` | Healer | Fede | Raggio | Alba | Guaritore 62, Esorcista 68, Oracolo 63 |
| Negromante `negromante` | Caster | Resti | Maledizione | Mietitura | Evocatore 41, Pestifero 51, Mietitore 42 |
| Barbaro `barbaro` | Melee | Furia | Fendente | Macello | Berserker 40, Totemico 36, Spaccaterra 29 |
| Paladino `paladino` | Tank | Luce | Martellata | Consacrazione | Protettore 42, Vendicatore 40, Luminare 42 |
| Monaco `monaco` | Melee | Sequenza | Pugno | Onda | Mille Mani 39, Via dell’Acqua 47, Palmo vibrante 43 |
| Stregone `stregone` | Caster | Instabilità | Scintilla | Detonazione | Sangue di drago 35, Tempesta 40, Magia selvaggia 38 |
| Warlock `warlock` | Caster | Debito | Dardo oscuro | Riscossione | Patto dell’Abisso 47, Patto del Demone 42, Patto dell’Occhio 45 |
| Druido `druido` | Healer | Linfa | Rovo vivo | Germoglio | Orso antico 40, Corvo della tempesta 43, Guardiano delle radici 49 |
| Bardo `bardo` | Healer | Ritmo | Strale sonoro | Crescendo | Canto di guerra 51, Ninna nanna 50, Virtuoso 47 |
| Emomante `emomante` | Caster | Sangue | Taglio vivo | Emorragia | Sovrano Cremisi 40, Martire 40, Custode Sanguigno 40 |
| Tessitore di Anime `tessitore` | Caster | Anime | Lamento | Dissolvenza | Collezionista 47, Posseduto 46, Evocatore degli Echi 32 |
| Signore del Branco `branco` | Melee | Legame | Zanna | Morsa | Alfa 36, Muta di caccia 35, Custode delle bestie 40 |
| Onironauta `onironauta` | Caster | Sogno | Sussurro | Risveglio | Tessitore di illusioni 41, Incubo 31, Sognatore lucido 54 |
| Burattinaio `burattinaio` | Ranged | Fili | Ago | Taglio dei fili | Marionettista 33, Ragnatela 42, Regista 38 |
| Forgiatore di Reliquie `forgiatore` | Tank | Calore | Maglio | Colata | Artificiere 28, Runista 35, Corazza viva 44 |
| Architetto d’Ossa `architetto` | Caster | Ossa | Scheggia | Crollo | Costruttore 42, Colosso 45, Osteomante 40 |
| Cartografo del Vuoto `cartografo` | Ranged | Rotta | Linea | Collasso | Viandante 44, Geometra 44, Fratturatore 39 |

The seconds are those of `tests/duel_classes.gd -- --all --table`: a level 7 character who does what the screen advises, against the last enemy of `?prova=scontro`. No path loses. With an evolution they range from 27 to 63 seconds, so an evolution changes how one fights and does not make a pure class obsolete. A class without an evolution has its arts back sooner (`PURE`), and `TOP`, `FLOOR` and `SHIELD` in `craft.gd` are ceilings that no mixture can pass.

## Secret evolutions

They are not shown at creation. A clue appears on the Velo page once half of what one asks is already true. `needs` on each page is a list of facts the save can prove. The rite is a fight or a trial at a place; losing it costs nothing, and it can be tried again. Nobody can take one away from somebody else. Changing between those already found is free, away from enemies.

| Evolution | Art | Place of the rite |
| --- | --- | --- |
| Predatore del Velo `predatore` | Caccia nel Velo | il cortile dell’abbazia |
| Cronofranto `cronofranto` | Riavvolgere | la strada sotto la campana |
| Cavaliere dell’Abisso `abisso` | Marea nera | il guado sotto il ponte |
| Divoratore `divoratore` | Divorare | il cancello delle lapidi |
| Cantore del Silenzio `silenzio` | Silenzio | la riva a est dell’abbazia |
| Spezzagiuramenti `spezza` | Spezzare il giuramento | la strada a nord di Mira |
| Mietitore di Echi `echi` | Raccolta degli echi | la porta dell’Archivio, all’abbazia |
| Cavaliere della Morte `morte` | Richiamo del caduto | il cancello delle lapidi |
| Druido della Putrefazione `putrefazione` | Fioritura marcia | la radura a ovest della strada |
| Lama Arcana `lama` | Lama evocata | il cortile dell’abbazia |
| Emomante Ascendente `ascendente` | Inversione | la soglia dell’abbazia |
| Re dei Sepolcri `sepolcri` | La corte si alza | la soglia dell’abbazia |
| Teurgo `teurgo` | Miracolo | la riva a est dell’abbazia |
| Predatore Primordiale `primordiale` | Forma primordiale | la radura a ovest della strada |
| Signore degli Incubi `incubi` | Corteo delle paure | la piazza di Senzavolto |

The trades of the island of the Six and the way of the Mage in the Cloister, which already were some of these, give the same evolution instead of a second one: Cavaliere della Morte, Lama Arcana, Predatore del Velo, Druido della Putrefazione and Teurgo.

## In a group

The host runs the rules (`party_arena.gd`): clients send a key and draw what they are told. The host checks class, path, evolution, resource, waits and distance, and refuses the rest. The group has the slow fight (`party_fight.gd`, see ARCHITECTURE) and its own progress: level is one more than the victories over the Sentinel, a path opens at level 3, and an evolution asks for the deeds done in the group and a vow under the bell. The disciplines and the places where they are learnt belong to the journey alone. `tests/party_classes.gd` tries the 63 paths on the host; `tests/party.sh` two real clients.

## Measures of the rules alone

From `tests/craft.gd -- --table`, a minute against targets that strike back, level 7, in units of an ordinary blow each second. They compare the classes with each other and are not the damage of the game.

| Class | Path | One enemy | Three enemies | Best five seconds | Wounds let through | Given back or held off |
| --- | --- | --- | --- | --- | --- | --- |
| Guerriero | Bastione | 3.1 | 3.2 | 3.7 | 64% | 7 |
| Guerriero | Maestro d’armi | 4.2 | 4.5 | 5.3 | 87% | 8 |
| Guerriero | Condottiero | 3.3 | 3.4 | 4.0 | 89% | 64 |
| Mago | Piromante | 3.0 | 5.0 | 4.1 | 100% | 22 |
| Mago | Criomante | 3.1 | 3.7 | 4.3 | 64% | 22 |
| Mago | Arcanista | 3.0 | 4.2 | 3.8 | 100% | 21 |
| Ladro | Assassino | 3.2 | 3.2 | 3.8 | 100% | 0 |
| Ladro | Avvelenatore | 3.4 | 3.4 | 4.2 | 100% | 0 |
| Ladro | Ombra | 3.3 | 3.5 | 4.0 | 100% | 0 |
| Ranger | Cecchino | 3.1 | 3.2 | 3.9 | 100% | 29 |
| Ranger | Trappolista | 3.1 | 3.7 | 3.8 | 100% | 32 |
| Ranger | Guardaboschi | 3.5 | 3.3 | 4.1 | 75% | 25 |
| Chierico | Guaritore | 2.5 | 2.5 | 3.1 | 78% | 321 |
| Chierico | Esorcista | 2.7 | 2.7 | 3.3 | 96% | 201 |
| Chierico | Oracolo | 2.5 | 2.5 | 3.1 | 62% | 250 |
| Negromante | Evocatore | 3.5 | 3.9 | 4.3 | 80% | 358 |
| Negromante | Pestifero | 2.7 | 4.0 | 3.2 | 80% | 369 |
| Negromante | Mietitore | 2.8 | 3.5 | 3.3 | 80% | 356 |
| Barbaro | Berserker | 4.1 | 6.8 | 4.8 | 116% | 291 |
| Barbaro | Totemico | 4.1 | 5.8 | 5.6 | 103% | 188 |
| Barbaro | Spaccaterra | 4.4 | 4.6 | 5.3 | 110% | 63 |
| Paladino | Protettore | 2.9 | 3.4 | 3.9 | 55% | 255 |
| Paladino | Vendicatore | 3.1 | 3.2 | 4.0 | 100% | 460 |
| Paladino | Luminare | 3.0 | 3.7 | 3.7 | 100% | 467 |
| Monaco | Mille Mani | 4.7 | 5.2 | 6.0 | 94% | 128 |
| Monaco | Via dell’Acqua | 3.6 | 4.3 | 4.0 | 66% | 233 |
| Monaco | Palmo vibrante | 3.8 | 6.0 | 4.9 | 92% | 145 |
| Stregone | Sangue di drago | 5.0 | 7.4 | 5.7 | 57% | 5 |
| Stregone | Tempesta | 3.9 | 5.6 | 4.9 | 100% | 71 |
| Stregone | Magia selvaggia | 4.0 | 5.6 | 5.6 | 70% | 144 |
| Warlock | Patto dell’Abisso | 2.6 | 2.9 | 3.7 | 100% | 54 |
| Warlock | Patto del Demone | 3.1 | 3.5 | 4.0 | 100% | 87 |
| Warlock | Patto dell’Occhio | 3.1 | 3.0 | 4.6 | 100% | 48 |
| Druido | Orso antico | 3.5 | 4.6 | 4.4 | 31% | 143 |
| Druido | Corvo della tempesta | 3.2 | 4.1 | 4.1 | 98% | 26 |
| Druido | Guardiano delle radici | 2.6 | 2.8 | 2.9 | 75% | 352 |
| Bardo | Canto di guerra | 2.8 | 4.4 | 3.6 | 92% | 232 |
| Bardo | Ninna nanna | 2.7 | 4.2 | 3.4 | 92% | 280 |
| Bardo | Virtuoso | 2.6 | 6.9 | 3.4 | 91% | 367 |
| Emomante | Sovrano Cremisi | 3.4 | 5.3 | 4.1 | 100% | 201 |
| Emomante | Martire | 3.9 | 5.9 | 5.6 | 100% | 105 |
| Emomante | Custode Sanguigno | 3.2 | 5.2 | 4.0 | 85% | 328 |
| Tessitore di Anime | Collezionista | 2.6 | 2.8 | 3.4 | 100% | 125 |
| Tessitore di Anime | Posseduto | 3.0 | 3.8 | 4.7 | 96% | 264 |
| Tessitore di Anime | Evocatore degli Echi | 4.1 | 3.2 | 5.2 | 100% | 126 |
| Signore del Branco | Alfa | 4.5 | 4.2 | 5.8 | 53% | 2 |
| Signore del Branco | Muta di caccia | 3.8 | 3.8 | 4.6 | 59% | 2 |
| Signore del Branco | Custode delle bestie | 3.0 | 3.0 | 3.6 | 40% | 1 |
| Onironauta | Tessitore di illusioni | 3.8 | 4.1 | 4.9 | 37% | 41 |
| Onironauta | Incubo | 4.4 | 4.5 | 5.7 | 60% | 40 |
| Onironauta | Sognatore lucido | 3.1 | 3.5 | 4.2 | 52% | 53 |
| Burattinaio | Marionettista | 3.5 | 4.2 | 4.5 | 51% | 16 |
| Burattinaio | Ragnatela | 2.7 | 3.6 | 3.0 | 89% | 18 |
| Burattinaio | Regista | 2.9 | 3.5 | 3.5 | 89% | 23 |
| Forgiatore di Reliquie | Artificiere | 4.5 | 4.4 | 6.4 | 100% | -3 |
| Forgiatore di Reliquie | Runista | 4.7 | 5.4 | 6.2 | 100% | -11 |
| Forgiatore di Reliquie | Corazza viva | 3.5 | 3.9 | 4.6 | 44% | 2 |
| Architetto d’Ossa | Costruttore | 2.8 | 3.6 | 3.8 | 84% | 14 |
| Architetto d’Ossa | Colosso | 2.7 | 3.4 | 3.3 | 71% | 4 |
| Architetto d’Ossa | Osteomante | 4.0 | 4.2 | 5.3 | 98% | 0 |
| Cartografo del Vuoto | Viandante | 4.0 | 5.4 | 5.3 | 31% | 10 |
| Cartografo del Vuoto | Geometra | 3.6 | 4.5 | 5.1 | 86% | 10 |
| Cartografo del Vuoto | Fratturatore | 3.7 | 5.0 | 5.5 | 83% | 16 |

## What still makes classes alike (Valbruma, 2026-12-29)

Written down while the new enemies were tried with all 21 classes; nothing was rebalanced.
- All classes share the same backbone: open cracks, burst them at three, interrupt, step out. The new enemies ask for it at different moments (a raised shield, a song, a hammer in the ground), but the answer is the same key for everybody. What differs is keys 5, 6 and 7 and the resource.
- Classes that fight from afar have little reason to come close, and enemies rarely punish distance: only the hammer and the charge of the pack reach them.
- Alone, those who heal or protect others are only sturdier: nobody is there to be healed. The guards of the village do not take healing.
- In Valbruma a trade counts outside fights: thieves and rangers are noticed from less far, druids gather twice, necromancers, paladins and thieves have a story of their own. The other eighteen have only words.
- The group of the custom house costs most to the weaver, the necromancer, the emomancer, the barbarian and the ranger: following the advice they still lost 74 to 105 of life in all, the druid 0, the puppeteer 19.
