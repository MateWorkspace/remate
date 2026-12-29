import '../../../domain/contracts/repository/migration.dart';
import '../../../domain/contracts/utility/db.dart';
import '../../../domain/contracts/utility/logger.dart';
import '../../../domain/models/schema/migration.dart';
import 'sqlite_query.dart';

final class SqliteMigrationRepository implements MigrationRepository {
  const SqliteMigrationRepository(this._db, this._logger);

  final Db _db;
  final Logger _logger;

  static const _tag = 'SqliteMigrationRepository';

  @override
  Future<Migration> idempotentCreate(Migration migration, {Db? db}) async {
    Db activeDb = _db;
    if (db != null) {
      activeDb = db;
    }
    try {
      final createQuery = buildCreateMigrationIfEmpty(migration);
      await activeDb.execute(createQuery.sql, createQuery.parameters);
      final readQuery = buildReadMigration();
      final rows = await activeDb.query(readQuery.sql, readQuery.parameters);
      if (rows.isEmpty) {
        throw StateError('Migration row was not created.');
      }
      return Migration.fromMap(rows.first);
    } catch (error) {
      _logger.error(
        '$_tag/idempotentCreate',
        'Failed to idempotently create migration',
        meta: {'migration': migration.toMap(), 'error': error.toString()},
      );
      rethrow;
    }
  }

  @override
  Future<Migration?> read({Db? db}) async {
    Db activeDb = _db;
    if (db != null) {
      activeDb = db;
    }
    try {
      final query = buildReadMigration();
      final rows = await activeDb.query(query.sql, query.parameters);
      return rows.isEmpty ? null : Migration.fromMap(rows.first);
    } catch (error) {
      _logger.error(
        '$_tag/read',
        'Failed to read migration',
        meta: {'error': error.toString()},
      );
      rethrow;
    }
  }

  @override
  Future<Migration> update(MigrationUpdate value, {Db? db}) async {
    Db activeDb = _db;
    if (db != null) {
      activeDb = db;
    }
    try {
      final query = buildUpdateMigration(value);
      if (query != null) {
        final affected = await activeDb.execute(query.sql, query.parameters);
        if (affected == 0) {
          throw StateError('Migration row was not found.');
        }
      }
      final readQuery = buildReadMigration();
      final rows = await activeDb.query(readQuery.sql, readQuery.parameters);
      if (rows.isEmpty) {
        throw StateError('Migration row was not found.');
      }
      return Migration.fromMap(rows.first);
    } catch (error) {
      _logger.error(
        '$_tag/update',
        'Failed to update migration',
        meta: {'update': value.toMap(), 'error': error.toString()},
      );
      rethrow;
    }
  }
}
