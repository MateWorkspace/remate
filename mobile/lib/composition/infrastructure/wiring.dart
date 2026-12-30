import '../../domain/contracts/remate/device.dart';
import '../../domain/contracts/remate/encoder.dart';
import '../../domain/contracts/repository/brand.dart';
import '../../domain/contracts/repository/brand_family_protocol.dart';
import '../../domain/contracts/repository/button.dart';
import '../../domain/contracts/repository/family.dart';
import '../../domain/contracts/repository/migration.dart';
import '../../domain/contracts/repository/protocol.dart';
import '../../domain/contracts/repository/protocol_state.dart';
import '../../domain/contracts/repository/protocol_state_current.dart';
import '../../domain/contracts/repository/state.dart';
import '../../domain/contracts/utility/db.dart';
import '../../domain/contracts/utility/logger.dart';
import '../../infrastructure/remate/device/callback.dart';
import '../../infrastructure/remate/encoder/mapper.dart';
import '../../infrastructure/repository/brand/sqlite.dart';
import '../../infrastructure/repository/brand_family_protocol/sqlite.dart';
import '../../infrastructure/repository/button/sqlite.dart';
import '../../infrastructure/repository/family/sqlite.dart';
import '../../infrastructure/repository/migration/sqlite.dart';
import '../../infrastructure/repository/protocol/sqlite.dart';
import '../../infrastructure/repository/protocol_state/sqlite.dart';
import '../../infrastructure/repository/protocol_state_current/sqlite.dart';
import '../../infrastructure/repository/state/sqlite.dart';
import 'ble.dart';

final class InfrastructureDependencies {
  const InfrastructureDependencies({
    required this.db,
    required this.migrationRepository,
    required this.brandRepository,
    required this.familyRepository,
    required this.stateRepository,
    required this.buttonRepository,
    required this.protocolRepository,
    required this.protocolStateRepository,
    required this.protocolStateCurrentRepository,
    required this.brandFamilyProtocolRepository,
    required this.encoder,
    required this.device,
  });

  final Db db;
  final MigrationRepository migrationRepository;
  final BrandRepository brandRepository;
  final FamilyRepository familyRepository;
  final StateRepository stateRepository;
  final ButtonRepository buttonRepository;
  final ProtocolRepository protocolRepository;
  final ProtocolStateRepository protocolStateRepository;
  final ProtocolStateCurrentRepository protocolStateCurrentRepository;
  final BrandFamilyProtocolRepository brandFamilyProtocolRepository;
  final Encoder encoder;
  final Device device;
}

InfrastructureDependencies wireInfrastructure({
  required Db db,
  required Logger logger,
}) {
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
  final encoder = EncoderMapper(logger);
  final ble = BleService(logger);
  final device = CallbackDevice(
    logger,
    isConnectedFn: ble.isConnected,
    sendCommandFn: ble.sendCommand,
    readDetailsFn: ble.readDetails,
    prepareBluetoothFn: ble.prepareBluetooth,
    scanDevicesFn: ble.scanDevices,
    connectDeviceFn: ble.connect,
    disconnectDeviceFn: ble.disconnect,
  );

  return InfrastructureDependencies(
    db: db,
    migrationRepository: migrationRepository,
    brandRepository: brandRepository,
    familyRepository: familyRepository,
    stateRepository: stateRepository,
    buttonRepository: buttonRepository,
    protocolRepository: protocolRepository,
    protocolStateRepository: protocolStateRepository,
    protocolStateCurrentRepository: protocolStateCurrentRepository,
    brandFamilyProtocolRepository: brandFamilyProtocolRepository,
    encoder: encoder,
    device: device,
  );
}
