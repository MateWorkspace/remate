import '../../../domain/contracts/repository/pagination.dart';
import '../../../domain/contracts/repository/state.dart';
import '../../../domain/models/schema/state.dart';

typedef SqlQuery = ({String sql, List<Object?> parameters});

const _columns = 'id, code, name, type';

String _likePattern(String query) {
  final escaped = query
      .replaceAll('!', '!!')
      .replaceAll('%', '!%')
      .replaceAll('_', '!_');
  return '%$escaped%';
}

bool _usesFts(String query) => query.runes.length >= 3;

SqlQuery buildCreateState(State value) => (
  sql: 'INSERT INTO states (id, code, name, type) VALUES (?, ?, ?, ?)',
  parameters: [value.id, value.code, value.name, value.type],
);

SqlQuery buildReadState(int id) => (
  sql: 'SELECT $_columns FROM states WHERE id = ? LIMIT 1',
  parameters: [id],
);

SqlQuery buildReadStateByCode(String code) => (
  sql: 'SELECT $_columns FROM states WHERE code = ? LIMIT 1',
  parameters: [code],
);

SqlQuery? buildUpdateState(int id, StateUpdate value) {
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
  if (value.type != null) {
    assignments.add('type = ?');
    parameters.add(value.type);
  }
  if (assignments.isEmpty) {
    return null;
  }
  parameters.add(id);
  return (
    sql: 'UPDATE states SET ${assignments.join(', ')} WHERE id = ?',
    parameters: parameters,
  );
}

SqlQuery buildDeleteState(int id) =>
    (sql: 'DELETE FROM states WHERE id = ?', parameters: [id]);

SqlQuery buildListStates(PageRequest request) => (
  sql: 'SELECT $_columns FROM states ORDER BY id LIMIT ? OFFSET ?',
  parameters: [request.pageSize, request.offset],
);

SqlQuery buildCountStates() =>
    (sql: 'SELECT COUNT(*) AS total FROM states', parameters: const []);

SqlQuery buildSearchStates(String query, PageRequest request) {
  final pattern = _likePattern(query);
  if (_usesFts(query)) {
    return (
      sql:
          "SELECT st.id, st.code, st.name, st.type FROM states_name_search s "
          "JOIN states st ON st.id = s.rowid "
          "WHERE s.name LIKE ? ESCAPE '!' "
          'ORDER BY st.id LIMIT ? OFFSET ?',
      parameters: [pattern, request.pageSize, request.offset],
    );
  }
  return (
    sql:
        "SELECT $_columns FROM states "
        "WHERE name LIKE ? ESCAPE '!' "
        'ORDER BY id LIMIT ? OFFSET ?',
    parameters: [pattern, request.pageSize, request.offset],
  );
}

SqlQuery buildCountSearchStates(String query) {
  final pattern = _likePattern(query);
  if (_usesFts(query)) {
    return (
      sql:
          "SELECT COUNT(*) AS total FROM states_name_search "
          "WHERE name LIKE ? ESCAPE '!'",
      parameters: [pattern],
    );
  }
  return (
    sql: "SELECT COUNT(*) AS total FROM states WHERE name LIKE ? ESCAPE '!'",
    parameters: [pattern],
  );
}
