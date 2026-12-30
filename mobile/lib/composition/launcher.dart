import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../infrastructure/utility/db/migration_queries.dart';
import '../infrastructure/utility/logger/plain.dart';
import 'application/wiring.dart';
import 'infrastructure/database.dart';
import 'infrastructure/wiring.dart';
import 'presentation/wiring.dart';

Future<void> launch() async {
  WidgetsFlutterBinding.ensureInitialized();
  const logger = PlainLogger();
  final db = await openAppDatabase();
  final migrationQueries = await loadMigrationQueries(rootBundle);
  final infrastructure = wireInfrastructure(db: db, logger: logger);
  final application = wireApplication(
    infrastructure: infrastructure,
    logger: logger,
    migrationQueries: migrationQueries,
  );
  runApp(wirePresentation(application: application));
}
