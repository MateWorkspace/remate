import 'package:flutter/material.dart';

import 'di.dart';
import 'router.dart';
import 'theme.dart';

class RemateApp extends StatelessWidget {
  const RemateApp({super.key, required this.dependencies});

  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      dependencies: dependencies,
      child: MaterialApp(
        title: 'Remate',
        debugShowCheckedModeBanner: false,
        theme: buildRemateTheme(),
        initialRoute: AppRoutes.splash,
        onGenerateRoute: (settings) => generateAppRoute(settings, dependencies),
      ),
    );
  }
}
