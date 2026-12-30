import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';

import 'application/migration/apply/usecase.dart';
import 'application/remate/catalog/usecase.dart';
import 'application/remate/device/usecase.dart';
import 'domain/models/remate/device_details.dart';
import 'domain/models/remate/scanned_device.dart';
import 'infrastructure/remate/device/callback.dart';
import 'infrastructure/remate/encoder/mapper.dart';
import 'infrastructure/repository/brand/sqlite.dart';
import 'infrastructure/repository/brand_family_protocol/sqlite.dart';
import 'infrastructure/repository/button/sqlite.dart';
import 'infrastructure/repository/family/sqlite.dart';
import 'infrastructure/repository/migration/sqlite.dart';
import 'infrastructure/repository/protocol/sqlite.dart';
import 'infrastructure/repository/protocol_state/sqlite.dart';
import 'infrastructure/repository/protocol_state_current/sqlite.dart';
import 'infrastructure/repository/state/sqlite.dart';
import 'infrastructure/utility/db/migration_queries.dart';
import 'infrastructure/utility/db/sqlite_direct.dart';
import 'infrastructure/utility/logger/plain.dart';
import 'presentation/app/app.dart';
import 'presentation/app/di.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  const logger = PlainLogger();
  final database = await openDatabase('${await getDatabasesPath()}/remate.db');
  final db = SqliteDirectDb(database);
  final migrationQueries = await loadMigrationQueries(rootBundle);

  final migrationRepository = SqliteMigrationRepository(db, logger);
  final brandRepository = SqliteBrandRepository(db, logger);
  final familyRepository = SqliteFamilyRepository(db, logger);
  final stateRepository = SqliteStateRepository(db, logger);
  final buttonRepository = SqliteButtonRepository(db, logger);
  final protocolRepository = SqliteProtocolRepository(db, logger);
  final protocolStateRepository = SqliteProtocolStateRepository(db, logger);
  final protocolStateCurrentRepository = SqliteProtocolStateCurrentRepository(
    db,
    logger,
  );
  final brandFamilyProtocolRepository = SqliteBrandFamilyProtocolRepository(
    db,
    logger,
  );

  final applyMigration = ApplyMigrationUsecase(
    logger: logger,
    migrationRepository: migrationRepository,
    db: db,
    migrationQueries: migrationQueries,
  );
  final catalog = CatalogUsecase(
    logger: logger,
    brandRepository: brandRepository,
    familyRepository: familyRepository,
    protocolRepository: protocolRepository,
    brandFamilyProtocolRepository: brandFamilyProtocolRepository,
    buttonRepository: buttonRepository,
    stateRepository: stateRepository,
    protocolStateRepository: protocolStateRepository,
  );
  final encoder = EncoderMapper(logger);

  // Wire the real BLE scan/connect/send/read callbacks here at composition.
  final ble = _UnwiredBleCallbacks();
  final callbackDevice = CallbackDevice(
    logger,
    isConnectedFn: ble.isConnected,
    sendCommandFn: ble.sendCommand,
    readDetailsFn: ble.readDetails,
    scanDevicesFn: ble.scanDevices,
    connectDeviceFn: ble.connect,
  );
  final device = DeviceUsecase(
    logger: logger,
    protocolRepository: protocolRepository,
    protocolStateCurrentRepository: protocolStateCurrentRepository,
    encoder: encoder,
    device: callbackDevice,
  );

  runApp(
    RemateApp(
      dependencies: AppDependencies(
        applyMigration: applyMigration,
        catalog: catalog,
        device: device,
      ),
    ),
  );
}

final class _UnwiredBleCallbacks {
  bool isConnected() => false;

  Future<void> sendCommand(List<int> waveform) async {
    throw StateError('BLE handler is not wired yet.');
  }

  Future<DeviceDetails> readDetails() async {
    throw StateError('BLE handler is not wired yet.');
  }

  Stream<List<ScannedDevice>> scanDevices() => Stream.value(const []);

  Future<void> connect(String deviceId) async {
    throw StateError('BLE handler is not wired yet.');
  }
}
