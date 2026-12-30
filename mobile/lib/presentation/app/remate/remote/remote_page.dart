import 'package:flutter/material.dart';

import '../../../../application/remate/catalog/usecase.dart';
import '../../../../application/remate/device/usecase.dart';
import '../../../../domain/models/remate/brand_family_protocol_view.dart';
import '../../../../domain/models/remate/protocol_view.dart';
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

  @override
  void initState() {
    super.initState();
    _controller = RemoteController(
      catalog: widget.catalog,
      device: widget.device,
    )..addListener(_onChanged);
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

  Future<void> _chooseRemote() async {
    final selected = await showModalBottomSheet<BrandFamilyProtocolView>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      enableDrag: true,
      builder: (_) => RemoteSelectorSheet(catalog: widget.catalog),
    );
    if (selected == null || !mounted) return;
    await _controller.selectProtocol(
      selected.protocol.id,
      label: '${selected.brand.name} • ${selected.protocol.name}',
    );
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
                        const Icon(
                          Icons.settings_remote,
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
            if (_controller.error != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: RemateColors.peach,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: RemateColors.brown,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _controller.error!,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed: _controller.clearError,
                        icon: const Icon(Icons.close, size: 18),
                      ),
                    ],
                  ),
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
      return Center(
        child: Text(
          'Choose your remote first',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: RemateColors.brown,
            fontWeight: FontWeight.w500,
          ),
        ),
      );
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
