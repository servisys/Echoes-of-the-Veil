// What the accounts remember, in D1. migrations/ explains the tables.
//
// D1 has no transaction that reads, thinks and then writes. So every change
// notes the turn of the person before reading, decides, and writes all in one
// batch that is refused whole if the turn has moved on or a key is taken; then
// it starts again. The keys of the tables hold in any case.
const DAY = 86400e3
export const SEATS = 10
export const SESSION = 30 * DAY, LONGEST = 180 * DAY
const KEPT = 30 * DAY, SHELF = 40
const SESSIONS = 20
const WAIT = 10 * 60e3
const TRIES = 8

export const queries = db => (parts, ...values) => db.prepare(parts.join('?')).bind(...values)

export function store(db) {
	const q = queries(db)
	const read = async (...all) => (await db.batch(all)).map(r => r.results)

	// "work" reads, and gives back its answer; what it passes to "write" is done
	// all together or not at all.
	async function change(people, work) {
		for (let i = 1; ; i++) {
			const turns = people.length ? (await read(...people.map(id => q`SELECT giro FROM utenti WHERE id = ${id}`))).map(r => r[0]?.giro) : []
			if (turns.includes(undefined)) return null
			const writes = [], answer = await work((...all) => writes.push(...all))
			if (!writes.length) return answer
			try {
				// An empty turn is refused by its column, and all the rest with it.
				await db.batch([...people.map((id, n) => q`UPDATE utenti SET giro = CASE WHEN giro = ${turns[n]} THEN giro + 1 END WHERE id = ${id}`), ...writes])
				return answer
			} catch (e) {
				if (i === TRIES || !/constraint/i.test(e.message)) throw e
			}
		}
	}

	const crowd = person => q`DELETE FROM sessioni WHERE utente = ${person} AND chiave NOT IN
		(SELECT chiave FROM sessioni WHERE utente = ${person} ORDER BY MAX(provata, creata) DESC, chiave LIMIT ${SESSIONS})`
	const session = (person, { token, now }) => [
		q`INSERT INTO sessioni (chiave, utente, creata, scade, provata, gioca) VALUES (${token}, ${person}, ${now}, ${now + SESSION}, ${now}, 0)`,
		crowd(person)]
	const shelve = (person, { nome, cenno, dati }, why, now) =>
		q`INSERT INTO riserva (id, utente, nome, cenno, dati, motivo, fino) VALUES (${crypto.randomUUID()}, ${person}, ${nome}, ${cenno}, ${dati}, ${why}, ${now + KEPT})`
	const trim = person => q`DELETE FROM riserva WHERE utente = ${person} AND id NOT IN (SELECT id FROM riserva WHERE utente = ${person} ORDER BY fino DESC, id LIMIT ${SHELF})`
	const attach = (person, who, now) => [
		q`INSERT INTO accessi (tid, oid, utente, email, provider, creato) VALUES (${who.tid}, ${who.oid}, ${person}, ${who.email}, ${who.provider}, ${now})`,
		...(who.email && who.owned ? [q`INSERT INTO indirizzi (email, utente) SELECT ${who.email}, ${person}
			WHERE NOT EXISTS (SELECT 1 FROM indirizzi WHERE email = ${who.email} AND utente = ${person})`] : [])]
	const register = (person, proven, added, now) => q`INSERT INTO unioni (utente, quando, provato, aggiunto) VALUES (${person}, ${now}, ${proven ?? null}, ${added})`
	const access = who => q`SELECT utente, email, provider, bloccato FROM accessi JOIN utenti ON id = utente WHERE tid = ${who.tid} AND oid = ${who.oid}`
	const owner = who => q`SELECT utente FROM indirizzi WHERE email = ${who.email}`
	const first = person => q`SELECT oid FROM accessi WHERE utente = ${person} ORDER BY creato, oid LIMIT 1`
	const waiting = (person, key, now) => q`SELECT altro, oid FROM attese WHERE chiave = ${key} AND utente = ${person} AND scade > ${now}`
	const seats = person => q`SELECT nome, cenno, aggiornato FROM personaggi WHERE utente = ${person} ORDER BY aggiornato DESC`

	// The other person becomes part of this one. "keep" says whose characters
	// stay; the others go on the shelf.
	async function absorb(person, other, keep, now) {
		const away = keep === 'other' ? person : other
		const [leaving] = await read(q`SELECT nome, cenno, dati FROM personaggi WHERE utente = ${away}`)
		return [
			...leaving.map(one => shelve(person, one, 'unione', now)),
			q`DELETE FROM personaggi WHERE utente = ${away}`,
			...['personaggi', 'accessi', 'indirizzi', 'riserva', 'unioni'].map(table => db.prepare(`UPDATE ${table} SET utente = ? WHERE utente = ?`).bind(person, other)),
			q`DELETE FROM utenti WHERE id = ${other}`,
			trim(person)
		]
	}

	return {
		well: async () => (await read(q`SELECT COUNT(*) AS n FROM nonce`))[0][0].n >= 0,

		// Here pass all who enter, so here goes away what has ended.
		issue: (nonce, purpose, now, until) => db.batch([
			q`DELETE FROM nonce WHERE scade <= ${now}`,
			q`DELETE FROM attese WHERE scade <= ${now}`,
			q`DELETE FROM sessioni WHERE scade <= ${now}`,
			q`DELETE FROM riserva WHERE fino <= ${now}`,
			q`INSERT INTO nonce (nonce, scopo, scade) VALUES (${nonce}, ${purpose}, ${until})`]),
		// The reason of the trip, the first time only.
		spend: async (nonce, now) => (await q`DELETE FROM nonce WHERE nonce = ${nonce} AND scade > ${now} RETURNING scopo`.first())?.scopo,

		// "who" is what a checked token says. An address that is not "owned" is
		// only what a company says: it keeps nobody else from using it.
		enter: (who, entry) => change([], async write => {
			const [[known], [taken]] = await read(access(who), owner(who))
			if (known?.bloccato) return { result: 'blocked' }
			let person = known?.utente
			if (person) {
				if (known.email !== who.email || known.provider !== who.provider) {
					write(q`UPDATE accessi SET email = ${who.email}, provider = ${who.provider} WHERE tid = ${who.tid} AND oid = ${who.oid}`)
					// It follows only if nobody has the new address.
					if (who.email && who.owned && !taken) write(q`INSERT INTO indirizzi (email, utente) VALUES (${who.email}, ${person})`)
					write(q`DELETE FROM indirizzi WHERE utente = ${person} AND email NOT IN (SELECT email FROM accessi WHERE utente = ${person} AND email IS NOT NULL)`)
				}
			} else {
				if (taken) return { result: 'taken' }
				person = crypto.randomUUID()
				write(q`INSERT INTO utenti (id, creato) VALUES (${person}, ${entry.now})`, ...attach(person, who, entry.now))
			}
			write(...session(person, entry))
			return { result: 'in', player: person }
		}),

		async known(token, now) {
			const s = await q`SELECT utente, creata, scade, provata, app, gioca, bloccato FROM sessioni JOIN utenti ON id = utente WHERE chiave = ${token} AND scade > ${now}`.first()
			return s && { player: s.utente, until: s.scade, last: s.creata + LONGEST, proven: s.provata, app: s.app, plays: s.gioca === 1, moved: s.gioca === 2, blocked: s.bloccato !== 0 }
		},
		// Who begins to play here stops everywhere else. False if somebody else
		// began in the same moment.
		play: async (person, token) => (await q`UPDATE sessioni SET gioca = CASE WHEN chiave = ${token} THEN 1 ELSE 2 END
			WHERE utente = ${person} AND (chiave = ${token} OR gioca = 1) AND (SELECT gioca FROM sessioni WHERE chiave = ${token}) <> 2
			RETURNING chiave`.all()).results.some(r => r.chiave === token),
		stay: (token, until) => q`UPDATE sessioni SET scade = ${until} WHERE chiave = ${token}`.run(),
		leave: token => q`DELETE FROM sessioni WHERE chiave = ${token}`.run(),
		erase: person => q`DELETE FROM utenti WHERE id = ${person}`.run(),

		// An app asks, its person looks and says yes or no. The session is born
		// with the yes and proves nothing: an app neither joins nor deletes.
		ask: (code, key, app, now, until) => db.batch([
			q`DELETE FROM richieste WHERE scade <= ${now}`,
			q`INSERT INTO richieste (codice, chiave, app, scade) VALUES (${code}, ${key}, ${app}, ${until})`]),
		asking: async (code, now) => (await q`SELECT app FROM richieste WHERE codice = ${code} AND scade > ${now}`.first())?.app,
		waits: async (key, now) => (await q`SELECT 1 AS yes FROM richieste WHERE chiave = ${key} AND scade > ${now}`.first()) !== null,
		// The app plays from now on. The browser that said yes stays inside.
		async allow(person, code, token, now) {
			const [, born] = await read(
				q`UPDATE sessioni SET gioca = CASE WHEN chiave = ${token} THEN 0 ELSE 2 END WHERE utente = ${person} AND gioca = 1
					AND EXISTS (SELECT 1 FROM richieste WHERE codice = ${code} AND scade > ${now})`,
				q`INSERT INTO sessioni (chiave, utente, creata, scade, provata, app, gioca)
					SELECT chiave, ${person}, ${now}, ${now + SESSION}, 0, app, 1 FROM richieste WHERE codice = ${code} AND scade > ${now} RETURNING app`,
				q`DELETE FROM richieste WHERE codice = ${code}`, crowd(person))
			return born[0]?.app
		},
		deny: code => q`DELETE FROM richieste WHERE codice = ${code}`.run(),
		// The page names a session by the first letters of its digest.
		close: (person, id) => q`DELETE FROM sessioni WHERE utente = ${person} AND app IS NOT NULL AND substr(chiave, 1, 16) = ${id}`.run(),

		// True if the token is of the person who is inside.
		prove: async (person, token, who, now) => (await q`UPDATE sessioni SET provata = ${now} WHERE chiave = ${token} AND utente = ${person}
			AND EXISTS (SELECT 1 FROM accessi WHERE tid = ${who.tid} AND oid = ${who.oid} AND utente = ${person}) RETURNING 1 AS yes`.first()) !== null,

		async link(person, who, { next, now }) {
			const [[there]] = await read(access(who)), other = there?.utente
			if (other === person) return 'already'
			if (there?.bloccato) return 'elsewhere'
			return change(other ? [person, other] : [person], async write => {
				const [[still], [taken], [mine], here, away] = await read(access(who), owner(who), first(person), seats(person), seats(other ?? ''))
				// It moved between the first look and this one.
				if (still?.utente !== other) return still?.utente === person ? 'already' : 'elsewhere'
				if (!other) {
					if (taken && taken.utente !== person) return 'elsewhere'
					write(...attach(person, who, now), register(person, mine?.oid, who.oid, now))
					return 'linked'
				}
				if (here.length && away.length) {
					write(q`INSERT INTO attese (chiave, utente, altro, oid, scade) VALUES (${next}, ${person}, ${other}, ${who.oid}, ${now + WAIT})`)
					return 'choose'
				}
				write(...await absorb(person, other, here.length ? 'mine' : 'other', now), register(person, mine?.oid, who.oid, now))
				return 'linked'
			})
		},
		// The two sides of a choice that waits.
		async sides(person, key, now) {
			const [[wait]] = await read(waiting(person, key, now))
			if (!wait) return null
			const [mine, other] = await read(seats(person), seats(wait.altro))
			return { mine, other }
		},
		async choose(person, key, keep, now) {
			const [[wait]] = await read(waiting(person, key, now))
			return Boolean(wait) && await change([person, wait.altro], async write => {
				const [[still], [mine]] = await read(waiting(person, key, now), first(person))
				if (!still) return false
				write(...await absorb(person, wait.altro, keep, now), register(person, mine?.oid, wait.oid, now), q`DELETE FROM attese WHERE chiave = ${key}`)
				return true
			}) === true
		},

		async about(person, now) {
			const [ways, [{ n }], shelf, apps] = await read(
				q`SELECT provider, email, creato FROM accessi WHERE utente = ${person} ORDER BY creato, oid`,
				q`SELECT COUNT(*) AS n FROM personaggi WHERE utente = ${person}`,
				q`SELECT id, nome, cenno, motivo, fino FROM riserva WHERE utente = ${person} AND fino > ${now} ORDER BY fino DESC, nome`,
				q`SELECT substr(chiave, 1, 16) AS id, app, creata FROM sessioni WHERE utente = ${person} AND app IS NOT NULL AND gioca <> 2 AND scade > ${now} ORDER BY creata DESC, chiave`)
			return { ways, count: n, shelf, apps }
		},
		// How a person is told which account this is: the address of the oldest
		// way in that has one, the same the page shows to who lets an app in.
		email: async person => (await q`SELECT email FROM accessi WHERE utente = ${person} AND email IS NOT NULL ORDER BY creato, oid`.first())?.email ?? null,
		restore: (person, id, now) => change([person], async write => {
			const [[one], [{ n }]] = await read(
				q`SELECT nome, cenno, dati FROM riserva WHERE id = ${id} AND utente = ${person} AND fino > ${now}`,
				q`SELECT COUNT(*) AS n FROM personaggi WHERE utente = ${person}`)
			if (!one) return 'missing'
			if (n >= SEATS) return 'full'
			write(q`INSERT INTO personaggi (utente, id, versione, nome, cenno, dati, aggiornato) VALUES (${person}, ${crypto.randomUUID().replaceAll('-', '')}, 1, ${one.nome}, ${one.cenno}, ${one.dati}, ${now})`,
				q`DELETE FROM riserva WHERE id = ${id}`)
			return 'back'
		}),

		// A device says what it changed ("push"), deleted ("drop"), left aside
		// in a choice ("aside") and holds unchanged ("hold"), and learns what
		// is new. A version changed on two devices is never overwritten: it
		// comes back as a conflict, and a person chooses.
		sync: (person, { push, drop, aside, hold: held }, now) => change([person], async write => {
			const [there_] = await read(q`SELECT id, versione, nome, cenno, dati, aggiornato FROM personaggi WHERE utente = ${person}`)
			const rows = new Map(there_.map(r => [r.id, r]))
			const kept = {}, conflicts = [], shelved = [], shelf = aside.map(one => shelve(person, one, 'versione', now))
			const has = new Map(held.map(h => [h.id, h.version]))
			for (const { id, base } of drop) {
				// Played elsewhere since: it stays, and comes back here.
				if (rows.get(id)?.versione !== base) continue
				write(q`DELETE FROM personaggi WHERE utente = ${person} AND id = ${id}`)
				rows.delete(id)
			}
			for (const { id, base, chosen, ...one } of push) {
				const there = rows.get(id)
				if (!there) {
					if (rows.size >= SEATS) {
						shelf.push(shelve(person, one, 'posti', now))
						shelved.push(id)
						continue
					}
					write(q`INSERT INTO personaggi (utente, id, versione, nome, cenno, dati, aggiornato) VALUES (${person}, ${id}, 1, ${one.nome}, ${one.cenno}, ${one.dati}, ${now})`)
					rows.set(id, { ...one, versione: 1 })
				// The answer to an earlier try may have been lost.
				} else if (there.dati !== one.dati) {
					if (there.versione !== base) {
						conflicts.push({ id, version: there.versione, data: there.dati, note: there.cenno, when: there.aggiornato })
						continue
					}
					if (chosen) shelf.push(shelve(person, there, 'versione', now))
					write(q`UPDATE personaggi SET versione = ${there.versione + 1}, nome = ${one.nome}, cenno = ${one.cenno}, dati = ${one.dati}, aggiornato = ${now} WHERE utente = ${person} AND id = ${id}`)
					there.versione++
				}
				kept[id] = rows.get(id).versione
				has.set(id, kept[id])
			}
			if (shelf.length) write(...shelf, trim(person))
			const open = new Set(conflicts.map(c => c.id))
			return {
				kept, conflicts, shelved,
				fresh: [...rows.values()].filter(r => r.id && !open.has(r.id) && has.get(r.id) !== r.versione).map(r => ({ id: r.id, version: r.versione, data: r.dati })),
				gone: held.map(h => h.id).filter(id => !rows.has(id))
			}
		})
	}
}
