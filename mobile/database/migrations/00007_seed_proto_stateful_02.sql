INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'ARRIS',
  'Arris',
  'Infrared protocol documented for Arris VIP1113M Set-top box, Arris 120A V1.0 A18 remote. A command uses distinct button-press and button-release messages. Track the button lifecycle when sending them.',
  'stateful'
);

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, NULL, NULL, NULL, NULL, '[]', NULL, 'False represents a press; true represents a release.'
FROM protocols p, states s
WHERE p.code = 'ARRIS' AND s.code = 'buttonReleased';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'BLUESTARHEAVY',
  'Blue Star Heavy',
  'Infrared protocol documented for Bluestar D716LXM0535A2400313 (Remote). Provisional. The library groups this captured A/C payload with its state-buffer formats. The operating fields are unverified.',
  'stateful'
);

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'BOSCH144',
  'Bosch 144',
  'Infrared protocol documented for Bosch CL3000i-Set 26 E A/C, Bosch RG10A(G2S)BGEF remote, Durastar RG10R(M2S)/BGEFU1 remote.',
  'stateful'
);

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'true', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'BOSCH144' AND s.code = 'power';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '25', 16, 30, 1, '[]', '°C', 'Alternate Fahrenheit range is 60–86 °F.'
FROM protocols p, states s
WHERE p.code = 'BOSCH144' AND s.code = 'temperature';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"auto"', NULL, NULL, NULL, '["auto","cool","dry","fan","heat"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'BOSCH144' AND s.code = 'mode';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, NULL, NULL, NULL, NULL, '["auto","20%","40%","60%","80%","100%"]', NULL, 'The reset template has native fan value 50. The header does not give that value a label.'
FROM protocols p, states s
WHERE p.code = 'BOSCH144' AND s.code = 'fanSpeed';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'BOSCH144' AND s.code = 'quiet';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"Celsius"', NULL, NULL, NULL, '["Celsius","Fahrenheit"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'BOSCH144' AND s.code = 'temperatureUnit';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'BOSCH144' AND b.code = 'powerOff';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'CARRIER_AC128',
  'Carrier A/C 128',
  'Infrared protocol documented for Carrier 40GKX0E2006 remote. Provisional. The library handles the payload as an A/C state buffer. The operating fields are unverified.',
  'stateful'
);
