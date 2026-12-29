INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'WOWWEE',
  'Wowwee',
  'Infrared protocol documented for WowWee RoboRapter-X.',
  'stateless'
);

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'XMP',
  'XMP',
  'Infrared protocol documented for Xfinity XR2 remote, Xfinity XR11 remote.',
  'stateless'
);

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'ZEPEAL',
  'Zepeal',
  'Infrared protocol documented for Zepeal DRT-A3311(BG) floor fan, Zepeal DRT-A3311(BG) 5 button remote.',
  'stateless'
);

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'ZEPEAL' AND b.code = 'fanSpeed';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'ZEPEAL' AND b.code = 'powerToggle';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'ZEPEAL' AND b.code = 'rhythmSleepMode';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'ZEPEAL' AND b.code = 'offTimer';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'ZEPEAL' AND b.code = 'onTimer';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'GLOBALCACHE',
  'Global Cache',
  'The bundled sender accepts the shortened Global Cache Control Tower IR format.',
  'stateless'
);

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'PRONTO',
  'Pronto Hex',
  'Pronto Hex is an interchange format for IR waveforms.',
  'stateless'
);

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'PULSE_DISTANCE',
  'Pulse-distance encoding',
  'Pulse distance is an encoding shared by protocols such as NEC and Kaseikyo. PULSE_DISTANCE is also Arduino-IRremote’s generic fallback label for captures with distinct short and long spaces, including some captures whose marks vary.',
  'stateless'
);

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'PULSE_WIDTH',
  'Pulse-width encoding',
  'Pulse width is an encoding shared by concrete protocols such as Sony SIRC. PULSE_WIDTH is also the generic Arduino-IRremote label for captures with distinct short and long marks and one data-space duration.',
  'stateless'
);

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'RAW',
  'Raw pulse durations',
  'Raw pulse durations are a transport representation for captured or synthesized waveforms.',
  'stateless'
);
