import '../../../domain/contracts/repository/button.dart';
import '../../../domain/contracts/repository/pagination.dart';
import '../../../domain/contracts/utility/db.dart';
import '../../../domain/contracts/utility/logger.dart';
import '../../../domain/models/schema/button.dart';
import 'sqlite_query.dart';

final class SqliteButtonRepository implements ButtonRepository {
  const SqliteButtonRepository(this._db, this._logger);

  final Db _db;
  final Logger _logger;

  static const _tag = 'SqliteButtonRepository';

  @override
  Future<Button> create(Button value, {Db? db}) async {
    Db activeDb = _db;
    if (db != null) {
      activeDb = db;
    }
    try {
      final query = buildCreateButton(value);
      await activeDb.execute(query.sql, query.parameters);
      return value;
    } catch (error) {
      _logger.error(
        '$_tag/create',
        'Failed to create button',
        meta: {'button': value.toMap(), 'error': error.toString()},
      );
      rethrow;
    }
  }

  @override
  Future<Button?> read(int id, {Db? db}) async {
    Db activeDb = _db;
    if (db != null) {
      activeDb = db;
    }
    try {
      final query = buildReadButton(id);
      final rows = await activeDb.query(query.sql, query.parameters);
      return rows.isEmpty ? null : Button.fromMap(rows.first);
    } catch (error) {
      _logger.error(
        '$_tag/read',
        'Failed to read button',
        meta: {'id': id, 'error': error.toString()},
      );
      rethrow;
    }
  }

  @override
  Future<Button?> readByCode(String code, {Db? db}) async {
    Db activeDb = _db;
    if (db != null) {
      activeDb = db;
    }
    try {
      final query = buildReadButtonByCode(code);
      final rows = await activeDb.query(query.sql, query.parameters);
      return rows.isEmpty ? null : Button.fromMap(rows.first);
    } catch (error) {
      _logger.error(
        '$_tag/readByCode',
        'Failed to read button by code',
        meta: {'code': code, 'error': error.toString()},
      );
      rethrow;
    }
  }

  @override
  Future<Button> update(int id, ButtonUpdate value, {Db? db}) async {
    Db activeDb = _db;
    if (db != null) {
      activeDb = db;
    }
    try {
      final query = buildUpdateButton(id, value);
      if (query != null) {
        final affected = await activeDb.execute(query.sql, query.parameters);
        if (affected == 0) {
          throw StateError('Button $id was not found.');
        }
      }
      final readQuery = buildReadButton(id);
      final rows = await activeDb.query(readQuery.sql, readQuery.parameters);
      if (rows.isEmpty) {
        throw StateError('Button $id was not found.');
      }
      return Button.fromMap(rows.first);
    } catch (error) {
      _logger.error(
        '$_tag/update',
        'Failed to update button',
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
      final query = buildDeleteButton(id);
      final affected = await activeDb.execute(query.sql, query.parameters);
      if (affected == 0) {
        _logger.warn(
          '$_tag/delete',
          'Button delete affected no rows',
          meta: {'id': id},
        );
      }
    } catch (error) {
      _logger.error(
        '$_tag/delete',
        'Failed to delete button',
        meta: {'id': id, 'error': error.toString()},
      );
      rethrow;
    }
  }

  @override
  Future<Page<Button>> list(PageRequest request, {Db? db}) async {
    Db activeDb = _db;
    if (db != null) {
      activeDb = db;
    }
    try {
      final query = buildListButtons(request);
      final countQuery = buildCountButtons();
      final rows = await activeDb.query(query.sql, query.parameters);
      final countRows = await activeDb.query(
        countQuery.sql,
        countQuery.parameters,
      );
      final total = countRows.isEmpty ? 0 : countRows.first['total'] as int;
      return Page(
        items: rows.map(Button.fromMap).toList(),
        total: total,
        request: request,
      );
    } catch (error) {
      _logger.error(
        '$_tag/list',
        'Failed to list buttons',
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
  Future<Page<Button>> search(
    String query,
    PageRequest request, {
    Db? db,
  }) async {
    Db activeDb = _db;
    if (db != null) {
      activeDb = db;
    }
    try {
      final searchQuery = buildSearchButtons(query, request);
      final countQuery = buildCountSearchButtons(query);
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
        items: rows.map(Button.fromMap).toList(),
        total: total,
        request: request,
      );
    } catch (error) {
      _logger.error(
        '$_tag/search',
        'Failed to search buttons',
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
