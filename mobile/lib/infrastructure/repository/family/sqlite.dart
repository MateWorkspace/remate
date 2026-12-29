import '../../../domain/contracts/repository/family.dart';
import '../../../domain/contracts/repository/pagination.dart';
import '../../../domain/contracts/utility/db.dart';
import '../../../domain/contracts/utility/logger.dart';
import '../../../domain/models/schema/family.dart';
import 'sqlite_query.dart';

final class SqliteFamilyRepository implements FamilyRepository {
  const SqliteFamilyRepository(this._db, this._logger);

  final Db _db;
  final Logger _logger;

  static const _tag = 'SqliteFamilyRepository';

  @override
  Future<Family> create(Family value, {Db? db}) async {
    Db activeDb = _db;
    if (db != null) {
      activeDb = db;
    }
    try {
      final query = buildCreateFamily(value);
      await activeDb.execute(query.sql, query.parameters);
      return value;
    } catch (error) {
      _logger.error(
        '$_tag/create',
        'Failed to create family',
        meta: {'family': value.toMap(), 'error': error.toString()},
      );
      rethrow;
    }
  }

  @override
  Future<Family?> read(int id, {Db? db}) async {
    Db activeDb = _db;
    if (db != null) {
      activeDb = db;
    }
    try {
      final query = buildReadFamily(id);
      final rows = await activeDb.query(query.sql, query.parameters);
      return rows.isEmpty ? null : Family.fromMap(rows.first);
    } catch (error) {
      _logger.error(
        '$_tag/read',
        'Failed to read family',
        meta: {'id': id, 'error': error.toString()},
      );
      rethrow;
    }
  }

  @override
  Future<Family?> readBySlug(String slug, {Db? db}) async {
    Db activeDb = _db;
    if (db != null) {
      activeDb = db;
    }
    try {
      final query = buildReadFamilyBySlug(slug);
      final rows = await activeDb.query(query.sql, query.parameters);
      return rows.isEmpty ? null : Family.fromMap(rows.first);
    } catch (error) {
      _logger.error(
        '$_tag/readBySlug',
        'Failed to read family by slug',
        meta: {'slug': slug, 'error': error.toString()},
      );
      rethrow;
    }
  }

  @override
  Future<Family> update(int id, FamilyUpdate value, {Db? db}) async {
    Db activeDb = _db;
    if (db != null) {
      activeDb = db;
    }
    try {
      final query = buildUpdateFamily(id, value);
      if (query != null) {
        final affected = await activeDb.execute(query.sql, query.parameters);
        if (affected == 0) {
          throw StateError('Family $id was not found.');
        }
      }
      final readQuery = buildReadFamily(id);
      final rows = await activeDb.query(readQuery.sql, readQuery.parameters);
      if (rows.isEmpty) {
        throw StateError('Family $id was not found.');
      }
      return Family.fromMap(rows.first);
    } catch (error) {
      _logger.error(
        '$_tag/update',
        'Failed to update family',
        meta: {'id': id, 'update': value.toMap(), 'error': error.toString()},
      );
      rethrow;
    }
  }

  @override
  Future<void> delete(int id, {Db? db}) async {
    Db activeDb = _db;
    if (db != null) {
      activeDb = db;
    }
    try {
      final query = buildDeleteFamily(id);
      final affected = await activeDb.execute(query.sql, query.parameters);
      if (affected == 0) {
        _logger.warn(
          '$_tag/delete',
          'Family delete affected no rows',
          meta: {'id': id},
        );
      }
    } catch (error) {
      _logger.error(
        '$_tag/delete',
        'Failed to delete family',
        meta: {'id': id, 'error': error.toString()},
      );
      rethrow;
    }
  }

  @override
  Future<Page<Family>> list(PageRequest request, {Db? db}) async {
    Db activeDb = _db;
    if (db != null) {
      activeDb = db;
    }
    try {
      final query = buildListFamilies(request);
      final countQuery = buildCountFamilies();
      final rows = await activeDb.query(query.sql, query.parameters);
      final countRows = await activeDb.query(
        countQuery.sql,
        countQuery.parameters,
      );
      final total = countRows.isEmpty ? 0 : countRows.first['total'] as int;
      return Page(
        items: rows.map(Family.fromMap).toList(),
        total: total,
        request: request,
      );
    } catch (error) {
      _logger.error(
        '$_tag/list',
        'Failed to list families',
        meta: {
          'page': request.page,
          'pageSize': request.pageSize,
          'error': error.toString(),
        },
      );
      rethrow;
    }
  }

  @override
  Future<Page<Family>> search(
    String query,
    PageRequest request, {
    Db? db,
  }) async {
    Db activeDb = _db;
    if (db != null) {
      activeDb = db;
    }
    try {
      final searchQuery = buildSearchFamilies(query, request);
      final countQuery = buildCountSearchFamilies(query);
      final rows = await activeDb.query(
        searchQuery.sql,
        searchQuery.parameters,
      );
      final countRows = await activeDb.query(
        countQuery.sql,
        countQuery.parameters,
      );
      final total = countRows.isEmpty ? 0 : countRows.first['total'] as int;
      return Page(
        items: rows.map(Family.fromMap).toList(),
        total: total,
        request: request,
      );
    } catch (error) {
      _logger.error(
        '$_tag/search',
        'Failed to search families',
        meta: {
          'query': query,
          'page': request.page,
          'pageSize': request.pageSize,
          'error': error.toString(),
        },
      );
      rethrow;
    }
  }
}
