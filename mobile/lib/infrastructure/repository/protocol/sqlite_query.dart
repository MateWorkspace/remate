import '../../../domain/contracts/repository/pagination.dart';
import '../../../domain/contracts/repository/protocol.dart';
import '../../../domain/models/schema/protocol.dart';

typedef SqlQuery = ({String sql, List<Object?> parameters});

const _columns = 'id, code, name, description, statefulness';

String _likePattern(String query) {
  final escaped = query
      .replaceAll('!', '!!')
      .replaceAll('%', '!%')
      .replaceAll('_', '!_');
  return '%$escaped%';
}

bool _usesFts(String query) => query.runes.length >= 3;

SqlQuery buildCreateProtocol(Protocol value) => (
  sql:
      'INSERT INTO protocols (id, code, name, description, statefulness) '
      'VALUES (?, ?, ?, ?, ?)',
  parameters: [
    value.id,
    value.code,
    value.name,
    value.description,
    value.statefulness,
  ],
);

SqlQuery buildReadProtocol(int id) => (
  sql: 'SELECT $_columns FROM protocols WHERE id = ? LIMIT 1',
  parameters: [id],
);

SqlQuery buildReadProtocolByCode(String code) => (
  sql: 'SELECT $_columns FROM protocols WHERE code = ? LIMIT 1',
  parameters: [code],
);

SqlQuery buildProtocolStateEntries(int protocolId) => (
  sql:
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
      's.id AS state_id, '
      's.code AS state_code, '
      's.name AS state_name, '
      's.type AS state_type '
      'FROM protocol_state ps '
      'JOIN states s ON s.id = ps.state_id '
      'WHERE ps.protocol_id = ? '
      'ORDER BY ps.state_id',
  parameters: [protocolId],
);

SqlQuery buildProtocolButtonEntries(int protocolId) => (
  sql:
      'SELECT '
      'pb.protocol_id AS pb_protocol_id, '
      'pb.button_id AS pb_button_id, '
      'pb.note AS pb_note, '
      'b.id AS button_id, '
      'b.code AS button_code, '
      'b.name AS button_name '
      'FROM protocol_button pb '
      'JOIN buttons b ON b.id = pb.button_id '
      'WHERE pb.protocol_id = ? '
      'ORDER BY pb.button_id',
  parameters: [protocolId],
);

SqlQuery? buildUpdateProtocol(int id, ProtocolUpdate value) {
  final assignments = <String>[];
  final parameters = <Object?>[];
  if (value.code != null) {
    assignments.add('code = ?');
    parameters.add(value.code);
  }
  if (value.name != null) {
    assignments.add('name = ?');
    parameters.add(value.name);
  }
  if (value.description != null) {
    assignments.add('description = ?');
    parameters.add(value.description);
  }
  if (value.statefulness != null) {
    assignments.add('statefulness = ?');
    parameters.add(value.statefulness);
  }
  if (assignments.isEmpty) {
    return null;
  }
  parameters.add(id);
  return (
    sql: 'UPDATE protocols SET ${assignments.join(', ')} WHERE id = ?',
    parameters: parameters,
  );
}

SqlQuery buildDeleteProtocol(int id) =>
    (sql: 'DELETE FROM protocols WHERE id = ?', parameters: [id]);

SqlQuery buildListProtocols(PageRequest request) => (
  sql: 'SELECT $_columns FROM protocols ORDER BY id LIMIT ? OFFSET ?',
  parameters: [request.pageSize, request.offset],
);

SqlQuery buildCountProtocols() =>
    (sql: 'SELECT COUNT(*) AS total FROM protocols', parameters: const []);

SqlQuery buildSearchProtocols(String query, PageRequest request) {
  final pattern = _likePattern(query);
  if (_usesFts(query)) {
    return (
      sql:
          "SELECT p.id, p.code, p.name, p.description, p.statefulness "
          "FROM protocols_name_search s "
          "JOIN protocols p ON p.id = s.rowid "
          "WHERE s.name LIKE ? ESCAPE '!' "
          'ORDER BY p.id LIMIT ? OFFSET ?',
      parameters: [pattern, request.pageSize, request.offset],
    );
  }
  return (
    sql:
        "SELECT $_columns FROM protocols "
        "WHERE name LIKE ? ESCAPE '!' "
        'ORDER BY id LIMIT ? OFFSET ?',
    parameters: [pattern, request.pageSize, request.offset],
  );
}

SqlQuery buildCountSearchProtocols(String query) {
  final pattern = _likePattern(query);
  if (_usesFts(query)) {
    return (
      sql:
          "SELECT COUNT(*) AS total FROM protocols_name_search "
          "WHERE name LIKE ? ESCAPE '!'",
      parameters: [pattern],
    );
  }
  return (
    sql: "SELECT COUNT(*) AS total FROM protocols WHERE name LIKE ? ESCAPE '!'",
    parameters: [pattern],
  );
}
