import '../../../domain/contracts/repository/migration.dart';
import '../../../domain/models/schema/migration.dart';

typedef SqlQuery = ({String sql, List<Object?> parameters});

SqlQuery buildReadMigration() => (
  sql:
      'SELECT version, name, applied_at '
      'FROM migrations ORDER BY version LIMIT 1',
  parameters: const [],
);

SqlQuery buildCreateMigrationIfEmpty(Migration migration) => (
  sql:
      'INSERT INTO migrations (version, name, applied_at) '
      'SELECT ?, ?, ? '
      'WHERE NOT EXISTS (SELECT 1 FROM migrations)',
  parameters: [migration.version, migration.name, migration.appliedAt],
);

SqlQuery? buildUpdateMigration(MigrationUpdate value) {
  final assignments = <String>[];
  final parameters = <Object?>[];
  if (value.version != null) {
    assignments.add('version = ?');
    parameters.add(value.version);
  }
  if (value.name != null) {
    assignments.add('name = ?');
    parameters.add(value.name);
  }
  if (value.appliedAt != null) {
    assignments.add('applied_at = ?');
    parameters.add(value.appliedAt);
  }
  if (assignments.isEmpty) {
    return null;
  }
  return (
    sql:
        'UPDATE migrations SET ${assignments.join(', ')} '
        'WHERE version = (SELECT version FROM migrations ORDER BY version LIMIT 1)',
    parameters: parameters,
  );
}
