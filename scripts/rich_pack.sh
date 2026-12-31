#!/usr/bin/env bash
# Lays the finer models and pictures over a disposable copy of the project, for
# the game installed on a computer. The page and the phones never get them.
# Only the .glb and .webp change: names, import settings and code stay the same.
# usage: rich_pack.sh <project copy> <folder with characters/ and materials/>
set -euo pipefail
copy=$(cd "${1:?project copy}" && pwd) rich=$(cd "${2:?folder of the finer files}" && pwd)
[[ ! -e "$copy/.git" ]] || { echo 'Use a disposable copy, not the working tree' >&2; exit 2; }
python3 - "$copy/assets" "$rich" <<'PY'
import json, shutil, struct, sys
from pathlib import Path
old, new = map(Path, sys.argv[1:])

def look(path):
    """Pieces, bones, clips and boxes of a model: what the game relies on."""
    data = path.read_bytes()
    j = json.loads(data[20:20+struct.unpack('<I', data[12:16])[0]])
    box = lambda n, end: [v for p in j['meshes'][n['mesh']]['primitives'] for v in j['accessors'][p['attributes']['POSITION']][end]]
    pieces = {n['name']: box(n, 'min')+box(n, 'max') for n in j['nodes'] if 'mesh' in n}
    bones = [[j['nodes'][i]['name'] for i in s['joints']] for s in j.get('skins', [])]
    return pieces, bones, sorted(a['name'] for a in j.get('animations', []))

files = [f for f in sorted(new.rglob('*')) if f.is_file() and not f.name.startswith('.')]
assert files, 'Nothing to lay over'
for f in files:
    at = old/f.relative_to(new)
    assert f.suffix in ('.glb', '.webp') and at.is_file(), f'{f.name} stands for nothing in the game'
    if f.suffix == '.glb':
        a, b = look(at), look(f)
        assert set(a[0]) == set(b[0]) and a[1:] == b[1:], f'{f.name} has other pieces, bones or clips'
        far = [k for k in a[0] if max(abs(p-q) for p, q in zip(a[0][k], b[0][k])) > .03]
        assert not far, f'{f.name} has another size: {far[:3]}'
for f in files:
    shutil.copyfile(f, old/f.relative_to(new))
print(f'PASS {len(files)} finer files, {sum(f.stat().st_size for f in files)/1e6:.0f} MB')
PY
rm -rf "$copy/.godot/imported"
