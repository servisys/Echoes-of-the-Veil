// The service as the functions of an Azure Static Web App: the page and /api
// share one address, so the cookie belongs to the game alone. See README.md.
import { app } from '@azure/functions'
import { answer } from './service.mjs'
import { gatekeeper } from './entra.mjs'
import { database, store } from './store.mjs'

let ready
function setup() {
	const { SITE, SQL, ENTRA_TENANT: tenant, ENTRA_CLIENT: client, ENTRA_AUTHORITY, ENTRA_ISSUER: issuer, ENTRA_KEYS: keys } = process.env
	if (!/^https:\/\/[^/]+$/.test(SITE || '')) throw Error('SITE must be the public https address, without a final slash')
	if (!SQL) throw Error('SQL is missing')
	return { SITE, ENTRA_CLIENT: client, ENTRA_AUTHORITY, store: store(database(SQL)), gate: gatekeeper({ tenant, client, issuer, keys }) }
}

// Azure takes more than one cookie only in this form.
const cookie = line => {
	const [, name, value, age] = /^([^=]+)=([^;]*); Path=\/; Max-Age=(\d+);/.exec(line)
	return { name, value, path: '/', maxAge: +age, httpOnly: true, secure: true, sameSite: 'Lax' }
}

app.http('api', { methods: ['POST'], authLevel: 'anonymous', route: '{act}', async handler(request, context) {
	const env = { ...(ready ??= setup()), log: line => context.error(line) }
	// What Azure says about the address may be that of an inner machine.
	const reply = await answer(new Request(`${env.SITE}/api/${request.params.act}`, { method: request.method, headers: Object.fromEntries(request.headers), body: await request.text() || undefined }), env)
	const headers = Object.fromEntries([...reply.headers].filter(([name]) => name !== 'set-cookie'))
	return { status: reply.status, headers, cookies: reply.headers.getSetCookie().map(cookie), body: await reply.text() }
} })
