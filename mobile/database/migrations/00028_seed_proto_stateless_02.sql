INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'DENON',
  'Denon',
  'Infrared protocol documented for Denon AVR-3801 A/V receiver as a probable match.',
  'stateless'
);

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'DENON' AND b.code = 'powerOn';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'DENON' AND b.code = 'ecoModeAuto';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'DISH',
  'DISH',
  'Infrared protocol documented for DISH NETWORK echostar 301.',
  'stateless'
);

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'DOSHISHA',
  'Doshisha',
  'Infrared protocol documented for Doshisha CZ-S32D LED Light, Doshisha CZ-S38D LED Light, Doshisha CZ-S50D LED Light, Doshisha RCZ01 remote.',
  'stateless'
);

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'DOSHISHA' AND b.code = 'switchChannel';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'DOSHISHA' AND b.code = 'timer60Minutes';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'DOSHISHA' AND b.code = 'timer30Minutes';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'DOSHISHA' AND b.code = 'lightOff';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'DOSHISHA' AND b.code = 'lightLevelDown';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'DOSHISHA' AND b.code = 'lightLevelUp';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'DOSHISHA' AND b.code = 'lightLevel1';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'DOSHISHA' AND b.code = 'lightLevel2';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'DOSHISHA' AND b.code = 'lightLevel3';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'DOSHISHA' AND b.code = 'lightLevel4';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'DOSHISHA' AND b.code = 'lightOn';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'DOSHISHA' AND b.code = 'nightLight';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'DOSHISHA' AND b.code = 'channel2LightLevel1';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'DOSHISHA' AND b.code = 'channel2LightOff';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'DOSHISHA' AND b.code = 'channel1LightOff';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'ELITESCREENS',
  'Elite Screens',
  'Infrared protocol documented for Elite Screens Spectrum series, Elite Screens VMAX2 / VMAX2 Plus series, Elite Screens VMAX Plus4 series, Elite Screens Home2 / Home3 series, Elite Screens CineTension2 / CineTension3 series, Elite Screens ZSP-IR-B / ZSP-IR-W remote, Lumene Screens Embassy.',
  'stateless'
);

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'EPSON',
  'Epson',
  'Infrared protocol documented for Epson EN-TW9100W Projector, Epson VS230 Projector, Epson VS330 Projector, Epson EX3220 Projector, Epson EX5220 Projector, Epson EX5230 Projector, Epson EX6220 Projector, Epson EX7220 Projector.',
  'stateless'
);

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'FAST',
  'FAST',
  'Arduino-IRremote describes FAST as a proprietary JVC-derived protocol with a shorter header, a complemented command byte and no address.',
  'stateless'
);

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'GICABLE',
  'GI Cable',
  'Infrared protocol documented for G.I. Cable XRC-200 remote.',
  'stateless'
);

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'GICABLE' AND b.code = 'ok';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'GICABLE' AND b.code = 'left';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'GICABLE' AND b.code = 'digit0';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'GORENJE',
  'Gorenje',
  'Infrared protocol documented for Gorenje DKF 2600 MWT Cooker Hood. Provisional for the documented raw command replay. The cooker hood payload fields are unverified.',
  'stateless'
);

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'GORENJE' AND b.code = 'power';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'GORENJE' AND b.code = 'fanSpeedDown';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'GORENJE' AND b.code = 'fanSpeedUp';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'GORENJE' AND b.code = 'lightToggle';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'GORENJE' AND b.code = 'lightDown';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'GORENJE' AND b.code = 'lightUp';
