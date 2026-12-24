"""Prepare the static public test site in a separate directory, without deploying it."""
from pathlib import Path
from shutil import copyfile
import sys
from hashlib import sha256

build = Path(__file__).resolve().parents[1] / 'build'
out = Path(sys.argv[1])
out.mkdir(parents=True,exist_ok=True)
for suffix in ['js','wasm','pck','png','icon.png','apple-touch-icon.png',
               'audio.worklet.js','audio.position.worklet.js']:
    name = 'index.' + suffix
    copyfile(build/name,out/name)
html = (build/'index.html').read_text()
assert 'const GODOT_THREADS_ENABLED = false;' in html
# Keep the stable Pages URL while invalidating cached game data.
digest = sha256((out/'index.pck').read_bytes()).hexdigest()
pack = f'veil-{digest[:16]}.pck'
(out/'index.pck').rename(out/pack)
assert '"index.pck":' in html and '"executable":"index"' in html
html = html.replace('"index.pck":', f'"{pack}":').replace(
    '"executable":"index"', f'"executable":"index","mainPack":"{pack}"')
# Let the picture reach under the notch. The interface keeps its own margins.
view = 'width=device-width, user-scalable=no, initial-scale=1.0'
assert view in html
html = html.replace(view,view+', viewport-fit=cover')
html = html.replace('lang="en"','lang="it"').replace('</head>', '''<meta name="robots" content="noindex,nofollow">
<meta name="mobile-web-app-capable" content="yes">
<meta name="apple-mobile-web-app-capable" content="yes">
<meta name="apple-mobile-web-app-status-bar-style" content="black-translucent">
<meta name="theme-color" content="#101522">
<style>
#status { background:#101522 }
#status-splash.fullsize--true { width:34vmin;height:34vmin;bottom:15% }
#status-progress { accent-color:#e6bd77;bottom:15%;width:min(360px,60%) }
#status::after { content:"ECHOES OF THE VEIL";position:absolute;bottom:24%;font:4vmin Georgia,serif;color:#ffdfaa;letter-spacing:.18em }
#status:has(#status-notice[style*="block"])::after { display:none }
@media(orientation:portrait){
 body::after {content:"Ruota il telefono per giocare in orizzontale";position:fixed;inset:0;
 display:grid;place-items:center;padding:12%;text-align:center;background:#101522;
 color:#ffdfaa;font:22px/1.5 Georgia,serif;z-index:5}
}
</style></head>''')
(out/'index.html').write_text(html)
(out/'.nojekyll').touch()
