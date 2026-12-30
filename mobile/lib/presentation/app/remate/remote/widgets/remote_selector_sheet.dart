import 'package:flutter/material.dart';

import '../../../../../application/remate/catalog/usecase.dart';
import '../../../../../domain/models/remate/brand_family_protocol_view.dart';
import '../../../shared/widgets/status_view.dart';
import '../../../theme.dart';
import '../remote_selector_controller.dart';

class RemoteSelectorSheet extends StatefulWidget {
  const RemoteSelectorSheet({super.key, required this.catalog});

  final CatalogUsecase catalog;

  @override
  State<RemoteSelectorSheet> createState() => _RemoteSelectorSheetState();
}

class _RemoteSelectorSheetState extends State<RemoteSelectorSheet> {
  late final RemoteSelectorController _controller;
  late final TextEditingController _searchController;
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _controller = RemoteSelectorController(widget.catalog)
      ..addListener(_onChanged);
    _searchController = TextEditingController();
    _scrollController = ScrollController()..addListener(_onScroll);
    _controller.loadInitial();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.maxScrollExtent <= 0) return;
    if (position.pixels >= position.maxScrollExtent - 240) {
      _controller.loadNextPage();
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onChanged);
    _controller.dispose();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height * 0.88;
    return SafeArea(
      top: false,
      child: SizedBox(
        height: height,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 12, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Choose remote',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: RemateColors.brown,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: _controller.selected == null
                        ? null
                        : () => Navigator.of(
                            context,
                          ).pop<BrandFamilyProtocolView>(_controller.selected),
                    child: const Text(
                      'Ok',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                controller: _searchController,
                onChanged: _controller.setQuery,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Search remotes',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _controller.query.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () {
                            _searchController.clear();
                            _controller.setQuery('');
                          },
                          icon: const Icon(Icons.close),
                        ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    child: _FilterDropdown(
                      value: _controller.brandId ?? 0,
                      allLabel: 'All brands',
                      items: [
                        for (final brand in _controller.brands)
                          (brand.id, brand.name),
                      ],
                      onChanged: (value) =>
                          _controller.setBrand(value == 0 ? null : value),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _FilterDropdown(
                      value: _controller.familyId ?? 0,
                      allLabel: 'All families',
                      items: [
                        for (final family in _controller.families)
                          (family.id, family.name),
                      ],
                      onChanged: (value) =>
                          _controller.setFamily(value == 0 ? null : value),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Expanded(child: _buildContent()),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_controller.loading && _controller.items.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: RemateColors.brown),
      );
    }
    if (_controller.error != null && _controller.items.isEmpty) {
      return StatusView(
        icon: Icons.error_outline,
        message: _controller.error!,
        actionLabel: 'Retry',
        onAction: _controller.retry,
      );
    }
    if (_controller.items.isEmpty) {
      return const StatusView(
        icon: Icons.settings_remote,
        message: 'No remotes found.',
      );
    }
    final items = _controller.items;
    final showFooter = _controller.loadingMore || _controller.error != null;
    return ListView.separated(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      itemCount: items.length + (showFooter ? 1 : 0),
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        if (index >= items.length) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Center(
              child: _controller.loadingMore
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: RemateColors.brown,
                      ),
                    )
                  : TextButton(
                      onPressed: _controller.loadNextPage,
                      child: const Text('Retry loading more'),
                    ),
            ),
          );
        }
        final item = items[index];
        final selected = identical(item, _controller.selected);
        return Material(
          color: selected ? RemateColors.peach : RemateColors.cream,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            onTap: () => _controller.select(item),
            borderRadius: BorderRadius.circular(18),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: selected ? RemateColors.brown : Colors.transparent,
                  width: 1.5,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.settings_remote,
                    color: selected ? RemateColors.brown : RemateColors.tan,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.protocol.name,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${item.brand.name} • ${item.family.name}',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: RemateColors.brown),
                        ),
                      ],
                    ),
                  ),
                  if (selected)
                    const Icon(Icons.check_circle, color: RemateColors.brown),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _FilterDropdown extends StatelessWidget {
  const _FilterDropdown({
    required this.value,
    required this.allLabel,
    required this.items,
    required this.onChanged,
  });

  final int value;
  final String allLabel;
  final List<(int, String)> items;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: RemateColors.cream,
        borderRadius: BorderRadius.circular(14),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          value: value,
          isExpanded: true,
          icon: const Icon(
            Icons.keyboard_arrow_down,
            color: RemateColors.brown,
          ),
          style: Theme.of(context).textTheme.bodyMedium,
          onChanged: (next) {
            if (next != null) onChanged(next);
          },
          items: [
            DropdownMenuItem(value: 0, child: Text(allLabel)),
            for (final item in items)
              DropdownMenuItem(value: item.$1, child: Text(item.$2)),
          ],
        ),
      ),
    );
  }
}
