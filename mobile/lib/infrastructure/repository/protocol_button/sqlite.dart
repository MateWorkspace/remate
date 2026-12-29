import '../../../domain/contracts/repository/pagination.dart';
import '../../../domain/contracts/repository/protocol_button.dart';
import '../../../domain/contracts/utility/db.dart';
import '../../../domain/contracts/utility/logger.dart';
import '../../../domain/models/schema/button.dart';
import '../../../domain/models/schema/protocol.dart';
import '../../../domain/models/schema/protocol_button.dart';
import 'sqlite_query.dart';

final class SqliteProtocolButtonRepository implements ProtocolButtonRepository {
  const SqliteProtocolButtonRepository(this._db, this._logger);

  final Db _db;
  final Logger _logger;

  static const _tag = 'SqliteProtocolButtonRepository';

  @override
  Future<ProtocolButtonView> create(ProtocolButton value, {Db? db}) async {
    Db activeDb = _db;
    if (db != null) {
      activeDb = db;
    }
    try {
      final query = buildCreateProtocolButton(value);
      await activeDb.execute(query.sql, query.parameters);
      final view = await _read(activeDb, value.protocolId, value.buttonId);
      if (view == null) {
        throw StateError(
          'Protocol button (${value.protocolId}, ${value.buttonId}) '
          'was not found after creation.',
        );
      }
      return view;
    } catch (error) {
      _logger.error(
        '$_tag/create',
        'Failed to create protocol button',
        meta: {'protocolButton': value.toMap(), 'error': error.toString()},
      );
      rethrow;
    }
  }

  @override
  Future<ProtocolButtonView?> read({
    required int protocolId,
    required int buttonId,
    Db? db,
  }) async {
    Db activeDb = _db;
    if (db != null) {
      activeDb = db;
    }
    try {
      return await _read(activeDb, protocolId, buttonId);
    } catch (error) {
      _logger.error(
        '$_tag/read',
        'Failed to read protocol button',
        meta: {
          'protocolId': protocolId,
          'buttonId': buttonId,
          'error': error.toString(),
        },
      );
      rethrow;
    }
  }

  @override
  Future<ProtocolButtonView> update(
    int protocolId,
    int buttonId,
    ProtocolButtonUpdate value, {
    Db? db,
  }) async {
    Db activeDb = _db;
    if (db != null) {
      activeDb = db;
    }
    try {
      final query = buildUpdateProtocolButton(protocolId, buttonId, value);
      if (query != null) {
        final affected = await activeDb.execute(query.sql, query.parameters);
        if (affected == 0) {
          throw StateError(
            'Protocol button ($protocolId, $buttonId) was not found.',
          );
        }
      }
      final view = await _read(activeDb, protocolId, buttonId);
      if (view == null) {
        throw StateError(
          'Protocol button ($protocolId, $buttonId) was not found.',
        );
      }
      return view;
    } catch (error) {
      _logger.error(
        '$_tag/update',
        'Failed to update protocol button',
        meta: {
          'protocolId': protocolId,
          'buttonId': buttonId,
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
    required int buttonId,
    Db? db,
  }) async {
    Db activeDb = _db;
    if (db != null) {
      activeDb = db;
    }
    try {
      final query = buildDeleteProtocolButton(protocolId, buttonId);
      final affected = await activeDb.execute(query.sql, query.parameters);
      if (affected == 0) {
        _logger.warn(
          '$_tag/delete',
          'Protocol button delete affected no rows',
          meta: {'protocolId': protocolId, 'buttonId': buttonId},
        );
      }
    } catch (error) {
      _logger.error(
        '$_tag/delete',
        'Failed to delete protocol button',
        meta: {
          'protocolId': protocolId,
          'buttonId': buttonId,
          'error': error.toString(),
        },
      );
      rethrow;
    }
  }

  @override
  Future<Page<ProtocolButtonView>> list(
    PageRequest request, {
    int? protocolId,
    int? buttonId,
    Db? db,
  }) async {
    Db activeDb = _db;
    if (db != null) {
      activeDb = db;
    }
    try {
      final query = buildListProtocolButtons(
        request,
        protocolId: protocolId,
        buttonId: buttonId,
      );
      final countQuery = buildCountProtocolButtons(
        protocolId: protocolId,
        buttonId: buttonId,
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
        'Failed to list protocol buttons',
        meta: {
          'protocolId': protocolId,
          'buttonId': buttonId,
          'page': request.page,
          'pageSize': request.pageSize,
          'error': error.toString(),
        },
      );
      rethrow;
    }
  }

  Future<ProtocolButtonView?> _read(Db db, int protocolId, int buttonId) async {
    final query = buildReadProtocolButton(protocolId, buttonId);
    final rows = await db.query(query.sql, query.parameters);
    return rows.isEmpty ? null : _mapView(rows.first);
  }

  ProtocolButtonView _mapView(Map<String, Object?> row) {
    return ProtocolButtonView(
      protocolButton: ProtocolButton(
        protocolId: row['pb_protocol_id'] as int,
        buttonId: row['pb_button_id'] as int,
        note: row['pb_note'] as String?,
      ),
      protocol: Protocol(
        id: row['protocol_id'] as int,
        code: row['protocol_code'] as String,
        name: row['protocol_name'] as String,
        description: row['protocol_description'] as String,
        statefulness: row['protocol_statefulness'] as String,
      ),
      button: Button(
        id: row['button_id'] as int,
        code: row['button_code'] as String,
        name: row['button_name'] as String,
      ),
    );
  }
}
