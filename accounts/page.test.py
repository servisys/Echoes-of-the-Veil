"""The site of public_web.py with a pretended export of the game, for page.test.cjs."""
import hashlib, json, os, runpy, struct, sys, shutil
from pathlib import Path
from tempfile import TemporaryDirectory

root = Path(__file__).resolve().parents[1]
sys.path.insert(0,str(root/'scripts'))
from stores import write
# A pack with one picture that the game asks for later.
NOTE = b'path="res://.godot/imported/a.webp-1.ctex"\n'
PACK = write(b'GDPC'+struct.pack('<IIII',3,4,7,2),[(name,hashlib.md5(data).digest(),0,data) for name,data in
    [('project.binary',b'x'),('a.webp.import',NOTE),('.godot/imported/a.webp-1.ctex',b'x')]])
with TemporaryDirectory() as there:
    there = Path(there)
    for name in ['scripts','accounts','assets']:
        (there/name).symlink_to(root/name)
    build = there/'build'
    build.mkdir()
    for suffix in ['js','wasm','pck','png','icon.png','apple-touch-icon.png','audio.worklet.js','audio.position.worklet.js']:
        (build/f'index.{suffix}').write_bytes(PACK if suffix=='pck' else b'x')
    (build/'phone.pck').write_bytes(PACK)
    (there/'stores.json').write_text(json.dumps({'one':['a.webp']}))
    (build/'index.html').write_text('''<!DOCTYPE html><html lang="en"><head>
<meta name="viewport" content="width=device-width, user-scalable=no, initial-scale=1.0"><style>
#status, #status-splash, #status-progress {
}
</style></head><body><p>gioco di prova</p><div id="status"><div></div>
</div><script>
const GODOT_THREADS_ENABLED = false;
const GODOT_CONFIG = {"executable":"index","args":[],"fileSizes":{"index.pck":1,"index.wasm":1}};
// A game that never finishes to arrive: only the page around it is looked at.
class Engine { init() { return new Promise(() => {}); } preloadFile() { return this.init(); } }
const engine = new Engine(GODOT_CONFIG);
engine.startGame({});
</script></body></html>''')
    # The script looks for the export beside itself, so it runs from here.
    copy = there/'run'
    copy.mkdir()
    for name in ['public_web.py','pieces.py','stores.py','desk.js','load.html']:
        shutil.copy(root/'scripts'/name,copy/name)
    sys.path.insert(0,str(copy))
    sys.argv = ['public_web.py',sys.argv[1]]
    os.environ['VEIL_VERSION'] = '0.1.364.1'
    sys.modules.pop('stores')
    runpy.run_path(str(copy/'public_web.py'),run_name='__main__')
