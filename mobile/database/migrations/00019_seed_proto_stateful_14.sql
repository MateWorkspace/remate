INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'MITSUBISHI112',
  'Mitsubishi 112',
  'Infrared protocol documented for Mitsubishi Electric MSH-A24WV A/C, Mitsubishi Electric MUH-A24WV A/C, Mitsubishi Electric KPOA remote.',
  'stateful'
);

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'true', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'MITSUBISHI112' AND s.code = 'power';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '20', 16, 31, 1, '[]', '°C', NULL
FROM protocols p, states s
WHERE p.code = 'MITSUBISHI112' AND s.code = 'temperature';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"cool"', NULL, NULL, NULL, '["cool","dry","heat","auto"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'MITSUBISHI112' AND s.code = 'mode';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"high"', NULL, NULL, NULL, '["quiet","low","medium","high"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'MITSUBISHI112' AND s.code = 'fanSpeed';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"high"', NULL, NULL, NULL, '["highest","high","middle","low","lowest","auto"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'MITSUBISHI112' AND s.code = 'verticalSwing';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"auto"', NULL, NULL, NULL, '["leftmost","left","middle","right","rightmost","wide","auto"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'MITSUBISHI112' AND s.code = 'horizontalSwing';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'MITSUBISHI136',
  'Mitsubishi 136',
  'Infrared protocol documented for Mitsubishi Electric PEAD-RP71JAA Ducted A/C, Mitsubishi Electric 001CP T7WE10714 remote, Mitsubishi Electric PAR-FA32MA remote.',
  'stateful'
);

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'true', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'MITSUBISHI136' AND s.code = 'power';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '28', 17, 30, 1, '[]', '°C', NULL
FROM protocols p, states s
WHERE p.code = 'MITSUBISHI136' AND s.code = 'temperature';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"heat"', NULL, NULL, NULL, '["auto","cool","dry","fan","heat"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'MITSUBISHI136' AND s.code = 'mode';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"high"', NULL, NULL, NULL, '["quiet","low","medium","high"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'MITSUBISHI136' AND s.code = 'fanSpeed';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"auto"', NULL, NULL, NULL, '["lowest","low","high","highest","auto"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'MITSUBISHI136' AND s.code = 'verticalSwing';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'MITSUBISHI_AC',
  'Mitsubishi A/C',
  'Infrared protocol documented for Mitsubishi Electric MLZ-RX5017AS A/C, Mitsubishi Electric SG153/M21EDF426 remote, Mitsubishi Electric MSZ-GV2519 A/C, Mitsubishi Electric RH151/M21ED6426 remote, Mitsubishi Electric MSZ-SF25VE3 A/C, Mitsubishi Electric SG15D remote, Mitsubishi Electric MSZ-ZW4017S A/C, Mitsubishi Electric MSZ-FHnnVE A/C, Mitsubishi Electric RH151 remote.',
  'stateful'
);

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'true', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'MITSUBISHI_AC' AND s.code = 'power';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '22', 16, 31, 0.5, '[]', '°C', NULL
FROM protocols p, states s
WHERE p.code = 'MITSUBISHI_AC' AND s.code = 'temperature';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"heat"', NULL, NULL, NULL, '["auto","cool","dry","fan","heat"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'MITSUBISHI_AC' AND s.code = 'mode';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"quiet"', NULL, NULL, NULL, '["auto","1","2","3","4","quiet"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'MITSUBISHI_AC' AND s.code = 'fanSpeed';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"auto"', NULL, NULL, NULL, '["auto","1","2","3","4","5","6","swing"]', NULL, 'The native Vane setter accepts positions 0 through 7.'
FROM protocols p, states s
WHERE p.code = 'MITSUBISHI_AC' AND s.code = 'verticalSwing';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"middle"', NULL, NULL, NULL, '["leftmost","left","middle","right","rightmost","wide","auto"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'MITSUBISHI_AC' AND s.code = 'horizontalSwing';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '1030', 0, 1430, 10, '[]', 'min', 'Minutes since midnight.'
FROM protocols p, states s
WHERE p.code = 'MITSUBISHI_AC' AND s.code = 'clock';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '0', 0, 1430, 10, '[]', 'min', 'Minutes since midnight.'
FROM protocols p, states s
WHERE p.code = 'MITSUBISHI_AC' AND s.code = 'onTimer';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '0', 0, 1430, 10, '[]', 'min', 'Minutes since midnight.'
FROM protocols p, states s
WHERE p.code = 'MITSUBISHI_AC' AND s.code = 'offTimer';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"Off"', NULL, NULL, NULL, '["Off","On timer","Off timer","On and off timers"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'MITSUBISHI_AC' AND s.code = 'timerMode';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'MITSUBISHI_AC' AND s.code = 'weeklyTimer';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'MITSUBISHI_AC' AND s.code = 'iSee';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'MITSUBISHI_AC' AND s.code = 'econo';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'MITSUBISHI_AC' AND s.code = 'absenceDetection';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'MITSUBISHI_AC' AND s.code = 'heat10C';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'MITSUBISHI_AC' AND s.code = 'naturalFlow';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'MITSUBISHI_HEAVY_152',
  'Mitsubishi Heavy 152',
  'The bundled IRremoteESP8266 library identifies this format as MITSUBISHI_HEAVY_152.',
  'stateful'
);

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'MITSUBISHI_HEAVY_152' AND s.code = 'power';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '17', 17, 31, 1, '[]', '°C', NULL
FROM protocols p, states s
WHERE p.code = 'MITSUBISHI_HEAVY_152' AND s.code = 'temperature';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"auto"', NULL, NULL, NULL, '["auto","cool","dry","fan","heat"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'MITSUBISHI_HEAVY_152' AND s.code = 'mode';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"auto"', NULL, NULL, NULL, '["auto","low","medium","high","maximum","turbo","economy"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'MITSUBISHI_HEAVY_152' AND s.code = 'fanSpeed';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"auto"', NULL, NULL, NULL, '["off","auto","highest","high","middle","low","lowest"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'MITSUBISHI_HEAVY_152' AND s.code = 'verticalSwing';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"auto"', NULL, NULL, NULL, '["off","auto","leftmost","left","middle","right","rightmost","sweep right to left","sweep left to right"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'MITSUBISHI_HEAVY_152' AND s.code = 'horizontalSwing';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'MITSUBISHI_HEAVY_152' AND s.code = 'turbo';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'MITSUBISHI_HEAVY_152' AND s.code = 'econo';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'MITSUBISHI_HEAVY_152' AND s.code = 'threeDimensionalSwing';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'MITSUBISHI_HEAVY_152' AND s.code = 'clean';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'MITSUBISHI_HEAVY_152' AND s.code = 'silent';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'MITSUBISHI_HEAVY_152' AND s.code = 'night';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'MITSUBISHI_HEAVY_152' AND s.code = 'filter';
