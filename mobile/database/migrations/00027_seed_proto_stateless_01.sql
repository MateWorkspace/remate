INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'AIWA_RC_T501',
  'Aiwa RC-T501',
  'Infrared protocol documented for Aiwa RC-T501 RCU.',
  'stateless'
);

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'AIWA_RC_T501' AND b.code = 'powerToggle';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'APPLE',
  'Apple Remote',
  'Apple Remote frames use NEC pulse timing with the fixed Apple prefix 0x87EE.',
  'stateless'
);

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'BANG_OLUFSEN',
  'Bang & Olufsen',
  'Bang & Olufsen uses a 455 kHz IR carrier and a pulse-distance format that encodes changes relative to the previous bit.',
  'stateless'
);

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'BOSE',
  'Bose',
  'Infrared protocol documented for Bose Bose TV Speaker.',
  'stateless'
);

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'BOSE' AND b.code = 'powerOn';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'BOSE' AND b.code = 'mute';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'BOSEWAVE',
  'Bose Wave',
  'The Arduino-IRremote implementation was contributed for Bose Wave Radio CD.',
  'stateless'
);

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'CARRIER_AC',
  'Carrier A/C',
  'The bundled IRremoteESP8266 library identifies this format as CARRIER_AC. Provisional for the documented raw command replay. The source does not establish whether the payload carries operating settings.',
  'stateless'
);

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'CARRIER_AC40',
  'Carrier A/C 40',
  'The bundled IRremoteESP8266 library identifies this format as CARRIER_AC40. Provisional for the documented raw command replay. The source does not establish whether the payload carries operating settings.',
  'stateless'
);

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'CLIMABUTLER',
  'Clima-Butler',
  'Infrared protocol documented for Clima-Butler AR-715 remote, Clima-Butler RCS-SD43UWI A/C. Provisional for the documented replay of individual captures. The source identifies a Power Off capture but does not establish the contents of the operating state.',
  'stateless'
);

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'CLIMABUTLER' AND b.code = 'powerOff';
