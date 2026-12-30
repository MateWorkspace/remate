import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../application/remate/catalog/usecase.dart';
import '../../../../domain/models/remate/brand_family_protocol_view.dart';
import '../../../../domain/models/remate/pagination.dart';
import '../../../../domain/models/schema/brand.dart';
import '../../../../domain/models/schema/family.dart';

final class RemoteSelectorController extends ChangeNotifier {
  RemoteSelectorController(this._catalog);

  final CatalogUsecase _catalog;
  static const _pageSize = 25;

  final List<Brand> _brands = [];
  final List<Family> _families = [];
  final List<BrandFamilyProtocolView> _items = [];
  BrandFamilyProtocolView? _selected;
  bool _loading = false;
  bool _loadingMore = false;
  bool _hasMore = true;
  String? _error;
  String _query = '';
  int? _brandId;
  int? _familyId;
  int _page = 0;
  int _generation = 0;
  Timer? _debounce;
  bool _disposed = false;

  List<Brand> get brands => List.unmodifiable(_brands);
  List<Family> get families => List.unmodifiable(_families);
  List<BrandFamilyProtocolView> get items => List.unmodifiable(_items);
  BrandFamilyProtocolView? get selected => _selected;
  bool get loading => _loading;
  bool get loadingMore => _loadingMore;
  bool get hasMore => _hasMore;
  String? get error => _error;
  String get query => _query;
  int? get brandId => _brandId;
  int? get familyId => _familyId;

  Future<void> loadInitial() async {
    try {
      final brandsPage = await _catalog.listBrands(
        const PageRequest(pageSize: 500),
      );
      final familiesPage = await _catalog.listFamilies(
        const PageRequest(pageSize: 500),
      );
      if (_disposed) return;
      _brands
        ..clear()
        ..addAll(brandsPage.items);
      _families
        ..clear()
        ..addAll(familiesPage.items);
      await _reload();
    } catch (error) {
      if (_disposed) return;
      _loading = false;
      _error = 'Could not load filters.';
      _notify();
    }
  }

  void setQuery(String value) {
    if (value == _query) return;
    _query = value;
    _notify();
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), _reload);
  }

  void setBrand(int? brandId) {
    if (brandId == _brandId) return;
    _brandId = brandId;
    _reload();
  }

  void setFamily(int? familyId) {
    if (familyId == _familyId) return;
    _familyId = familyId;
    _reload();
  }

  void select(BrandFamilyProtocolView option) {
    _selected = option;
    _notify();
  }

  Future<void> retry() => _reload();

  Future<void> _reload() async {
    final generation = ++_generation;
    _page = 1;
    _items.clear();
    _hasMore = true;
    _loading = true;
    _loadingMore = false;
    _error = null;
    _notify();
    await _loadPage(generation, 1);
  }

  Future<void> loadNextPage() async {
    if (_loading || _loadingMore || !_hasMore) return;
    final generation = _generation;
    _loadingMore = true;
    _notify();
    await _loadPage(generation, _page + 1);
  }

  Future<void> _loadPage(int generation, int page) async {
    try {
      final request = PageRequest(page: page, pageSize: _pageSize);
      final result = _query.trim().isEmpty
          ? await _catalog.listBrandFamilyProtocols(
              request,
              brandId: _brandId,
              familyId: _familyId,
            )
          : await _catalog.searchBrandFamilyProtocols(
              _query,
              request,
              brandId: _brandId,
              familyId: _familyId,
            );
      if (_disposed || generation != _generation) return;
      _page = page;
      final existing = _items
          .map(
            (item) => '${item.brand.id}/${item.family.id}/${item.protocol.id}',
          )
          .toSet();
      for (final item in result.items) {
        final key = '${item.brand.id}/${item.family.id}/${item.protocol.id}';
        if (existing.add(key)) {
          _items.add(item);
        }
      }
      _hasMore = result.hasNext;
      _loading = false;
      _loadingMore = false;
      _error = null;
      _notify();
    } catch (error) {
      if (_disposed || generation != _generation) return;
      _loading = false;
      _loadingMore = false;
      _error = 'Could not load remotes.';
      _notify();
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _debounce?.cancel();
    super.dispose();
  }
}
