import 'package:flutter/material.dart';

import '../../../../application/migration/apply/usecase.dart';
import '../../../../application/remate/device/usecase.dart';
import '../../router.dart';
import '../../shared/widgets/status_view.dart';
import '../../theme.dart';
import 'splash_controller.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({
    super.key,
    required this.applyMigration,
    required this.device,
  });

  final ApplyMigrationUsecase applyMigration;
  final DeviceUsecase device;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  late final SplashController _controller;

  @override
  void initState() {
    super.initState();
    _controller = SplashController(widget.applyMigration, widget.device)
      ..addListener(_onChanged);
    _controller.initialize();
  }

  void _onChanged() {
    if (!mounted) return;
    if (_controller.ready) {
      Navigator.of(context).pushReplacementNamed(AppRoutes.connect);
    } else {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onChanged);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: Image.asset(
                    'lib/presentation/app/shared/assets/remate_icon.png',
                    width: 112,
                    height: 112,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Remate',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: RemateColors.brown,
                  ),
                ),
                const SizedBox(height: 32),
                if (_controller.loading)
                  const SizedBox(
                    width: 28,
                    height: 28,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      color: RemateColors.brown,
                    ),
                  ),
                if (!_controller.loading && _controller.error != null)
                  SizedBox(
                    width: 320,
                    child: StatusView(
                      icon: Icons.error_outline,
                      message: _controller.error!,
                      actionLabel: 'Retry',
                      onAction: _controller.initialize,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
