import '../../../domain/contracts/repository/protocol_state_current.dart';
import '../../../domain/contracts/utility/db.dart';
import '../../../domain/contracts/utility/logger.dart';
import 'sqlite_query.dart';

final class SqliteProtocolStateCurrentRepository
    implements ProtocolStateCurrentRepository {
  const SqliteProtocolStateCurrentRepository(this._db, this._logger);

  final Db _db;
  final Logger _logger;

  static const _tag = 'SqliteProtocolStateCurrentRepository';

  @override
  Future<void> updateCurrentValues(
    int protocolId,
    Map<int, String?> currentValues,
  ) async {
    if (currentValues.isEmpty) {
      return;
    }
    try {
      await _db.tx((tx) async {
        for (final entry in currentValues.entries) {
          final query = buildUpdateProtocolStateCurrent(
            protocolId,
            entry.key,
            entry.value,
          );
          final affected = await tx.execute(query.sql, query.parameters);
          if (affected == 0) {
            throw StateError(
              'Protocol state ($protocolId, ${entry.key}) was not found.',
            );
          }
        }
      });
    } catch (error) {
      _logger.error(
        '$_tag/updateCurrentValues',
        'Failed to update protocol state current values',
        meta: {
          'protocolId': protocolId,
          'stateIds': currentValues.keys.toList(),
          'error': error.toString(),
        },
      );
      rethrow;
    }
  }
}
