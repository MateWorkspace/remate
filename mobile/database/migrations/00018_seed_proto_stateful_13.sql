INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'MARANTZ',
  'Marantz RC5x',
  'Marantz RC5x adds a pause after the address and a six-bit command extension to the RC5-style biphase frame. Track the press toggle between separate presses and preserve it during full-frame repeats.',
  'stateful'
);

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, NULL, NULL, NULL, NULL, '[]', NULL, 'Invert once for each new send call. Full-frame repeats reuse that value. Arduino-IRremote starts its automatic toggle sequence at zero.'
FROM protocols p, states s
WHERE p.code = 'MARANTZ' AND s.code = 'pressToggle';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'METZ',
  'Metz',
  'Infrared protocol documented for Metz RM16 remote, Metz RM17 remote, Metz RM19 remote, Metz CH610 TV. The frame carries a toggle bit in addition to its address and command. The encoder takes the toggle value as a separate input.',
  'stateful'
);

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, NULL, NULL, NULL, NULL, '[]', NULL, 'The transmitter exposes the toggle as a separate encoder input.'
FROM protocols p, states s
WHERE p.code = 'METZ' AND s.code = 'pressToggle';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'MIDEA',
  'Midea',
  'Infrared protocol documented for Pioneer System RYBO12GMFILCAD A/C (12K BTU), Pioneer System RUBO18GMFILCAD A/C (18K BTU), Pioneer System WS012GMFI22HLD A/C (12K BTU), Pioneer System WS018GMFI22HLD A/C (12K BTU), Pioneer System UB018GMFILCFHD A/C (12K BTU), Pioneer System RG66B6(B)/BGEFU1 remote, Comfee MPD1-12CRN7 A/C, Kaysun Casual CF A/C, Keystone RG57H4(B)BGEF remote, MrCool RG57A6/BGEFU1 remote, Danby DAC080BGUWDB, Danby DAC100BGUWDB, Danby DAC120BGUWDB, Danby R09C/BCGE remote, Trotec TROTEC PAC 2100 X, Trotec TROTEC PAC 3900 X, Trotec RG57H(B)/BGE remote, Trotec RG57H3(B)/BGCEF-M remote, Lennox RG57A6/BGEFU1 remote, Lennox MWMA009S4-3P A/C, Lennox MWMA012S4-3P A/C, Lennox MCFA indoor split A/C, Lennox MCFB indoor split A/C, Lennox MMDA indoor split A/C, Lennox MMDB indoor split A/C, Lennox MWMA indoor split A/C, Lennox MWMB indoor split A/C, Lennox M22A indoor split A/C, Lennox M33A indoor split A/C, Lennox M33B indoor split A/C.',
  'stateful'
);

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'true', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'MIDEA' AND s.code = 'power';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"auto"', NULL, NULL, NULL, '["auto","cool","dry","fan","heat"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'MIDEA' AND s.code = 'mode';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '25', 17, 30, 1, '[]', '°C', 'The native Fahrenheit range is 62–86°F. The reset encodes 77°F.'
FROM protocols p, states s
WHERE p.code = 'MIDEA' AND s.code = 'temperature';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"fahrenheit"', NULL, NULL, NULL, '["celsius","fahrenheit"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'MIDEA' AND s.code = 'temperatureUnit';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"auto"', NULL, NULL, NULL, '["auto","low","medium","high"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'MIDEA' AND s.code = 'fanSpeed';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'MIDEA' AND s.code = 'sleep';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'MIDEA' AND s.code = 'quiet';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'MIDEA' AND s.code = 'sensorEnabled';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'MIDEA' AND s.code = 'verticalSwingToggle';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'MIDEA' AND s.code = 'econoToggle';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'MIDEA' AND s.code = 'lightToggle';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'MIDEA' AND s.code = 'turboToggle';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'MIDEA' AND s.code = 'cleanToggle';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'MIDEA' AND s.code = 'heat8CToggle';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, NULL, 0, 37, 1, '[]', '°C', 'The native Fahrenheit range is 32–99°F. The sensor field is shared with On Timer.'
FROM protocols p, states s
WHERE p.code = 'MIDEA' AND s.code = 'sensorTemperature';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '0', 0, 1440, 30, '[]', 'min', 'Zero disables. Setting this timer disables the sensor temperature.'
FROM protocols p, states s
WHERE p.code = 'MIDEA' AND s.code = 'onTimer';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '0', 0, 1440, 30, '[]', 'min', 'Zero disables.'
FROM protocols p, states s
WHERE p.code = 'MIDEA' AND s.code = 'offTimer';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'MIDEA' AND b.code = 'verticalSwingToggle';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'MIDEA' AND b.code = 'verticalSwingStep';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'MIDEA' AND b.code = 'ionizerToggle';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'MIDEA' AND b.code = 'econoToggle';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'MIDEA' AND b.code = 'displayLightToggle';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'MIDEA' AND b.code = 'turboToggle';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'MIDEA' AND b.code = 'selfCleanToggle';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'MIDEA' AND b.code = 'eightDegreeHeatToggle';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'MIDEA' AND b.code = 'quietOn';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'MIDEA' AND b.code = 'quietOff';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'MIRAGE',
  'Mirage',
  'Infrared protocol documented for Mirage VLU series A/C, Maxell MX-CH18CF A/C, Maxell KKG9A-C1 remote, Tronitechnik Reykir 9000 A/C, Tronitechnik KKG29A-C1 remote.',
  'stateful'
);

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'true', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'MIRAGE' AND s.code = 'power';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '16', 16, 32, 1, '[]', '°C', NULL
FROM protocols p, states s
WHERE p.code = 'MIRAGE' AND s.code = 'temperature';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"cool"', NULL, NULL, NULL, '["heat","cool","dry","auto","fan"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'MIRAGE' AND s.code = 'mode';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"auto"', NULL, NULL, NULL, '["auto","low","medium","high"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'MIRAGE' AND s.code = 'fanSpeed';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'MIRAGE' AND s.code = 'turbo';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'MIRAGE' AND s.code = 'sleep';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'MIRAGE' AND s.code = 'light';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"auto"', NULL, NULL, NULL, '["off","auto","highest","high","middle","low","lowest"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'MIRAGE' AND s.code = 'verticalSwing';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '0', 0, 1439, 1, '[]', 'min', 'Minutes since midnight.'
FROM protocols p, states s
WHERE p.code = 'MIRAGE' AND s.code = 'clock';
