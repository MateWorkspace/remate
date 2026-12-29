import '../../../domain/contracts/repository/pagination.dart';
import '../../../domain/contracts/repository/protocol_state.dart';
import '../../../domain/contracts/utility/db.dart';
import '../../../domain/contracts/utility/logger.dart';
import '../../../domain/models/schema/protocol.dart';
import '../../../domain/models/schema/protocol_state.dart';
import '../../../domain/models/schema/state.dart';
import 'sqlite_query.dart';

final class SqliteProtocolStateRepository implements ProtocolStateRepository {
  const SqliteProtocolStateRepository(this._db, this._logger);

  final Db _db;
  final Logger _logger;

  static const _tag = 'SqliteProtocolStateRepository';

  @override
  Future<ProtocolStateView> create(ProtocolState value, {Db? db}) async {
    Db activeDb = _db;
    if (db != null) {
      activeDb = db;
    }
    try {
      final query = buildCreateProtocolState(value);
      await activeDb.execute(query.sql, query.parameters);
      final view = await _read(activeDb, value.protocolId, value.stateId);
      if (view == null) {
        throw StateError(
          'Protocol state (${value.protocolId}, ${value.stateId}) '
          'was not found after creation.',
        );
      }
      return view;
    } catch (error) {
      _logger.error(
        '$_tag/create',
        'Failed to create protocol state',
        meta: {'protocolState': value.toMap(), 'error': error.toString()},
      );
      rethrow;
    }
  }

  @override
  Future<ProtocolStateView?> read({
    required int protocolId,
    required int stateId,
    Db? db,
  }) async {
    Db activeDb = _db;
    if (db != null) {
      activeDb = db;
    }
    try {
      return await _read(activeDb, protocolId, stateId);
    } catch (error) {
      _logger.error(
        '$_tag/read',
        'Failed to read protocol state',
        meta: {
          'protocolId': protocolId,
          'stateId': stateId,
          'error': error.toString(),
        },
      );
      rethrow;
    }
  }

  @override
  Future<ProtocolStateView> update(
    int protocolId,
    int stateId,
    ProtocolStateUpdate value, {
    Db? db,
  }) async {
    Db activeDb = _db;
    if (db != null) {
      activeDb = db;
    }
    try {
      final query = buildUpdateProtocolState(protocolId, stateId, value);
      if (query != null) {
        final affected = await activeDb.execute(query.sql, query.parameters);
        if (affected == 0) {
          throw StateError(
            'Protocol state ($protocolId, $stateId) was not found.',
          );
        }
      }
      final view = await _read(activeDb, protocolId, stateId);
      if (view == null) {
        throw StateError(
          'Protocol state ($protocolId, $stateId) was not found.',
        );
      }
      return view;
    } catch (error) {
      _logger.error(
        '$_tag/update',
        'Failed to update protocol state',
        meta: {
          'protocolId': protocolId,
          'stateId': stateId,
          'update': value.toMap(),
          'error': error.toString(),
        },
      );
      rethrow;
    }
  }

  @override
  Future<void> delete({
    required int protocolId,
    required int stateId,
    Db? db,
  }) async {
    Db activeDb = _db;
    if (db != null) {
      activeDb = db;
    }
    try {
      final query = buildDeleteProtocolState(protocolId, stateId);
      final affected = await activeDb.execute(query.sql, query.parameters);
      if (affected == 0) {
        _logger.warn(
          '$_tag/delete',
          'Protocol state delete affected no rows',
          meta: {'protocolId': protocolId, 'stateId': stateId},
        );
      }
    } catch (error) {
      _logger.error(
        '$_tag/delete',
        'Failed to delete protocol state',
        meta: {
          'protocolId': protocolId,
          'stateId': stateId,
          'error': error.toString(),
        },
      );
      rethrow;
    }
  }

  @override
  Future<Page<ProtocolStateView>> list(
    PageRequest request, {
    int? protocolId,
    int? stateId,
    Db? db,
  }) async {
    Db activeDb = _db;
    if (db != null) {
      activeDb = db;
    }
    try {
      final query = buildListProtocolStates(
        request,
        protocolId: protocolId,
        stateId: stateId,
      );
      final countQuery = buildCountProtocolStates(
        protocolId: protocolId,
        stateId: stateId,
      );
      final rows = await activeDb.query(query.sql, query.parameters);
      final countRows = await activeDb.query(
        countQuery.sql,
        countQuery.parameters,
      );
      final total = countRows.isEmpty ? 0 : countRows.first['total'] as int;
      return Page(
        items: rows.map(_mapView).toList(),
        total: total,
        request: request,
      );
    } catch (error) {
      _logger.error(
        '$_tag/list',
        'Failed to list protocol states',
        meta: {
          'protocolId': protocolId,
          'stateId': stateId,
          'page': request.page,
          'pageSize': request.pageSize,
          'error': error.toString(),
        },
      );
      rethrow;
    }
  }

  Future<ProtocolStateView?> _read(Db db, int protocolId, int stateId) async {
    final query = buildReadProtocolState(protocolId, stateId);
    final rows = await db.query(query.sql, query.parameters);
    return rows.isEmpty ? null : _mapView(rows.first);
  }

  ProtocolStateView _mapView(Map<String, Object?> row) {
    return ProtocolStateView(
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
      protocol: Protocol(
        id: row['protocol_id'] as int,
        code: row['protocol_code'] as String,
        name: row['protocol_name'] as String,
        description: row['protocol_description'] as String,
        statefulness: row['protocol_statefulness'] as String,
      ),
      state: State(
        id: row['state_id'] as int,
        code: row['state_code'] as String,
        name: row['state_name'] as String,
        type: row['state_type'] as String,
      ),
    );
  }
}
