CREATE TABLE migrations (
  version    INTEGER PRIMARY KEY NOT NULL CHECK (version > 0),
  name       TEXT    NOT NULL,
  applied_at TEXT    NOT NULL DEFAULT CURRENT_TIMESTAMP
);
