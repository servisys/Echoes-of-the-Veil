// node --test accounts/test.mjs
// The service on its true database, with a pretended Entra that signs as the
// true one does.
import { test } from 'node:test'
import assert from 'node:assert/strict'
import { spawn, spawnSync } from 'node:child_process'
import { createHmac, generateKeyPairSync } from 'node:crypto'
import { once } from 'node:events'
import { mkdtempSync, rmSync, statSync } from 'node:fs'
import { createServer } from 'node:net'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { answer } from './service.mjs'
import { database, store } from './store.mjs'
import { gatekeeper } from './entra.mjs'
import { trial } from './local.mjs'

const SITE = 'https://echoes.example.test', MINUTE = 60e3, DAY = 86400e3
const PEOPLE = {
	google: { oid: 'aaaaaaaa-0000-4000-8000-000000000001', email: 'Oda.Vera+gioco@Example.org', idp: 'google.com' },
	code: { oid: 'aaaaaaaa-0000-4000-8000-000000000002', email: 'oda.vera+gioco@example.org' },
	apple: { oid: 'aaaaaaaa-0000-4000-8000-000000000003', email: 'x7k2@privaterelay.appleid.com', idp: 'https://appleid.apple.com' },
	nobody: { oid: 'aaaaaaaa-0000-4000-8000-000000000004' },
	other: { oid: 'aaaaaaaa-0000-4000-8000-000000000005', email: 'odavera@example.org' }
}
let base

const hero = (name, more = 0) => JSON.stringify({ game: 'echoes-of-the-veil', version: 1, data: { who: { name: `s:${name}` }, path: { job: `i:${more}` } } })
const id = n => n.toString(16).padStart(32, '0')

async function open() {
	base = { db: database(':memory:') }
	const { world, env } = trial(SITE, structuredClone(PEOPLE), base.db)
	const clock = { now: 1.9e12 }
	env.now = world.now = () => clock.now
	const count = async table => base.db.q([`SELECT COUNT(*) AS n FROM ${table}`])[0].n
	// A browser: it keeps cookies as one would.
	function browser() {
		const jar = new Map()
		const post = async (act, body = {}, headers = {}) => {
			const r = await answer(new Request(`${SITE}/api/${act}`, { method: 'POST', body: JSON.stringify(body), headers: { Origin: SITE, 'X-Veil': '1', 'Content-Type': 'application/json',
				Cookie: [...jar].map(([k, v]) => `${k}=${v}`).join('; '), ...headers } }), env)
			for (const line of r.headers.getSetCookie()) {
				const [, name, value, rest] = /^([^=]+)=([^;]*); (.*)$/.exec(line)
				assert.match(name, /^__Host-/)
				assert.match(rest, /^Path=\/; Max-Age=\d+; HttpOnly; Secure; SameSite=Lax$/)
				if (/Max-Age=0;/.test(rest)) jar.delete(name); else jar.set(name, value)
			}
			return { status: r.status, ...await r.json() }
		}
		const trip = async (purpose, name, more) => post('enter', { token: world.token(name, (await post('start', { purpose })).nonce, more) })
		const sync = more => post('sync', { push: [], drop: [], hold: [], aside: [], ...more })
		return { jar, post, trip, enter: (name, more) => trip('enter', name, more), sync,
			save: (n, name, base_ = 0, more = 0) => sync({ push: [{ id: id(n), base: base_, data: hero(name, more), note: 'Livello 3' }] }) }
	}
	return { world, env, clock, count, browser, ...browser() }
}

// ------------------------------------------------------------------ the token

test('who enters comes back as the same player, and little is kept', async () => {
	const { enter, count, browser, clock } = await open()
	const first = await enter('google')
	assert.equal(first.status, 200)
	assert.equal(first.result, 'in')
	assert.match(first.player, /^[0-9a-f-]{36}$/)
	clock.now += DAY
	assert.equal((await browser().enter('google')).player, first.player)
	assert.notEqual((await browser().enter('other')).player, first.player)
	assert.equal(await count('giocatori'), 2)
	assert.deepEqual((base.db.q`SELECT * FROM accessi WHERE provider = 'google.com'`).map(({ creato, ...a }) => a),
		[{ tid: '11111111-2222-4333-8444-555555555555', oid: PEOPLE.google.oid, giocatore: first.player, email: 'oda.vera+gioco@example.org', provider: 'google.com' }])
})

const wrong = {
	'a false signature': w => w.token('google', w.nonce, {}, { key: generateKeyPairSync('rsa', { modulusLength: 2048 }).privateKey }),
	'words changed after the signature': w => { const [h, , s] = w.token('google', w.nonce).split('.'); return `${h}.${Buffer.from(JSON.stringify(w.claims('other', w.nonce))).toString('base64url')}.${s}` },
	'another application': w => w.token('google', w.nonce, { aud: 'ea5bd2ac-3ee5-45d4-8459-98ad902a2366' }),
	'another issuer': w => w.token('google', w.nonce, { iss: 'https://veil-pretended.ciamlogin.com/v2.0' }),
	'another tenant': w => w.token('google', w.nonce, { tid: '00000000-2222-4333-8444-555555555555' }),
	'expired': w => w.token('google', w.nonce, { exp: Math.floor(w.now() / 1000) - 120 }),
	'without an end': w => w.token('google', w.nonce, { exp: undefined }),
	'issued long ago': w => w.token('google', w.nonce, { iat: Math.floor(w.now() / 1000) - 1800 }),
	'the nonce of another': w => w.token('google', 'x'.repeat(43)),
	'no nonce': w => w.token('google', undefined),
	'algorithm none': w => w.token('google', w.nonce, {}, { header: { alg: 'none', kid: undefined }, key: null }),
	'signed with the public key as a password': w => {
		const [, body] = w.token('google', w.nonce).split('.'), text = `${Buffer.from('{"alg":"HS256","kid":"one"}').toString('base64url')}.${body}`
		return `${text}.${createHmac('sha256', w.pairs[0].publicKey.export({ type: 'spki', format: 'pem' })).update(text).digest('base64url')}`
	},
	'another algorithm, with the true key': w => w.token('google', w.nonce, {}, { header: { alg: 'RS512' }, hash: 'sha512' }),
	'no person': w => w.token('google', w.nonce, { oid: undefined }),
	'a strange person': w => w.token('google', w.nonce, { oid: 'x' }),
	'not a token': () => 'x'
}
for (const [what, make] of Object.entries(wrong)) test(`token refused: ${what}`, async () => {
	const { world, post, count, jar } = await open()
	world.nonce = (await post('start', { purpose: 'enter' })).nonce
	const reply = await post('enter', { token: make(world) })
	assert.deepEqual([reply.status, reply.error], [401, 'token'])
	assert.equal(await count('giocatori') + await count('sessioni'), 0)
	assert.ok(!jar.has('__Host-veil'))
})

test('a token serves once, and only in the browser that asked for it', async () => {
	const { world, post, jar, browser } = await open()
	const { nonce } = await post('start', { purpose: 'enter' }), trip = jar.get('__Host-veil-trip'), token = world.token('google', nonce)
	// Somebody else's browser, with a trip of its own or with none.
	const thief = browser()
	assert.equal((await thief.post('enter', { token })).status, 401)
	await thief.post('start', { purpose: 'enter' })
	assert.equal((await thief.post('enter', { token })).status, 401)
	assert.equal((await post('enter', { token })).status, 200)
	assert.equal((await post('enter', { token })).status, 401)
	// Even with the cookie put back by hand.
	jar.set('__Host-veil-trip', trip)
	assert.equal((await post('enter', { token })).status, 401)
	// Nor for another reason than the one it was asked for.
	const again = await post('start', { purpose: 'enter' })
	jar.set('__Host-veil-trip', jar.get('__Host-veil-trip').replace('enter', 'prove'))
	assert.equal((await post('enter', { token: world.token('google', again.nonce) })).status, 401)
})

test('the keys are kept, and read again when a new one signs', async () => {
	const { world, enter } = await open()
	await enter('google')
	await enter('google')
	assert.equal(world.asked, 1)
	const { env } = trial(SITE, PEOPLE, base.db)
	assert.ok(env.gate)
	// The library waits before it asks again, so that false keys cannot make it hammer.
	const gate = gatekeeper(world.settings, () => world.keys())
	const now = Date.now()
	world.now = () => now
	await gate(world.token('google', 'n'), 'n', now)
	const old = world.pairs[0]
	world.turn()
	await new Promise(done => setTimeout(done, 10100))
	assert.equal((await gate(world.token('google', 'n'), 'n', now)).oid, PEOPLE.google.oid)
	// A key withdrawn no longer opens.
	await assert.rejects(gate(world.token('google', 'n', {}, { key: old.privateKey, header: { kid: old.kid } }), 'n', now))
})

test('Entra does not answer: who is in stays in, who enters reads why', async () => {
	const { world, enter, env, sync } = await open()
	await enter('google')
	world.down = true
	env.gate = gatekeeper(world.settings, () => world.keys())
	assert.equal((await sync()).status, 200)
	const reply = await enter('google')
	assert.deepEqual([reply.status, reply.error], [503, 'entra'])
	assert.equal((await sync()).status, 200)
})

// ------------------------------------------------------------- one person only

test('two entrances at the same moment are one player', async () => {
	const { browser, count } = await open()
	const all = await Promise.all(Array.from({ length: 8 }, () => browser().enter('google')))
	assert.deepEqual(all.map(r => r.status), Array(8).fill(200))
	assert.equal(new Set(all.map(r => r.player)).size, 1)
	assert.equal(await count('giocatori'), 1)
	assert.equal(await count('accessi'), 1)
})

test('the keys of the database refuse a second owner, whatever the program does', async () => {
	const { enter } = await open()
	const { player } = await enter('google'), { q } = base.db
	assert.throws(() => q`INSERT INTO accessi SELECT tid, oid, giocatore, email, provider, creato FROM accessi`, /UNIQUE/)
	assert.throws(() => q`INSERT INTO indirizzi SELECT email, giocatore FROM indirizzi`, /UNIQUE/)
	assert.throws(() => q`INSERT INTO sessioni VALUES ('x', 'nobody', 1, 1)`, /FOREIGN KEY/)
	assert.ok(player)
})

test('two ways with one address at the same moment: one player, the other asks', async () => {
	for (let i = 0; i < 5; i++) {
		const { browser, count } = await open()
		const all = await Promise.all(['google', 'code'].map(n => browser().enter(n)))
		assert.deepEqual(all.map(r => r.result).sort(), ['confirm', 'in'])
		assert.equal(await count('giocatori'), 1)
	}
})

test('the same address from two ways: one player after a confirmation, nothing lost', async () => {
	const { enter, save, browser, count, jar } = await open()
	const { player } = await enter('google')
	await save(1, 'Oda')
	const b = browser()
	assert.equal((await b.enter('code')).result, 'confirm')
	// Nothing opened yet, and nothing is said about who has that address.
	assert.ok(!b.jar.has('__Host-veil'))
	assert.equal((await b.sync()).status, 401)
	assert.equal(await count('accessi'), 1)
	const done = await b.enter('google')
	assert.deepEqual([done.result, done.player], ['joined', player])
	assert.deepEqual((await b.sync()).fresh.map(f => f.data), [hero('Oda')])
	assert.equal((await browser().enter('code')).player, player)
	assert.equal(await count('giocatori'), 1)
	const [row] = base.db.q`SELECT tipo, provato, aggiunto FROM unioni`
	assert.deepEqual({ ...row }, { tipo: 'email', provato: PEOPLE.google.oid, aggiunto: PEOPLE.code.oid })
	assert.ok(jar.has('__Host-veil'))
})

test('the confirmation must come from the account that has the address, and soon', async () => {
	const { enter, browser, count, clock } = await open()
	await enter('google')
	const b = browser()
	await b.enter('code')
	const reply = await b.enter('other')
	assert.deepEqual([reply.status, reply.error], [409, 'another'])
	assert.ok(!b.jar.has('__Host-veil'))
	clock.now += 11 * MINUTE
	assert.equal((await b.enter('google')).result, 'in')
	assert.equal(await count('accessi'), 1)
})

test('addresses are compared exactly, and only the one in the token counts', async () => {
	const { enter, browser, post, world, count } = await open()
	await enter('google')
	// Dots and plus signs are not taken away.
	assert.equal((await browser().enter('other')).result, 'in')
	const b = browser(), { nonce } = await b.post('start', { purpose: 'enter' })
	const reply = await b.post('enter', { token: world.token('nobody', nonce), email: 'oda.vera+gioco@example.org', oid: PEOPLE.google.oid })
	assert.equal(reply.result, 'in')
	assert.equal(await count('giocatori'), 3)
	assert.equal((base.db.q`SELECT email FROM accessi WHERE oid = ${PEOPLE.nobody.oid}`)[0].email, null)
	assert.ok(post)
})

test('an address that changes follows, unless somebody has it', async () => {
	const { enter, browser, world, count } = await open()
	const { player } = await enter('google')
	world.people.google.email = 'nuova@example.org'
	assert.equal((await enter('google')).player, player)
	assert.notEqual((await browser().enter('code')).player, player)
	world.people.google.email = PEOPLE.code.email
	assert.equal((await enter('google')).player, player)
	assert.equal(await count('indirizzi'), 1)
})

// ------------------------------------------------------------- joining by hand

test('the hidden address of Apple: a player apart, then joined', async () => {
	const { enter, trip, save, browser, count, sync, clock } = await open()
	const { player } = await enter('google')
	const b = browser()
	assert.equal((await b.enter('apple')).result, 'in')
	await b.save(7, 'Mela')
	assert.equal(await count('giocatori'), 2)
	// Long after the entrance the first way must be proven again.
	clock.now += 20 * MINUTE
	assert.equal((await trip('link', 'apple')).error, 'proof')
	assert.equal((await trip('prove', 'other')).error, 'stranger')
	assert.equal((await trip('link', 'apple')).error, 'proof')
	assert.equal((await trip('prove', 'google')).result, 'proven')
	assert.equal((await trip('link', 'apple')).result, 'linked')
	assert.equal((await trip('link', 'apple')).result, 'already')
	assert.equal(await count('giocatori'), 1)
	assert.deepEqual((await sync()).fresh.map(f => f.data), [hero('Mela')])
	assert.equal((await browser().enter('apple')).player, player)
	assert.ok(save)
})

test('a new way joins at once; one whose address is of another does not', async () => {
	const { enter, trip, browser, post, count } = await open()
	await enter('nobody')
	assert.equal((await trip('link', 'other')).result, 'linked')
	assert.equal((await post('me')).ways.length, 2)
	await browser().enter('google')
	assert.equal((await trip('link', 'code')).error, 'elsewhere')
	assert.equal(await count('accessi'), 3)
})

for (const keep of ['mine', 'other']) test(`two players with characters are never joined alone; keeping "${keep}"`, async () => {
	const { enter, trip, save, browser, post, count, sync, clock } = await open()
	const { player } = await enter('google')
	await save(1, 'Oda')
	const b = browser()
	await b.enter('apple')
	await b.save(2, 'Mela')
	assert.equal((await trip('link', 'apple')).result, 'choose')
	assert.equal(await count('giocatori'), 2)
	assert.equal(await count('personaggi'), 2)
	const { choice } = await post('me')
	assert.deepEqual([choice.mine[0].nome, choice.other[0].nome], ['Oda', 'Mela'])
	// The other player cannot answer for this one.
	assert.equal((await b.post('choose', { keep })).status, 409)
	assert.equal((await post('choose', { keep })).status, 200)
	assert.equal((await post('choose', { keep })).status, 409)
	const [stays, goes] = keep === 'mine' ? ['Oda', 'Mela'] : ['Mela', 'Oda']
	assert.deepEqual((await sync()).fresh.map(f => f.data), [hero(stays)])
	const { shelf, ways, choice: none } = await post('me')
	assert.deepEqual([shelf.length, shelf[0].nome, ways.length, none], [1, goes, 2, null])
	assert.equal((await browser().enter('apple')).player, player)
	assert.equal((await post('restore', { id: shelf[0].id })).status, 200)
	assert.deepEqual((await sync()).fresh.map(f => f.data).sort(), [hero('Mela'), hero('Oda')])
	assert.equal((await post('restore', { id: shelf[0].id })).status, 404)
	clock.now += 31 * DAY
	assert.ok(await count('unioni') === 1)
})

test('what is on the shelf lasts thirty days', async () => {
	const { enter, sync, post, clock, count } = await open()
	await enter('google')
	await sync({ aside: [{ data: hero('Vecchia'), note: 'x' }] })
	clock.now += 29 * DAY
	const { shelf } = await post('me')
	assert.equal(shelf.length, 1)
	clock.now += 2 * DAY
	assert.equal((await post('me')).shelf.length, 0)
	assert.equal((await post('restore', { id: shelf[0].id })).status, 404)
	await enter('google')
	assert.equal(await count('riserva'), 0)
})

// ------------------------------------------------------------------ characters

test('a character travels between two devices, and a deletion too', async () => {
	const { enter, save, sync, browser } = await open()
	await enter('google')
	assert.deepEqual((await save(1, 'Oda')).kept, { [id(1)]: 1 })
	assert.deepEqual((await save(1, 'Oda', 1, 5)).kept, { [id(1)]: 2 })
	const b = browser()
	await b.enter('google')
	const got = await b.sync()
	assert.deepEqual(got.fresh, [{ id: id(1), version: 2, data: hero('Oda', 5) }])
	assert.deepEqual((await b.sync({ hold: [{ id: id(1), version: 2 }] })).fresh, [])
	await sync({ drop: [{ id: id(1), base: 2 }] })
	assert.deepEqual((await b.sync({ hold: [{ id: id(1), version: 2 }] })).gone, [id(1)])
})

test('an answer lost on the way does no harm', async () => {
	const { enter, save } = await open()
	await enter('google')
	await save(1, 'Oda')
	assert.deepEqual((await save(1, 'Oda')).kept, { [id(1)]: 1 })
	await save(1, 'Oda', 1, 5)
	const again = await save(1, 'Oda', 1, 5)
	assert.deepEqual([again.kept, again.conflicts], [{ [id(1)]: 2 }, []])
})

test('played on two devices: neither version is lost, a person chooses', async () => {
	const { enter, save, sync, browser, post } = await open()
	await enter('google')
	await save(1, 'Oda')
	const b = browser()
	await b.enter('google')
	await b.save(1, 'Oda', 1, 20)
	const clash = await save(1, 'Oda', 1, 30)
	assert.deepEqual(clash.kept, {})
	assert.deepEqual([clash.conflicts[0].version, clash.conflicts[0].data], [2, hero('Oda', 20)])
	assert.deepEqual(clash.fresh, [])
	// This device wins: the other version goes on the shelf.
	const won = await sync({ push: [{ id: id(1), base: 2, chosen: true, data: hero('Oda', 30), note: '' }] })
	assert.deepEqual(won.kept, { [id(1)]: 3 })
	assert.equal((base.db.q`SELECT dati FROM riserva`)[0].dati, hero('Oda', 20))
	// The account wins: the version of the device goes there.
	await b.sync({ aside: [{ data: hero('Oda', 40), note: '' }] })
	assert.equal((await post('me')).shelf.length, 2)
})

test('a deletion never takes away what was played elsewhere since', async () => {
	const { enter, save, sync, browser, count } = await open()
	await enter('google')
	await save(1, 'Oda')
	const b = browser()
	await b.enter('google')
	await b.save(1, 'Oda', 1, 9)
	assert.deepEqual((await sync({ drop: [{ id: id(1), base: 1 }] })).fresh.map(f => f.data), [hero('Oda', 9)])
	// Deleted there, played on here without a network: it comes back.
	await b.sync({ drop: [{ id: id(1), base: 2 }] })
	assert.equal(await count('personaggi'), 0)
	assert.deepEqual((await save(1, 'Oda', 2, 11)).kept, { [id(1)]: 1 })
})

test('ten places; the eleventh goes on the shelf, not away', async () => {
	const { enter, save, sync, post } = await open()
	await enter('google')
	await sync({ push: Array.from({ length: 10 }, (_, n) => ({ id: id(n + 1), base: 0, data: hero(`N${n}`), note: '' })) })
	assert.deepEqual((await save(11, 'Undici')).shelved, [id(11)])
	const { shelf, count } = await post('me')
	assert.deepEqual([count, shelf[0].nome], [10, 'Undici'])
	assert.equal((await post('restore', { id: shelf[0].id })).error, 'full')
})

test('nobody reads or touches the characters of another', async () => {
	const { enter, save, browser, count } = await open()
	await enter('google')
	await save(1, 'Oda')
	const b = browser()
	await b.enter('other')
	assert.deepEqual((await b.sync({ drop: [{ id: id(1), base: 1 }] })).fresh, [])
	await b.save(1, 'Ladra', 1)
	assert.equal(await count('personaggi'), 2)
	assert.deepEqual((await save(1, 'Oda')).kept, { [id(1)]: 1 })
})

test('only what looks like a character is taken', async () => {
	const { enter, sync, count } = await open()
	await enter('google')
	const good = { id: id(1), base: 0, data: hero('Oda'), note: '' }
	for (const bad of [{ data: 'x' }, { data: '{}' }, { data: hero('Oda').replace('echoes', 'altro') }, { data: `${hero('Oda')}${' '.repeat(200000)}` }, { id: 'x' }, { base: -1 }, { base: '0' }, { data: null }])
		assert.equal((await sync({ push: [{ ...good, ...bad }] })).status, 400, JSON.stringify(bad).slice(0, 80))
	for (const bad of [{ push: 1 }, { push: [null] }, { hold: [{}] }, { push: [good, good] }, { push: Array(11).fill(good) }]) assert.equal((await sync(bad)).status, 400)
	assert.equal(await count('personaggi'), 0)
})

// --------------------------------------------------------------------- session

test('the session lasts while one plays, ends otherwise, and leaving closes it', async () => {
	const { enter, sync, clock, post, jar, count } = await open()
	await enter('google')
	for (let i = 0; i < 4; i++) { clock.now += 80 * DAY; assert.equal((await sync()).status, 200) }
	clock.now += 91 * DAY
	assert.equal((await sync()).error, 'session')
	await enter('google')
	const old = jar.get('__Host-veil')
	await post('leave')
	assert.equal(jar.size, 0)
	jar.set('__Host-veil', old)
	assert.equal((await sync()).status, 401)
	assert.equal(await count('sessioni'), 0)
	// In the database there is no value that opens a session.
	await enter('google')
	assert.ok(!JSON.stringify(base.db.q`SELECT * FROM sessioni`).includes(jar.get('__Host-veil')))
})

test('deleting the account asks for a proof and leaves nothing', async () => {
	const { enter, trip, save, sync, post, clock, count, browser } = await open()
	await enter('google')
	await save(1, 'Oda')
	await sync({ aside: [{ data: hero('Vecchia'), note: '' }] })
	await trip('link', 'apple')
	const b = browser()
	await b.enter('google')
	clock.now += 11 * MINUTE
	assert.equal((await post('erase')).error, 'proof')
	await trip('prove', 'google')
	assert.equal((await post('erase')).status, 200)
	for (const table of ['giocatori', 'accessi', 'indirizzi', 'sessioni', 'attese', 'personaggi', 'riserva', 'unioni']) assert.equal(await count(table), 0, table)
	assert.equal((await b.sync()).status, 401)
})

test('only the page of the game may call', async () => {
	const { enter, post, env, count } = await open()
	await enter('google')
	const push = { push: [{ id: id(1), base: 0, data: hero('X'), note: '' }], drop: [], hold: [], aside: [] }
	for (const headers of [{ Origin: 'https://altro.example' }, { Origin: 'null' }, { Origin: '' }, { 'X-Veil': '' }, { 'Content-Type': 'text/plain' }])
		assert.equal((await post('sync', push, headers)).status, 403, JSON.stringify(headers))
	assert.equal(await count('personaggi'), 0)
	for (const method of ['GET', 'OPTIONS']) assert.equal((await answer(new Request(`${SITE}/api/me`, { method }), env)).status, 404)
	assert.equal((await post('constructor')).status, 404)
	// Nothing about the inside is told.
	env.store = { ...store(base.db), known: () => { throw Error('Login failed for user sa') } }
	const broken = await post('sync', push)
	assert.deepEqual(broken, { status: 500, error: 'broken', message: 'Qualcosa non ha funzionato. Riprova più tardi.' })
})

test('the process: starts, says it is well, copies itself while it runs, stops cleanly', async () => {
	const folder = mkdtempSync(join(tmpdir(), 'veil-')), env = { ...process.env, SITE, PORT: '0', DATABASE: join(folder, 'veil.db'),
		ENTRA_TENANT: PEOPLE.google.oid, ENTRA_CLIENT: PEOPLE.google.oid, ENTRA_AUTHORITY: 'https://a.example', ENTRA_ISSUER: 'https://a.example', ENTRA_KEYS: 'https://a.example/keys' }
	const file = fileURLToPath(new URL('server.mjs', import.meta.url))
	assert.notEqual(spawnSync('node', [file], { env }).status, 0)
	const port = await new Promise(done => { const s = createServer().listen(0, '127.0.0.1', () => { const { port } = s.address(); s.close(() => done(port)) }) })
	env.PORT = String(port)
	for (let i = 0; i < 2; i++) {
		const one = spawn('node', [file], { env, stdio: ['ignore', 'pipe', 'ignore'] })
		await once(one.stdout, 'data')
		const well = await fetch(`http://127.0.0.1:${port}/api/salute`)
		assert.deepEqual([well.status, await well.json()], [200, { ok: true }])
		const start = await fetch(`http://127.0.0.1:${port}/api/start`, { method: 'POST', body: '{"purpose":"enter"}', headers: { Origin: SITE, 'X-Veil': '1', 'Content-Type': 'application/json' } })
		assert.match(start.headers.getSetCookie()[0], /^__Host-veil-trip=/)
		assert.equal((await fetch(`http://127.0.0.1:${port}/api/sync`, { method: 'POST', body: 'x'.repeat(4 << 20) }).catch(() => ({ status: 413 }))).status, 413)
		const copy = join(folder, `copy${i}.db`)
		assert.equal(spawnSync('node', [file, '--copia', copy], { env }).status, 0)
		assert.equal(database(copy).q`SELECT COUNT(*) AS n FROM giocatori`[0].n, 0)
		assert.notEqual(spawnSync('node', [file, '--copia', copy], { env }).status, 0)
		assert.equal(statSync(env.DATABASE).mode & 0o077, 0)
		one.kill('SIGTERM')
		assert.deepEqual(await once(one, 'exit'), [0, null])
	}
	rmSync(folder, { recursive: true })
})
