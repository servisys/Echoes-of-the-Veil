-- What the accounts remember, for SQLite. It runs at every start and creates
-- only what is missing. README.md explains each table.
-- Times are milliseconds since 1970. Text is compared exactly.
CREATE TABLE IF NOT EXISTS giocatori (
	id TEXT NOT NULL PRIMARY KEY,
	creato INTEGER NOT NULL
) STRICT;
-- One row for each way in. The key makes two entrances at once one player.
CREATE TABLE IF NOT EXISTS accessi (
	tid TEXT NOT NULL,
	oid TEXT NOT NULL,
	giocatore TEXT NOT NULL REFERENCES giocatori ON DELETE CASCADE,
	email TEXT,
	provider TEXT,
	creato INTEGER NOT NULL,
	PRIMARY KEY (tid, oid)
) STRICT;
-- An address belongs to one player only, whatever happens at the same moment.
CREATE TABLE IF NOT EXISTS indirizzi (
	email TEXT NOT NULL PRIMARY KEY,
	giocatore TEXT NOT NULL REFERENCES giocatori ON DELETE CASCADE
) STRICT;
-- Only the digest of what the cookie holds.
CREATE TABLE IF NOT EXISTS sessioni (
	chiave TEXT NOT NULL PRIMARY KEY,
	giocatore TEXT NOT NULL REFERENCES giocatori ON DELETE CASCADE,
	scade INTEGER NOT NULL,
	provata INTEGER NOT NULL
) STRICT;
-- A token serves once: its nonce cannot be written here twice.
CREATE TABLE IF NOT EXISTS usati (
	nonce TEXT NOT NULL PRIMARY KEY,
	scade INTEGER NOT NULL
) STRICT;
-- What waits a few minutes for an answer: "email", a new way in whose address
-- belongs to a player; "unione", two players who both have characters.
CREATE TABLE IF NOT EXISTS attese (
	chiave TEXT NOT NULL PRIMARY KEY,
	tipo TEXT NOT NULL,
	giocatore TEXT NOT NULL REFERENCES giocatori ON DELETE CASCADE,
	altro TEXT,
	tid TEXT NOT NULL,
	oid TEXT NOT NULL,
	email TEXT,
	provider TEXT,
	scade INTEGER NOT NULL
) STRICT;
CREATE TABLE IF NOT EXISTS personaggi (
	giocatore TEXT NOT NULL REFERENCES giocatori ON DELETE CASCADE,
	id TEXT NOT NULL,
	versione INTEGER NOT NULL,
	nome TEXT NOT NULL,
	cenno TEXT NOT NULL,
	dati TEXT NOT NULL,
	aggiornato INTEGER NOT NULL,
	PRIMARY KEY (giocatore, id)
) STRICT;
-- Characters and versions that were not chosen: thirty days to take them back.
CREATE TABLE IF NOT EXISTS riserva (
	id TEXT NOT NULL PRIMARY KEY,
	giocatore TEXT NOT NULL REFERENCES giocatori ON DELETE CASCADE,
	nome TEXT NOT NULL,
	cenno TEXT NOT NULL,
	dati TEXT NOT NULL,
	motivo TEXT NOT NULL,
	fino INTEGER NOT NULL
) STRICT;
-- The register of the ways in that were joined. Never tokens, never addresses.
CREATE TABLE IF NOT EXISTS unioni (
	n INTEGER PRIMARY KEY,
	giocatore TEXT NOT NULL REFERENCES giocatori ON DELETE CASCADE,
	quando INTEGER NOT NULL,
	tipo TEXT NOT NULL,
	provato TEXT,
	aggiunto TEXT NOT NULL
) STRICT;

-- Whoever goes away takes along all that is theirs.
CREATE INDEX IF NOT EXISTS accessi_giocatore ON accessi (giocatore);
CREATE INDEX IF NOT EXISTS indirizzi_giocatore ON indirizzi (giocatore);
CREATE INDEX IF NOT EXISTS sessioni_giocatore ON sessioni (giocatore);
CREATE INDEX IF NOT EXISTS attese_giocatore ON attese (giocatore);
CREATE INDEX IF NOT EXISTS riserva_giocatore ON riserva (giocatore);
CREATE INDEX IF NOT EXISTS unioni_giocatore ON unioni (giocatore);
