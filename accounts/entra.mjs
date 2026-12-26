// Is this token of Layer3 Giochi, for this game, and fresh? The signature is
// checked against the published keys, which are kept in memory and read again
// when a new one appears.
import { createRemoteJWKSet, customFetch, jwtVerify } from 'jose'

const UUID = /^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$/
const FRESH = 10 * 60

export function gatekeeper({ issuer, keys, client, tenant }, fetcher) {
	if (![issuer, keys].every(u => /^https:\/\//.test(u)) || ![client, tenant].every(u => UUID.test(u))) throw Error('The settings of Entra are missing or wrong')
	const published = createRemoteJWKSet(new URL(keys), { timeoutDuration: 8000, cooldownDuration: 10e3, cacheMaxAge: 12 * 3600e3,
		...(fetcher && { [customFetch]: fetcher }) })
	return async (token, nonce, now) => {
		const { payload: c } = await jwtVerify(token, published, {
			algorithms: ['RS256'], issuer, audience: client, currentDate: new Date(now), clockTolerance: 60,
			maxTokenAge: FRESH, requiredClaims: ['exp', 'iat', 'nonce', 'tid', 'oid']
		})
		if (c.tid !== tenant) throw Error('A token of another tenant')
		if (c.nonce !== nonce) throw Error('A token of another entrance')
		if (!UUID.test(c.oid)) throw Error('A token without a person')
		const email = typeof c.email === 'string' ? c.email.trim().toLowerCase() : ''
		return {
			tid: c.tid, oid: c.oid,
			// Only to find a player to join. No dots or plus signs are taken away.
			email: /^[^\s@]+@[^\s@]+$/.test(email) && email.length <= 320 ? email : null,
			provider: typeof c.idp === 'string' && c.idp ? c.idp.slice(0, 60) : null
		}
	}
}
