INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'TRANSCOLD',
  'Transcold',
  'Infrared protocol documented for Transcold M1-F-NO-6 A/C. Normal frames carry operating settings. Dedicated off and feature-toggle messages preserve the other settings.',
  'stateful'
);

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'TRANSCOLD' AND s.code = 'power';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, NULL, 18, 30, 1, '[]', '°C', NULL
FROM protocols p, states s
WHERE p.code = 'TRANSCOLD' AND s.code = 'temperature';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, NULL, NULL, NULL, NULL, '["auto","cool","dry","fan","heat"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'TRANSCOLD' AND s.code = 'mode';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, NULL, NULL, NULL, NULL, '["auto","low","medium","high"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'TRANSCOLD' AND s.code = 'fanSpeed';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, 'This protocol sends separate swing commands.'
FROM protocols p, states s
WHERE p.code = 'TRANSCOLD' AND s.code = 'swing';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'TRANSCOLD' AND b.code = 'powerOff';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'TRANSCOLD' AND b.code = 'swingToggle';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'TROTEC',
  'Trotec',
  'Infrared protocol documented for Trotec PAC 3200 A/C, Duux Blizzard Smart 10K / DXMA04 A/C.',
  'stateful'
);

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'TROTEC' AND s.code = 'power';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '25', 18, 32, 1, '[]', '°C', NULL
FROM protocols p, states s
WHERE p.code = 'TROTEC' AND s.code = 'temperature';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"auto"', NULL, NULL, NULL, '["auto","cool","dry","fan"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'TROTEC' AND s.code = 'mode';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"medium"', NULL, NULL, NULL, '["low","medium","high"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'TROTEC' AND s.code = 'fanSpeed';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'TROTEC' AND s.code = 'sleep';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '0', 0, 1380, 60, '[]', 'min', '0 disables the timer.'
FROM protocols p, states s
WHERE p.code = 'TROTEC' AND s.code = 'timer';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'TROTEC_3550',
  'Trotec 3550',
  'Infrared protocol documented for Trotec PAC 3550 Pro A/C.',
  'stateful'
);

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'TROTEC_3550' AND s.code = 'power';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '22', 16, 30, 1, '[]', '°C', 'Alternate Fahrenheit range is 59–86 °F.'
FROM protocols p, states s
WHERE p.code = 'TROTEC_3550' AND s.code = 'temperature';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"auto"', NULL, NULL, NULL, '["auto","cool","dry","fan"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'TROTEC_3550' AND s.code = 'mode';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"low"', NULL, NULL, NULL, '["low","medium","high"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'TROTEC_3550' AND s.code = 'fanSpeed';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"Celsius"', NULL, NULL, NULL, '["Celsius","Fahrenheit"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'TROTEC_3550' AND s.code = 'temperatureUnit';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'TROTEC_3550' AND s.code = 'verticalSwing';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '0', 0, 480, 60, '[]', 'min', '0 disables the timer.'
FROM protocols p, states s
WHERE p.code = 'TROTEC_3550' AND s.code = 'timer';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'TRUMA',
  'Truma',
  'Infrared protocol documented for Truma Aventa A/C, Truma 40091-86700 remote.',
  'stateful'
);

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'TRUMA' AND s.code = 'power';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '16', 16, 31, 1, '[]', '°C', NULL
FROM protocols p, states s
WHERE p.code = 'TRUMA' AND s.code = 'temperature';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"auto"', NULL, NULL, NULL, '["auto","cool","fan"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'TRUMA' AND s.code = 'mode';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"high"', NULL, NULL, NULL, '["low","medium","high"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'TRUMA' AND s.code = 'fanSpeed';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'TRUMA' AND s.code = 'quiet';
