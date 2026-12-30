// The service on this machine, for the tests and for trials, with a pretended
// Entra. Not for the public.
//   node accounts/local.mjs <folder of the site>     then http://localhost:8080/
// The true Entra answers there when ENTRA_CLIENT is set.
import { createServer } from 'node:http'
import { createHash, generateKeyPairSync, randomUUID, sign } from 'node:crypto'
import { createReadStream, readdirSync, readFileSync, statSync } from 'node:fs'
import { extname, join, normalize } from 'node:path'
import { pathToFileURL } from 'node:url'
import { convertV4MiniflareOptions, Miniflare } from 'miniflare'
import { gatekeeper, workplace } from './entra.mjs'
import { answer } from './service.mjs'
import { queries, store } from './store.mjs'

export const TENANT = '11111111-2222-4333-8444-555555555555', CLIENT = '99999999-8888-4777-8666-555555555555'
// A company with its own tenant, and the application that lets any of them in.
export const FIRM = '22222222-3333-4444-8555-666666666666', WORK_CLIENT = '77777777-8888-4999-8aaa-bbbbbbbbbbbb', OFFICE = 'https://login.microsoftonline.com'
export const HOST = 'https://veil-pretended.ciamlogin.com'
const b64 = value => Buffer.from(typeof value === 'string' ? value : JSON.stringify(value)).toString('base64url')

// Vouches for whoever "people" names, as Entra would: a page to choose, a code
// that serves once and only with its verifier, tokens signed by a published key.
export function pretend(people) {
	const pair = kid => ({ kid, ...generateKeyPairSync('rsa', { modulusLength: 2048 }) })
	const codes = new Map()
	const world = {
		people, down: false, asked: 0, now: Date.now, pairs: [pair('one')],
		turn() { world.pairs = [pair(randomUUID())] },
		publish: () => ({ keys: world.pairs.map(p => ({ ...p.publicKey.export({ format: 'jwk' }), kid: p.kid, use: 'sig', issuer: p.issuer || `${OFFICE}/{tenantid}/v2.0` })) }),
		claims(name, nonce, more = {}) {
			const s = Math.floor(world.now() / 1000), { oid, email, idp, firm } = people[name]
			if (firm) return { iss: `${OFFICE}/${firm}/v2.0`, aud: WORK_CLIENT, tid: firm, sub: oid, iat: s, nbf: s, exp: s + 3600, name: 'unknown', oid, nonce, ver: '2.0', preferred_username: email, ...more }
			return { iss: `https://${TENANT}.ciamlogin.com/${TENANT}/v2.0`, aud: CLIENT, tid: TENANT, sub: createHash('sha256').update(`${oid}|${CLIENT}`).digest('base64url'),
				iat: s, nbf: s, exp: s + 3600, name: 'unknown', oid, nonce, ver: '2.0', ...(email && { email }), ...(idp && { idp }), ...more }
		},
		token(name, nonce, more, { header = {}, hash = 'sha256', key = world.pairs[0].privateKey } = {}) {
			const text = `${b64({ typ: 'JWT', alg: 'RS256', kid: world.pairs[0].kid, ...header })}.${b64(world.claims(name, nonce, more))}`
			return `${text}.${key ? sign(hash, Buffer.from(text), key).toString('base64url') : ''}`
		},
		settings: { tenant: TENANT, client: CLIENT, issuer: `https://${TENANT}.ciamlogin.com/${TENANT}/v2.0`, keys: `${HOST}/${TENANT}/discovery/v2.0/keys` },
		async keys() {
			world.asked++
			if (world.down) throw new TypeError('fetch failed')
			return Response.json(world.publish())
		},
		// What a browser asks of the pretended Entra. "choose" says who enters.
		async page(url, body, choose) {
			const { pathname, searchParams: q } = new URL(url), q_ = Object.fromEntries(q)
			const work = url.startsWith(OFFICE), at = work ? `${OFFICE}/organizations` : `${HOST}/${TENANT}`
			if (pathname.endsWith('/openid-configuration')) return { json: { issuer: work ? `${OFFICE}/{tenantid}/v2.0` : world.settings.issuer, authorization_endpoint: `${at}/oauth2/v2.0/authorize`,
				token_endpoint: `${at}/oauth2/v2.0/token`, end_session_endpoint: `${at}/oauth2/v2.0/logout`, jwks_uri: `${at}/discovery/v2.0/keys` } }
			if (pathname.endsWith('/authorize')) {
				const name = choose(q_), code = randomUUID()
				if (name) codes.set(code, { ...q_, name })
				return { to: `${q_.redirect_uri}#${new URLSearchParams(name ? { code, state: q_.state } : { error: 'access_denied', error_description: 'AADB2C90091', state: q_.state })}` }
			}
			if (pathname.endsWith('/token')) {
				const sent = Object.fromEntries(new URLSearchParams(body)), known = codes.get(sent.code)
				codes.delete(sent.code)
				if (!known || known.redirect_uri !== sent.redirect_uri || known.client_id !== sent.client_id || createHash('sha256').update(sent.code_verifier || '').digest('base64url') !== known.code_challenge)
					return { status: 400, json: { error: 'invalid_grant', error_description: 'no' } }
				const { oid, firm } = people[known.name]
				return { json: { token_type: 'Bearer', scope: known.scope, expires_in: 3600, access_token: 'not used', id_token: world.token(known.name, known.nonce),
					client_info: b64({ uid: oid, utid: firm || TENANT }) } }
			}
			if (pathname.endsWith('/logout')) return { to: q_.post_logout_redirect_uri }
			return { status: 404, json: {} }
		}
	}
	return world
}

// The tables of migrations/, in the engine that D1 has here and in the cloud.
export async function database(folder) {
	const engine = new Miniflare(convertV4MiniflareOptions({ modules: true, script: 'export default {}', compatibilityDate: '2026-12-01', cf: false, d1Databases: ['DB'], d1Persist: folder || false }))
	const db = await engine.getD1Database('DB'), q = queries(db)
	if (!await q`SELECT 1 FROM sqlite_master WHERE name = 'utenti'`.first()) await db.batch(migrations().map(line => db.prepare(line)))
	return { db, q: async (...all) => (await q(...all).all()).results, close: () => engine.dispose() }
}
export function migrations() {
	const folder = new URL('migrations/', import.meta.url)
	return readdirSync(folder).sort().flatMap(name => readFileSync(new URL(name, folder), 'utf8').replace(/--.*$/gm, '').split(';').map(l => l.trim()).filter(Boolean))
}

export const trial = (SITE, people, { db }) => {
	const world = pretend(people)
	const env = { SITE, ENTRA_CLIENT: CLIENT, ENTRA_AUTHORITY: `${HOST}/${TENANT}`, store: store(db), gate: gatekeeper(world.settings, () => world.keys()),
		work: { client: WORK_CLIENT, authority: `${OFFICE}/organizations`, gate: workplace({ client: WORK_CLIENT, keys: `${OFFICE}/organizations/discovery/v2.0/keys` }, () => world.keys()) }, log() {} }
	return { world, env }
}

// The service behind a server of Node.
export async function api(req, res, env) {
	const parts = []
	for await (const part of req) parts.push(part)
	const reply = await answer(new Request(`${env.SITE}${req.url}`, { method: req.method, headers: req.headers, ...(parts.length ? { body: Buffer.concat(parts) } : {}) }), env)
	const cookies = reply.headers.getSetCookie()
	res.writeHead(reply.status, { ...Object.fromEntries(reply.headers), ...(cookies.length ? { 'set-cookie': cookies } : {}) })
	res.end(Buffer.from(await reply.arrayBuffer()))
}

const TYPES = { '.html': 'text/html; charset=utf-8', '.js': 'text/javascript', '.css': 'text/css', '.wasm': 'application/wasm', '.png': 'image/png', '.jpg': 'image/jpeg', '.mp3': 'audio/mpeg', '.woff2': 'font/woff2' }
// The files of the site and the service at one address, as in production.
export const serve = (root, env) => createServer(async (req, res) => {
	const { pathname } = new URL(req.url, env.SITE)
	if (!/^\/(api|auth|riservato)\//.test(pathname)) {
		let file = join(root, normalize(decodeURIComponent(pathname)))
		try {
			if (statSync(file).isDirectory()) file = join(file, 'index.html')
			res.writeHead(200, { 'Content-Type': TYPES[extname(file)] || 'application/octet-stream', 'Content-Length': statSync(file).size, 'Cache-Control': 'no-cache' })
			createReadStream(file).pipe(res)
		} catch { res.writeHead(404).end() }
		return
	}
	if (env.cut?.()) return req.destroy()
	return api(req, res, env)
})
export const listen = (server, port = 0) => new Promise(done => server.listen(port, '127.0.0.1', () => done(server.address().port)))

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
	const env = trial('http://localhost:8080', {}, await database(process.env.DATABASE)).env
	if (process.env.ENTRA_CLIENT) {
		const { vars } = JSON.parse(readFileSync(new URL('wrangler.jsonc', import.meta.url), 'utf8').replace(/^\s*\/\/.*$/gm, '')).env.prova, client = process.env.ENTRA_CLIENT
		Object.assign(env, { ENTRA_CLIENT: client, ENTRA_AUTHORITY: vars.ENTRA_AUTHORITY, log: console.error,
			gate: gatekeeper({ tenant: vars.ENTRA_TENANT, client, issuer: vars.ENTRA_ISSUER, keys: vars.ENTRA_KEYS }) })
	}
	await listen(serve(process.argv[2] || '.', env), 8080)
	console.log('http://localhost:8080/')
}
