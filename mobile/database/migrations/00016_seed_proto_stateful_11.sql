INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'HITACHI_AC344',
  'Hitachi A/C 344',
  'Infrared protocol documented for Hitachi RAS-22NK A/C, Hitachi RF11T1 remote.',
  'stateful'
);

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'true', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'HITACHI_AC344' AND s.code = 'power';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '23', 16, 32, 1, '[]', '°C', NULL
FROM protocols p, states s
WHERE p.code = 'HITACHI_AC344' AND s.code = 'temperature';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"cool"', NULL, NULL, NULL, '["fan","cool","dry","heat"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'HITACHI_AC344' AND s.code = 'mode';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"auto"', NULL, NULL, NULL, '["minimum","low","medium","high","auto","maximum"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'HITACHI_AC344' AND s.code = 'fanSpeed';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'HITACHI_AC344' AND s.code = 'verticalSwing';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"middle"', NULL, NULL, NULL, '["auto","leftmost","left","middle","right","rightmost"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'HITACHI_AC344' AND s.code = 'horizontalSwing';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'HITACHI_AC424',
  'Hitachi A/C 424',
  'Infrared protocol documented for Hitachi RAR-8P2 remote, Hitachi RAS-AJ25H A/C.',
  'stateful'
);

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'true', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'HITACHI_AC424' AND s.code = 'power';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '23', 16, 32, 1, '[]', '°C', NULL
FROM protocols p, states s
WHERE p.code = 'HITACHI_AC424' AND s.code = 'temperature';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"cool"', NULL, NULL, NULL, '["fan","cool","dry","heat"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'HITACHI_AC424' AND s.code = 'mode';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"auto"', NULL, NULL, NULL, '["minimum","low","medium","high","auto","maximum"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'HITACHI_AC424' AND s.code = 'fanSpeed';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, 'The frame carries a swing-toggle action. False means the reset frame has no toggle request.'
FROM protocols p, states s
WHERE p.code = 'HITACHI_AC424' AND s.code = 'verticalSwing';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'KELON',
  'Kelon',
  'Infrared protocol documented for Kelon ON/OFF 9000-12000.',
  'stateful'
);

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, NULL, NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'KELON' AND s.code = 'power';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '18', 18, 32, 1, '[]', '°C', NULL
FROM protocols p, states s
WHERE p.code = 'KELON' AND s.code = 'temperature';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"heat"', NULL, NULL, NULL, '["auto","cool","dry","fan","heat"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'KELON' AND s.code = 'mode';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"auto"', NULL, NULL, NULL, '["auto","low","medium","high"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'KELON' AND s.code = 'fanSpeed';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'KELON' AND s.code = 'powerToggle';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, 'This variant exposes a swing-toggle command.'
FROM protocols p, states s
WHERE p.code = 'KELON' AND s.code = 'verticalSwing';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'KELON' AND s.code = 'sleep';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'KELON168',
  'Kelon 168',
  'Infrared protocol documented for Kelon DG11R2-01 remote, Kelon RCH-R0Y3 remote, Kelon AST-09UW4RVETG00A A/C, Hisense AST-09UW4RVETG00A A/C.',
  'stateful'
);

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'KELON168' AND s.code = 'power';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '23', 16, 32, 1, '[]', '°C', 'Temperature range depends on the configured remote model.'
FROM protocols p, states s
WHERE p.code = 'KELON168' AND s.code = 'temperature';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"heat"', NULL, NULL, NULL, '["auto","cool","dry","fan","heat"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'KELON168' AND s.code = 'mode';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"auto"', NULL, NULL, NULL, '["auto","minimum","low","medium","high","maximum"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'KELON168' AND s.code = 'fanSpeed';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, 'Power acts as a toggle on the supported remote.'
FROM protocols p, states s
WHERE p.code = 'KELON168' AND s.code = 'powerToggle';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'KELON168' AND s.code = 'verticalSwing';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'KELON168' AND s.code = 'sleep';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'KELON168' AND s.code = 'superMode';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'true', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'KELON168' AND s.code = 'light';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '0', 0, 1439, 1, '[]', 'min', 'Minutes since midnight.'
FROM protocols p, states s
WHERE p.code = 'KELON168' AND s.code = 'clock';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '0', 0, 1439, 1, '[]', 'min', 'Minutes since midnight.'
FROM protocols p, states s
WHERE p.code = 'KELON168' AND s.code = 'onTimer';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '0', 0, 1439, 1, '[]', 'min', 'Minutes since midnight.'
FROM protocols p, states s
WHERE p.code = 'KELON168' AND s.code = 'offTimer';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'KELON168' AND s.code = 'onTimerEnabled';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'KELON168' AND s.code = 'offTimerEnabled';
