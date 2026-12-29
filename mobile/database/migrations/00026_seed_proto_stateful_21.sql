INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'VESTEL_AC',
  'Vestel A/C',
  'Infrared protocol documented for Vestel BIOX CXP-9 A/C (9K BTU).',
  'stateful'
);

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'true', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'VESTEL_AC' AND s.code = 'power';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '25', 16, 30, 1, '[]', '°C', 'Cooling normally uses a minimum of 18 °C. Heating reaches 16 °C.'
FROM protocols p, states s
WHERE p.code = 'VESTEL_AC' AND s.code = 'temperature';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"auto"', NULL, NULL, NULL, '["auto","cool","dry","fan","heat"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'VESTEL_AC' AND s.code = 'mode';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"auto heat"', NULL, NULL, NULL, '["auto","low","medium","high","auto cool","auto heat"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'VESTEL_AC' AND s.code = 'fanSpeed';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'VESTEL_AC' AND s.code = 'sleep';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'VESTEL_AC' AND s.code = 'turbo';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'VESTEL_AC' AND s.code = 'ion';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'VESTEL_AC' AND s.code = 'swing';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '0', 0, 1439, 1, '[]', 'min', 'Minutes since midnight.'
FROM protocols p, states s
WHERE p.code = 'VESTEL_AC' AND s.code = 'clock';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '0', 0, 1430, 10, '[]', 'min', 'Minutes since midnight.'
FROM protocols p, states s
WHERE p.code = 'VESTEL_AC' AND s.code = 'onTimer';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '0', 0, 1430, 10, '[]', 'min', 'Minutes since midnight.'
FROM protocols p, states s
WHERE p.code = 'VESTEL_AC' AND s.code = 'offTimer';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'VOLTAS',
  'Voltas',
  'Infrared protocol documented for Voltas 122LZF 4011252 Window A/C.',
  'stateful'
);

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'VOLTAS' AND s.code = 'power';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '23', 16, 30, 1, '[]', '°C', NULL
FROM protocols p, states s
WHERE p.code = 'VOLTAS' AND s.code = 'temperature';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"cool"', NULL, NULL, NULL, '["cool","dry","fan","heat"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'VOLTAS' AND s.code = 'mode';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"high"', NULL, NULL, NULL, '["auto","low","medium","high"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'VOLTAS' AND s.code = 'fanSpeed';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'VOLTAS' AND s.code = 'verticalSwing';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, NULL, NULL, NULL, NULL, '[]', NULL, 'The default 122LZF template reports the horizontal swing setting as unavailable.'
FROM protocols p, states s
WHERE p.code = 'VOLTAS' AND s.code = 'horizontalSwing';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'VOLTAS' AND s.code = 'turbo';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'VOLTAS' AND s.code = 'econo';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'VOLTAS' AND s.code = 'wifi';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'VOLTAS' AND s.code = 'light';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'VOLTAS' AND s.code = 'sleep';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '0', 0, 1439, 1, '[]', 'min', 'Minutes since midnight.'
FROM protocols p, states s
WHERE p.code = 'VOLTAS' AND s.code = 'onTimer';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '0', 0, 1439, 1, '[]', 'min', 'Minutes since midnight.'
FROM protocols p, states s
WHERE p.code = 'VOLTAS' AND s.code = 'offTimer';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'WHIRLPOOL_AC',
  'Whirlpool A/C',
  'Infrared protocol documented for Whirlpool DG11J1-3A remote, Whirlpool DG11J1-04 remote, Whirlpool DG11J1-91 remote, Whirlpool SPIS409L A/C, Whirlpool SPIS412L A/C, Whirlpool SPIW409L A/C, Whirlpool SPIW412L A/C, Whirlpool SPIW418L A/C.',
  'stateful'
);

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, NULL, NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'WHIRLPOOL_AC' AND s.code = 'power';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '25', 18, 32, 1, '[]', '°C', 'DG11J1-91 uses a 16–30 °C range.'
FROM protocols p, states s
WHERE p.code = 'WHIRLPOOL_AC' AND s.code = 'temperature';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"heat"', NULL, NULL, NULL, '["auto","cool","dry","fan","heat"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'WHIRLPOOL_AC' AND s.code = 'mode';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"auto"', NULL, NULL, NULL, '["auto","low","medium","high"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'WHIRLPOOL_AC' AND s.code = 'fanSpeed';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, 'The frame carries a power-toggle action.'
FROM protocols p, states s
WHERE p.code = 'WHIRLPOOL_AC' AND s.code = 'powerToggle';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'WHIRLPOOL_AC' AND s.code = 'verticalSwing';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'WHIRLPOOL_AC' AND s.code = 'sleep';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'WHIRLPOOL_AC' AND s.code = 'superMode';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '0', 0, 1439, 1, '[]', 'min', 'Minutes since midnight.'
FROM protocols p, states s
WHERE p.code = 'WHIRLPOOL_AC' AND s.code = 'clock';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '0', 0, 1439, 1, '[]', 'min', 'Minutes since midnight.'
FROM protocols p, states s
WHERE p.code = 'WHIRLPOOL_AC' AND s.code = 'onTimer';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '0', 0, 1439, 1, '[]', 'min', 'Minutes since midnight.'
FROM protocols p, states s
WHERE p.code = 'WHIRLPOOL_AC' AND s.code = 'offTimer';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'WHIRLPOOL_AC' AND s.code = 'onTimerEnabled';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'WHIRLPOOL_AC' AND s.code = 'offTimerEnabled';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'true', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'WHIRLPOOL_AC' AND s.code = 'light';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'YORK',
  'York',
  'Infrared protocol documented for York MHH07P17 A/C, York GRYLH2A remote.',
  'stateful'
);

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'true', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'YORK' AND s.code = 'power';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '24', 18, 32, 1, '[]', '°C', NULL
FROM protocols p, states s
WHERE p.code = 'YORK' AND s.code = 'temperature';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"heat"', NULL, NULL, NULL, '["auto","cool","dry","fan","heat"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'YORK' AND s.code = 'mode';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"auto"', NULL, NULL, NULL, '["auto","low","medium","high"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'YORK' AND s.code = 'fanSpeed';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'YORK' AND s.code = 'verticalSwing';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '0', 0, 1439, 1, '[]', 'min', 'Minutes since midnight.'
FROM protocols p, states s
WHERE p.code = 'YORK' AND s.code = 'onTimer';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '0', 0, 1439, 1, '[]', 'min', 'Minutes since midnight.'
FROM protocols p, states s
WHERE p.code = 'YORK' AND s.code = 'offTimer';
