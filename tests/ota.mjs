// Updates in pieces, against a server that breaks off, loses files and lies:
// node tests/ota.mjs
import { spawn } from 'node:child_process'
import { createHash, generateKeyPairSync, randomBytes, sign } from 'node:crypto'
import { createServer } from 'node:http'
import { mkdtempSync, readdirSync, rmSync } from 'node:fs'
import { gzipSync } from 'node:zlib'
import { tmpdir } from 'node:os'
import { join } from 'node:path'

const { publicKey, privateKey } = generateKeyPairSync('rsa', { modulusLength: 2048 }), other = generateKeyPairSync('rsa', { modulusLength: 2048 })
const digest = data => createHash('sha256').update(data).digest('hex')
let struck, SITE, mode = {}, asked = [], blob, list
const server = createServer(async (req, res) => {
	const text = async () => { let t = ''; for await (const part of req) t += part; return t }
	// The game says which files the new version has: name, text or size, digest.
	if (req.url === '/files') {
		const files = JSON.parse(await text())
		const rows = [], parts = []
		let at = 0
		for (const [name, from] of files) {
			const data = typeof from === 'number' ? randomBytes(from) : Buffer.from(from, 'base64')
			rows.push([name, at, data.length, digest(data)])
			parts.push(data)
			at += data.length
		}
		list = gzipSync(JSON.stringify(rows))
		blob = Buffer.concat([...parts, list])
		return res.end(JSON.stringify(rows))
	}
	if (req.url === '/mode') {
		const before = asked
		mode = JSON.parse(await text())
		asked = []
		return res.end(JSON.stringify(before))
	}
	if (req.url === '/versione.json') {
		if (mode.away) return req.destroy()
		if (mode.text !== undefined) return res.end(mode.text)
		const testo = JSON.stringify({ tipo: mode.kind || 'windows', versione: mode.version, intera: `${mode.version} (abc)`, guscio: mode.shell || 'conchiglia',
			installatore: { nome: `Echoes-of-the-Veil-${mode.version}-windows.exe`, peso: 5, sha256: '0'.repeat(64) },
			pezzi: { nome: `Echoes-of-the-Veil-${mode.version}-windows.pezzi`, indice: blob.length - list.length, lungo: list.length, sha256: digest(list) } })
		const firma = sign('sha256', Buffer.from(testo), (mode.stranger ? other : { privateKey }).privateKey).toString('base64')
		return res.end(JSON.stringify({ pagina: '0'.repeat(16), app: { windows: { file: `${mode.home || SITE}/app/Echoes-of-the-Veil-${mode.version}-windows.exe`, testo: mode.changed ? testo.replace(mode.version, '9.9') : testo, firma } } }))
	}
	const range = /^bytes=(\d+)-(\d+)$/.exec(req.headers.range || '')
	if (!req.url.endsWith(`${mode.version}-windows.pezzi`) || !range) return res.writeHead(404).end()
	const [first, last] = range.slice(1).map(Number)
	asked.push([first, last - first + 1])
	// The computer goes off half way through a file.
	if (struck && asked.length === 3) return setTimeout(struck, 700)
	if (mode.missing && first < blob.length - list.length) return res.writeHead(404).end('no')
	const rest = Buffer.from(blob.subarray(first, last + 1))
	if (mode.lie && first < blob.length - list.length) rest[0] ^= 1
	res.writeHead(206, { 'Content-Length': rest.length })
	if (mode.cut !== asked.length) return res.end(rest)
	res.write(rest.subarray(0, rest.length / 2), () => setTimeout(() => res.destroy(), 100))
})
await new Promise(done => server.listen(0, '127.0.0.1', done))
SITE = `http://127.0.0.1:${server.address().port}`
const play = (part, home, strike) => new Promise(done => {
	const game = spawn('godot', ['--headless', '--script', 'res://tests/ota.gd'], { cwd: new URL('..', import.meta.url).pathname, stdio: ['ignore', 'pipe', 'pipe'],
		env: { ...process.env, XDG_DATA_HOME: home, VEIL_PART: part, VEIL_SITE: SITE, VEIL_KEY: publicKey.export({ type: 'spki', format: 'pem' }).trim().replaceAll('\n', '|') } })
	struck = strike && (() => { struck = null; game.kill('SIGKILL') })
	let said = ''
	for (const out of [game.stdout, game.stderr]) out.on('data', d => {
		said += d
		process.stdout.write(d)
		if (/^SCRIPT ERROR:/m.test(said)) setTimeout(() => game.kill(), 1000)
	})
	const limit = setTimeout(() => game.kill('SIGKILL'), 120e3)
	game.on('exit', code => {
		clearTimeout(limit)
		done(strike ? code === null : code === 0 && /^PASS ota/m.test(said) && !/^(SCRIPT )?ERROR:/m.test(said))
	})
})
const one = mkdtempSync(join(tmpdir(), 'veil-')), two = mkdtempSync(join(tmpdir(), 'veil-'))
const good = await play('', one) && await play('start', two, true) && readdirSync(join(two, 'godot/app_userdata/Echoes of the Veil/aggiornamento/pezzi')).length > 0 && await play('start', two)
for (const home of [one, two]) rmSync(home, { recursive: true, force: true })
process.exit(good ? 0 : 1)
