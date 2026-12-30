import 'package:flutter/material.dart';

import '../../../../application/remate/catalog/usecase.dart';
import '../../../../application/remate/device/usecase.dart';
import '../../../../domain/models/remate/brand_family_protocol_view.dart';
import '../../../../domain/models/remate/protocol_view.dart';
import '../../router.dart';
import '../../shared/widgets/family_icon.dart';
import '../../shared/widgets/remate_toast.dart';
import '../../theme.dart';
import 'remote_controller.dart';
import 'widgets/dynamic_remote.dart';
import 'widgets/remote_selector_sheet.dart';

class RemotePage extends StatefulWidget {
  const RemotePage({super.key, required this.catalog, required this.device});

  final CatalogUsecase catalog;
  final DeviceUsecase device;

  @override
  State<RemotePage> createState() => _RemotePageState();
}

class _RemotePageState extends State<RemotePage> {
  late final RemoteController _controller;
  int _lastErrorSerial = 0;
  int _lastDisconnectSerial = 0;
  bool _showingDisconnectDialog = false;

  @override
  void initState() {
    super.initState();
    _controller = RemoteController(
      catalog: widget.catalog,
      device: widget.device,
    )..addListener(_onChanged);
    _controller.startConnectionWatch();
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
    if (_controller.disconnectSerial != _lastDisconnectSerial) {
      _lastDisconnectSerial = _controller.disconnectSerial;
      _handleUnexpectedDisconnect();
    }
    setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_onChanged);
    _controller.dispose();
    super.dispose();
  }

  Future<void> _chooseRemote() async {
    final selected = await showModalBottomSheet<BrandFamilyProtocolView>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      enableDrag: true,
      builder: (_) => RemoteSelectorSheet(catalog: widget.catalog),
    );
    if (selected == null || !mounted || _showingDisconnectDialog) return;
    await _controller.selectProtocol(
      selected.protocol.id,
      label: '${selected.brand.name} - ${selected.protocol.name}',
      familySlug: selected.family.slug,
    );
  }

  Future<void> _disconnect() async {
    if (_controller.disconnecting) return;
    final disconnected = await _controller.disconnect();
    if (!mounted || !disconnected) return;
    Navigator.of(context).pushReplacementNamed(AppRoutes.connect);
  }

  Future<void> _handleUnexpectedDisconnect() async {
    if (_showingDisconnectDialog || !mounted) return;
    _showingDisconnectDialog = true;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        final theme = Theme.of(dialogContext);
        return PopScope(
          canPop: false,
          child: AlertDialog(
            backgroundColor: RemateColors.white,
            surfaceTintColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            title: Text(
              'Connection lost',
              style: theme.textTheme.titleLarge?.copyWith(
                color: RemateColors.brown,
                fontWeight: FontWeight.w700,
              ),
            ),
            content: Text(
              'Your Remate was disconnected. Reconnect from the next screen.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: RemateColors.brown,
                height: 1.4,
              ),
            ),
            actions: [
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(88, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                ),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      },
    );
    if (!mounted) return;
    Navigator.of(context)
        .pushNamedAndRemoveUntil(AppRoutes.connect, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final protocol = _controller.protocol;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: _controller.disconnecting ? null : _disconnect,
                    tooltip: 'Disconnect',
                    icon: const Icon(Icons.link_off),
                    style: IconButton.styleFrom(
                      backgroundColor: RemateColors.powerOff.withValues(
                        alpha: 0.10,
                      ),
                      foregroundColor: RemateColors.powerOff,
                      disabledForegroundColor: RemateColors.powerOff.withValues(
                        alpha: 0.4,
                      ),
                      minimumSize: const Size(48, 48),
                      shape: const CircleBorder(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Material(
                      color: RemateColors.cream,
                      borderRadius: BorderRadius.circular(18),
                      child: InkWell(
                        onTap: _chooseRemote,
                        borderRadius: BorderRadius.circular(18),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                _controller.selectedFamilySlug == null
                                    ? Icons.block
                                    : familyIconFor(
                                        _controller.selectedFamilySlug,
                                      ),
                                color: RemateColors.brown,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  _controller.selectedLabel ?? 'Not selected',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(
                                        color: RemateColors.brown,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                              ),
                              const Icon(
                                Icons.keyboard_arrow_down,
                                color: RemateColors.brown,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(child: _buildBody(protocol)),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(ProtocolView? protocol) {
    if (_controller.loading) {
      return const Center(
        child: CircularProgressIndicator(color: RemateColors.brown),
      );
    }
    if (protocol == null) {
      return const _NoRemoteSelected();
    }
    return DynamicRemote(
      protocol: protocol,
      state: _controller.state,
      sending: _controller.sending,
      onStateChanged: _controller.setStateValue,
      onAction: _controller.triggerAction,
      onButton: _controller.sendButton,
    );
  }
}

class _NoRemoteSelected extends StatelessWidget {
  const _NoRemoteSelected();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'lib/presentation/app/shared/assets/think.png',
              height: 150,
              fit: BoxFit.contain,
              excludeFromSemantics: true,
            ),
            const SizedBox(height: 16),
            Text(
              'Choose your remote first',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: RemateColors.brown,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
