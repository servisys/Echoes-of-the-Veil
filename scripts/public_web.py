"""Prepare the static public test site in a separate directory, without deploying it."""
from pathlib import Path
from shutil import copyfile
import sys
from hashlib import sha256

# Times every frame for the readout in gauge.gd: how long the game worked and
# how long the browser waited between two frames.
PROBE = '''window.veil = (() => {
	const next = window.requestAnimationFrame.bind(window), log = [];
	let last = 0, work = 0, sum = 0, top = 0, n = 0;
	window.requestAnimationFrame = f => next(t => {
		const start = performance.now(), gap = start-last;
		if (last && gap>45 && gap<3000) { log.push([start,gap,work]); if (log.length>4) log.shift(); }
		f(t);
		work = performance.now()-start; last = start; sum += work; top = Math.max(top,work); n++;
	});
	return { report() {
		const now = performance.now(), os = (navigator.userAgent.match(/OS (\\d+[_\\d]*)|Android \\d+/)||['?'])[0];
		const text = `Lavoro ${(sum/Math.max(1,n)).toFixed(1)} ms, massimo ${top.toFixed(0)} ms   •   versione VERSION, ${os.replace(/_/g,'.')}, ${innerWidth}x${innerHeight}x${devicePixelRatio}\\nScatti: `
			+ (log.map(([t,gap,w]) => `${((now-t)/1000).toFixed(0)} s fa ${gap.toFixed(0)} ms (lavoro ${w.toFixed(0)})`).join(', ')||'nessuno');
		sum = top = n = 0;
		return text;
	} };
})();
'''
# Asked once for each browser, above the game while it loads.
GATE = '''<div id="veil-age" role="dialog" aria-modal="true" aria-labelledby="veil-age-title">
<style>
#veil-age{position:fixed;inset:0;z-index:99;display:none;align-items:center;justify-content:center;background:radial-gradient(circle at 50% 38%,#2a1416,#0b090c 72%);color:#e9dcc6;font:17px/1.5 Georgia,'Times New Roman',serif;text-align:center;padding:max(12px,env(safe-area-inset-top)) 24px}
#veil-age>div{max-width:520px}
#veil-age .mark{display:inline-block;width:74px;height:74px;line-height:70px;border:3px solid #b3202a;border-radius:50%;color:#f3d9b0;font-size:31px;font-weight:bold;box-shadow:0 0 34px #7a0f1688}
#veil-age h1{font-size:23px;font-weight:normal;letter-spacing:.06em;margin:12px 0 6px;color:#ffdfaa}
#veil-age p{margin:0 0 18px}
#veil-age button{font:inherit;min-height:46px;padding:0 24px;margin:4px 6px;border-radius:4px;border:1px solid #8d6a3c;background:#1c1418;color:#e9dcc6;cursor:pointer}
#veil-age button.yes{background:#7c1620;border-color:#d08a58;color:#fff1da}
#veil-age button:focus-visible{outline:3px solid #ffdfaa;outline-offset:2px}
</style>
<div><span class="mark" aria-hidden="true">18+</span><h1 id="veil-age-title">Vietato ai minori di 18 anni</h1>
<p id="veil-age-text">Questo gioco mostra violenza esplicita, sangue e mutilazioni.</p>
<div id="veil-age-choice"><button class="yes" type="button">Ho almeno 18 anni</button><button class="no" type="button">Esci</button></div></div>
</div>
<script>
(() => {
	const gate = document.getElementById('veil-age'), key = 'veil-adult';
	let known = false;
	try { known = localStorage.getItem(key)==='1'; } catch (e) {}
	if (known) { gate.remove(); return; }
	gate.style.display = 'flex';
	let left = false;
	try { left = sessionStorage.getItem('veil-left')==='1'; sessionStorage.removeItem('veil-left'); } catch (e) {}
	if (left) {
		document.getElementById('veil-age-text').textContent = 'Il gioco è stato chiuso. Puoi chiudere questa pagina.';
		document.getElementById('veil-age-choice').remove();
		// Nothing below this point is read: the game never starts.
		window.stop();
		return;
	}
	// The keyboard must not reach the game underneath.
	const hold = e => { if (gate.isConnected && !gate.contains(e.target)) { e.stopPropagation(); e.preventDefault(); } };
	for (const kind of ['keydown','keyup']) window.addEventListener(kind,hold,true);
	gate.querySelector('.yes').onclick = () => {
		try { localStorage.setItem(key,'1'); } catch (e) {}
		for (const kind of ['keydown','keyup']) window.removeEventListener(kind,hold,true);
		gate.remove();
		document.getElementById('canvas')?.focus();
	};
	gate.querySelector('.no').onclick = () => {
		try { sessionStorage.setItem('veil-left','1'); location.reload(); } catch (e) { location.replace('about:blank'); }
	};
})();
</script>
'''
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
# Phones receive the same game with pictures their graphics chip can read
# without unpacking them, see phone_pack.sh.
phone = build/'phone.pck'
light = f'veil-phone-{sha256(phone.read_bytes()).hexdigest()[:16]}.pck'
copyfile(phone,out/light)
assert '"index.pck":' in html and '"executable":"index"' in html
html = html.replace('"index.pck":', f'"{pack}":').replace(
    '"executable":"index"', f'"executable":"index","mainPack":"{pack}"')
start = 'const engine = new Engine(GODOT_CONFIG);'
assert start in html
html = html.replace(start,PROBE.replace('VERSION',digest[:6])+f'''(() => {{
	const gl = document.createElement('canvas').getContext('webgl2');
	const etc = gl && gl.getExtension('WEBGL_compressed_texture_etc');
	const pocket = /iPhone|iPad|Android/.test(navigator.userAgent) || (gl && !gl.getExtension('WEBGL_compressed_texture_s3tc'));
	if (gl) {{ gl.getExtension('WEBGL_lose_context')?.loseContext(); }}
	if (etc && pocket) {{
		GODOT_CONFIG.mainPack = '{light}';
		GODOT_CONFIG.fileSizes['{light}'] = {phone.stat().st_size};
	}}
}})();
{start}''')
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
assert html.count('<body>')==1
html = html.replace('<body>','<body>'+GATE)
(out/'index.html').write_text(html)
(out/'.nojekyll').touch()
