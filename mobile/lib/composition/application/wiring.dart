import '../../application/migration/apply/usecase.dart';
import '../../application/remate/catalog/usecase.dart';
import '../../application/remate/device/usecase.dart';
import '../../domain/contracts/utility/logger.dart';
import '../infrastructure/wiring.dart';

final class ApplicationDependencies {
  const ApplicationDependencies({
    required this.applyMigration,
    required this.catalog,
    required this.device,
  });

  final ApplyMigrationUsecase applyMigration;
  final CatalogUsecase catalog;
  final DeviceUsecase device;
}

ApplicationDependencies wireApplication({
  required InfrastructureDependencies infrastructure,
  required Logger logger,
  required Map<String, String> migrationQueries,
}) {
  final applyMigration = ApplyMigrationUsecase(
    logger: logger,
    migrationRepository: infrastructure.migrationRepository,
    db: infrastructure.db,
    migrationQueries: migrationQueries,
  );
  final catalog = CatalogUsecase(
    logger: logger,
    brandRepository: infrastructure.brandRepository,
    familyRepository: infrastructure.familyRepository,
    protocolRepository: infrastructure.protocolRepository,
    brandFamilyProtocolRepository: infrastructure.brandFamilyProtocolRepository,
    buttonRepository: infrastructure.buttonRepository,
    stateRepository: infrastructure.stateRepository,
    protocolStateRepository: infrastructure.protocolStateRepository,
  );
  final device = DeviceUsecase(
    logger: logger,
    protocolRepository: infrastructure.protocolRepository,
    protocolStateCurrentRepository:
        infrastructure.protocolStateCurrentRepository,
    encoder: infrastructure.encoder,
    device: infrastructure.device,
  );
  return ApplicationDependencies(
    applyMigration: applyMigration,
    catalog: catalog,
    device: device,
  );
}
