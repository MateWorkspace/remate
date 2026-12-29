INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'DAIKIN160',
  'Daikin 160',
  'Infrared protocol documented for Daikin ARC423A5 remote.',
  'stateful'
);

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN160' AND s.code = 'power';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"cool"', NULL, NULL, NULL, '["auto","cool","dry","fan","heat"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN160' AND s.code = 'mode';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '25', 10, 32, 1, '[]', '°C', NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN160' AND s.code = 'temperature';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"auto"', NULL, NULL, NULL, '["auto","minimum","low","medium","high","maximum","quiet"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN160' AND s.code = 'fanSpeed';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"lowest"', NULL, NULL, NULL, '["highest","high","middle","low","lowest","auto"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN160' AND s.code = 'verticalSwing';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'DAIKIN176',
  'Daikin 176',
  'Infrared protocol documented for Daikin BRC4C153 remote, Daikin FFQ35B8V1B A/C, Daikin BRC4C151 remote.',
  'stateful'
);

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN176' AND s.code = 'power';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"cool"', NULL, NULL, NULL, '["auto","cool","dry","fan","heat"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN176' AND s.code = 'mode';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, NULL, 10, 32, 1, '[]', '°C', 'Dry and Fan transmit a fixed 17°C.'
FROM protocols p, states s
WHERE p.code = 'DAIKIN176' AND s.code = 'temperature';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"minimum"', NULL, NULL, NULL, '["minimum","maximum"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN176' AND s.code = 'fanSpeed';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"off"', NULL, NULL, NULL, '["off","auto"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN176' AND s.code = 'horizontalSwing';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '0', 0, 1, 1, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN176' AND s.code = 'remoteId';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'DAIKIN2',
  'Daikin 2',
  'Infrared protocol documented for Daikin ARC477A1 remote, Daikin FTXZ25NV1B A/C, Daikin FTXZ35NV1B A/C, Daikin FTXZ50NV1B A/C.',
  'stateful'
);

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN2' AND s.code = 'power';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"auto"', NULL, NULL, NULL, '["auto","cool","dry","fan","heat"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN2' AND s.code = 'mode';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, NULL, 10, 32, 1, '[]', '°C', 'Cool mode has an 18°C minimum. Humidification fixes the setpoint at 32°C.'
FROM protocols p, states s
WHERE p.code = 'DAIKIN2' AND s.code = 'temperature';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"auto"', NULL, NULL, NULL, '["auto","minimum","low","medium","high","maximum","quiet"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN2' AND s.code = 'fanSpeed';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, NULL, NULL, NULL, NULL, '["highest","high","uppermiddle","lowermiddle","low","lowest","breeze","circulate","off","auto"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN2' AND s.code = 'verticalSwing';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"auto"', NULL, NULL, NULL, '["wide","fullleft","left","middle","right","fullright","auto","off"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN2' AND s.code = 'horizontalSwing';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '0', 0, 1439, 1, '[]', 'min', 'Minutes after midnight.'
FROM protocols p, states s
WHERE p.code = 'DAIKIN2' AND s.code = 'clock';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, NULL, 0, 1439, 1, '[]', 'min', 'Minutes after midnight. Shares its time field with Sleep Timer.'
FROM protocols p, states s
WHERE p.code = 'DAIKIN2' AND s.code = 'onTimer';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, NULL, 0, 1439, 1, '[]', 'min', 'Minutes after midnight.'
FROM protocols p, states s
WHERE p.code = 'DAIKIN2' AND s.code = 'offTimer';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, NULL, 0, 1439, 1, '[]', 'min', 'Shares its time field with On Timer.'
FROM protocols p, states s
WHERE p.code = 'DAIKIN2' AND s.code = 'sleepTimer';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN2' AND s.code = 'onTimerEnabled';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN2' AND s.code = 'offTimerEnabled';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN2' AND s.code = 'sleepTimerEnabled';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN2' AND s.code = 'freshAir';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN2' AND s.code = 'freshAirHigh';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN2' AND s.code = 'mold';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN2' AND s.code = 'clean';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN2' AND s.code = 'eyeAuto';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN2' AND s.code = 'powerful';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN2' AND s.code = 'quiet';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN2' AND s.code = 'eye';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN2' AND s.code = 'econo';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN2' AND s.code = 'purify';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '0', NULL, NULL, NULL, '[0,40,45,50,55,60,255]', '%', '0 disables and 255 selects Auto. Heat permits 40, 45 and 50. Dry permits 50, 55 and 60.'
FROM protocols p, states s
WHERE p.code = 'DAIKIN2' AND s.code = 'humidity';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"off"', NULL, NULL, NULL, '["bright","dim","off"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN2' AND s.code = 'light';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"quiet"', NULL, NULL, NULL, '["quiet","loud","off"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'DAIKIN2' AND s.code = 'beep';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'DAIKIN200',
  'Daikin 200',
  'Infrared protocol documented for Daikin BRC4M150W16 remote.',
  'stateful'
);
