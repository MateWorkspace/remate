INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'CORONA_AC',
  'Corona A/C',
  'Infrared protocol documented for Corona CSH-N2211 A/C, Corona CSH-N2511 A/C, Corona CSH-N2811 A/C, Corona CSH-N4011 A/C, Corona AR-01 remote.',
  'stateful'
);

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'CORONA_AC' AND s.code = 'power';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '17', 17, 30, 1, '[]', '°C', NULL
FROM protocols p, states s
WHERE p.code = 'CORONA_AC' AND s.code = 'temperature';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"cool"', NULL, NULL, NULL, '["cool","dry","fan","heat"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'CORONA_AC' AND s.code = 'mode';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"auto"', NULL, NULL, NULL, '["auto","low","medium","high"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'CORONA_AC' AND s.code = 'fanSpeed';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'CORONA_AC' AND s.code = 'verticalSwing';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'CORONA_AC' AND s.code = 'econo';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '0', 0, 720, 1, '[]', 'min', '0 disables the timer.'
FROM protocols p, states s
WHERE p.code = 'CORONA_AC' AND s.code = 'onTimer';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '0', 0, 720, 1, '[]', 'min', '0 disables the timer.'
FROM protocols p, states s
WHERE p.code = 'CORONA_AC' AND s.code = 'offTimer';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'DAIKIN',
  'Daikin',
  'Infrared protocol documented for Daikin ARC433** remote, Daikin M Series A/C, Daikin FTXM-M A/C, Daikin ARC466A12 remote, Daikin ARC466A33 remote, Daikin ARC443A5 remote.',
  'stateful'
);

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'true', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN' AND s.code = 'power';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"heat"', NULL, NULL, NULL, '["auto","cool","dry","fan","heat"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN' AND s.code = 'mode';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '15', 10, 32, 0.5, '[]', '°C', NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN' AND s.code = 'temperature';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"quiet"', NULL, NULL, NULL, '["auto","minimum","low","medium","high","maximum","quiet"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN' AND s.code = 'fanSpeed';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN' AND s.code = 'verticalSwing';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN' AND s.code = 'horizontalSwing';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN' AND s.code = 'powerful';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN' AND s.code = 'quiet';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN' AND s.code = 'sensor';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN' AND s.code = 'econo';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN' AND s.code = 'comfort';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN' AND s.code = 'mold';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'true', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN' AND s.code = 'weeklyTimer';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '0', 0, 1439, 1, '[]', 'min', 'Minutes after midnight.'
FROM protocols p, states s
WHERE p.code = 'DAIKIN' AND s.code = 'clock';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, NULL, 1, 7, 1, '[]', NULL, '1 is Sunday and 7 is Saturday.'
FROM protocols p, states s
WHERE p.code = 'DAIKIN' AND s.code = 'currentDay';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, NULL, 0, 1439, 1, '[]', 'min', 'Minutes after midnight.'
FROM protocols p, states s
WHERE p.code = 'DAIKIN' AND s.code = 'onTimer';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, NULL, 0, 1439, 1, '[]', 'min', 'Minutes after midnight.'
FROM protocols p, states s
WHERE p.code = 'DAIKIN' AND s.code = 'offTimer';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN' AND s.code = 'onTimerEnabled';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN' AND s.code = 'offTimerEnabled';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'DAIKIN128',
  'Daikin 128',
  'Infrared protocol documented for Daikin 17 Series FTXB09AXVJU A/C, Daikin 17 Series FTXB12AXVJU A/C, Daikin 17 Series FTXB24AXVJU A/C, Daikin BRC52B63 remote.',
  'stateful'
);

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN128' AND s.code = 'powerToggle';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, NULL, NULL, NULL, NULL, '["auto","cool","dry","fan","heat"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN128' AND s.code = 'mode';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, NULL, 16, 30, 1, '[]', '°C', NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN128' AND s.code = 'temperature';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, NULL, NULL, NULL, NULL, '["auto","low","medium","high","quiet","powerful"]', NULL, 'Auto mode uses Auto fan instead of Quiet or Powerful.'
FROM protocols p, states s
WHERE p.code = 'DAIKIN128' AND s.code = 'fanSpeed';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN128' AND s.code = 'verticalSwing';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN128' AND s.code = 'sleep';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN128' AND s.code = 'quiet';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN128' AND s.code = 'powerful';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN128' AND s.code = 'econo';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"off"', NULL, NULL, NULL, '["off","ceiling","wall"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN128' AND s.code = 'lightToggle';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '0', 0, 1439, 1, '[]', 'min', 'Minutes after midnight.'
FROM protocols p, states s
WHERE p.code = 'DAIKIN128' AND s.code = 'clock';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '0', 0, 1410, 30, '[]', 'min', 'Minutes after midnight.'
FROM protocols p, states s
WHERE p.code = 'DAIKIN128' AND s.code = 'onTimer';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '0', 0, 1410, 30, '[]', 'min', 'Minutes after midnight.'
FROM protocols p, states s
WHERE p.code = 'DAIKIN128' AND s.code = 'offTimer';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN128' AND s.code = 'onTimerEnabled';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN128' AND s.code = 'offTimerEnabled';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'DAIKIN152',
  'Daikin 152',
  'Infrared protocol documented for Daikin ARC480A5 remote.',
  'stateful'
);

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN152' AND s.code = 'power';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"auto"', NULL, NULL, NULL, '["auto","cool","dry","fan","heat"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN152' AND s.code = 'mode';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, NULL, 10, 32, 1, '[]', '°C', 'Heat allows 10°C. Other adjustable modes use a minimum of 18°C. Dry starts at 18°C and Fan uses a special native value.'
FROM protocols p, states s
WHERE p.code = 'DAIKIN152' AND s.code = 'temperature';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, NULL, NULL, NULL, NULL, '["auto","minimum","low","medium","high","maximum","quiet"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN152' AND s.code = 'fanSpeed';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN152' AND s.code = 'verticalSwing';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN152' AND s.code = 'powerful';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN152' AND s.code = 'quiet';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN152' AND s.code = 'comfort';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN152' AND s.code = 'econo';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN152' AND s.code = 'sensor';
