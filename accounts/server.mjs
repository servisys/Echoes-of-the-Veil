// The accounts of the game as one process behind a web server that speaks TLS:
//   node accounts/server.mjs                  answers /api/ on 127.0.0.1
//   node accounts/server.mjs --copia <file>   a whole copy, while others play
// README.md lists the variables. None of them is a secret; the database is.
import { existsSync } from 'node:fs'
import { createServer } from 'node:http'
import { isAbsolute } from 'node:path'
import { pathToFileURL } from 'node:url'
import { gatekeeper } from './entra.mjs'
import { answer } from './service.mjs'
import { database, store } from './store.mjs'

const MOST = 3 << 20

// Where the players come from, out of the variables.
export const entra = ({ ENTRA_TENANT: tenant, ENTRA_CLIENT: client, ENTRA_AUTHORITY, ENTRA_ISSUER: issuer, ENTRA_KEYS: keys }) => {
	if (!/^https:\/\//.test(ENTRA_AUTHORITY || '')) throw Error('ENTRA_AUTHORITY is missing')
	return { ENTRA_CLIENT: client, ENTRA_AUTHORITY, gate: gatekeeper({ tenant, client, issuer, keys }) }
}

export async function api(req, res, env) {
	try {
		const parts = []
		let size = 0
		for await (const part of req) {
			size += part.length
			if (size > MOST) return res.writeHead(413, { Connection: 'close' }).end()
			parts.push(part)
		}
		const reply = await answer(new Request(`${env.SITE}${req.url}`, { method: req.method, headers: req.headers, ...(parts.length ? { body: Buffer.concat(parts) } : {}) }), env)
		const cookies = reply.headers.getSetCookie()
		res.writeHead(reply.status, { ...Object.fromEntries(reply.headers), ...(cookies.length ? { 'set-cookie': cookies } : {}) })
		res.end(Buffer.from(await reply.arrayBuffer()))
	} catch (e) {
		// Whoever sent it has gone away, or it was not a request.
		if (!res.headersSent) res.writeHead(400)
		res.end()
	}
}

function main() {
	const { SITE, DATABASE, PORT } = process.env
	if (!isAbsolute(DATABASE || '')) throw Error('DATABASE must be the full path of a file')
	if (process.argv[2] === '--copia') {
		const to = process.argv[3]
		if (!to || existsSync(to) || !existsSync(DATABASE)) throw Error('Name a new file, and a DATABASE that exists')
		const db = database(DATABASE)
		db.copy(to)
		return db.close()
	}
	if (!/^https:\/\/[^/]+$/.test(SITE || '')) throw Error('SITE must be the public https address, without a final slash')
	if (!(+PORT > 0)) throw Error('PORT is missing')
	// Whoever creates the file decides who reads it.
	process.umask(0o077)
	const env = { SITE, ...entra(process.env) }, db = database(DATABASE)
	env.store = store(db)
	const server = createServer((req, res) => api(req, res, env))
	server.listen(+PORT, '127.0.0.1', () => console.log(`${SITE} on 127.0.0.1:${PORT}`))
	const stop = () => {
		server.close(() => { db.close(); process.exit(0) })
		server.closeIdleConnections()
		setTimeout(() => server.closeAllConnections(), 5000).unref()
	}
	process.on('SIGTERM', stop)
	process.on('SIGINT', stop)
}
if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) main()
