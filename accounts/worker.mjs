// The accounts of the game as a Cloudflare Worker, at the same address as the
// page. wrangler.jsonc says which paths come here; README.md the rest.
import { gatekeeper } from './entra.mjs'
import { answer } from './service.mjs'
import { store } from './store.mjs'

// The keys of Entra are kept between a request and the next.
let gate

export default {
	async fetch(request, env) {
		gate ??= gatekeeper({ tenant: env.ENTRA_TENANT, client: env.ENTRA_CLIENT, issuer: env.ENTRA_ISSUER, keys: env.ENTRA_KEYS })
		return answer(request, { SITE: env.SITE, ENTRA_CLIENT: env.ENTRA_CLIENT, ENTRA_AUTHORITY: env.ENTRA_AUTHORITY, LIMIT: env.LIMIT, store: store(env.DB), gate })
	}
}
