// What the accounts remember, in one SQLite file that only this process
// writes. schema.sql explains the tables. Every act is one transaction that
// runs from start to end without a pause, so two that arrive at the same moment
// follow each other; the keys of the tables hold in any case.
import { randomUUID } from 'node:crypto'
import { readFileSync } from 'node:fs'
import { DatabaseSync } from 'node:sqlite'

const DAY = 86400e3
export const SEATS = 10
const KEPT = 30 * DAY, SHELF = 40
const SESSIONS = 20
const WAIT = 10 * 60e3

export function database(file) {
	const db = new DatabaseSync(file, { enableForeignKeyConstraints: true, timeout: 5000 })
	// FULL: what has been answered survives a machine that loses its power.
	db.exec('PRAGMA journal_mode = WAL; PRAGMA synchronous = FULL; PRAGMA secure_delete = ON')
	db.exec(readFileSync(new URL('schema.sql', import.meta.url), 'utf8'))
	const known = new Map()
	const q = (parts, ...values) => {
		const text = parts.join('?')
		if (!known.has(text)) known.set(text, db.prepare(text))
		return known.get(text).all(...values)
	}
	return {
		q,
		act(work) {
			db.exec('BEGIN IMMEDIATE')
			try {
				const result = work(q)
				db.exec('COMMIT')
				return result
			} catch (e) {
				db.exec('ROLLBACK')
				throw e
			}
		},
		// A whole copy while others play.
		copy(to) { db.prepare('VACUUM INTO ?').run(to) },
		close() { db.close() }
	}
}

export function store(db) {
	const exists = (q, player) => q`SELECT 1 AS yes FROM giocatori WHERE id = ${player}`.length > 0
	const seated = (q, player) => (q`SELECT COUNT(*) AS n FROM personaggi WHERE giocatore = ${player}`)[0].n
	const session = (q, player, { token, now, until }) => {
		q`INSERT INTO sessioni (chiave, giocatore, scade, provata) VALUES (${token}, ${player}, ${until}, ${now})`
		q`DELETE FROM sessioni WHERE giocatore = ${player} AND (scade <= ${now} OR chiave NOT IN
			(SELECT chiave FROM sessioni WHERE giocatore = ${player} ORDER BY provata DESC, chiave LIMIT ${SESSIONS}))`
	}
	const shelve = (q, player, { nome, cenno, dati }, why, now) => {
		q`INSERT INTO riserva (id, giocatore, nome, cenno, dati, motivo, fino) VALUES (${randomUUID()}, ${player}, ${nome}, ${cenno}, ${dati}, ${why}, ${now + KEPT})`
		q`DELETE FROM riserva WHERE giocatore = ${player} AND id NOT IN (SELECT id FROM riserva WHERE giocatore = ${player} ORDER BY fino DESC, id LIMIT ${SHELF})`
	}
	const attach = (q, player, who, now) => {
		q`INSERT INTO accessi (tid, oid, giocatore, email, provider, creato) VALUES (${who.tid}, ${who.oid}, ${player}, ${who.email}, ${who.provider}, ${now})`
		if (who.email) q`INSERT INTO indirizzi (email, giocatore) SELECT ${who.email}, ${player}
			WHERE NOT EXISTS (SELECT 1 FROM indirizzi WHERE email = ${who.email} AND giocatore = ${player})`
	}
	const register = (q, player, kind, proven, added, now) =>
		q`INSERT INTO unioni (giocatore, quando, tipo, provato, aggiunto) VALUES (${player}, ${now}, ${kind}, ${proven}, ${added})`
	const access = (q, who) => (q`SELECT giocatore FROM accessi WHERE tid = ${who.tid} AND oid = ${who.oid}`)[0]?.giocatore
	const owner = (q, email) => email && (q`SELECT giocatore FROM indirizzi WHERE email = ${email}`)[0]?.giocatore
	const waiting = (q, key, kind, now) => key && (q`SELECT * FROM attese WHERE chiave = ${key} AND tipo = ${kind} AND scade > ${now}`)[0]
	const pend = (q, key, kind, player, other, who, now) => q`INSERT INTO attese (chiave, tipo, giocatore, altro, tid, oid, email, provider, scade)
		VALUES (${key}, ${kind}, ${player}, ${other}, ${who.tid}, ${who.oid}, ${who.email}, ${who.provider}, ${now + WAIT})`
	// The other player becomes part of this one. "keep" says whose characters
	// stay; the others go on the shelf.
	function absorb(q, player, other, keep, now) {
		const [away] = keep === 'other' ? [player] : [other]
		for (const one of q`SELECT nome, cenno, dati FROM personaggi WHERE giocatore = ${away}`) shelve(q, player, one, 'unione', now)
		q`DELETE FROM personaggi WHERE giocatore = ${away}`
		q`UPDATE personaggi SET giocatore = ${player} WHERE giocatore = ${other}`
		q`UPDATE accessi SET giocatore = ${player} WHERE giocatore = ${other}`
		q`UPDATE indirizzi SET giocatore = ${player} WHERE giocatore = ${other}`
		q`UPDATE riserva SET giocatore = ${player} WHERE giocatore = ${other}`
		q`UPDATE unioni SET giocatore = ${player} WHERE giocatore = ${other}`
		q`DELETE FROM giocatori WHERE id = ${other}`
	}

	return {
		// For the check of the machine: the file is there and can be read.
		well: () => db.q`SELECT COUNT(*) AS n FROM giocatori`[0].n >= 0,

		// False when this nonce has already opened something.
		spend: (nonce, now, until) => db.act(q => {
			// Here pass all who enter, so here goes away what has ended.
			q`DELETE FROM usati WHERE scade <= ${now}`
			q`DELETE FROM attese WHERE scade <= ${now}`
			q`DELETE FROM sessioni WHERE scade <= ${now}`
			q`DELETE FROM riserva WHERE fino <= ${now}`
			return q`INSERT INTO usati (nonce, scade) VALUES (${nonce}, ${until}) ON CONFLICT DO NOTHING RETURNING nonce`.length === 1
		}),

		// "who" is what a checked token says. "pending" is the key of a way in
		// that waited for this proof, "next" the key for one that must wait now.
		enter: (who, { pending, next, ...entry }) => db.act(q => {
			const { now } = entry
			const wanted = waiting(q, pending, 'email', now)
			let player = access(q, who), joined = false
			if (wanted && player !== wanted.giocatore) return { result: 'another' }
			if (wanted) {
				if (!access(q, wanted)) {
					attach(q, player, wanted, now)
					register(q, player, 'email', who.oid, wanted.oid, now)
					joined = true
				}
				q`DELETE FROM attese WHERE chiave = ${pending}`
			} else if (player) {
				// The address may have changed. It follows only if nobody has it.
				q`UPDATE accessi SET email = ${who.email}, provider = ${who.provider} WHERE tid = ${who.tid} AND oid = ${who.oid}`
				if (who.email && !owner(q, who.email)) q`INSERT INTO indirizzi (email, giocatore) VALUES (${who.email}, ${player})`
				q`DELETE FROM indirizzi WHERE giocatore = ${player} AND email NOT IN (SELECT email FROM accessi WHERE giocatore = ${player} AND email IS NOT NULL)`
			} else {
				const known = owner(q, who.email)
				if (known) {
					pend(q, next, 'email', known, null, who, now)
					return { result: 'confirm' }
				}
				player = randomUUID()
				q`INSERT INTO giocatori (id, creato) VALUES (${player}, ${now})`
				attach(q, player, who, now)
			}
			session(q, player, entry)
			return { result: joined ? 'joined' : 'in', player }
		}),

		known(token, now) {
			const [s] = db.q`SELECT giocatore, scade, provata FROM sessioni WHERE chiave = ${token} AND scade > ${now}`
			return s && { player: s.giocatore, until: +s.scade, proven: +s.provata }
		},
		stay: (token, until) => db.q`UPDATE sessioni SET scade = ${until} WHERE chiave = ${token}`,
		leave: token => db.q`DELETE FROM sessioni WHERE chiave = ${token}`,
		erase: player => db.q`DELETE FROM giocatori WHERE id = ${player}`,

		// True if the token is of the player who is inside.
		prove: (player, token, who, now) => db.act(q => {
			if (access(q, who) !== player) return false
			q`UPDATE sessioni SET provata = ${now} WHERE chiave = ${token}`
			return true
		}),

		link: (player, who, { next, now }) => db.act(q => {
			const other = access(q, who)
			if (other === player) return 'already'
			if (!exists(q, player)) throw Error('A player went away meanwhile')
			const [mine] = q`SELECT oid FROM accessi WHERE giocatore = ${player} ORDER BY creato, oid LIMIT 1`
			if (!other) {
				const known = owner(q, who.email)
				if (known && known !== player) return 'elsewhere'
				attach(q, player, who, now)
				register(q, player, 'collega', mine?.oid ?? null, who.oid, now)
				return 'linked'
			}
			const here = seated(q, player), there = seated(q, other)
			if (here && there) {
				pend(q, next, 'unione', player, other, who, now)
				return 'choose'
			}
			absorb(q, player, other, here ? 'mine' : 'other', now)
			register(q, player, 'collega', mine?.oid ?? null, who.oid, now)
			return 'linked'
		}),

		// The two sides of a choice that waits.
		sides(player, key, now) {
			const w = waiting(db.q, key, 'unione', now)
			if (!w || w.giocatore !== player) return null
			const list = id => db.q`SELECT nome, cenno, aggiornato FROM personaggi WHERE giocatore = ${id} ORDER BY aggiornato DESC`
			return { mine: list(player), other: list(w.altro) }
		},
		choose: (player, key, keep, now) => db.act(q => {
			const w = waiting(q, key, 'unione', now)
			if (!w || w.giocatore !== player || !exists(q, w.altro)) return false
			const [mine] = q`SELECT oid FROM accessi WHERE giocatore = ${player} ORDER BY creato, oid LIMIT 1`
			absorb(q, player, w.altro, keep, now)
			register(q, player, 'collega', mine?.oid ?? null, w.oid, now)
			q`DELETE FROM attese WHERE chiave = ${key}`
			return true
		}),

		about(player, now) {
			return {
				ways: db.q`SELECT provider, email, creato FROM accessi WHERE giocatore = ${player} ORDER BY creato, oid`,
				count: seated(db.q, player),
				shelf: db.q`SELECT id, nome, cenno, motivo, fino FROM riserva WHERE giocatore = ${player} AND fino > ${now} ORDER BY fino DESC, nome`
			}
		},
		restore: (player, id, now) => db.act(q => {
			if (!exists(q, player)) return 'missing'
			const [one] = q`SELECT nome, cenno, dati FROM riserva WHERE id = ${id} AND giocatore = ${player} AND fino > ${now}`
			if (!one) return 'missing'
			if (seated(q, player) >= SEATS) return 'full'
			q`INSERT INTO personaggi (giocatore, id, versione, nome, cenno, dati, aggiornato) VALUES (${player}, ${randomUUID().replaceAll('-', '')}, 1, ${one.nome}, ${one.cenno}, ${one.dati}, ${now})`
			q`DELETE FROM riserva WHERE id = ${id}`
			return 'back'
		}),

		// A device says what it changed ("push"), deleted ("drop"), left aside
		// in a choice ("aside") and holds unchanged ("hold"), and learns what
		// is new. A version changed on two devices is never overwritten: it
		// comes back as a conflict, and a person chooses.
		sync: (player, { push, drop, aside, hold: held }, now) => db.act(q => {
			if (!exists(q, player)) return null
			const rows = new Map((q`SELECT id, versione, nome, cenno, dati, aggiornato FROM personaggi WHERE giocatore = ${player}`).map(r => [r.id, r]))
			const kept = {}, conflicts = [], shelved = []
			const has = new Map(held.map(h => [h.id, h.version]))
			for (const one of aside) shelve(q, player, one, 'versione', now)
			for (const { id, base } of drop) {
				// Played elsewhere since: it stays, and comes back here.
				if (rows.get(id)?.versione !== base) continue
				q`DELETE FROM personaggi WHERE giocatore = ${player} AND id = ${id}`
				rows.delete(id)
			}
			for (const { id, base, chosen, ...one } of push) {
				const there = rows.get(id)
				if (!there) {
					if (rows.size >= SEATS) {
						shelve(q, player, one, 'posti', now)
						shelved.push(id)
						continue
					}
					q`INSERT INTO personaggi (giocatore, id, versione, nome, cenno, dati, aggiornato) VALUES (${player}, ${id}, 1, ${one.nome}, ${one.cenno}, ${one.dati}, ${now})`
					rows.set(id, { ...one, versione: 1 })
				// The answer to an earlier try may have been lost.
				} else if (there.dati !== one.dati) {
					if (there.versione !== base) {
						conflicts.push({ id, version: there.versione, data: there.dati, note: there.cenno, when: +there.aggiornato })
						continue
					}
					if (chosen) shelve(q, player, there, 'versione', now)
					q`UPDATE personaggi SET versione = ${there.versione + 1}, nome = ${one.nome}, cenno = ${one.cenno}, dati = ${one.dati}, aggiornato = ${now} WHERE giocatore = ${player} AND id = ${id}`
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
