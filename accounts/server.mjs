// The accounts of the players: username, password and an e-mail address kept
// only for a future recovery. One process, one SQLite file, nothing to install
// besides Node. It speaks plain HTTP to a reverse proxy that holds the TLS
// certificate. See README.md in this folder.
import { createServer } from 'node:http'
import { createHash, randomBytes, scrypt, timingSafeEqual } from 'node:crypto'
import { isIPv6 } from 'node:net'
import { DatabaseSync } from 'node:sqlite'
import { pathToFileURL } from 'node:url'

// NIST SP 800-63B-4 asks 15 characters where the password is the only factor,
// and no rules about capitals, digits or signs.
export const SHORTEST = 15
const LONGEST = 128
// OWASP's first choice for scrypt: 2^17, 8, 1 takes 128 MB for each password.
const COST = { log: 17, r: 8, p: 1 }
const AT_ONCE = 2, IN_LINE = 16
const MINUTE = 60e3, DAY = 86400e3
const SESSION = 30 * DAY
const SESSIONS = 10
const BODY = 4096
// How many tries, and in how long. Failures only, except for "fresh", the registrations.
const LIMITS = { place: [30, 15 * MINUTE], pair: [8, 15 * MINUTE], account: [100, 60 * MINUTE], fresh: [5, 60 * MINUTE] }

const WORDS = {
	request: 'Richiesta non valida.',
	username: 'Lo username ha da 3 a 20 caratteri: lettere senza accenti, cifre, punto, trattino e trattino basso.',
	taken: 'Questo username è già preso.',
	email: 'Controlla l’indirizzo e-mail.',
	short: `La password deve avere almeno ${SHORTEST} caratteri. Una frase va benissimo.`,
	long: `La password può avere al massimo ${LONGEST} caratteri.`,
	guessable: 'Questa password è troppo facile da indovinare. Scegline un’altra.',
	adult: 'Il gioco è riservato a chi ha almeno 18 anni.',
	wrong: 'Username o password non corretti.',
	password: 'La password attuale non è corretta.',
	session: 'Accesso scaduto. Entra di nuovo.',
	slow: 'Troppi tentativi. Riprova più tardi.',
	busy: 'Il servizio è occupato. Riprova tra poco.',
	origin: 'Origine non ammessa.',
	missing: 'Pagina inesistente.',
	broken: 'Qualcosa non ha funzionato. Riprova più tardi.'
}

class Refusal extends Error {
	constructor(status, code, after = 0) {
		super(code)
		Object.assign(this, { status, code, after })
	}
}

// ---------------------------------------------------------------- passwords

let running = 0
const line = []
async function turn(work) {
	if (running >= AT_ONCE) {
		if (line.length >= IN_LINE) throw new Refusal(503, 'busy', 5)
		await new Promise(go => line.push(go))
	} else running++
	try { return await work() } finally {
		const next = line.shift()
		if (next) next()
		else running--
	}
}

const derive = (password, salt, { log, r, p }) => turn(() => new Promise((done, fail) =>
	scrypt(password.normalize('NFC'), salt, 32, { N: 2 ** log, r, p, maxmem: 256 * 2 ** log * r }, (e, key) => e ? fail(e) : done(key))))

// The cost is written beside the hash, so it can be raised without a reset.
export async function seal(password, cost = COST) {
	const salt = randomBytes(16)
	const key = await derive(password, salt, cost)
	return ['scrypt', cost.log, cost.r, cost.p, salt.toString('base64'), key.toString('base64')].join('$')
}

export async function matches(password, sealed) {
	const [, log, r, p, salt, key] = sealed.split('$')
	const found = await derive(password, Buffer.from(salt, 'base64'), { log: +log, r: +r, p: +p })
	return timingSafeEqual(found, Buffer.from(key, 'base64'))
}

// Whoever asks for a name that does not exist waits as long as the others.
const NOBODY = ['scrypt', COST.log, COST.r, COST.p, randomBytes(16).toString('base64'), randomBytes(32).toString('base64')].join('$')

const COMMON = ['passwordpassword', 'password1234567', 'qwertyuiopasdfgh', 'qwertyuiopasdfghjkl', '1q2w3e4r5t6y7u8i', '1qaz2wsx3edc4rfv',
	'iloveyouiloveyou', 'correcthorsebatterystaple', 'echoesoftheveil', 'ilresenzanome', 'nelmezzodelcammin', 'nelmezzodelcammindinostravita']

function choose(password, username, email) {
	const letters = [...password.normalize('NFC')]
	if (letters.length < SHORTEST) throw new Refusal(400, 'short')
	if (letters.length > LONGEST) throw new Refusal(400, 'long')
	const plain = password.toLowerCase().replace(/[^\p{L}\p{N}]/gu, '')
	const own = [username, email, email.split('@')[0]].map(w => w.toLowerCase().replace(/[^\p{L}\p{N}]/gu, ''))
	// A short word said over and over, or one long run such as 123456 or fedcba.
	const again = /^(.{1,8}?)\1+.{0,7}$/u.exec(plain)
	const echo = again && plain.slice(again[1].length) === plain.slice(0, -again[1].length)
	const steps = [...plain].slice(1).map((c, i) => c.codePointAt(0) - [...plain][i].codePointAt(0))
	const run = steps.filter(s => s === 1 || s === -1).length >= steps.length * .8
	if (plain.length < 4 || new Set(plain).size < 5 || echo || run || COMMON.includes(plain) || own.includes(plain))
		throw new Refusal(400, 'guessable')
	return password
}

// ------------------------------------------------------------------- limits

function limiter(now) {
	const seen = new Map()
	return {
		// Counted before the answer is known, so that many tries sent together
		// do not slip through; a good one is given back.
		take(kind, who) {
			const [most, span] = LIMITS[kind], key = `${kind} ${who}`, t = now()
			if (seen.size > 50000) for (const [k, v] of seen) if (v.until <= t) seen.delete(k)
			let entry = seen.get(key)
			if (!entry || entry.until <= t) seen.set(key, entry = { n: 0, until: t + span })
			if (entry.n >= most) throw new Refusal(429, 'slow', Math.ceil((entry.until - t) / 1000))
			entry.n++
			return () => { entry.n-- }
		}
	}
}

// One household has a whole /64 of IPv6 addresses.
export function place(ip) {
	ip = ip.replace(/^::ffff:(?=\d+\.)/i, '')
	if (!isIPv6(ip)) return ip
	const [head, tail] = ip.split('%')[0].split('::')
	const left = head ? head.split(':') : [], right = tail ? tail.split(':') : []
	const all = tail === undefined ? left : [...left, ...Array(Math.max(0, 8 - left.length - right.length)).fill('0'), ...right]
	return all.slice(0, 4).map(n => parseInt(n, 16).toString(16)).join(':') + '::/64'
}

// ----------------------------------------------------------------- accounts

const hashed = token => createHash('sha256').update(token).digest('hex')

export function accounts({ file = ':memory:', now = Date.now, log = () => {} } = {}) {
	const db = new DatabaseSync(file)
	db.exec(`PRAGMA journal_mode = WAL; PRAGMA foreign_keys = ON; PRAGMA busy_timeout = 3000; PRAGMA secure_delete = ON;
		CREATE TABLE IF NOT EXISTS users (
			id INTEGER PRIMARY KEY AUTOINCREMENT,
			username TEXT NOT NULL UNIQUE COLLATE NOCASE,
			password TEXT NOT NULL,
			email TEXT NOT NULL,
			email_checked INTEGER NOT NULL DEFAULT 0,
			adult_since INTEGER NOT NULL,
			created INTEGER NOT NULL) STRICT;
		CREATE TABLE IF NOT EXISTS sessions (
			token TEXT PRIMARY KEY,
			user INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
			expires INTEGER NOT NULL) STRICT;
		CREATE INDEX IF NOT EXISTS sessions_of ON sessions(user);`)
	const ask = {
		named: db.prepare('SELECT * FROM users WHERE username = ?'),
		add: db.prepare('INSERT INTO users (username,password,email,adult_since,created) VALUES (?,?,?,?,?)'),
		repass: db.prepare('UPDATE users SET password = ? WHERE id = ? AND password = ?'),
		mail: db.prepare('UPDATE users SET email = ?, email_checked = 0 WHERE id = ?'),
		remove: db.prepare('DELETE FROM users WHERE id = ?'),
		// Nobody enters with a password that was changed while it was checked.
		enter: db.prepare('INSERT INTO sessions (token,user,expires) SELECT ?, id, ? FROM users WHERE id = ? AND password = ?'),
		who: db.prepare('SELECT users.*, sessions.token, sessions.expires FROM sessions JOIN users ON users.id = sessions.user WHERE sessions.token = ? AND sessions.expires > ?'),
		stay: db.prepare('UPDATE sessions SET expires = ? WHERE token = ?'),
		leave: db.prepare('DELETE FROM sessions WHERE token = ?'),
		old: db.prepare('DELETE FROM sessions WHERE expires <= ?'),
		others: db.prepare('DELETE FROM sessions WHERE user = ? AND token <> ?'),
		spare: db.prepare('DELETE FROM sessions WHERE user = ?1 AND token NOT IN (SELECT token FROM sessions WHERE user = ?1 ORDER BY expires DESC, rowid DESC LIMIT ?2)')
	}
	const limit = limiter(now)

	const text = (body, key, most) => {
		const value = body[key]
		if (typeof value !== 'string' || value.length > most) throw new Refusal(400, 'request')
		return value
	}
	const address = body => {
		const value = text(body, 'email', 1000).trim()
		if (value.length > 254 || !/^[^\s@<>()",;:\\[\]]{1,64}@([a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?\.)+[a-z][a-z0-9-]{0,61}[a-z0-9]$/i.test(value)) throw new Refusal(400, 'email')
		return value
	}
	const enter = (id, password) => {
		const token = randomBytes(32).toString('base64url')
		ask.old.run(now())
		if (!ask.enter.run(hashed(token), now() + SESSION, id, password).changes) throw new Refusal(401, 'wrong')
		ask.spare.run(id, SESSIONS)
		return token
	}
	// Every place where a password is tried counts towards the same limits.
	const check = async (password, user, name, ip, code) => {
		const back = [limit.take('place', ip), limit.take('pair', `${ip} ${name}`), limit.take('account', name)]
		let good = false
		try { good = await matches(password, user ? user.password : NOBODY) && !!user }
		catch (e) { back.forEach(give => give()); throw e }
		if (!good) {
			log('wrong-password', ip)
			throw new Refusal(code === 'wrong' ? 401 : 403, code)
		}
		back.forEach(give => give())
	}
	const known = token => {
		const user = token && ask.who.get(hashed(token), now())
		if (!user) throw new Refusal(401, 'session')
		return user
	}
	// Enough to recognise one's own address, not to read it on a shared screen.
	const veiled = email => email.replace(/^(.)[^@]*/, '$1…')

	const acts = {
		async register(body, _, ip) {
			const username = text(body, 'username', 100).trim()
			if (!/^[a-z0-9][a-z0-9._-]{1,18}[a-z0-9]$/i.test(username)) throw new Refusal(400, 'username')
			const email = address(body)
			const password = choose(text(body, 'password', 1000), username, email)
			if (body.adult !== true) throw new Refusal(400, 'adult')
			// Looking for a free name costs a try, not one of the registrations.
			const back = limit.take('place', ip)
			if (ask.named.get(username)) throw new Refusal(409, 'taken')
			back()
			limit.take('fresh', ip)
			const sealed = await seal(password)
			let id
			try { id = ask.add.run(username, sealed, email, now(), now()).lastInsertRowid }
			catch (e) {
				if (ask.named.get(username)) throw new Refusal(409, 'taken')
				throw e
			}
			log('registered', ip)
			return { username, token: enter(id, sealed) }
		},
		async login(body, _, ip) {
			const username = text(body, 'username', 100).trim()
			const password = text(body, 'password', 1000)
			const user = ask.named.get(username)
			await check(password, user, username.toLowerCase(), ip, 'wrong')
			return { username: user.username, token: enter(user.id, user.password) }
		},
		async me(_, token) {
			const user = known(token)
			ask.stay.run(now() + SESSION, user.token)
			return { username: user.username, email: veiled(user.email) }
		},
		async logout(_, token) {
			if (token) ask.leave.run(hashed(token))
			return {}
		},
		async password(body, token, ip) {
			const user = known(token)
			const next = choose(text(body, 'next', 1000), user.username, user.email)
			await check(text(body, 'password', 1000), user, user.username.toLowerCase(), ip, 'password')
			const sealed = await seal(next)
			if (!ask.repass.run(sealed, user.id, user.password).changes) throw new Refusal(403, 'password')
			ask.others.run(user.id, user.token)
			return {}
		},
		async email(body, token, ip) {
			const user = known(token), email = address(body)
			await check(text(body, 'password', 1000), user, user.username.toLowerCase(), ip, 'password')
			ask.mail.run(email, user.id)
			return { email: veiled(email) }
		},
		async delete(body, token, ip) {
			const user = known(token)
			await check(text(body, 'password', 1000), user, user.username.toLowerCase(), ip, 'password')
			ask.remove.run(user.id)
			log('deleted', ip)
			return {}
		}
	}
	return { db, acts, close: () => db.close() }
}

// --------------------------------------------------------------------- HTTP

async function read(req) {
	if (!/^application\/json\b/i.test(req.headers['content-type'] || '')) throw new Refusal(415, 'request')
	const parts = []
	let size = 0
	for await (const part of req) {
		if ((size += part.length) > BODY) throw new Refusal(413, 'request')
		parts.push(part)
	}
	let body
	try { body = JSON.parse(Buffer.concat(parts).toString('utf8')) } catch { throw new Refusal(400, 'request') }
	if (!body || typeof body !== 'object' || Array.isArray(body)) throw new Refusal(400, 'request')
	return body
}

export function serve({ origins, proxy = false, log = () => {}, ...rest }) {
	const store = accounts({ log, ...rest })
	const server = createServer({ headersTimeout: 10e3, requestTimeout: 15e3, maxHeaderSize: 8192 }, async (req, res) => {
		const origin = req.headers.origin
		const say = (status, value, more = {}) => {
			res.writeHead(status, { 'Content-Type': 'application/json; charset=utf-8', 'Cache-Control': 'no-store',
				'X-Content-Type-Options': 'nosniff', Vary: 'Origin', ...more })
			res.end(value ? JSON.stringify(value) : undefined)
		}
		const cors = origin && origins.includes(origin) ? { 'Access-Control-Allow-Origin': origin, 'Access-Control-Expose-Headers': 'Retry-After' } : {}
		try {
			if (origin && !origins.includes(origin)) throw new Refusal(403, 'origin')
			if (req.method === 'OPTIONS') return say(204, null, { ...cors, 'Access-Control-Allow-Methods': 'POST',
				'Access-Control-Allow-Headers': 'Authorization, Content-Type', 'Access-Control-Max-Age': '600' })
			if (req.method === 'GET' && req.url === '/health') return say(200, { ok: true })
			const name = req.url.slice(1)
			if (req.method !== 'POST' || !Object.hasOwn(store.acts, name)) throw new Refusal(404, 'missing')
			// The proxy adds the true address at the end; what comes before is the caller's word.
			const sent = proxy ? String(req.headers['x-forwarded-for'] || '').split(',').at(-1).trim() : ''
			const ip = place(sent || req.socket.remoteAddress || '')
			const token = /^Bearer ([\w-]{43})$/.exec(req.headers.authorization || '')?.[1]
			say(200, await store.acts[name](await read(req), token, ip), cors)
		} catch (e) {
			const known = e instanceof Refusal
			if (!known) log('error', e.code || e.name)
			if (res.headersSent || res.destroyed) return res.destroy()
			const { status, code, after } = known ? e : { status: 500, code: 'broken' }
			say(status, { error: code, message: WORDS[code] }, { ...cors, ...(after ? { 'Retry-After': String(after) } : {}),
				...(status === 413 ? { Connection: 'close' } : {}) })
		}
	})
	server.on('close', store.close)
	return { server, store }
}

if (import.meta.url === pathToFileURL(process.argv[1] || '').href) {
	const { VEIL_ORIGINS, VEIL_DB = 'accounts.db', VEIL_HOST = '127.0.0.1', VEIL_PORT = '8787', VEIL_PROXY } = process.env
	const origins = (VEIL_ORIGINS || 'https://servisys.github.io').split(',').map(o => o.trim())
	// The file holds addresses and hashes: only this user may read it.
	process.umask(0o077)
	const log = (event, detail) => console.log(`${new Date().toISOString()} ${event} ${detail}`)
	const { server } = serve({ origins, proxy: VEIL_PROXY === '1', log, file: VEIL_DB })
	server.listen(+VEIL_PORT, VEIL_HOST, () => log('listening', `${VEIL_HOST}:${server.address().port}`))
	for (const signal of ['SIGINT', 'SIGTERM']) process.on(signal, () => { server.close(() => process.exit(0)); server.closeIdleConnections() })
}
