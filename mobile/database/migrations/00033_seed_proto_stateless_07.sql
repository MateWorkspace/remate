INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'SHARP',
  'Sharp',
  'The bundled IRremoteESP8266 library identifies this format as SHARP.',
  'stateless'
);

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'SHARP' AND b.code = 'powerOn';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'SHERWOOD',
  'Sherwood',
  'Infrared protocol documented for Sherwood RC-138 remote and RD6505(B) receiver.',
  'stateless'
);

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'SHERWOOD' AND b.code = 'powerOn';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'SONY',
  'Sony SIRC',
  'Sony SIRC (Serial Infra-Red Control) is a stateless pulse-width family with 12-, 15- and 20-bit forms.',
  'stateless'
);

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'SONY' AND b.code = 'powerOn';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'SONY_38K',
  'Sony SIRC 38 kHz',
  'This variant keeps [Sony SIRC](0004_sony.md) framing and uses a 38 kHz carrier.',
  'stateless'
);

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'SYMPHONY',
  'Symphony',
  'Infrared protocol documented for Symphony Air Cooler 3Di, SamHop SM3015 Fan Remote Control, SamHop SM5021 Encoder chip, SamHop SM5032 Decoder chip, Blyss Owen-SW-5 3 Fan, Blyss WP-YK8 090218 remote, Westinghouse Ceiling fan, Westinghouse 78095 Remote, Satellite Electronic ID6 Remote, Satellite Electronic JY199I Fan driver, Satellite Electronic JY199I-L Fan driver, SilverCrest SSVS 85 A1 Fan.',
  'stateless'
);

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'TOTO',
  'Toto',
  'Infrared protocol documented for Toto Washlet Toilet NJ.',
  'stateless'
);

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'VELUX',
  'Velux',
  'Arduino-IRremote includes a send-only implementation for Velux motorized window controls.',
  'stateless'
);

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'VELUX' AND b.code = 'automaticUp';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'VELUX' AND b.code = 'automaticDown';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'VELUX' AND b.code = 'stop';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'WHYNTER',
  'Whynter',
  'Infrared protocol documented for Whynter ARC-110WD A/C. Provisional for the documented raw command replay. The source does not establish whether the payload carries operating settings.',
  'stateless'
);
