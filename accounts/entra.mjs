// Is this token of Layer3 Giochi, for this game, and fresh? The signature is
// checked against the published keys, which are kept in memory and read again
// when a new one appears.
import { createRemoteJWKSet, customFetch, jwtVerify } from 'jose'

const UUID = /^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$/
const FRESH = 10 * 60

const refuse = why => { throw Object.assign(Error(why), { code: 'ERR_JWT_NOT_OURS' }) }
// Refused, or only not checked because the keys could not be read?
export const refused = e => /^ERR_(JWT|JWS|JWK_|JWKS_NO|JWKS_MULTIPLE|JOSE_ALG|JOSE_NOT)/.test(e.code || '')

// The keys as Microsoft publishes them.
const published = (keys, fetcher) => createRemoteJWKSet(new URL(keys), { timeoutDuration: 8000, cooldownDuration: 10e3, cacheMaxAge: 12 * 3600e3,
	...(fetcher && { [customFetch]: fetcher }) })
const rules = (client, now) => ({ algorithms: ['RS256'], audience: client, currentDate: new Date(now), clockTolerance: 60,
	maxTokenAge: FRESH, requiredClaims: ['exp', 'iat', 'nonce', 'tid', 'oid'] })
function person(c, nonce) {
	if (c.nonce !== nonce) refuse('A token of another entrance')
	if (![c.tid, c.oid].every(id => UUID.test(id))) refuse('A token without a person')
	return { tid: c.tid, oid: c.oid }
}
// Only to find a player to join. No dots or plus signs are taken away.
function address(...said) {
	const email = said.map(one => typeof one === 'string' ? one.trim().toLowerCase() : '').find(one => /^[^\s@]+@[^\s@]+$/.test(one))
	return email && email.length <= 320 ? email : null
}

export function gatekeeper({ issuer, keys, client, tenant }, fetcher) {
	if (![issuer, keys].every(u => /^https:\/\//.test(u)) || ![client, tenant].every(u => UUID.test(u))) throw Error('The settings of Entra are missing or wrong')
	const known = published(keys, fetcher)
	return async (token, nonce, now) => {
		const { payload: c } = await jwtVerify(token, known, { ...rules(client, now), issuer })
		if (c.tid !== tenant) refuse('A token of another tenant')
		return { ...person(c, nonce), email: address(c.email), owned: true, provider: typeof c.idp === 'string' && c.idp ? c.idp.slice(0, 60) : null }
	}
}

// The accounts of work or school of any company, which Layer3 Giochi cannot
// let in all together. Each company speaks for its own people, so the tenant of
// the token names its issuer, and the key that signed must be of that issuer
// too. Personal accounts have the other door.
const PERSONAL = '9188040d-6c67-4c5b-b112-36a304b66dad'
export const WORK = 'azienda'
export function workplace({ keys, client }, fetcher) {
	if (!/^https:\/\//.test(keys) || !UUID.test(client)) throw Error('The settings of the accounts of work are missing or wrong')
	const known = published(keys, fetcher)
	return async (token, nonce, now) => {
		const { payload: c, protectedHeader: { kid } } = await jwtVerify(token, known, rules(client, now))
		const who = person(c, nonce)
		const of = known.jwks()?.keys.find(k => k.kid === kid)?.issuer
		if (c.tid === PERSONAL) refuse('A personal account')
		if (c.iss !== `https://login.microsoftonline.com/${c.tid}/v2.0` || of?.replace('{tenantid}', c.tid) !== c.iss) refuse('A token of another issuer')
		// Whoever runs a company writes there any address they like: it is shown,
		// and never proves that it is theirs.
		return { ...who, email: address(c.email, c.preferred_username), owned: false, provider: WORK }
	}
}
