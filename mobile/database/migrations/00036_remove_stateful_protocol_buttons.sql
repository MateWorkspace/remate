DELETE FROM protocol_button
WHERE protocol_id IN (
  SELECT id FROM protocols WHERE statefulness = 'stateful'
);
