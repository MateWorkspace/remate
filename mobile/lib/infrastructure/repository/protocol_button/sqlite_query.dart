import '../../../domain/contracts/repository/pagination.dart';
import '../../../domain/contracts/repository/protocol_button.dart';
import '../../../domain/models/schema/protocol_button.dart';

typedef SqlQuery = ({String sql, List<Object?> parameters});

const _baseSelect =
    'SELECT '
    'pb.protocol_id AS pb_protocol_id, '
    'pb.button_id AS pb_button_id, '
    'pb.note AS pb_note, '
    'p.id AS protocol_id, '
    'p.code AS protocol_code, '
    'p.name AS protocol_name, '
    'p.description AS protocol_description, '
    'p.statefulness AS protocol_statefulness, '
    'b.id AS button_id, '
    'b.code AS button_code, '
    'b.name AS button_name '
    'FROM protocol_button pb '
    'JOIN protocols p ON p.id = pb.protocol_id '
    'JOIN buttons b ON b.id = pb.button_id';

SqlQuery buildCreateProtocolButton(ProtocolButton value) => (
  sql:
      'INSERT INTO protocol_button (protocol_id, button_id, note) '
      'VALUES (?, ?, ?)',
  parameters: [value.protocolId, value.buttonId, value.note],
);

SqlQuery buildReadProtocolButton(int protocolId, int buttonId) => (
  sql:
      '$_baseSelect '
      'WHERE pb.protocol_id = ? AND pb.button_id = ? LIMIT 1',
  parameters: [protocolId, buttonId],
);

SqlQuery? buildUpdateProtocolButton(
  int protocolId,
  int buttonId,
  ProtocolButtonUpdate value,
) {
  final assignment = value.note != null
      ? 'note = ?'
      : value.clearNote
      ? 'note = NULL'
      : null;
  if (assignment == null) {
    return null;
  }
  return (
    sql:
        'UPDATE protocol_button SET $assignment '
        'WHERE protocol_id = ? AND button_id = ?',
    parameters: [if (value.note != null) value.note, protocolId, buttonId],
  );
}

SqlQuery buildDeleteProtocolButton(int protocolId, int buttonId) => (
  sql: 'DELETE FROM protocol_button WHERE protocol_id = ? AND button_id = ?',
  parameters: [protocolId, buttonId],
);

SqlQuery buildListProtocolButtons(
  PageRequest request, {
  int? protocolId,
  int? buttonId,
}) {
  final conditions = <String>[];
  final parameters = <Object?>[];
  if (protocolId != null) {
    conditions.add('pb.protocol_id = ?');
    parameters.add(protocolId);
  }
  if (buttonId != null) {
    conditions.add('pb.button_id = ?');
    parameters.add(buttonId);
  }
  final where = conditions.isEmpty ? '' : ' WHERE ${conditions.join(' AND ')}';
  parameters.addAll([request.pageSize, request.offset]);
  return (
    sql:
        '$_baseSelect$where '
        'ORDER BY pb.protocol_id, pb.button_id LIMIT ? OFFSET ?',
    parameters: parameters,
  );
}

SqlQuery buildCountProtocolButtons({int? protocolId, int? buttonId}) {
  final conditions = <String>[];
  final parameters = <Object?>[];
  if (protocolId != null) {
    conditions.add('protocol_id = ?');
    parameters.add(protocolId);
  }
  if (buttonId != null) {
    conditions.add('button_id = ?');
    parameters.add(buttonId);
  }
  final where = conditions.isEmpty ? '' : ' WHERE ${conditions.join(' AND ')}';
  return (
    sql: 'SELECT COUNT(*) AS total FROM protocol_button$where',
    parameters: parameters,
  );
}
