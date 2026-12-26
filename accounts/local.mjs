// The service on this machine, for trials, with pretended providers and
// memories. Not for the public.
import { createServer } from 'node:http'
import { readFileSync } from 'node:fs'
import { DatabaseSync } from 'node:sqlite'
import service from './service.mjs'
import { cosmosStore } from './store-cosmos.mjs'
import { sqlStore } from './store-sql.mjs'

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

// As much of a Cosmos DB container as store-cosmos.mjs uses, with its refusals.
export function container() {
	const all = new Map(), refuse = code => { throw Object.assign(Error(`Cosmos ${code}`), { code }) }
	let stamp = 0
	const put = value => { all.set(value.id, JSON.stringify({ ...value, _etag: `"${++stamp}"`, _ts: stamp })); return { resource: JSON.parse(all.get(value.id)) } }
	return {
		items: {
			create: async value => all.has(value.id) ? refuse(409) : put(value),
			query: ({ parameters }) => ({ fetchAll: async () => ({ resources: [...all.values()].map(v => JSON.parse(v)).filter(v => !parameters || v.user === parameters[0].value) }) })
		},
		item: id => ({
			// The true one answers 404 here without failing; the others fail.
			read: async () => ({ resource: all.has(id) ? JSON.parse(all.get(id)) : undefined, statusCode: all.has(id) ? 200 : 404 }),
			replace: async (value, { accessCondition } = {}) => {
				if (!all.has(id)) refuse(404)
				if (accessCondition && accessCondition.condition !== JSON.parse(all.get(id))._etag) refuse(412)
				return put(value)
			},
			delete: async () => all.delete(id) || refuse(404)
		})
	}
}

// The two memories, and what each holds, for the tests: { users, sessions }.
export const MEMORIES = {
	sql() {
		const d = database(), rows = table => d.db.prepare(`SELECT * FROM ${table}`).all()
		return { store: sqlStore(d), rows: async () => ({ users: rows('users'), sessions: rows('sessions') }) }
	},
	cosmos(box = container()) {
		return { store: cosmosStore(box), async rows() {
			const all = (await box.items.query({ query: 'SELECT * FROM c' }).fetchAll()).resources
			return { users: all.filter(v => v.id.startsWith('u-')), sessions: all.filter(v => v.id.startsWith('s-')) }
		} }
	}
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

export const trial = (GAME, people, memory = MEMORIES.sql()) => {
	const world = pretend(people)
	return { world, rows: memory.rows, env: { GAME, store: memory.store, SECRET: 'a secret only for trials, not for the public', fetch: world.fetch.bind(world),
		...Object.fromEntries(Object.keys(people).flatMap(n => [[`${n.toUpperCase()}_ID`, `id of ${n}`], [`${n.toUpperCase()}_SECRET`, `secret of ${n}`]])) } }
}
