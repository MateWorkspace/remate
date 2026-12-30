import 'package:flutter/material.dart';

import '../../../../application/remate/device/usecase.dart';
import '../../router.dart';
import '../../shared/widgets/remate_toast.dart';
import '../../shared/widgets/status_view.dart';
import '../../theme.dart';
import 'connection_controller.dart';
import 'widgets/device_tile.dart';

class ConnectionPage extends StatefulWidget {
  const ConnectionPage({super.key, required this.device});

  final DeviceUsecase device;

  @override
  State<ConnectionPage> createState() => _ConnectionPageState();
}

class _ConnectionPageState extends State<ConnectionPage> {
  late final ConnectionController _controller;
  int _lastErrorSerial = 0;

  @override
  void initState() {
    super.initState();
    _controller = ConnectionController(widget.device)
      ..addListener(_onChanged)
      ..start();
  }

  void _onChanged() {
    if (!mounted) return;
    if (_controller.errorSerial != _lastErrorSerial) {
      _lastErrorSerial = _controller.errorSerial;
      final message = _controller.error;
      if (message != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) RemateToast.showError(context, message);
        });
      }
    }
    setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_onChanged);
    _controller.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    final connected = await _controller.connectSelected();
    if (!mounted || !connected) return;
    RemateToast.showSuccess(context, 'Remate connected');
    Navigator.of(context).pushReplacementNamed(AppRoutes.remote);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _UpperBodyIllustration(),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Connect your Remate!',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: RemateColors.brown,
                            height: 1.15,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Make sure your Remate is powered on. The device will appear below shortly.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: RemateColors.brown,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Expanded(child: _buildList()),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _controller.canContinue ? _continue : null,
                child: _controller.connecting
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: RemateColors.white,
                        ),
                      )
                    : const Text('Continue'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildList() {
    if (_controller.devices.isEmpty) {
      if (_controller.scanning) {
        return const StatusView(
          icon: Icons.bluetooth_searching,
          message: 'Looking for nearby remates...',
        );
      }
      return StatusView(
        imageAsset: 'lib/presentation/app/shared/assets/no_data.png',
        imageHeight: 140,
        message: 'No remate devices found nearby',
        actionLabel: 'Retry',
        onAction: _controller.start,
      );
    }
    return RefreshIndicator(
      color: RemateColors.brown,
      onRefresh: () async => _controller.start(),
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: _controller.devices.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final device = _controller.devices[index];
          return DeviceTile(
            device: device,
            selected: _controller.selected?.id == device.id,
            onTap: () => _controller.select(device),
          );
        },
      ),
    );
  }
}

/// Keeps only the top part of the artwork so the header shows a half-body.
class _UpperBodyIllustration extends StatelessWidget {
  const _UpperBodyIllustration();

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: Align(
        alignment: Alignment.topCenter,
        heightFactor: 0.62,
        child: Image.asset(
          'lib/presentation/app/shared/assets/aha_front.png',
          width: 102,
          fit: BoxFit.fitWidth,
          excludeFromSemantics: true,
        ),
      ),
    );
  }
}
