# Approved direction
1A Stylized semi-realistic gothic fantasy. 2A One large expandable region. 3B Shared world, parties of up to four, guilds and public events. 4B Five origins, six classes, discoverable hybrids and reversible curses. 5A Zero upfront spending. No deployment or external changes without permission.
Godot 4.7.2 Compatibility and GDScript for shared gameplay across Web, Android and iOS.

## 2026-12-13 • Visual direction
Use the supplied MMO screenshots as composition, colour and readability references for original assets. Start with a cooler green forest valley, warm armour trim and atmospheric blue distances. Keep a second tactical camera distance and touch-sized controls. Retain the stylized gothic themes of the spirit realm and abbey.

## 2026-12-25 • Classes
Asked by the owner: 21 starting classes, three paths each, 15 secret evolutions, secondary disciplines, the supernatural condition apart from the class, every class with a weapon blow, no merge into main without their word. This supersedes "six classes" in 4B.
Chosen while building, open to change: Custode became Ranger; a class is a text id beside the older number; two disciplines in use at a time; one evolution in use, free to change among those found; paths can be changed away from enemies; five roles, with three healers who fight beside Oreste; an art costs energy or the resource of the class, never both; evolutions already given by the island and the Cloister are the same ones and not copies.

## 2026-12-26 • Accounts
Asked by the owner: one login for all their games, on Entra (`docs/accesso/`); the game is played only with an account, decided by one setting; whoever has entered plays on without a network; long sessions renewed by playing; two accounts with one address are joined after a confirmation; nobody else has characters to bring over, so export and import by file are enough; the GitHub address will point to the new one once it is in production; production only with their word. This replaces entering directly with Google, Microsoft or GitHub, built the same day and never published.
Chosen while building, open to change: SQLite in one process, since the game goes on the owner's own server; sessions of 90 days; a way in counts as just proven for ten minutes; of two joined accounts one chooses whose characters stay, and the others can be taken back one by one for thirty days; deleting the account asks for a fresh proof; the site stops growing at 235 MB.

## 2026-12-26 • Accounts on Cloudflare
Asked by the owner in the evening, with a scheme already used elsewhere: Entra, a Worker and D1 in the European jurisdiction; sessions of 30 days, renewed by use, at most 180; an address used by another way in is an error and joins nothing; people can be blocked; everything under `/api`, `/auth` and `/riservato` is closed unless declared open; 120 requests a minute to `/auth` for each line. It replaces the SQLite process, the sessions of 90 days and the joining by address of the entry above. The rest of that entry stands.
Chosen while building, open to change: characters live in D1 too, a few kB each; joining two ways in stays possible from inside, with both proven, since the hidden address of Apple can never match.

## 2026-12-30 • Rules, talents and masters
Asked by the owner: rules of D&D for the characters, so that classes differ; talents of each class only, not the same line for all; new spells from a master, with ranks to study again after some levels. Dice and defence are worked out by the game and seen only in the record of the fight; abilities are distributed at creation with a suggested set; existing characters keep level and finds and get their points back.
Chosen while building, open to change: only the SRD 5.2.1 is used, with its attribution; an ability the player chooses never fails; the life of enemies grows with what the talents give (`CRAFT`); a master never stands within reach of a chest; the peal of the raid allows no saving roll; one point of talent a level, three trees of twenty points; free redistribution in a safe place; masters ask for crowns; ranks 7% each.

## 2026-12-30 • Forty levels
Asked by the owner: the last level is 40, reached in about 40 to 60 hours; characters that exist keep level and things.
Chosen while building, open to change: enemies teach something when they fall; a fight between equals lasts the same at every level past the eleventh; found things have a level; old characters may wake up some levels higher, never lower; the raid follows the hero from 20 to 40.
