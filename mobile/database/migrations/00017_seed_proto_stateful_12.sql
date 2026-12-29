INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'KELVINATOR',
  'Kelvinator',
  'Infrared protocol documented for Kelvinator YALIF Remote, Kelvinator KSV26CRC A/C, Kelvinator KSV26HRC A/C, Kelvinator KSV35CRC A/C, Kelvinator KSV35HRC A/C, Kelvinator KSV53HRC A/C, Kelvinator KSV62HRC A/C, Kelvinator KSV70CRC A/C, Kelvinator KSV70HRC A/C, Kelvinator KSV80HRC A/C, Gree YAPOF3 remote, Gree YAP0F8 remote, Sharp YB1FA remote, Sharp A5VEY A/C.',
  'stateful'
);

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'KELVINATOR' AND s.code = 'power';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '16', 16, 30, 1, '[]', '°C', 'Switching into Auto or Dry fixes the setpoint at 25 °C.'
FROM protocols p, states s
WHERE p.code = 'KELVINATOR' AND s.code = 'temperature';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"auto"', NULL, NULL, NULL, '["auto","cool","dry","fan","heat"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'KELVINATOR' AND s.code = 'mode';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"auto"', NULL, NULL, NULL, '["auto","1","2","3","4","5"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'KELVINATOR' AND s.code = 'fanSpeed';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'KELVINATOR' AND s.code = 'turbo';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'KELVINATOR' AND s.code = 'quiet';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'KELVINATOR' AND s.code = 'xFan';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'KELVINATOR' AND s.code = 'ion';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'KELVINATOR' AND s.code = 'light';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'KELVINATOR' AND s.code = 'horizontalSwing';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"off"', NULL, NULL, NULL, '["off","auto","highest","high","middle","low","lowest","lower sweep","middle sweep","upper sweep"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'KELVINATOR' AND s.code = 'verticalSwing';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'LEGOPF',
  'LEGO Power Functions',
  'Infrared protocol documented for LEGO Power Functions IR Receiver. The channel nibble can carry a toggle flag in addition to the mode and command. Preserve the applicable toggle state when building commands.',
  'stateful'
);

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, NULL, NULL, NULL, NULL, '[]', NULL, 'The channel nibble carries a toggle flag in modes that use it.'
FROM protocols p, states s
WHERE p.code = 'LEGOPF' AND s.code = 'pressToggle';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'LG',
  'LG',
  'IRremoteESP8266 LG supports 28-bit and 32-bit command framing. The LG A/C variant encodes settings and can issue swing actions. Ordinary LG remote commands are individually encoded.',
  'stateful'
);

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'LG' AND s.code = 'power';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, NULL, 16, 30, 1, '[]', '°C', NULL
FROM protocols p, states s
WHERE p.code = 'LG' AND s.code = 'temperature';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, NULL, NULL, NULL, NULL, '["auto","cool","dry","fan","heat"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'LG' AND s.code = 'mode';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, NULL, NULL, NULL, NULL, '["lowest","low","medium","maximum","auto"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'LG' AND s.code = 'fanSpeed';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'LG' AND b.code = 'powerOff';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'LG' AND b.code = 'verticalSwingToggle';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'LG2',
  'LG2',
  'IRremoteESP8266 LG2 is LG''s alternate 28-bit HVAC timing, with the state and integrity rules shared with [LG](0010_lg.md). The A/C frame carries settings. Some models send additional swing, vane, or display actions based on the previous state.',
  'stateful'
);

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'LG2' AND s.code = 'power';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, NULL, 16, 30, 1, '[]', '°C', NULL
FROM protocols p, states s
WHERE p.code = 'LG2' AND s.code = 'temperature';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, NULL, NULL, NULL, NULL, '["auto","cool","dry","fan","heat"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'LG2' AND s.code = 'mode';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, NULL, NULL, NULL, NULL, '["lowest","low","medium","high","maximum","auto"]', NULL, 'AKB74955603 uses an alternate Low code and a distinct High code.'
FROM protocols p, states s
WHERE p.code = 'LG2' AND s.code = 'fanSpeed';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"off"', NULL, NULL, NULL, '["off","lowest","low","middle","uppermiddle","high","highest","auto"]', NULL, 'Availability varies by remote model.'
FROM protocols p, states s
WHERE p.code = 'LG2' AND s.code = 'verticalSwing';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, 'AKB73757604 only.'
FROM protocols p, states s
WHERE p.code = 'LG2' AND s.code = 'horizontalSwing';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'true', NULL, NULL, NULL, '[]', NULL, 'AKB74955603 only.'
FROM protocols p, states s
WHERE p.code = 'LG2' AND s.code = 'display';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, NULL, NULL, NULL, NULL, '["lowest","low","middle","upperMiddle","high","highest"]', NULL, 'AKB73757604 supports four individually addressed vanes.'
FROM protocols p, states s
WHERE p.code = 'LG2' AND s.code = 'vanePosition';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'LG2' AND b.code = 'powerOff';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'LG2' AND b.code = 'displayLightToggle';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'LG2' AND b.code = 'verticalSwingLowest';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'LG2' AND b.code = 'verticalSwingLow';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'LG2' AND b.code = 'verticalSwingMiddle';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'LG2' AND b.code = 'verticalSwingUpperMiddle';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'LG2' AND b.code = 'verticalSwingHigh';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'LG2' AND b.code = 'verticalSwingHighest';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'LG2' AND b.code = 'verticalSwingAuto';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'LG2' AND b.code = 'verticalSwingOff';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'LG2' AND b.code = 'horizontalSwingAuto';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'LG2' AND b.code = 'horizontalSwingOff';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'LG2' AND b.code = 'setIndividualVerticalVanePosition';
