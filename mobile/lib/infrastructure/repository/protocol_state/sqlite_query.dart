import '../../../domain/contracts/repository/pagination.dart';
import '../../../domain/contracts/repository/protocol_state.dart';
import '../../../domain/models/schema/protocol_state.dart';

typedef SqlQuery = ({String sql, List<Object?> parameters});

const _baseSelect =
    'SELECT '
    'ps.protocol_id AS ps_protocol_id, '
    'ps.state_id AS ps_state_id, '
    'ps.default_value AS ps_default_value, '
    'ps.current_value AS ps_current_value, '
    'ps.minimum AS ps_minimum, '
    'ps.maximum AS ps_maximum, '
    'ps.step AS ps_step, '
    'ps.options AS ps_options, '
    'ps.unit AS ps_unit, '
    'ps.note AS ps_note, '
    'p.id AS protocol_id, '
    'p.code AS protocol_code, '
    'p.name AS protocol_name, '
    'p.description AS protocol_description, '
    'p.statefulness AS protocol_statefulness, '
    's.id AS state_id, '
    's.code AS state_code, '
    's.name AS state_name, '
    's.type AS state_type '
    'FROM protocol_state ps '
    'JOIN protocols p ON p.id = ps.protocol_id '
    'JOIN states s ON s.id = ps.state_id';

SqlQuery buildCreateProtocolState(ProtocolState value) => (
  sql:
      'INSERT INTO protocol_state '
      '(protocol_id, state_id, default_value, current_value, minimum, '
      'maximum, step, options, unit, note) '
      'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
  parameters: [
    value.protocolId,
    value.stateId,
    value.defaultValue,
    value.currentValue,
    value.minimum,
    value.maximum,
    value.step,
    value.options,
    value.unit,
    value.note,
  ],
);

SqlQuery buildReadProtocolState(int protocolId, int stateId) => (
  sql:
      '$_baseSelect '
      'WHERE ps.protocol_id = ? AND ps.state_id = ? LIMIT 1',
  parameters: [protocolId, stateId],
);

SqlQuery? buildUpdateProtocolState(
  int protocolId,
  int stateId,
  ProtocolStateUpdate value,
) {
  final assignments = <String>[];
  final parameters = <Object?>[];

  if (value.defaultValue != null) {
    assignments.add('default_value = ?');
    parameters.add(value.defaultValue);
  } else if (value.clearDefaultValue) {
    assignments.add('default_value = NULL');
  }

  if (value.currentValue != null) {
    assignments.add('current_value = ?');
    parameters.add(value.currentValue);
  } else if (value.clearCurrentValue) {
    assignments.add('current_value = NULL');
  }

  if (value.minimum != null) {
    assignments.add('minimum = ?');
    parameters.add(value.minimum);
  } else if (value.clearMinimum) {
    assignments.add('minimum = NULL');
  }

  if (value.maximum != null) {
    assignments.add('maximum = ?');
    parameters.add(value.maximum);
  } else if (value.clearMaximum) {
    assignments.add('maximum = NULL');
  }

  if (value.step != null) {
    assignments.add('step = ?');
    parameters.add(value.step);
  } else if (value.clearStep) {
    assignments.add('step = NULL');
  }

  if (value.options != null) {
    assignments.add('options = ?');
    parameters.add(value.options);
  }

  if (value.unit != null) {
    assignments.add('unit = ?');
    parameters.add(value.unit);
  } else if (value.clearUnit) {
    assignments.add('unit = NULL');
  }

  if (value.note != null) {
    assignments.add('note = ?');
    parameters.add(value.note);
  } else if (value.clearNote) {
    assignments.add('note = NULL');
  }

  if (assignments.isEmpty) {
    return null;
  }
  parameters.addAll([protocolId, stateId]);
  return (
    sql:
        'UPDATE protocol_state SET ${assignments.join(', ')} '
        'WHERE protocol_id = ? AND state_id = ?',
    parameters: parameters,
  );
}

SqlQuery buildDeleteProtocolState(int protocolId, int stateId) => (
  sql: 'DELETE FROM protocol_state WHERE protocol_id = ? AND state_id = ?',
  parameters: [protocolId, stateId],
);

SqlQuery buildListProtocolStates(
  PageRequest request, {
  int? protocolId,
  int? stateId,
}) {
  final conditions = <String>[];
  final parameters = <Object?>[];
  if (protocolId != null) {
    conditions.add('ps.protocol_id = ?');
    parameters.add(protocolId);
  }
  if (stateId != null) {
    conditions.add('ps.state_id = ?');
    parameters.add(stateId);
  }
  final where = conditions.isEmpty ? '' : ' WHERE ${conditions.join(' AND ')}';
  parameters.addAll([request.pageSize, request.offset]);
  return (
    sql:
        '$_baseSelect$where '
        'ORDER BY ps.protocol_id, ps.state_id LIMIT ? OFFSET ?',
    parameters: parameters,
  );
}

SqlQuery buildCountProtocolStates({int? protocolId, int? stateId}) {
  final conditions = <String>[];
  final parameters = <Object?>[];
  if (protocolId != null) {
    conditions.add('protocol_id = ?');
    parameters.add(protocolId);
  }
  if (stateId != null) {
    conditions.add('state_id = ?');
    parameters.add(stateId);
  }
  final where = conditions.isEmpty ? '' : ' WHERE ${conditions.join(' AND ')}';
  return (
    sql: 'SELECT COUNT(*) AS total FROM protocol_state$where',
    parameters: parameters,
  );
}
