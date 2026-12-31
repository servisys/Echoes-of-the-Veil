// The entrance and the page of the account. Entra vouches, the service of the
// game decides; this page only carries the token from one to the other and
// forgets it. The game is a page of its own, one step up.
(() => {
	const root = document.body, panel = document.getElementById('panel');
	const PLAYER = 'veil-player', TRIP = 'veil-trip', LATE = 'veil-unsaved', APP = 'veil-app';
	const GAME = '../', HERE = location.origin+location.pathname;
	const free = root.dataset.mode==='free';
	// The second door, for the accounts of companies, where the service has it.
	const WORK = 'azienda', offices = root.dataset.work==='1';
	const WAYS = [[/^azienda$/,'Account aziendale Microsoft'],[/google/i,'Google'],[/apple/i,'Apple'],[/live\.com|microsoft/i,'Microsoft'],[/facebook/i,'Facebook']];

	const load = (box,key) => { try { return box.getItem(key); } catch (e) { return null; } };
	const keep = (box,key,value) => { try { value===null ? box.removeItem(key) : box.setItem(key,value); } catch (e) {} };

	// --------------------------------------------------------------- service

	// Without a body it only asks.
	async function call(where,body) {
		let reply, value;
		try {
			reply = await fetch(`../${where}`,{...(body && {method:'POST',headers:{'Content-Type':'application/json','X-Veil':'1'},body:JSON.stringify(body)}),credentials:'same-origin',signal:AbortSignal.timeout?.(50000)});
			value = await reply.json();
		} catch (e) { throw Object.assign(Error('Il gioco non riesce a raggiungere il suo server. Controlla la connessione e riprova.'),{code:'lost'}); }
		if (!reply.ok) throw Object.assign(Error(String(value.message)),{code:value.error});
		return value;
	}

	// ----------------------------------------------------------------- Entra

	const door = ({client,authority}) => msal.createStandardPublicClientApplication({
		auth:{clientId:client,authority,knownAuthorities:[new URL(authority).host],redirectUri:HERE,postLogoutRedirectUri:HERE},
		// The library needs a place for the trip; forget() empties it at once.
		cache:{cacheLocation:'sessionStorage'},
		telemetry:{application:{appName:'echoes',appVersion:'1'}}
	});
	function forget() {
		try { for (const key of Object.keys(sessionStorage)) if (key.startsWith('msal.')) sessionStorage.removeItem(key); } catch (e) {}
		keep(sessionStorage,TRIP,null);
	}
	const CLOSED = 'Layer3 Giochi in questo momento non risponde. Riprova fra poco.', SHUT = 'Microsoft in questo momento non risponde. Riprova fra poco.';
	// "hint" goes straight to one of the ways that Layer3 Giochi has. It does
	// so only with "login": when it may choose an account, Entra ignores the hint.
	async function travel(purpose,prompt,{by,hint}={}) {
		forget();
		const {nonce,client,authority} = await call(`auth/nonce?purpose=${purpose}${by ? `&door=${by}` : ''}`);
		try {
			const app = await door({client,authority});
			keep(sessionStorage,TRIP,JSON.stringify({purpose,client,authority,by}));
			await app.loginRedirect({scopes:['openid','profile','email'],nonce,...(hint ? {prompt:'login',domainHint:hint} : {prompt}),redirectUri:HERE});
		} catch (e) { forget(); console.warn(e.errorCode||e.name,e.message); throw Error(by ? SHUT : CLOSED); }
		// The page is about to go away.
		await new Promise(() => {});
	}
	// Back from Entra, or null when nobody had left.
	async function arrive() {
		let trip = null;
		try { trip = JSON.parse(load(sessionStorage,TRIP)); } catch (e) {}
		const answered = /[#&?](code|error)=/.test(location.hash+location.search);
		if (!trip) {
			if (answered) { history.replaceState(null,'',HERE); return {message:'Questo ritorno non viene da un accesso cominciato qui. Riprova da ENTRA.'}; }
			return null;
		}
		if (!answered) { forget(); return null; }
		let token;
		try {
			const app = await door(trip);
			token = (await app.handleRedirectPromise())?.idToken;
		} catch (e) {
			const said = `${e.errorCode} ${e.errorMessage}`;
			return {purpose:trip.purpose,message:/access_denied|cancel/i.test(said) ? (trip.by ? 'Accesso annullato. Se la tua azienda non permette di usare il gioco, serve l’approvazione del suo amministratore.' : 'Accesso annullato.') : e.errorCode==='network_error' || /endpoints|network|fetch/i.test(said) ? (trip.by ? SHUT : CLOSED) : `L’accesso non è riuscito. Riprova da ENTRA. Codice dell’errore: ${/AADSTS\d+/.exec(said)?.[0]||e.errorCode||e.name}.`};
		} finally {
			forget();
			history.replaceState(null,'',HERE);
		}
		if (!token) return {purpose:trip.purpose,message:'L’accesso non è riuscito. Riprova da ENTRA. Codice dell’errore: vuoto.'};
		try { return {purpose:trip.purpose,...await call('auth/entra',{id_token:token,...(trip.by && {door:trip.by})})}; }
		catch (e) { return {purpose:trip.purpose,message:e.code==='token' ? `${e.message} Codice dell’errore: server.` : e.message,code:e.code}; }
	}

	// ----------------------------------------------------------------- pages

	const el = (tag,more={},...inside) => { const e = Object.assign(document.createElement(tag),more); e.append(...inside); return e; };
	let busy = false;
	const button = (text,act,className='') => el('button',{type:'button',textContent:text,className,onclick:async e => {
		if (busy) return;
		busy = true;
		const bad = panel.querySelector('.bad');
		if (bad) bad.textContent = '';
		e.target.disabled = true;
		try { await act(); }
		catch (error) { if (['session','blocked','moved'].includes(error.code)) { left(); entrance(error.message); } else warn(error.message); }
		finally { busy = false; e.target.disabled = false; }
	}});
	const row = (...all) => el('div',{className:'row'},...all.filter(Boolean));
	const say = (text,className='') => el('p',{textContent:text,className});
	const warn = text => { const bad = panel.querySelector('.bad'); bad.textContent = text; bad.scrollIntoView({block:'nearest'}); };
	function show(inside,message,...parts) {
		root.classList.toggle('inside',inside);
		root.classList.toggle('arriving',Boolean(load(sessionStorage,APP)));
		const bad = say(message||'','bad');
		bad.setAttribute('role','alert');
		panel.replaceChildren(bad,...parts.filter(Boolean));
		scrollTo(0,0);
	}
	const play = () => location.assign(GAME);
	const SYSTEMS = {windows:'Windows',android:'Android',ios:'iPhone e iPad'};
	const day = ms => new Date(+ms).toLocaleDateString('it-IT',{day:'numeric',month:'long'});
	const way = name => name ? (WAYS.find(([like]) => like.test(name))||[0,name])[1] : 'Codice via email';

	const spelled = code => el('p',{className:'code',textContent:`${code.slice(0,4)}-${code.slice(4)}`});
	// Every way in, each with its name. The page of Layer3 Giochi cannot show the
	// accounts of companies, nor say which Microsoft is which.
	function ways(purpose,prompt,back) {
		const code = purpose==='enter' && load(sessionStorage,APP), known = prompt==='create' ? 'select_account' : prompt;
		show(true,'',
			el('h2',{textContent:prompt==='create' ? 'Con che cosa vuoi creare l’account?' : 'Come vuoi entrare?'}),
			// Written just so: Entra refuses "google". Should one stop to work, the
			// page behind "Codice via email" has all of them.
			row(button('Google',() => travel(purpose,known,{hint:'Google'})),
				button('Apple',() => travel(purpose,known,{hint:'apple'})),
				button('Microsoft personale',() => travel(purpose,known,{hint:'login.live.com'})),
				offices && button('Microsoft aziendale',() => travel(purpose,known,{by:WORK})),
				button('Codice via email',() => travel(purpose,prompt))),
			say(`${offices ? 'Microsoft aziendale è l’account di lavoro o di scuola. ' : ''}Usa lo stesso modo dell’altra volta, così ritrovi i tuoi personaggi.`,'small'),
			code && say(`Dopo ti chiediamo di confermare il codice dell’app: ${code.slice(0,4)}-${code.slice(4)}.`,'small'),
			root.dataset.privacy && el('p',{className:'small'},'Che cosa conserviamo, e per quanto: ',el('a',{href:root.dataset.privacy,textContent:'informativa sulla privacy'}),'.'),
			row(button('Indietro',back,'quiet')));
	}
	// With a way in that they already have.
	const confirming = (me,before) => [me.ways.some(w => w.provider!==WORK) && button('CONFERMA CHI SONO',() => { before?.(); return travel('prove','login'); },'main'),
		me.ways.some(w => w.provider===WORK) && button('CONFERMA CON L’ACCOUNT AZIENDALE',() => { before?.(); return travel('prove','login',{by:WORK}); },'main')];
	function entrance(message) {
		// Who comes from an app sees what is left to do and nothing else.
		const code = load(sessionStorage,APP);
		if (code) return show(true,message,
			el('h2',{textContent:'Manca un passo per far entrare l’app'}),
			spelled(code),
			say('Entra qui con il tuo account di Layer3 Giochi. Subito dopo ti chiediamo di confermare questo codice, e l’app entra da sola.'),
			row(button('ENTRA E CONFERMA',() => ways('enter','select_account',() => entrance()),'main'),button('CREA ACCOUNT',() => ways('enter','create',() => entrance())),
				button('Annulla',() => { keep(sessionStorage,APP,null); entrance(); },'quiet')));
		show(false,message,
			say('Un gioco di ruolo d’azione cupo, fra i vivi e chi non se n’è andato. Entra con il tuo account di Layer3 Giochi: i personaggi ti seguono su ogni dispositivo.'),
			row(button('ENTRA',() => ways('enter','select_account',() => entrance()),'main'),button('CREA ACCOUNT',() => ways('enter','create',() => entrance())),free && button('Gioca senza account',play,'quiet')),
			say('Usa lo stesso modo dell’altra volta: se cambi, Layer3 Giochi ti riporta a quello o ti chiede un codice via email.','small'),
			places());
	}
	// The parts further down the page, which marks the device in use.
	const HERE_ON = /Android/.test(navigator.userAgent) ? 'android' : /iPhone|iPad/.test(navigator.userAgent) || /Mac/.test(navigator.platform) && navigator.maxTouchPoints>1 ? 'iphone' : /Mac/.test(navigator.userAgent) ? 'mac' : /Windows/.test(navigator.userAgent) ? 'windows' : '';
	document.getElementById(HERE_ON)?.classList.add('here');
	const places = () => { const all = [...document.querySelectorAll('.place')]; return el('p',{className:'small go'},'Scarica il gioco: ',...all.map(p => el('a',{href:`#${p.id}`,textContent:p.querySelector('h3').textContent}))); };
	const names = list => list.map(c => el('li',{},el('span',{},c.nome,el('small',{textContent:[c.cenno,c.aggiornato && `ultima volta ${day(c.aggiornato)}`].filter(Boolean).join(' • ')}))));
	function choose({mine,other},message) {
		const side = (title,list,keepIt) => el('div',{},el('h2',{textContent:title}),el('ul',{},...names(list)),button('Tieni questi',async () => {
			await call('api/choose',{keep:keepIt});
			await account('Account uniti. Gli altri personaggi restano fra quelli messi da parte per trenta giorni.');
		},'main'));
		show(true,message,
			el('h2',{textContent:'Quali personaggi tieni?'}),
			say('Tutti e due gli account hanno personaggi. Scegli con quali continuare: gli altri si possono riprendere per trenta giorni.'),
			el('div',{className:'sides'},side('Questo account',mine,'mine'),side('L’altro account',other,'other')),
			row(button('Non unire',async () => { await call('api/forget',{}); await account(); },'quiet')));
	}
	const WHY = {unione:'dall’account unito',versione:'versione non scelta',posti:'i dieci posti erano occupati'};
	async function account(message) {
		const me = await call('api/me',{});
		keep(localStorage,PLAYER,me.player);
		if (me.choice) return choose(me.choice,message);
		show(true,message,
			row(button('GIOCA',play,'main')),
			say('Si gioca da un dispositivo alla volta: se cominci qui, l’altro si scollega e i suoi progressi restano salvati.','small'),
			el('h2',{textContent:'I tuoi accessi'}),
			el('ul',{},...me.ways.map(w => el('li',{},el('span',{},way(w.provider),el('small',{textContent:w.email||'senza email'}))))),
			row(button('Collega un altro accesso',() => link(me)),button('Collega un’app',() => typing()),button('Esci dall’account',leaving),button('Cancella il mio account',() => erasing(me),'quiet')),
			me.apps.length && el('h2',{textContent:'App collegate'}),
			me.apps.length && el('ul',{},...me.apps.map(a => el('li',{},el('span',{},`App per ${SYSTEMS[a.app]}`,el('small',{textContent:`dal ${day(a.creata)}`})),
				button('Scollega',async () => { await call('api/app/close',{id:a.id}); await account('App scollegata. Per rientrare dovrà chiedere un nuovo codice.'); })))),
			places(),
			me.shelf.length && el('h2',{textContent:'Personaggi messi da parte'}),
			me.shelf.length && el('ul',{},...me.shelf.map(s => el('li',{},el('span',{},s.nome,el('small',{textContent:[s.cenno,WHY[s.motivo],`fino al ${day(s.fino)}`].filter(Boolean).join(' • ')})),
				button('Riprendi',async () => { await call('api/restore',{id:s.id}); await account(`${s.nome} è di nuovo fra i tuoi personaggi.`); })))));
	}
	// An app shows a code and opens this page with it. Whoever sent the code to
	// somebody else would enter their account: so a person compares, always.
	async function admit(code) {
		let app, me;
		try { ({app} = await call('auth/app/look',{code})); me = await call('api/me',{}); }
		catch (e) { if (e.code==='code' || e.code==='request') { keep(sessionStorage,APP,null); return account(e.message); } throw e; }
		keep(localStorage,PLAYER,me.player);
		const email = me.ways.find(w => w.email)?.email;
		const answer = async (act,said) => {
			keep(sessionStorage,APP,null);
			try { await call(`auth/app/${act}`,{code}); }
			catch (e) { if (e.code!=='code') { keep(sessionStorage,APP,code); throw e; } said = e.message; }
			await account(said);
		};
		show(true,'',
			el('h2',{textContent:`Fai entrare l’app per ${SYSTEMS[app]}?`}),
			say('Nell’app devi vedere questo stesso codice:'),
			spelled(code),
			say('Conferma solo se hai aperto tu l’app adesso. Se il codice o il collegamento ti è arrivato da un’altra persona, premi No: entrerebbe nel tuo account.'),
			say(email ? `L’app userà l’account ${email}.` : 'L’app userà il tuo account, che non ha un’email.'),
			row(button('SÌ, È LO STESSO',() => answer('allow','App collegata. Torna all’app: entra da sola fra pochi secondi.'),'main'),
				button('Usa un altro account',async () => {
					// The code waits here, and is asked again to whoever comes in.
					await call('auth/leave',{});
					await left();
					ways('enter','select_account',() => entrance());
				}),
				button('No',() => answer('deny','L’app non è stata collegata.'),'quiet')));
	}
	// For when the link of the app has not opened this page as it should.
	function typing() {
		const field = el('input',{type:'text',id:'codice',autocomplete:'off',spellcheck:false,maxLength:12,placeholder:'BCDF-GHJK'});
		field.setAttribute('autocapitalize','characters');
		const go = button('CONTINUA',() => {
			const code = field.value.toUpperCase().replace(/[^A-Z]/g,'');
			if (code.length!==8) throw Error('Il codice ha otto lettere: scrivilo come lo vedi nell’app.');
			keep(sessionStorage,APP,code);
			return admit(code);
		},'main');
		field.onkeydown = e => { if (e.key==='Enter') go.click(); };
		show(true,'',
			el('h2',{textContent:'Collega un’app'}),
			el('label',{htmlFor:'codice',textContent:'Nell’app premi Entra e scrivi qui il codice che vedi.'}),
			field,
			row(go,button('Indietro',() => account(),'quiet')));
		field.focus();
	}
	function link(me,message) {
		show(true,message,
			el('h2',{textContent:'Collega un altro accesso'}),
			say('Serve se entri in più modi, per esempio con l’email nascosta di Apple: tutti porteranno agli stessi personaggi.'),
			say(me.proven ? 'Adesso entra con l’altro accesso.' : 'Prima conferma chi sei con l’accesso che usi già, poi entra con l’altro.'),
			row(...(me.proven ? [button('ENTRA CON L’ALTRO',() => ways('link','login',() => link(me)),'main')] : confirming(me)),button('Indietro',() => account(),'quiet')));
	}
	async function leaving() {
		const late = load(localStorage,LATE);
		show(true,late ? 'Su questo dispositivo ci sono progressi non ancora arrivati al tuo account. Resteranno qui e partiranno quando rientri. Per mandarli adesso torna al gioco con la rete accesa.' : '',
			el('h2',{textContent:'Esci dall’account'}),
			say('Puoi uscire solo da Echoes of the Veil, oppure anche da Layer3 Giochi: in quel caso esci da tutti i nostri giochi su questo dispositivo.'),
			row(button('Esci da Echoes of the Veil',() => goodbye(false),'main'),button('Esci da tutti i giochi',() => goodbye(true)),button('Torna al gioco',play,'quiet'),button('Il mio account',() => account(),'quiet')));
	}
	async function goodbye(everywhere) {
		const {client,authority} = everywhere ? await call('auth/nonce?purpose=enter') : {};
		await call('auth/leave',{});
		await left();
		if (everywhere) {
			try { await (await door({client,authority})).logoutRedirect({postLogoutRedirectUri:HERE}); await new Promise(() => {}); }
			catch (e) { return entrance('Sei uscito dal gioco, ma Layer3 Giochi non risponde: lì potresti essere ancora dentro.'); }
		}
		entrance('Sei uscito. A presto.');
	}
	// Nobody is inside any more. The copies of the characters on this device go
	// away, unless some have not reached the account.
	async function left(all) {
		const player = load(localStorage,PLAYER), late = load(localStorage,LATE);
		keep(localStorage,PLAYER,null);
		if (!player || (late && !all)) return;
		keep(localStorage,LATE,null);
		await sweep(player).catch(() => {});
	}
	// The files of the game live in this database of the browser, by path.
	const sweep = player => new Promise((done,fail) => {
		const ask = indexedDB.open('/userfs');
		ask.onerror = fail;
		// Not there yet: do not leave an empty one that the game would find.
		ask.onupgradeneeded = () => { ask.transaction.abort(); done(); };
		ask.onsuccess = () => {
			const db = ask.result, store = db.transaction('FILE_DATA','readwrite').objectStore('FILE_DATA'), keys = store.getAllKeys();
			keys.onsuccess = () => { for (const key of keys.result) if (`${key}/`.includes(`/players/${player}/`)) store.delete(key); };
			store.transaction.oncomplete = () => { db.close(); done(); };
			store.transaction.onerror = fail;
		};
	});
	function erasing(me,message) {
		show(true,message,
			el('h2',{textContent:'Cancella il mio account'}),
			say('Spariscono per sempre i tuoi personaggi, quelli messi da parte e tutto ciò che il gioco sa di te. Non si può annullare. Se vuoi conservarne uno, prima usa Esporta nel gioco.'),
			say('Il tuo accesso a Layer3 Giochi è una cosa a parte: vale anche per gli altri giochi e non viene toccato.'),
			me.proven ? row(button('Cancella per sempre',async () => { await call('api/erase',{}); await left(true); entrance('Account cancellato. Non è rimasto niente.'); },'main'),button('Annulla',() => account(),'quiet'))
				: row(...confirming(me,() => keep(sessionStorage,'veil-then','erase')),button('Annulla',() => account(),'quiet')));
	}

	// ----------------------------------------------------------------- start

	(async () => {
		const privacy = root.dataset.privacy;
		if (privacy) document.getElementById('privacy').append(el('a',{href:privacy,textContent:'Informativa sulla privacy'}));
		const asked = /^#app=([A-Z]{8})$/.exec(location.hash);
		if (asked) { keep(sessionStorage,APP,asked[1]); history.replaceState(null,'',HERE); }
		const code = load(sessionStorage,APP);
		const then = load(sessionStorage,'veil-then');
		keep(sessionStorage,'veil-then',null);
		const back = await arrive();
		if (back?.purpose==='enter' && back.player) {
			keep(localStorage,PLAYER,back.player);
			if (!code) return play();
		}
		const known = load(localStorage,PLAYER);
		if (!known) return entrance(back?.message || (new URLSearchParams(location.search).has('scaduto') ? 'Accesso scaduto. Entra di nuovo.' : ''));
		try {
			const message = {linked:'Accesso collegato.',already:'Questo accesso è già collegato.'}[back?.result] || back?.message;
			if (code && !back?.message) return await admit(code);
			if (back?.result==='proven') { const me = await call('api/me',{}); return then ? erasing(me) : link(me); }
			// From "Esci dall’account" in the game: still a question, never a deed.
			if (!back && new URLSearchParams(location.search).has('esci')) { history.replaceState(null,'',HERE); await call('api/me',{}); return leaving(); }
			const away = new URLSearchParams(location.search).has('altrove');
			if (away) history.replaceState(null,'',HERE);
			await account(message || (away ? 'Hai cominciato a giocare da un altro dispositivo, quindi qui il gioco si è chiuso. I progressi fatti qui non sono persi.' : ''));
		} catch (e) {
			if (['session','blocked','moved'].includes(e.code)) { left(); return entrance(e.message); }
			show(true,e.message,row(button('GIOCA',play,'main'),button('Riprova',() => account(),'quiet')));
		}
	})();
})();
