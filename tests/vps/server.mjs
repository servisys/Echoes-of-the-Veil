// Stands in for the accounts where only the installation is under test: same
// variables, same commands. "note" is all it remembers.
import { createServer } from 'node:http'
import { DatabaseSync } from 'node:sqlite'
const db = new DatabaseSync(process.env.DATABASE)
if (process.argv[2] === '--copia') {
	db.prepare('VACUUM INTO ?').run(process.argv[3])
	process.exit()
}
if (VERSION_IS_BROKEN) throw Error('broken on purpose')
db.exec('PRAGMA journal_mode = WAL; CREATE TABLE IF NOT EXISTS notes (note TEXT)')
const server = createServer((req, res) => {
	if (req.method === 'POST') db.prepare('INSERT INTO notes VALUES (?)').run(req.url)
	res.end(JSON.stringify({ origin: req.headers.origin, cookie: req.headers.cookie, path: req.url, notes: db.prepare('SELECT note FROM notes').all().map(n => n.note) }))
}).listen(+process.env.PORT, '127.0.0.1')
process.on('SIGTERM', () => server.close(() => { db.close(); process.exit() }))
