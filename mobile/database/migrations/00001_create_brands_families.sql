CREATE TABLE brands (
  id   INTEGER PRIMARY KEY NOT NULL,
  slug TEXT    NOT NULL,
  name TEXT    NOT NULL
);

CREATE UNIQUE INDEX brands_slug_unique ON brands (slug);

CREATE VIRTUAL TABLE brands_name_search USING fts5(
  name,
  content='brands',
  content_rowid='id',
  tokenize='trigram'
);

CREATE TRIGGER brands_name_search_ai AFTER INSERT ON brands BEGIN
  INSERT INTO brands_name_search(rowid, name) VALUES (new.id, new.name);
END;

CREATE TRIGGER brands_name_search_ad AFTER DELETE ON brands BEGIN
  INSERT INTO brands_name_search(brands_name_search, rowid, name)
  VALUES ('delete', old.id, old.name);
END;

CREATE TRIGGER brands_name_search_au AFTER UPDATE OF name ON brands BEGIN
  INSERT INTO brands_name_search(brands_name_search, rowid, name)
  VALUES ('delete', old.id, old.name);
  INSERT INTO brands_name_search(rowid, name) VALUES (new.id, new.name);
END;

CREATE TABLE families (
  id   INTEGER PRIMARY KEY NOT NULL,
  slug TEXT    NOT NULL,
  name TEXT    NOT NULL
);

CREATE UNIQUE INDEX families_slug_unique ON families (slug);

CREATE VIRTUAL TABLE families_name_search USING fts5(
  name,
  content='families',
  content_rowid='id',
  tokenize='trigram'
);

CREATE TRIGGER families_name_search_ai AFTER INSERT ON families BEGIN
  INSERT INTO families_name_search(rowid, name) VALUES (new.id, new.name);
END;

CREATE TRIGGER families_name_search_ad AFTER DELETE ON families BEGIN
  INSERT INTO families_name_search(families_name_search, rowid, name)
  VALUES ('delete', old.id, old.name);
END;

CREATE TRIGGER families_name_search_au AFTER UPDATE OF name ON families BEGIN
  INSERT INTO families_name_search(families_name_search, rowid, name)
  VALUES ('delete', old.id, old.name);
  INSERT INTO families_name_search(rowid, name) VALUES (new.id, new.name);
END;
