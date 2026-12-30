import '../../presentation/app/app.dart';
import '../../presentation/app/di.dart';
import '../application/wiring.dart';

RemateApp wirePresentation({required ApplicationDependencies application}) {
  return RemateApp(
    dependencies: AppDependencies(
      applyMigration: application.applyMigration,
      catalog: application.catalog,
      device: application.device,
    ),
  );
}
