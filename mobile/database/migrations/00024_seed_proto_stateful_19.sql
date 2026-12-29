INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'TECHNIBEL_AC',
  'Technibel A/C',
  'Infrared protocol documented for Technibel IRO PLUS.',
  'stateful'
);

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'TECHNIBEL_AC' AND s.code = 'power';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '20', 16, 31, 1, '[]', '°C', 'Alternate Fahrenheit range is 61–88 °F.'
FROM protocols p, states s
WHERE p.code = 'TECHNIBEL_AC' AND s.code = 'temperature';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"cool"', NULL, NULL, NULL, '["cool","dry","fan","heat"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'TECHNIBEL_AC' AND s.code = 'mode';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"low"', NULL, NULL, NULL, '["low","medium","high"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'TECHNIBEL_AC' AND s.code = 'fanSpeed';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"Celsius"', NULL, NULL, NULL, '["Celsius","Fahrenheit"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'TECHNIBEL_AC' AND s.code = 'temperatureUnit';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'TECHNIBEL_AC' AND s.code = 'sleep';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'TECHNIBEL_AC' AND s.code = 'verticalSwing';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '0', 0, 1440, 60, '[]', 'min', '0 disables the timer.'
FROM protocols p, states s
WHERE p.code = 'TECHNIBEL_AC' AND s.code = 'timer';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'TECO',
  'Teco',
  'Infrared protocol documented for Alaska SAC9010QC A/C, Alaska SAC9010QC remote.',
  'stateful'
);

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'TECO' AND s.code = 'power';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '16', 16, 30, 1, '[]', '°C', NULL
FROM protocols p, states s
WHERE p.code = 'TECO' AND s.code = 'temperature';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"auto"', NULL, NULL, NULL, '["auto","cool","dry","fan","heat"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'TECO' AND s.code = 'mode';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"auto"', NULL, NULL, NULL, '["auto","low","medium","high"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'TECO' AND s.code = 'fanSpeed';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'TECO' AND s.code = 'sleep';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'TECO' AND s.code = 'swing';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'TECO' AND s.code = 'light';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'TECO' AND s.code = 'humid';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'TECO' AND s.code = 'save';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '0', 0, 1440, 30, '[]', 'min', '0 disables the timer.'
FROM protocols p, states s
WHERE p.code = 'TECO' AND s.code = 'timer';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'TEKNOPOINT',
  'Teknopoint',
  'Infrared protocol documented for Teknopoint Allegro SSA-09H A/C, Teknopoint GZ-055B-E1 remote, Teknopoint GZ01-BEJ0-000 remote. The implementation points to the TCL112 A/C settings model with the Teknopoint remote profile.',
  'stateful'
);

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'true', NULL, NULL, NULL, '[]', NULL, 'Uses the IRTcl112Ac reset state with the GZ055BE1 remote profile selected.'
FROM protocols p, states s
WHERE p.code = 'TEKNOPOINT' AND s.code = 'power';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '24', 16, 31, 0.5, '[]', '°C', NULL
FROM protocols p, states s
WHERE p.code = 'TEKNOPOINT' AND s.code = 'temperature';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"cool"', NULL, NULL, NULL, '["auto","cool","dry","fan","heat"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'TEKNOPOINT' AND s.code = 'mode';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"auto"', NULL, NULL, NULL, '["auto","quiet","low","medium","high"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'TEKNOPOINT' AND s.code = 'fanSpeed';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"off"', NULL, NULL, NULL, '["off","highest","high","middle","low","lowest","swing"]', NULL, 'Native value 0 disables swing. Human-readable output labels this value Auto.'
FROM protocols p, states s
WHERE p.code = 'TEKNOPOINT' AND s.code = 'verticalSwing';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'TEKNOPOINT' AND s.code = 'horizontalSwing';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'TEKNOPOINT' AND s.code = 'quiet';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'TEKNOPOINT' AND s.code = 'econo';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'TEKNOPOINT' AND s.code = 'health';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'TEKNOPOINT' AND s.code = 'turbo';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'true', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'TEKNOPOINT' AND s.code = 'light';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '0', 0, 720, 20, '[]', 'min', '0 disables the timer.'
FROM protocols p, states s
WHERE p.code = 'TEKNOPOINT' AND s.code = 'onTimer';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '0', 0, 720, 20, '[]', 'min', '0 disables the timer.'
FROM protocols p, states s
WHERE p.code = 'TEKNOPOINT' AND s.code = 'offTimer';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'TOSHIBA_AC',
  'Toshiba A/C',
  'Infrared protocol documented for Toshiba RAS-B13N3KV2, Toshiba Akita EVO II, Toshiba RAS-B13N3KVP-E, Toshiba RAS 18SKP-ES, Toshiba WH-TA04NE, Toshiba WC-L03SE, Toshiba WH-UB03NJ remote, Toshiba RAS-2558V A/C, Toshiba WH-TA01JE remote, Toshiba RAS-25SKVP2-ND A/C, Carrier 42NQV060M2 / 38NYV060M2 A/C, Carrier 42NQV050M2 / 38NYV050M2 A/C, Carrier 42NQV035M2 / 38NYV035M2 A/C, Carrier 42NQV025M2 / 38NYV025M2 A/C. Full frames carry operating settings. Some short frames update an individual setting and leave the rest of the previous state in place.',
  'stateful'
);

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'true', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'TOSHIBA_AC' AND s.code = 'power';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"auto"', NULL, NULL, NULL, '["auto","cool","dry","fan","heat"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'TOSHIBA_AC' AND s.code = 'mode';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '22', 17, 30, 1, '[]', '°C', NULL
FROM protocols p, states s
WHERE p.code = 'TOSHIBA_AC' AND s.code = 'temperature';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"auto"', NULL, NULL, NULL, '["auto","minimum","low","medium","high","maximum"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'TOSHIBA_AC' AND s.code = 'fanSpeed';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"off"', NULL, NULL, NULL, '["step","on","off","toggle"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'TOSHIBA_AC' AND s.code = 'swing';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'TOSHIBA_AC' AND s.code = 'filter';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'TOSHIBA_AC' AND s.code = 'econo';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'TOSHIBA_AC' AND s.code = 'turbo';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'TOSHIBA_AC' AND b.code = 'swingStep';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'TOSHIBA_AC' AND b.code = 'swingOn';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'TOSHIBA_AC' AND b.code = 'swingOff';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'TOSHIBA_AC' AND b.code = 'swingToggle';
