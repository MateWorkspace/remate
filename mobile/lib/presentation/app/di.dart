import 'package:flutter/widgets.dart';

import '../../application/migration/apply/usecase.dart';
import '../../application/remate/catalog/usecase.dart';
import '../../application/remate/device/usecase.dart';

final class AppDependencies {
  const AppDependencies({
    required this.applyMigration,
    required this.catalog,
    required this.device,
  });

  final ApplyMigrationUsecase applyMigration;
  final CatalogUsecase catalog;
  final DeviceUsecase device;
}

final class AppScope extends InheritedWidget {
  const AppScope({super.key, required this.dependencies, required super.child});

  final AppDependencies dependencies;

  static AppDependencies of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope is missing above this context.');
    return scope!.dependencies;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) =>
      oldWidget.dependencies != dependencies;
}
