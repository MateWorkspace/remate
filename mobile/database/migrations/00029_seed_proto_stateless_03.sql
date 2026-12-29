INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'HOB2HOOD',
  'Hob2Hood',
  'The vendored Arduino-IRremote example documents Hob2Hood signals for an AEG/Electrolux hob to control its associated extractor hood.',
  'stateless'
);

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'HOB2HOOD' AND b.code = 'fanSpeed1';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'HOB2HOOD' AND b.code = 'fanSpeed2';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'HOB2HOOD' AND b.code = 'fanSpeed3';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'HOB2HOOD' AND b.code = 'fanSpeed4';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'HOB2HOOD' AND b.code = 'fanOff';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'HOB2HOOD' AND b.code = 'lightOn';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'HOB2HOOD' AND b.code = 'lightOff';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'INAX',
  'Inax',
  'Infrared protocol documented for Lixil Inax DT-BA283 Toilet.',
  'stateless'
);

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'JVC',
  'JVC',
  'JVC is a stateless 16-bit command protocol with a leader only at the start of a press burst.',
  'stateless'
);

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'JVC' AND b.code = 'powerOn';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'KASEIKYO',
  'Kaseikyo',
  'Kaseikyo is the 48-bit pulse-distance family that Arduino-IRremote uses for Panasonic and several other vendors.',
  'stateless'
);

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'KASEIKYO_DENON',
  'Kaseikyo Denon',
  'Arduino-IRremote identifies this Kaseikyo variant by the Denon vendor ID 0x3254 and labels it KASEIKYO_DENON.',
  'stateless'
);

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'KASEIKYO_JVC',
  'Kaseikyo JVC',
  'Arduino-IRremote identifies this Kaseikyo variant by the JVC vendor ID 0x0103 and labels it KASEIKYO_JVC.',
  'stateless'
);

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'KASEIKYO_MITSUBISHI',
  'Kaseikyo Mitsubishi',
  'Arduino-IRremote identifies this Kaseikyo variant by the Mitsubishi vendor ID 0xCB23 and labels it KASEIKYO_MITSUBISHI.',
  'stateless'
);

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'KASEIKYO_SHARP',
  'Kaseikyo Sharp',
  'Arduino-IRremote identifies this Kaseikyo variant by the Sharp vendor ID 0x5AAA and labels it KASEIKYO_SHARP.',
  'stateless'
);
