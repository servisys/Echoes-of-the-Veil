// The entrance of the installed game against the true service, with a person
// who confirms the code in a browser: node tests/app.mjs
import { spawn } from 'node:child_process'
import { createServer } from 'node:http'
import { mkdtempSync, rmSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { api, database, listen, trial } from '../accounts/local.mjs'
import { answer } from '../accounts/service.mjs'

let env, on = true
const seen = []
const port = await listen(createServer(async (req, res) => {
	if (req.url === '/network') {
		let text = ''
		for await (const part of req) text += part
		on = JSON.parse(text).on
		return res.end('{}')
	}
	// What the account holds, without playing from there.
	if (req.url === '/held') {
		let text = ''
		for await (const part of req) text += part
		return res.end(JSON.stringify({ fresh: await base.q`SELECT dati AS data FROM personaggi WHERE utente = ${JSON.parse(text).player}` }))
	}
	if (req.headers['x-veil'] === 'app') seen.push(req.headers)
	return on ? api(req, res, env) : req.destroy()
}))
const SITE = `http://127.0.0.1:${port}`, base = await database(), made = trial(SITE, { oda: { oid: 'aaaaaaaa-0000-4000-8000-000000000001', email: 'oda@example.org' }, ugo: { oid: 'aaaaaaaa-0000-4000-8000-000000000002', email: 'ugo@example.org' } }, base)
env = made.env
async function browser(name) {
	const post = async (path, body, cookie = '') => {
		const r = await answer(new Request(`${SITE}/auth/${path}`, { ...(body && { method: 'POST', body: JSON.stringify(body) }), headers: { Origin: SITE, 'X-Veil': '1', 'Content-Type': 'application/json', Cookie: cookie } }), env)
		return { ...await r.json(), cookies: r.headers.getSetCookie().map(c => c.split(';')[0]) }
	}
	const start = await post('nonce?purpose=enter')
	const { player, cookies } = await post('entra', { id_token: made.world.token(name, start.nonce) }, start.cookies[0])
	return { player, cookie: cookies.find(c => c.startsWith('__Host-veil=')) }
}
const a = await browser('oda'), b = await browser('ugo'), home = mkdtempSync(join(tmpdir(), 'veil-'))
const game = spawn('godot', ['--headless', '--script', 'res://tests/app.gd'], { cwd: new URL('..', import.meta.url).pathname, stdio: ['ignore', 'pipe', 'pipe'],
	env: { ...process.env, XDG_DATA_HOME: home, VEIL_SITE: SITE, VEIL_PLAYER: a.player, VEIL_COOKIE: a.cookie, VEIL_PLAYER_2: b.player, VEIL_COOKIE_2: b.cookie } })
let said = ''
for (const out of [game.stdout, game.stderr]) out.on('data', d => {
	said += d
	process.stdout.write(d)
	// A failed check leaves the game waiting for ever.
	if (/^SCRIPT ERROR:/m.test(said)) setTimeout(() => game.kill(), 1000)
})
const limit = setTimeout(() => game.kill('SIGKILL'), 240e3)
game.on('exit', code => {
	clearTimeout(limit)
	rmSync(home, { recursive: true, force: true })
	// As the service wants them, and no secret in what the game prints.
	const secrets = seen.map(h => h.authorization?.slice(7)).filter(Boolean)
	const clean = secrets.length > 5 && seen.every(h => !h.origin && !h.cookie) && !secrets.some(s => said.includes(s))
	process.exit(code === 0 && clean && /^PASS app/m.test(said) && !/^(SCRIPT )?ERROR:/m.test(said) ? 0 : 1)
})
