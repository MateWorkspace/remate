CREATE TABLE protocols (
  id           INTEGER PRIMARY KEY NOT NULL,
  code         TEXT    NOT NULL,
  name         TEXT    NOT NULL,
  description  TEXT    NOT NULL,
  statefulness TEXT    NOT NULL,
  CONSTRAINT protocols_statefulness_check
    CHECK (statefulness IN ('stateful', 'stateless'))
);

CREATE UNIQUE INDEX protocols_code_unique ON protocols (code);

CREATE VIRTUAL TABLE protocols_name_search USING fts5(
  name,
  content='protocols',
  content_rowid='id',
  tokenize='trigram'
);

CREATE TRIGGER protocols_name_search_ai AFTER INSERT ON protocols BEGIN
  INSERT INTO protocols_name_search(rowid, name) VALUES (new.id, new.name);
END;

CREATE TRIGGER protocols_name_search_ad AFTER DELETE ON protocols BEGIN
  INSERT INTO protocols_name_search(protocols_name_search, rowid, name)
  VALUES ('delete', old.id, old.name);
END;

CREATE TRIGGER protocols_name_search_au AFTER UPDATE OF name ON protocols BEGIN
  INSERT INTO protocols_name_search(protocols_name_search, rowid, name)
  VALUES ('delete', old.id, old.name);
  INSERT INTO protocols_name_search(rowid, name) VALUES (new.id, new.name);
END;

CREATE TABLE protocol_state (
  protocol_id   INTEGER NOT NULL REFERENCES protocols (id),
  state_id      INTEGER NOT NULL REFERENCES states (id),
  default_value TEXT,
  current_value TEXT DEFAULT NULL,
  minimum       REAL,
  maximum       REAL,
  step          REAL,
  options       TEXT    NOT NULL DEFAULT '[]',
  unit          TEXT,
  note          TEXT,
  PRIMARY KEY (protocol_id, state_id),
  CONSTRAINT protocol_state_step_check
    CHECK (step IS NULL OR step > 0),
  CONSTRAINT protocol_state_range_check
    CHECK (minimum IS NULL OR maximum IS NULL OR minimum <= maximum)
);

CREATE INDEX protocol_state_state_id ON protocol_state (state_id);

CREATE TABLE protocol_button (
  protocol_id INTEGER NOT NULL REFERENCES protocols (id),
  button_id   INTEGER NOT NULL REFERENCES buttons (id),
  note        TEXT,
  PRIMARY KEY (protocol_id, button_id)
);

CREATE INDEX protocol_button_button_id ON protocol_button (button_id);

CREATE TABLE brand_family_protocols (
  brand_id    INTEGER NOT NULL REFERENCES brands (id),
  family_id   INTEGER NOT NULL REFERENCES families (id),
  protocol_id INTEGER NOT NULL REFERENCES protocols (id),
  PRIMARY KEY (brand_id, family_id, protocol_id)
);

CREATE INDEX brand_family_protocols_family_brand
  ON brand_family_protocols (family_id, brand_id);
CREATE INDEX brand_family_protocols_protocol_id
  ON brand_family_protocols (protocol_id);
