CREATE TABLE states (
  id   INTEGER PRIMARY KEY NOT NULL,
  code TEXT    NOT NULL,
  name TEXT    NOT NULL,
  type TEXT    NOT NULL,
  CONSTRAINT states_type_check
    CHECK (type IN ('boolean', 'number', 'options'))
);

CREATE UNIQUE INDEX states_code_unique ON states (code);

CREATE VIRTUAL TABLE states_name_search USING fts5(
  name,
  content='states',
  content_rowid='id',
  tokenize='trigram'
);

CREATE TRIGGER states_name_search_ai AFTER INSERT ON states BEGIN
  INSERT INTO states_name_search(rowid, name) VALUES (new.id, new.name);
END;

CREATE TRIGGER states_name_search_ad AFTER DELETE ON states BEGIN
  INSERT INTO states_name_search(states_name_search, rowid, name)
  VALUES ('delete', old.id, old.name);
END;

CREATE TRIGGER states_name_search_au AFTER UPDATE OF name ON states BEGIN
  INSERT INTO states_name_search(states_name_search, rowid, name)
  VALUES ('delete', old.id, old.name);
  INSERT INTO states_name_search(rowid, name) VALUES (new.id, new.name);
END;

CREATE TABLE buttons (
  id   INTEGER PRIMARY KEY NOT NULL,
  code TEXT    NOT NULL,
  name TEXT    NOT NULL
);

CREATE UNIQUE INDEX buttons_code_unique ON buttons (code);

CREATE VIRTUAL TABLE buttons_name_search USING fts5(
  name,
  content='buttons',
  content_rowid='id',
  tokenize='trigram'
);

CREATE TRIGGER buttons_name_search_ai AFTER INSERT ON buttons BEGIN
  INSERT INTO buttons_name_search(rowid, name) VALUES (new.id, new.name);
END;

CREATE TRIGGER buttons_name_search_ad AFTER DELETE ON buttons BEGIN
  INSERT INTO buttons_name_search(buttons_name_search, rowid, name)
  VALUES ('delete', old.id, old.name);
END;

CREATE TRIGGER buttons_name_search_au AFTER UPDATE OF name ON buttons BEGIN
  INSERT INTO buttons_name_search(buttons_name_search, rowid, name)
  VALUES ('delete', old.id, old.name);
  INSERT INTO buttons_name_search(rowid, name) VALUES (new.id, new.name);
END;
