// Starts the true service with two devices of one player inside, then the test
// of the game: node tests/cloud.mjs
import { spawn } from 'node:child_process'
import { createServer } from 'node:http'
import { mkdtempSync, rmSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { api, database, listen, trial } from '../accounts/local.mjs'
import { answer } from '../accounts/service.mjs'

const SITE = 'https://echoes.example.test'
const base = await database(), { env, world } = trial(SITE, { oda: { oid: 'aaaaaaaa-0000-4000-8000-000000000001', email: 'oda@example.org' } }, base)
let on = true
const port = await listen(createServer(async (req, res) => {
	if (req.url === '/network') {
		let text = ''
		for await (const part of req) text += part
		on = JSON.parse(text).on
		return res.end('{}')
	}
	if (!on) return req.destroy()
	// The other device of cloud.gd speaks without sending this one out:
	// what is tried here is how the characters travel.
	await base.q`UPDATE sessioni SET gioca = 1`
	return api(req, res, env)
}))
async function device() {
	const post = async (path, body, cookie = '') => {
		const r = await answer(new Request(`${SITE}/auth/${path}`, { ...(body && { method: 'POST', body: JSON.stringify(body) }), headers: { Origin: SITE, 'X-Veil': '1', 'Content-Type': 'application/json', Cookie: cookie } }), env)
		return { ...await r.json(), cookies: r.headers.getSetCookie().map(c => c.split(';')[0]) }
	}
	const start = await post('nonce?purpose=enter')
	const { player, cookies } = await post('entra', { id_token: world.token('oda', start.nonce) }, start.cookies[0])
	return { player, cookie: cookies.find(c => c.startsWith('__Host-veil=')) }
}
const a = await device(), b = await device(), home = mkdtempSync(join(tmpdir(), 'veil-'))
const game = spawn('godot', ['--headless', '--script', 'res://tests/cloud.gd'], { cwd: new URL('..', import.meta.url).pathname, stdio: ['ignore', 'pipe', 'pipe'],
	env: { ...process.env, XDG_DATA_HOME: process.env.XDG_DATA_HOME || home, VEIL_SITE: SITE, VEIL_API: `http://127.0.0.1:${port}/api/`, VEIL_PLAYER: a.player, VEIL_COOKIE_A: a.cookie, VEIL_COOKIE_B: b.cookie } })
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
	process.exit(code === 0 && /^PASS cloud/m.test(said) && !/^(SCRIPT )?ERROR:/m.test(said) ? 0 : 1)
})
