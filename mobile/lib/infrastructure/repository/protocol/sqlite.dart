import '../../../domain/contracts/repository/pagination.dart';
import '../../../domain/contracts/repository/protocol.dart';
import '../../../domain/contracts/utility/db.dart';
import '../../../domain/contracts/utility/logger.dart';
import '../../../domain/models/remate/protocol_view.dart';
import '../../../domain/models/schema/button.dart';
import '../../../domain/models/schema/protocol.dart';
import '../../../domain/models/schema/protocol_button.dart';
import '../../../domain/models/schema/protocol_state.dart';
import '../../../domain/models/schema/state.dart';
import 'sqlite_query.dart';

final class SqliteProtocolRepository implements ProtocolRepository {
  const SqliteProtocolRepository(this._db, this._logger);

  final Db _db;
  final Logger _logger;

  static const _tag = 'SqliteProtocolRepository';

  @override
  Future<Protocol> create(Protocol value, {Db? db}) async {
    Db activeDb = _db;
    if (db != null) {
      activeDb = db;
    }
    try {
      final query = buildCreateProtocol(value);
      await activeDb.execute(query.sql, query.parameters);
      return value;
    } catch (error) {
      _logger.error(
        '$_tag/create',
        'Failed to create protocol',
        meta: {'protocol': value.toMap(), 'error': error.toString()},
      );
      rethrow;
    }
  }

  @override
  Future<Protocol?> read(int id, {Db? db}) async {
    Db activeDb = _db;
    if (db != null) {
      activeDb = db;
    }
    try {
      final query = buildReadProtocol(id);
      final rows = await activeDb.query(query.sql, query.parameters);
      return rows.isEmpty ? null : Protocol.fromMap(rows.first);
    } catch (error) {
      _logger.error(
        '$_tag/read',
        'Failed to read protocol',
        meta: {'id': id, 'error': error.toString()},
      );
      rethrow;
    }
  }

  @override
  Future<Protocol?> readByCode(String code, {Db? db}) async {
    Db activeDb = _db;
    if (db != null) {
      activeDb = db;
    }
    try {
      final query = buildReadProtocolByCode(code);
      final rows = await activeDb.query(query.sql, query.parameters);
      return rows.isEmpty ? null : Protocol.fromMap(rows.first);
    } catch (error) {
      _logger.error(
        '$_tag/readByCode',
        'Failed to read protocol by code',
        meta: {'code': code, 'error': error.toString()},
      );
      rethrow;
    }
  }

  @override
  Future<ProtocolView?> readView(int id, {Db? db}) async {
    Db activeDb = _db;
    if (db != null) {
      activeDb = db;
    }
    try {
      final query = buildReadProtocol(id);
      final rows = await activeDb.query(query.sql, query.parameters);
      if (rows.isEmpty) {
        return null;
      }
      final protocol = Protocol.fromMap(rows.first);
      return await _loadView(activeDb, protocol);
    } catch (error) {
      _logger.error(
        '$_tag/readView',
        'Failed to read protocol view',
        meta: {'id': id, 'error': error.toString()},
      );
      rethrow;
    }
  }

  @override
  Future<ProtocolView?> readViewByCode(String code, {Db? db}) async {
    Db activeDb = _db;
    if (db != null) {
      activeDb = db;
    }
    try {
      final query = buildReadProtocolByCode(code);
      final rows = await activeDb.query(query.sql, query.parameters);
      if (rows.isEmpty) {
        return null;
      }
      final protocol = Protocol.fromMap(rows.first);
      return await _loadView(activeDb, protocol);
    } catch (error) {
      _logger.error(
        '$_tag/readViewByCode',
        'Failed to read protocol view by code',
        meta: {'code': code, 'error': error.toString()},
      );
      rethrow;
    }
  }

  @override
  Future<Protocol> update(int id, ProtocolUpdate value, {Db? db}) async {
    Db activeDb = _db;
    if (db != null) {
      activeDb = db;
    }
    try {
      final query = buildUpdateProtocol(id, value);
      if (query != null) {
        final affected = await activeDb.execute(query.sql, query.parameters);
        if (affected == 0) {
          throw StateError('Protocol $id was not found.');
        }
      }
      final readQuery = buildReadProtocol(id);
      final rows = await activeDb.query(readQuery.sql, readQuery.parameters);
      if (rows.isEmpty) {
        throw StateError('Protocol $id was not found.');
      }
      return Protocol.fromMap(rows.first);
    } catch (error) {
      _logger.error(
        '$_tag/update',
        'Failed to update protocol',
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
      final query = buildDeleteProtocol(id);
      final affected = await activeDb.execute(query.sql, query.parameters);
      if (affected == 0) {
        _logger.warn(
          '$_tag/delete',
          'Protocol delete affected no rows',
          meta: {'id': id},
        );
      }
    } catch (error) {
      _logger.error(
        '$_tag/delete',
        'Failed to delete protocol',
        meta: {'id': id, 'error': error.toString()},
      );
      rethrow;
    }
  }

  @override
  Future<Page<Protocol>> list(PageRequest request, {Db? db}) async {
    Db activeDb = _db;
    if (db != null) {
      activeDb = db;
    }
    try {
      final query = buildListProtocols(request);
      final countQuery = buildCountProtocols();
      final rows = await activeDb.query(query.sql, query.parameters);
      final countRows = await activeDb.query(
        countQuery.sql,
        countQuery.parameters,
      );
      final total = countRows.isEmpty ? 0 : countRows.first['total'] as int;
      return Page(
        items: rows.map(Protocol.fromMap).toList(),
        total: total,
        request: request,
      );
    } catch (error) {
      _logger.error(
        '$_tag/list',
        'Failed to list protocols',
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
  Future<Page<Protocol>> search(
    String query,
    PageRequest request, {
    Db? db,
  }) async {
    Db activeDb = _db;
    if (db != null) {
      activeDb = db;
    }
    try {
      final searchQuery = buildSearchProtocols(query, request);
      final countQuery = buildCountSearchProtocols(query);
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
        items: rows.map(Protocol.fromMap).toList(),
        total: total,
        request: request,
      );
    } catch (error) {
      _logger.error(
        '$_tag/search',
        'Failed to search protocols',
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

  Future<ProtocolView> _loadView(Db db, Protocol protocol) async {
    if (protocol.statefulness == 'stateful') {
      final query = buildProtocolStateEntries(protocol.id);
      final rows = await db.query(query.sql, query.parameters);
      return ProtocolView(
        protocol: protocol,
        states: rows.map(_mapStateEntry).toList(),
      );
    }
    final query = buildProtocolButtonEntries(protocol.id);
    final rows = await db.query(query.sql, query.parameters);
    return ProtocolView(
      protocol: protocol,
      buttons: rows.map(_mapButtonEntry).toList(),
    );
  }

  ProtocolStateEntry _mapStateEntry(Map<String, Object?> row) {
    return ProtocolStateEntry(
      protocolState: ProtocolState(
        protocolId: row['ps_protocol_id'] as int,
        stateId: row['ps_state_id'] as int,
        defaultValue: row['ps_default_value'] as String?,
        currentValue: row['ps_current_value'] as String?,
        minimum: (row['ps_minimum'] as num?)?.toDouble(),
        maximum: (row['ps_maximum'] as num?)?.toDouble(),
        step: (row['ps_step'] as num?)?.toDouble(),
        options: row['ps_options'] as String,
        unit: row['ps_unit'] as String?,
        note: row['ps_note'] as String?,
      ),
      state: State(
        id: row['state_id'] as int,
        code: row['state_code'] as String,
        name: row['state_name'] as String,
        type: row['state_type'] as String,
      ),
    );
  }

  ProtocolButtonEntry _mapButtonEntry(Map<String, Object?> row) {
    return ProtocolButtonEntry(
      protocolButton: ProtocolButton(
        protocolId: row['pb_protocol_id'] as int,
        buttonId: row['pb_button_id'] as int,
        note: row['pb_note'] as String?,
      ),
      button: Button(
        id: row['button_id'] as int,
        code: row['button_code'] as String,
        name: row['button_name'] as String,
      ),
    );
  }
}
