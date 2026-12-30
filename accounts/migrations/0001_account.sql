-- What the accounts remember, for D1. README.md explains each table.
-- Times are milliseconds since 1970. Text is compared exactly.
-- "giro" grows at every change of what belongs to a person: who worked on an
-- older turn writes nothing, and starts again (store.mjs).
CREATE TABLE utenti (
	id TEXT NOT NULL PRIMARY KEY,
	bloccato INTEGER NOT NULL DEFAULT 0,
	giro INTEGER NOT NULL DEFAULT 0,
	creato INTEGER NOT NULL
) STRICT;
-- One row for each way in. The key makes two entrances at once one player.
CREATE TABLE accessi (
	tid TEXT NOT NULL,
	oid TEXT NOT NULL,
	utente TEXT NOT NULL REFERENCES utenti ON DELETE CASCADE,
	email TEXT,
	provider TEXT,
	creato INTEGER NOT NULL,
	PRIMARY KEY (tid, oid)
) STRICT;
-- An address belongs to one player only, whatever happens at the same moment.
CREATE TABLE indirizzi (
	email TEXT NOT NULL PRIMARY KEY,
	utente TEXT NOT NULL REFERENCES utenti ON DELETE CASCADE
) STRICT;
-- Only the digest of what the cookie holds.
CREATE TABLE sessioni (
	chiave TEXT NOT NULL PRIMARY KEY,
	utente TEXT NOT NULL REFERENCES utenti ON DELETE CASCADE,
	creata INTEGER NOT NULL,
	scade INTEGER NOT NULL,
	provata INTEGER NOT NULL
) STRICT;
-- One for each trip to Entra. It goes away when its token comes back, so that a
-- token serves once and only for the reason it was asked for.
CREATE TABLE nonce (
	nonce TEXT NOT NULL PRIMARY KEY,
	scopo TEXT NOT NULL,
	scade INTEGER NOT NULL
) STRICT;
-- Two accounts with characters, waiting ten minutes for a person to choose.
CREATE TABLE attese (
	chiave TEXT NOT NULL PRIMARY KEY,
	utente TEXT NOT NULL REFERENCES utenti ON DELETE CASCADE,
	altro TEXT NOT NULL REFERENCES utenti ON DELETE CASCADE,
	oid TEXT NOT NULL,
	scade INTEGER NOT NULL
) STRICT;
CREATE TABLE personaggi (
	utente TEXT NOT NULL REFERENCES utenti ON DELETE CASCADE,
	id TEXT NOT NULL,
	versione INTEGER NOT NULL,
	nome TEXT NOT NULL,
	cenno TEXT NOT NULL,
	dati TEXT NOT NULL,
	aggiornato INTEGER NOT NULL,
	PRIMARY KEY (utente, id)
) STRICT;
-- Characters and versions that were not chosen: thirty days to take them back.
CREATE TABLE riserva (
	id TEXT NOT NULL PRIMARY KEY,
	utente TEXT NOT NULL REFERENCES utenti ON DELETE CASCADE,
	nome TEXT NOT NULL,
	cenno TEXT NOT NULL,
	dati TEXT NOT NULL,
	motivo TEXT NOT NULL,
	fino INTEGER NOT NULL
) STRICT;
-- The register of the ways in that were joined. Never tokens, never addresses.
CREATE TABLE unioni (
	n INTEGER PRIMARY KEY,
	utente TEXT NOT NULL REFERENCES utenti ON DELETE CASCADE,
	quando INTEGER NOT NULL,
	provato TEXT,
	aggiunto TEXT NOT NULL
) STRICT;

-- Whoever goes away takes along all that is theirs.
CREATE INDEX accessi_utente ON accessi (utente);
CREATE INDEX indirizzi_utente ON indirizzi (utente);
CREATE INDEX sessioni_utente ON sessioni (utente);
CREATE INDEX attese_utente ON attese (utente);
CREATE INDEX attese_altro ON attese (altro);
CREATE INDEX nonce_scade ON nonce (scade);
CREATE INDEX sessioni_scade ON sessioni (scade);
CREATE INDEX riserva_fino ON riserva (fino);
CREATE INDEX riserva_utente ON riserva (utente);
CREATE INDEX unioni_utente ON unioni (utente);
