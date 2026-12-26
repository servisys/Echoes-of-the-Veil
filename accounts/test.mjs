// node --test accounts/test.mjs
// Everything is tried on both memories. With COSMOS=http://127.0.0.1:8081 (and
// "npm ci" in this folder) also on the emulator of Cosmos DB, see README.md.
import { after, describe, test } from 'node:test'
import assert from 'node:assert/strict'
import { createHash, randomBytes } from 'node:crypto'
import service from './service.mjs'
import { container, MEMORIES, trial } from './local.mjs'
import { cosmosStore } from './store-cosmos.mjs'

const HOME = 'https://servisys.github.io/Echoes-of-the-Veil/', SITE = 'https://account.example.org'
const PEOPLE = { google: '1081234', microsoft: 'AAAAsub', github: 583231 }
console.error = () => {}

const memories = { SQL: async () => MEMORIES.sql(), 'Cosmos DB': async () => MEMORIES.cosmos() }
if (process.env.COSMOS) {
	const { CosmosClient } = await import('@azure/cosmos')
	// The key of every emulator, written in its documentation.
	const client = new CosmosClient({ endpoint: process.env.COSMOS, key: 'C2y6yDjf5/R+ob0N8A7Cgv30VRDJIWEHLM+4QDU5DE2nQ9nDuVTqobD4b8mGGyPMbIZnqyMsEcaGQy67XIw/Jw==' })
	const { database } = await client.databases.createIfNotExists({ id: `veil-${randomBytes(4).toString('hex')}` })
	let n = 0
	memories['Cosmos DB emulator'] = async () => MEMORIES.cosmos((await database.containers.create({ id: `c${n++}`, partitionKey: '/id', defaultTtl: -1 })).container)
	after(() => database.delete())
}
for (const [memory, make] of Object.entries(memories)) describe(memory, () => {

async function open(people = { ...PEOPLE }) {
	const { env, world, rows } = trial(HOME, people, await make())
	const clock = { now: 1.9e12 }
	env.now = () => clock.now
	const get = async where => {
		const r = await service.fetch(new Request(where), env)
		return { status: r.status, to: r.headers.get('location'), headers: r.headers }
	}
	const post = async (act, { body, token, ...headers } = {}) => {
		const r = await service.fetch(new Request(`${SITE}/${act}`, { method: 'POST', body: body && JSON.stringify(body),
			headers: { Origin: 'https://servisys.github.io', ...(token ? { Authorization: `Bearer ${token}` } : {}), ...headers } }), env)
		return { status: r.status, headers: r.headers, ...await r.json() }
	}
	const verifier = randomBytes(32).toString('base64url')
	const challenge = createHash('sha256').update(verifier).digest('base64url')
	const start = async name => (await get(`${SITE}/start/${name}?challenge=${challenge}`)).to
	// Up to the page of the game, with what follows "#accesso=".
	const arrive = async name => (await get(world.door(await start(name), name))).to.split('#accesso=')[1]
	const enter = async name => post('enter', { body: { code: await arrive(name), verifier } })
	const count = async table => (await rows())[table].length
	return { env, world, clock, get, post, start, arrive, enter, count, rows, verifier }
}

test('entering with each provider, and coming back as the same person', async () => {
	const { world, enter, post, count, rows, start } = await open()
	for (const name of Object.keys(PEOPLE)) {
		const first = await enter(name)
		assert.equal(first.status, 200)
		assert.equal(first.provider, name)
		assert.equal((await post('me', { token: first.token })).provider, name)
		await enter(name)
	}
	assert.equal(await count('users'), 3)
	assert.equal(await count('sessions'), 6)
	world.people.google = '999'
	await enter('google')
	assert.equal(await count('users'), 4)
	// Nothing in the database leads back to a person or opens a session.
	const all = JSON.stringify(await rows())
	for (const trace of ['1081234', 'AAAAsub', '583231', 'oda', 'Oda']) assert.ok(!all.includes(trace), trace)
	// The least is asked: no name, no address.
	assert.equal(new URL(await start('google')).searchParams.get('scope'), 'openid')
	assert.equal(new URL(await start('microsoft')).searchParams.get('scope'), 'openid')
	assert.equal(new URL(await start('github')).searchParams.get('scope'), null)
})

test('nothing is written before somebody has entered', async () => {
	const { arrive, get, start, count } = await open()
	await start('google')
	await arrive('google')
	assert.equal(await count('users') + await count('sessions'), 0)
	assert.equal((await get(`${SITE}/start/google?challenge=corta`)).status, 400)
	assert.equal((await get(`${SITE}/start/altro?challenge=${'x'.repeat(43)}`)).status, 404)
	assert.equal((await get(`${SITE}/start/constructor?challenge=${'x'.repeat(43)}`)).status, 404)
})

test('a provider without its keys does not exist', async () => {
	const { env, get } = await open()
	delete env.GITHUB_SECRET
	assert.equal((await get(`${SITE}/start/github?challenge=${'x'.repeat(43)}`)).status, 404)
})

test('the way back is good for a short time, and only for the page that left', async () => {
	const { arrive, post, clock, verifier, start, get, world } = await open()
	const code = await arrive('google')
	const other = randomBytes(32).toString('base64url')
	assert.equal((await post('enter', { body: { code, verifier: other } })).error, 'late')
	assert.equal((await post('enter', { body: { code: `${code.slice(0, -1)}${code.endsWith('A') ? 'B' : 'A'}`, verifier } })).status, 401)
	clock.now += 3 * 60e3
	assert.equal((await post('enter', { body: { code, verifier } })).status, 401)
	for (const body of [{}, { code: 1, verifier }, { code: 'a.b' }, { verifier }]) assert.equal((await post('enter', { body })).status, 401)
	// What was signed for one use is refused for another.
	const door = await start('google'), state = new URL(door).searchParams.get('state')
	assert.equal((await post('enter', { body: { code: state, verifier } })).status, 401)
	assert.equal((await get(`${SITE}/callback/google?code=x&state=${code}`)).to, `${HOME}#accesso=tardi`)
	// A state of one provider does not serve at another, nor after ten minutes.
	assert.equal((await get(`${SITE}/callback/github?code=x&state=${state}`)).to, `${HOME}#accesso=tardi`)
	const slow = world.door(door, 'google')
	clock.now += 11 * 60e3
	assert.equal((await get(slow)).to, `${HOME}#accesso=tardi`)
	assert.equal(world.asked.length, 1)
})

test('refusals and wrong answers of a provider', async () => {
	const { get, start, arrive, world, count } = await open()
	const state = new URL(await start('google')).searchParams.get('state')
	assert.equal((await get(`${SITE}/callback/google?error=access_denied&state=${state}`)).to, `${HOME}#accesso=no`)
	assert.equal((await get(`${SITE}/callback/google?code=inventato&state=${state}`)).to, `${HOME}#accesso=errore`)
	for (const wrong of [{ aud: 'another app' }, { iss: 'https://example.org' }, { nonce: 'x' }, { exp: 1 }, { sub: '' }, { sub: undefined }]) {
		world.change = c => ({ ...c, ...wrong })
		for (const name of ['google', 'microsoft']) assert.equal(await arrive(name), 'errore', JSON.stringify(wrong))
	}
	world.change = c => ({ ...c, tid: '00000000-0000-0000-0000-000000000000' })
	assert.equal(await arrive('microsoft'), 'errore')
	world.people.github = undefined
	assert.equal(await arrive('github'), 'errore')
	assert.equal(await count('users'), 0)
})

test('the same code in two companies is two people', async () => {
	const { enter, world, count } = await open()
	await enter('microsoft')
	const tid = '11111111-2222-3333-4444-555555555555'
	world.change = c => ({ ...c, tid, iss: `https://login.microsoftonline.com/${tid}/v2.0` })
	await enter('microsoft')
	assert.equal(await count('users'), 2)
})

test('sessions end, leave and are at most ten; deleting leaves nothing', async () => {
	const { enter, post, clock, count } = await open()
	const { token } = await enter('google')
	for (let i = 0; i < 2; i++) {
		clock.now += 20 * 86400e3
		assert.equal((await post('me', { token })).status, 200)
	}
	clock.now += 31 * 86400e3
	assert.equal((await post('me', { token })).error, 'session')
	const all = []
	for (let i = 0; i < 12; i++) { clock.now++; all.push((await enter('google')).token) }
	assert.equal(await count('sessions'), 10)
	assert.equal((await post('me', { token: all[0] })).status, 401)
	await post('logout', { token: all[11] })
	assert.equal((await post('me', { token: all[11] })).status, 401)
	assert.equal((await post('delete')).status, 401)
	assert.equal((await post('delete', { token: all[10] })).status, 200)
	assert.equal(await count('users') + await count('sessions'), 0)
	assert.equal((await post('me', { token: all[9] })).status, 401)
})

test('the public address wins over the one of the request', async () => {
	const { env, start } = await open()
	env.SITE = 'https://pubblico.example.org'
	assert.equal(new URL(await start('google')).searchParams.get('redirect_uri'), 'https://pubblico.example.org/callback/google')
})

test('only the page of the game may call from a browser', async () => {
	const { env, post, get } = await open()
	const bad = await post('me', { Origin: 'https://altro.example' })
	assert.equal(bad.status, 403)
	assert.equal(bad.headers.get('access-control-allow-origin'), null)
	const ahead = await service.fetch(new Request(`${SITE}/me`, { method: 'OPTIONS', headers: { Origin: 'https://servisys.github.io' } }), env)
	assert.equal(ahead.status, 204)
	assert.equal(ahead.headers.get('access-control-allow-origin'), 'https://servisys.github.io')
	assert.equal((await post('constructor')).status, 404)
	assert.equal((await get(`${SITE}/me`)).status, 404)
	assert.equal((await post('enter', { body: { code: 'x'.repeat(3000) } })).status, 400)
	env.SECRET = 'short'
	const broken = await post('logout')
	assert.equal(broken.error, 'broken')
	assert.ok(!JSON.stringify(broken).includes('SECRET'))
})
})

test('Cosmos DB: what is written while an account goes away stays closed', async () => {
	const box = container(), store = cosmosStore(box), enter = (token, now) => store.enter({ id: 'x', provider: 'google', now, token, expires: now + 9e9, most: 10 })
	await enter('old', 1000)
	// Another machine deletes the player and has not seen this session yet.
	await box.item('u-x').delete()
	assert.equal(await store.known('old', 1500), null)
	await enter('new', 2000)
	assert.equal(await store.known('old', 2500), null)
	assert.equal((await store.known('new', 2500)).id, 'x')
	// Leaving while a visit prolongs the session: leaving wins.
	const slow = { ...box, item: id => ({ ...box.item(id), read: async () => { const seen = await box.item(id).read(); await box.item(id).delete(); return seen } }) }
	await cosmosStore(slow).stay('new', 9e12, 2500)
	assert.equal(await store.known('new', 2500), null)
	// Two entrances at the same moment are one player.
	await Promise.all([enter('a', 3000), enter('b', 3000)])
	assert.ok(await store.known('a', 3500) && await store.known('b', 3500))
})
