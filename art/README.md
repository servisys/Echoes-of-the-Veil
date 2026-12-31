# Art sources

Blender 5.3 (`bpy` module) scripts that build the characters, weapons and materials. Godot ignores this folder.
They expect the working copy in `/tmp/art`, a clone of dramatis3d in `/tmp/src/tonioloewald_dramatis3d`
and the npm package `rigcheck` unpacked in `/tmp/chk/npm/rc`.

1. `hero.py`, `herobake.py`, `pine.py`, `mira.py` model, dress and bake each character.
   `split.py` and `shoes.py` then cut the hero into equipment pieces and add staff, jewels and shoes.
   They need `hero.py` rerun as `hero_tag.blend` next to the baked `hero_onepiece.blend`.
2. `export.py <name> <objects> <clips>` writes the glb, `pack.sh <name>` the webp maps, `mira_images.py` hair, brows and eyes.
3. `tiles.py` writes the layered surface textures and paints them over (it needs only numpy and Pillow), `ambience.py` the ambient loop.
4. `beast.py` sculpts the fox and the wolf from blended round shapes and writes `beasts.glb` (needs `scikit-image`).

5. `kin.py` reshapes the smith's head into the five origins and writes `kin.glb`.

5a. `races.py` makes what the later peoples (from the orc on) carry besides their heads and writes `races.glb`. Their heads come from `visage.py` with `ONLY=` and their numbers, and `visage_pack.gd` adds them to `visage.res` without touching the others. A new people needs a row in every table that `tests/races.gd` lists, a shape and a paint in `kin.py`, a row of `OWN` in `visage.py`. After a change to `hair.py` alone, `HAIR=1` grows only the hair. It grows on a man's and a woman's skull; `visage.gd` (`swell`, `drawn`) leads it over the skull of each people when it is first worn, so no people needs hair of its own.

5b. `visage.py <makehuman-data-v1 package> <targets.npz> <visage.json>` makes the faces of man and woman for the five origins with their noses, mouths and eyes, and runs `hair.py`, which grows ten hairstyles and two beards lock by lock and paints `strands.webp`; then `godot --headless --path . -s art/visage_pack.gd -- <visage.json>` writes `visage.res`. It takes the shapes of the origins from `kin.py`. `tests/capture_visage.gd` shows them all.

5c. The peoples of today. `heads.py <makehuman-data-v1 package> <targets.npz> <h<people><sex>.json> <people>` (SEXES=0 or 1) sculpts a head with `peoples.py`, that of the Ferino with `feline.py` (a cat as a sum of round bodies, on which the net of the human face is laid): shape, skin, marks, tusks, and the neck, one with the head, which follows the body (`throats.npz`, the body round the neck as it was before `rags.py` left only its root). `manes.py <folder of the heads> - <out.json> <peoples>` models hair and beards in locks on those heads; `-1` makes the ten styles open to all, the tail, the mane and the ears of the Ferino. Where the hair begins, the last hairs lie on the skin one by one: the alpha of the colour says how many (`mane.gdshader`). Blue of `face_*_normal` is not a slope but how rough the skin is. `rags.py <body.npz> <out folder> <set>` makes bare bodies (`skin`, `lean`, `furred`) and the first clothes of each people. `visage_pack.gd` puts heads and hair in `visage.res`, any number of files at once. `hair.py` and the heads of `visage.py` are what came before; `heads.py` still reads the first half of `visage.py`. Every choice of the page of the looks, one line for each entry: `tests/capture_people_close.gd -- <people> <picture.png> page <sex>` (`brow` the beginning of the hair, `back` a cloak in movement); how far eyes, nose and mouth go is `PUSH` in `visage.gd`, the build `BULK`, the colours `FLESH` with the swatches in `SKINS`.

6. `calling.py` models and bakes the gear of the six classes and the bedroll of the human, and writes `calling.glb`. `calling.py preview` only renders them from behind.

6b. The clothes of the classes. `nude.py <makehuman-data-v1 package> <targets.npz>` lays a muscular bare body on the skeleton of the hero (needs `scipy`). `MAKEHUMAN=<makehuman-data-v1 package> garb.py` models about ninety pieces (`garb_parts.py`), bakes them and writes `garb.glb` (`garb_out.py`, about five minutes); `garb.py look <piece+piece>` only takes pictures. It needs the skulls that `visage.py` leaves in `/tmp/skull.npz`. `garb_maps.py` then writes the webp maps, and `garb.glb` goes from `/tmp/garb` to `assets/characters`. `weave.py` makes the cloth that repeats. `tests/capture_garb.gd` shows the classes, the faces and the hair.
6c. The first gear of the 21 classes. `forged.py <class> <folder of the generated pieces> <garb.glb> <output folder>` (half a minute, `bpy` and `scipy`) fits, lightens and rigs pieces generated from pictures, and writes a `.glb` of that name and its three pictures. The first six (`forged` is the warrior, then `thief`, `mage`, `warden`, `cleric`, `necro`) have a fit written for each piece; the others are a row of `PLAIN`: the script measures the piece and brings it to the shape of the body, and the row holds what it cannot guess (height of the belt and of the grip, how light, fur, holes to close). The generated pieces (files of about 12,000 triangles, see `assets/ASSETS.md`) are kept outside the repository. `tests/capture_forged.gd` shows a class in the origins, the things found on the road and the poses.

6d. The clothes of who found nothing yet. `linen.py <garb.glb> <output folder>` cuts a shirt, trousers and shoes on the body and writes `linen.glb` and its three pictures. Run it after `garb.py`. `tests/capture_forged.gd start` shows every class at the beginning, `road` one class as it finds things.

`tests/capture_sample.gd` takes the review screenshots.

## Wounds
`combat.py` poses the killing blows and falls on the hero's skeleton, `gore.py` cuts heads, arms and legs from the finished models and closes them with stumps, `gore_maps.py` draws the blood sheets and synthesises the wet sounds, the howl and the heartbeat. Run all three from `art/`.

## Music
`score.py [track]` writes the six pieces of `assets/music`. Every instrument is synthesised with numpy; `ffmpeg` packs the result. The site serves the files next to the game (`scripts/public_web.py`), the Web packs leave them out.

## Mounts
`ready.py FOLDER horse stag ram cat bones boar wolf pony bear moose bison rhino` makes the animals that carry a rider from ready models (authors and links in `assets/ASSETS.md`; the folder holds the downloaded `.glb` files, which are not in the repository). A new animal is one table: its size, where its joints are, read on the model as it is, and where they should be when both legs of a pair stand alike. The script finds the weights by heat, fits the saddle of the horse to the new back and prints the points a rider needs (`fleece` lays the blanket over a smoother body for long hair, `brush` parts a tail that lies against the legs), which stand in `KINDS` of `steed.gd`. The gaits are not clips: `steed.gd` places the hooves at every step. `skin.gdshader` draws hide and tack from pictures and gives each coat of `mounts.gd` its colours. `coats.py` draws the stripes and dapples of `coats.webp`. `whistle.py` synthesises the call. The heads on the page of the shop come from `tests/capture_portraits.gd`: run it again when a coat changes.

## Finer files for the installed game
The game installed on Windows can carry finer models and pictures than the page. The same scripts make them with `BIG=2` (pictures of twice the side) and `MORE=2` (about twice the triangles; leave it out for the models with animations inside, whose pictures alone are replaced, and for `calling.py`, `finds.py` and `wear.py`). `rich.py` collects the results and smooths the relief of the cloth, `scripts/rich_pack.sh <project copy> <folder>` checks that every file has the pieces, bones, clips and size of the one it stands for and lays it over a disposable copy. The finer files are kept in `rich/`, which Godot ignores and `git archive` leaves out: only `scripts/apps.sh windows` uses them, the page and the phones never get them.

## Clouds and followed light
`clouds.py` works out `assets/materials/clouds.webp` by itself (numpy, numba, scipy, pillow). For `bounce.webp` open `art/bounce.tscn` in a copy of the project without `art/.gdignore`, with `-- PIECES.json`: it writes down the pieces of the archive. Then `python art/bounce.py PIECES.json assets/materials/bounce.webp 700`, about half a minute. Both must be imported without the 3D detection (`detect_3d/compress_to=0`). The same holds for `boards.webp`, from `python art/boards.py assets/materials/boards.webp`.
