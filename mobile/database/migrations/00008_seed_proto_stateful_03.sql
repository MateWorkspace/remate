INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'CARRIER_AC64',
  'Carrier A/C 64',
  'The bundled IRremoteESP8266 library identifies this format as CARRIER_AC64.',
  'stateful'
);

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'CARRIER_AC64' AND s.code = 'power';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '28', 16, 30, 1, '[]', '°C', NULL
FROM protocols p, states s
WHERE p.code = 'CARRIER_AC64' AND s.code = 'temperature';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"cool"', NULL, NULL, NULL, '["heat","cool","fan"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'CARRIER_AC64' AND s.code = 'mode';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"auto"', NULL, NULL, NULL, '["auto","low","medium","high"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'CARRIER_AC64' AND s.code = 'fanSpeed';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'true', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'CARRIER_AC64' AND s.code = 'verticalSwing';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'CARRIER_AC64' AND s.code = 'sleep';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '0', 0, 540, 60, '[]', 'min', '0 disables the timer. Activating on timer cancels off timer and sleep.'
FROM protocols p, states s
WHERE p.code = 'CARRIER_AC64' AND s.code = 'onTimer';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '0', 0, 540, 60, '[]', 'min', '0 disables the timer. Activating off timer cancels on timer.'
FROM protocols p, states s
WHERE p.code = 'CARRIER_AC64' AND s.code = 'offTimer';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'CARRIER_AC84',
  'Carrier A/C 84',
  'Infrared protocol documented for Carrier 3021203 RR03-S-Remote, Carrier 342WM100CT A/C. Provisional. The library handles the payload as an A/C state buffer. The operating fields are unverified.',
  'stateful'
);

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'COOLIX',
  'Coolix',
  'The bundled IRremoteESP8266 library identifies this format as COOLIX. Normal A/C frames carry operating settings. The dedicated off and toggle commands carry partial updates.',
  'stateful'
);

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'COOLIX' AND s.code = 'power';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"auto"', NULL, NULL, NULL, '["auto","cool","dry","fan","heat"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'COOLIX' AND s.code = 'mode';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '25', 17, 30, 1, '[]', '°C', NULL
FROM protocols p, states s
WHERE p.code = 'COOLIX' AND s.code = 'temperature';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"auto"', NULL, NULL, NULL, '["auto","low","medium","high","fixed","zonefollow"]', NULL, 'Auto and Dry use a different native auto code.'
FROM protocols p, states s
WHERE p.code = 'COOLIX' AND s.code = 'fanSpeed';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'COOLIX' AND s.code = 'zoneFollow';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'COOLIX' AND s.code = 'turbo';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'COOLIX' AND s.code = 'light';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'COOLIX' AND s.code = 'clean';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'COOLIX' AND s.code = 'sleep';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'COOLIX' AND s.code = 'verticalSwing';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, NULL, 0, 30, 1, '[]', '°C', 'Setting the sensor temperature enables Zone Follow.'
FROM protocols p, states s
WHERE p.code = 'COOLIX' AND s.code = 'sensorTemperature';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'COOLIX' AND b.code = 'powerOff';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'COOLIX' AND b.code = 'swingToggle';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'COOLIX' AND b.code = 'verticalSwingStep';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'COOLIX' AND b.code = 'sleepToggle';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'COOLIX' AND b.code = 'turboToggle';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'COOLIX' AND b.code = 'displayLightToggle';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'COOLIX' AND b.code = 'cleanToggle';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'COOLIX48',
  'Coolix 48',
  'The bundled IRremoteESP8266 library identifies this format as COOLIX48. The Fahrenheit A/C frames carry operating settings, including the requested temperature.',
  'stateful'
);

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'COOLIX48' AND s.code = 'power';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"auto"', NULL, NULL, NULL, '["auto","cool","dry","fan","heat"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'COOLIX48' AND s.code = 'mode';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '25', 17, 30, 1, '[]', '°C', 'Coolix48 also represents native 63–86°F setpoints.'
FROM protocols p, states s
WHERE p.code = 'COOLIX48' AND s.code = 'temperature';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"auto"', NULL, NULL, NULL, '["auto","low","medium","high","fixed","zonefollow"]', NULL, 'Auto and Dry use a different native auto code.'
FROM protocols p, states s
WHERE p.code = 'COOLIX48' AND s.code = 'fanSpeed';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'COOLIX48' AND s.code = 'zoneFollow';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'COOLIX48' AND s.code = 'turbo';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'COOLIX48' AND s.code = 'light';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'COOLIX48' AND s.code = 'clean';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'COOLIX48' AND s.code = 'sleep';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'COOLIX48' AND s.code = 'verticalSwing';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, NULL, 0, 30, 1, '[]', '°C', 'Setting the sensor temperature enables Zone Follow.'
FROM protocols p, states s
WHERE p.code = 'COOLIX48' AND s.code = 'sensorTemperature';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"celsius"', NULL, NULL, NULL, '["celsius","fahrenheit"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'COOLIX48' AND s.code = 'temperatureUnit';
