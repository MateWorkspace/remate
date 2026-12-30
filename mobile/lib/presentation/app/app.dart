import 'package:flutter/material.dart';

import 'di.dart';
import 'router.dart';
import 'shared/widgets/remate_toast.dart';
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
        builder: (context, child) => NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            final metrics = notification.metrics;
            final isVertical = metrics.axis == Axis.vertical;
            final scrolledDown =
                (notification is ScrollUpdateNotification &&
                    (notification.scrollDelta ?? 0) > 0) ||
                (notification is OverscrollNotification &&
                    notification.overscroll > 0);
            if (isVertical && scrolledDown) {
              RemateToast.dismiss();
            }
            return false;
          },
          child: child ?? const SizedBox.shrink(),
        ),
      ),
    );
  }
}
