// What the service remembers, in Cosmos DB. "box" is a container whose
// partition key is /id and whose default time to live is -1 (on, but only for
// documents that name one): "u-…" is a player, "s-…" a session.
const about = e => e.code ?? e.statusCode

// A document that is not there is an answer, not a failure.
async function get(box, id) {
	try { return (await box.item(id, id).read()).resource ?? null } catch (e) { if (about(e) === 404) return null; throw e }
}
async function drop(box, id) {
	try { await box.item(id, id).delete() } catch (e) { if (about(e) !== 404) throw e }
}
const sessions = async (box, user) => (await box.items.query({
	query: 'SELECT c.id, c.expires, c._ts FROM c WHERE c.user = @user', parameters: [{ name: '@user', value: user }]
}).fetchAll()).resources

// Cosmos removes what has expired by itself; a day more than the session lasts.
const lasts = (expires, now) => Math.ceil((expires - now) / 1000) + 86400

export const cosmosStore = box => ({
	async enter({ id, provider, now, token, expires, most }) {
		const user = `u-${id}`
		let born = await get(box, user)
		if (!born) {
			try { born = (await box.items.create({ id: user, provider, created: now })).resource }
			// The same person entered from two places at once.
			catch (e) { if (about(e) !== 409 || !(born = await get(box, user))) throw e }
		}
		// "since" ties a session to this account and not to one deleted before,
		// which has the same id.
		await box.items.create({ id: `s-${token}`, user, since: born.created, expires, ttl: lasts(expires, now) })
		const all = (await sessions(box, user)).sort((a, b) => b.expires - a.expires || b._ts - a._ts)
		await Promise.all(all.slice(most).filter(s => s.id !== `s-${token}`).map(s => drop(box, s.id)))
	},
	async known(token, now) {
		const session = await get(box, `s-${token}`)
		if (!session || session.expires <= now) return null
		const user = await get(box, session.user)
		return user && user.created === session.since ? { id: user.id.slice(2), provider: user.provider, expires: session.expires } : null
	},
	async stay(token, expires, now) {
		const session = await get(box, `s-${token}`)
		if (!session) return
		// Only if nobody has changed or deleted it meanwhile: leaving wins.
		try { await box.item(session.id, session.id).replace({ ...session, expires, ttl: lasts(expires, now) }, { accessCondition: { type: 'IfMatch', condition: session._etag } }) }
		catch (e) { if (![404, 412].includes(about(e))) throw e }
	},
	leave: token => drop(box, `s-${token}`),
	async erase(id) {
		// The player first: from here on no session is valid, whatever follows.
		await drop(box, `u-${id}`)
		await Promise.all((await sessions(box, `u-${id}`)).map(s => drop(box, s.id)))
	}
})
