// Entering with Google, Microsoft or GitHub. A Cloudflare Worker with a D1
// database; tests run it on Node. It keeps no name, address or password: see
// schema.sql for all there is, and README.md for how to install it.
//
//   the game ─ /start/google ─ Google ─ /callback/google ─ the game ─ /enter
//
// Nothing is written until the provider has vouched for somebody: what must
// be remembered on the way travels with the player, signed.
const MINUTE = 60e3, DAY = 86400e3
const TRAVEL = 10 * MINUTE, HANDOVER = 2 * MINUTE
const SESSION = 30 * DAY
const SESSIONS = 10
const BODY = 2048

// The least that each provider can be asked. "issued" says whether the token
// was written by the provider; "common" is every Microsoft account, personal
// or of a company, and each company signs with a name of its own.
export const PROVIDERS = {
	google: {
		door: 'https://accounts.google.com/o/oauth2/v2/auth', token: 'https://oauth2.googleapis.com/token',
		scope: 'openid', issued: c => ['https://accounts.google.com', 'accounts.google.com'].includes(c.iss)
	},
	microsoft: {
		door: 'https://login.microsoftonline.com/common/oauth2/v2.0/authorize', token: 'https://login.microsoftonline.com/common/oauth2/v2.0/token',
		scope: 'openid', issued: c => /^[0-9a-f-]{36}$/.test(c.tid) && c.iss === `https://login.microsoftonline.com/${c.tid}/v2.0`
	},
	github: {
		door: 'https://github.com/login/oauth/authorize', token: 'https://github.com/login/oauth/access_token',
		person: 'https://api.github.com/user'
	}
}

const WORDS = {
	request: 'Richiesta non valida.',
	session: 'Accesso scaduto. Entra di nuovo.',
	late: 'È passato troppo tempo. Riprova ad accedere.',
	origin: 'Origine non ammessa.',
	missing: 'Pagina inesistente.',
	broken: 'Qualcosa non ha funzionato. Riprova più tardi.'
}

class Refusal extends Error {
	constructor(status, code) {
		super(code)
		Object.assign(this, { status, code })
	}
}

// ---------------------------------------------------------------- signatures

const bytes = text => new TextEncoder().encode(text)
const text64 = raw => btoa(String.fromCharCode(...new Uint8Array(raw))).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '')
const raw64 = text => Uint8Array.from(atob(text.replace(/-/g, '+').replace(/_/g, '/')), c => c.charCodeAt(0))
const random = () => text64(crypto.getRandomValues(new Uint8Array(32)))
const digest = async text => text64(await crypto.subtle.digest('SHA-256', bytes(text)))

function signer(secret) {
	if (typeof secret !== 'string' || secret.length < 32) throw Error('SECRET must have at least 32 characters')
	const key = crypto.subtle.importKey('raw', bytes(secret), { name: 'HMAC', hash: 'SHA-256' }, false, ['sign', 'verify'])
	return {
		// Every use has a word of its own, so that no value serves as another.
		async mark(use, value) { return text64(await crypto.subtle.sign('HMAC', await key, bytes(`${use}|${value}`))) },
		async seal(use, value) {
			const body = text64(bytes(JSON.stringify(value)))
			return `${body}.${await this.mark(use, body)}`
		},
		async open(use, sealed, now) {
			const [, body, mark] = /^([\w-]{1,1000})\.([\w-]{43})$/.exec(sealed || '') || []
			if (!body || !await crypto.subtle.verify('HMAC', await key, raw64(mark), bytes(`${use}|${body}`))) return null
			const value = JSON.parse(new TextDecoder().decode(raw64(body)))
			return value.until > now ? value : null
		}
	}
}

// ----------------------------------------------------------------- providers

const keys = (env, name) => ({ id: env[`${name.toUpperCase()}_ID`], secret: env[`${name.toUpperCase()}_SECRET`] })

// Who the provider says it is: a code that never changes, and nothing else.
async function vouched(env, name, code, back, verifier, nonce, now) {
	const provider = PROVIDERS[name], { id, secret } = keys(env, name)
	const ask = async (url, options) => {
		const reply = await (env.fetch || fetch)(url, { ...options, redirect: 'manual', signal: AbortSignal.timeout(10e3) })
		if (!reply.ok) throw Error(`${name} answered ${reply.status}`)
		return reply.json()
	}
	const given = await ask(provider.token, {
		method: 'POST', headers: { Accept: 'application/json', 'Content-Type': 'application/x-www-form-urlencoded' },
		body: new URLSearchParams({ grant_type: 'authorization_code', client_id: id, client_secret: secret, code, redirect_uri: back, code_verifier: verifier }).toString()
	})
	if (provider.person) {
		if (!given.access_token) throw Error(`${name} gave no token`)
		// The public profile comes along. Only the number is read.
		const { id: number } = await ask(provider.person, { headers: { Authorization: `Bearer ${given.access_token}`, Accept: 'application/vnd.github+json', 'User-Agent': 'veil-accounts' } })
		if (!Number.isSafeInteger(number) || number <= 0) throw Error(`${name} gave no person`)
		return String(number)
	}
	// It comes straight from the provider under TLS and against our secret, so
	// its signature adds nothing (OpenID Connect Core 3.1.3.7, point 6).
	const claims = JSON.parse(new TextDecoder().decode(raw64(String(given.id_token).split('.')[1])))
	if (!provider.issued(claims) || claims.aud !== id || !(claims.exp * 1000 > now) || claims.nonce !== nonce
		|| typeof claims.sub !== 'string' || !claims.sub) throw Error(`${name} gave a wrong token`)
	// A company's codes are only its own; the others have one issuer.
	return claims.tid ? `${claims.tid}|${claims.sub}` : claims.sub
}

// ------------------------------------------------------------------- service

async function serve(request, env) {
	const url = new URL(request.url), now = env.now ? env.now() : Date.now(), sign = signer(env.SECRET)
	const [, step, name] = url.pathname.split('/')
	const known = Object.hasOwn(PROVIDERS, name || '') && keys(env, name).id && keys(env, name).secret
	const back = `${url.origin}/callback/${name}`
	const go = where => new Response(null, { status: 302, headers: { Location: where, 'Cache-Control': 'no-store', 'Referrer-Policy': 'no-referrer' } })
	// Always the page of the game, never an address that somebody asks for.
	const home = result => go(`${env.HOME}#accesso=${result}`)

	if (request.method === 'GET' && step === 'start' && known) {
		const challenge = url.searchParams.get('challenge') || ''
		if (!/^[\w-]{43}$/.test(challenge)) throw new Refusal(400, 'request')
		const seed = random(), provider = PROVIDERS[name], door = new URL(provider.door)
		const wanted = { client_id: keys(env, name).id, redirect_uri: back, response_type: 'code',
			state: await sign.seal('state', { name, challenge, seed, until: now + TRAVEL }),
			code_challenge: await digest(await sign.mark('pkce', seed)), code_challenge_method: 'S256',
			// Two people may share a device: always ask who is entering.
			prompt: 'select_account' }
		if (provider.scope) Object.assign(wanted, { scope: provider.scope, nonce: await sign.mark('nonce', seed) })
		for (const [key, value] of Object.entries(wanted)) door.searchParams.set(key, value)
		return go(door.href)
	}
	if (request.method === 'GET' && step === 'callback' && known) {
		const state = await sign.open('state', url.searchParams.get('state'), now)
		if (!state || state.name !== name) return home('tardi')
		const code = url.searchParams.get('code')
		if (!code) return home('no')
		let person
		try { person = await vouched(env, name, code, back, await sign.mark('pkce', state.seed), await sign.mark('nonce', state.seed), now) }
		catch (e) {
			console.error(e.message)
			return home('errore')
		}
		// Good only for the page that started, which holds the answer to the challenge.
		return home(await sign.seal('entry', { id: await sign.mark('person', `${name}|${person}`), name, challenge: state.challenge, until: now + HANDOVER }))
	}
	if (request.method !== 'POST' || name !== undefined || !Object.hasOwn(acts, step)) throw new Refusal(404, 'missing')
	const token = /^Bearer ([\w-]{43})$/.exec(request.headers.get('Authorization') || '')?.[1]
	const body = step === 'enter' ? await read(request) : null
	return Response.json(await acts[step]({ db: env.DB, sign, now, body, token: token && await digest(token) }))
}

const acts = {
	async enter({ db, sign, now, body }) {
		const entry = typeof body.code === 'string' && await sign.open('entry', body.code, now)
		if (!entry || typeof body.verifier !== 'string' || await digest(body.verifier) !== entry.challenge) throw new Refusal(401, 'late')
		const token = random()
		await db.batch([
			db.prepare('INSERT INTO users (id,provider,created) VALUES (?,?,?) ON CONFLICT DO NOTHING').bind(entry.id, entry.name, now),
			db.prepare('DELETE FROM sessions WHERE expires <= ?').bind(now),
			db.prepare('INSERT INTO sessions (token,user,expires) VALUES (?,?,?)').bind(await digest(token), entry.id, now + SESSION),
			db.prepare('DELETE FROM sessions WHERE user = ?1 AND token NOT IN (SELECT token FROM sessions WHERE user = ?1 ORDER BY expires DESC, rowid DESC LIMIT ?2)').bind(entry.id, SESSIONS)
		])
		return { provider: entry.name, token }
	},
	async me({ db, now, token }) {
		const user = await known(db, now, token)
		// A day more or less does not matter; a write for each visit would.
		if (user.expires < now + SESSION - DAY) await db.prepare('UPDATE sessions SET expires = ? WHERE token = ?').bind(now + SESSION, token).run()
		return { provider: user.provider }
	},
	async logout({ db, token }) {
		if (token) await db.prepare('DELETE FROM sessions WHERE token = ?').bind(token).run()
		return {}
	},
	async delete({ db, now, token }) {
		const user = await known(db, now, token)
		await db.batch([
			db.prepare('DELETE FROM sessions WHERE user = ?').bind(user.id),
			db.prepare('DELETE FROM users WHERE id = ?').bind(user.id)
		])
		return {}
	}
}

async function known(db, now, token) {
	const user = token && await db.prepare('SELECT users.id, users.provider, sessions.expires FROM sessions JOIN users ON users.id = sessions.user WHERE sessions.token = ? AND sessions.expires > ?').bind(token, now).first()
	if (!user) throw new Refusal(401, 'session')
	return user
}

async function read(request) {
	if (+request.headers.get('Content-Length') > BODY) throw new Refusal(413, 'request')
	const text = await request.text()
	let body
	try { body = text.length <= BODY && JSON.parse(text) } catch {}
	if (!body || typeof body !== 'object') throw new Refusal(400, 'request')
	return body
}

export default {
	async fetch(request, env) {
		const origin = request.headers.get('Origin'), ours = origin === new URL(env.HOME).origin
		let reply
		try {
			if (origin && !ours) throw new Refusal(403, 'origin')
			reply = request.method === 'OPTIONS' ? new Response(null, { status: 204, headers: { 'Access-Control-Allow-Methods': 'POST',
				'Access-Control-Allow-Headers': 'Authorization, Content-Type', 'Access-Control-Max-Age': '600' } }) : await serve(request, env)
		} catch (e) {
			// Only the reason, never what the player sent.
			if (!(e instanceof Refusal)) console.error(e.message)
			const { status, code } = e instanceof Refusal ? e : { status: 500, code: 'broken' }
			reply = Response.json({ error: code, message: WORDS[code] }, { status })
		}
		if (reply.status !== 302) {
			reply.headers.set('Cache-Control', 'no-store')
			reply.headers.set('X-Content-Type-Options', 'nosniff')
			reply.headers.set('Vary', 'Origin')
			if (ours) reply.headers.set('Access-Control-Allow-Origin', origin)
		}
		return reply
	}
}
