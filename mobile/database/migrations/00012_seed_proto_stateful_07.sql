INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'ECOCLIM',
  'EcoClim',
  'Infrared protocol documented for EcoClim HYSFR-P348 remote, EcoClim ZC200DPO A/C.',
  'stateful'
);

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'ECOCLIM' AND s.code = 'power';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '11', 5, 36, 1, '[]', '°C', NULL
FROM protocols p, states s
WHERE p.code = 'ECOCLIM' AND s.code = 'temperature';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"auto"', NULL, NULL, NULL, '["auto","cool","dry","fan","heat","sleep"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'ECOCLIM' AND s.code = 'mode';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"auto"', NULL, NULL, NULL, '["auto","low","medium","high"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'ECOCLIM' AND s.code = 'fanSpeed';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '22', 5, 36, 1, '[]', '°C', NULL
FROM protocols p, states s
WHERE p.code = 'ECOCLIM' AND s.code = 'sensorTemperature';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '0', 0, 1439, 1, '[]', 'min', 'Minutes since midnight.'
FROM protocols p, states s
WHERE p.code = 'ECOCLIM' AND s.code = 'clock';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '0', 0, 1430, 10, '[]', 'min', 'Minutes since midnight.'
FROM protocols p, states s
WHERE p.code = 'ECOCLIM' AND s.code = 'onTimer';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '0', 0, 1430, 10, '[]', 'min', 'Minutes since midnight.'
FROM protocols p, states s
WHERE p.code = 'ECOCLIM' AND s.code = 'offTimer';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'ELECTRA_AC',
  'Electra A/C',
  'Infrared protocol documented for AUX KFR-35GW/BpNFW=3 A/C, AUX YKR-T/011 remote, Electra Classic INV 17 / AXW12DCS A/C, Electra YKR-M/003E remote, Frigidaire FGPC102AB1 A/C, Subtropic SUB-07HN1_18Y A/C, Subtropic YKR-H/102E remote, Centek SCT-65Q09 A/C, Centek YKR-P/002E remote, AEG Chillflex Pro AXP26U338CW A/C, Electrolux YKR-H/531E A/C.',
  'stateful'
);

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'ELECTRA_AC' AND s.code = 'power';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, NULL, 16, 32, 1, '[]', '°C', 'The constructor provides an unconfigured native value below the supported setpoint range.'
FROM protocols p, states s
WHERE p.code = 'ELECTRA_AC' AND s.code = 'temperature';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"auto"', NULL, NULL, NULL, '["auto","cool","dry","fan","heat"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'ELECTRA_AC' AND s.code = 'mode';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, NULL, NULL, NULL, NULL, '["auto","low","medium","high"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'ELECTRA_AC' AND s.code = 'fanSpeed';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'true', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'ELECTRA_AC' AND s.code = 'verticalSwing';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'true', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'ELECTRA_AC' AND s.code = 'horizontalSwing';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'ELECTRA_AC' AND s.code = 'turbo';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'ELECTRA_AC' AND s.code = 'quiet';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'ELECTRA_AC' AND s.code = 'clean';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'ELECTRA_AC' AND s.code = 'lightToggle';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'ELECTRA_AC' AND s.code = 'iFeel';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'ELECTRA_AC' AND s.code = 'sensorUpdate';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, NULL, 0, 50, 1, '[]', '°C', NULL
FROM protocols p, states s
WHERE p.code = 'ELECTRA_AC' AND s.code = 'sensorTemperature';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'EUROM',
  'Eurom',
  'Infrared protocol documented for Eurom Polar 16CH.',
  'stateful'
);

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'EUROM' AND s.code = 'power';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '23', 16, 32, 1, '[]', '°C', 'Alternate Fahrenheit range is 61–90 °F.'
FROM protocols p, states s
WHERE p.code = 'EUROM' AND s.code = 'temperature';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"cool"', NULL, NULL, NULL, '["cool","dry","fan","heat"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'EUROM' AND s.code = 'mode';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"low"', NULL, NULL, NULL, '["low","medium","high"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'EUROM' AND s.code = 'fanSpeed';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'EUROM' AND s.code = 'verticalSwing';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'EUROM' AND s.code = 'sleep';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '0', 0, 1440, 60, '[]', 'min', '0 disables the timer.'
FROM protocols p, states s
WHERE p.code = 'EUROM' AND s.code = 'onTimer';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '0', 0, 1440, 60, '[]', 'min', '0 disables the timer.'
FROM protocols p, states s
WHERE p.code = 'EUROM' AND s.code = 'offTimer';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"Celsius"', NULL, NULL, NULL, '["Celsius","Fahrenheit"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'EUROM' AND s.code = 'temperatureUnit';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'FUJITSU_AC',
  'Fujitsu A/C',
  'Infrared protocol documented for Fujitsu AR-RAH2E remote (ARRAH2E), Fujitsu ASYG30LFCA A/C (ARRAH2E), Fujitsu General AR-RCE1E remote (ARRAH2E), Fujitsu General ASHG09LLCA A/C (ARRAH2E), Fujitsu General AOHG09LLC A/C (ARRAH2E), Fujitsu AR-DB1 remote (ARDB1), Fujitsu AST9RSGCW A/C (ARDB1), Fujitsu AR-REB1E remote (ARREB1E), Fujitsu ASYG7LMCA A/C (ARREB1E), Fujitsu AR-RAE1E remote (ARRAH2E), Fujitsu AGTV14LAC A/C (ARRAH2E), Fujitsu AR-RAC1E remote (ARRAH2E), Fujitsu ASTB09LBC A/C (ARRY4), Fujitsu AR-RY4 remote (ARRY4), Fujitsu General AR-JW2 remote (ARJW2), Fujitsu AR-DL10 remote (ARDB1), Fujitsu ASU30C1 A/C (ARDB1), Fujitsu AR-RAH1U remote (ARREB1E), Fujitsu AR-RAH2U remote (ARRAH2E), Fujitsu ASU12RLF A/C (ARREB1E), Fujitsu AR-REW4E remote (ARREW4E), Fujitsu ASYG09KETA-B A/C (ARREW4E), Fujitsu AR-REB4E remote (ARREB1E), Fujitsu ASTG09K A/C (ARREW4E), Fujitsu ASTG18K A/C (ARREW4E), Fujitsu AR-REW1E remote (ARREW4E), Fujitsu AR-REG1U remote (ARRAH2E), OGeneral AR-RCL1E remote (ARRAH2E), Fujitsu General AR-JW17 remote (ARDB1), Fujitsu General AR-JW19 remote (ARDB1). The normal settings frame and shorter dedicated action frames share the protocol.',
  'stateful'
);

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'true', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'FUJITSU_AC' AND s.code = 'power';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"cool"', NULL, NULL, NULL, '["auto","cool","dry","fan","heat"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'FUJITSU_AC' AND s.code = 'mode';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '24', 16, 30, 0.25, '[]', '°C', 'ARREW4E uses half-degree Celsius, or 60–88°F in one-degree steps.'
FROM protocols p, states s
WHERE p.code = 'FUJITSU_AC' AND s.code = 'temperature';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"celsius"', NULL, NULL, NULL, '["celsius","fahrenheit"]', NULL, 'Fahrenheit is native only on ARREW4E.'
FROM protocols p, states s
WHERE p.code = 'FUJITSU_AC' AND s.code = 'temperatureUnit';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"high"', NULL, NULL, NULL, '["auto","high","medium","low","quiet"]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'FUJITSU_AC' AND s.code = 'fanSpeed';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"both"', NULL, NULL, NULL, '["off","vertical","horizontal","both"]', NULL, 'Available axes depend on the remote model.'
FROM protocols p, states s
WHERE p.code = 'FUJITSU_AC' AND s.code = 'swing';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '0', 0, 720, 1, '[]', 'min', NULL
FROM protocols p, states s
WHERE p.code = 'FUJITSU_AC' AND s.code = 'onTimer';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '0', 0, 720, 1, '[]', 'min', NULL
FROM protocols p, states s
WHERE p.code = 'FUJITSU_AC' AND s.code = 'offTimer';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '0', 0, 720, 1, '[]', 'min', NULL
FROM protocols p, states s
WHERE p.code = 'FUJITSU_AC' AND s.code = 'sleepTimer';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, '"off"', NULL, NULL, NULL, '["off","sleep","offTimer","onTimer"]', NULL, 'Timer support varies by model.'
FROM protocols p, states s
WHERE p.code = 'FUJITSU_AC' AND s.code = 'timerType';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'FUJITSU_AC' AND s.code = 'clean';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'FUJITSU_AC' AND s.code = 'filter';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'FUJITSU_AC' AND s.code = 'outsideQuiet';

INSERT INTO protocol_state (protocol_id, state_id, default_value, minimum, maximum, step, options, unit, note)
SELECT p.id, s.id, 'false', NULL, NULL, NULL, '[]', NULL, NULL
FROM protocols p, states s
WHERE p.code = 'FUJITSU_AC' AND s.code = 'heat10C';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'FUJITSU_AC' AND b.code = 'powerOff';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'FUJITSU_AC' AND b.code = 'econo';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'FUJITSU_AC' AND b.code = 'powerful';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'FUJITSU_AC' AND b.code = 'verticalSwingStep';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'FUJITSU_AC' AND b.code = 'verticalSwingToggle';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'FUJITSU_AC' AND b.code = 'horizontalSwingStep';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'FUJITSU_AC' AND b.code = 'horizontalSwingToggle';
