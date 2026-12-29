INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'RHOSS',
  'Rhoss',
  'Infrared protocol documented for Rhoss Idrowall MPCV 20-30-35-40.',
  'stateful'
);

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'RHOSS' AND s.code = 'power';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '21', 16, 30, 1, '[]', '°C', NULL
FROM protocols p, states s
WHERE p.code = 'RHOSS' AND s.code = 'temperature';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"cool"', NULL, NULL, NULL, '["auto","cool","dry","fan","heat"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'RHOSS' AND s.code = 'mode';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"auto"', NULL, NULL, NULL, '["auto","low","medium","high"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'RHOSS' AND s.code = 'fanSpeed';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'RHOSS' AND s.code = 'swing';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'SAMSUNG_AC',
  'Samsung A/C',
  'IRremoteESP8266''s SAMSUNG_AC HVAC family uses 14-byte standard and 21-byte extended frames. Normal and extended frames carry operating settings. The source also provides dedicated power actions.',
  'stateful'
);

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'true', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'SAMSUNG_AC' AND s.code = 'power';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '16', 16, 30, 1, '[]', '°C', NULL
FROM protocols p, states s
WHERE p.code = 'SAMSUNG_AC' AND s.code = 'temperature';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"cool"', NULL, NULL, NULL, '["auto","cool","dry","fan","heat"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'SAMSUNG_AC' AND s.code = 'mode';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"low"', NULL, NULL, NULL, '["auto","low","medium","high","turbo"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'SAMSUNG_AC' AND s.code = 'fanSpeed';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"off"', NULL, NULL, NULL, '["off","vertical","horizontal","both"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'SAMSUNG_AC' AND s.code = 'swing';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'true', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'SAMSUNG_AC' AND s.code = 'display';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'SAMSUNG_AC' AND s.code = 'quiet';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'SAMSUNG_AC' AND s.code = 'powerful';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'SAMSUNG_AC' AND s.code = 'breeze';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'SAMSUNG_AC' AND s.code = 'econo';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'SAMSUNG_AC' AND s.code = 'ion';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'SAMSUNG_AC' AND s.code = 'cleanToggle';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'SAMSUNG_AC' AND s.code = 'beepToggle';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'SAMSUNG_AC' AND s.code = 'sleepEnabled';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '0', 0, 1440, 10, '[]', 'min', 'Zero disables.'
FROM protocols p, states s
WHERE p.code = 'SAMSUNG_AC' AND s.code = 'onTimer';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '0', 0, 1440, 10, '[]', 'min', 'Zero disables. Sleep shares this timer.'
FROM protocols p, states s
WHERE p.code = 'SAMSUNG_AC' AND s.code = 'offTimer';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '0', 0, 1440, 10, '[]', 'min', 'Zero disables. Active Sleep cancels On Timer.'
FROM protocols p, states s
WHERE p.code = 'SAMSUNG_AC' AND s.code = 'sleepTimer';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'SAMSUNG_AC' AND b.code = 'powerOn';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'SAMSUNG_AC' AND b.code = 'powerOff';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'SAMSUNG_AC' AND b.code = 'beepToggle';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'SAMSUNG_AC' AND b.code = 'cleanToggle';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'SANYO_AC',
  'Sanyo A/C',
  'Infrared protocol documented for Sanyo SAP-K121AHA A/C, Sanyo RCS-2HS4E remote, Sanyo SAP-K242AH A/C, Sanyo RCS-2S4E remote.',
  'stateful'
);

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'SANYO_AC' AND s.code = 'power';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '21', 16, 30, 1, '[]', '°C', NULL
FROM protocols p, states s
WHERE p.code = 'SANYO_AC' AND s.code = 'temperature';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"heat"', NULL, NULL, NULL, '["auto","cool","dry","heat"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'SANYO_AC' AND s.code = 'mode';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"auto"', NULL, NULL, NULL, '["auto","low","medium","high"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'SANYO_AC' AND s.code = 'fanSpeed';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"upper middle"', NULL, NULL, NULL, '["auto","highest","high","upper middle","lower middle","low","lowest"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'SANYO_AC' AND s.code = 'verticalSwing';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'SANYO_AC' AND s.code = 'sleep';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '21', 16, 30, 1, '[]', '°C', NULL
FROM protocols p, states s
WHERE p.code = 'SANYO_AC' AND s.code = 'sensorTemperature';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '0', 0, 900, 60, '[]', 'min', '0 disables the timer.'
FROM protocols p, states s
WHERE p.code = 'SANYO_AC' AND s.code = 'offTimer';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'true', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'SANYO_AC' AND s.code = 'beep';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'true', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'SANYO_AC' AND s.code = 'iFeel';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'SANYO_AC152',
  'Sanyo A/C 152',
  'Infrared protocol documented for Sanyo RCS-4MHVPIS4EE remote, Sanyo SAP-KMRV124EHE A/C.',
  'stateful'
);
