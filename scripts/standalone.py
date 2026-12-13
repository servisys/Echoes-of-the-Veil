"""Bundle the single-threaded Godot export for a browser that can open local HTML."""
from pathlib import Path
import base64
import gzip

root = Path(__file__).resolve().parents[1] / 'build'
def encode(name, compress=False):
    data = (root/name).read_bytes()
    if compress:
        data = gzip.compress(data, 6, mtime=0)
    return base64.b64encode(data).decode()

page = (root/'index.html').read_text().replace('lang="en"', 'lang="it"')
for name in ['index.png','index.apple-touch-icon.png','index.icon.png']:
    page = page.replace('"'+name+'"','"data:image/png;base64,'+encode(name)+'"')
engine = (root/'index.js').read_text()
for suffix in ['.audio.worklet.js','.audio.position.worklet.js']:
    engine = engine.replace('`${loadPath}'+suffix+'`', '"data:text/javascript;base64,'+encode('index'+suffix)+'"')
resources = {name:encode(name, True) for name in ['index.wasm','index.pck']}
engine = engine.replace('return fetch(file).then(', 'return bundledFile(file).then(')
script = """<script>
async function bundledFile(file) {
 const name=file.split('/').pop();
 const resources=RESOURCES;
 const raw=Uint8Array.from(atob(resources[name]),c=>c.charCodeAt(0));
 const stream=new Blob([raw]).stream().pipeThrough(new DecompressionStream('gzip'));
 return new Response(stream,{headers:{'Content-Type':name.endsWith('.wasm')?'application/wasm':'application/octet-stream'}});
}
""".replace('RESOURCES',str(resources))
page = page.replace('<script src="index.js"></script>',script+engine.replace('</script>',r'<\/script>')+'</script>')
(root/'Echoes.html').write_text(page)
