import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/application/migration/apply/usecase.dart';
import 'package:mobile/application/remate/device/usecase.dart';
import 'package:mobile/domain/contracts/remate/device.dart' as device_contract;
import 'package:mobile/domain/contracts/remate/encoder.dart';
import 'package:mobile/domain/contracts/utility/logger.dart';
import 'package:mobile/domain/models/logger/meta.dart';
import 'package:mobile/domain/models/remate/device_details.dart';
import 'package:mobile/domain/models/remate/protocol_view.dart';
import 'package:mobile/domain/models/remate/scanned_device.dart';
import 'package:mobile/infrastructure/remate/encoder/mapper.dart';
import 'package:mobile/infrastructure/repository/migration/sqlite.dart';
import 'package:mobile/infrastructure/repository/protocol/sqlite.dart';
import 'package:mobile/infrastructure/repository/protocol_state_current/sqlite.dart';
import 'package:mobile/infrastructure/utility/db/sqlite_direct.dart';
import 'package:mobile/infrastructure/utility/logger/plain.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  test(
    'migration usecase applies all migrations once and tracks the latest',
    () async {
      final database = await databaseFactoryFfi.openDatabase(
        inMemoryDatabasePath,
      );
      addTearDown(database.close);
      final db = SqliteDirectDb(database);
      final logger = _RecordingLogger();
      final repository = SqliteMigrationRepository(db, logger);
      final usecase = ApplyMigrationUsecase(
        logger: logger,
        migrationRepository: repository,
        db: db,
        migrationQueries: _readMigrationQueries(),
      );

      await usecase.apply();

      expect(logger.errors, isEmpty);
      final row = await repository.read();
      expect(row?.version, 36);
      final protocols = await db.query(
        'SELECT COUNT(*) AS total FROM protocols',
      );
      expect(protocols.first['total'], greaterThan(0));
      expect(
        (await db.query('SELECT COUNT(*) AS total FROM migrations'))
            .first['total'],
        1,
      );

      await usecase.apply();
      expect(logger.errors, isEmpty);
      expect(await repository.read(), isNotNull);
    },
  );

  test(
    'stateful command resolves previous state and persists current values',
    () async {
      final database = await databaseFactoryFfi.openDatabase(
        inMemoryDatabasePath,
      );
      addTearDown(database.close);
      final db = SqliteDirectDb(database);
      final logger = _RecordingLogger();
      final migrationRepository = SqliteMigrationRepository(db, logger);
      final apply = ApplyMigrationUsecase(
        logger: logger,
        migrationRepository: migrationRepository,
        db: db,
        migrationQueries: _readMigrationQueries(),
      );
      await apply.apply();

      final protocolRepository = SqliteProtocolRepository(db, logger);
      final currentRepository = SqliteProtocolStateCurrentRepository(
        db,
        logger,
      );
      final encoder = _FakeEncoder();
      final sent = <List<int>>[];
      final coreDevice = _FakeDevice(onSend: sent.add);
      final usecase = DeviceUsecase(
        logger: logger,
        protocolRepository: protocolRepository,
        protocolStateCurrentRepository: currentRepository,
        encoder: encoder,
        device: coreDevice,
      );
      final view = await protocolRepository.readViewByCode('AIRTON');
      expect(view, isNotNull);
      final protocolId = view!.protocol.id;

      await usecase.sendStatefulCommand(protocolId, {
        'power': true,
        'temperature': 20,
      });

      expect(sent, hasLength(1));
      expect(encoder.previous?['power'], false);
      expect(encoder.previous?['temperature'], 16);
      final currentRows = await db.query(
        '''SELECT ps.current_value, s.code FROM protocol_state ps
         JOIN states s ON s.id = ps.state_id
         WHERE ps.protocol_id = ? AND s.code IN ('power', 'temperature')''',
        [protocolId],
      );
      expect(
        {for (final row in currentRows) row['code']: row['current_value']},
        {'power': 'true', 'temperature': '20'},
      );

      await usecase.sendStatefulCommand(protocolId, {'temperature': 21});
      expect(encoder.previous?['power'], true);
      expect(encoder.previous?['temperature'], 20);
      expect(sent, hasLength(2));
    },
  );

  test(
    'stateless command loads the protocol view and sends the waveform',
    () async {
      final database = await databaseFactoryFfi.openDatabase(
        inMemoryDatabasePath,
      );
      addTearDown(database.close);
      final db = SqliteDirectDb(database);
      final logger = _RecordingLogger();
      await ApplyMigrationUsecase(
        logger: logger,
        migrationRepository: SqliteMigrationRepository(db, logger),
        db: db,
        migrationQueries: _readMigrationQueries(),
      ).apply();
      final protocolRepository = SqliteProtocolRepository(db, logger);
      final view = await protocolRepository.readViewByCode('JVC');
      expect(view, isNotNull);
      final sent = <List<int>>[];
      final usecase = DeviceUsecase(
        logger: logger,
        protocolRepository: protocolRepository,
        protocolStateCurrentRepository: SqliteProtocolStateCurrentRepository(
          db,
          logger,
        ),
        encoder: const EncoderMapper(PlainLogger()),
        device: _FakeDevice(onSend: sent.add),
      );
      final button = view!.buttons.first.button.code;
      await usecase.sendStatelessCommand(view.protocol.id, button);
      expect(sent.single, isNotEmpty);
    },
  );
}

Map<String, String> _readMigrationQueries() {
  final directory = Directory('database/migrations');
  final files =
      directory
          .listSync()
          .whereType<File>()
          .where((file) => file.path.endsWith('.sql'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  return {
    for (final file in files)
      file.uri.pathSegments.last: file.readAsStringSync(),
  };
}

final class _FakeEncoder implements Encoder {
  Map<String, Object?>? previous;
  Map<String, Object?>? target;

  @override
  List<int> encodeStateless(ProtocolView protocol, String button) => [10];

  @override
  List<int> encodeStateful(
    ProtocolView protocol,
    Map<String, Object?> targetState, [
    Map<String, Object?>? previousState,
  ]) {
    target = targetState;
    previous = previousState;
    return [20];
  }
}

final class _FakeDevice implements device_contract.Device {
  _FakeDevice({required this.onSend});

  final void Function(List<int> waveform) onSend;

  @override
  bool isConnected() => true;

  @override
  Future<void> sendCommand(List<int> waveform) async => onSend(waveform);

  @override
  Future<DeviceDetails> readDetails() async => const DeviceDetails(
    protocolVersion: 1,
    firmwareVersion: '1.0.0',
    hardwareMac: 'AA:BB:CC:DD:EE:FF',
  );

  @override
  Future<void> prepareBluetooth() async {}

  @override
  Stream<List<ScannedDevice>> scanDevices() =>
      Stream.value(const <ScannedDevice>[]);

  @override
  Future<void> connect(String deviceId) async {}

  @override
  Future<void> disconnect() async {}
}

final class _RecordingLogger implements Logger {
  final errors = <(String, LogMeta?)>[];

  @override
  void error(String tag, String message, {LogMeta? meta}) {
    errors.add((tag, meta));
  }

  @override
  void warn(String tag, String message, {LogMeta? meta}) {}

  @override
  void info(String tag, String message, {LogMeta? meta}) {}

  @override
  void debug(String tag, String message, {LogMeta? meta}) {}
}
