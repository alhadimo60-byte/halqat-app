CREATE TABLE IF NOT EXISTS sessions_backup (
  token_hash TEXT PRIMARY KEY,
  user_id TEXT NOT NULL,
  expires_at INTEGER NOT NULL
);

INSERT OR IGNORE INTO sessions_backup (token_hash, user_id, expires_at)
SELECT token_hash, user_id, expires_at FROM sessions;

DROP TABLE IF EXISTS sessions;

CREATE TABLE users_new (
  id TEXT PRIMARY KEY,
  username TEXT NOT NULL UNIQUE COLLATE NOCASE,
  password_salt TEXT NOT NULL,
  password_hash TEXT NOT NULL,
  display_name TEXT NOT NULL,
  role TEXT NOT NULL CHECK (role IN ('admin', 'user', 'parent')),
  phone TEXT NOT NULL DEFAULT '',
  student_code TEXT NOT NULL DEFAULT '',
  created_at TEXT NOT NULL,
  is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0, 1))
);

INSERT INTO users_new (id, username, password_salt, password_hash, display_name, role, phone, student_code, created_at, is_active)
SELECT id, username, password_salt, password_hash, display_name, role, phone, '', created_at, is_active FROM users;

DROP TABLE users;
ALTER TABLE users_new RENAME TO users;

CREATE TABLE sessions (
  token_hash TEXT PRIMARY KEY,
  user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  expires_at INTEGER NOT NULL
);

CREATE INDEX IF NOT EXISTS sessions_expiry_idx ON sessions (expires_at);

INSERT OR IGNORE INTO sessions (token_hash, user_id, expires_at)
SELECT token_hash, user_id, expires_at FROM sessions_backup
WHERE user_id IN (SELECT id FROM users);

DROP TABLE sessions_backup;
