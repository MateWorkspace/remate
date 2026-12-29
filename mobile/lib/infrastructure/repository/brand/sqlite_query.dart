import '../../../domain/contracts/repository/brand.dart';
import '../../../domain/contracts/repository/pagination.dart';
import '../../../domain/models/schema/brand.dart';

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

SqlQuery buildCreateBrand(Brand value) => (
  sql: 'INSERT INTO brands (id, slug, name) VALUES (?, ?, ?)',
  parameters: [value.id, value.slug, value.name],
);

SqlQuery buildReadBrand(int id) => (
  sql: 'SELECT $_columns FROM brands WHERE id = ? LIMIT 1',
  parameters: [id],
);

SqlQuery buildReadBrandBySlug(String slug) => (
  sql: 'SELECT $_columns FROM brands WHERE slug = ? LIMIT 1',
  parameters: [slug],
);

SqlQuery? buildUpdateBrand(int id, BrandUpdate value) {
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
    sql: 'UPDATE brands SET ${assignments.join(', ')} WHERE id = ?',
    parameters: parameters,
  );
}

SqlQuery buildDeleteBrand(int id) =>
    (sql: 'DELETE FROM brands WHERE id = ?', parameters: [id]);

SqlQuery buildListBrands(PageRequest request) => (
  sql: 'SELECT $_columns FROM brands ORDER BY id LIMIT ? OFFSET ?',
  parameters: [request.pageSize, request.offset],
);

SqlQuery buildCountBrands() =>
    (sql: 'SELECT COUNT(*) AS total FROM brands', parameters: const []);

SqlQuery buildSearchBrands(String query, PageRequest request) {
  final pattern = _likePattern(query);
  if (_usesFts(query)) {
    return (
      sql:
          "SELECT b.id, b.slug, b.name FROM brands_name_search s "
          "JOIN brands b ON b.id = s.rowid "
          "WHERE s.name LIKE ? ESCAPE '!' "
          'ORDER BY b.id LIMIT ? OFFSET ?',
      parameters: [pattern, request.pageSize, request.offset],
    );
  }
  return (
    sql:
        "SELECT $_columns FROM brands "
        "WHERE name LIKE ? ESCAPE '!' "
        'ORDER BY id LIMIT ? OFFSET ?',
    parameters: [pattern, request.pageSize, request.offset],
  );
}

SqlQuery buildCountSearchBrands(String query) {
  final pattern = _likePattern(query);
  if (_usesFts(query)) {
    return (
      sql:
          "SELECT COUNT(*) AS total FROM brands_name_search "
          "WHERE name LIKE ? ESCAPE '!'",
      parameters: [pattern],
    );
  }
  return (
    sql: "SELECT COUNT(*) AS total FROM brands WHERE name LIKE ? ESCAPE '!'",
    parameters: [pattern],
  );
}
