INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'HITACHI_AC2',
  'Hitachi A/C 2',
  'The bundled IRremoteESP8266 library identifies this format as HITACHI_AC2.',
  'stateful'
);

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'HITACHI_AC264',
  'Hitachi A/C 264',
  'Infrared protocol documented for Hitachi RAR-2P2 remote, Hitachi RAK-25NH5 A/C.',
  'stateful'
);

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'HITACHI_AC264' AND s.code = 'power';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '23', 16, 32, 1, '[]', '°C', NULL
FROM protocols p, states s
WHERE p.code = 'HITACHI_AC264' AND s.code = 'temperature';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"cool"', NULL, NULL, NULL, '["fan","cool","dry","heat"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'HITACHI_AC264' AND s.code = 'mode';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"auto"', NULL, NULL, NULL, '["low","medium","high","auto"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'HITACHI_AC264' AND s.code = 'fanSpeed';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, 'This variant inherits a swing-toggle command. False means the reset frame has no toggle request.'
FROM protocols p, states s
WHERE p.code = 'HITACHI_AC264' AND s.code = 'verticalSwing';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'HITACHI_AC296',
  'Hitachi A/C 296',
  'Infrared protocol documented for Hitachi RAR-3U3 remote, Hitachi RAS-70YHA3 A/C.',
  'stateful'
);

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'true', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'HITACHI_AC296' AND s.code = 'power';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '24', 16, 31, 1, '[]', '°C', 'Auto uses a separate native temperature value without a fixed Celsius setpoint.'
FROM protocols p, states s
WHERE p.code = 'HITACHI_AC296' AND s.code = 'temperature';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"heat"', NULL, NULL, NULL, '["cool","dry cool","heat","auto","auto dehumidifying","quick laundry"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'HITACHI_AC296' AND s.code = 'mode';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"auto"', NULL, NULL, NULL, '["silent","low","medium","high","auto"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'HITACHI_AC296' AND s.code = 'fanSpeed';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '0', NULL, NULL, NULL, '[]', NULL, 'The reset value is inactive. The state struct exposes a native timer field.'
FROM protocols p, states s
WHERE p.code = 'HITACHI_AC296' AND s.code = 'onTimer';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '0', NULL, NULL, NULL, '[]', NULL, 'The reset value is inactive. The state struct exposes a native timer field.'
FROM protocols p, states s
WHERE p.code = 'HITACHI_AC296' AND s.code = 'offTimer';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '3', NULL, NULL, NULL, '[]', NULL, 'Native humidity code. The documentation does not establish a physical percentage scale.'
FROM protocols p, states s
WHERE p.code = 'HITACHI_AC296' AND s.code = 'humidity';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'HITACHI_AC3',
  'Hitachi A/C 3',
  'Infrared protocol documented for Hitachi PC-LH3B.',
  'stateful'
);
