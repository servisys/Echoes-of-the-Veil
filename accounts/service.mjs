// The accounts of the game. The way in is Layer3 Giochi, on Microsoft Entra:
// the page brings a token, this service checks it, opens a session of its own
// and forgets the token. README.md tells the whole path.
//
//   page ─ start ─ Entra ─ page ─ enter ─ game ─ sync, sync, sync …
//
// Requests are POST, with JSON, from the page of the game only.
import { createHash, randomBytes } from 'node:crypto'
import { SEATS } from './store.mjs'

const MINUTE = 60e3, DAY = 86400e3
const SESSION = 90 * DAY
// How long a way in counts as just proven.
const PROOF = 10 * MINUTE
const BODY = 3 << 20, SAVE = 200000

const WORDS = {
	request: 'Richiesta non valida.',
	origin: 'Origine non ammessa.',
	missing: 'Pagina inesistente.',
	session: 'Accesso scaduto. Entra di nuovo.',
	token: 'L’accesso non è riuscito. Riprova da ENTRA.',
	entra: 'Layer3 Giochi in questo momento non risponde. Riprova fra poco.',
	another: 'Questo non è l’account che ha già quella email. Per unirli entra nel modo che hai usato la prima volta.',
	proof: 'Prima serve una conferma: entra di nuovo con il tuo account.',
	stranger: 'Non è lo stesso account con cui stai giocando.',
	elsewhere: 'Questa email è già di un altro account. Per unirli usa l’accesso con cui entri in quello.',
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

const digest = text => createHash('sha256').update(text).digest('base64url')
const random = () => randomBytes(32).toString('base64url')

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

const acts = {
	// The nonce is the digest of what only this browser holds, and carries the
	// reason of the trip: a token got for one reason serves for no other.
	async start({ env, body, set }) {
		const { purpose } = body
		must(PURPOSES.includes(purpose))
		const trip = `${random()}.${purpose}`
		set(cookie('trip', trip, PROOF))
		// A database that sleeps has the time of the trip to wake up.
		env.store.wake().catch(() => {})
		return { nonce: digest(trip), client: env.ENTRA_CLIENT, authority: env.ENTRA_AUTHORITY }
	},

	async enter({ env, request, body, now, set, session }) {
		const trip = read(request, 'trip'), purpose = trip.split('.')[1]
		if (!PURPOSES.includes(purpose) || typeof body.token !== 'string') throw new Refusal(401, 'token')
		const nonce = digest(trip)
		set(drop('trip'))
		let who
		try { who = await env.gate(body.token, nonce, now) } catch (e) {
			note(env, e)
			// Not reached, rather than refused.
			const lost = e instanceof TypeError || ['TimeoutError', 'AbortError'].includes(e.name) || ['ERR_JWKS_TIMEOUT', 'ERR_JOSE_GENERIC', 'ERR_JWKS_INVALID'].includes(e.code)
			throw lost ? new Refusal(503, 'entra') : new Refusal(401, 'token')
		}
		if (!await env.store.spend(nonce, now, now + 2 * PROOF)) throw new Refusal(401, 'token')

		if (purpose === 'enter') {
			const token = random(), next = random(), pending = read(request, 'wait')
			const { result, player } = await env.store.enter(who, { now, token: digest(token), until: now + SESSION,
				next: digest(next), pending: pending && digest(pending) })
			if (result === 'another') throw new Refusal(409, 'another')
			if (result === 'confirm') {
				set(cookie('wait', next, PROOF))
				return { result }
			}
			if (pending) set(drop('wait'))
			const old = read(request, 'session')
			if (old) await env.store.leave(digest(old))
			set(cookie('session', token, SESSION))
			return { result, player }
		}
		const { player, key, proven } = await session()
		if (purpose === 'prove') {
			if (!await env.store.prove(player, key, who, now)) throw new Refusal(409, 'stranger')
			return { result: 'proven', player }
		}
		if (proven < now - PROOF) throw new Refusal(403, 'proof')
		const next = random(), result = await env.store.link(player, who, { now, next: digest(next) })
		if (result === 'elsewhere') throw new Refusal(409, 'elsewhere')
		if (result === 'choose') set(cookie('wait', next, PROOF))
		return { result, player }
	},

	async me({ env, request, now, session }) {
		const { player, proven } = await session()
		const wait = read(request, 'wait')
		return { player, proven: proven >= now - PROOF, ...await env.store.about(player, now), choice: wait ? await env.store.sides(player, digest(wait), now) : null }
	},

	async sync({ env, body, now, session }) {
		const { player } = await session()
		const push = list(body.push, SEATS).map(({ id, base, data, note, chosen }) => { must(ID.test(id) && whole(base)); return { id, base, chosen: chosen === true, ...character(data, note) } })
		const drop = list(body.drop, 100).map(({ id, base }) => { must(ID.test(id) && whole(base)); return { id, base } })
		const hold = list(body.hold, SEATS).map(({ id, version }) => { must(ID.test(id) && whole(version)); return { id, version } })
		const aside = list(body.aside, SEATS).map(({ data, note }) => character(data, note))
		must(new Set(push.map(p => p.id)).size === push.length)
		const done = await env.store.sync(player, { push, drop, hold, aside }, now)
		if (!done) throw new Refusal(401, 'session')
		return { player, ...done }
	},

	async choose({ env, request, body, now, set, session }) {
		const { player } = await session()
		must(['mine', 'other'].includes(body.keep))
		if (!await env.store.choose(player, digest(read(request, 'wait')), body.keep, now)) throw new Refusal(409, 'late')
		set(drop('wait'))
		return { result: 'linked' }
	},

	async restore({ env, body, now, session }) {
		const { player } = await session()
		must(typeof body.id === 'string' && body.id.length === 36)
		const result = await env.store.restore(player, body.id, now)
		if (result !== 'back') throw result === 'full' ? new Refusal(409, 'full') : new Refusal(404, 'late')
		return {}
	},

	async leave({ env, request, set }) {
		const token = read(request, 'session')
		if (token) await env.store.leave(digest(token))
		for (const name of Object.keys(COOKIES)) set(drop(name))
		return {}
	},

	// Who changes their mind about joining two accounts.
	async forget({ set }) {
		set(drop('wait'))
		return {}
	},

	async erase({ env, now, set, session }) {
		const { player, proven } = await session()
		if (proven < now - PROOF) throw new Refusal(403, 'proof')
		await env.store.erase(player)
		for (const name of Object.keys(COOKIES)) set(drop(name))
		return {}
	}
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

// env: SITE, ENTRA_CLIENT, ENTRA_AUTHORITY, gate (entra.mjs), store (store.mjs)
export async function answer(request, env) {
	const now = env.now ? env.now() : Date.now(), cookies = [], set = one => cookies.push(one)
	let reply
	try {
		const act = /^\/api\/(\w+)$/.exec(new URL(request.url).pathname)?.[1]
		if (request.method !== 'POST' || !Object.hasOwn(acts, act || '')) throw new Refusal(404, 'missing')
		// Another site can neither write this header without asking first, which
		// is never granted, nor pretend to be this origin. SameSite is the third lock.
		if (request.headers.get('Origin') !== env.SITE || request.headers.get('X-Veil') !== '1'
			|| !/^application\/json\b/.test(request.headers.get('Content-Type') || '')) throw new Refusal(403, 'origin')
		const body = await content(request)
		const session = async () => {
			const token = read(request, 'session'), key = token && digest(token)
			const known = key && await env.store.known(key, now)
			if (!known) throw new Refusal(401, 'session')
			// Whoever plays stays inside. A day more or less does not matter; a
			// write for each request would.
			if (known.until < now + SESSION - DAY) {
				await env.store.stay(key, now + SESSION)
				set(cookie('session', token, SESSION))
			}
			return { ...known, key }
		}
		reply = Response.json(await acts[act]({ env, request, body, now, set, session }))
	} catch (e) {
		// Only the reason, never what the player sent.
		if (!(e instanceof Refusal)) note(env, e)
		const { status, code } = e instanceof Refusal ? e : { status: 500, code: 'broken' }
		reply = Response.json({ error: code, message: WORDS[code] }, { status })
	}
	reply.headers.set('Cache-Control', 'no-store')
	reply.headers.set('X-Content-Type-Options', 'nosniff')
	for (const one of cookies) reply.headers.append('Set-Cookie', one)
	return reply
}
