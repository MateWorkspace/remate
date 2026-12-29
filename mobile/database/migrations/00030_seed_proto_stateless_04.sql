INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'LASERTAG',
  'Lasertag',
  'Infrared protocol documented for Lasertag Phaser emitters.',
  'stateless'
);

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'LUTRON',
  'Lutron',
  'Infrared protocol documented for Lutron SP-HT remote, Lutron MIR-ITFS remote, Lutron MIR-ITFS-LF remote, Lutron MIR-ITFS-F remote.',
  'stateless'
);

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'LUTRON' AND b.code = 'fullOff';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'MAGIQUEST',
  'MagiQuest',
  'Infrared protocol documented for MagiQuest Wand.',
  'stateless'
);

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'MIDEA24',
  'Midea 24',
  'Infrared protocol documented for Midea FS40-7AR Stand Fan.',
  'stateless'
);

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'MILESTAG2',
  'MilesTag 2',
  'Infrared protocol documented for Milestag2 Various.',
  'stateless'
);

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'MITSUBISHI',
  'Mitsubishi',
  'Infrared protocol documented for Mitsubishi TV.',
  'stateless'
);

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'MITSUBISHI' AND b.code = 'powerOn';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'MITSUBISHI2',
  'Mitsubishi 2',
  'Infrared protocol documented for Mitsubishi HC3000 Projector.',
  'stateless'
);

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'MULTIBRACKETS',
  'Multibrackets',
  'Infrared protocol documented for Multibrackets Motorized Swing mount large - 4500.',
  'stateless'
);

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'MULTIBRACKETS' AND b.code = 'digit1AndOk';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'MULTIBRACKETS' AND b.code = 'ok';
