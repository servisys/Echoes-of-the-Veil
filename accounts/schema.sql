-- "id" is made from what the provider answers and from SECRET: it leads back
-- to nobody. There is no name, address or password to keep.
CREATE TABLE IF NOT EXISTS users (
	id TEXT PRIMARY KEY,
	provider TEXT NOT NULL,
	created INTEGER NOT NULL
) STRICT;
CREATE TABLE IF NOT EXISTS sessions (
	token TEXT PRIMARY KEY,
	user TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
	expires INTEGER NOT NULL
) STRICT;
CREATE INDEX IF NOT EXISTS sessions_of ON sessions(user);
