// What the accounts remember, on Azure SQL or SQL Server. schema.sql explains
// the tables. Every act is one transaction, and the keys of the tables decide
// between two that happen at the same moment: who loses starts again and finds
// what the other wrote.
import { randomUUID } from 'node:crypto'
import mssql from 'mssql'

const DAY = 86400e3
export const SEATS = 10
const KEPT = 30 * DAY, SHELF = 40
const SESSIONS = 20
const WAIT = 10 * 60e3
// Somebody else wrote the same key, or the database chose us to break a tie.
const AGAIN = [2627, 2601, 1205]
// A database that slept refuses the first who knocks, and says so.
const ASLEEP = [40613, 40197, 40501, 49918, 49919, 49920]
const wait = ms => new Promise(done => setTimeout(done, ms))

export function database(settings, patience = 40e3) {
	let pool
	const open = async () => {
		const end = Date.now() + patience
		for (;;) {
			const one = new mssql.ConnectionPool(settings)
			try {
				await one.connect()
				one.on('error', () => { pool = undefined })
				return one
			} catch (e) {
				const slept = ASLEEP.includes(e.number ?? e.originalError?.number) || e.code === 'ETIMEOUT'
				if (!slept || Date.now() > end) throw e
				await wait(1500)
			}
		}
	}
	const ready = () => pool ??= open().catch(e => { pool = undefined; throw e })
	const ask = on => async (parts, ...values) => (await new mssql.Request(on).query(parts, ...values)).recordset
	return {
		ready,
		// A script as it is written, for schema.sql.
		async run(text) { await new mssql.Request(await ready()).batch(text) },
		async q(...all) { return ask(await ready())(...all) },
		async act(work) {
			for (let turn = 1; ; turn++) {
				const t = new mssql.Transaction(await ready())
				await t.begin()
				try {
					const result = await work(ask(t))
					await t.commit()
					return result
				} catch (e) {
					await t.rollback().catch(() => {})
					if (!AGAIN.includes(e.number) || turn > 5) throw e
				}
			}
		},
		async close() { const one = await pool; pool = undefined; await one?.close() }
	}
}

export function store(db) {
	// Whoever changes a player holds the row until the end.
	const hold = async (q, ...players) => {
		const found = []
		for (const id of players.sort()) found.push(...await q`SELECT id FROM giocatori WITH (UPDLOCK, HOLDLOCK) WHERE id = ${id}`)
		return found.length === players.length
	}
	const seated = async (q, player) => (await q`SELECT COUNT(*) AS n FROM personaggi WHERE giocatore = ${player}`)[0].n
	const session = async (q, player, { token, now, until }) => {
		await q`INSERT INTO sessioni (chiave, giocatore, scade, provata) VALUES (${token}, ${player}, ${until}, ${now})`
		await q`DELETE FROM sessioni WHERE giocatore = ${player} AND (scade <= ${now} OR chiave NOT IN
			(SELECT TOP (${SESSIONS}) chiave FROM sessioni WHERE giocatore = ${player} ORDER BY provata DESC, chiave))`
	}
	const shelve = async (q, player, { nome, cenno, dati }, why, now) => {
		await q`INSERT INTO riserva (id, giocatore, nome, cenno, dati, motivo, fino) VALUES (${randomUUID()}, ${player}, ${nome}, ${cenno}, ${dati}, ${why}, ${now + KEPT})`
		await q`DELETE FROM riserva WHERE giocatore = ${player} AND id NOT IN (SELECT TOP (${SHELF}) id FROM riserva WHERE giocatore = ${player} ORDER BY fino DESC, id)`
	}
	const attach = async (q, player, who, now) => {
		await q`INSERT INTO accessi (tid, oid, giocatore, email, provider, creato) VALUES (${who.tid}, ${who.oid}, ${player}, ${who.email}, ${who.provider}, ${now})`
		if (who.email) await q`INSERT INTO indirizzi (email, giocatore) SELECT ${who.email}, ${player}
			WHERE NOT EXISTS (SELECT 1 FROM indirizzi WHERE email = ${who.email} AND giocatore = ${player})`
	}
	const register = (q, player, kind, proven, added, now) =>
		q`INSERT INTO unioni (giocatore, quando, tipo, provato, aggiunto) VALUES (${player}, ${now}, ${kind}, ${proven}, ${added})`
	const access = async (q, who) => (await q`SELECT giocatore FROM accessi WHERE tid = ${who.tid} AND oid = ${who.oid}`)[0]?.giocatore
	const owner = async (q, email) => email && (await q`SELECT giocatore FROM indirizzi WHERE email = ${email}`)[0]?.giocatore
	const waiting = async (q, key, kind, now) => key && (await q`SELECT * FROM attese WHERE chiave = ${key} AND tipo = ${kind} AND scade > ${now}`)[0]
	const pend = (q, key, kind, player, other, who, now) => q`INSERT INTO attese (chiave, tipo, giocatore, altro, tid, oid, email, provider, scade)
		VALUES (${key}, ${kind}, ${player}, ${other}, ${who.tid}, ${who.oid}, ${who.email}, ${who.provider}, ${now + WAIT})`
	// The other player becomes part of this one. "keep" says whose characters
	// stay; the others go on the shelf.
	async function absorb(q, player, other, keep, now) {
		const [away] = keep === 'other' ? [player] : [other]
		for (const one of await q`SELECT nome, cenno, dati FROM personaggi WHERE giocatore = ${away}`) await shelve(q, player, one, 'unione', now)
		await q`DELETE FROM personaggi WHERE giocatore = ${away}`
		await q`UPDATE personaggi SET giocatore = ${player} WHERE giocatore = ${other}`
		await q`UPDATE accessi SET giocatore = ${player} WHERE giocatore = ${other}`
		await q`UPDATE indirizzi SET giocatore = ${player} WHERE giocatore = ${other}`
		await q`UPDATE riserva SET giocatore = ${player} WHERE giocatore = ${other}`
		await q`UPDATE unioni SET giocatore = ${player} WHERE giocatore = ${other}`
		await q`DELETE FROM giocatori WHERE id = ${other}`
	}

	return {
		wake: () => db.ready(),

		// False when this nonce has already opened something.
		async spend(nonce, now, until) {
			try { await db.q`INSERT INTO usati (nonce, scade) VALUES (${nonce}, ${until})` }
			catch (e) {
				if (AGAIN.includes(e.number)) return false
				throw e
			}
			// Here pass all who enter, so here goes away what has ended.
			await db.q`DELETE FROM usati WHERE scade <= ${now}`
			await db.q`DELETE FROM attese WHERE scade <= ${now}`
			await db.q`DELETE FROM sessioni WHERE scade <= ${now}`
			await db.q`DELETE FROM riserva WHERE fino <= ${now}`
			return true
		},

		// "who" is what a checked token says. "pending" is the key of a way in
		// that waited for this proof, "next" the key for one that must wait now.
		enter: (who, { pending, next, ...entry }) => db.act(async q => {
			const { now } = entry
			const wanted = await waiting(q, pending, 'email', now)
			let player = await access(q, who), joined = false
			if (wanted && player !== wanted.giocatore) return { result: 'another' }
			if (wanted) {
				if (!await hold(q, player)) return { result: 'another' }
				if (!await access(q, wanted)) {
					await attach(q, player, wanted, now)
					await register(q, player, 'email', who.oid, wanted.oid, now)
					joined = true
				}
				await q`DELETE FROM attese WHERE chiave = ${pending}`
			} else if (player) {
				// The address may have changed. It follows only if nobody has it.
				await q`UPDATE accessi SET email = ${who.email}, provider = ${who.provider} WHERE tid = ${who.tid} AND oid = ${who.oid}`
				if (who.email && !await owner(q, who.email)) await q`INSERT INTO indirizzi (email, giocatore) VALUES (${who.email}, ${player})`
				await q`DELETE FROM indirizzi WHERE giocatore = ${player} AND email NOT IN (SELECT email FROM accessi WHERE giocatore = ${player} AND email IS NOT NULL)`
			} else {
				const known = await owner(q, who.email)
				if (known) {
					await pend(q, next, 'email', known, null, who, now)
					return { result: 'confirm' }
				}
				player = randomUUID()
				await q`INSERT INTO giocatori (id, creato) VALUES (${player}, ${now})`
				await attach(q, player, who, now)
			}
			await session(q, player, entry)
			return { result: joined ? 'joined' : 'in', player }
		}),

		async known(token, now) {
			const [s] = await db.q`SELECT giocatore, scade, provata FROM sessioni WHERE chiave = ${token} AND scade > ${now}`
			return s && { player: s.giocatore, until: +s.scade, proven: +s.provata }
		},
		stay: (token, until) => db.q`UPDATE sessioni SET scade = ${until} WHERE chiave = ${token}`,
		leave: token => db.q`DELETE FROM sessioni WHERE chiave = ${token}`,
		erase: player => db.q`DELETE FROM giocatori WHERE id = ${player}`,

		// True if the token is of the player who is inside.
		prove: (player, token, who, now) => db.act(async q => {
			if (await access(q, who) !== player) return false
			await q`UPDATE sessioni SET provata = ${now} WHERE chiave = ${token}`
			return true
		}),

		link: (player, who, { next, now }) => db.act(async q => {
			const other = await access(q, who)
			if (other === player) return 'already'
			if (!await hold(q, ...(other ? [player, other] : [player]))) throw Error('A player went away meanwhile')
			const [mine] = await q`SELECT TOP 1 oid FROM accessi WHERE giocatore = ${player} ORDER BY creato, oid`
			if (!other) {
				const known = await owner(q, who.email)
				if (known && known !== player) return 'elsewhere'
				await attach(q, player, who, now)
				await register(q, player, 'collega', mine?.oid ?? null, who.oid, now)
				return 'linked'
			}
			const here = await seated(q, player), there = await seated(q, other)
			if (here && there) {
				await pend(q, next, 'unione', player, other, who, now)
				return 'choose'
			}
			await absorb(q, player, other, here ? 'mine' : 'other', now)
			await register(q, player, 'collega', mine?.oid ?? null, who.oid, now)
			return 'linked'
		}),

		// The two sides of a choice that waits.
		async sides(player, key, now) {
			const w = await waiting(db.q, key, 'unione', now)
			if (!w || w.giocatore !== player) return null
			const list = id => db.q`SELECT nome, cenno, aggiornato FROM personaggi WHERE giocatore = ${id} ORDER BY aggiornato DESC`
			return { mine: await list(player), other: await list(w.altro) }
		},
		choose: (player, key, keep, now) => db.act(async q => {
			const w = await waiting(q, key, 'unione', now)
			if (!w || w.giocatore !== player || !await hold(q, player, w.altro)) return false
			const [mine] = await q`SELECT TOP 1 oid FROM accessi WHERE giocatore = ${player} ORDER BY creato, oid`
			await absorb(q, player, w.altro, keep, now)
			await register(q, player, 'collega', mine?.oid ?? null, w.oid, now)
			await q`DELETE FROM attese WHERE chiave = ${key}`
			return true
		}),

		async about(player, now) {
			return {
				ways: await db.q`SELECT provider, email, creato FROM accessi WHERE giocatore = ${player} ORDER BY creato, oid`,
				count: await seated(db.q, player),
				shelf: await db.q`SELECT id, nome, cenno, motivo, fino FROM riserva WHERE giocatore = ${player} AND fino > ${now} ORDER BY fino DESC, nome`
			}
		},
		restore: (player, id, now) => db.act(async q => {
			if (!await hold(q, player)) return 'missing'
			const [one] = await q`SELECT nome, cenno, dati FROM riserva WHERE id = ${id} AND giocatore = ${player} AND fino > ${now}`
			if (!one) return 'missing'
			if (await seated(q, player) >= SEATS) return 'full'
			await q`INSERT INTO personaggi (giocatore, id, versione, nome, cenno, dati, aggiornato) VALUES (${player}, ${randomUUID().replaceAll('-', '')}, 1, ${one.nome}, ${one.cenno}, ${one.dati}, ${now})`
			await q`DELETE FROM riserva WHERE id = ${id}`
			return 'back'
		}),

		// A device says what it changed ("push"), deleted ("drop"), left aside
		// in a choice ("aside") and holds unchanged ("hold"), and learns what
		// is new. A version changed on two devices is never overwritten: it
		// comes back as a conflict, and a person chooses.
		sync: (player, { push, drop, aside, hold: held }, now) => db.act(async q => {
			if (!await hold(q, player)) return null
			const rows = new Map((await q`SELECT id, versione, nome, cenno, dati, aggiornato FROM personaggi WHERE giocatore = ${player}`).map(r => [r.id, r]))
			const kept = {}, conflicts = [], shelved = []
			const has = new Map(held.map(h => [h.id, h.version]))
			for (const one of aside) await shelve(q, player, one, 'versione', now)
			for (const { id, base } of drop) {
				// Played elsewhere since: it stays, and comes back here.
				if (rows.get(id)?.versione !== base) continue
				await q`DELETE FROM personaggi WHERE giocatore = ${player} AND id = ${id}`
				rows.delete(id)
			}
			for (const { id, base, chosen, ...one } of push) {
				const there = rows.get(id)
				if (!there) {
					if (rows.size >= SEATS) {
						await shelve(q, player, one, 'posti', now)
						shelved.push(id)
						continue
					}
					await q`INSERT INTO personaggi (giocatore, id, versione, nome, cenno, dati, aggiornato) VALUES (${player}, ${id}, 1, ${one.nome}, ${one.cenno}, ${one.dati}, ${now})`
					rows.set(id, { ...one, versione: 1 })
				// The answer to an earlier try may have been lost.
				} else if (there.dati !== one.dati) {
					if (there.versione !== base) {
						conflicts.push({ id, version: there.versione, data: there.dati, note: there.cenno, when: +there.aggiornato })
						continue
					}
					if (chosen) await shelve(q, player, there, 'versione', now)
					await q`UPDATE personaggi SET versione = ${there.versione + 1}, nome = ${one.nome}, cenno = ${one.cenno}, dati = ${one.dati}, aggiornato = ${now} WHERE giocatore = ${player} AND id = ${id}`
					there.versione++
				}
				kept[id] = rows.get(id).versione
				has.set(id, kept[id])
			}
			const open = new Set(conflicts.map(c => c.id))
			return {
				kept, conflicts, shelved,
				fresh: [...rows.values()].filter(r => r.id && !open.has(r.id) && has.get(r.id) !== r.versione).map(r => ({ id: r.id, version: r.versione, data: r.dati })),
				gone: held.map(h => h.id).filter(id => !rows.has(id))
			}
		})
	}
}
