"""Divide a prepared site between the page and the machine with the heavy files.
Usage: vps_split.py SITE https://FILES.HOST OUT

OUT/pagina is everything light, for the service that also answers /api. OUT/files
is what weighs, under names that change with the content: the page asks for it
there, so a new page never meets old files, nor the contrary."""
from hashlib import sha256
from json import dumps
from pathlib import Path
from shutil import copyfile, copytree
import re
import sys

site, base, out = Path(sys.argv[1]), sys.argv[2], Path(sys.argv[3])
assert re.fullmatch(r'https://[a-z0-9.-]+', base), base
page, files = out/'pagina', out/'files'
copytree(site, page)
files.mkdir()
far = {}
for file in sorted(page.glob('*.pck*')):
    assert re.fullmatch(r'veil-(phone-)?[0-9a-f]{16}\.pck\.\d+', file.name), file.name
    far[file.name] = file.name
wasm = sha256((page/'index.wasm').read_bytes()).hexdigest()[:16]
far['index.wasm'] = f'index-{wasm}.wasm'
assert len(far) >= 3, far
for name, new in far.items():
    copyfile(page/name, files/new)
    (page/name).unlink()
html = (page/'index.html').read_text()
assert html.count('<head>') == 1
# Before every other script: what they take for fetch is already this one.
html = html.replace('<head>', f'''<head><script>(() => {{
	const far = {dumps({name: f'{base}/{new}' for name, new in far.items()})}, plain = window.fetch.bind(window);
	window.fetch = (file,options) => plain(typeof file==='string' && Object.hasOwn(far,file) ? far[file] : file,options);
}})();</script>''')
(page/'index.html').write_text(html)
# The most that a Worker accepts for one file.
for file in page.rglob('*'):
    if file.is_file() and file.stat().st_size > 25 << 20:
        sys.exit(f'{file.relative_to(page)} is too large for the page')
for name, folder in [('pagina', page), ('files', files)]:
    print(f'{name}: {sum(f.stat().st_size for f in folder.rglob("*") if f.is_file())/1e6:.1f} MB')
