-- What the accounts remember, for Azure SQL and SQL Server. It may be run
-- again: it creates only what is missing. README.md explains each table.
-- Times are milliseconds since 1970. Text that is compared is compared exactly.
IF OBJECT_ID('giocatori') IS NULL CREATE TABLE giocatori (
	id nvarchar(36) COLLATE Latin1_General_BIN2 NOT NULL PRIMARY KEY,
	creato bigint NOT NULL
);
-- One row for each way in. The key makes two entrances at once one player.
IF OBJECT_ID('accessi') IS NULL CREATE TABLE accessi (
	tid nvarchar(36) COLLATE Latin1_General_BIN2 NOT NULL,
	oid nvarchar(36) COLLATE Latin1_General_BIN2 NOT NULL,
	giocatore nvarchar(36) COLLATE Latin1_General_BIN2 NOT NULL REFERENCES giocatori ON DELETE CASCADE,
	email nvarchar(320) COLLATE Latin1_General_BIN2 NULL,
	provider nvarchar(60) NULL,
	creato bigint NOT NULL,
	PRIMARY KEY (tid, oid),
	INDEX accessi_giocatore (giocatore)
);
-- An address belongs to one player only, whatever happens at the same moment.
IF OBJECT_ID('indirizzi') IS NULL CREATE TABLE indirizzi (
	email nvarchar(320) COLLATE Latin1_General_BIN2 NOT NULL PRIMARY KEY,
	giocatore nvarchar(36) COLLATE Latin1_General_BIN2 NOT NULL REFERENCES giocatori ON DELETE CASCADE,
	INDEX indirizzi_giocatore (giocatore)
);
-- Only the digest of what the cookie holds.
IF OBJECT_ID('sessioni') IS NULL CREATE TABLE sessioni (
	chiave nvarchar(43) COLLATE Latin1_General_BIN2 NOT NULL PRIMARY KEY,
	giocatore nvarchar(36) COLLATE Latin1_General_BIN2 NOT NULL REFERENCES giocatori ON DELETE CASCADE,
	scade bigint NOT NULL,
	provata bigint NOT NULL,
	INDEX sessioni_giocatore (giocatore)
);
-- A token serves once: its nonce cannot be written here twice.
IF OBJECT_ID('usati') IS NULL CREATE TABLE usati (
	nonce nvarchar(43) COLLATE Latin1_General_BIN2 NOT NULL PRIMARY KEY,
	scade bigint NOT NULL
);
-- What waits a few minutes for an answer: "email", a new way in whose address
-- belongs to a player; "unione", two players who both have characters.
IF OBJECT_ID('attese') IS NULL CREATE TABLE attese (
	chiave nvarchar(43) COLLATE Latin1_General_BIN2 NOT NULL PRIMARY KEY,
	tipo nvarchar(10) NOT NULL,
	giocatore nvarchar(36) COLLATE Latin1_General_BIN2 NOT NULL REFERENCES giocatori ON DELETE CASCADE,
	altro nvarchar(36) COLLATE Latin1_General_BIN2 NULL,
	tid nvarchar(36) COLLATE Latin1_General_BIN2 NOT NULL,
	oid nvarchar(36) COLLATE Latin1_General_BIN2 NOT NULL,
	email nvarchar(320) COLLATE Latin1_General_BIN2 NULL,
	provider nvarchar(60) NULL,
	scade bigint NOT NULL,
	INDEX attese_giocatore (giocatore)
);
IF OBJECT_ID('personaggi') IS NULL CREATE TABLE personaggi (
	giocatore nvarchar(36) COLLATE Latin1_General_BIN2 NOT NULL REFERENCES giocatori ON DELETE CASCADE,
	id nvarchar(32) COLLATE Latin1_General_BIN2 NOT NULL,
	versione int NOT NULL,
	nome nvarchar(40) NOT NULL,
	cenno nvarchar(120) NOT NULL,
	dati nvarchar(max) NOT NULL,
	aggiornato bigint NOT NULL,
	PRIMARY KEY (giocatore, id)
);
-- Characters and versions that were not chosen: thirty days to take them back.
IF OBJECT_ID('riserva') IS NULL CREATE TABLE riserva (
	id nvarchar(36) COLLATE Latin1_General_BIN2 NOT NULL PRIMARY KEY,
	giocatore nvarchar(36) COLLATE Latin1_General_BIN2 NOT NULL REFERENCES giocatori ON DELETE CASCADE,
	nome nvarchar(40) NOT NULL,
	cenno nvarchar(120) NOT NULL,
	dati nvarchar(max) NOT NULL,
	motivo nvarchar(10) NOT NULL,
	fino bigint NOT NULL,
	INDEX riserva_giocatore (giocatore)
);
-- The register of the ways in that were joined. Never tokens, never addresses.
IF OBJECT_ID('unioni') IS NULL CREATE TABLE unioni (
	n bigint IDENTITY PRIMARY KEY,
	giocatore nvarchar(36) COLLATE Latin1_General_BIN2 NOT NULL REFERENCES giocatori ON DELETE CASCADE,
	quando bigint NOT NULL,
	tipo nvarchar(10) NOT NULL,
	provato nvarchar(36) NULL,
	aggiunto nvarchar(36) NOT NULL,
	INDEX unioni_giocatore (giocatore)
);
