import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../infrastructure/utility/logger/plain.dart';
import 'application/wiring.dart';
import 'infrastructure/database.dart';
import 'infrastructure/wiring.dart';
import 'presentation/wiring.dart';

Future<void> launch() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  const logger = PlainLogger();
  final db = await openAppDatabase();
  final infrastructure = wireInfrastructure(db: db, logger: logger);
  final application = await wireApplication(
    infrastructure: infrastructure,
    logger: logger,
  );
  runApp(wirePresentation(application: application));
}
