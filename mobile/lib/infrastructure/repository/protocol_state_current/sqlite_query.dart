typedef SqlQuery = ({String sql, List<Object?> parameters});

SqlQuery buildUpdateProtocolStateCurrent(
  int protocolId,
  int stateId,
  String? value,
) => (
  sql:
      'UPDATE protocol_state SET current_value = ? '
      'WHERE protocol_id = ? AND state_id = ?',
  parameters: [value, protocolId, stateId],
);
