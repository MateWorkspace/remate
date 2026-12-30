import 'package:flutter/material.dart';

import 'di.dart';
import 'remate/connection/connection_page.dart';
import 'remate/remote/remote_page.dart';
import 'remate/splash/splash_page.dart';

abstract final class AppRoutes {
  static const splash = '/';
  static const connect = '/connect';
  static const remote = '/remote';
}

Route<dynamic> generateAppRoute(
  RouteSettings settings,
  AppDependencies dependencies,
) {
  return switch (settings.name) {
    AppRoutes.connect => MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => ConnectionPage(device: dependencies.device),
    ),
    AppRoutes.remote => MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => RemotePage(
        catalog: dependencies.catalog,
        device: dependencies.device,
      ),
    ),
    _ => MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => SplashPage(
        applyMigration: dependencies.applyMigration,
        device: dependencies.device,
      ),
    ),
  };
}
