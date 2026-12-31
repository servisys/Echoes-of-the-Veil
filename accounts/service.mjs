// The accounts of the game. The way in is Layer3 Giochi, on Microsoft Entra:
// the page brings a token, this service checks it, opens a session of its own
// and forgets the token. README.md tells the whole path.
//
//   page ─ /auth/nonce ─ Entra ─ page ─ /auth/entra ─ game ─ /api/sync, /api/sync …
//
// Under /auth, /api and /riservato everything asks for a session, except the
// routes that say "open". Whatever writes is a POST with JSON, from the page of
// the game only.
//
// An installed game never meets Entra: it shows a code, the person confirms it
// on the page of the account, and the secret of the app becomes its session.
//
//   app ─ /auth/app/ask ─ page ─ /auth/app/allow      app ─ /auth/app/ready …
//
// It reaches only the routes that say "app", and sends the secret in the
// Authorization header; no cookie counts there.
import { refused, WORK } from './entra.mjs'
import { SEATS, SESSION } from './store.mjs'

const MINUTE = 60e3, DAY = 86400e3
// How long a trip to Entra may take, and a way in counts as just proven.
const TRIP = 30 * MINUTE, PROOF = 10 * MINUTE
// How long an app waits for its person, and how often it asks, in seconds.
const ASK = 10 * MINUTE, EVERY = 5
const APPS = ['windows', 'android', 'ios']
const BODY = 3 << 20, SAVE = 200000

const WORDS = {
	request: 'Richiesta non valida.',
	origin: 'Origine non ammessa.',
	missing: 'Pagina inesistente.',
	session: 'Accesso scaduto. Entra di nuovo.',
	moved: 'Hai cominciato a giocare con questo account da un altro dispositivo, quindi qui sei uscito. I progressi fatti qui non sono persi: arrivano all’account quando rientri.',
	token: 'L’accesso non è riuscito. Riprova da ENTRA.',
	entra: 'Layer3 Giochi in questo momento non risponde. Riprova fra poco.',
	taken: 'Questa email è già usata da un altro accesso. Entra nel modo che hai usato la prima volta.',
	blocked: 'Questo account è bloccato.',
	often: 'Troppi tentativi in poco tempo. Aspetta un minuto e riprova.',
	proof: 'Prima serve una conferma: entra di nuovo con il tuo account.',
	stranger: 'Non è lo stesso account con cui stai giocando.',
	elsewhere: 'Questa email è già di un altro account. Per unirli usa l’accesso con cui entri in quello.',
	code: 'Questo codice non vale più. Torna all’app e ricomincia.',
	late: 'È passato troppo tempo. Ricomincia.',
	full: 'I dieci posti sono occupati. Liberane uno e riprova.',
	broken: 'Qualcosa non ha funzionato. Riprova più tardi.'
}

class Refusal extends Error {
	constructor(status, code) {
		super(code)
		Object.assign(this, { status, code })
	}
}

const base64url = bytes => btoa(String.fromCharCode(...bytes)).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '')
const digest = async text => base64url(new Uint8Array(await crypto.subtle.digest('SHA-256', new TextEncoder().encode(text))))
const random = () => base64url(crypto.getRandomValues(new Uint8Array(32)))

// ------------------------------------------------------------------- cookies

// __Host- : only this very address, only under TLS, and no other can set it.
const COOKIES = { session: '__Host-veil', trip: '__Host-veil-trip', wait: '__Host-veil-wait' }
const cookie = (name, value, age) => `${COOKIES[name]}=${value}; Path=/; Max-Age=${Math.floor(age / 1000)}; HttpOnly; Secure; SameSite=Lax`
const drop = name => cookie(name, '', 0)
function read(request, name) {
	for (const part of (request.headers.get('Cookie') || '').split(';')) {
		const at = part.indexOf('=')
		if (part.slice(0, at).trim() === COOKIES[name]) return part.slice(at + 1).trim()
	}
	return ''
}

// ---------------------------------------------------------------------- apps

const SECRET = /^[A-Za-z0-9_-]{43}$/
const bearer = request => /^Bearer ([A-Za-z0-9_-]{43})$/.exec(request.headers.get('Authorization') || '')?.[1] || ''
// Consonants only: no words, and nothing that looks like a number.
const LETTERS = 'BCDFGHJKLMNPQRSTVWXZ', CODE = new RegExp(`^[${LETTERS}]{8}$`)
function letters() {
	let code = ''
	while (code.length < 8) for (const n of crypto.getRandomValues(new Uint8Array(16))) if (n < 240 && code.length < 8) code += LETTERS[n % 20]
	return code
}
const coded = body => { must(typeof body.code === 'string' && CODE.test(body.code)); return digest(body.code) }

// ---------------------------------------------------------------- characters

const ID = /^[0-9a-f]{32}$/
const whole = n => Number.isSafeInteger(n) && n >= 0 && n < 2 ** 31
const must = ok => { if (!ok) throw new Refusal(400, 'request') }
const list = (value, most) => { must(Array.isArray(value) && value.length <= most && value.every(v => v && typeof v === 'object')); return value }

// The service does not know the rules of the game. It takes only a file that
// is a character by its form; the game checks it again when it reads it.
function character(data, note) {
	must(typeof data === 'string' && data.length <= SAVE)
	let file
	try { file = JSON.parse(data) } catch { must(false) }
	const name = file?.data?.who?.name
	must(file?.game === 'echoes-of-the-veil' && Number.isInteger(file.version) && typeof name === 'string' && /^s:.{1,38}$/.test(name))
	return { dati: data, nome: name.slice(2), cenno: typeof note === 'string' ? note.replace(/[\u0000-\u001f]/g, ' ').slice(0, 120) : '' }
}

// ---------------------------------------------------------------------- acts

const PURPOSES = ['enter', 'prove', 'link']

const routes = {
	// The nonce stays here with the reason of the trip, and in a cookie of this
	// browser only: a token got for one reason, or by another, serves for nothing.
	'GET /auth/nonce': { open: true, async act({ env, url, now, set }) {
		const purpose = url.searchParams.get('purpose')
		const work = url.searchParams.get('door')
		must(PURPOSES.includes(purpose) && (work === null || work === WORK && env.work))
		const nonce = random()
		await env.store.issue(nonce, purpose, now, now + TRIP)
		set(cookie('trip', nonce, TRIP))
		if (work) return { nonce, client: env.work.client, authority: env.work.authority }
		return { nonce, client: env.ENTRA_CLIENT, authority: env.ENTRA_AUTHORITY }
	} },

	'POST /auth/entra': { open: true, async act({ env, request, body, now, set, session }) {
		const nonce = read(request, 'trip')
		if (!nonce || typeof body.id_token !== 'string') throw new Refusal(401, 'token')
		set(drop('trip'))
		must(body.door === undefined || body.door === WORK && env.work)
		let who
		try { who = await (body.door ? env.work.gate : env.gate)(body.id_token, nonce, now) } catch (e) {
			note(env, e)
			throw refused(e) ? new Refusal(401, 'token') : new Refusal(503, 'entra')
		}
		const purpose = await env.store.spend(nonce, now)
		if (!purpose) throw new Refusal(401, 'token')

		if (purpose === 'enter') {
			const token = random(), { result, player } = await env.store.enter(who, { now, token: await digest(token) })
			if (result === 'taken') throw new Refusal(409, 'taken')
			if (result === 'blocked') throw new Refusal(403, 'blocked')
			const old = read(request, 'session')
			if (old) await env.store.leave(await digest(old))
			set(cookie('session', token, SESSION))
			return { result, player }
		}
		const { player, key, proven } = await session()
		if (purpose === 'prove') {
			if (!await env.store.prove(player, key, who, now)) throw new Refusal(409, 'stranger')
			return { result: 'proven', player }
		}
		if (proven < now - PROOF) throw new Refusal(403, 'proof')
		const next = random(), result = await env.store.link(player, who, { now, next: await digest(next) })
		if (!result) throw new Refusal(401, 'session')
		if (result === 'elsewhere') throw new Refusal(409, 'elsewhere')
		if (result === 'choose') set(cookie('wait', next, PROOF))
		return { result, player }
	} },

	// "key" is the digest of a secret that never leaves the app before the yes.
	'POST /auth/app/ask': { open: true, app: 'only', async act({ env, body, now }) {
		must(APPS.includes(body.app) && SECRET.test(body.key))
		const code = letters()
		await env.store.ask(await digest(code), body.key, body.app, now, now + ASK)
		return { code, page: `${env.SITE}/accesso/#app=${code}`, seconds: ASK / 1000, every: EVERY }
	} },
	'POST /auth/app/ready': { open: true, app: 'only', async act({ env, request, now, session }) {
		if (await env.store.waits(await digest(bearer(request)), now)) return { result: 'wait' }
		const { player } = await session()
		return { result: 'in', player, email: await env.store.email(player) }
	} },
	'POST /auth/app/look': { async act({ env, body, now }) {
		const app = await env.store.asking(await coded(body), now)
		if (!app) throw new Refusal(409, 'code')
		return { app }
	} },
	'POST /auth/app/allow': { async act({ env, body, now, player, key }) {
		const app = await env.store.allow(player, await coded(body), key, now)
		if (!app) throw new Refusal(409, 'code')
		return { app }
	} },
	'POST /auth/app/deny': { async act({ env, body }) {
		await env.store.deny(await coded(body))
		return {}
	} },
	'POST /api/app/close': { async act({ env, body, player }) {
		must(typeof body.id === 'string' && body.id.length === 16)
		await env.store.close(player, body.id)
		return {}
	} },

	'POST /auth/leave': { open: true, app: 'too', async act({ env, request, set, app }) {
		const token = app ? bearer(request) : read(request, 'session')
		if (token) await env.store.leave(await digest(token))
		if (!app) for (const name of Object.keys(COOKIES)) set(drop(name))
		return {}
	} },

	'GET /api/salute': { open: true, act: async ({ env }) => ({ ok: await env.store.well() }) },

	'POST /api/me': { async act({ env, request, now, player, proven }) {
		const wait = read(request, 'wait')
		return { player, proven: proven >= now - PROOF, ...await env.store.about(player, now), choice: wait ? await env.store.sides(player, await digest(wait), now) : null }
	} },

	// The first exchange of a game that opens says "start", and takes the place
	// of any other that was open with this account.
	'POST /api/sync': { app: 'too', async act({ env, body, now, player, key, plays }) {
		const push = list(body.push, SEATS).map(({ id, base, data, note, chosen }) => { must(ID.test(id) && whole(base)); return { id, base, chosen: chosen === true, ...character(data, note) } })
		const drop = list(body.drop, 100).map(({ id, base }) => { must(ID.test(id) && whole(base)); return { id, base } })
		const hold = list(body.hold, SEATS).map(({ id, version }) => { must(ID.test(id) && whole(version)); return { id, version } })
		const aside = list(body.aside, SEATS).map(({ data, note }) => character(data, note))
		must(new Set(push.map(p => p.id)).size === push.length)
		if (body.start === true ? !await env.store.play(player, key) : !plays) throw new Refusal(401, 'moved')
		const done = await env.store.sync(player, { push, drop, hold, aside }, now)
		if (!done) throw new Refusal(401, 'session')
		return { player, email: await env.store.email(player), ...done }
	} },

	'POST /api/choose': { async act({ env, request, body, now, set, player }) {
		must(['mine', 'other'].includes(body.keep))
		if (!await env.store.choose(player, await digest(read(request, 'wait')), body.keep, now)) throw new Refusal(409, 'late')
		set(drop('wait'))
		return { result: 'linked' }
	} },

	'POST /api/restore': { async act({ env, body, now, player }) {
		must(typeof body.id === 'string' && body.id.length === 36)
		const result = await env.store.restore(player, body.id, now)
		if (result !== 'back') throw result === 'full' ? new Refusal(409, 'full') : new Refusal(404, 'late')
		return {}
	} },

	// Who changes their mind about joining two accounts.
	'POST /api/forget': { async act({ set }) {
		set(drop('wait'))
		return {}
	} },

	'POST /api/erase': { async act({ env, now, set, player, proven }) {
		if (proven < now - PROOF) throw new Refusal(403, 'proof')
		await env.store.erase(player)
		for (const name of Object.keys(COOKIES)) set(drop(name))
		return {}
	} }
}

const note = (env, e) => (env.log || console.error)(`${e.code || e.name}: ${e.message}`)

async function content(request) {
	if (+request.headers.get('Content-Length') > BODY) throw new Refusal(413, 'request')
	const text = await request.text()
	let body
	try { body = text.length <= BODY && JSON.parse(text) } catch {}
	must(body && typeof body === 'object' && !Array.isArray(body))
	return body
}

// An address of version 6 is one of the many of the same line.
const line = ip => ip.includes(':') ? ip.split(':').slice(0, 4).join(':') : ip

// env: SITE, ENTRA_CLIENT, ENTRA_AUTHORITY, gate (entra.mjs), store (store.mjs),
// work (client, authority and gate of the accounts of companies, or nothing),
// LIMIT (how often one line may knock)
export async function answer(request, env) {
	const now = env.now ? env.now() : Date.now(), cookies = [], set = one => cookies.push(one)
	const url = new URL(request.url), name = `${request.method} ${url.pathname}`
	const app = request.headers.get('X-Veil') === 'app'
	const session = async () => {
		const token = app ? bearer(request) : read(request, 'session'), key = token && await digest(token)
		const known = key && await env.store.known(key, now)
		// The secret of an app is no cookie, and a cookie is no secret of an app.
		if (!known || Boolean(known.app) !== app) throw new Refusal(401, 'session')
		if (known.blocked) throw new Refusal(403, 'blocked')
		if (known.moved) throw new Refusal(401, 'moved')
		// Whoever plays stays inside, up to the longest. A day more or less does
		// not matter; a write for each request would.
		const until = Math.min(now + SESSION, known.last)
		if (known.until < until - DAY) {
			await env.store.stay(key, until)
			if (!app) set(cookie('session', token, until - now))
		}
		return { ...known, key }
	}
	let reply
	try {
		if (url.pathname.startsWith('/auth/') && env.LIMIT && !(await env.LIMIT.limit({ key: line(request.headers.get('CF-Connecting-IP') || '') })).success) throw new Refusal(429, 'often')
		const route = Object.hasOwn(routes, name) ? routes[name] : null
		const writes = !['GET', 'HEAD'].includes(request.method)
		// Another site can neither write this header without asking first, which
		// is never granted, nor pretend to be this origin. SameSite is the third lock.
		// An app has no origin, and every page has one when it writes.
		const origin = request.headers.get('Origin')
		const mine = app ? writes && origin === null && (!route || route.app)
			: route?.app !== 'only' && (!writes || origin === env.SITE && request.headers.get('X-Veil') === '1')
		if (!mine || writes && !/^application\/json\b/.test(request.headers.get('Content-Type') || '')) throw new Refusal(403, 'origin')
		// Who is not inside does not learn what exists.
		if (!route && !/^\/(api|auth|riservato)(\/|$)/.test(url.pathname)) throw new Refusal(404, 'missing')
		const inside = route?.open ? null : await session()
		if (!route) throw new Refusal(404, 'missing')
		reply = Response.json(await route.act({ env, request, url, body: writes ? await content(request) : null, now, set, session, ...inside, app }))
	} catch (e) {
		// Only the reason, never what the player sent.
		if (!(e instanceof Refusal)) note(env, e)
		const { status, code } = e instanceof Refusal ? e : { status: 500, code: 'broken' }
		reply = Response.json({ error: code, message: WORDS[code] }, { status })
	}
	reply.headers.set('Cache-Control', 'private, no-store')
	reply.headers.set('X-Content-Type-Options', 'nosniff')
	for (const one of cookies) reply.headers.append('Set-Cookie', one)
	return reply
}
