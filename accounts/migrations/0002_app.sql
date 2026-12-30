-- The installed games. An app that asks to enter waits here a few minutes for
-- its person to say yes on the page of the account. Only digests: of the code
-- that both show, and of the secret that only the app knows, which with the
-- yes becomes the key of its session.
CREATE TABLE richieste (
	codice TEXT NOT NULL PRIMARY KEY,
	chiave TEXT NOT NULL UNIQUE,
	app TEXT NOT NULL,
	scade INTEGER NOT NULL
) STRICT;
CREATE INDEX richieste_scade ON richieste (scade);
-- Which app the session is of; empty for a browser.
ALTER TABLE sessioni ADD COLUMN app TEXT;
