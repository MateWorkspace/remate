import '../../../domain/contracts/repository/button.dart';
import '../../../domain/contracts/repository/pagination.dart';
import '../../../domain/models/schema/button.dart';

typedef SqlQuery = ({String sql, List<Object?> parameters});

const _columns = 'id, code, name';

String _likePattern(String query) {
  final escaped = query
      .replaceAll('!', '!!')
      .replaceAll('%', '!%')
      .replaceAll('_', '!_');
  return '%$escaped%';
}

bool _usesFts(String query) => query.runes.length >= 3;

SqlQuery buildCreateButton(Button value) => (
  sql: 'INSERT INTO buttons (id, code, name) VALUES (?, ?, ?)',
  parameters: [value.id, value.code, value.name],
);

SqlQuery buildReadButton(int id) => (
  sql: 'SELECT $_columns FROM buttons WHERE id = ? LIMIT 1',
  parameters: [id],
);

SqlQuery buildReadButtonByCode(String code) => (
  sql: 'SELECT $_columns FROM buttons WHERE code = ? LIMIT 1',
  parameters: [code],
);

SqlQuery? buildUpdateButton(int id, ButtonUpdate value) {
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
  if (assignments.isEmpty) {
    return null;
  }
  parameters.add(id);
  return (
    sql: 'UPDATE buttons SET ${assignments.join(', ')} WHERE id = ?',
    parameters: parameters,
  );
}

SqlQuery buildDeleteButton(int id) =>
    (sql: 'DELETE FROM buttons WHERE id = ?', parameters: [id]);

SqlQuery buildListButtons(PageRequest request) => (
  sql: 'SELECT $_columns FROM buttons ORDER BY id LIMIT ? OFFSET ?',
  parameters: [request.pageSize, request.offset],
);

SqlQuery buildCountButtons() =>
    (sql: 'SELECT COUNT(*) AS total FROM buttons', parameters: const []);

SqlQuery buildSearchButtons(String query, PageRequest request) {
  final pattern = _likePattern(query);
  if (_usesFts(query)) {
    return (
      sql:
          "SELECT b.id, b.code, b.name FROM buttons_name_search s "
          "JOIN buttons b ON b.id = s.rowid "
          "WHERE s.name LIKE ? ESCAPE '!' "
          'ORDER BY b.id LIMIT ? OFFSET ?',
      parameters: [pattern, request.pageSize, request.offset],
    );
  }
  return (
    sql:
        "SELECT $_columns FROM buttons "
        "WHERE name LIKE ? ESCAPE '!' "
        'ORDER BY id LIMIT ? OFFSET ?',
    parameters: [pattern, request.pageSize, request.offset],
  );
}

SqlQuery buildCountSearchButtons(String query) {
  final pattern = _likePattern(query);
  if (_usesFts(query)) {
    return (
      sql:
          "SELECT COUNT(*) AS total FROM buttons_name_search "
          "WHERE name LIKE ? ESCAPE '!'",
      parameters: [pattern],
    );
  }
  return (
    sql: "SELECT COUNT(*) AS total FROM buttons WHERE name LIKE ? ESCAPE '!'",
    parameters: [pattern],
  );
}
