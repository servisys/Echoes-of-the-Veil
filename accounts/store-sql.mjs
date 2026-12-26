// What the service remembers, in SQL: D1 at Cloudflare, SQLite elsewhere
// (local.mjs shows how). "db" has prepare().bind().first()/run() and batch().
export const sqlStore = db => ({
	async enter({ id, provider, now, token, expires, most }) {
		await db.batch([
			db.prepare('INSERT INTO users (id,provider,created) VALUES (?,?,?) ON CONFLICT DO NOTHING').bind(id, provider, now),
			db.prepare('DELETE FROM sessions WHERE expires <= ?').bind(now),
			db.prepare('INSERT INTO sessions (token,user,expires) VALUES (?,?,?)').bind(token, id, expires),
			db.prepare('DELETE FROM sessions WHERE user = ?1 AND token NOT IN (SELECT token FROM sessions WHERE user = ?1 ORDER BY expires DESC, rowid DESC LIMIT ?2)').bind(id, most)
		])
	},
	known: (token, now) => db.prepare('SELECT users.id, users.provider, sessions.expires FROM sessions JOIN users ON users.id = sessions.user WHERE sessions.token = ? AND sessions.expires > ?').bind(token, now).first(),
	stay: (token, expires) => db.prepare('UPDATE sessions SET expires = ? WHERE token = ?').bind(expires, token).run(),
	leave: token => db.prepare('DELETE FROM sessions WHERE token = ?').bind(token).run(),
	erase: id => db.batch([
		db.prepare('DELETE FROM sessions WHERE user = ?').bind(id),
		db.prepare('DELETE FROM users WHERE id = ?').bind(id)
	])
})
