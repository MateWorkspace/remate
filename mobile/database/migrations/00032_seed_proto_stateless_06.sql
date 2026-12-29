INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'PIONEER',
  'Pioneer',
  'Infrared protocol documented for Pioneer AV Receivers, Pioneer VSX-324 AV Receiver, Pioneer AXD7690 Remote.',
  'stateless'
);

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'PIONEER' AND b.code = 'spotify';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'PIONEER' AND b.code = 'source';

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'PIONEER' AND b.code = 'powerToggle';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'RCMM',
  'RC-MM',
  'Infrared protocol documented for Microsoft XBOX 360.',
  'stateless'
);

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'SAMSUNG',
  'Samsung 32-bit',
  'The SAMSUNG protocol is a stateless pulse-distance code used by Samsung TVs.',
  'stateless'
);

INSERT INTO protocol_button (protocol_id, button_id)
SELECT p.id, b.id
FROM protocols p, buttons b
WHERE p.code = 'SAMSUNG' AND b.code = 'powerOn';

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'SAMSUNG36',
  'Samsung 36-bit',
  'IRremoteESP8266 SAMSUNG36 is a stateless two-block command encoding used by Samsung AH59-02692E and AK59-00167A remotes and the HW-J551 soundbar.',
  'stateless'
);

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'SAMSUNG48',
  'Samsung48',
  'Samsung48 extends Samsung pulse-distance signaling to a 48-bit payload with a 16-bit address and two command bytes accompanied by complements.',
  'stateless'
);

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'SAMSUNGLG',
  'SamsungLG',
  'SamsungLG uses a Samsung32-style command frame with a short hold repeat.',
  'stateless'
);

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'SANYO',
  'Sanyo',
  'The bundled legacy Sanyo decoder is commented out as unreliable. Provisional for the legacy button and repeat decoder. The bundled implementation is disabled and the wire format is unverified.',
  'stateless'
);

INSERT INTO protocols (code, name, description, statefulness)
VALUES (
  'SANYO_LC7461',
  'Sanyo LC7461',
  'Infrared protocol documented for Sanyo LC7461 transmitter IC.',
  'stateless'
);
