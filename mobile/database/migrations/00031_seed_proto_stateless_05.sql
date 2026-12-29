INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'MWM',
  'MWM',
  'Infrared protocol documented for Disney Made With Magic (Glow With The Show) wand. Provisional. The bundled sender emits independent wand packets. The use of a byte array for decoding does not establish device state semantics.',
  'stateless'
);

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'NEC',
  'NEC',
  'NEC is a stateless pulse-distance command protocol.',
  'stateless'
);

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'NEC' AND b.code = 'powerToggle';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'NEC' AND b.code = 'white';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'NEC' AND b.code = 'green';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'NEC' AND b.code = 'blue';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'NEC' AND b.code = 'pinkRed';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'NEC' AND b.code = 'red';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'NEC' AND b.code = 'lightGreen';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'NEC' AND b.code = 'midBlue';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'NEC' AND b.code = 'pink';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'NEC' AND b.code = 'orange';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'NEC' AND b.code = 'yellow';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'NEC' AND b.code = 'nightFade';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'NEC' AND b.code = 'nightTimer';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'NEC' AND b.code = 'rainbow';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'NEC' AND b.code = 'treeGrow';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'NEC' AND b.code = 'powerOn';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'NEC_LIKE',
  'NEC-like',
  'IRremoteESP8266 uses NEC_LIKE as a fallback decode label for a 32-bit NEC-shaped frame that passes relaxed matching after failing the normal strict NEC check.',
  'stateless'
);

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'NEC2',
  'NEC2',
  'NEC2 is the NEC repeat variant that retransmits the complete command frame for a held button.',
  'stateless'
);

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'NIKAI',
  'Nikai',
  'Infrared protocol documented for Nikai Unknown LCD TV.',
  'stateless'
);

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'NIKAI' AND b.code = 'powerOff';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'NIKAI' AND b.code = 'volumeUp';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'ONKYO',
  'Onkyo',
  'Onkyo is the Arduino-IRremote name for an NEC-family interpretation that uses the entire address and command words.',
  'stateless'
);

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'OPENLASIR',
  'OpenLASIR',
  'OpenLASIR carries device, badge, and base-station messages using NEC pulse timing.',
  'stateless'
);

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'PANASONIC',
  'Panasonic',
  'IRremoteESP8266 PANASONIC carries discrete consumer electronics commands, including Panasonic TV frames.',
  'stateless'
);

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'PANASONIC' AND b.code = 'nightCh3';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'PANASONIC' AND b.code = 'powerOn';
