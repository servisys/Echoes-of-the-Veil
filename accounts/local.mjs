// The service on this machine, for trials: Node in the place of the Worker and
// SQLite in the place of D1. Not for the public.
import { createServer } from 'node:http'
import { readFileSync } from 'node:fs'
import { DatabaseSync } from 'node:sqlite'
import service from './service.mjs'

export function database() {
	const db = new DatabaseSync(':memory:')
	db.exec(readFileSync(new URL('schema.sql', import.meta.url), 'utf8'))
	const prepare = (sql, values = []) => ({
		bind: (...given) => prepare(sql, given),
		first: async () => db.prepare(sql).get(...values) ?? null,
		run: async () => db.prepare(sql).run(...values)
	})
	return { db, prepare, async batch(all) {
		db.exec('BEGIN')
		try { for (const one of all) await one.run(); db.exec('COMMIT') } catch (e) { db.exec('ROLLBACK'); throw e }
	} }
}

export const listen = (server, port = 0) => new Promise(done => server.listen(port, '127.0.0.1', () => done(`http://127.0.0.1:${server.address().port}`)))

export const local = env => createServer(async (req, res) => {
	const parts = []
	for await (const part of req) parts.push(part)
	const reply = await service.fetch(new Request(`http://${req.headers.host}${req.url}`, { method: req.method, headers: req.headers,
		...(parts.length ? { body: Buffer.concat(parts) } : {}) }), env)
	res.writeHead(reply.status, Object.fromEntries(reply.headers))
	res.end(Buffer.from(await reply.arrayBuffer()))
})

// Providers that vouch for whoever "people" names, and check what they are sent
// as the true ones would. "door" plays the page where one chooses an account.
export function pretend(people) {
	const codes = new Map(), asked = []
	const hash = async text => Buffer.from(await crypto.subtle.digest('SHA-256', new TextEncoder().encode(text))).toString('base64url')
	return {
		people, asked, change: claims => claims,
		door(where, name) {
			const url = new URL(where), q = Object.fromEntries(url.searchParams), code = crypto.randomUUID()
			codes.set(code, { ...q, name })
			return `${q.redirect_uri}?${new URLSearchParams({ code, state: q.state })}`
		},
		async fetch(url, { headers, body }) {
			asked.push(url)
			if (url === 'https://api.github.com/user') return Response.json({ id: people.github, login: 'oda-vera', name: 'Oda Vera', email: 'oda@example.org' })
			const sent = Object.fromEntries(new URLSearchParams(body)), known = codes.get(sent.code)
			codes.delete(sent.code)
			if (!known || known.redirect_uri !== sent.redirect_uri || known.client_id !== sent.client_id || sent.client_secret !== `secret of ${known.name}`
				|| await hash(sent.code_verifier) !== known.code_challenge) return Response.json({ error: 'invalid_grant' }, { status: 400 })
			if (known.name === 'github') return Response.json({ access_token: 'gho_x' })
			const tid = '9188040d-6c67-4c5b-b112-36a304b66dad'
			const claims = this.change({ aud: sent.client_id, sub: people[known.name], nonce: known.nonce, exp: 9e9,
				...(known.name === 'google' ? { iss: 'https://accounts.google.com' } : { iss: `https://login.microsoftonline.com/${tid}/v2.0`, tid }) })
			return Response.json({ id_token: `x.${Buffer.from(JSON.stringify(claims)).toString('base64url')}.x` })
		}
	}
}

export const trial = (HOME, people) => {
	const world = pretend(people)
	return { world, env: { HOME, DB: database(), SECRET: 'a secret only for trials, not for the public', fetch: world.fetch.bind(world),
		...Object.fromEntries(Object.keys(people).flatMap(n => [[`${n.toUpperCase()}_ID`, `id of ${n}`], [`${n.toUpperCase()}_SECRET`, `secret of ${n}`]])) } }
}
