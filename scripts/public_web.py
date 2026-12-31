"""Prepare the static public test site in a separate directory, without deploying it."""
from pathlib import Path
from shutil import copyfile
import os
import sys
from gzip import compress
from stores import divide
from hashlib import sha256
from html import escape
from base64 import b64encode
import re
from json import dumps, loads
from pieces import words

# Who may play. One word decides, here or in VEIL_ACCOUNT:
#   off       no accounts, as on GitHub Pages, which has no server
#   free      an account is offered, and one may play without
#   required  without an account one sees only the entrance
# See accounts/README.md.
ACCOUNT = os.environ.get('VEIL_ACCOUNT','off')
# The version of the game, the same number as its apps: every character saved
# says it, see newer() in heroes.gd.
VERSION = os.environ.get('VEIL_VERSION','')
assert re.fullmatch(r'\d+(\.\d+){1,3}',VERSION) or ACCOUNT=='off' and not VERSION, 'VEIL_VERSION: the version of the game, see scripts/version.sh'
# The one that vouches for the players: only the host, nothing secret.
ENTRA = os.environ.get('VEIL_ENTRA','https://layer3giochi.ciamlogin.com')
# Who answers for the data of the players, as the privacy notice names them, and
# the address to write to: the words of the owner. Emptied, there is no notice
# and the game with accounts is only for trials, with VEIL_TRIAL=1.
OWNER = os.environ.get('VEIL_OWNER','Layer3 S.r.l., Viale Grado 54, 33050 Pavia di Udine (UD)')
CONTACT = os.environ.get('VEIL_CONTACT','info@layertre.it')
# The day of the last change to accounts/page/privacy.html.
NOTICE = '30 dicembre 2026'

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
	return { version: 'VERSION', report() {
		const now = performance.now(), os = (navigator.userAgent.match(/OS (\\d+[_\\d]*)|Android \\d+/)||['?'])[0];
		const text = `Lavoro ${(sum/Math.max(1,n)).toFixed(1)} ms, massimo ${top.toFixed(0)} ms   •   versione VERSION, ${os.replace(/_/g,'.')}, ${innerWidth}x${innerHeight}x${devicePixelRatio}\\nScatti: `
			+ (window.veilDesk?.wrong ? `disegni persi ${veilDesk.wrong}, ` : '') + (log.map(([t,gap,w]) => `${((now-t)/1000).toFixed(0)} s fa ${gap.toFixed(0)} ms (lavoro ${w.toFixed(0)})`).join(', ')||'nessuno') + (window.veilLost?.report()||'');
		sum = top = n = 0;
		return text;
	} };
})();
'''
# Streams the music asked for by score.gd: two players that fade into each
# other. The gain goes through Web Audio because iOS ignores the volume of a
# player, and sound may start only after the first touch.
MUSIC = '''window.veilMusic = (() => {
	const decks = [], places = {};
	let sound = null, want = null, front = 0;
	function wake() {
		if (!sound) {
			const Sound = window.AudioContext || window.webkitAudioContext;
			if (!Sound) return;
			sound = new Sound();
			for (let i=0;i<2;i++) {
				const a = new Audio(), gain = sound.createGain();
				a.loop = true; a.preload = 'auto'; gain.gain.value = 0;
				sound.createMediaElementSource(a).connect(gain).connect(sound.destination);
				decks.push({a,gain,name:'',timer:0});
			}
		}
		if (sound.state!=='running') sound.resume().catch(() => {});
		if (want) change();
		// A phone lets a player start by itself only once a touch has started it.
		for (const d of decks) if (!d.free) {
			d.free = true;
			if (!d.name) { d.a.src = 'music/valle.mp3'; d.a.muted = true; d.a.play().then(() => { if (!d.name) d.a.pause(); d.a.muted = false; }).catch(() => { d.a.muted = false; d.free = false; }); }
		}
	}
	function fade(d,to,seconds) {
		const p = d.gain.gain, now = sound.currentTime;
		p.cancelScheduledValues(now); p.setValueAtTime(p.value,now); p.linearRampToValueAtTime(to,now+seconds);
		clearTimeout(d.timer);
		if (!to) d.timer = setTimeout(() => { if (d.name) places[d.name] = d.a.currentTime; d.a.pause(); },seconds*1000+80);
	}
	function start(d) { if (!document.hidden) d.a.play().catch(() => { d.free = false; }); }
	function change() {
		const [name,level,seconds] = want;
		if (!sound || !decks.length) return;
		if (decks[front].name!==name) {
			fade(decks[front],0,seconds);
			front = 1-front;
			const d = decks[front];
			if (d.name!==name) {
				if (d.name) places[d.name] = d.a.currentTime;
				d.name = name; d.a.muted = false; d.a.src = `music/${name}.mp3`;
				// A place takes up its music where it left it, a fight starts again.
				const at = places[name];
				if (at && name!=='scontro' && name!=='re') d.a.addEventListener('loadedmetadata',() => { d.a.currentTime = at; },{once:true});
			}
		}
		const d = decks[front];
		if (level) start(d);
		fade(d,level,seconds);
	}
	for (const kind of ['pointerup','touchend','keydown','click']) window.addEventListener(kind,() => {
		if (!sound || sound.state!=='running' || decks.some(d => !d.free)) wake();
	},{capture:true,passive:true});
	document.addEventListener('visibilitychange',() => {
		if (!sound) return;
		if (document.hidden) for (const d of decks) d.a.pause();
		else { sound.resume().catch(() => {}); if (want && want[1]) start(decks[front]); }
	});
	return { decks, play(name,level,seconds) { want = [name,level,seconds]; change(); } };
})();
'''
# Real fields for a name or a file, above the game: a phone opens its keyboard
# and its file list only for these. Used by roster.gd.
DIALOG = '''<style>
#veil-dialog{position:fixed;inset:0;z-index:90;display:flex;align-items:flex-start;justify-content:center;background:#0b090cd9;color:#e9dcc6;font:17px/1.4 Georgia,'Times New Roman',serif;text-align:center;padding:max(14px,env(safe-area-inset-top)) 24px}
#veil-dialog form{width:min(460px,100%);background:#1a1513;border:1px solid #8d6a3c;border-radius:4px;padding:16px}
#veil-dialog label{display:block;margin:0 0 12px;color:#ffdfaa}
#veil-dialog input{font:18px Georgia,serif;width:100%;box-sizing:border-box;padding:10px;background:#0d0a0d;color:#fff1da;border:1px solid #8d6a3c;border-radius:4px}
#veil-dialog button{font:inherit;min-height:46px;padding:0 22px;margin:12px 6px 0;border-radius:4px;border:1px solid #8d6a3c;background:#1c1418;color:#e9dcc6}
#veil-dialog button.yes{background:#7c1620;border-color:#d08a58;color:#fff1da}
</style>
<script>
window.veilDialog = (() => {
	function show(title,input,confirm,done) {
		document.getElementById('veil-dialog')?.remove();
		const back = document.createElement('div'), form = document.createElement('form'), label = document.createElement('label');
		back.id = 'veil-dialog';
		back.setAttribute('role','dialog'); back.setAttribute('aria-modal','true');
		label.textContent = title;
		if (input) { input.id = 'veil-field'; label.htmlFor = input.id; }
		const yes = document.createElement('button'), no = document.createElement('button');
		yes.type = 'submit'; yes.className = 'yes'; yes.textContent = confirm;
		no.type = 'button'; no.textContent = 'Annulla';
		const close = () => { back.remove(); document.getElementById('canvas')?.focus(); };
		no.onclick = () => { close(); done(null); };
		back.onkeydown = e => { if (e.key==='Escape') no.onclick(); };
		form.onsubmit = e => { e.preventDefault(); done(input,close); };
		form.append(label,...(input ? [input] : []),no,yes); back.append(form); document.body.append(back);
		(input||yes).focus();
	}
	return {
		ask(title,value,max,callback) {
			const input = document.createElement('input');
			input.type = 'text'; input.maxLength = max; input.value = value; input.autocomplete = 'off'; input.spellcheck = false;
			show(title,input,'Conferma',(field,close) => { if (!field) return callback(null); close(); callback(field.value); });
			input.select();
		},
		open(callback) {
			const input = document.createElement('input');
			input.type = 'file'; input.accept = '.json,application/json';
			show('Scegli il file del personaggio',input,'Importa',async (field,close) => {
				if (!field) return callback(null);
				const file = field.files[0];
				if (!file) return;
				const text = file.size<=200000 ? await file.text().catch(() => '') : '';
				close(); callback(text);
			});
		},
		save(name,text) {
			const file = new File([text],name,{type:'application/json'});
			const share = /iPhone|iPad|Android/.test(navigator.userAgent) && navigator.canShare?.({files:[file]});
			show('Il file contiene il personaggio. Aprilo sull’altro dispositivo con «Importa da un file».',null,share ? 'Condividi o salva' : 'Scarica il file',async (_,close) => {
				if (!close) return;
				if (share) {
					try { await navigator.share({files:[file]}); return close(); }
					catch (e) { if (e.name==='AbortError') return close(); }
				}
				const a = document.createElement('a');
				a.href = URL.createObjectURL(file); a.download = name;
				document.body.append(a); a.click(); a.remove();
				setTimeout(() => URL.revokeObjectURL(a.href),60000);
				close();
			});
		}
	};
})();
// Ask the browser not to drop the saves when it needs room.
navigator.storage?.persist?.().catch(() => {});
</script>
'''
# The whole screen on Android: the bars of the browser and of the system go away
# at the first touch, and come back if the player asks for them. Whoever leaves
# it is not pulled in again; the choice in the options is kept. iPhones do not
# offer this to a page. Used by glass.gd.
FULL = '''<script>
window.veilFull = (() => {
	const root = document.documentElement, key = 'veil-full', phone = /Android/.test(navigator.userAgent);
	const can = () => !!(document.fullscreenEnabled && root.requestFullscreen);
	let kept = null, tried = false;
	try { kept = localStorage.getItem(key); } catch (e) {}
	const enter = () => root.requestFullscreen({navigationUI:'hide'}).then(() => screen.orientation?.lock?.('landscape').catch(() => {})).catch(() => { tried = false; });
	const first = () => {
		if (tried || document.fullscreenElement || !phone || kept==='0' || !can() || matchMedia('(display-mode: fullscreen)').matches) return;
		tried = true;
		enter();
	};
	for (const kind of ['touchend','click']) window.addEventListener(kind,first,{capture:true,passive:true});
	return {
		can,
		on() { return !!document.fullscreenElement; },
		turn() {
			tried = true;
			const want = !document.fullscreenElement;
			try { localStorage.setItem(key,want ? '1' : '0'); } catch (e) {}
			kept = want ? '1' : '0';
			if (want) enter(); else document.exitFullscreen().catch(() => {});
		}
	};
})();
</script>
'''
# Ctrl is the dodge and W walks: together they close the tab, and a page cannot
# take that shortcut away from the browser. With Ctrl held the page asks first.
KEYS = '''<script>
(() => {
	let held = false;
	for (const kind of ['keydown','keyup']) window.addEventListener(kind,e => { held = e.ctrlKey; },{capture:true,passive:true});
	for (const kind of ['pointerdown','pointermove']) window.addEventListener(kind,e => { held = e.ctrlKey; },{capture:true,passive:true});
	window.addEventListener('blur',() => { held = false; });
	window.addEventListener('beforeunload',e => {
		if (!held) return;
		held = false;
		e.preventDefault();
		e.returnValue = true;
	});
})();
</script>
'''
# A phone may take the graphics away from a page at any time: little memory, a
# change of app, a locked screen. The engine cannot take them back, it only
# shows an alert. Here the game saves (world.gd gives veilLost.save), the page
# opens again by itself and the game goes back to the same character without
# passing by the list. What happened is kept for the readout and for
# quality.gd, which asks less of a phone where it happened lately.
LOST = '''<style>
#veil-lost{position:fixed;inset:0;z-index:95;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:18px;background:#101522;color:#ffdfaa;font:20px/1.5 Georgia,'Times New Roman',serif;text-align:center;padding:24px}
#veil-lost button{font:inherit;min-height:46px;padding:0 24px;border-radius:4px;border:1px solid #d08a58;background:#7c1620;color:#fff1da}
</style>
<script>
window.veilLost = (() => {
	const key = 'veil-lost', born = Date.now();
	let turned = 0, gone = false, log = [], back = false;
	try { const kept = JSON.parse(localStorage.getItem(key)); if (Array.isArray(kept)) log = kept.filter(e => e && Number.isFinite(e.at)); } catch (e) {}
	try { back = sessionStorage.getItem('veil-back')==='1'; sessionStorage.removeItem('veil-back'); } catch (e) {}
	document.addEventListener('visibilitychange',() => { turned = Date.now(); });
	// For a week the interface too is drawn with fewer points: at three for each
	// point of the page its pictures take a third of the memory of the chip.
	if (log.length && Date.now()-log.at(-1).at<7*864e5 && /iPhone|iPad|Android/.test(navigator.userAgent) && devicePixelRatio>2)
		Object.defineProperty(window,'devicePixelRatio',{configurable:true,get:() => 2});
	const api = {
		// The game opens again after a loss: straight to the character.
		back,
		// Days since the last loss on this device.
		days() { return log.length ? (Date.now()-log.at(-1).at)/864e5 : 999; },
		report() {
			const e = log.at(-1);
			return e ? `\\nGrafica persa ${log.length} volte, l’ultima ${new Date(e.at).toLocaleString('it')} dopo ${e.minutes} min` + (e.hidden ? ', a schermo nascosto' : e.returned<60 ? `, ${e.returned} s dopo il ritorno al gioco` : ', mentre si giocava') + `, gradino ${e.step}, ${e.memory} MB` + (e.at_ ? `, in ${e.at_.join(' ')}${e.fight ? ' durante uno scontro' : ''}` : '') + (e.version ? `, versione ${e.version}` : '') : '';
		},
		// Set by the game.
		save: null, now: '{}'
	};
	function again() {
		try { sessionStorage.setItem('veil-back','1'); } catch (e) {}
		location.reload();
	}
	window.addEventListener('webglcontextlost',event => {
		if (event.target?.id!=='canvas') return;
		// Neither the alert of the engine nor a second round.
		event.stopImmediatePropagation(); event.preventDefault();
		if (gone) return;
		gone = true;
		const now = Date.now(), before = log.at(-1);
		let state = {};
		try { api.save?.(); state = JSON.parse(api.now); } catch (e) {}
		log.push({at:now,minutes:Math.round((now-born)/60000),hidden:document.hidden,returned:turned ? Math.round((now-turned)/1000) : 9999,step:state.step??'?',memory:state.memory??'?',at_:state.at,fight:state.fight,version:window.veil?.version});
		log = log.slice(-5);
		try { localStorage.setItem(key,JSON.stringify(log)); } catch (e) {}
		const page = document.createElement('div'), text = document.createElement('p');
		page.id = 'veil-lost'; page.setAttribute('role','alert');
		text.textContent = 'Il telefono ha chiuso la grafica del gioco. Il viaggio è salvato: riparto da qui…';
		page.append(text); document.body.append(page);
		// Twice within two minutes: opening again by itself could go on for ever.
		if (before && now-before.at<120000) {
			text.textContent = 'Il telefono ha chiuso di nuovo la grafica del gioco. Il viaggio è salvato. Chiudi le altre app e poi riprendi.';
			const button = document.createElement('button');
			button.type = 'button'; button.textContent = 'Riprendi'; button.onclick = again;
			page.append(button);
			return;
		}
		// The browser needs a moment to write the save. A page that is not on
		// the screen waits until it is.
		setTimeout(() => {
			if (!document.hidden) return again();
			document.addEventListener('visibilitychange',() => { if (!document.hidden) again(); });
		},1500);
	},true);
	return api;
})();
</script>
'''
# Asked once for each browser, above the game while it loads.
GATE = '''<div id="veil-age" role="dialog" aria-modal="true" aria-labelledby="veil-age-title">
<style>
#veil-age{position:fixed;inset:0;z-index:99;display:none;align-items:center;justify-content:center;background:radial-gradient(circle at 50% 38%,#2a1416,#0b090c 72%);color:#e9dcc6;font:17px/1.5 Georgia,'Times New Roman',serif;text-align:center;padding:max(12px,env(safe-area-inset-top)) 24px}
#veil-age>div{max-width:520px}
#veil-age .mark{display:inline-block;width:74px;height:74px;line-height:70px;border:3px solid #b3202a;border-radius:50%;color:#f3d9b0;font-size:31px;font-weight:bold;box-shadow:0 0 34px #7a0f1688}
#veil-age h1{font-size:23px;font-weight:normal;letter-spacing:.06em;margin:12px 0 6px;color:#ffdfaa}
#veil-age p{margin:0 0 18px}
#veil-age #veil-age-load{margin:12px 0 0;min-height:1.5em;font-size:15px;color:#b9ab95}
#veil-age button{font:inherit;min-height:46px;padding:0 24px;margin:4px 6px;border-radius:4px;border:1px solid #8d6a3c;background:#1c1418;color:#e9dcc6;cursor:pointer}
#veil-age button.yes{background:#7c1620;border-color:#d08a58;color:#fff1da}
#veil-age button:focus-visible{outline:3px solid #ffdfaa;outline-offset:2px}
</style>
<div><span class="mark" aria-hidden="true">18+</span><h1 id="veil-age-title">Vietato ai minori di 18 anni</h1>
<p id="veil-age-text">Questo gioco mostra violenza esplicita, sangue e mutilazioni.</p>
<div id="veil-age-choice"><button class="yes" type="button">Ho almeno 18 anni</button><button class="no" type="button">Esci</button></div><p id="veil-age-load"></p></div>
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
		document.getElementById('veil-age-load').remove();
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
# GitHub refuses a file above 100 MiB, so the packs travel in parts. The engine
# asks for one file as before and receives the parts one after the other. It
# would wait for ever if a download broke or stood still, so what is missing is
# asked again here, from where it stopped, the program of the engine included.
# FILES has the address and the size of each part. The pack for phones travels
# compressed, a quarter less to download, and is opened here on its way.
# What has arrived is also laid on a shelf of the browser (Cache API), because
# its usual cache may refuse files this large or drop them: a page that opens
# again, above all after the phone took the graphics away, finds the game there.
# The mark of a part changes with its content; the parts of older versions leave
# before new ones come in. Without the shelf, or without room, it only downloads.
PARTS = '''(() => {
	const files = FILES, plain = window.fetch.bind(window), TRIES = 4, STILL = 20000;
	const place = mark => new URL('kept/'+mark,location.href.split(/[?#]/)[0]).href;
	// A browser that does not answer must not hold the game.
	const soon = job => Promise.race([job,new Promise((_,no) => setTimeout(() => no(new Error('the shelf does not answer')),8000))]);
	let shelf = soon((async () => window.caches ? await caches.open('veil-game') : null)()).catch(() => null), tidy = null;
	async function take(mark,size) {
		try {
			const kept = await soon((await shelf)?.match(place(mark)));
			if (!kept) return null;
			const data = new Uint8Array(await soon(kept.arrayBuffer()));
			return data.length===size ? data : null;
		} catch (e) { return null; }
	}
	async function lay(mark,pieces) {
		const on = await shelf;
		if (!on) return;
		try {
			tidy ??= (async () => {
				const mine = new Set(Object.values(files).flat().map(part => place(part[2])));
				for (const old of await on.keys()) if (!mine.has(old.url)) await on.delete(old);
			})();
			await soon(tidy);
			await soon(on.put(place(mark),new Response(new Blob(pieces))));
		} catch (e) {
			// No room, or not allowed: the game goes on without.
			console.warn('veil: nothing kept',String(e));
			shelf = Promise.resolve(null);
		}
	}
	async function* read(parts,options) {
		for (const [url,size,mark] of parts) {
			const kept = await take(mark,size);
			if (kept) { veilLoad.add(size,true); yield kept; continue; }
			const pieces = [];
			let given = 0, turn = 0;
			while (given<size) {
				const cut = new AbortController(), before = given;
				let timer = 0;
				// Twenty seconds without a byte: the connection is dead.
				const live = job => { timer = setTimeout(() => cut.abort(),STILL); return job.finally(() => clearTimeout(timer)); };
				try {
					// Only the rest, where the server can. The program travels
					// compressed, and there a place in the file means nothing. Every
					// other time the whole, in case a proxy refuses the question.
					const rest = given && turn%2 && !url.endsWith('.wasm') ? {headers:{Range:`bytes=${given}-`}} : {};
					const reply = await live(plain(url,{...options,...rest,signal:cut.signal}));
					if (reply.status===404 || reply.status===410) {
						veilLoad.stale();
						throw Object.assign(new Error(`${url}: ${reply.status}`),{lost:true});
					}
					if (!reply.ok) throw new Error(`${url}: ${reply.status}`);
					const reader = reply.body.getReader();
					let skip = reply.status===206 ? 0 : given;
					for (;;) {
						const {done,value} = await live(reader.read());
						if (done) break;
						const fresh = value.subarray(Math.min(skip,value.length));
						skip -= value.length-fresh.length;
						if (!fresh.length) continue;
						given += fresh.length;
						if (given>size) { cut.abort(); throw Object.assign(new Error(`${url} has the wrong size`),{lost:true}); }
						veilLoad.add(fresh.length);
						pieces.push(fresh.slice());
						yield fresh;
					}
					if (given<size) throw new Error(`${url} was cut short`);
				} catch (e) {
					if (e.lost) throw e;
					cut.abort();
					veilLoad.again();
					turn = given>before ? 1 : turn+1;
					if (turn>=TRIES) { await veilLoad.stuck(); turn = 0; }
					else await new Promise(next => setTimeout(next,1000*turn));
				}
			}
			await lay(mark,pieces);
		}
	}
	window.fetch = async (file,options) => {
		if (typeof file!=='string' || !Object.hasOwn(files,file)) return plain(file,options);
		const parts = read(files[file],options);
		const stream = new ReadableStream({
			async pull(out) {
				try {
					const {done,value} = await parts.next();
					if (done) out.close(); else out.enqueue(value);
				} catch (e) {
					// The engine does not notice a broken stream: say it on the page.
					veilLoad.fail(e);
					out.error(e);
				}
			},
			cancel() { return parts.return(); }
		});
		return new Response(file.startsWith('veil-phone-') ? stream.pipeThrough(new DecompressionStream('gzip')) : stream);
	};
})();
'''
# The way between the game and the entrance, before anything is downloaded.
# Who has entered once goes straight in, with or without a network. The game
# asks for the rest, see cloud.gd.
DOOR = '''<script>
window.veilAccount = (() => {
	const key = 'veil-player', late = 'veil-unsaved', required = REQUIRED;
	let player = '';
	try { player = localStorage.getItem(key) || ''; } catch (e) {}
	if (!/^[0-9a-f-]{36}$/.test(player)) player = '';
	const leave = why => location.assign('accesso/'+(why ? '?'+why : ''));
	if (required && !player) { window.stop(); location.replace('accesso/'); }
	return {
		who() { return player; },
		leave(why) { leave(why); },
		// Whether something here has not reached the account yet.
		unsaved(yes) { try { yes ? localStorage.setItem(late,'1') : localStorage.removeItem(late); } catch (e) {} }
	};
})();
</script>
'''
# The installed games that the entrance offers: a folder with the files that
# scripts/apps.sh makes, and the address where they will be found.
APPS = os.environ.get('VEIL_APPS','')
APPS_AT = os.environ.get('VEIL_APPS_AT','')
# What is online now, for whoever starts an older version: the page below, and
# the installed games through renew.gd. It goes out with the page, so after the
# installers it names.
def newest(like):
    """The latest installer of one kind: its version and its file, or None."""
    found = [(tuple(map(int,m[1].split('.'))),m[1],f) for f in (Path(APPS).iterdir() if APPS else [])
             if (m := re.fullmatch(r'Echoes-of-the-Veil-(\d+(?:\.\d+)+)-'+like,f.name))]
    return max(found)[1:] if found else None
def apps():
    """The newest version of each app. The apps believe only the signed words,
    written by scripts/pieces.py; the rest is for those up to 0.1.362.627."""
    all_ = {}
    for key,like in [('windows',r'windows\.exe'),('android',r'android\.apk')]:
        if found := newest(like):
            version,file = found
            signed = words(file.with_name(f'Echoes-of-the-Veil-{version}-{key}.pezzi'))
            told = loads(signed['testo'])
            digest = sha256(file.read_bytes()).hexdigest()
            assert (told['tipo'],told['versione'],told['installatore']['sha256'])==(key,version,digest), f'{file.name} is not the one that was signed'
            # The address of the pieces is for scripts/pc/build.sh: the apps know the signed name.
            all_[key] = {'versione':version,'file':f'{APPS_AT}/{file.name}','pezzi':f'{APPS_AT}/{told["pezzi"]["nome"]}','peso':file.stat().st_size,'sha256':digest,**signed}
    return all_
# A browser may open the page it kept, above all from an icon on the Home
# Screen. Asked while the game loads, without waiting: an old page takes the new
# one and starts again, once for each version, so that it can never go round.
FRESH = '''<script>
(() => {
	const key = 'veil-renewed', limit = new AbortController(), tried = sessionStorage.getItem(key) || '';
	setTimeout(() => limit.abort(),8000);
	fetch('versione.json',{cache:'no-store',signal:limit.signal}).then(reply => reply.ok ? reply.json() : null).then(async now => {
		if (!/^[0-9a-f]{16}$/.test(now?.pagina) || now.pagina==='PAGE-ID' || tried.includes(now.pagina)) return;
		sessionStorage.setItem(key,tried+' '+now.pagina);
		await Promise.all([location.href.split('#')[0],'index.js'].map(file => fetch(file,{cache:'reload',signal:limit.signal})));
		location.reload();
	}).catch(() => {});
})();
</script>
'''
def places():
    """One box for each kind of device: the file to take, or how to do without."""
    own = 'Premi Entra nell’app: si apre questa pagina, confermi il codice e giochi con gli stessi personaggi.'
    boxes = []
    for key,name,like,text in [
        ('windows','Windows',r'windows\.exe','Windows può avvisare che il file non è firmato: Ulteriori informazioni, poi Esegui comunque. '+own),
        ('android','Android',r'android\.apk','Apri il file scaricato e consenti l’installazione da questa fonte. '+own)]:
        if found := newest(like):
            version,file = found
            assert re.fullmatch(r'https://[a-z0-9.-]+(/[a-z0-9-]+)*',APPS_AT), 'VEIL_APPS needs VEIL_APPS_AT'
            boxes.append((key,name,text,f'<a class="get" href="{APPS_AT}/{file.name}">Scarica per {name} • {file.stat().st_size/1e6:.0f} MB</a>',f'{"Versione di prova" if os.environ.get("VEIL_TRIAL")=="1" else "Versione"} {version}. '))
    home = 'L’app non c’è ancora, ma si installa dal browser e usa il tuo account. '
    boxes += [('iphone','iPhone e iPad',home+'Entra da Safari, poi tocca Condividi e Aggiungi alla schermata Home.','',''),
              ('mac','Mac',home+'Entra da Safari, poi scegli File e Aggiungi al Dock.','','')]
    return ''.join(f'<article class="place" id="{key}"><h3>{name}</h3><p>{version}{text}</p>{link}</article>' for key,name,text,link,version in boxes)
# Starts the engine in place of the page of Godot, which says nothing while the
# game prepares itself and shows its errors in English or not at all.
START = '''if (veilLoad.able(GODOT_CONFIG.mainPack.startsWith('veil-phone-'))) (async () => {
	const pack = GODOT_CONFIG.mainPack, sizes = GODOT_CONFIG.fileSizes;
	veilLoad.start(sizes['index.wasm']+sizes[pack]);
	await Promise.all([engine.init(GODOT_CONFIG.executable),engine.preloadFile(pack,pack)]);
	await veilLoad.begin();
	// What the game asks for later, see stores.gd: opened here, laid where the
	// engine finds it, then the game is told.
	const stores = STORES[pack];
	window.veilStore = async (name,place,told) => {
		for (let turn = 1; turn<=4; turn++) {
			try {
				const reply = await fetch(`${stores[name]}.pck.0`,{signal:AbortSignal.timeout(90000)});
				if (!reply.ok) throw new Error(`${name}: ${reply.status}`);
				const whole = await new Response(reply.body.pipeThrough(new DecompressionStream('gzip'))).arrayBuffer();
				engine.copyToFS(place,whole);
				return told(name,true);
			} catch (e) {
				console.warn('veil: store',name,String(e));
				await new Promise(next => setTimeout(next,2000*turn));
			}
		}
		told(name,false);
	};
	await engine.start({args:['--main-pack',pack,...GODOT_CONFIG.args]});
	veilLoad.running();
})().catch(veilLoad.fail);
'''
# Small enough for the shelf above to take one at a time without much memory.
PART = 16 << 20
LIMIT = 95 << 20
# What GitHub Pages takes for a whole site.
PAGES = 1e9

def split(pack):
    """Replace a pack with its numbered parts and return their sizes."""
    data = pack.read_bytes()
    parts = [data[i:i+PART] for i in range(0,len(data),PART)]
    for i,part in enumerate(parts):
        pack.with_name(f'{pack.name}.{i}').write_bytes(part)
    pack.unlink()
    return [len(part) for part in parts]

build = Path(__file__).resolve().parents[1] / 'build'
out = Path(sys.argv[1])
out.mkdir(parents=True,exist_ok=True)
for suffix in ['js','wasm','pck','png','icon.png','apple-touch-icon.png',
               'audio.worklet.js','audio.position.worklet.js']:
    name = 'index.' + suffix
    copyfile(build/name,out/name)
songs = build.parent/'assets/music'
(out/'music').mkdir(exist_ok=True)
for song in songs.glob('*.mp3'):
    copyfile(song,out/'music'/song.name)
html = (build/'index.html').read_text()
assert 'const GODOT_THREADS_ENABLED = false;' in html
# Keep the stable Pages URL while invalidating cached game data.
# What the game asks for only when it needs it leaves the packs here.
def store(name,data):
    small = compress(data,9,mtime=0)
    title = f'veil-{name}{sha256(small).hexdigest()[:16]}'
    (out/f'{title}.pck.0').write_bytes(small)
    return title
whole,apart = divide((out/'index.pck').read_bytes())
(out/'index.pck').write_bytes(whole)
stores = [{name:store('',data) for name,data in apart.items()}]
digest = sha256(whole).hexdigest()
pack = f'veil-{digest[:16]}.pck'
(out/'index.pck').rename(out/pack)
# Phones receive the same game with pictures their graphics chip can read
# without unpacking them, see phone_pack.sh.
phone = build/'phone.pck'
# The name is that of the bytes that travel: another zlib may press the same
# pack differently, and what has a name online never changes.
whole,apart = divide(phone.read_bytes())
stores.append({name:store('phone-',data) for name,data in apart.items()})
pressed = compress(whole,9,mtime=0)
light = f'veil-phone-{sha256(pressed).hexdigest()[:16]}.pck'
(out/light).write_bytes(pressed)
files = {name:[(f'{name}.{i}',size,f'{name}.{i}') for i,size in enumerate(split(out/name))] for name in (pack,light)}
files['index.wasm'] = [('index.wasm',(out/'index.wasm').stat().st_size,f"index-{sha256((out/'index.wasm').read_bytes()).hexdigest()[:16]}.wasm")]
assert '"index.pck":' in html and '"executable":"index"' in html
html = re.sub(r'"index\.pck":\d+',f'"{pack}":{sum(size for _,size,_ in files[pack])}',html).replace(
    '"executable":"index"', f'"executable":"index","mainPack":"{pack}"')
# Computers only: two costly habits of the engine where Direct3D draws.
desk = Path(__file__).with_name('desk.js').read_text()
start = 'const engine = new Engine(GODOT_CONFIG);'
assert start in html
html = html.replace(start,f'window.veilVersion={dumps(VERSION)};\n'+PROBE.replace('VERSION',digest[:6])+MUSIC+PARTS.replace('FILES',dumps(files))+f'''(() => {{
	const gl = document.createElement('canvas').getContext('webgl2');
	const etc = gl && gl.getExtension('WEBGL_compressed_texture_etc');
	const pocket = /iPhone|iPad|Android/.test(navigator.userAgent) || (gl && !gl.getExtension('WEBGL_compressed_texture_s3tc'));
	if (gl) {{ gl.getExtension('WEBGL_lose_context')?.loseContext(); }}
	if (!pocket) {{
{desk}
	}}
	if (etc && pocket) {{
		GODOT_CONFIG.mainPack = '{light}';
		GODOT_CONFIG.fileSizes['{light}'] = {sum(size for _,size,_ in files[light])};
	}}
}})();
{start}''')
# From here the page of Godot is replaced: its way to start and what it shows.
first, last = html.index(start)+len(start), html.rindex('</script>')
assert 'engine.startGame({' in html[first:last]
html = html[:first]+'\n'+START.replace('STORES',dumps(dict(zip((pack,light),stores))))+html[last:]
html, found = re.subn(r'<div id="status">.*?</div>\s*</div>','',html,flags=re.S)
assert found==1
html, found = re.subn(r'#status, #status-splash, #status-progress \{.*?(?=</style>)','',html,count=1,flags=re.S)
assert found==1
html = html.replace('Your browser does not support JavaScript.','Per giocare serve JavaScript: attivalo nelle impostazioni del browser e ricarica la pagina.')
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
@media(orientation:portrait){
 body::after {content:"Ruota il telefono per giocare in orizzontale.\\A Se lo schermo non gira, togli il blocco della rotazione.";white-space:pre-line;position:fixed;inset:0;
 display:grid;place-items:center;padding:12%;text-align:center;background:#101522;
 color:#ffdfaa;font:22px/1.5 Georgia,serif;z-index:5}
}
</style></head>''')
assert html.count('<body>')==1
assert ACCOUNT in ('off','free','required'), ACCOUNT
account = ''
if ACCOUNT!='off':
    notice = bool(OWNER and CONTACT)
    if not notice and os.environ.get('VEIL_TRIAL')!='1':
        sys.exit('The game with accounts does not open to the public without a privacy notice: set VEIL_OWNER and VEIL_CONTACT')
    account = DOOR.replace('REQUIRED',dumps(ACCOUNT=='required'))
    entrance = out/'accesso'
    entrance.mkdir(exist_ok=True)
    page = build.parent/'accounts/page'
    # The door for the accounts of companies is there when the service has it.
    WORK = 'https://login.microsoftonline.com' if os.environ.get('VEIL_WORK') or re.search(r'"WORK_CLIENT": "[0-9a-f-]{36}"',(build.parent/'accounts/wrangler.jsonc').read_text()) else ''
    for file in page.iterdir():
        if file.name!='privacy.html':
            copyfile(file,entrance/file.name)
    if notice:
        assert re.fullmatch(r'[^@\s<>"?&]+@[a-z0-9.-]+',CONTACT), 'VEIL_CONTACT is an e-mail address'
        letter = (page/'privacy.html').read_text()
        for word,value,times in [('OWNER',OWNER,1),('CONTACT',CONTACT,2),('DATE',NOTICE,1)]:
            assert letter.count(word)==times, word
            letter = letter.replace(word,escape(value))
        (out/'privacy').mkdir(exist_ok=True)
        (out/'privacy/index.html').write_text(letter)
    copyfile(build.parent/'assets/fonts/cinzel-latin-700-normal.woff2',entrance/'cinzel.woff2')
    # The library of Microsoft, as "npm ci" in accounts/ brings it.
    copyfile(build.parent/'accounts/node_modules/@azure/msal-browser/lib/msal-browser.min.js',entrance/'msal-browser.min.js')
    # Nothing runs there but these files and the question about the age.
    script = re.search('<script>(.*?)</script>',GATE,re.S)[1]
    seal = b64encode(sha256(script.encode()).digest()).decode()
    policy = f"default-src 'none'; script-src 'self' 'sha256-{seal}'; style-src 'self' 'unsafe-inline'; img-src 'self'; font-src 'self'; connect-src 'self' {ENTRA}{WORK and ' '+WORK}; form-action 'none'; base-uri 'none'"
    text = (page/'index.html').read_text()
    for word,value in [('POLICY',policy),('MODE',ACCOUNT),('PRIVACY','../privacy/' if notice else ''),('WORK',WORK and '1')]:
        assert text.count(f'"{word}"')==1
        text = text.replace(f'"{word}"',f'"{escape(value)}"')
    assert text.count('APPS</div>')==1
    text = text.replace('APPS</div>',places()+'</div>')
    (entrance/'index.html').write_text(text.replace('<header>',GATE+'<header>'))
html = html.replace('<body>','<body>'+FRESH+Path(__file__).with_name('load.html').read_text()+account+LOST+DIALOG+FULL+KEYS+GATE)
assert html.count('PAGE-ID')==1
page_id = sha256(html.encode()+b''.join(f.read_bytes() for f in sorted(out.glob('index.*')) if f.name!='index.html')).hexdigest()[:16]
html = html.replace('PAGE-ID',page_id)
(out/'versione.json').write_text(dumps({'pagina':page_id,'app':apps()}))
(out/'index.html').write_text(html)
(out/'.nojekyll').touch()
for file in out.rglob('*'):
    if file.is_file() and file.stat().st_size>LIMIT:
        sys.exit(f'{file.name} is too large for GitHub')
# Every player downloads this and every version is kept.
weight = sum(file.stat().st_size for file in out.rglob('*') if file.is_file())
print(f'The site weighs {weight/1e6:.0f} MB.')
if weight>PAGES:
    largest = sorted((f for f in out.rglob('*') if f.is_file()),key=lambda f: -f.stat().st_size)[:6]
    sys.exit('Too heavy for GitHub Pages:\n'+'\n'.join(f'{f.stat().st_size/1e6:7.1f} MB  {f.relative_to(out)}' for f in largest))
