INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'RC5',
  'RC5',
  'Philips Standard RC-5 is a stateless command protocol using bi-phase encoding. Track the press toggle between separate presses and preserve it during a hold.',
  'stateful'
);

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, NULL, NULL, NULL, NULL, '[]', NULL, 'Invert once for each new press. Keep the same value across repeats of that press. Arduino-IRremote starts its automatic toggle sequence at zero.'
FROM protocols p, states s
WHERE p.code = 'RC5' AND s.code = 'pressToggle';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'RC5X',
  'RC5X',
  'Infrared protocol documented for Philips RC-5X. Track the RC5-family press toggle between separate presses and preserve it during a hold.',
  'stateful'
);

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, NULL, NULL, NULL, NULL, '[]', NULL, 'Invert once for each new press. Keep the same value across repeats of that press. Arduino-IRremote starts its automatic toggle sequence at zero.'
FROM protocols p, states s
WHERE p.code = 'RC5X' AND s.code = 'pressToggle';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'RC6',
  'RC6',
  'RC6 is a Philips bi-phase command family. Track the press toggle between separate presses and preserve it during a hold. Its position depends on the mode.',
  'stateful'
);

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, NULL, NULL, NULL, NULL, '[]', NULL, 'Invert once for each new press. Keep the same value across repeats of that press. Arduino-IRremote starts its automatic toggle sequence at zero.'
FROM protocols p, states s
WHERE p.code = 'RC6' AND s.code = 'pressToggle';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'RC6' AND b.code = 'powerOn';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'RC6A',
  'RC6A',
  'Arduino-IRremote names the long RC6 mode 110 frame RC6A. Track the press toggle between separate presses and preserve it during a hold.',
  'stateful'
);

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, NULL, NULL, NULL, NULL, '[]', NULL, 'Invert once for each new press. Keep the same value across repeats of that press.'
FROM protocols p, states s
WHERE p.code = 'RC6A' AND s.code = 'pressToggle';
