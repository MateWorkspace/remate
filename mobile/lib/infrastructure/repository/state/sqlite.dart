import '../../../domain/contracts/repository/pagination.dart';
import '../../../domain/contracts/repository/state.dart';
import '../../../domain/contracts/utility/db.dart';
import '../../../domain/contracts/utility/logger.dart';
import '../../../domain/models/schema/state.dart';
import 'sqlite_query.dart';

final class SqliteStateRepository implements StateRepository {
  const SqliteStateRepository(this._db, this._logger);

  final Db _db;
  final Logger _logger;

  static const _tag = 'SqliteStateRepository';

  @override
  Future<State> create(State value, {Db? db}) async {
    Db activeDb = _db;
    if (db != null) {
      activeDb = db;
    }
    try {
      final query = buildCreateState(value);
      await activeDb.execute(query.sql, query.parameters);
      return value;
    } catch (error) {
      _logger.error(
        '$_tag/create',
        'Failed to create state',
        meta: {'state': value.toMap(), 'error': error.toString()},
      );
      rethrow;
    }
  }

  @override
  Future<State?> read(int id, {Db? db}) async {
    Db activeDb = _db;
    if (db != null) {
      activeDb = db;
    }
    try {
      final query = buildReadState(id);
      final rows = await activeDb.query(query.sql, query.parameters);
      return rows.isEmpty ? null : State.fromMap(rows.first);
    } catch (error) {
      _logger.error(
        '$_tag/read',
        'Failed to read state',
        meta: {'id': id, 'error': error.toString()},
      );
      rethrow;
    }
  }

  @override
  Future<State?> readByCode(String code, {Db? db}) async {
    Db activeDb = _db;
    if (db != null) {
      activeDb = db;
    }
    try {
      final query = buildReadStateByCode(code);
      final rows = await activeDb.query(query.sql, query.parameters);
      return rows.isEmpty ? null : State.fromMap(rows.first);
    } catch (error) {
      _logger.error(
        '$_tag/readByCode',
        'Failed to read state by code',
        meta: {'code': code, 'error': error.toString()},
      );
      rethrow;
    }
  }

  @override
  Future<State> update(int id, StateUpdate value, {Db? db}) async {
    Db activeDb = _db;
    if (db != null) {
      activeDb = db;
    }
    try {
      final query = buildUpdateState(id, value);
      if (query != null) {
        final affected = await activeDb.execute(query.sql, query.parameters);
        if (affected == 0) {
          throw StateError('State $id was not found.');
        }
      }
      final readQuery = buildReadState(id);
      final rows = await activeDb.query(readQuery.sql, readQuery.parameters);
      if (rows.isEmpty) {
        throw StateError('State $id was not found.');
      }
      return State.fromMap(rows.first);
    } catch (error) {
      _logger.error(
        '$_tag/update',
        'Failed to update state',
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
      final query = buildDeleteState(id);
      final affected = await activeDb.execute(query.sql, query.parameters);
      if (affected == 0) {
        _logger.warn(
          '$_tag/delete',
          'State delete affected no rows',
          meta: {'id': id},
        );
      }
    } catch (error) {
      _logger.error(
        '$_tag/delete',
        'Failed to delete state',
        meta: {'id': id, 'error': error.toString()},
      );
      rethrow;
    }
  }

  @override
  Future<Page<State>> list(PageRequest request, {Db? db}) async {
    Db activeDb = _db;
    if (db != null) {
      activeDb = db;
    }
    try {
      final query = buildListStates(request);
      final countQuery = buildCountStates();
      final rows = await activeDb.query(query.sql, query.parameters);
      final countRows = await activeDb.query(
        countQuery.sql,
        countQuery.parameters,
      );
      final total = countRows.isEmpty ? 0 : countRows.first['total'] as int;
      return Page(
        items: rows.map(State.fromMap).toList(),
        total: total,
        request: request,
      );
    } catch (error) {
      _logger.error(
        '$_tag/list',
        'Failed to list states',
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
  Future<Page<State>> search(
    String query,
    PageRequest request, {
    Db? db,
  }) async {
    Db activeDb = _db;
    if (db != null) {
      activeDb = db;
    }
    try {
      final searchQuery = buildSearchStates(query, request);
      final countQuery = buildCountSearchStates(query);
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
        items: rows.map(State.fromMap).toList(),
        total: total,
        request: request,
      );
    } catch (error) {
      _logger.error(
        '$_tag/search',
        'Failed to search states',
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
