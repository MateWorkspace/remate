import '../../../domain/contracts/repository/family.dart';
import '../../../domain/contracts/repository/pagination.dart';
import '../../../domain/models/schema/family.dart';

typedef SqlQuery = ({String sql, List<Object?> parameters});

const _columns = 'id, slug, name';

String _likePattern(String query) {
  final escaped = query
      .replaceAll('!', '!!')
      .replaceAll('%', '!%')
      .replaceAll('_', '!_');
  return '%$escaped%';
}

bool _usesFts(String query) => query.runes.length >= 3;

SqlQuery buildCreateFamily(Family value) => (
  sql: 'INSERT INTO families (id, slug, name) VALUES (?, ?, ?)',
  parameters: [value.id, value.slug, value.name],
);

SqlQuery buildReadFamily(int id) => (
  sql: 'SELECT $_columns FROM families WHERE id = ? LIMIT 1',
  parameters: [id],
);

SqlQuery buildReadFamilyBySlug(String slug) => (
  sql: 'SELECT $_columns FROM families WHERE slug = ? LIMIT 1',
  parameters: [slug],
);

SqlQuery? buildUpdateFamily(int id, FamilyUpdate value) {
  final assignments = <String>[];
  final parameters = <Object?>[];
  if (value.slug != null) {
    assignments.add('slug = ?');
    parameters.add(value.slug);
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
    sql: 'UPDATE families SET ${assignments.join(', ')} WHERE id = ?',
    parameters: parameters,
  );
}

SqlQuery buildDeleteFamily(int id) =>
    (sql: 'DELETE FROM families WHERE id = ?', parameters: [id]);

SqlQuery buildListFamilies(PageRequest request) => (
  sql: 'SELECT $_columns FROM families ORDER BY id LIMIT ? OFFSET ?',
  parameters: [request.pageSize, request.offset],
);

SqlQuery buildCountFamilies() =>
    (sql: 'SELECT COUNT(*) AS total FROM families', parameters: const []);

SqlQuery buildSearchFamilies(String query, PageRequest request) {
  final pattern = _likePattern(query);
  if (_usesFts(query)) {
    return (
      sql:
          "SELECT f.id, f.slug, f.name FROM families_name_search s "
          "JOIN families f ON f.id = s.rowid "
          "WHERE s.name LIKE ? ESCAPE '!' "
          'ORDER BY f.id LIMIT ? OFFSET ?',
      parameters: [pattern, request.pageSize, request.offset],
    );
  }
  return (
    sql:
        "SELECT $_columns FROM families "
        "WHERE name LIKE ? ESCAPE '!' "
        'ORDER BY id LIMIT ? OFFSET ?',
    parameters: [pattern, request.pageSize, request.offset],
  );
}

SqlQuery buildCountSearchFamilies(String query) {
  final pattern = _likePattern(query);
  if (_usesFts(query)) {
    return (
      sql:
          "SELECT COUNT(*) AS total FROM families_name_search "
          "WHERE name LIKE ? ESCAPE '!'",
      parameters: [pattern],
    );
  }
  return (
    sql: "SELECT COUNT(*) AS total FROM families WHERE name LIKE ? ESCAPE '!'",
    parameters: [pattern],
  );
}
