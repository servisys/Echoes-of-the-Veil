// The forced update of the installed game, against a server that breaks off,
// starts again from the middle and lies: node tests/renew.mjs
import { spawn } from 'node:child_process'
import { createHash, generateKeyPairSync, randomBytes, sign } from 'node:crypto'
import { createServer } from 'node:http'
import { gzipSync } from 'node:zlib'
import { mkdtempSync, rmSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { join } from 'node:path'

const installer = randomBytes(20_000_000), sha256 = createHash('sha256').update(installer).digest('hex')
const { publicKey, privateKey } = generateKeyPairSync('rsa', { modulusLength: 2048 })
const digest = data => createHash('sha256').update(data).digest('hex'), small = Buffer.from('due')
const list = gzipSync(JSON.stringify([['prova/a.txt', 0, 3, digest(small)]])), pieces = Buffer.concat([small, list])
let SITE, mode = {}, asked = []
const server = createServer(async (req, res) => {
	if (req.url === '/mode') {
		let text = ''
		for await (const part of req) text += part
		const before = asked
		mode = JSON.parse(text)
		asked = []
		return res.end(JSON.stringify(before))
	}
	if (req.url === '/versione.json') {
		if (mode.away) return req.destroy()
		if (mode.text !== undefined) return res.end(mode.text)
		const app = (tipo, kind) => {
			const nome = `Echoes-of-the-Veil-${mode.version}-${kind}`
			const testo = JSON.stringify({ tipo, versione: mode.version, intera: mode.version, guscio: mode.light ? 'conchiglia' : 'altro', installatore: { nome, peso: installer.length, sha256: mode.wrong ? '0'.repeat(64) : sha256 }, pezzi: { nome: `Echoes-of-the-Veil-${mode.version}-${tipo}.pezzi`, indice: 3, lungo: list.length, sha256: digest(list) } })
			return { file: `${SITE}/app/${nome}`, testo, firma: sign('sha256', Buffer.from(testo), privateKey).toString('base64'), ...mode.more }
		}
		return res.end(JSON.stringify({ pagina: '0'.repeat(16), app: { windows: app('windows', 'windows.exe'), android: app('android', 'android.apk') } }))
	}
	if (!req.url.startsWith('/app/')) return res.writeHead(404).end()
	if (req.url.endsWith('.pezzi')) {
		const [from, to] = req.headers.range.slice(6).split('-').map(Number)
		return mode.lost ? res.writeHead(404).end() : res.writeHead(206).end(pieces.subarray(from, to + 1))
	}
	const [, first, last] = (/^bytes=(\d+)-(\d+)$/.exec(req.headers.range || '') || [0, 0, installer.length - 1]).map(Number)
	asked.push(first)
	if (mode.missing && mode.then) mode = mode.then, mode.gone = true
	if (mode.missing || mode.gone && !req.url.includes(mode.version)) return res.writeHead(404).end('no')
	const rest = mode.whole ? installer : installer.subarray(first, last + 1)
	res.writeHead(mode.whole ? 200 : 206, { 'Content-Length': rest.length, ...(!mode.whole && { 'Content-Range': `bytes ${first}-${last}/${installer.length}` }) })
	if (mode.cut !== asked.length) return res.end(rest)
	// Half way the line falls.
	res.write(rest.subarray(0, rest.length / 2), () => setTimeout(() => res.destroy(), 300))
})
await new Promise(done => server.listen(0, '127.0.0.1', done))
SITE = `http://127.0.0.1:${server.address().port}`
const home = mkdtempSync(join(tmpdir(), 'veil-'))
const game = spawn('godot', ['--headless', '--script', 'res://tests/renew.gd'], { cwd: new URL('..', import.meta.url).pathname, stdio: ['ignore', 'pipe', 'pipe'], env: { ...process.env, XDG_DATA_HOME: home, VEIL_SITE: SITE, VEIL_KEY: publicKey.export({ type: 'spki', format: 'pem' }).trim().replaceAll('\n', '|') } })
let said = ''
for (const out of [game.stdout, game.stderr]) out.on('data', d => {
	said += d
	process.stdout.write(d)
	// A failed check leaves the game waiting for ever.
	if (/^SCRIPT ERROR:/m.test(said)) setTimeout(() => game.kill(), 1000)
})
const limit = setTimeout(() => game.kill('SIGKILL'), 150e3)
game.on('exit', code => {
	clearTimeout(limit)
	rmSync(home, { recursive: true, force: true })
	process.exit(code === 0 && /^PASS renew/m.test(said) && !/^(SCRIPT )?ERROR:/m.test(said) ? 0 : 1)
})
