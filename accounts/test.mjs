// node --test accounts/test.mjs
import test from 'node:test'
import assert from 'node:assert/strict'
import { mkdtempSync, readFileSync, readdirSync, rmSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { matches, place, seal, serve } from './server.mjs'

const HOME = 'https://servisys.github.io'
const GOOD = 'lanterna verde sul molo'

async function open(t, more = {}) {
	const logged = []
	const { server, store } = serve({ origins: [HOME], proxy: true, log: (...a) => logged.push(a.join(' ')), ...more })
	await new Promise(done => server.listen(0, '127.0.0.1', done))
	t.after(() => new Promise(done => { server.close(done); server.closeAllConnections() }))
	const base = `http://127.0.0.1:${server.address().port}`
	const call = async (name, body = {}, { token, ip = '198.51.100.7', ...headers } = {}) => {
		const r = await fetch(`${base}/${name}`, { method: 'POST', body: typeof body === 'string' ? body : JSON.stringify(body),
			headers: { 'Content-Type': 'application/json', Origin: HOME, 'X-Forwarded-For': ip, ...(token ? { Authorization: `Bearer ${token}` } : {}), ...headers } })
		return { status: r.status, headers: r.headers, ...await r.json() }
	}
	const person = (username, over = {}) => ({ username, password: GOOD, email: 'Oda@example.org', adult: true, ...over })
	return { base, call, person, store, logged }
}

test('registering, entering, leaving', async t => {
	const { call, person, store, logged } = await open(t)
	const made = await call('register', person('Oda'))
	assert.equal(made.status, 200)
	assert.equal(made.username, 'Oda')
	assert.equal((await call('me', {}, { token: made.token })).email, 'O…@example.org')
	// The name is the same whatever its capitals.
	assert.equal((await call('register', person('oDA'))).error, 'taken')
	const back = await call('login', { username: ' ODA ', password: GOOD })
	assert.equal(back.username, 'Oda')
	assert.notEqual(back.token, made.token)
	await call('logout', {}, { token: made.token })
	assert.equal((await call('me', {}, { token: made.token })).status, 401)
	assert.equal((await call('me', {}, { token: back.token })).status, 200)
	// An address in use is not revealed.
	assert.equal((await call('register', person('Brisa'))).status, 200)
	const row = store.db.prepare('SELECT * FROM users WHERE id = 1').get()
	assert.match(row.password, /^scrypt\$17\$8\$1\$/)
	assert.equal(row.email_checked, 0)
	assert.ok(!store.db.prepare('SELECT token FROM sessions').all().some(s => s.token === back.token))
	assert.ok(!/oda|brisa|example|lanterna/i.test(logged.join('\n')))
})

test('what a registration refuses', async t => {
	const { call, person } = await open(t)
	for (const username of ['ab', 'x'.repeat(21), 'oda oda', '-oda', 'Òda', '<b>oda</b>', "o'--"])
		assert.equal((await call('register', person(username))).error, 'username', username)
	for (const email of ['oda', 'oda@', 'oda@localhost', 'a@b.it\nBcc: c@d.it', 'a b@c.it', '<a@b.it>'])
		assert.equal((await call('register', person('Oda', { email }))).error, 'email', email)
	assert.equal((await call('register', person('Oda', { password: 'x7 breve' }))).error, 'short')
	assert.equal((await call('register', person('Oda', { password: 'àb1'.repeat(43) }))).error, 'long')
	for (const password of ['aaaaaaaaaaaaaaaa', '1234567890123456', 'abcdefghijklmnop', 'lunalunalunaluna', 'Password-1234567', 'Echoes of the Veil', 'oda.di.montecorvo'])
		assert.equal((await call('register', person('oda.di.montecorvo', { password }))).error, 'guessable', password)
	assert.equal((await call('register', person('Oda', { adult: 'true' }))).error, 'adult')
	for (const body of ['', '[]', 'null', '{', '{"username":1}', JSON.stringify(person('Oda', { password: { $ne: 1 } }))])
		assert.equal((await call('register', body)).error, 'request', body)
	assert.equal((await call('register', 'x'.repeat(5000))).status, 413)
	// None of these used up the registrations of the hour.
	assert.equal((await call('register', person('Oda'))).status, 200)
})

test('guessing is slowed down, also when the guesses arrive together', async t => {
	let clock = 1e12
	const { call, person, logged } = await open(t, { now: () => clock })
	await call('register', person('Oda'))
	// Fewer than the line can hold, more than the limit allows.
	const wrong = await Promise.all(Array.from({ length: 14 }, (_, i) => call('login', { username: 'Oda', password: `sbagliata numero ${i}` })))
	assert.equal(wrong.filter(r => r.status === 401).length, 8)
	assert.equal(wrong.filter(r => r.status === 429).length, 6)
	assert.ok(+wrong.find(r => r.status === 429).headers.get('retry-after') > 0)
	assert.equal((await call('login', { username: 'Oda', password: GOOD })).status, 429)
	// A made-up address in front of the true one changes nothing.
	assert.equal((await call('login', { username: 'Oda', password: GOOD }, { ip: '203.0.113.9, 198.51.100.7' })).status, 429)
	// The owner, elsewhere, still enters. Good entries are not counted.
	for (let i = 0; i < 9; i++) assert.equal((await call('login', { username: 'Oda', password: GOOD }, { ip: '192.0.2.1' })).status, 200)
	clock += 16 * 60e3
	assert.equal((await call('login', { username: 'Oda', password: GOOD })).status, 200)
	assert.equal(logged.filter(l => l === 'wrong-password 198.51.100.7').length, 8)
	// Four more accounts in this hour, not five.
	const fresh = []
	for (let i = 0; i < 5; i++) fresh.push((await call('register', person(`Oda${i}`))).status)
	assert.deepEqual(fresh, [200, 200, 200, 200, 429])
})

test('an unknown name answers like a wrong password, in the same time', async t => {
	const { call, person } = await open(t)
	await call('register', person('Oda'))
	const spent = { Oda: [], Nessuno: [] }
	const said = {}
	for (let i = 0; i < 5; i++) for (const username of Object.keys(spent)) {
		const start = performance.now()
		const r = await call('login', { username, password: 'una frase sbagliata' })
		spent[username].push(performance.now() - start)
		said[username] = `${r.status} ${r.message}`
	}
	assert.equal(said.Oda, said.Nessuno)
	const middle = a => a.sort((x, y) => x - y)[2]
	assert.ok(Math.abs(middle(spent.Oda) - middle(spent.Nessuno)) < middle(spent.Oda) * .4, JSON.stringify(spent))
})

test('changing password, address, and deleting', async t => {
	const { call, person, store } = await open(t)
	const { token } = await call('register', person('Oda'))
	const other = (await call('login', { username: 'Oda', password: GOOD })).token
	const next = 'tredici corvi e un pozzo'
	assert.equal((await call('password', { password: 'non è questa', next }, { token })).status, 403)
	assert.equal((await call('password', { password: GOOD, next: 'corta' }, { token })).error, 'short')
	assert.equal((await call('password', { password: GOOD, next })).error, 'session')
	assert.equal((await call('password', { password: GOOD, next }, { token })).status, 200)
	// The other devices must enter again, this one stays.
	assert.equal((await call('me', {}, { token: other })).status, 401)
	assert.equal((await call('me', {}, { token })).status, 200)
	assert.equal((await call('login', { username: 'Oda', password: GOOD })).status, 401)
	assert.equal((await call('email', { password: next, email: 'nuova@example.net' }, { token })).email, 'n…@example.net')
	assert.equal((await call('email', { password: 'non è questa', email: 'ladro@example.net' }, { token })).status, 403)
	assert.equal((await call('delete', { password: 'non è questa' }, { token })).status, 403)
	assert.equal((await call('delete', { password: next }, { token })).status, 200)
	for (const table of ['users', 'sessions']) assert.equal(store.db.prepare(`SELECT count(*) n FROM ${table}`).get().n, 0)
	assert.equal((await call('me', {}, { token })).status, 401)
})

test('sessions end, and there are at most ten', async t => {
	let clock = 1e12
	const { call, person, store } = await open(t, { now: () => clock })
	const { token } = await call('register', person('Oda'))
	clock += 20 * 86400e3
	assert.equal((await call('me', {}, { token })).status, 200)
	clock += 20 * 86400e3
	// Used twenty days ago, so still good.
	assert.equal((await call('me', {}, { token })).status, 200)
	clock += 31 * 86400e3
	assert.equal((await call('me', {}, { token })).error, 'session')
	for (let i = 0; i < 12; i++) { clock++; await call('login', { username: 'Oda', password: GOOD }) }
	assert.equal(store.db.prepare('SELECT count(*) n FROM sessions').get().n, 10)
})

test('only the page of the game may call from a browser', async t => {
	const { base, call } = await open(t)
	const bad = await call('login', {}, { Origin: 'https://altro.example' })
	assert.equal(bad.status, 403)
	assert.equal(bad.headers.get('access-control-allow-origin'), null)
	assert.equal((await call('login', '{}', { 'Content-Type': 'text/plain' })).status, 415)
	const ahead = await fetch(`${base}/login`, { method: 'OPTIONS', headers: { Origin: HOME } })
	assert.equal(ahead.status, 204)
	assert.equal(ahead.headers.get('access-control-allow-origin'), HOME)
	assert.equal((await call('constructor')).status, 404)
	assert.equal((await fetch(`${base}/me`)).status, 404)
	assert.equal((await fetch(`${base}/health`)).status, 200)
})

test('what is on disk', async t => {
	const folder = mkdtempSync(join(tmpdir(), 'veil-'))
	t.after(() => rmSync(folder, { recursive: true }))
	const { call, person } = await open(t, { file: join(folder, 'a.db') })
	const { token } = await call('register', person('Oda'))
	const raw = readdirSync(folder).map(f => readFileSync(join(folder, f), 'latin1')).join('')
	assert.ok(raw.includes('Oda') && !raw.includes(GOOD) && !raw.includes(token))
})

test('small parts', async () => {
	assert.equal(place('::ffff:192.0.2.1'), '192.0.2.1')
	assert.equal(place('2001:db8:1:2:3:4:5:6'), place('2001:db8:1:2::9'))
	assert.notEqual(place('2001:db8:1:2::9'), place('2001:db8:1:3::9'))
	assert.equal(place('2001:db8::1'), '2001:db8:0:0::/64')
	const light = await seal('perché no', { log: 10, r: 8, p: 1 })
	assert.ok(await matches('perché no', light))
	assert.ok(await matches('perche\u0301 no', light))
	assert.ok(!await matches('perche no', light))
})
