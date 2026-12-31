// node --test accounts/test.mjs
// The service on the engine of D1, with a pretended Entra that signs as the true
// one does. The last test runs the whole Worker as Cloudflare would.
import { after, test } from 'node:test'
import assert from 'node:assert/strict'
import { execFileSync } from 'node:child_process'
import { createHash, createHmac, generateKeyPairSync, randomBytes } from 'node:crypto'
import { mkdtempSync, mkdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { convertV4MiniflareOptions, Miniflare, Response as Reply } from 'miniflare'
import { answer } from './service.mjs'
import { store } from './store.mjs'
import { gatekeeper, workplace } from './entra.mjs'
import { CLIENT, FIRM, HOST, OFFICE, TENANT, WORK_CLIENT, database, migrations, pretend, trial } from './local.mjs'

const SITE = 'https://echoes.example.test', MINUTE = 60e3, DAY = 86400e3
const PEOPLE = {
	google: { oid: 'aaaaaaaa-0000-4000-8000-000000000001', email: 'Oda.Vera+gioco@Example.org', idp: 'google.com' },
	code: { oid: 'aaaaaaaa-0000-4000-8000-000000000002', email: 'oda.vera+gioco@example.org' },
	apple: { oid: 'aaaaaaaa-0000-4000-8000-000000000003', email: 'x7k2@privaterelay.appleid.com', idp: 'https://appleid.apple.com' },
	nobody: { oid: 'aaaaaaaa-0000-4000-8000-000000000004' },
	other: { oid: 'aaaaaaaa-0000-4000-8000-000000000005', email: 'odavera@example.org' }
}
const base = await database()
after(() => base.close())

const hero = (name, more = 0) => JSON.stringify({ game: 'echoes-of-the-veil', version: 1, data: { who: { name: `s:${name}` }, path: { job: `i:${more}` } } })
const id = n => n.toString(16).padStart(32, '0')

async function open() {
	for (const table of ['utenti', 'nonce', 'richieste']) await base.db.exec(`DELETE FROM ${table}`)
	const { world, env } = trial(SITE, structuredClone(PEOPLE), base)
	const clock = { now: 1.9e12 }
	env.now = world.now = () => clock.now
	const count = async table => (await base.q([`SELECT COUNT(*) AS n FROM ${table}`]))[0].n
	// A browser: it keeps cookies as one would.
	function browser() {
		const jar = new Map()
		const post = async (act, body = {}, headers = {}) => {
			const r = await answer(new Request(`${SITE}/${act.includes('/') ? act : `api/${act}`}`, { ...(body && { method: 'POST', body: JSON.stringify(body) }), headers: { Origin: SITE, 'X-Veil': '1', 'Content-Type': 'application/json',
				Cookie: [...jar].map(([k, v]) => `${k}=${v}`).join('; '), ...headers } }), env)
			for (const line of r.headers.getSetCookie()) {
				const [, name, value, rest] = /^([^=]+)=([^;]*); (.*)$/.exec(line)
				assert.match(name, /^__Host-/)
				assert.match(rest, /^Path=\/; Max-Age=\d+; HttpOnly; Secure; SameSite=Lax$/)
				if (/Max-Age=0;/.test(rest)) jar.delete(name); else jar.set(name, value)
			}
			return { status: r.status, ...await r.json() }
		}
		const start = purpose => post(`auth/nonce?purpose=${purpose}`, null)
		const bring = id_token => post('auth/entra', { id_token })
		const work = async (purpose, name, more, how) => post('auth/entra', { id_token: world.token(name, (await post(`auth/nonce?purpose=${purpose}&door=azienda`, null)).nonce, more, how), door: 'azienda' })
		const trip = async (purpose, name, more) => bring(world.token(name, (await start(purpose)).nonce, more))
		// Several devices speak in turn here: who may play is tested on its own.
		const sync = async more => { await base.q`UPDATE sessioni SET gioca = 1`; return post('sync', { push: [], drop: [], hold: [], aside: [], ...more }) }
		return { jar, post, start, bring, work, trip, enter: (name, more) => trip('enter', name, more), sync,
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
	assert.equal(await count('utenti'), 2)
	assert.deepEqual((await base.q`SELECT * FROM accessi WHERE provider = 'google.com'`).map(({ creato, ...a }) => a),
		[{ tid: '11111111-2222-4333-8444-555555555555', oid: PEOPLE.google.oid, utente: first.player, email: 'oda.vera+gioco@example.org', provider: 'google.com' }])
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
	const { world, start, bring, count, jar } = await open()
	world.nonce = (await start('enter')).nonce
	const reply = await bring(make(world))
	assert.deepEqual([reply.status, reply.error], [401, 'token'])
	assert.equal(await count('utenti') + await count('sessioni'), 0)
	assert.ok(!jar.has('__Host-veil'))
})

test('a token serves once, and only in the browser that asked for it', async () => {
	const { world, start, bring, jar, browser, clock } = await open()
	const { nonce } = await start('enter'), trip = jar.get('__Host-veil-trip'), token = world.token('google', nonce)
	// Somebody else's browser, with a trip of its own or with none.
	const thief = browser()
	assert.equal((await thief.bring(token)).status, 401)
	await thief.start('enter')
	assert.equal((await thief.bring(token)).status, 401)
	assert.equal((await bring(token)).status, 200)
	assert.equal((await bring(token)).status, 401)
	// Even with the cookie put back by hand.
	jar.set('__Host-veil-trip', trip)
	assert.equal((await bring(token)).status, 401)
	// Nor for another reason than the one it was asked for.
	const again = await start('prove')
	assert.equal((await bring(world.token('google', again.nonce))).result, 'proven')
	// Nor after half an hour.
	const slow = await start('enter')
	clock.now += 31 * MINUTE
	jar.set('__Host-veil-trip', slow.nonce)
	assert.equal((await bring(world.token('google', slow.nonce))).status, 401)
})

test('the keys are kept, and read again when a new one signs', async () => {
	const { world, enter } = await open()
	await enter('google')
	await enter('google')
	assert.equal(world.asked, 1)
	const { env } = trial(SITE, PEOPLE, base)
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
	assert.equal(await count('utenti'), 1)
	assert.equal(await count('accessi'), 1)
})

test('the keys of the database refuse a second owner, whatever the program does', async () => {
	const { enter } = await open()
	await enter('google')
	await assert.rejects(base.q`INSERT INTO accessi SELECT tid, oid, utente, email, provider, creato FROM accessi`, /UNIQUE/)
	await assert.rejects(base.q`INSERT INTO indirizzi SELECT email, utente FROM indirizzi`, /UNIQUE/)
	await assert.rejects(base.q`INSERT INTO sessioni (chiave, utente, creata, scade, provata) VALUES ('x', 'nobody', 1, 1, 1)`, /FOREIGN KEY/)
})

test('two ways with one address at the same moment: one enters, the other is refused', async () => {
	for (let i = 0; i < 5; i++) {
		const { browser, count } = await open()
		const all = await Promise.all(['google', 'code'].map(n => browser().enter(n)))
		assert.deepEqual(all.map(r => r.result ?? r.error).sort(), ['in', 'taken'])
		assert.equal(await count('utenti'), 1)
	}
})

test('an address used by another way is refused, and nothing is joined', async () => {
	const { enter, browser, count, trip } = await open()
	const { player } = await enter('google'), b = browser()
	const reply = await b.enter('code')
	assert.deepEqual([reply.status, reply.error], [409, 'taken'])
	assert.ok(!b.jar.has('__Host-veil'))
	assert.equal(await count('accessi') + await count('unioni'), 1)
	// Unless the person asks for it from inside.
	assert.equal((await trip('link', 'code')).result, 'linked')
	assert.equal((await b.enter('code')).player, player)
	const [{ provato, aggiunto }] = await base.q`SELECT * FROM unioni`
	assert.deepEqual([provato, aggiunto], [PEOPLE.google.oid, PEOPLE.code.oid])
})

test('addresses are compared exactly, and only the one in the token counts', async () => {
	const { enter, browser, post, world, count } = await open()
	await enter('google')
	// Dots and plus signs are not taken away.
	assert.equal((await browser().enter('other')).result, 'in')
	const b = browser(), { nonce } = await b.start('enter')
	const reply = await b.post('auth/entra', { id_token: world.token('nobody', nonce), email: 'oda.vera+gioco@example.org', oid: PEOPLE.google.oid })
	assert.equal(reply.result, 'in')
	assert.equal(await count('utenti'), 3)
	assert.equal((await base.q`SELECT email FROM accessi WHERE oid = ${PEOPLE.nobody.oid}`)[0].email, null)
	assert.ok(post)
})

test('an address that changes follows, unless somebody has it', async () => {
	const { enter, browser, world, count } = await open()
	const { player } = await enter('google')
	world.people.google.email = 'nuova@example.org'
	assert.equal((await enter('google')).player, player)
	const { player: other } = await browser().enter('code')
	assert.ok(other && other !== player)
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
	assert.equal(await count('utenti'), 2)
	// Long after the entrance the first way must be proven again.
	clock.now += 20 * MINUTE
	assert.equal((await trip('link', 'apple')).error, 'proof')
	assert.equal((await trip('prove', 'other')).error, 'stranger')
	assert.equal((await trip('link', 'apple')).error, 'proof')
	assert.equal((await trip('prove', 'google')).result, 'proven')
	assert.equal((await trip('link', 'apple')).result, 'linked')
	assert.equal((await trip('link', 'apple')).result, 'already')
	assert.equal(await count('utenti'), 1)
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
	assert.equal(await count('utenti'), 2)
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
	assert.equal((await base.q`SELECT dati FROM riserva`)[0].dati, hero('Oda', 20))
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
	for (let i = 0; i < 6; i++) { clock.now += 29 * DAY; assert.equal((await sync()).status, 200) }
	// 174 days: it is near the longest, and playing does not move that.
	clock.now += 5 * DAY
	assert.equal((await sync()).status, 200)
	clock.now += 2 * DAY
	assert.equal((await sync()).error, 'session')
	await enter('google')
	clock.now += 31 * DAY
	assert.equal((await sync()).error, 'session')
	await enter('google')
	const old = jar.get('__Host-veil')
	await post('auth/leave')
	assert.equal(jar.size, 0)
	jar.set('__Host-veil', old)
	assert.equal((await sync()).status, 401)
	assert.equal(await count('sessioni'), 0)
	// In the database there is no value that opens a session.
	await enter('google')
	assert.ok(!JSON.stringify(await base.q`SELECT * FROM sessioni`).includes(jar.get('__Host-veil')))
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
	for (const table of ['utenti', 'accessi', 'indirizzi', 'sessioni', 'nonce', 'attese', 'personaggi', 'riserva', 'unioni']) assert.equal(await count(table), 0, table)
	assert.equal((await b.sync()).status, 401)
})

test('only the page of the game may call', async () => {
	const { enter, post, env, count } = await open()
	await enter('google')
	const push = { push: [{ id: id(1), base: 0, data: hero('X'), note: '' }], drop: [], hold: [], aside: [] }
	for (const headers of [{ Origin: 'https://altro.example' }, { Origin: 'null' }, { Origin: '' }, { 'X-Veil': '' }, { 'Content-Type': 'text/plain' }])
		assert.equal((await post('sync', push, headers)).status, 403, JSON.stringify(headers))
	assert.equal(await count('personaggi'), 0)
	assert.equal((await post('constructor')).status, 404)
	// Nothing about the inside is told.
	env.store = { ...env.store, known: () => { throw Error('Login failed for user sa') } }
	const broken = await post('sync', push)
	assert.deepEqual(broken, { status: 500, error: 'broken', message: 'Qualcosa non ha funzionato. Riprova più tardi.' })
})

test('everything reserved is closed to who is not inside, except what is declared open', async () => {
	const { env, enter, post } = await open()
	const ask = (path, method = 'GET') => answer(new Request(`${SITE}${path}`, { method, headers: { Origin: SITE, 'X-Veil': '1', 'Content-Type': 'application/json' }, ...(method === 'POST' && { body: '{}' }) }), env)
	for (const path of ['/api/me', '/api/sync', '/api/erase', '/api/nothing', '/auth/nothing', '/riservato/x', '/api', '/api/me/']) for (const method of ['GET', 'POST']) {
		const reply = await ask(path, method)
		assert.equal(reply.status, 401, `${method} ${path}`)
		assert.equal(reply.headers.get('Cache-Control'), 'private, no-store')
	}
	assert.equal((await ask('/altro')).status, 404)
	assert.deepEqual([(await ask('/api/salute')).status, (await ask('/auth/nonce?purpose=enter')).status, (await ask('/auth/nonce?purpose=x')).status], [200, 200, 400])
	await enter('google')
	assert.equal((await post('riservato/x', null)).status, 404)
})

// An installed game: no cookies, no origin, a secret of its own.
function installed(env, app = 'windows') {
	const secret = randomBytes(32).toString('base64url'), key = createHash('sha256').update(secret).digest('base64url')
	const post = async (path, body = {}, headers = {}) => {
		const r = await answer(new Request(`${SITE}/${path}`, { method: 'POST', body: JSON.stringify(body), headers: { 'X-Veil': 'app', 'Content-Type': 'application/json', Authorization: `Bearer ${secret}`, ...headers } }), env)
		assert.equal(r.headers.getSetCookie().length, 0)
		return { status: r.status, ...await r.json() }
	}
	return { secret, key, post, ask: () => post('auth/app/ask', { app, key }), ready: () => post('auth/app/ready') }
}
const EMPTY = { push: [], drop: [], hold: [], aside: [] }

test('an app enters with the yes of its person, and with the same characters', async () => {
	const { env, enter, save, post, count } = await open(), app = installed(env)
	const { player } = await enter('google')
	await save(1, 'Oda')
	assert.equal((await app.ready()).status, 401)
	const asked = await app.ask()
	assert.match(asked.code, /^[BCDFGHJKLMNPQRSTVWXZ]{8}$/)
	assert.equal(asked.page, `${SITE}/accesso/#app=${asked.code}`)
	assert.equal((await app.ready()).result, 'wait')
	assert.equal((await app.post('api/sync', EMPTY)).status, 401)
	assert.deepEqual(await post('auth/app/look', { code: asked.code }), { status: 200, app: 'windows' })
	assert.equal((await app.ready()).result, 'wait')
	assert.equal((await post('auth/app/allow', { code: asked.code })).app, 'windows')
	// However often it asks: an answer lost on the way does no harm.
	for (let i = 0; i < 2; i++) assert.deepEqual(await app.ready(), { status: 200, result: 'in', player, email: (await post('api/me')).ways[0].email })
	assert.match((await app.post('api/sync', EMPTY)).email, /@/)
	assert.equal((await app.post('api/sync', EMPTY)).fresh[0].data, hero('Oda'))
	// The code served, and neither code nor secret is written anywhere.
	assert.equal((await post('auth/app/allow', { code: asked.code })).error, 'code')
	assert.equal(await count('richieste'), 0)
	assert.ok(!JSON.stringify(await base.q`SELECT * FROM sessioni`).includes(app.secret))
})

test('the code of an app ends after ten minutes, and with a no', async () => {
	const { env, enter, post, clock } = await open()
	await enter('google')
	const late = installed(env), { code } = await late.ask()
	clock.now += 10 * MINUTE
	assert.equal((await post('auth/app/look', { code })).error, 'code')
	assert.equal((await post('auth/app/allow', { code })).error, 'code')
	assert.equal((await late.ready()).status, 401)
	const no = installed(env), second = (await no.ask()).code
	await post('auth/app/deny', { code: second })
	assert.equal((await no.ready()).status, 401)
	assert.equal((await post('auth/app/allow', { code: second })).error, 'code')
	for (const bad of [undefined, 'AAAAAAAA', second.toLowerCase(), `${second}B`]) assert.equal((await post('auth/app/look', { code: bad })).status, 400)
	for (const bad of [{ app: 'x', key: no.key }, { app: 'windows', key: 'x' }, { app: 'windows' }]) assert.equal((await no.post('auth/app/ask', bad)).status, 400)
})

test('only a person who is inside says yes, and only the app that asked enters', async () => {
	const { env, enter, browser } = await open(), app = installed(env), other = installed(env)
	const { code } = await app.ask()
	for (const act of ['look', 'allow', 'deny']) assert.equal((await browser().post(`auth/app/${act}`, { code })).status, 401)
	const inside = browser()
	await inside.enter('google')
	await inside.post('auth/app/allow', { code })
	assert.equal((await other.ready()).status, 401)
	// An app cannot say yes to another.
	const next = (await other.ask()).code
	assert.equal((await app.post('auth/app/allow', { code: next })).status, 403)
	assert.equal((await other.ready()).result, 'wait')
	await enter('google')
})

test('an app does nothing but play: no page speaks as an app, no app as the page', async () => {
	const { env, jar, enter, post } = await open(), app = installed(env)
	await enter('google')
	await post('auth/app/allow', { code: (await app.ask()).code })
	for (const act of ['me', 'choose', 'restore', 'forget', 'erase', 'app/close']) assert.equal((await app.post(`api/${act}`)).status, 403, act)
	assert.equal((await app.post('auth/entra', { id_token: 'x' })).status, 403)
	assert.equal((await app.post('riservato/x')).status, 404)
	// A page always says where it comes from, even the one of the game.
	for (const Origin of [SITE, 'https://evil.example', 'null']) assert.equal((await app.post('api/sync', EMPTY, { Origin })).status, 403)
	assert.equal((await post('auth/app/ask', { app: 'windows', key: app.key })).status, 403)
	// The cookie does not serve an app, nor its secret a page.
	assert.equal((await app.post('api/sync', EMPTY, { Authorization: '', Cookie: `__Host-veil=${jar.get('__Host-veil')}` })).status, 401)
	assert.equal((await app.post('api/sync', EMPTY, { Authorization: `Bearer ${jar.get('__Host-veil')}` })).status, 401)
	jar.set('__Host-veil', app.secret)
	assert.equal((await post('me')).status, 401)
})

test('the session of an app renews, is closed alone from the page, and falls with the account', async () => {
	const { env, clock, enter, post, count } = await open(), one = installed(env), two = installed(env, 'android'), three = installed(env, 'ios')
	await enter('google')
	for (const app of [one, two, three]) { await post('auth/app/allow', { code: (await app.ask()).code }); clock.now += 1000 }
	// As if they had entered before one alone could play.
	await base.q`UPDATE sessioni SET gioca = 1`
	const { apps } = await post('me')
	assert.deepEqual(apps.map(a => a.app), ['ios', 'android', 'windows'])
	assert.ok(!one.key.startsWith(apps[0].id) && one.key.startsWith(apps[2].id))
	assert.equal((await post('api/app/close', { id: apps[2].id })).status, 200)
	assert.equal((await one.ready()).status, 401)
	await three.post('auth/leave')
	assert.equal((await three.ready()).status, 401)
	for (let i = 0; i < 7; i++) { clock.now += 25 * DAY; assert.equal((await two.ready()).status, 200, i) }
	clock.now += 6 * DAY
	assert.equal((await two.ready()).status, 401)
	await enter('google')
	const last = installed(env)
	await post('auth/app/allow', { code: (await last.ask()).code })
	await base.db.exec('UPDATE utenti SET bloccato = 1')
	assert.equal((await last.ready()).status, 403)
	await base.db.exec('UPDATE utenti SET bloccato = 0')
	assert.equal((await post('erase')).status, 200)
	assert.equal((await last.ready()).status, 401)
	assert.equal(await count('sessioni'), 0)
})

test('an app enters even when the person already has twenty devices', async () => {
	const { env, clock, enter, post, browser, count } = await open(), app = installed(env)
	for (let i = 0; i < 20; i++) { await browser().enter('google'); clock.now += 1000 }
	await enter('google')
	clock.now += 1000
	await post('auth/app/allow', { code: (await app.ask()).code })
	assert.equal((await app.ready()).result, 'in')
	assert.equal(await count('sessioni'), 20)
})

test('one plays from one place at a time, and the last who begins stays', async () => {
	const { env, enter, post, browser, save } = await open(), other = browser(), app = installed(env), second = installed(env), stranger = browser()
	const start = { ...EMPTY, start: true }
	await enter('google')
	await stranger.enter('other')
	assert.equal((await stranger.post('sync', start)).status, 200)
	// Inside, but not at play yet.
	assert.equal((await post('sync', EMPTY)).error, 'moved')
	assert.equal((await post('sync', start)).status, 200)
	assert.equal((await post('sync', EMPTY)).status, 200)
	// To look at the account elsewhere sends nobody out; to play does.
	await other.enter('google')
	assert.equal((await other.post('me')).status, 200)
	assert.equal((await post('sync', EMPTY)).status, 200)
	assert.equal((await other.post('sync', start)).status, 200)
	const gone = await post('sync', start)
	assert.deepEqual([gone.status, gone.error], [401, 'moved'])
	assert.equal((await post('me')).error, 'moved')
	// An app with its yes: the browser that gave it stays inside and does not play.
	const { code } = await app.ask()
	assert.equal((await other.post('sync', EMPTY)).status, 200)
	await other.post('auth/app/allow', { code })
	assert.equal((await app.post('api/sync', EMPTY)).status, 200)
	assert.equal((await other.post('me')).apps.length, 1)
	assert.equal((await other.post('sync', EMPTY)).error, 'moved')
	assert.equal((await app.post('api/sync', start)).status, 200)
	// A code that is worth nothing sends nobody out.
	assert.equal((await other.post('auth/app/allow', { code })).error, 'code')
	assert.equal((await app.post('api/sync', EMPTY)).status, 200)
	// Another app, then the game in the browser.
	await other.post('auth/app/allow', { code: (await second.ask()).code })
	assert.equal((await app.post('api/sync', start)).error, 'moved')
	assert.equal((await other.post('me')).apps.length, 1)
	assert.equal((await other.post('sync', start)).status, 200)
	assert.equal((await second.post('api/sync', EMPTY)).error, 'moved')
	assert.equal((await second.post('auth/leave')).status, 200)
	// Two at the same moment: one stays. Who is out enters again and plays.
	await enter('google')
	const both = await Promise.all([post('sync', start), other.post('sync', start)])
	assert.ok(both.some(r => r.status === 200))
	const after = [await post('sync', EMPTY), await other.post('sync', EMPTY)]
	assert.equal(after.filter(r => r.status === 200).length, 1)
	assert.equal((await stranger.post('sync', EMPTY)).status, 200)
})

test('the account of any company enters, and its word on the address proves nothing', async () => {
	const { world, env, enter, work, post, start, bring, browser, count } = await open()
	const other = '33333333-4444-4555-8666-777777777777'
	Object.assign(world.people, {
		clerk: { oid: 'bbbbbbbb-0000-4000-8000-000000000001', email: 'Ada@firm.example', firm: FIRM },
		twin: { oid: 'bbbbbbbb-0000-4000-8000-000000000001', email: 'ada@other.example', firm: other },
		liar: { oid: 'bbbbbbbb-0000-4000-8000-000000000002', email: 'oda.vera+gioco@example.org', firm: other },
		early: { oid: 'aaaaaaaa-0000-4000-8000-00000000000a', email: 'ada@firm.example' }
	})
	const asked = await post('auth/nonce?purpose=enter&door=azienda', null)
	assert.deepEqual([asked.client, asked.authority], [WORK_CLIENT, `${OFFICE}/organizations`])
	assert.equal((await post('auth/nonce?purpose=enter&door=x', null)).status, 400)
	const { player } = await work('enter', 'clerk')
	assert.match(player, /^[0-9a-f-]{36}$/)
	assert.equal((await browser().work('enter', 'clerk')).player, player)
	const [way] = (await post('me')).ways
	assert.deepEqual([way.provider, way.email], ['azienda', 'ada@firm.example'])
	// The same number in another company is another person.
	assert.notEqual((await browser().work('enter', 'twin')).player, player)
	// What a company writes keeps nobody else out of their own address.
	assert.equal(await count('indirizzi'), 0)
	const owner = browser(), early = await owner.enter('early')
	assert.equal(early.status, 200)
	assert.notEqual(early.player, player)
	// And it does not open the account of who has that address.
	await browser().enter('google')
	assert.equal((await browser().work('enter', 'liar')).error, 'taken')
	// Each door takes only its own tokens, also of the right person.
	assert.equal((await bring(world.token('clerk', (await start('enter')).nonce))).error, 'token')
	assert.equal((await work('enter', 'google')).error, 'token')
	const { privateKey } = generateKeyPairSync('rsa', { modulusLength: 2048 })
	for (const [more, how] of [
		[{ iss: `${OFFICE}/${other}/v2.0` }], [{ tid: other }], [{ iss: `${OFFICE}/{tenantid}/v2.0` }], [{ iss: `https://sts.windows.net/${FIRM}/` }], [{ aud: CLIENT }], [{ nonce: 'x' }],
		[{ tid: '9188040d-6c67-4c5b-b112-36a304b66dad', iss: `${OFFICE}/9188040d-6c67-4c5b-b112-36a304b66dad/v2.0` }], [{ tid: '../x', iss: `${OFFICE}/../x/v2.0` }], [{}, { key: privateKey }]
	]) assert.equal((await browser().work('enter', 'clerk', more, how)).error, 'token', JSON.stringify(more))
	// A key that Microsoft gives to one issuer alone signs for no other.
	world.pairs[0].issuer = `${OFFICE}/${other}/v2.0`
	const strict = trial(SITE, world.people, base).env.work, { nonce } = asked
	strict.gate = workplace({ client: WORK_CLIENT, keys: `${OFFICE}/organizations/discovery/v2.0/keys` }, () => world.keys())
	await assert.rejects(strict.gate(world.token('clerk', nonce), nonce, env.now()), /another issuer/)
	assert.equal((await strict.gate(world.token('twin', nonce), nonce, env.now())).tid, other)
	delete world.pairs[0].issuer
	// Joined to another way in, it opens the same characters.
	assert.equal((await owner.trip('prove', 'early')).result, 'proven')
	world.people.second = { oid: 'bbbbbbbb-0000-4000-8000-000000000009', email: 'ada@firm.example', firm: FIRM }
	assert.equal((await owner.work('link', 'second')).result, 'linked')
	assert.equal((await browser().work('enter', 'second')).player, early.player)
	assert.equal((await owner.work('prove', 'second')).result, 'proven')
	// Where there is no such door, nobody knocks.
	delete env.work
	assert.equal((await post('auth/nonce?purpose=enter&door=azienda', null)).status, 400)
})

test('nobody closes the app of another', async () => {
	const { env, enter, post, browser } = await open(), app = installed(env), thief = browser()
	await enter('google')
	await thief.enter('other')
	await post('auth/app/allow', { code: (await app.ask()).code })
	await thief.post('api/app/close', { id: (await post('me')).apps[0].id })
	assert.equal((await app.ready()).result, 'in')
	assert.deepEqual((await thief.post('me')).apps, [])
})

test('who is blocked goes out and stays out', async () => {
	const { enter, sync, trip, browser } = await open()
	const { player } = await enter('google')
	await browser().enter('apple')
	await base.q`UPDATE utenti SET bloccato = 1 WHERE id = ${player}`
	assert.deepEqual([(await sync()).error, (await browser().enter('google')).error], ['blocked', 'blocked'])
	const b = browser()
	await b.enter('apple')
	assert.equal((await b.trip('link', 'google')).error, 'elsewhere')
	assert.ok(trip)
})

test('many devices of one person at the same moment: every character arrives', async () => {
	const { enter, browser, sync, count } = await open()
	await enter('google')
	const all = await Promise.all(Array.from({ length: 6 }, async (_, n) => { const b = browser(); await b.enter('google'); return () => b.save(n + 1, `N${n}`) }))
	assert.deepEqual((await Promise.all(all.map(go => go()))).map(r => r.status), Array(6).fill(200))
	assert.equal((await sync()).fresh.length, 6)
	// The same character: one wins, the others learn of it.
	const same = await Promise.all(all.map((_, n) => sync({ push: [{ id: id(1), base: 1, data: hero('N0', n + 1), note: '' }] })))
	assert.equal(same.filter(r => r.conflicts.length === 0).length, 1)
	assert.equal((await base.q`SELECT versione FROM personaggi WHERE id = ${id(1)}`)[0].versione, 2)
	assert.equal(await count('personaggi'), 6)
})

test('the Worker, as wrangler packs it and with the settings of the trial', async () => {
	const folder = mkdtempSync(join(tmpdir(), 'veil-')), here = fileURLToPath(new URL('.', import.meta.url))
	mkdirSync(join(folder, 'site'))
	writeFileSync(join(folder, 'site', 'index.html'), 'x')
	execFileSync(join(here, 'node_modules/.bin/wrangler'), ['deploy', '--dry-run', '--env', 'prova', '--assets', join(folder, 'site'), '--outdir', folder], { cwd: here, stdio: 'pipe', env: { ...process.env, WRANGLER_SEND_METRICS: 'false', CI: '1' } })
	const { compatibility_date, env: { prova } } = JSON.parse(readFileSync(join(here, 'wrangler.jsonc'), 'utf8').replace(/^\s*\/\/.*$/gm, ''))
	assert.deepEqual([prova.workers_dev, prova.ratelimits[0].simple], [false, { limit: 120, period: 60 }])
	assert.equal(prova.vars.ENTRA_ISSUER, `https://${prova.vars.ENTRA_TENANT}.ciamlogin.com/${prova.vars.ENTRA_TENANT}/v2.0`)
	const world = pretend({ ...structuredClone(PEOPLE), clerk: { oid: 'bbbbbbbb-0000-4000-8000-000000000001', email: 'ada@firm.example', firm: FIRM } })
	const engine = new Miniflare(convertV4MiniflareOptions({ modules: true, cf: false, script: readFileSync(join(folder, 'worker.js'), 'utf8'), compatibilityDate: compatibility_date, d1Databases: ['DB'], ratelimits: { LIMIT: prova.ratelimits[0] },
		bindings: { ...prova.vars, SITE, ENTRA_TENANT: TENANT, ENTRA_CLIENT: CLIENT, ENTRA_AUTHORITY: `${HOST}/${TENANT}`, ENTRA_ISSUER: world.settings.issuer, ENTRA_KEYS: world.settings.keys },
		outboundService: request => [world.settings.keys, prova.vars.WORK_KEYS].includes(request.url) ? Reply.json(world.publish()) : new Reply('', { status: 500 }) }))
	try {
		const db = await engine.getD1Database('DB')
		await db.batch(migrations().map(line => db.prepare(line)))
		const ask = (path, body, cookie = '', ip = '192.0.2.1') => engine.dispatchFetch(`${SITE}${path}`, { headers: { Origin: SITE, 'X-Veil': '1', 'Content-Type': 'application/json', Cookie: cookie, 'CF-Connecting-IP': ip }, ...(body && { method: 'POST', body: JSON.stringify(body) }) })
		const trip = await ask('/auth/nonce?purpose=enter'), { nonce } = await trip.json()
		const entered = await ask('/auth/entra', { id_token: world.token('google', nonce) }, trip.headers.getSetCookie()[0].split(';')[0])
		assert.equal(entered.status, 200, await entered.clone().text())
		const cookie = entered.headers.getSetCookie().find(c => c.startsWith('__Host-veil=')).split(';')[0]
		const save = await ask('/api/sync', { push: [{ id: id(1), base: 0, data: hero('Oda'), note: '' }], drop: [], hold: [], aside: [], start: true }, cookie)
		assert.deepEqual((await save.json()).kept, { [id(1)]: 1 })
		assert.equal((await ask('/api/me', {})).status, 401)
		// The account of a company, with a token as Microsoft writes it: born five minutes ago.
		const out = await ask('/auth/nonce?purpose=enter&door=azienda'), office = await out.json(), born = Math.floor(Date.now() / 1000) - 300
		assert.match(office.authority, /organizations$/)
		assert.equal(office.client, prova.vars.WORK_CLIENT)
		const clerk = await ask('/auth/entra', { door: 'azienda', id_token: world.token('clerk', office.nonce, { aud: office.client, iat: born, nbf: born, exp: born + 3900, rh: '1.x', uti: 'x', sid: 'x' }) }, out.headers.getSetCookie()[0].split(';')[0])
		assert.equal(clerk.status, 200, await clerk.clone().text())
		// One line that knocks too often waits; another one enters.
		const many = []
		for (let i = 0; i < 125; i++) many.push((await ask('/auth/nonce?purpose=enter', null, '', '192.0.2.9')).status)
		assert.ok(many.slice(0, 100).every(s => s === 200) && many.at(-1) === 429, many.join())
		assert.equal((await ask('/auth/nonce?purpose=enter')).status, 200)
	} finally {
		await engine.dispose()
		rmSync(folder, { recursive: true })
	}
})

test('the trial and the production share nothing but the way in', () => {
	const text = readFileSync(new URL('wrangler.jsonc', import.meta.url), 'utf8'), { prova, produzione } = JSON.parse(text.replace(/^\s*\/\/.*$/gm, '')).env
	const one = (all, what) => [all.routes[0].pattern, all.d1_databases[0].database_id, all.d1_databases[0].database_name, all.ratelimits[0].namespace_id, all.vars.SITE][what]
	for (let i = 0; i < 5; i++) assert.notEqual(one(prova, i), one(produzione, i))
	for (const all of [prova, produzione]) {
		assert.equal(all.vars.SITE, `https://${one(all, 0)}`)
		// Without it wrangler would make a database by itself, outside Europe too.
		assert.ok(one(all, 1))
	}
	const same = ({ vars: { SITE, ...vars }, routes, d1_databases, ratelimits, ...rest }) => ({ vars, rest })
	assert.deepEqual(same(produzione), same(prova))
})
