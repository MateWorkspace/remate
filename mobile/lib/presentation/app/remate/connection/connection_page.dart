import 'package:flutter/material.dart';

import '../../../../application/remate/device/usecase.dart';
import '../../router.dart';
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

  @override
  void initState() {
    super.initState();
    _controller = ConnectionController(widget.device)
      ..addListener(_onChanged)
      ..start();
  }

  void _onChanged() {
    if (mounted) setState(() {});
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
    Navigator.of(context).pushReplacementNamed(AppRoutes.remote);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Connect your remate',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: RemateColors.brown,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Ensure your remate is connected to a powered USB type-C/lightning port, could be directly to your phone!',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: RemateColors.brown,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),
              if (_controller.error != null) ...[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: RemateColors.peach,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: RemateColors.brown,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _controller.error!,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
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
        icon: Icons.settings_remote,
        message: 'No remate devices found nearby.',
        actionLabel: 'Scan again',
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
